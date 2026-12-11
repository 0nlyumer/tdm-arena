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
v2.6.0 face/hair round: per-character painted face materials (CharNFace,
gen_face_textures_v26.py) + skin tints, clump-built hair shells replacing
the cap-blob hair (sweep fringe / curls / ponytail+side strands / wavy),
shaped beard clumps for char2, torso armor-boundary envelope clamp +
Laplacian cleanup (spikes/pouch remnants).
Usage: blender -b --python blender_characters_v24.py -- in.glb out.glb
  in = tools/character_v24/soldier_pre_v24.glb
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
    "Char_HairBlack": (0.05, 0.04, 0.035),
    "Char_HairBrownLight": (0.30, 0.20, 0.13),
    # v2.6 per-character face (painted texture) + skin tint materials;
    # colours here are only fallbacks, character_look.gd owns the look
    "Char1Face": (0.88, 0.71, 0.60), "Char2Face": (0.81, 0.64, 0.51),
    "Char3Face": (0.91, 0.76, 0.66), "Char4Face": (0.90, 0.74, 0.63),
    "Char1Skin": (0.88, 0.71, 0.60), "Char2Skin": (0.81, 0.64, 0.51),
    "Char3Skin": (0.91, 0.76, 0.66), "Char4Skin": (0.90, 0.74, 0.63),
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
    if orig == "Soldier_Glass" and y > 176:
        return "Char%dFace" % char  # v2.6 painted face panel
    if y > 176:
        return "Char%dSkin" % char  # neck / ears area of main mesh
    if "Hand" in bone or orig == "Soldier_Skin":
        return "Char_Black" if char == 4 else "Char%dSkin" % char
    if "Arm" in bone or "Shoulder" in bone:
        if char == 1:  # short sleeve tee
            return "Char_TeeWhite" if ax < 34 else "Char%dSkin" % char
        if char == 4:  # 3/4 check sleeve
            return "Char_Check" if ax < 48 else "Char%dSkin" % char
        return TOP[char]
    if "Foot" in bone or "Toe" in bone or orig in ("Soldier_Shoes", "Soldier_Boots"):
        if char in (1, 3):
            return "Char_Leather" if y < 20 else PANTS[char]
        if char == 2:
            return "Char_SneakerDark" if y < 13 else PANTS[char]
        return "Char_SneakerWhite" if y < 13 else "Char%dSkin" % char
    if "Leg" in bone or y < 118:
        if char == 4:
            return "Char_Khaki" if y > 70 else "Char%dSkin" % char  # shorts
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
    planar = mat_name and ("Hair" in mat_name or "Beard" in mat_name)
    for poly in me.polygons:
        poly.use_smooth = True
        for i, li in enumerate(poly.loop_indices):
            if planar:  # v2.6: strand tex in head space, not per-face tiles
                co = verts[me.loops[li].vertex_index]
                uv.data[li].uv = ((co.x + co.z) / 7.0, co.y / 7.0)
            else:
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
    def sphere(self, mat, bone, center, radii, rot=(0, 0, 0), seg=14, rings=9):
        v, f = sphere_verts(center, radii, seg=seg, rings=rings, rot=rot)
        self.add(mat, bone, v, f)
    def cyl(self, mat, bone, center, radius, height, rot=(0, 0, 0), rz=None):
        v, f = cyl_verts(center, radius, height, rot=rot, rz=rz)
        self.add(mat, bone, v, f)
    def torus(self, mat, bone, center, R, r, rot=(0, 0, 0), scale=(1, 1, 1)):
        v, f = torus_verts(center, R, r, rot=rot, scale=scale)
        self.add(mat, bone, v, f)
    def clump(self, mat, bone, center, direction, length, width,
              taper=0.25):
        v, f = clump_verts(center, direction, length, width, taper)
        self.add(mat, bone, v, f)
    def build(self):
        for mat, (v, f, w) in self.parts.items():
            make_obj("Char%dDetail_%s" % (self.char, mat.replace("Char_", "")),
                     v, f, mat, w)

# ------------------------------------------------------------ v2.6 hair
import random as _random

