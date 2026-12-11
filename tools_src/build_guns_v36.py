# TDM Arena v3.6 guns part 1 — own procedural models (no ripped assets).
# Unified metre scale: 1 unit = 1 m, +X = muzzle, Z up (Blender) ->
# glTF/Godot +X muzzle, +Y up. view_scale = 1.0 for these guns.
# Run: tools/blender -b --factory-startup -noaudio --python tools_src/build_guns_v36.py -- viper|bear|wasp|all
import bpy, bmesh, math, os, random, sys
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "project/assets/models_v03")
random.seed(36)
PARTS = []  # (obj, group)

def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    PARTS.clear()

# ---------- procedural textures (own, painted in code) ----------
def make_tex(name, base, vary, wood=False):
    S = 160
    img = bpy.data.images.new(name, S, S)
    px = []
    for y in range(S):
        for x in range(S):
            n = random.random() * vary
            if wood:
                g = 0.5 + 0.5 * math.sin((x * 0.55) + 6.0 * math.sin(y * 0.045) + random.random() * 2.0)
                f = 0.82 + 0.26 * g
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
            else:
                f = 1.0 - vary / 2 + n
                # faint scratches / wear streaks
                if (x * 7 + y * 13) % 211 == 0:
                    f *= 1.35
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
            px += [min(r, 1), min(gg, 1), min(b, 1), 1.0]
    img.pixels = px
    img.pack()
    return img

MATS = {}
def mat(name, color, rough=0.6, metal=0.0, tex=None, emit=None):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if tex:
        t = m.node_tree.nodes.new("ShaderNodeTexImage")
        t.image = tex
        t.extension = 'REPEAT'
        m.node_tree.links.new(t.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = (*color, 1)
    if emit:
        bsdf.inputs["Emission Color"].default_value = (*emit, 1)
        bsdf.inputs["Emission Strength"].default_value = 2.0
    MATS[name] = m
    return m

def setup_mats():
    MATS.clear()
    metal_tex = make_tex("tex_metal", (0.16, 0.17, 0.19), 0.35)
    poly_tex = make_tex("tex_poly", (0.10, 0.10, 0.11), 0.30)
    wood_tex = make_tex("tex_wood", (0.30, 0.16, 0.075), 0.2, wood=True)
    mat("GunMetalDark", None, 0.42, 0.85, metal_tex)
    mat("GunMetalMid", (0.12, 0.13, 0.15), 0.5, 0.8)
    mat("GunPolymer", None, 0.82, 0.0, poly_tex)
    mat("GunPolymerGrey", (0.20, 0.21, 0.22), 0.85, 0.0)
    mat("GunWood", None, 0.68, 0.0, wood_tex)
    mat("GunBakelite", (0.07, 0.028, 0.014), 0.6, 0.0)
    mat("GunMagSteel", (0.075, 0.08, 0.09), 0.48, 0.75)
    mat("GunRubber", (0.05, 0.05, 0.06), 0.95, 0.0)
    mat("GunLensRed", (0.25, 0.02, 0.02), 0.25, 0.0, emit=(1, 0.08, 0.05))
    mat("GunLensDark", (0.04, 0.06, 0.08), 0.15, 0.4)

M = lambda n: MATS[n]

def finish(obj, material, group="body", bevel=0.0025):
    if material:
        obj.data.materials.append(material)
    if bevel > 0:
        mod = obj.modifiers.new("bev", 'BEVEL')
        mod.width = bevel
        mod.segments = 1
        bpy.context.view_layer.objects.active = obj
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except Exception:
            obj.modifiers.remove(mod)
    # box-mapping UVs from world coords (repeat texture)
    me = obj.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uv = me.uv_layers.active.data
    mw = obj.matrix_world
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            v = mw @ me.vertices[me.loops[li].vertex_index].co
            a, b = [v[i] for i in range(3) if i != ax]
            uv[li].uv = (a * 6.0, b * 6.0)
    PARTS.append((obj, group))
    return obj

def box(name, cx, cz, sx, sz, width, material, group="body", cy=0.0, rot_y=0.0, bevel=0.0025):
    bpy.ops.mesh.primitive_cube_add(location=(cx, cy, cz))
    o = bpy.context.active_object
    o.name = name
    o.dimensions = (sx, width, sz)
    o.rotation_euler = (0, rot_y, 0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, material, group, min(bevel, min(sx, sz, width) * 0.3))

def cyl_x(name, x1, x2, r, material, group="body", cz=0.0, cy=0.0, verts=20):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=abs(x2 - x1),
                                        location=((x1 + x2) / 2, cy, cz),
                                        rotation=(0, math.radians(90), 0))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def cyl_y(name, cx, cz, r, length, material, group="body", cy=0.0, verts=14):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=length,
                                        location=(cx, cy, cz), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def cyl_z(name, cx, z1, z2, r, material, group="body", cy=0.0, verts=14):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=abs(z2 - z1),
                                        location=(cx, cy, (z1 + z2) / 2))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def prism(name, profile, width, material, group="body", cy=0.0, bevel=0.003):
    """Extrude side profile [(x,z),...] along Y."""
    n = len(profile)
    verts = [(x, cy - width / 2, z) for x, z in profile] + \
            [(x, cy + width / 2, z) for x, z in profile]
    faces = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))]
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, j + n, i + n))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, material, group, bevel)

