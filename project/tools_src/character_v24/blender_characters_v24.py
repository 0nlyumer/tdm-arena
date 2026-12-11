"""TDM Arena v2.4.0 — 4 approved normal player characters (Blender headless).

Omer-approved sheets (reference/char-sheet-1..4):
  Char1 handsome, white tee + blue jeans + brown boots, short dark hair, stubble
  Char2 heavier bearded, black hoodie + olive cargo + dark sneakers, curly hair
  Char3 female, black cap + ponytail, olive quilted bomber over white tee,
        navy pants + brown boots
  Char4 slim, black/white check open shirt over black tee, khaki cargo shorts,
        fingerless gloves, neck mask, white/black sneakers

Method: duplicate the existing rigged body mesh per character (same skeleton,
bone names, skin weights, UVs, all 50 mocap clips keep working), reshape
bind-pose vertices per build (slim / heavy / female / slim), flatten the
soldier vest/pouch shells into the torso, reassign face materials by body
region to clothing materials (painted textures in character_look.gd), and add
skinned detail shells (hood, kangaroo/cargo pockets, ponytail, mask, cuffs,
laces, soles...). character_look.gd toggles CharN* visibility per look.

Mesh local space: centimetres, x right, y up, z front (A-pose).
Usage: blender -b --python blender_characters_v24.py -- in.glb out.glb
"""
import bpy, sys, math
from mathutils import Vector, Euler

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST = argv[0], argv[1]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
for o in list(bpy.context.scene.objects):
    if o.name.startswith("Icosphere"):
        bpy.data.objects.remove(o, do_unlink=True)

arm = [o for o in bpy.context.scene.objects if o.type == 'ARMATURE'][0]
main = bpy.data.objects['BamenMilitarySoldierMesh']

# ------------------------------------------------------------ materials
MAT_COLORS = {
    "Char_TeeWhite": (0.95, 0.95, 0.93), "Char_TeeBlack": (0.05, 0.05, 0.06),
    "Char_Denim": (0.16, 0.27, 0.48), "Char_DenimDark": (0.11, 0.19, 0.36),
    "Char_Hoodie": (0.06, 0.06, 0.07), "Char_CargoOlive": (0.30, 0.34, 0.20),
    "Char_Quilt": (0.32, 0.36, 0.22), "Char_Navy": (0.10, 0.14, 0.26),
    "Char_Check": (0.85, 0.85, 0.85), "Char_Khaki": (0.62, 0.55, 0.40),
    "Char_Leather": (0.36, 0.22, 0.13), "Char_Sole": (0.75, 0.74, 0.72),
    "Char_SneakerDark": (0.13, 0.13, 0.15), "Char_SneakerWhite": (0.92, 0.92, 0.90),
    "Char_Black": (0.04, 0.04, 0.05), "Char_Skin": (0.80, 0.60, 0.46),
    "Char_HairDark": (0.10, 0.07, 0.05), "Char_HairBrown": (0.22, 0.14, 0.09),
    "Char_Beard": (0.09, 0.06, 0.04),
}
MATS = {}
for name, col in MAT_COLORS.items():
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*col, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.9
    MATS[name] = m

# ------------------------------------------------------------ build params
# torso/waist/arm/leg/hip/head width factors vs the heavy soldier base,
# belly/chest forward push (cm), hair scale
BUILDS = {
    1: dict(torso=0.90, waist=0.85, arm=0.80, leg=0.87, hip=0.89, head=0.97,
            belly=0.0, chest=0.6, hair=0.99),
    2: dict(torso=1.09, waist=1.12, arm=1.05, leg=1.03, hip=1.07, head=1.02,
            belly=3.2, chest=0.8, hair=1.06),
    3: dict(torso=0.83, waist=0.74, arm=0.74, leg=0.83, hip=0.99, head=0.93,
            belly=-0.6, chest=2.0, hair=0.96),
    4: dict(torso=0.83, waist=0.79, arm=0.74, leg=0.79, hip=0.85, head=0.96,
            belly=-0.4, chest=0.2, hair=1.02),
}