def clump_verts(center, direction, length, width, taper=0.25, seg=7):
    """Tapered hair clump: ellipsoid rings along direction, fat at root."""
    c = Vector(center)
    u = Vector(direction).normalized()
    ref = Vector((0, 0, 1)) if abs(u.z) < 0.85 else Vector((1, 0, 0))
    v = u.cross(ref).normalized()
    w = u.cross(v).normalized()
    pts, faces = [], []
    rings = [(0.0, 0.55), (0.28, 1.0), (0.62, 0.82), (0.88, 0.45), (1.0, taper)]
    for t, rf in rings:
        cc = c + u * (length * (t - 0.18))
        for s in range(seg):
            th = math.tau * s / seg
            pts.append(cc + (v * math.cos(th) + w * math.sin(th)) * width * rf)
    for r in range(len(rings) - 1):
        for s in range(seg):
            a = r * seg + s
            b = r * seg + (s + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    return pts, faces

def hair_cap_verts(rx, ry, rz, cy, edge_front, edge_side, edge_back,
                   sweep=0.0, seg=28, rings=7):
    """Parametric hair shell over the head ellipsoid; hairline height
    varies front/side/back, sweep tilts the front hairline sideways."""
    pts, faces = [], []
    for r in range(rings + 1):
        t = r / rings
        for s in range(seg):
            a = math.tau * s / seg  # a=0 front (+z), a=pi back
            ca = math.cos(a)
            edge = edge_side + (edge_front - edge_side) * max(0.0, ca) \
                + (edge_back - edge_side) * max(0.0, -ca)
            edge += sweep * math.sin(a) * max(0.0, ca)
            p_edge = math.acos(max(-1.0, min(1.0, (edge - cy) / ry)))
            p = p_edge * (0.06 + 0.94 * t)
            pts.append(Vector((rx * math.sin(p) * math.sin(a),
                               cy + ry * math.cos(p),
                               rz * math.sin(p) * math.cos(a) - 0.4)))
    for r in range(rings):
        for s in range(seg):
            a0 = r * seg + s
            b0 = r * seg + (s + 1) % seg
            faces.append((a0, a0 + seg, b0 + seg, b0))
    return pts, faces

HAIR_MAT = {1: "Char_HairDark", 2: "Char_HairBlack",
            3: "Char_HairBrown", 4: "Char_HairBrownLight"}

def build_hair(d, char):
    """Sheet hair per character: 1 short styled sweep fringe, 2 short
    curls blending into beard, 3 hair under cap + side strands +
    ponytail volume, 4 wavy voluminous top. Head centre ~(0,194,0)cm."""
    mat = HAIR_MAT[char]
    rng = _random.Random(2600 + char)
    if char == 1:
        cap = (11.1, 13.0, 11.9, 194.2, 200.4, 193.2, 189.8)
    elif char == 2:
        cap = (11.3, 12.8, 12.0, 194.2, 200.7, 192.7, 189.5)
    elif char == 3:
        cap = (10.3, 12.2, 11.2, 194.2, 200.2, 190.8, 188.8)
    else:
        cap = (11.2, 13.3, 11.9, 194.2, 200.2, 193.0, 190.2)
    rx, ry, rz, cy = cap[0], cap[1], cap[2], cap[3]
    sweep = 1.1 if char == 1 else (-0.7 if char == 4 else 0.0)
    v, f = hair_cap_verts(*cap, sweep=sweep)
    d.add(mat, HEAD, v, f)

    def surf(a, p, out=0.0):
        return Vector(((rx + out) * math.sin(p) * math.sin(a),
                       cy + (ry + out) * math.cos(p),
                       (rz + out) * math.sin(p) * math.cos(a) - 0.4))

    if char == 2:
        # curls: small spheres packed over the cap, denser at sides/back
        for i in range(104):
            a = rng.uniform(0, math.tau)
            p = rng.uniform(0.15, 1.72)
            c = surf(a, p, out=rng.uniform(0.1, 0.9))
            if c.y < 202.0 and c.z > 4.5:
                continue  # keep forehead clear
            r = rng.uniform(1.1, 1.65)
            d.sphere(mat, HEAD, tuple(c), (r, r * 0.92, r), seg=9, rings=6)
        for i in range(13):
            a = -0.85 + i * (1.7 / 12.0)
            c = surf(a, 1.04, out=0.25)
            r = rng.uniform(1.05, 1.45)
            d.sphere(mat, HEAD, tuple(c), (r, r * 0.92, r), seg=9, rings=6)
        # sideburn-to-beard blend clumps
        for side in (-1, 1):
            for i in range(5):
                d.clump("Char_Beard", HEAD,
                        (side * (9.9 - i * 0.35), 193.5 - i * 1.5, 3.5 + i * 1.1),
                        (side * 0.18, -1, 0.30), 4.6, 1.55)
            # shaped jaw beard: clumps along the jaw arc + chin mass
            for i in range(6):
                t = i / 5.0
                x = side * (9.2 - t * 6.4)
                y = 188.6 - t * 3.4
                z = 6.5 + t * 6.2
                d.clump("Char_Beard", HEAD, (x, y, z),
                        (side * -0.22, -1, 0.34), 5.2 - t * 0.8, 1.85)
        for i in range(5):
            d.clump("Char_Beard", HEAD, ((i - 2) * 1.9, 184.6, 12.2),
                    ((i - 2) * 0.12, -1, 0.28), 4.4, 1.7)
        return
    if char == 3:
        # side strands in front of the ears, tapered, two layers
        for side in (-1, 1):
            for j, (xo, zo, ln) in enumerate([(9.7, 3.8, 11.5),
                                              (9.2, 5.6, 9.0),
                                              (10.0, 1.6, 12.5)]):
                d.clump(mat, HEAD, (side * xo, 196.5 - j * 0.7, zo),
                        (side * 0.10, -1, 0.16), ln, 1.35 - j * 0.18,
                        taper=0.12)
            # wispy strand escaping at the temple under the cap
            d.clump(mat, HEAD, (side * 8.6, 198.6, 6.8),
                    (side * 0.35, -1, 0.3), 6.5, 0.85, taper=0.1)
        # ponytail: thick root under cap, strand clumps, tapered tail
        for i, (yy, zz, r) in enumerate([(194, -12.2, 4.6), (186, -14.6, 4.9),
                                         (177, -15.6, 4.4), (168, -15.8, 3.8),
                                         (160, -15.4, 3.1), (153, -14.8, 2.4)]):
            bone = HEAD if i < 2 else SP2
            d.sphere(mat, bone, (0, yy, zz), (r, r * 1.45, r * 0.92), seg=11, rings=7)
            for xo in (-0.55, 0.0, 0.55):
                d.clump(mat, bone, (xo * r, yy + 2.5, zz - r * 0.55),
                        (xo * 0.35, -1, -0.10), 11.5, r * 0.42, taper=0.14)
        d.torus("Char_Black", HEAD, (0, 195.5, -11.6), 4.4, 1.45, (0.7, 0, 0))
        return
    # chars 1 + 4: directional clumps over the cap (sweep / wave)
    n = 84 if char == 1 else 72
    for i in range(n):
        a = rng.uniform(0, math.tau)
        p = rng.uniform(0.12, 1.55)
        c = surf(a, p, out=-0.35)
        if c.z > 6.0 and c.y < 201.5:
            continue  # front zone belongs to the fringe row only
        # flow: down the head, forward on top, sideways sweep for char1,
        # alternating wave for char4
        down = Vector((math.sin(a), -0.55, math.cos(a)))
        fwd = Vector((0, 0.10, 1)) if p < 0.85 else Vector((0, -0.3, 0.35))
        side_flow = Vector((0.85, 0, 0)) if char == 1 else \
            Vector((math.sin(a * 3.0) * 0.8, 0, 0))
        direction = down * 0.75 + fwd * 0.55 + side_flow * 0.5
        ln = rng.uniform(2.9, 4.2) if char == 1 else rng.uniform(3.4, 4.8)
        wd = rng.uniform(1.25, 1.65) if char == 1 else rng.uniform(1.35, 1.8)
        d.clump(mat, HEAD, tuple(c), tuple(direction), ln, wd, taper=0.16)
    # fringe row over the forehead (tips stay above the brows)
    for i in range(13):
        t = i / 12.0
        a = -0.82 + t * 1.64
        c = surf(a, 0.98, out=-0.1)
        c.y = max(c.y, 201.8 - abs(t - 0.5) * 1.4)
        sweep_x = 0.75 if char == 1 else math.sin(t * 9.0) * 0.55
        d.clump(mat, HEAD, tuple(c),
                (sweep_x + math.sin(a) * 0.4, -0.95, 0.38),
                2.7 if char == 1 else 3.1, 1.45, taper=0.35)
    # sideburns
    for side in (-1, 1):
        d.clump(mat, HEAD, (side * 10.85, 194.8, 0.4),
                (side * 0.08, -1, 0.10), 3.6, 0.9, taper=0.25)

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
        d.torus("Char_TeeWhite", NECK, (0, 171.8, 0), 8.8, 1.5, scale=(1, 0.7, 1.05))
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
        # ponytail + side strands: build_hair (v2.6)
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
    build_hair(d, char)  # v2.6 hair shells for every character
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
    # v2.6 torso armor-boundary cleanup: the proportional flatten above
    # still left spikes / pouch flaps where vest shells met clothing.
    # Clamp gear-material verts inside the clothing envelope (per-height
    # ellipse from Spine/Hips-bone non-gear verts), then Laplacian-smooth
    # the gear verts so boundary triangles cannot spike.
    gn0 = {g.index: g.name for g in main.vertex_groups}
    gear_frac = {}
    for v in me.vertices:
        mats_here = vfaces.get(v.index, [])
        gear_frac[v.index] = (sum(1 for m in mats_here if m in
                              ("Soldier_Armor", "Soldier_Elements",
                               "Soldier_Iron", "Soldier_Metal"))
                              / len(mats_here)) if mats_here else 0.0
    env = {}
    dom_bone = {}
    for v in me.vertices:
        dom_bone[v.index] = dominant_bone(main, main.data.vertices[v.index])
        if gear_frac[v.index] > 0.0 or not (88 < v.co.y < 184):
            continue
        bone = dom_bone[v.index]
        if not any(k in bone for k in ("Spine", "Hips", "Neck")):
            continue
        bkey = int(v.co.y // 4)
        e = env.setdefault(bkey, ([], []))
        e[0].append(abs(v.co.x))
        e[1].append(v.co.z)
    def _pct(vals, q):
        vals = sorted(vals)
        return vals[min(len(vals) - 1, int(q * len(vals)))] if vals else 0.0
    env = {k: (_pct(xs, 0.92) + 0.6, _pct(zs, 0.04), _pct(zs, 0.96))
           for k, (xs, zs) in env.items()}
    def envelope(y):
        bkey = int(y // 4)
        for dk in (0, -1, 1, -2, 2, -3, 3):
            if bkey + dk in env:
                rx, zmin, zmax = env[bkey + dk]
                return rx, (zmin + zmax) / 2.0, (zmax - zmin) / 2.0 + 0.6
        return 24.0, -2.0, 15.0
    clamped = 0
    for v in me.vertices:
        fr = gear_frac[v.index]
        x, y, z = v.co.x, v.co.y, v.co.z
        bone = dom_bone[v.index]
        if 98 < y < 184 and abs(x) < 42 and any(
                k in bone for k in ("Spine", "Hips", "Neck", "Shoulder")):
            # torso/hip/shoulder: gear shell inside clothing (0.90),
            # clothing-material pouch remnants to the surface (0.97);
            # percentile envelope so the pouch itself cannot widen it
            rx, zc, rz = envelope(y)
            q = (x / rx) ** 2 + ((z - zc) / rz) ** 2
            target = 0.90 if fr >= 0.5 else 0.97
            if q > target * target:
                k = target / math.sqrt(q)
                if fr < 0.5 and fr > 0.0:
                    k = 1.0 - (1.0 - k) * min(1.0, fr * 1.6 + 0.35)
                v.co.x = x * k
                v.co.z = zc + (z - zc) * k
                clamped += 1
        elif fr > 0.0 and 108 < y < 178 and abs(x) > 23 and (
                "Arm" in bone or "Shoulder" in bone):
            # elbow/forearm armor remnants: clamp to the arm cylinder
            side = 1.0 if x >= 0 else -1.0
            xc = side * (22.5 + max(0.0, 168 - y) * 0.80)
            dx, dz = x - xc, z + 2.0
            q = (dx / 9.2) ** 2 + (dz / 9.2) ** 2
            if q > 0.81:
                k = 0.90 / math.sqrt(q)
                v.co.x = xc + dx * k
                v.co.z = -2.0 + dz * k
                clamped += 1
        elif fr > 0.4 and 58 < y <= 98 and abs(x) > 4:
            # thigh pouch remnants
            side = 1.0 if x >= 0 else -1.0
            dx = x - side * 13.2
            q = (dx / 11.5) ** 2 + (z / 11.5) ** 2
            if q > 1.0:
                k = 1.0 / math.sqrt(q)
                v.co.x = side * 13.2 + dx * k
                v.co.z = z * k
                clamped += 1
    nbrs = {}
    for e in me.edges:
        nbrs.setdefault(e.vertices[0], []).append(e.vertices[1])
        nbrs.setdefault(e.vertices[1], []).append(e.vertices[0])
    for _ in range(3):
        moved = {}
        for v in me.vertices:
            fr = gear_frac[v.index]
            if not (58 < v.co.y < 184):
                continue
            if fr <= 0.0 and not (98 < v.co.y < 145 and abs(v.co.x) > 16):
                continue
            fr = max(fr, 0.45)
            ns = nbrs.get(v.index, [])
            if not ns:
                continue
            avg = sum((me.vertices[i].co for i in ns),
                      me.vertices[ns[0]].co * 0) / len(ns)
            moved[v.index] = v.co + (avg - v.co) * (0.52 * min(1.0, fr * 1.5))
        for idx, co in moved.items():
            me.vertices[idx].co = co
    print("CHAR", char, "torso-clamped verts", clamped)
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
    skin_mat = "Char%dSkin" % char
    duplicate("SoldierHeadShell", "Char%dHeadShell" % char, char, skin_mat)
    nose = duplicate("SoldierNose", "Char%dNose" % char, char, skin_mat)
    if nose:  # female narrower nose, char2 broader (sheet reads)
        nf = {1: 0.95, 2: 1.12, 3: 0.82, 4: 0.92}[char]
        for v in nose.data.vertices:
            v.co.x *= nf
        nose.data.update()
    duplicate("SoldierEarL", "Char%dEarL" % char, char, skin_mat)
    duplicate("SoldierEarR", "Char%dEarR" % char, char, skin_mat)
    hair_mat = HAIR_MAT[char]
    # brows shaped per sheet: 1 strong, 2 thick, 3 thin arched, 4 soft
    brow_scale = {1: (0.98, 0.78), 2: (1.02, 0.98), 3: (0.95, 0.5),
                  4: (0.98, 0.68)}[char]
    for src_name, dst_name in [("SoldierBrowL", "Char%dBrowL" % char),
                               ("SoldierBrowR", "Char%dBrowR" % char)]:
        brow = duplicate(src_name, dst_name, char, hair_mat)
        if brow:
            cx = sum(v.co.x for v in brow.data.vertices) / len(brow.data.vertices)
            for v in brow.data.vertices:
                v.co.x = cx + (v.co.x - cx) * brow_scale[0]
                v.co.y = 197.45 + (v.co.y - 197.45) * brow_scale[1] \
                    + (0.55 if char == 3 else 0.0) \
                    + (abs(v.co.x) - 3.6) * (0.10 if char == 3 else 0.02)
                v.co.z += 0.05
            brow.data.update()
    # v2.6: hair is build_hair() clump shells in details(), the old
    # SoldierHairTop/SoldierHair cap-blob duplicates are gone.
    # char1: light stubble only (sheet) — no beard shell, clean jaw
    if char == 2:
        duplicate("SoldierBeard", "Char2Beard", char, "Char_Beard",
                  extra_scale=1.05)
        duplicate("SoldierMoustacheL", "Char2MoustacheL", char, "Char_Beard")
        duplicate("SoldierMoustacheR", "Char2MoustacheR", char, "Char_Beard")
    if char == 3:
        duplicate("SoldierCap", "Char3Cap", char, "Char_Black",
                  extra_scale=1.03)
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