def mag_curve(name, centreline, half_thick, width, material, group="mag", ribs=True):
    front = [(x + half_thick, z) for x, z in centreline]
    back = [(x - half_thick, z) for x, z in reversed(centreline)]
    prism(name, front + back, width, material, group, bevel=0.004)
    if ribs:
        for i in range(1, len(centreline) - 1):
            x, z = centreline[i]
            x2, z2 = centreline[i + 1]
            ang = math.atan2(z2 - z, x2 - x)
            box(name + "_rib", x, z, half_thick * 2 - 0.004, 0.008, width + 0.003,
                material, group, rot_y=-(ang + math.pi/2), bevel=0.001)
    # baseplate
    (x1, z1), (x2, z2) = centreline[-2], centreline[-1]
    ang = math.atan2(z2 - z1, x2 - x1)
    box(name + "_base", x2, z2 - 0.004, half_thick * 2 + 0.006, 0.014, width + 0.005,
        M("GunRubber"), group, rot_y=-(ang + math.pi/2), bevel=0.002)

def trigger_group(x1, x2, z_top, z_bot):
    box("tg_front", x2, (z_top + z_bot) / 2, 0.007, z_top - z_bot, 0.010, M("GunMetalDark"))
    box("tg_bot", (x1 + x2) / 2, z_bot, x2 - x1, 0.007, 0.010, M("GunMetalDark"))
    box("trigger", (x1 + x2) / 2 - 0.008, (z_top + z_bot) / 2 + 0.008, 0.008,
        z_top - z_bot - 0.015, 0.008, M("GunMetalMid"), rot_y=0.35)

def red_dot(cx, rail_z, scale=1.0):
    g = "attach_red_dot"
    box("rd_mount", cx, rail_z + 0.007 * scale, 0.045 * scale, 0.014 * scale, 0.034, M("GunMetalDark"), g)
    box("rd_body", cx, rail_z + 0.032 * scale, 0.055 * scale, 0.038 * scale, 0.040, M("GunPolymer"), g)
    cyl_x("rd_lens", cx + 0.026 * scale, cx + 0.030 * scale, 0.015 * scale, M("GunLensRed"), g, cz=rail_z + 0.034 * scale)
    cyl_x("rd_rear", cx - 0.030 * scale, cx - 0.026 * scale, 0.014 * scale, M("GunLensDark"), g, cz=rail_z + 0.034 * scale)
    cyl_z("rd_turret", cx - 0.005, rail_z + 0.050 * scale, rail_z + 0.060 * scale, 0.011 * scale, M("GunMetalMid"), g)

def suppressor(x_start, length, r):
    g = "attach_suppressor"
    cyl_x("supp", x_start, x_start + length, r, M("GunMetalDark"), g, verts=24)
    cyl_x("supp_cap", x_start + length - 0.012, x_start + length, r * 0.92, M("GunMetalMid"), g, verts=24)
    for i in range(3):
        xx = x_start + 0.02 + i * (length - 0.05) / 2
        cyl_x("supp_ring", xx, xx + 0.006, r * 1.04, M("GunMetalMid"), g, verts=24)
    cyl_x("supp_bore", x_start + length - 0.002, x_start + length + 0.001, r * 0.32, M("GunRubber"), g, verts=16)

