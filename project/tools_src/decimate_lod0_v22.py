# v2.2.0 LOD0 decimate pass (Blender 4.2.3 headless).
# AK-7 Bear LOD0 was 79,844 tris (next gun 15.9k) and the heaviest
# body variant 33,008 tris - the near prim ceiling from v2.1.0.
# This decimates the LOD0 copies in place (originals backed up in
# repo-root assets_src/models_v03/):
#   gun_ak47_world.glb     collapse ratio 0.34 (small parts gentler)
#                          -> ~27k tris gun + attachments
#   soldier_realistic.glb  collapse ratio 0.65 (small parts gentler,
#                          face parts near-untouched), animations +
#                          skin weights preserved
# Node/material names, UVs and (soldier) armature/weights are kept so
# character_look.gd / player.gd name-based wiring works unchanged.
# Same collapse settings as assets/models_v10/make_lods.py (proven
# for LOD1/LOD2 at much harsher ratios).
#
# Run from repo root:
#   tools/blender -b --python project/tools_src/decimate_lod0_v22.py -- ak
#   tools/blender -b --python project/tools_src/decimate_lod0_v22.py -- soldier
# Optional: --out PATH writes elsewhere (verification runs).
import bpy
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "assets_src", "models_v03")
DST = os.path.join(ROOT, "project", "assets", "models_v03")

# Face parts: identity read at lobby/near distance - barely touch.
GENTLE = {
    "SoldierBeard": 0.85, "SoldierBeardShort": 0.85,
    "SoldierBeardGoatee": 0.85, "SoldierHair": 0.85,
    "SoldierHairTop": 0.85, "SoldierHeadShell": 0.85,
    "SoldierEarL": 0.85, "SoldierEarR": 0.85, "SoldierNose": 0.85,
    "SoldierBrowL": 1.0, "SoldierBrowR": 1.0,
    "SoldierMoustacheL": 1.0, "SoldierMoustacheR": 1.0,
}


def tris(obj):
    return sum(len(p.vertices) - 2 for p in obj.data.polygons)


def ratio_for(obj, base):
    """Gentler decimation for small parts that would collapse/vanish
    (same ladder as make_lods.py)."""
    if obj.name in GENTLE:
        return max(base, GENTLE[obj.name])
    t = tris(obj)
    if t < 160:
        return min(1.0, base + 0.45)
    if t < 500:
        return min(1.0, base + 0.25)
    if t < 1200:
        return min(1.0, base + 0.10)
    return base


def decimate(name, base_ratio, animations, out_path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, name + ".glb"))
    for obj in list(bpy.data.objects):
        if obj.name.startswith("Icosphere"):
            bpy.data.objects.remove(obj, do_unlink=True)
    before = sum(tris(o) for o in bpy.data.objects if o.type == "MESH")
    for obj in bpy.data.objects:
        if obj.type != "MESH":
            continue
        ratio = ratio_for(obj, base_ratio)
        if ratio >= 0.999:
            print("[V22DEC] %s %d tris kept" % (obj.name, tris(obj)))
            continue
        mod = obj.modifiers.new("lod0_decimate", "DECIMATE")
        mod.decimate_type = "COLLAPSE"
        mod.ratio = ratio
        mod.use_collapse_triangulate = True
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
        print("[V22DEC] %s ratio %.2f -> %d tris" % (obj.name, ratio, tris(obj)))
    after = sum(tris(o) for o in bpy.data.objects if o.type == "MESH")
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        export_image_format="WEBP",
        export_animations=animations,
        export_skins=True,
        export_yup=True,
    )
    print("[V22DEC] %s tris %d -> %d (%.1f%%) -> %s (%d bytes)" % (
        name, before, after, 100.0 * after / max(1, before),
        out_path, os.path.getsize(out_path)))


argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
target = argv[0] if argv else "ak"
out = None
if "--out" in argv:
    out = argv[argv.index("--out") + 1]
if target == "ak":
    decimate("gun_ak47_world", 0.34, False,
             out or os.path.join(DST, "gun_ak47_world.glb"))
elif target == "soldier":
    decimate("soldier_realistic", 0.65, True,
             out or os.path.join(DST, "soldier_realistic.glb"))
else:
    raise SystemExit("unknown target " + target)
print("[V22DEC] DONE", target)
