"""TDM Arena v2.7 proto (child B): MakeHuman hm08 head on Char1 rig.
Separate prototype GLB only - shipped soldier_realistic.glb untouched.
hm08 base mesh + targets + skin/eye textures: CC0 (MakeHuman Community,
see HEAD-MESH-RESEARCH.md). Usage:
 blender -b --python blender_proto_mh_head.py -- in.glb out.glb base.obj targets_dir skin.png eye.png [decimate_ratio]
Mesh local space: cm, x right, y up, z front (same as blender_characters_v24).
"""
import bpy, sys, gzip, os, math
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST, BASE_OBJ, TARGETS, SKIN_PNG, EYE_PNG = argv[:6]
DECIMATE = float(argv[6]) if len(argv) > 6 else 0.0

# ---- parse hm08 base.obj (body + eye helpers), apply CC0 morph targets ----
verts, uvs, faces = [], [], []   # faces: (group, [(v,uv),...])
cur = None
for line in open(BASE_OBJ):
    if line.startswith("v "):
        verts.append([float(t) for t in line.split()[1:4]])
    elif line.startswith("vt "):
        uvs.append(tuple(float(t) for t in line.split()[1:3]))
    elif line.startswith("g "):
        cur = line.strip()[2:]
    elif line.startswith("f ") and cur in ("body", "helper-l-eye", "helper-r-eye"):
        idx = []
        for t in line.split()[1:]:
            a = t.split("/")
            idx.append((int(a[0]) - 1, int(a[1]) - 1 if len(a) > 1 and a[1] else 0))
        faces.append((cur, idx))

# Char1: young adult male, mixed asian/caucasian macro + stronger jaw/chin/brow
MORPHS = [
    ("macrodetails/asian-male-young", 0.55),
    ("macrodetails/caucasian-male-young", 0.45),
    ("macrodetails/universal-male-young-maxmuscle-averageweight", 0.55),
    ("chin/chin-prominent-incr", 0.45),
    ("chin/chin-width-incr", 0.60),
    ("head/head-scale-horiz-incr", 0.30),
    ("eyebrows/eyebrows-trans-down", 0.25),
]
for rel, w in MORPHS:
    path = os.path.join(TARGETS, rel + ".target.gz")
    if not os.path.exists(path):
        print("MORPH MISSING", rel); continue
    n = 0
    for line in gzip.open(path, "rt"):
        t = line.split()
        if len(t) == 4:
            i = int(t[0]); d = [float(x) * w for x in t[1:4]]
            verts[i] = [verts[i][k] + d[k] for k in range(3)]; n += 1
    print("MORPH", rel, w, n)

# ---- transform hm08 (dm, y up, z front) -> character cm space ----
# chin (y~6.16dm after morphs approx) -> 184.3cm, eyes -> ~195.3cm,
# head width 17.6dm*1.10 -> 19.4cm (old shell 19.6), nose z -> ~12.8cm
def xf(p):  # morphed landmarks: chin y6.38, eyes y7.56, top y8.64 (dm)
    return (p[0] * 11.6, 184.0 + (p[1] - 6.38) * 9.4, (p[2] - 0.65) * 11.5 + 1.0)

# crop: keep head+neck above y_dm 5.72 (mapped ~180.0cm, inside tee collar);
# eye helpers kept whole. Faces crossing crop keep if centroid above.
keep_faces = []
for grp, idx in faces:
    if grp != "body":
        continue  # helper-eye is a fitting proxy, not a render eyeball
    cy = sum(verts[v][1] for v, _ in idx) / len(idx)
    cx = sum(verts[v][0] for v, _ in idx) / len(idx)
    if cy > 5.35 and abs(cx) < 1.15:
        keep_faces.append((grp, idx))
used = sorted({v for _, idx in keep_faces for v, _ in idx})
remap = {v: i for i, v in enumerate(used)}
print("PROTO head verts", len(used), "faces", len(keep_faces))

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
arm = [o for o in bpy.context.scene.objects if o.type == 'ARMATURE'][0]

def mat_with_tex(name, png, rough):
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = rough
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(png)
    m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return m

skin_mat = mat_with_tex("Char1ProtoSkin", SKIN_PNG, 0.55)
skin_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.80, 0.66, 0.56, 1.0)
eye_mat = mat_with_tex("Char1ProtoEye", EYE_PNG, 0.25)

me = bpy.data.meshes.new("Char1ProtoHeadMesh")
me.from_pydata([xf(verts[v]) for v in used], [],
               [tuple(remap[v] for v, _ in idx) for _, idx in keep_faces])
me.materials.append(skin_mat); me.materials.append(eye_mat)
uv_layer = me.uv_layers.new(name="UVMap")
for poly, (grp, idx) in zip(me.polygons, keep_faces):
    poly.material_index = 0 if grp == "body" else 1
    poly.use_smooth = True
    for li, (_, u) in zip(poly.loop_indices, idx):
        uv_layer.data[li].uv = uvs[u]