def laser(cx, cz, cy):
    g = "attach_laser"
    box("laser", cx, cz, 0.055, 0.028, 0.020, M("GunPolymer"), g, cy=cy)
    cyl_x("laser_lens", cx + 0.027, cx + 0.031, 0.006, M("GunLensRed"), g, cz=cz, cy=cy)

# ================= VIPER (M416 proportions, 0.90 m) =================
def build_viper():
    clear(); setup_mats()
    # telescoping stock (slim) + buttpad + buffer tube
    prism("stock", [(0.012, 0.038), (0.20, 0.030), (0.235, 0.008), (0.205, -0.040),
                    (0.07, -0.040), (0.012, -0.058)], 0.042, M("GunPolymer"))
    box("buttpad", 0.007, -0.010, 0.015, 0.100, 0.046, M("GunRubber"))
    cyl_x("buffer", 0.17, 0.26, 0.016, M("GunMetalMid"), cz=0.012)
    box("stock_lever", 0.13, -0.058, 0.07, 0.012, 0.02, M("GunMetalDark"), rot_y=0.15)
    # receiver
    box("upper", 0.375, 0.020, 0.265, 0.052, 0.052, M("GunMetalDark"))
    box("lower", 0.355, -0.028, 0.225, 0.048, 0.047, M("GunMetalDark"))
    prism("magwell", [(0.385, -0.038), (0.468, -0.038), (0.478, -0.098), (0.402, -0.102)],
          0.040, M("GunMetalDark"))
    box("eject_port", 0.435, 0.022, 0.075, 0.026, 0.004, M("GunRubber"), cy=0.027)
    cyl_y("selector", 0.315, -0.018, 0.009, 0.056, M("GunMetalMid"))
    box("selector_lever", 0.302, -0.018, 0.034, 0.009, 0.006, M("GunMetalMid"), cy=-0.030)
    box("mag_release", 0.475, -0.020, 0.018, 0.020, 0.008, M("GunMetalMid"), cy=0.027)
    box("charging", 0.238, 0.036, 0.022, 0.014, 0.072, M("GunMetalMid"))
    cyl_y("fwd_assist", 0.475, 0.012, 0.010, 0.020, M("GunMetalMid"), cy=0.030)
    # grip 20 deg rake + trigger
    prism("grip", [(0.288, -0.038), (0.330, -0.042), (0.308, -0.148), (0.266, -0.136)],
          0.034, M("GunPolymer"))
    box("grip_cap", 0.287, -0.145, 0.045, 0.010, 0.036, M("GunRubber"), rot_y=-0.28)
    trigger_group(0.335, 0.392, -0.050, -0.088)
    # quad-rail handguard + continuous top rail
    box("handguard", 0.650, 0.006, 0.295, 0.068, 0.056, M("GunMetalDark"))
    box("top_rail", 0.525, 0.051, 0.565, 0.013, 0.034, M("GunMetalMid"))
    for i in range(30):
        box("rail_tooth", 0.255 + i * 0.0185, 0.060, 0.009, 0.007, 0.036, M("GunMetalMid"), bevel=0.0008)
    for i in range(12):  # side + bottom rail ribs
        x = 0.520 + i * 0.024
        box("rail_side", x, 0.002, 0.009, 0.058, 0.007, M("GunMetalMid"), cy=0.031, bevel=0.0008)
        box("rail_side", x, 0.002, 0.009, 0.058, 0.007, M("GunMetalMid"), cy=-0.031, bevel=0.0008)
        box("rail_bot", x, -0.031, 0.009, 0.010, 0.032, M("GunMetalMid"), bevel=0.0008)
    # barrel, gas block, flip sights, birdcage
    cyl_x("barrel", 0.79, 0.888, 0.011, M("GunMetalMid"))
    box("gas_block", 0.790, 0.020, 0.032, 0.062, 0.034, M("GunMetalDark"))
    for sx, nm in [(0.272, "sight_rear"), (0.790, "sight_front")]:
        box(nm + "_base", sx, 0.068, 0.030, 0.012, 0.034, M("GunMetalDark"))
        box(nm + "_ear", sx, 0.084, 0.008, 0.026, 0.006, M("GunMetalDark"), cy=0.014)
        box(nm + "_ear", sx, 0.084, 0.008, 0.026, 0.006, M("GunMetalDark"), cy=-0.014)
        cyl_z(nm + "_post", sx, 0.072, 0.094, 0.003, M("GunMetalMid"))
    cyl_x("muzzle", 0.884, 0.900, 0.0145, M("GunMetalDark"))
    cyl_x("muzzle_ring", 0.892, 0.896, 0.016, M("GunMetalMid"))
    # body mag: gentle STANAG curve
    mag_curve("mag", [(0.432, -0.065), (0.434, -0.108), (0.442, -0.148), (0.456, -0.184)],
              0.026, 0.026, M("GunMagSteel"))
    # attachments re-proportioned
    red_dot(0.365, 0.063)
    suppressor(0.872, 0.178, 0.019)
    mag_curve("ext_mag", [(0.432, -0.065), (0.434, -0.115), (0.444, -0.165), (0.462, -0.212)],
              0.0285, 0.030, M("GunMagSteel"), group="attach_ext_mag")
    prism("foregrip", [(0.632, -0.048), (0.668, -0.048), (0.662, -0.142), (0.630, -0.138)],
          0.032, M("GunPolymer"), group="attach_foregrip")
    laser(0.725, 0.002, 0.041)
    return "gun_m4a1_world.glb"