def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)

def band(y, lo, hi, feather=10.0):
    return smooth((y - (lo - feather)) / feather) * (1 - smooth((y - hi) / feather))

def reshape(p, b):
    """Scale a bind-pose vertex (cm) toward its region axis per build."""
    x, y, z = p.x, p.y, p.z
    ax = abs(x)
    side = 1.0 if x >= 0 else -1.0
    # head / neck
    if y > 176:
        f = b['head']
        jaw = 1.0
        if b is BUILDS[3] and y < 190:  # female narrower jaw/chin
            jaw = 0.90
        x *= f * jaw
        z = -1.0 + (z + 1.0) * (0.97 if b is BUILDS[3] else 1.0)
        return Vector((x, y, z))
    # arms: A-pose diagonal, centre line x_c(y)
    if ax > 23 and 108 < y < 178:
        xc = 22.5 + max(0.0, 168 - y) * 0.80
        f = b['arm']
        x = side * xc + (x - side * xc) * f
        z = -2.0 + (z + 2.0) * f
        return Vector((x, y, z))
    # legs / feet
    if y < 120 and ax > 2:
        f = b['leg'] if y < 104 else b['hip']
        # blend hip->leg between y 104..120 handled by caller smoothness below
        xc = 13.2
        x = side * xc + (x - side * xc) * f
        if y > 14:  # keep shoe length, slim width only
            z = -1.0 + (z + 1.0) * (0.92 + 0.08 * f)
        return Vector((x, y, z))
    # torso: waist factor low, torso factor at chest/shoulders
    t = smooth((y - 126) / 34.0)
    f = b['waist'] * (1 - t) + b['torso'] * t
    if y >= 120:
        f = b['hip'] * (1 - smooth((y - 118) / 16.0)) + f * smooth((y - 118) / 16.0) \
            if y < 140 else f
    x *= f
    z = -2.0 + (z + 2.0) * (0.55 + 0.45 * f)
    # belly / chest forward push on the front surface
    if z > 4:
        z += b['belly'] * band(y, 122, 146, 12) * smooth((z - 4) / 10.0)
        z += b['chest'] * band(y, 148, 168, 10) * smooth((z - 4) / 10.0)
    return Vector((x, y, z))

def dominant_bone(obj, v):
    if not v.groups:
        return '?'
    gn = {g.index: g.name for g in obj.vertex_groups}
    return gn[max(v.groups, key=lambda g: g.weight).group]

# ------------------------------------------------------------ clothing map
TOP = {1: "Char_TeeWhite", 2: "Char_Hoodie", 3: "Char_Quilt", 4: "Char_Check"}
PANTS = {1: "Char_Denim", 2: "Char_CargoOlive", 3: "Char_Navy", 4: "Char_Khaki"}

def clothing_material(char, bone, c, orig):
    """c = face centroid (pre-reshape cm). Returns material name."""
    x, y, z = c.x, c.y, c.z
    ax = abs(x)
    if orig in ("Soldier_Glass", "Soldier_Flesh") and y > 176:
        return orig  # face
    if y > 176:
        return "Char_Skin"  # neck / ears area of main mesh
    if "Hand" in bone or orig == "Soldier_Skin":
        return "Char_Black" if char == 4 else "Char_Skin"  # fingerless gloves
    if "Arm" in bone or "Shoulder" in bone:
        if char == 1:  # short sleeve tee
            return "Char_TeeWhite" if ax < 34 else "Char_Skin"
        if char == 4:  # 3/4 check sleeve
            return "Char_Check" if ax < 48 else "Char_Skin"
        return TOP[char]
    if "Foot" in bone or "Toe" in bone or orig in ("Soldier_Shoes", "Soldier_Boots"):
        if char in (1, 3):
            return "Char_Leather" if y < 20 else PANTS[char]
        if char == 2:
            return "Char_SneakerDark" if y < 13 else PANTS[char]
        return "Char_SneakerWhite" if y < 13 else "Char_Skin"
    if "Leg" in bone or y < 118:
        if char == 4:
            return "Char_Khaki" if y > 70 else "Char_Skin"  # shorts + bare calves
        return PANTS[char]
    # torso
    if char == 3 and z > 7 and ax < 9.5 and y > 124:
        return "Char_TeeWhite"  # open bomber over white tee
    if char == 4 and z > 7 and ax < 9.5 and y > 120:
        return "Char_TeeBlack"  # open check shirt over black tee
    if char == 1 and y < 121:
        return "Char_DenimDark"  # jeans waistband line under tee hem
    return TOP[char]