head = bpy.data.objects.new("Char1ProtoHead", me)
bpy.context.scene.collection.objects.link(head)
# skin weights: Head 1.0, blending to Neck over bottom 6cm of neck crop
for bone in ("mixamorig:Head", "mixamorig:Neck"):
    head.vertex_groups.new(name=bone)
for new_i, old_i in enumerate(used):
    y_cm = xf(verts[old_i])[1]
    t = max(0.0, min(1.0, (186.0 - y_cm) / 6.0))  # 1 at <=180, 0 at >=186
    head.vertex_groups["mixamorig:Head"].add([new_i], 1.0 - 0.75 * t, 'REPLACE')
    if t > 0:
        head.vertex_groups["mixamorig:Neck"].add([new_i], 0.75 * t, 'REPLACE')
mod = head.modifiers.new("Armature", 'ARMATURE'); mod.object = arm
head.parent = arm

# generated eyeballs at morphed socket centres (+-0.305, 7.56, 1.23 dm)
import math as _m
for side in (-1, 1):
    cx, cy, cz = xf((side * 0.305, 7.56, 1.23))
    seg, rings, ev, ef, euv = 24, 16, [], [], []
    for r in range(rings + 1):
        phi = _m.pi * r / rings
        for sgi in range(seg + 1):
            th = 2 * _m.pi * sgi / seg
            # front pole (+z) at u=0.5: theta measured from +z toward +x
            ev.append((cx + 1.50 * _m.sin(phi) * _m.sin(th),
                       cy + 1.32 * _m.cos(phi),
                       cz + 1.42 * _m.sin(phi) * _m.cos(th)))
            euv.append((0.5 + th / (2 * _m.pi) if th <= _m.pi else th / (2 * _m.pi) - 0.5,
                        1.0 - r / rings))
    for r in range(rings):
        for sgi in range(seg):
            a = r * (seg + 1) + sgi; b = a + seg + 1
            ef.append((a, b, b + 1, a + 1))
    eme = bpy.data.meshes.new("Char1ProtoEyeMesh")
    eme.from_pydata(ev, [], ef)
    eme.materials.append(eye_mat)
    el = eme.uv_layers.new(name="UVMap")
    for poly in eme.polygons:
        poly.use_smooth = True
        for li, vi in zip(poly.loop_indices, poly.vertices):
            el.data[li].uv = euv[vi]
    eob = bpy.data.objects.new("Char1ProtoEye%s" % ("L" if side < 0 else "R"), eme)
    bpy.context.scene.collection.objects.link(eob)
    eob.vertex_groups.new(name="mixamorig:Head").add(
        list(range(len(ev))), 1.0, 'REPLACE')
    em = eob.modifiers.new("Armature", 'ARMATURE'); em.object = arm
    eob.parent = arm

if DECIMATE > 0:
    bpy.context.view_layer.objects.active = head
    dm = head.modifiers.new("Decimate", 'DECIMATE'); dm.ratio = DECIMATE
    bpy.ops.object.modifier_apply(modifier=dm.name)
    # re-add armature modifier (apply may have kept order; ensure present)
    if not any(m.type == 'ARMATURE' for m in head.modifiers):
        m2 = head.modifiers.new("Armature", 'ARMATURE'); m2.object = arm
    print("PROTO decimated verts", len(me.vertices), "polys", len(me.polygons))

# ---- remove old Char1 head parts; cut head/neck-top faces from Char1Body ----
for name in ("Char1HeadShell", "Char1Nose", "Char1EarL", "Char1EarR",
             "Char1BrowL", "Char1BrowR"):
    o = bpy.data.objects.get(name)
    if o:
        bpy.data.objects.remove(o, do_unlink=True); print("removed", name)
body = bpy.data.objects["Char1Body"]
bm = body.data
kill = []
for p in bm.polygons:
    c = sum((bm.vertices[v].co for v in p.vertices), Vector()) / len(p.vertices)
    if c.y > 177.0 and abs(c.x) < 12.5:
        kill.append(p.index)
print("PROTO body faces cut", len(kill), "of", len(bm.polygons))
import bmesh
b = bmesh.new(); b.from_mesh(bm); b.faces.ensure_lookup_table()
bmesh.ops.delete(b, geom=[b.faces[i] for i in kill], context='FACES_ONLY')
b.to_mesh(bm); b.free()

# refit existing char1 hair clumps slightly wider/higher for new skull
hair = bpy.data.objects.get("Char1Detail_HairDark")
if hair:
    for v in hair.data.vertices:
        v.co.x *= 1.06
        v.co.z = 0.5 + (v.co.z - 0.5) * 1.07
        v.co.y = 194.0 + (v.co.y - 194.0) * 1.06 + 0.4
    hair.data.update()

print("PROTO actions", len(bpy.data.actions))
bpy.ops.export_scene.gltf(filepath=DST, export_format='GLB',
                          export_yup=True, export_apply=False)
print("PROTO wrote", DST, os.path.getsize(DST))