# ================= BEAR (AKM proportions, 0.88 m) =================
def build_bear():
    clear(); setup_mats()
    prism("stock", [(0.010, 0.022), (0.165, 0.028), (0.252, 0.006), (0.252, -0.034),
                    (0.12, -0.064), (0.010, -0.090)], 0.045, M("GunWood"))
    box("buttplate", 0.005, -0.034, 0.010, 0.116, 0.047, M("GunMetalDark"))
    box("receiver", 0.390, 0.008, 0.285, 0.056, 0.050, M("GunMetalDark"))
    box("dust_cover", 0.392, 0.042, 0.260, 0.020, 0.046, M("GunMetalMid"))
    box("eject_port", 0.465, 0.020, 0.070, 0.024, 0.004, M("GunRubber"), cy=0.026)
    # long selector lever (right side tell)
    cyl_y("selector_pivot", 0.355, 0.008, 0.011, 0.056, M("GunMetalMid"))
    box("selector", 0.408, 0.014, 0.125, 0.016, 0.005, M("GunMetalMid"), cy=0.029, rot_y=-0.10)
    cyl_y("charging", 0.495, 0.012, 0.008, 0.045, M("GunMetalMid"), cy=0.038)
    box("mag_release", 0.405, -0.045, 0.016, 0.030, 0.012, M("GunMetalMid"))
    # grip + trigger
    prism("grip", [(0.298, -0.008), (0.340, -0.013), (0.324, -0.138), (0.286, -0.126)],
          0.034, M("GunBakelite"))
    prism("magwell", [(0.408, -0.012), (0.472, -0.012), (0.468, -0.058), (0.416, -0.058)],
          0.040, M("GunMetalDark"))
    trigger_group(0.345, 0.400, -0.018, -0.078)
    # wood handguard + gas tube
    prism("handguard", [(0.525, 0.006), (0.712, 0.006), (0.712, -0.038), (0.525, -0.046)],
          0.052, M("GunWood"))
    box("hg_upper", 0.612, 0.027, 0.175, 0.034, 0.040, M("GunWood"))
    box("hg_band", 0.528, -0.012, 0.012, 0.062, 0.056, M("GunMetalDark"))
    box("hg_band2", 0.708, -0.012, 0.012, 0.062, 0.056, M("GunMetalDark"))
    cyl_x("gas_tube", 0.515, 0.725, 0.013, M("GunMetalMid"), cz=0.030)
    prism("gas_block", [(0.688, -0.012), (0.722, -0.012), (0.712, 0.052), (0.694, 0.052)],
          0.034, M("GunMetalDark"))
    cyl_x("barrel", 0.70, 0.862, 0.0105, M("GunMetalMid"))
    cyl_x("cleaning_rod", 0.545, 0.848, 0.0035, M("GunMetalMid"), cz=-0.027, verts=8)
    # tall front sight with ears + slant muzzle
    box("fs_base", 0.840, 0.018, 0.034, 0.038, 0.030, M("GunMetalDark"))
    box("fs_ear", 0.842, 0.062, 0.010, 0.052, 0.006, M("GunMetalDark"), cy=0.015)
    box("fs_ear", 0.842, 0.062, 0.010, 0.052, 0.006, M("GunMetalDark"), cy=-0.015)
    cyl_z("fs_post", 0.842, 0.038, 0.090, 0.0032, M("GunMetalMid"))
    cyl_x("muzzle", 0.855, 0.880, 0.0135, M("GunMetalDark"))
    box("muzzle_slant", 0.878, 0.004, 0.010, 0.026, 0.026, M("GunMetalMid"), rot_y=0.5)
    # rear tangent sight
    box("rs_base", 0.522, 0.058, 0.045, 0.014, 0.034, M("GunMetalDark"))
    box("rs_leaf", 0.515, 0.072, 0.055, 0.008, 0.022, M("GunMetalMid"), rot_y=-0.28)
    # banana mag (the AK tell)
    mag_curve("mag", [(0.438, -0.038), (0.444, -0.088), (0.464, -0.138),
                      (0.498, -0.182), (0.538, -0.208)],
              0.030, 0.028, M("GunMagSteel"))
    # attachments
    box("rail_adapter", 0.420, 0.056, 0.150, 0.009, 0.034, M("GunMetalDark"), group="attach_red_dot")
    red_dot(0.420, 0.060)
    suppressor(0.858, 0.182, 0.020)
    mag_curve("ext_mag", [(0.438, -0.038), (0.445, -0.095), (0.468, -0.152),
                          (0.508, -0.202), (0.555, -0.232)],
              0.0325, 0.032, M("GunMagSteel"), group="attach_ext_mag")
    prism("foregrip", [(0.602, -0.044), (0.638, -0.044), (0.632, -0.132), (0.600, -0.128)],
          0.032, M("GunPolymer"), group="attach_foregrip")
    laser(0.660, -0.018, 0.037)
    return "gun_ak47_world.glb"