# ------------------------------------------------------------ detail shells
def make_obj(name, verts, faces, mat_name, weights):
    me = bpy.data.meshes.new(name + "Mesh")
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.update()
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        poly.use_smooth = True
        for i, li in enumerate(poly.loop_indices):
            uv.data[li].uv = ((i % 2) * 1.0, (i // 2) * 1.0)
    if mat_name:
        me.materials.append(MATS[mat_name])
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.matrix_world = main.matrix_world.copy()
    for bone in set(weights):
        ob.vertex_groups.new(name=bone)
    for i, bone in enumerate(weights):
        ob.vertex_groups[bone].add([i], 1.0, 'REPLACE')
    mod = ob.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm
    return ob

def box_verts(center, size, rot=(0, 0, 0)):
    cx, cy, cz = center
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    pts = [Vector((sx * hx, sy * hy, sz * hz))
           for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    e = Euler(rot, 'XYZ')
    pts = [Vector((cx, cy, cz)) + (e.to_matrix() @ p) for p in pts]
    faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1),
             (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    return pts, faces

def sphere_verts(center, radii, seg=14, rings=9, rot=(0, 0, 0)):
    pts, faces = [], []
    e = Euler(rot, 'XYZ')
    for r in range(rings + 1):
        phi = math.pi * r / rings
        for s in range(seg):
            th = math.tau * s / seg
            p = Vector((radii[0] * math.sin(phi) * math.sin(th),
                        radii[1] * math.cos(phi),
                        radii[2] * math.sin(phi) * math.cos(th)))
            pts.append(Vector(center) + (e.to_matrix() @ p))
    for r in range(rings):
        for s in range(seg):
            a = r * seg + s
            b = r * seg + (s + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    return pts, faces

def cyl_verts(center, radius, height, seg=12, rot=(0, 0, 0), rz=None):
    pts, faces = [], []
    e = Euler(rot, 'XYZ')
    for yy in (-height / 2, height / 2):
        for s in range(seg):
            th = math.tau * s / seg
            p = Vector((radius * math.sin(th), yy, (rz or radius) * math.cos(th)))
            pts.append(Vector(center) + (e.to_matrix() @ p))
    for s in range(seg):
        a, b = s, (s + 1) % seg
        faces.append((a, b, b + seg, a + seg))
    return pts, faces

def torus_verts(center, R, r, seg=18, rseg=8, rot=(0, 0, 0), scale=(1, 1, 1)):
    pts, faces = [], []
    e = Euler(rot, 'XYZ')
    for i in range(seg):
        th = math.tau * i / seg
        for j in range(rseg):
            ph = math.tau * j / rseg
            p = Vector(((R + r * math.cos(ph)) * math.sin(th) * scale[0],
                        r * math.sin(ph) * scale[1],
                        (R + r * math.cos(ph)) * math.cos(th) * scale[2]))
            pts.append(Vector(center) + (e.to_matrix() @ p))
    for i in range(seg):
        for j in range(rseg):
            a = i * rseg + j
            b = ((i + 1) % seg) * rseg + j
            faces.append((a, b, b + (j + 1) % rseg - j, a + (j + 1) % rseg - j))
    # fix wrap faces
    faces = []
    for i in range(seg):
        for j in range(rseg):
            a = i * rseg + j
            b = ((i + 1) % seg) * rseg + j
            a2 = i * rseg + (j + 1) % rseg
            b2 = ((i + 1) % seg) * rseg + (j + 1) % rseg
            faces.append((a, b, b2, a2))
    return pts, faces

class Detail:
    """Collects detail shells for one character into one object per material."""
    def __init__(self, char):
        self.char = char
        self.parts = {}  # mat -> (verts, faces, weights)
    def add(self, mat, bone, verts, faces):
        v, f, w = self.parts.setdefault(mat, ([], [], []))
        off = len(v)
        v.extend(verts)
        f.extend([tuple(i + off for i in fc) for fc in faces])
        w.extend([bone] * len(verts))
    def box(self, mat, bone, center, size, rot=(0, 0, 0)):
        v, f = box_verts(center, size, rot)
        self.add(mat, bone, v, f)
    def sphere(self, mat, bone, center, radii, rot=(0, 0, 0)):
        v, f = sphere_verts(center, radii, rot=rot)
        self.add(mat, bone, v, f)
    def cyl(self, mat, bone, center, radius, height, rot=(0, 0, 0), rz=None):
        v, f = cyl_verts(center, radius, height, rot=rot, rz=rz)
        self.add(mat, bone, v, f)
    def torus(self, mat, bone, center, R, r, rot=(0, 0, 0), scale=(1, 1, 1)):
        v, f = torus_verts(center, R, r, rot=rot, scale=scale)
        self.add(mat, bone, v, f)
    def build(self):
        for mat, (v, f, w) in self.parts.items():
            make_obj("Char%dDetail_%s" % (self.char, mat.replace("Char_", "")),
                     v, f, mat, w)

SP = "mixamorig:Spine"; SP1 = "mixamorig:Spine1"; SP2 = "mixamorig:Spine2"
HIPS = "mixamorig:Hips"; HEAD = "mixamorig:Head"; NECK = "mixamorig:Neck"

def details(char, b):
    d = Detail(char)
    tw = b['torso']; ww = b['waist']; lw = b['leg']
    for side in (-1, 1):
        sname = "Left" if side > 0 else "Right"
        upleg = "mixamorig:%sUpLeg" % sname
        leg = "mixamorig:%sLeg" % sname
        foot = "mixamorig:%sFoot" % sname
        arm_b = "mixamorig:%sArm" % sname
        fore = "mixamorig:%sForeArm" % sname
        lx = side * 13.2
        if char == 1:
            # jeans front + back pockets, waistband button area
            # jeans pockets are in the denim shading; shell boxes read as pouches
            # boot laces + sole
            for i in range(4):
                d.box("Char_Black", foot, (lx, 6 + i * 2.6, 14.5 - i * 1.8),
                      (6.5, 1.2, 1.4), (0.5, 0, 0))
            d.box("Char_Black", foot, (lx, 0.9, 5), (13.5, 2.0, 27))
            # tee sleeve cuff ring (upper arm, A-pose angle)
            d.torus("Char_TeeWhite", arm_b, (side * 33, 157, -2), 8.6, 1.7,
                    (0, 0, side * 0.72))
        if char == 2:
            # cargo thigh pocket + flap + strap (outer thigh)
            px = side * (13.2 + 10.5 * lw)
            d.box("Char_CargoOlive", upleg, (px, 88, 2), (5.5, 24, 19))
            d.box("Char_CargoOlive", upleg, (px + side * 0.8, 99, 2), (6.5, 7, 20))
            d.box("Char_Black", upleg, (px + side * 3.0, 90, 2), (1.4, 14, 3.5))
            # ankle strap + sneaker sole (light) + toe cap
            d.box("Char_Sole", foot, (lx, 1.1, 5), (14.5, 2.6, 28))
            d.box("Char_SneakerDark", foot, (lx, 5.5, 17), (14.5, 6, 13), (0.15, 0, 0))
            # hoodie sleeve patch
            d.box("Char_Black", arm_b, (side * 31, 160, 4), (3, 9, 10),
                  (0, side * 0.5, side * 0.6))
            # drawstrings
            d.cyl("Char_Black", SP2, (side * 4.5, 157, 22.0), 0.85, 15,
                  (0.12, 0, side * 0.06))
        if char == 3:
            # navy cargo side pocket, belt, boot laces/sole, jacket cuff
            px = side * (13.2 + 8.6 * lw)
            d.box("Char_Navy", upleg, (px - side * 2.6, 86, 1), (2.6, 15, 12))
            for i in range(4):
                d.box("Char_Black", foot, (lx, 6 + i * 2.6, 13.5 - i * 1.8),
                      (6, 1.2, 1.4), (0.5, 0, 0))
            d.box("Char_Black", foot, (lx, 0.9, 5), (13, 2.0, 26))
            d.torus("Char_Quilt", fore, (side * 52, 132, -1), 6.4, 1.6,
                    (0, 0, side * 0.72))
            # jacket zipper teeth strip beside tee panel
            d.box("Char_Black", SP1, (side * 10.5 * tw, 146, 15.5), (1.8, 42, 1.6),
                  (0.06, side * -0.18, 0))
        if char == 4:
            # shorts cargo pocket + flap, sneaker sole + side stripe
            px = side * (13.2 + 9.2 * lw)
            d.box("Char_Khaki", upleg, (px - side * 1.2, 82, 1), (4, 15, 14))
            d.box("Char_Khaki", upleg, (px - side * 0.8, 90.5, 1), (5, 5, 15))
            d.box("Char_Black", upleg, (px + side * 3.1, 86, 1), (1.4, 3, 3))
            d.box("Char_Sole", foot, (lx, 1.1, 5), (14, 2.6, 28))
            d.box("Char_Black", foot, (side * 19.8, 6, 7), (1.8, 5, 20),
                  (0, 0, side * 0.1))
            d.box("Char_Black", foot, (lx, 6.5, 18.5), (13, 5.5, 9), (0.2, 0, 0))
            # check chest pocket
            d.box("Char_Check", SP2, (side * 14.5 * tw, 158, 14.5), (10, 11, 2.4),
                  (0.08, side * -0.3, 0))
            # rolled 3/4 sleeve cuff
            d.torus("Char_Check", fore, (side * 47, 138, -1.5), 7.0, 1.9,
                    (0, 0, side * 0.72))
    if char == 1:
        d.torus("Char_TeeWhite", NECK, (0, 172.5, 0), 7.2, 1.3, scale=(1, 0.7, 1.05))
        d.torus("Char_DenimDark", HIPS, (0, 117, 0), 16.5, 2.6,
                scale=(1.12 * ww, 0.75, 0.95))
    if char == 2:
        # hood resting behind neck + neck roll
        d.sphere("Char_Hoodie", SP2, (0, 166, -17), (13, 11, 8))
        d.torus("Char_Hoodie", NECK, (0, 172, -2), 9.8, 2.9, scale=(1.1, 0.8, 1.1))
        # kangaroo pocket
        d.box("Char_Hoodie", SP, (0, 128, 19.5), (30 * ww, 17, 6), (0.12, 0, 0))
        d.box("Char_Black", SP, (0, 119.5, 18), (34 * ww, 4.5, 7))
    if char == 3:
        # ponytail: tapered stack behind head
        for i, (yy, zz, r) in enumerate([(192, -13, 5.2), (182, -15.5, 5.6),
                                         (170, -16.5, 5.0), (158, -16, 4.2),
                                         (148, -15, 3.2)]):
            d.sphere("Char_HairBrown", HEAD if i < 2 else SP2, (0, yy, zz),
                     (r, r * 1.5, r))
        d.torus("Char_Black", HEAD, (0, 194, -11.5), 4.6, 1.5, (0.7, 0, 0))
        # side hair strands in front of ears
        for side in (-1, 1):
            d.box("Char_HairBrown", HEAD, (side * 10.0, 189, 2), (2.4, 12, 3.6),
                  (0.1, 0, side * 0.08))
        # ribbed jacket hem + belt + buckle
        d.torus("Char_Quilt", HIPS, (0, 122, 0), 16.0, 3.0,
                scale=(1.1 * ww, 0.8, 0.95))
        d.torus("Char_Black", HIPS, (0, 116.5, 0), 15.5, 2.2,
                scale=(1.12 * ww, 0.7, 0.95))
        d.box("Char_Sole", HIPS, (0, 116.5, 14.5), (7, 4.5, 1.8))
        d.torus("Char_Quilt", NECK, (0, 172, -1), 8.2, 2.0, scale=(1.05, 0.75, 1.05))
    if char == 4:
        # black mask hanging at neck front + strap + back hood lump
        d.box("Char_Black", SP2, (0, 167, 14.5), (13, 10, 2.8), (0.28, 0, 0))
        d.torus("Char_Black", NECK, (0, 173, 0), 7.8, 0.9, scale=(1, 0.8, 1.05))
        d.sphere("Char_Black", SP2, (0, 169, -14.5), (11, 8, 6))
        d.torus("Char_Khaki", HIPS, (0, 116, 0), 15.5, 2.8,
                scale=(1.1 * ww, 0.8, 0.95))
    d.build()

# ------------------------------------------------------------ duplicate parts
def duplicate(src_name, new_name, char, mat_name=None, extra_scale=1.0,
              y_shift=0.0):
    src = bpy.data.objects.get(src_name)
    if src is None:
        print("MISSING", src_name)
        return None
    ob = src.copy()
    ob.data = src.data.copy()
    ob.name = new_name
    ob.data.name = new_name + "Mesh"
    bpy.context.scene.collection.objects.link(ob)
    b = BUILDS[char]
    for v in ob.data.vertices:
        p = reshape(Vector(v.co), b)
        if extra_scale != 1.0 and p.y > 170:  # hair/beard volume around head
            c = Vector((0, 194, 0))
            p = c + (p - c) * extra_scale
        p.y += y_shift
        v.co = p
    if mat_name:
        ob.data.materials.clear()
        ob.data.materials.append(MATS[mat_name])
    ob.data.update()
    return ob

for char in (1, 2, 3, 4):
    b = BUILDS[char]
    body = duplicate("BamenMilitarySoldierMesh", "Char%dBody" % char, char)
    me = body.data
    # append clothing materials, remember indices
    mat_idx = {}
    for name in MATS:
        mat_idx[name] = len(me.materials)
        me.materials.append(MATS[name])
    orig_names = [m.name if m else '?' for m in main.data.materials]
    # flatten soldier vest/pouch/pad shells into the torso before reshape
    # (duplicate() already reshaped; flatten in reshaped space)
    vfaces = {}
    for p in main.data.polygons:
        for vi in p.vertices:
            vfaces.setdefault(vi, []).append(orig_names[p.material_index])
    for v in me.vertices:
        mats_here = vfaces.get(v.index, [])
        if not mats_here:
            continue
        gear = sum(1 for m in mats_here if m in
                   ("Soldier_Armor", "Soldier_Elements", "Soldier_Iron",
                    "Soldier_Metal"))
        frac = gear / len(mats_here)
        if frac > 0 and v.co.y > 95:
            # proportional flatten: boundary verts move less (no spikes)
            v.co.x *= 1.0 - 0.24 * frac
            v.co.z = -2.0 + (v.co.z + 2.0) * (1.0 - 0.28 * frac)
        # soldier thigh/hip pouches (Elements) collapse into the leg
        if "Soldier_Elements" in mats_here and v.co.y < 128 and abs(v.co.x) > 13:
            side = 1.0 if v.co.x >= 0 else -1.0
            v.co.x = side * 13.0 + (v.co.x - side * 13.0) * 0.38
            v.co.z *= 0.55
    # clothing material per face (centroid from ORIGINAL mesh)
    gn = {g.index: g.name for g in main.vertex_groups}
    for p, op in zip(me.polygons, main.data.polygons):
        vs = [main.data.vertices[i] for i in op.vertices]
        c = sum((Vector(v.co) for v in vs), Vector()) / len(vs)
        bone = dominant_bone(main, vs[0])
        name = clothing_material(char, bone, c, orig_names[op.material_index])
        if name in mat_idx:
            p.material_index = mat_idx[name]
        # else keep original Soldier_Glass/Flesh index
    me.update()

    # head parts (own copies; originals hide when a character is active)
    duplicate("SoldierHeadShell", "Char%dHeadShell" % char, char, "Char_Skin")
    duplicate("SoldierNose", "Char%dNose" % char, char, "Char_Skin")
    duplicate("SoldierEarL", "Char%dEarL" % char, char, "Char_Skin")
    duplicate("SoldierEarR", "Char%dEarR" % char, char, "Char_Skin")
    hair_mat = "Char_HairDark" if char in (1, 2) else "Char_HairBrown"
    duplicate("SoldierBrowL", "Char%dBrowL" % char, char, hair_mat)
    duplicate("SoldierBrowR", "Char%dBrowR" % char, char, hair_mat)
    if char != 3:  # female wears cap + ponytail instead of hair shell
        duplicate("SoldierHairTop", "Char%dHair" % char, char, hair_mat,
                  extra_scale=b['hair'])
        duplicate("SoldierHair", "Char%dHairSide" % char, char, hair_mat,
                  extra_scale=b['hair'])
    # char1: light stubble only (sheet) — no beard shell, clean jaw
    if char == 2:
        duplicate("SoldierBeard", "Char2Beard", char, "Char_Beard",
                  extra_scale=1.07)
        duplicate("SoldierMoustacheL", "Char2MoustacheL", char, "Char_Beard")
        duplicate("SoldierMoustacheR", "Char2MoustacheR", char, "Char_Beard")
    if char == 3:
        duplicate("SoldierCap", "Char3Cap", char, "Char_Black",
                  extra_scale=1.02)
    if char in (3, 4):
        jacket_mat = "Char_Quilt" if char == 3 else "Char_Check"
        tee_mat = "Char_TeeWhite" if char == 3 else "Char_TeeBlack"
        # open front is painted by torso material regions; tee panel adds depth
        duplicate("TeePanel", "Char%dTee" % char, char, tee_mat)
    # boots: main-mesh leather below the ankle (pants over the shaft, per sheets)
    if char == 4:
        duplicate("GloveDetailL", "Char4GloveL", char, "Char_Black")
        duplicate("GloveDetailR", "Char4GloveR", char, "Char_Black")
    details(char, b)
    print("CHAR", char, "built")

for a in bpy.data.actions:
    if a.name.endswith("_BamenMilitarySoldierRig"):
        a.name = a.name[:-len("_BamenMilitarySoldierRig")]
    a.use_fake_user = True
print("actions", len(bpy.data.actions))
print("mesh objects", len([o for o in bpy.context.scene.objects
                           if o.type == 'MESH']))
bpy.ops.export_scene.gltf(
    filepath=DST, export_format='GLB', export_yup=True, export_apply=False,
    export_animations=True, export_animation_mode='ACTIONS',
    export_nla_strips=False, export_skins=True,
    export_all_influences=False, export_morph=False,
    export_cameras=False, export_lights=False)
print("V24 EXPORTED", DST)
