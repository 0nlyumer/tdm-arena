# v1.0.0 LOD generation (Blender 4.2.3 headless).
# Decimated copies of all 18 held guns (regen 12 Dec 2026, content v3:
# LOD1/LOD2 were byte-identical copies of stale pre-Q/X/AB/AF LOD0s):
#   soldier_lod1.glb / soldier_lod2.glb   (~50% / ~25% of visible tris)
#   gun_<name>_lod1.glb / _lod2.glb       (same, attach_* nodes kept)
# Node names, materials, UVs and (soldier) skin weights/armature are
# preserved so character_look.gd variant toggles + material overrides
# and player.gd attachment toggles work unchanged on every LOD.
# Soldier LODs export WITHOUT animation clips (only the merged skinned
# body is extracted at runtime; the LOD0 instance owns the AnimationPlayer).
# Tiny parts (brows/moustache/screws) decimate gentler so they survive.
#
# Run from repo root:
#   tools/blender -b --python project/assets/models_v10/make_lods.py
import bpy
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
SRC = os.path.join(ROOT, "project", "assets", "models_v03")
OUT = os.path.join(ROOT, "project", "assets", "models_v10")

GUNS = ["gun_ak47_world", "gun_awm_world", "gun_bolt_rifle_ph",
        "gun_crossbow_world", "gun_crowbar_world", "gun_hornet_world",
        "gun_kite_world", "gun_lmg", "gun_m4a1_world",
        "gun_machete_world", "gun_mp5_world", "gun_pan_world",
        "gun_pistol_world", "gun_pump_world", "gun_ridge_world",
        "gun_scarl_world", "gun_shotgun_world", "gun_sickle_world"]
SOLDIER = "soldier_realistic"


def tris(obj):
    return sum(len(p.vertices) - 2 for p in obj.data.polygons)


def ratio_for(obj, base):
    """Gentler decimation for small parts that would collapse/vanish."""
    t = tris(obj)
    if t < 160:
        return min(1.0, base + 0.45)
    if t < 500:
        return min(1.0, base + 0.25)
    if t < 1200:
        return min(1.0, base + 0.10)
    return base


def make_lod(name, base_ratio, suffix, animations):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, name + ".glb"))
    # LOD textures are only seen at distance (and runtime reuses the
    # LOD0 materials where possible): cap embedded texture size so the
    # 18 LOD GLBs do not duplicate full-res textures into the APK.
    cap = 512 if suffix == "_lod1" else 256
    for img in bpy.data.images:
        w, h = img.size
        if max(w, h) > cap:
            s = cap / float(max(w, h))
            img.scale(max(1, int(w * s)), max(1, int(h * s)))
    # stray unweighted icosphere in the soldier GLB: not part of the look
    for obj in list(bpy.data.objects):
        if obj.name.startswith("Icosphere"):
            bpy.data.objects.remove(obj, do_unlink=True)
    before = sum(tris(o) for o in bpy.data.objects if o.type == "MESH")
    # Outlier cap: the AK is 82k tris (next gun 16k); 50% of it is
    # still 42k at 7-16 m where the whole gun is ~100 px. Cap gun
    # LOD totals so no held gun exceeds a close-up gun's budget.
    if name.startswith("gun_"):
        cap = 14000 if suffix == "_lod1" else 7000
        base_ratio = min(base_ratio, cap / float(max(1, before)))
    for obj in bpy.data.objects:
        if obj.type != "MESH":
            continue
        ratio = ratio_for(obj, base_ratio)
        if ratio >= 0.999:
            continue
        mod = obj.modifiers.new("lod_decimate", "DECIMATE")
        mod.decimate_type = "COLLAPSE"
        mod.ratio = ratio
        mod.use_collapse_triangulate = True
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
    after = sum(tris(o) for o in bpy.data.objects if o.type == "MESH")
    out_path = os.path.join(OUT, name + suffix + ".glb")
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        export_animations=animations,
        export_skins=True,
        export_yup=True,
    )
    print("[LOD] %s%s tris %d -> %d (%.1f%%) %s" % (
        name, suffix, before, after, 100.0 * after / max(1, before),
        os.path.basename(out_path)))


os.makedirs(OUT, exist_ok=True)
import sys
_only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
for suffix, ratio in [("_lod1", 0.50), ("_lod2", 0.25)]:
    for gun in GUNS:
        if _only and gun not in _only:
            continue
        make_lod(gun, ratio, suffix, animations=False)
print("[LOD] DONE")