# ================= WASP (Uzi rebuild, 0.64 m stock ext.) =================
def build_wasp():
    clear(); setup_mats()
    # folding twin-strut stock, extended
    box("buttplate", 0.009, -0.008, 0.018, 0.108, 0.042, M("GunMetalDark"))
    for sy in (0.017, -0.017):
        box("stock_strut", 0.112, 0.030, 0.195, 0.013, 0.010, M("GunMetalMid"), cy=sy)
        box("stock_diag", 0.112, -0.020, 0.200, 0.012, 0.010, M("GunMetalMid"), cy=sy, rot_y=0.16)
    box("stock_brace", 0.045, 0.002, 0.012, 0.070, 0.040, M("GunMetalMid"))
    box("hinge", 0.215, 0.002, 0.030, 0.075, 0.052, M("GunMetalDark"))
    # boxy stamped receiver + top cover + side ribs
    box("receiver", 0.360, 0.002, 0.295, 0.076, 0.058, M("GunMetalDark"))
    box("top_cover", 0.360, 0.046, 0.285, 0.014, 0.050, M("GunMetalDark"))
    for sy in (0.030, -0.030):
        for rz in (0.022, -0.002, -0.026):
            box("recv_rib", 0.360, rz, 0.260, 0.007, 0.004, M("GunMetalMid"), cy=sy, bevel=0.001)
    box("eject_port", 0.420, 0.018, 0.055, 0.022, 0.004, M("GunRubber"), cy=0.030)
    box("selector", 0.300, -0.012, 0.030, 0.012, 0.008, M("GunMetalDark"), cy=-0.032)
    # barrel + nut protruding
    cyl_x("barrel_nut", 0.505, 0.548, 0.024, M("GunMetalDark"), verts=18)
    cyl_x("barrel", 0.545, 0.638, 0.010, M("GunMetalMid"))
    cyl_x("muzzle_ring", 0.628, 0.640, 0.013, M("GunMetalDark"))
    # grip near-vertical, magazine THROUGH grip (the Uzi tell)
    prism("grip", [(0.312, -0.028), (0.362, -0.028), (0.356, -0.148), (0.310, -0.142)],
          0.042, M("GunPolymer"))
    box("grip_safety", 0.308, -0.085, 0.010, 0.085, 0.030, M("GunPolymerGrey"), rot_y=0.05)
    prism("mag", [(0.326, -0.040), (0.360, -0.040), (0.357, -0.202), (0.324, -0.202)],
          0.028, M("GunMagSteel"), group="mag")
    box("mag_base", 0.341, -0.208, 0.052, 0.013, 0.034, M("GunRubber"), group="mag")
    for i in range(3):
        box("mag_rib", 0.342, -0.165 - i * 0.016, 0.038, 0.005, 0.031, M("GunMetalMid"), group="mag", bevel=0.001)
    trigger_group(0.368, 0.430, -0.038, -0.080)
    # foregrip panel under front receiver (support hand)
    prism("fore_panel", [(0.438, -0.034), (0.502, -0.034), (0.496, -0.096), (0.446, -0.090)],
          0.046, M("GunPolymer"))
    # top cocking knob + ear sights
    box("cock_stem", 0.360, 0.058, 0.016, 0.012, 0.016, M("GunMetalDark"))
    box("cock_knob", 0.360, 0.070, 0.038, 0.016, 0.032, M("GunPolymer"))
    for sx, nm in [(0.238, "sight_rear"), (0.488, "sight_front")]:
        box(nm + "_base", sx, 0.056, 0.026, 0.010, 0.040, M("GunMetalDark"))
        box(nm + "_ear", sx, 0.074, 0.009, 0.030, 0.006, M("GunMetalDark"), cy=0.017)
        box(nm + "_ear", sx, 0.074, 0.009, 0.030, 0.006, M("GunMetalDark"), cy=-0.017)
        cyl_z(nm + "_post", sx, 0.058, 0.086, 0.003, M("GunMetalMid"))
    # attachments: red dot / suppressor / longer grip-mag only (no foregrip/laser)
    red_dot(0.415, 0.053, scale=0.9)
    suppressor(0.618, 0.142, 0.017)
    prism("ext_mag", [(0.324, -0.040), (0.362, -0.040), (0.359, -0.250), (0.322, -0.250)],
          0.032, M("GunMagSteel"), group="attach_ext_mag")
    box("ext_mag_base", 0.341, -0.257, 0.056, 0.014, 0.038, M("GunRubber"), group="attach_ext_mag")
    return "gun_mp5_world.glb"  # same path: weapons.gd/preview unchanged filename

