"""TDM Arena v3.2.0 child A — character identity refinement (CC0/original only).

Operates on the live 4-character GLB (backup soldier_pre_v32.glb):
- per-char face morph deltas vs the Omer sheets (jaw/cheek/nose/lips/chin,
  smooth gaussian falloffs in cm space: x right, y up, z front;
  chin ~184, eyes ~195.3, crown ~205)
- eyeballs smaller + seated back (v2.9 bulging/crossed read), brows thinned
  and arched per sheet (straight bars -> shaped)
- hair corrections: char1 fringe cropped neater/shorter above brows + short
  sides, char2 curl volume + deterministic curl jitter, char3 thicker/longer
  ponytail + smaller cap (crown/brim), char4 centre-part filled, wavy volume
- char2 beard trimmed to sheet (shorter, bare cheeks, no bib point)
- outfit geometry detail: tee drape folds, hoodie pocket proud + drawstring
  weight, bomber hem/cuff rib bands + zip strip, check shirt button strip +
  chest pockets, jeans/boot panels unchanged (texture pass separate)
- dumps head vert pos+UV JSON for gen_skin_v32.py painted detail placement
Same rig/bones/weights, 50 clips unchanged. Then make_char_lods_v24.py.
Usage: blender -b --python blender_characters_v32.py -- in.glb out.glb
"""
import bpy, sys, os, math, json
import bmesh

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST = argv[0], argv[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
for o in list(bpy.context.scene.objects):
    if o.name.startswith("Icosphere"):
        bpy.data.objects.remove(o, do_unlink=True)
arm = [o for o in bpy.context.scene.objects if o.type == 'ARMATURE'][0]


def obj(name):
    return bpy.data.objects.get(name)


def g(v, c, s):
    return math.exp(-((v - c) / s) ** 2)


def band(y, lo, hi, soft=2.0):
    return max(0.0, min(1.0, (y - lo) / soft, (hi - y) / soft))


# ---------------------------------------------------------- face morphs
# (jaw_taper, cheek_out, nose_narrow, lip_out, chin_fwd, chin_down)
MORPH = {
    1: dict(jaw=0.055, cheek=0.22, nose=0.16, lip=0.10, chin_f=0.22, chin_d=0.18),
    2: dict(jaw=-0.030, cheek=0.30, nose=-0.10, lip=0.04, chin_f=0.05, chin_d=0.0),
    3: dict(jaw=0.085, cheek=0.18, nose=0.24, lip=0.30, chin_f=0.10, chin_d=0.22),
    4: dict(jaw=0.045, cheek=0.10, nose=0.08, lip=0.12, chin_f=0.12, chin_d=0.10),
}


def morph_delta(char, x, y, z):
    m = MORPH[char]
    dx = dy = dz = 0.0
    front = band(z, -2.0, 30.0, 6.0)
    # jaw taper / widen: sides of lower face
    w = band(y, 184.0, 192.5, 2.5) * g(abs(x), 8.2, 3.2) * front
    dx -= math.copysign(1, x) * m["jaw"] * abs(x) * w if x else 0.0
    # cheekbones out
    w = g(y, 192.8, 2.2) * g(abs(x), 7.4, 2.6) * front
    dx += math.copysign(1, x) * m["cheek"] * w if x else 0.0
    dz += 0.35 * m["cheek"] * w
    # nose narrow/broaden: bridge+tip column
    w = band(y, 189.5, 197.0, 2.0) * g(abs(x), 0.0, 2.4) * band(z, 7.0, 30.0, 3.0)
    dx -= x * m["nose"] * w
    # lips forward
    w = g(y, 188.3, 1.5) * g(abs(x), 0.0, 3.4) * band(z, 7.0, 30.0, 3.0)
    dz += m["lip"] * w
    # chin forward/down (pointed centre)
    w = g(y, 185.2, 1.8) * g(abs(x), 0.0, 3.6) * band(z, 4.0, 30.0, 4.0)
    dz += m["chin_f"] * w
    dy -= m["chin_d"] * w
    # brow ridge slight (men) / smooth forehead (char3)
    w = g(y, 196.8, 1.6) * g(abs(x), 3.6, 3.0) * band(z, 7.0, 30.0, 3.0)
    dz += (0.10 if char in (1, 2) else -0.04) * w
    return dx, dy, dz


for char in (1, 2, 3, 4):
    head = obj("Char%dMhHead" % char)
    for v in head.data.vertices:
        dx, dy, dz = morph_delta(char, v.co.x, v.co.y, v.co.z)
        v.co.x += dx; v.co.y += dy; v.co.z += dz
    head.data.update()
    # eyes: smaller, seated back, centred gaze read
    for side in "LR":
        eye = obj("Char%dMhEye%s" % (char, side))
        if not eye:
            continue
        vs = [v.co for v in eye.data.vertices]
        cx = sum(v.x for v in vs) / len(vs)
        cy = sum(v.y for v in vs) / len(vs)
        cz = sum(v.z for v in vs) / len(vs)
        s = 0.80 if char == 3 else 0.84
        for v in eye.data.vertices:
            v.co.x = cx + (v.co.x - cx) * s
            v.co.y = cy - 0.06 + (v.co.y - cy) * s
            v.co.z = cz - 0.22 + (v.co.z - cz) * s
        eye.data.update()
    # brows: thinner, shaped arch, inner end lower (men) / arched (char3)
    for side in "LR":
        brow = obj("Char%dBrow%s" % (char, side))
        if not brow:
            continue
        vs = [v.co for v in brow.data.vertices]
        cy = sum(v.y for v in vs) / len(vs)
        for v in brow.data.vertices:
            t = min(1.0, abs(v.co.x) / 5.6)          # 0 inner, 1 outer
            arch = (0.34 if char == 3 else 0.16) * math.sin(t * math.pi * 0.85)
            v.co.y = cy + (v.co.y - cy) * 0.50 + arch - (0.10 if char in (1, 2) else 0.0) * (1 - t)
            v.co.z += 0.06
        brow.data.update()
    print("MORPH char", char, "done")

# char2 beard follows jaw morph, then trimmed to sheet
beard = obj("Char2MhBeard")
if beard:
    for v in beard.data.vertices:
        dx, dy, dz = morph_delta(2, v.co.x, v.co.y, v.co.z)
        v.co.x += dx; v.co.y += dy; v.co.z += dz
        if v.co.y < 182.6:                            # shorter, no bib point
            v.co.y = 182.6 + (v.co.y - 182.6) * 0.45
            v.co.x *= 0.97
        if v.co.y > 191.8 and v.co.z > 3.0 and abs(v.co.x) < 8.2:
            v.co.y = 191.8 + (v.co.y - 191.8) * 0.30  # bare cheeks
    beard.data.update()


# ---------------------------------------------------------- hair edits
def delete_faces(o, pred, label):
    me = o.data
    kill = []
    for p in me.polygons:
        c = p.center
        if pred(c.x, c.y, c.z):
            kill.append(p.index)
    if kill:
        b = bmesh.new(); b.from_mesh(me); b.faces.ensure_lookup_table()
        bmesh.ops.delete(b, geom=[b.faces[i] for i in kill], context='FACES_ONLY')
        b.to_mesh(me); b.free()
    print("TRIM", label, len(kill))
    return len(kill)


def jitter(x, y, z, amp, freq=1.7):
    return amp * math.sin(x * freq + y * 1.3) * math.sin(z * freq * 0.8 + y)


# char1: neater/shorter fringe above brows, short sides, less side-sweep
h = obj("Char1MhHair")
delete_faces(h, lambda x, y, z: z > 5.0 and y < 199.3, "char1 fringe")
delete_faces(h, lambda x, y, z: abs(x) > 9.6 and y < 193.5 and z > -4, "char1 sides")
for v in h.data.vertices:
    if v.co.z > 5.0:
        v.co.x -= 0.35                                # undo emo sweep
        v.co.y += 0.25 + jitter(v.co.x, v.co.y, v.co.z, 0.16)  # messy neat edge
    if v.co.y > 202.0:
        v.co.y += 0.30                                # crown volume
h.data.update()
s = obj("Char1MhScalp")
delete_faces(s, lambda x, y, z: z > 5.5 and y < 200.0, "char1 scalp fringe")

# char2: curl volume — radial inflate + curl jitter, fringe lower
for name, infl, jit in [("Char2MhHair", 0.55, 0.34), ("Char2MhScalp", 0.25, 0.10)]:
    h = obj(name)
    for v in h.data.vertices:
        cx, cy, cz = 0.0, 196.5, -0.5
        d = math.sqrt((v.co.x - cx) ** 2 + (v.co.y - cy) ** 2 + (v.co.z - cz) ** 2) or 1.0
        top = band(v.co.y, 193.0, 220.0, 3.0)
        amt = infl * (0.35 + 0.65 * top)
        v.co.x += (v.co.x - cx) / d * amt + jitter(v.co.x, v.co.y, v.co.z, jit)
        v.co.y += (v.co.y - cy) / d * amt * 0.45 + jitter(v.co.y, v.co.z, v.co.x, jit * 0.7)
        v.co.z += (v.co.z - cz) / d * amt
        if v.co.z > 6.0 and v.co.y > 198.0:
            v.co.y -= 0.45                            # curly fringe on forehead
    h.data.update()

# char3: thicker/longer ponytail, smaller cap
h = obj("Char3MhHair")
for v in h.data.vertices:
    if v.co.y < 194.0 and v.co.z < -5.0:              # tail cards wider/longer
        v.co.x *= 1.38
        v.co.y = 194.0 + (v.co.y - 194.0) * 1.10
        v.co.z -= 0.6
h.data.update()
tail = obj("Char3MhTailCore")
if tail:
    for v in tail.data.vertices:
        cz = -13.0 - max(0.0, 197.0 - v.co.y) * 0.23
        v.co.x *= 1.70
        v.co.z = cz + (v.co.z - cz) * 1.60
        if v.co.y < 180.0:
            v.co.y -= (180.0 - v.co.y) * 0.22         # longer down the back
    tail.data.update()
cap = obj("Char3Cap")
if cap:
    for v in cap.data.vertices:
        v.co.x *= 0.95
        v.co.y = 195.7 + (v.co.y - 195.7) * 0.92      # lower, smaller crown
        if v.co.z > 10.5:                             # shorter brim
            v.co.z = 10.5 + (v.co.z - 10.5) * 0.60
            v.co.x *= 0.92
        else:
            v.co.z = -0.5 + (v.co.z + 0.5) * 0.94
    cap.data.update()

# char4: fill centre parting, wavy volume, fringe across forehead
h = obj("Char4MhHair")
for v in h.data.vertices:
    if v.co.y > 199.0:
        v.co.y += 0.55 + 0.28 * math.sin(v.co.x * 0.9)   # wavy top volume
    if abs(v.co.x) > 7.5 and v.co.y > 192.0:
        v.co.x += math.copysign(0.45, v.co.x)            # side volume over ears
    if v.co.z > 5.0 and v.co.y > 197.0:
        v.co.y -= 0.55 + 0.38 * math.sin(v.co.x * 1.35)   # fringe across, wavy edge
        v.co.x *= 0.55 if abs(v.co.x) < 3.0 else 1.0
h.data.update()


# ------------------------------------------------- outfit geometry detail
def skinned_panel(name, verts, faces, mat_name, bone):
    me = bpy.data.meshes.new(name + "Mesh")
    me.from_pydata(verts, [], faces)
    me.materials.append(bpy.data.materials[mat_name])
    layer = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        poly.use_smooth = True
        for li in poly.loop_indices:
            layer.data[li].uv = (0.5, 0.5)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.vertex_groups.new(name=bone)
    ob.vertex_groups[bone].add(list(range(len(verts))), 1.0, 'REPLACE')
    mod = ob.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm
    ob.parent = arm
    print("PANEL", name, len(verts), "verts bone", bone)
    return ob


def curved_panel(cx, cy, cz, w, hgt, bulge, nx=6, ny=4, taper=0.0):
    """Front-facing curved panel (pocket / placket) in cm space."""
    verts, faces = [], []
    for j in range(ny + 1):
        for i in range(nx + 1):
            u = i / nx - 0.5
            v = j / ny - 0.5
            verts.append((cx + u * w * (1.0 - taper * (0.5 - v)),
                          cy + v * hgt,
                          cz + bulge * (1.0 - (2 * u) ** 2) * (1.0 - (2 * v) ** 2 * 0.4)))
    for j in range(ny):
        for i in range(nx):
            a = j * (nx + 1) + i
            faces.append((a, a + 1, a + nx + 2, a + nx + 1))
    return verts, faces


# char1 tee drape: vertical fold displacement on torso front + hem flare
for name in ("Char1Body", "Char1Detail_TeeWhite"):
    o = obj(name)
    if not o:
        continue
    for v in o.data.vertices:
        if abs(v.co.x) < 21 and 112 < v.co.y < 168 and v.co.z > 6:
            v.co.z += 0.22 * math.sin(v.co.x * 1.15) * band(v.co.y, 112, 168, 14)
        if abs(v.co.x) < 20 and 110 < v.co.y < 120:
            v.co.z += 0.35 * band(v.co.y, 110, 120, 4) * (1 if v.co.z > 0 else -0.6)
    o.data.update()

# char2 hoodie: kangaroo pocket proud of belly + ribbed hem band
vts, fcs = curved_panel(0, 117, 19.6, 25, 15, 2.2, taper=0.25)
skinned_panel("Char2Pocket", vts, fcs, "Char_Hoodie", "mixamorig:Spine")
vts, fcs = curved_panel(0, 106.5, 17.8, 34, 5.5, 1.2)
skinned_panel("Char2HemBand", vts, fcs, "Char_Black", "mixamorig:Hips")

# char3 bomber: zip strip + ribbed hem band (quilt scale is texture pass)
vts, fcs = curved_panel(8.6, 146, 15.2, 2.2, 42, 0.5, nx=2, ny=8)
skinned_panel("Char3Zip", vts, fcs, "Char_Black", "mixamorig:Spine1")
vts, fcs = curved_panel(0, 117.5, 16.4, 31, 6.0, 1.4)
skinned_panel("Char3HemBand", vts, fcs, "Char_Quilt", "mixamorig:Hips")

# char4 check shirt: button placket + two chest pockets
vts, fcs = curved_panel(7.8, 148, 14.6, 2.4, 40, 0.5, nx=2, ny=8)
skinned_panel("Char4Placket", vts, fcs, "Char_Check", "mixamorig:Spine1")
for sx, nm in [(-10.5, "Char4PocketL"), (12.5, "Char4PocketR")]:
    vts, fcs = curved_panel(sx, 156, 13.8, 8.5, 9.5, 0.9)
    skinned_panel(nm, vts, fcs, "Char_Check", "mixamorig:Spine2")

# ------------------------------------------------- head UV dump for skin paint
dump = {}
for char in (1, 2, 3, 4):
    head = obj("Char%dMhHead" % char)
    uv_layer = head.data.uv_layers.active
    per_vert = {}
    for poly in head.data.polygons:
        for li, vi in zip(poly.loop_indices, poly.vertices):
            per_vert.setdefault(vi, tuple(uv_layer.data[li].uv))
    dump[str(char)] = [
        [round(v.co.x, 2), round(v.co.y, 2), round(v.co.z, 2),
         round(per_vert.get(i, (0.5, 0.5))[0], 4),
         round(per_vert.get(i, (0.5, 0.5))[1], 4)]
        for i, v in enumerate(head.data.vertices)]
with open(os.path.expanduser("~/workspace/game-tdm/tools/character_v24/head_uv_v32.json"), "w") as f:
    json.dump(dump, f)
print("HEAD UV DUMP", {k: len(v) for k, v in dump.items()})

for a in bpy.data.actions:
    a.use_fake_user = True
print("actions", len(bpy.data.actions))
bpy.ops.export_scene.gltf(
    filepath=DST, export_format='GLB', export_yup=True, export_apply=False,
    export_animations=True, export_animation_mode='ACTIONS',
    export_nla_strips=False, export_skins=True,
    export_all_influences=False, export_morph=False,
    export_cameras=False, export_lights=False)
print("V32 EXPORTED", DST, os.path.getsize(DST))