def export(fname):
    # join per group (attach_* stay single named nodes; body by material)
    groups = {}
    for obj, g in PARTS:
        groups.setdefault(g, []).append(obj)
    for g, objs in groups.items():
        bpy.ops.object.select_all(action='DESELECT')
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.active_object
        joined.name = g if g.startswith("attach_") or g == "mag" else "body"
        # duplicate names get .001 suffix automatically for body chunks
    bpy.ops.object.select_all(action='SELECT')
    path = os.path.join(OUT, fname)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB',
                              export_apply=True, export_yup=True)
    # report bounds/tris
    tris = 0
    mins = [1e9] * 3; maxs = [-1e9] * 3
    for o in bpy.context.scene.objects:
        if o.type != 'MESH':
            continue
        tris += sum(len(p.vertices) - 2 for p in o.data.polygons)
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            for i in range(3):
                mins[i] = min(mins[i], w[i]); maxs[i] = max(maxs[i], w[i])
    print("[V36GUN] %s tris=%d x %.3f..%.3f (len %.3f) z %.3f..%.3f y %.3f..%.3f" % (
        fname, tris, mins[0], maxs[0], maxs[0] - mins[0], mins[2], maxs[2], mins[1], maxs[1]))

BUILDERS = {"viper": build_viper, "bear": build_bear, "wasp": build_wasp}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
