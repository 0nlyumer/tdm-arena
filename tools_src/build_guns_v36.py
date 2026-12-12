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
def _vnoise_grid(n, seed):
    rng = random.Random(seed)
    return [[rng.random() for _ in range(n)] for _ in range(n)]

def _vnoise(grid, u, v):
    n = len(grid)
    x, y = u * n, v * n
    x0, y0 = int(x) % n, int(y) % n
    x1, y1 = (x0 + 1) % n, (y0 + 1) % n
    fx, fy = x - int(x), y - int(y)
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
    a = grid[y0][x0] * (1 - fx) + grid[y0][x1] * fx
    b = grid[y1][x0] * (1 - fx) + grid[y1][x1] * fx
    return a * (1 - fy) + b * fy

def make_tex(name, base, vary, wood=False, camo=False):
    # child X surface pass: 512px value-noise (per-pixel random read as
    # sandpaper), long wood grain + laminate bands, blued-metal blotch
    # + sparse scratch wear, polymer stipple, AWM green camo blotch.
    # Own painted texture, no external assets.
    S = 512
    img = bpy.data.images.new(name, S, S)
    _seed = sum((i + 1) * ord(c) for i, c in enumerate(name))
    g1 = _vnoise_grid(8, _seed)
    g2 = _vnoise_grid(32, _seed * 7 + 1)
    g3 = _vnoise_grid(128, _seed * 13 + 2)
    px = [0.0] * (S * S * 4)
    for y in range(S):
        v = y / S
        for x in range(S):
            u = x / S
            lo = _vnoise(g1, u, v)
            mid = _vnoise(g2, u, v)
            hi = _vnoise(g3, u, v)
            if wood:
                # grain runs along U: streak noise stretched in U,
                # thin dark grain lines warped by low-freq noise
                streak = _vnoise(g2, u * 0.18, v * 4.0)
                line = 0.5 + 0.5 * math.sin(v * 340.0 + lo * 3.5
                                            + streak * 2.0)
                band = 0.5 + 0.5 * math.sin(v * 22.0 + lo * 1.5)
                f = (0.86 + 0.13 * streak + 0.04 * band
                     - 0.10 * max(0.0, line - 0.86) * 5.0
                     + (hi - 0.5) * 0.04)
                r = base[0] * f * (1.0 + 0.08 * band)
                gg = base[1] * f
                b = base[2] * f * (1.0 - 0.10 * band)
            elif camo:
                blotch = lo * 0.65 + mid * 0.35
                if blotch > 0.58:
                    f = 0.72 + (hi - 0.5) * 0.08   # dark green patch
                elif blotch < 0.40:
                    f = 1.18 + (hi - 0.5) * 0.08   # pale sage patch
                else:
                    f = 0.96 + (hi - 0.5) * 0.08
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
            else:
                f = (1.0 - vary * 0.28 + (lo - 0.5) * vary * 0.55
                     + (mid - 0.5) * vary * 0.30 + (hi - 0.5) * 0.07)
                if (x + 2 * y) % 613 == 0:
                    f *= 1.65   # sparse bright scratch / edge wear
                if (x - 3 * y) % 1049 == 0:
                    f *= 1.35   # second scratch family (cross wear)
                if (3 * x - y) % 887 == 0:
                    f *= 0.55   # dark scuff
                if y % 4 == 0:
                    f *= 0.97   # fine machining lines
                if (x + 5 * y) % 1543 == 0:
                    f *= 0.45   # engraving / stamp dark speck
                if (x % 5 == 0 and (y + (x // 5) % 2 * 2) % 5 == 0):
                    f *= 0.92   # stipple / cast read
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
            i = (y * S + x) * 4
            px[i] = min(max(r, 0.0), 1.0)
            px[i + 1] = min(max(gg, 0.0), 1.0)
            px[i + 2] = min(max(b, 0.0), 1.0)
            px[i + 3] = 1.0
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
    wood_tex = make_tex("tex_wood", (0.27, 0.135, 0.062), 0.2, wood=True)
    bake_tex = make_tex("tex_bakelite", (0.135, 0.052, 0.028), 0.2, wood=True)
    mat("GunMetalDark", None, 0.37, 0.88, metal_tex)  # AV blued sheen
    mat("GunMetalMid", (0.12, 0.13, 0.15), 0.5, 0.8)
    # bright worn steel: bolt carriers, M249 grey receiver, SKS bayonet
    mat("GunSteelBright", (0.40, 0.42, 0.45), 0.34, 0.9)
    mat("GunPolymer", None, 0.82, 0.0, poly_tex)
    mat("GunPolymerGrey", (0.20, 0.21, 0.22), 0.85, 0.0)
    mat("GunWood", None, 0.54, 0.0, wood_tex)  # AV oiled wood
    mat("GunBakelite", None, 0.5, 0.0, bake_tex)
    mat("GunShellRed", (0.42, 0.05, 0.04), 0.55, 0.0)
    mat("GunBrass", (0.45, 0.32, 0.12), 0.35, 0.9)
    mat("GunMagSteel", (0.075, 0.08, 0.09), 0.48, 0.75)
    mat("GunRubber", (0.05, 0.05, 0.06), 0.95, 0.0)
    mat("GunDetailDark", (0.006, 0.006, 0.007), 0.98, 0.0)  # BB recess gehra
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
            uv[li].uv = (a * 4.0, b * 4.0)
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
            box(name + "_rib", x, z, half_thick * 2 - 0.008, 0.006, width + 0.001,
                material, group, rot_y=-(ang + math.pi/2), bevel=0.001)
    # baseplate
    (x1, z1), (x2, z2) = centreline[-2], centreline[-1]
    ang = math.atan2(z2 - z1, x2 - x1)
    box(name + "_base", x2, z2 - 0.003, half_thick * 2 + 0.002, 0.010, width + 0.002,
        M("GunMagSteel"), group, rot_y=-(ang + math.pi/2), bevel=0.0015)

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

# ================= VIPER (HK416 proportions, 0.90 m) =================
# Child AB exact pass: HK tells -- taller upper receiver, free-float
# quad rail with round vents, rear DIOPTER DRUM sight (not flip ears),
# HK slimline stock, more-vertical grip with finger ledge, ambi
# selector, dust cover, teardrop forward assist, birdcage.
def build_viper():
    clear(); setup_mats()
    # telescoping stock (slim) + buttpad + buffer tube
    prism("stock", [(0.014, 0.040), (0.205, 0.034), (0.238, 0.010),
                    (0.215, -0.030), (0.150, -0.038), (0.075, -0.052),
                    (0.014, -0.060)], 0.042, M("GunPolymer"))
    box("buttpad", 0.007, -0.010, 0.015, 0.104, 0.046, M("GunRubber"))
    cyl_y("qd_socket", 0.055, -0.028, 0.008, 0.046, M("GunMetalMid"),
          verts=12)
    cyl_x("buffer", 0.17, 0.26, 0.016, M("GunMetalMid"), cz=0.012)
    box("stock_lever", 0.13, -0.058, 0.07, 0.012, 0.02, M("GunMetalDark"), rot_y=0.15)
    # receiver
    box("upper", 0.375, 0.023, 0.265, 0.058, 0.052, M("GunMetalDark"))
    box("lower", 0.355, -0.028, 0.225, 0.048, 0.047, M("GunMetalDark"))
    box("dust_cover", 0.435, 0.020, 0.078, 0.030, 0.003,
        M("GunMetalMid"), cy=0.0275)
    box("bolt_catch", 0.398, -0.006, 0.016, 0.032, 0.007,
        M("GunMetalMid"), cy=-0.027)
    prism("magwell", [(0.385, -0.038), (0.468, -0.038), (0.478, -0.098), (0.402, -0.102)],
          0.040, M("GunMetalDark"))
    box("eject_port", 0.435, 0.022, 0.075, 0.026, 0.004, M("GunRubber"), cy=0.027)
    cyl_y("selector", 0.315, -0.018, 0.009, 0.056, M("GunMetalMid"))
    box("selector_lever", 0.302, -0.018, 0.034, 0.009, 0.006, M("GunMetalMid"), cy=-0.030)
    box("selector_ambi", 0.326, -0.018, 0.028, 0.008, 0.006,
        M("GunMetalMid"), cy=0.030)
    box("mag_release", 0.475, -0.020, 0.018, 0.020, 0.008, M("GunMetalMid"), cy=0.027)
    box("charging", 0.238, 0.036, 0.022, 0.014, 0.072, M("GunMetalMid"))
    cyl_y("fwd_assist", 0.475, 0.012, 0.010, 0.020, M("GunMetalMid"), cy=0.030)
    # grip 20 deg rake + trigger
    prism("grip", [(0.286, -0.038), (0.330, -0.042), (0.320, -0.095),
                   (0.312, -0.148), (0.272, -0.140), (0.278, -0.090)],
          0.034, M("GunPolymer"))
    box("grip_ledge", 0.322, -0.098, 0.012, 0.010, 0.036,
        M("GunPolymer"), rot_y=-0.2)
    box("grip_cap", 0.292, -0.147, 0.044, 0.010, 0.036, M("GunRubber"), rot_y=-0.18)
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
    for sy in (0.029, -0.029):
        for i in range(7):
            cyl_y("hg_vent", 0.545 + i * 0.036, 0.006, 0.0075, 0.004,
                  M("GunRubber"), cy=sy, verts=12)
    cyl_x("barrel_nut", 0.505, 0.525, 0.030, M("GunMetalMid"), cz=0.006,
          verts=18)
    # barrel, gas block, flip sights, birdcage
    cyl_x("barrel", 0.79, 0.888, 0.011, M("GunMetalMid"))
    box("gas_block", 0.790, 0.020, 0.032, 0.062, 0.034, M("GunMetalDark"))
    # HK rear diopter DRUM (rotating aperture drum, the 416 tell)
    box("sight_rear_base", 0.272, 0.068, 0.034, 0.012, 0.034,
        M("GunMetalDark"))
    cyl_x("diopter_drum", 0.260, 0.284, 0.016, M("GunMetalDark"),
          cz=0.082, verts=18)
    cyl_x("diopter_hole", 0.258, 0.286, 0.005, M("GunRubber"),
          cz=0.082, verts=10)
    cyl_y("diopter_knob", 0.272, 0.082, 0.009, 0.046, M("GunMetalMid"),
          verts=12)
    box("sight_front_base", 0.790, 0.068, 0.030, 0.012, 0.034,
        M("GunMetalDark"))
    box("sight_front_ear", 0.790, 0.084, 0.008, 0.026, 0.006,
        M("GunMetalDark"), cy=0.014)
    box("sight_front_ear", 0.790, 0.084, 0.008, 0.026, 0.006,
        M("GunMetalDark"), cy=-0.014)
    cyl_z("sight_front_post", 0.790, 0.072, 0.094, 0.003,
          M("GunMetalMid"))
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
    prism("foregrip", [(0.632, -0.028), (0.668, -0.028), (0.662, -0.142), (0.630, -0.138)],
          0.032, M("GunPolymer"), group="attach_foregrip")
    laser(0.725, 0.002, 0.041)
    return "gun_m4a1_world.glb"

# ================= BEAR (AKM proportions, 0.88 m) =================
def build_bear():
    clear(); setup_mats()
    # child X: AKM stock curve — comb drop, wrist neck, belly swell
    prism("stock", [(0.010, 0.022), (0.090, 0.026), (0.165, 0.026),
                    (0.215, 0.014), (0.252, 0.004), (0.252, -0.030),
                    (0.205, -0.040), (0.155, -0.050), (0.105, -0.066),
                    (0.055, -0.082), (0.010, -0.090)], 0.045, M("GunWood"))
    box("buttplate", 0.005, -0.034, 0.010, 0.116, 0.047, M("GunMetalDark"))
    for sy in (0.0235, -0.0235):  # BF stock groove lines (flat wedge nahi)
        box("stock_groove", 0.212, -0.006, 0.062, 0.003, 0.002,
            M("GunDetailDark"), cy=sy, rot_y=0.05, bevel=0.0008)  # BR cheek se bahar
        box("stock_groove2", 0.205, -0.032, 0.058, 0.003, 0.002,
            M("GunDetailDark"), cy=sy, rot_y=0.18, bevel=0.0008)
    box("receiver", 0.390, 0.006, 0.285, 0.052, 0.048, M("GunMetalDark"))
    for sy in (0.025, -0.025):  # BF stamped receiver: recessed lambi ribs
        for rz in (0.020, -0.002, -0.016):
            box("recv_stamp", 0.375, rz, 0.210, 0.005, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0008)
        box("recv_step", 0.390, -0.021, 0.270, 0.004, 0.003,
            M("GunMetalMid"), cy=sy, bevel=0.0008)
    prism("dust_cover", [(0.262, 0.030), (0.270, 0.048), (0.300, 0.054),
                         (0.500, 0.054), (0.522, 0.046), (0.522, 0.030)],
          0.044, M("GunMetalDark"))  # AV rounded cover, not a slab
    box("eject_port", 0.465, 0.020, 0.070, 0.024, 0.004, M("GunRubber"), cy=-0.026)  # BR visible -Y
    # long selector lever (right side tell)
    cyl_y("selector_pivot", 0.355, 0.008, 0.011, 0.056, M("GunMetalMid"))
    box("selector", 0.410, 0.012, 0.118, 0.011, 0.004, M("GunMetalDark"), cy=-0.028, rot_y=-0.20)
    box("selector_tab", 0.462, 0.024, 0.020, 0.016, 0.010, M("GunMetalDark"), cy=-0.028, rot_y=-0.20)
    cyl_y("charging", 0.495, 0.012, 0.008, 0.045, M("GunMetalMid"), cy=-0.038)  # BR visible -Y
    box("mag_release", 0.405, -0.045, 0.016, 0.030, 0.012, M("GunMetalMid"))
    # grip + trigger
    prism("grip", [(0.300, -0.008), (0.340, -0.013), (0.336, -0.055),
                   (0.328, -0.105), (0.320, -0.138), (0.294, -0.130),
                   (0.290, -0.080), (0.292, -0.040)],
          0.034, M("GunBakelite"))  # AV palm-swell rake
    prism("magwell", [(0.408, -0.012), (0.472, -0.012), (0.468, -0.058), (0.416, -0.058)],
          0.040, M("GunMetalDark"))
    trigger_group(0.345, 0.400, -0.018, -0.078)
    # wood handguard + gas tube
    prism("handguard", [(0.528, 0.004), (0.700, 0.004), (0.712, -0.012),
                        (0.706, -0.036), (0.660, -0.047), (0.565, -0.047),
                        (0.530, -0.034)], 0.050, M("GunWood"))
    prism("hg_upper", [(0.532, 0.012), (0.700, 0.012), (0.700, 0.034),
                       (0.680, 0.042), (0.552, 0.042), (0.532, 0.034)],
          0.038, M("GunWood"))  # AV upper wood wraps gas tube
    box("hg_band", 0.528, -0.012, 0.012, 0.062, 0.056, M("GunMetalDark"))
    box("hg_band2", 0.708, -0.012, 0.012, 0.062, 0.056, M("GunMetalDark"))
    cyl_x("gas_tube", 0.515, 0.725, 0.013, M("GunMetalMid"), cz=0.030)
    prism("gas_block", [(0.688, -0.012), (0.722, -0.012), (0.712, 0.052), (0.694, 0.052)],
          0.034, M("GunMetalDark"))
    cyl_x("barrel", 0.70, 0.862, 0.010, M("GunMetalDark"))  # AV blued barrel
    cyl_x("cleaning_rod", 0.545, 0.848, 0.0035, M("GunMetalMid"), cz=-0.027, verts=8)
    # tall front sight with ears + slant muzzle
    box("fs_base", 0.840, 0.012, 0.026, 0.026, 0.024, M("GunMetalDark"))
    box("fs_ear", 0.842, 0.050, 0.006, 0.036, 0.004, M("GunMetalDark"), cy=0.012)
    box("fs_ear", 0.842, 0.050, 0.006, 0.036, 0.004, M("GunMetalDark"), cy=-0.012)
    cyl_z("fs_post", 0.842, 0.032, 0.072, 0.0028, M("GunMetalMid"))
    cyl_x("muzzle", 0.855, 0.880, 0.0135, M("GunMetalDark"))
    box("muzzle_slant", 0.878, 0.004, 0.010, 0.026, 0.026, M("GunMetalMid"), rot_y=0.5)
    # rear tangent sight
    box("rs_base", 0.522, 0.058, 0.045, 0.014, 0.034, M("GunMetalDark"))
    box("rs_leaf", 0.514, 0.066, 0.050, 0.006, 0.020, M("GunMetalDark"), rot_y=-0.14)
    # silver bolt carrier showing in the ejection port (real AKM tell)
    box("bolt_carrier", 0.468, 0.020, 0.062, 0.018, 0.004,
        M("GunSteelBright"), cy=-0.027)  # BR visible -Y (pehle far side)
    box("carrier_rail", 0.420, 0.032, 0.150, 0.006, 0.003,
        M("GunSteelBright"), cy=-0.026)
    # palm-swell lower handguard + upper wood over gas tube
    prism("hg_swell", [(0.552, -0.010), (0.688, -0.010), (0.694, -0.034),
                       (0.660, -0.045), (0.578, -0.045), (0.554, -0.032)],
          0.054, M("GunWood"))
    # banana mag (the AK tell) + long spine ribs down both faces
    mag_curve("mag", [(0.438, -0.038), (0.443, -0.086), (0.460, -0.132),
                      (0.490, -0.174), (0.524, -0.198)],
              0.028, 0.027, M("GunMagSteel"))  # AV 30rd curve
    # BF: spine ribs chhoti + curve ke saath aligned (scratchy lambi
    # diagonal lines bahar nikalti theen), recessed gehra rang
    for sy in (0.0145, -0.0145):
        for dx in (-0.012, 0.0, 0.012):
            for (mx, mz, ma) in [(0.443, -0.086, 0.10), (0.452, -0.112, 0.28),
                                 (0.466, -0.140, 0.46), (0.486, -0.166, 0.62)]:
                box("mag_spine", mx + dx, mz, 0.004, 0.026, 0.002,
                    M("GunDetailDark"), group="mag", cy=sy, rot_y=ma,
                    bevel=0.0006)
    # BN weakest-gun detail: dust-cover ribs, rivet row, selector
    # detent arc (visible side), grip checkering, handguard vents,
    # soft stepped cheek swell (sharp panel outline nahi)
    for sy in (0.0235, -0.0235):
        prism("cheek", [(0.034, 0.002), (0.062, 0.012), (0.105, 0.016),
                        (0.148, 0.012), (0.178, -0.002), (0.184, -0.020),
                        (0.168, -0.038), (0.128, -0.048), (0.082, -0.046),
                        (0.048, -0.034), (0.032, -0.016)],
              0.0016, M("GunWood"), cy=sy * 0.98, bevel=0.0022)  # BR patli/gol
        prism("cheek2", [(0.068, -0.002), (0.105, 0.004), (0.140, 0.000),
                         (0.156, -0.014), (0.146, -0.030), (0.112, -0.036),
                         (0.080, -0.028), (0.064, -0.014)],
              0.0016, M("GunWood"), cy=sy * 1.02, bevel=0.0022)
        for vx in (0.575, 0.615, 0.655):  # handguard vent slots
            box("hg_vent", vx, -0.020, 0.024, 0.007, 0.002,
                M("GunDetailDark"), cy=sy * 1.16, bevel=0.0008)
        for i in range(5):  # grip checkering lines
            box("grip_check", 0.313, -0.045 - i * 0.016, 0.030, 0.003,
                0.002, M("GunDetailDark"), cy=sy * 0.76, rot_y=0.10,
                bevel=0.0005)
    for i in range(4):  # dust-cover stiffening ribs
        box("cover_rib", 0.310 + i * 0.058, 0.050, 0.030, 0.005, 0.046,
            M("GunMetalDark"), bevel=0.001)  # BR grey slot read nahi
    for rx in (0.285, 0.330, 0.500):  # receiver rivets, visible side
        cyl_y("recv_rivet", rx, -0.012, 0.0035, 0.052,
              M("GunMetalMid"), verts=10)
    for i, ang in enumerate((-0.5, 0.0, 0.5)):  # selector detent arc
        box("sel_detent", 0.355 + 0.030 * (i - 1), 0.030 - abs(i - 1) * 0.006,
            0.004, 0.008, 0.002, M("GunSteelBright"), cy=-0.0255,  # BR visible -Y
            rot_y=ang, bevel=0.0005)
    for sy in (0.025, -0.025):  # BR receiver recess frame dono taraf
        box("recv_recess", 0.345, -0.004, 0.130, 0.024, 0.002,
            M("GunDetailDark"), cy=sy, bevel=0.001)
        box("recv_frame_t", 0.345, 0.009, 0.138, 0.003, 0.003,
            M("GunMetalMid"), cy=sy, bevel=0.0008)
    box("mag_paddle", 0.405, -0.062, 0.020, 0.014, 0.008,
        M("GunMetalMid"), rot_y=0.25)  # mag-release paddle
    # attachments
    box("rail_adapter", 0.420, 0.056, 0.150, 0.009, 0.034, M("GunMetalDark"), group="attach_red_dot")
    red_dot(0.420, 0.060)
    suppressor(0.858, 0.182, 0.020)
    mag_curve("ext_mag", [(0.438, -0.038), (0.444, -0.092), (0.464, -0.146),
                          (0.500, -0.194), (0.540, -0.220)],
              0.030, 0.030, M("GunMagSteel"), group="attach_ext_mag")
    prism("foregrip", [(0.602, -0.044), (0.638, -0.044), (0.632, -0.132), (0.600, -0.128)],
          0.032, M("GunPolymer"), group="attach_foregrip")
    laser(0.660, -0.018, 0.037)
    return "gun_ak47_world.glb"

# ================= WASP (Micro UZI rebuild, 0.475 m, stock folded) =================
# Real Micro UZI (reference/guns-real/uzi-micro.jpg): compact stamped
# receiver, 2 long side ribs, A/F/S selector plate, ribbed grip panels
# with mag through grip, big trigger-guard loop, short compensator,
# folding stock folded DOWN under the receiver, tall ear sights.
def build_wasp():
    clear(); setup_mats()
    # receiver + top cover + tapered lower frame
    box("receiver", 0.210, 0.008, 0.380, 0.074, 0.054, M("GunMetalDark"))
    box("receiver_step", 0.210, 0.040, 0.372, 0.016, 0.048, M("GunMetalDark"))
    box("top_cover", 0.210, 0.056, 0.360, 0.012, 0.044, M("GunMetalDark"))
    box("cover_seam", 0.210, 0.049, 0.364, 0.003, 0.050, M("GunRubber"))
    prism("lower_frame", [(0.045, -0.028), (0.375, -0.028), (0.345, -0.062),
                          (0.120, -0.068), (0.055, -0.052)], 0.048,
          M("GunMetalDark"))
    box("rear_plate", 0.018, 0.008, 0.016, 0.096, 0.052, M("GunMetalMid"))
    cyl_y("sling_loop", 0.020, -0.052, 0.011, 0.006, M("GunMetalMid"),
          cy=0.0, verts=14)
    for sy in (0.029, -0.029):
        # two long stamped ribs (the Uzi receiver tell)
        for rz in (0.024, 0.001):
            box("recv_rib", 0.225, rz, 0.300, 0.006, 0.0025,
                M("GunDetailDark"), cy=sy * 0.96, bevel=0.001)
            box("recv_rib_hi", 0.225, rz - 0.005, 0.300, 0.002, 0.002,
                M("GunMetalMid"), cy=sy * 0.96, bevel=0.0006)
        for px in (0.055, 0.365):  # receiver pins, worn
            cyl_y("recv_pin", px, -0.018, 0.004, 0.058,
                  M("GunMetalMid"), verts=10)
        # selector plate + detent marks
        box("sel_plate", 0.195, -0.045, 0.110, 0.024, 0.004,
            M("GunMetalDark"), cy=sy * 0.93, bevel=0.002)  # BN proud
        for i in range(3):
            box("sel_mark", 0.165 + i * 0.026, -0.045, 0.005, 0.008,
                0.002, M("GunSteelBright"), cy=sy * 0.985,
                bevel=0.0004)  # BN marks plate se bahar, parhe jayen
        box("sel_lever", 0.198, -0.045, 0.030, 0.010, 0.006,
            M("GunMetalMid"), cy=sy * 0.99, bevel=0.001)  # thumb lever
    # BJ stamped receiver depth: channel shadow over each rib, vertical
    # stiffening bridges between ribs, panel seams, cover edge highlight
    for sy in (0.0285, -0.0285):
        for rz in (0.024, 0.001):
            box("rib_shadow", 0.225, rz + 0.0055, 0.300, 0.003, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0005)
        for bx in (0.105, 0.165, 0.225, 0.285, 0.345):
            box("rib_bridge", bx, 0.0125, 0.009, 0.017, 0.0025,
                M("GunMetalDark"), cy=sy, bevel=0.0008)
        for sx2 in (0.068, 0.382):
            box("panel_seam", sx2, 0.008, 0.003, 0.066, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0005)
        box("cover_edge", 0.210, 0.061, 0.356, 0.003, 0.002,
            M("GunMetalMid"), cy=sy * 0.80, bevel=0.0005)
        box("lower_step", 0.210, -0.030, 0.330, 0.004, 0.002,
            M("GunMetalMid"), cy=sy * 0.90, bevel=0.0005)
    box("eject_port", 0.300, 0.028, 0.060, 0.024, 0.004, M("GunRubber"),
        cy=-0.029)  # BR visible -Y (pehle far side)
    box("bolt_face", 0.302, 0.028, 0.040, 0.016, 0.003,
        M("GunSteelBright"), cy=-0.029)
    box("eject_lip", 0.300, 0.042, 0.064, 0.004, 0.003,
        M("GunMetalMid"), cy=-0.029)
    # barrel nut (knurled) + short compensator with top slots
    cyl_x("barrel_nut", 0.398, 0.434, 0.024, M("GunMetalDark"), verts=18)
    for i in range(4):
        cyl_x("nut_knurl", 0.402 + i * 0.008, 0.406 + i * 0.008, 0.0255,
              M("GunMetalMid"), verts=18)
    cyl_x("comp", 0.432, 0.475, 0.016, M("GunMetalDark"), verts=18)
    for i in range(3):
        box("comp_slot", 0.444 + i * 0.011, 0.014, 0.006, 0.010, 0.020,
            M("GunRubber"), bevel=0.0006)
    cyl_x("muzzle_bore", 0.473, 0.477, 0.006, M("GunRubber"), verts=12)
    # grip near-vertical, ribbed panels, magazine THROUGH grip
    prism("grip", [(0.168, -0.052), (0.222, -0.052), (0.218, -0.168),
                   (0.172, -0.162)], 0.044, M("GunPolymer"))
    for sy in (0.0235, -0.0235):
        prism("grip_panel", [(0.176, -0.070), (0.216, -0.070),
                             (0.213, -0.152), (0.180, -0.148)], 0.004,
              M("GunPolymer"), cy=sy)
        for i in range(7):
            box("grip_rib", 0.197, -0.082 - i * 0.011, 0.034, 0.002,
                0.002, M("GunRubber"), cy=sy * 1.02, bevel=0.0005)
    box("grip_safety", 0.164, -0.105, 0.010, 0.080, 0.028,
        M("GunPolymer"), rot_y=0.04)
    prism("mag", [(0.182, -0.060), (0.214, -0.060), (0.212, -0.232),
                  (0.184, -0.232)], 0.028, M("GunMagSteel"), group="mag")
    box("mag_base", 0.198, -0.236, 0.042, 0.010, 0.031, M("GunMetalDark"),
        group="mag")
    for i in range(4):
        cyl_y("mag_witness", 0.198, -0.185 - i * 0.013, 0.0028, 0.030,
              M("GunRubber"), group="mag", verts=8)
    box("mag_spine", 0.2145, -0.150, 0.004, 0.150, 0.020,
        M("GunMetalMid"), group="mag", bevel=0.001)  # BJ mag front spine
    box("mag_release", 0.198, -0.172, 0.034, 0.020, 0.038,
        M("GunMetalDark"), group="mag")
    # big trigger-guard loop + curved trigger
    box("tg_front", 0.332, -0.080, 0.008, 0.068, 0.009, M("GunMetalDark"),
        rot_y=0.18)
    box("tg_bot", 0.282, -0.112, 0.105, 0.008, 0.009, M("GunMetalDark"))
    box("tg_rear", 0.232, -0.085, 0.008, 0.055, 0.009, M("GunMetalDark"),
        rot_y=-0.15)
    box("trigger", 0.272, -0.078, 0.009, 0.052, 0.008, M("GunMetalMid"),
        rot_y=0.42)
    # fore handguard under front receiver (support hand)
    prism("fore_panel", [(0.330, -0.036), (0.400, -0.036), (0.396, -0.086),
                         (0.336, -0.082)], 0.048, M("GunPolymer"))
    for i in range(4):
        box("fore_rib", 0.344 + i * 0.015, -0.062, 0.004, 0.040, 0.049,
            M("GunRubber"), bevel=0.0008)
    for sy in (0.0245, -0.0245):  # BJ fore-panel horizontal grooves
        for gz in (-0.048, -0.062, -0.076):
            box("fore_groove", 0.365, gz, 0.056, 0.003, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0005)
    # folding stock FOLDED down: twin struts + hanging buttplate
    for sy in (0.031, -0.031):  # outboard: struts pass BESIDE grip
        box("stock_strut", 0.155, -0.080, 0.240, 0.009, 0.007,
            M("GunMetalDark"), cy=sy, rot_y=0.10)
    box("stock_hinge", 0.038, -0.062, 0.026, 0.040, 0.048,
        M("GunMetalDark"))
    prism("buttplate", [(0.262, -0.092), (0.282, -0.092), (0.286, -0.238),
                        (0.268, -0.244)], 0.040, M("GunMetalDark"))
    box("butt_pad", 0.275, -0.168, 0.008, 0.148, 0.040, M("GunPolymer"),
        rot_y=0.03)
    for i in range(6):  # BJ buttpad ribs (hanging slab read khatam)
        box("butt_rib", 0.280, -0.108 - i * 0.024, 0.004, 0.007, 0.042,
            M("GunRubber"), bevel=0.001)
    cyl_y("stock_hinge_pin", 0.038, -0.062, 0.009, 0.056,
          M("GunMetalMid"), verts=12)
    cyl_y("rear_buffer", 0.028, 0.008, 0.018, 0.054,
          M("GunMetalDark"), verts=16)
    # top cocking knob + tall ear sights
    box("cock_stem", 0.205, 0.068, 0.016, 0.012, 0.016, M("GunMetalDark"))
    box("cock_knob", 0.205, 0.079, 0.038, 0.015, 0.032, M("GunPolymer"))
    for i in range(4):
        box("cock_knurl", 0.192 + i * 0.009, 0.087, 0.003, 0.003, 0.033,
            M("GunRubber"), bevel=0.0005)
    for sx, nm in [(0.058, "sight_rear"), (0.372, "sight_front")]:
        box(nm + "_base", sx, 0.066, 0.030, 0.012, 0.044, M("GunMetalDark"))
        box(nm + "_ear", sx, 0.086, 0.010, 0.034, 0.007, M("GunMetalDark"),
            cy=0.019)
        box(nm + "_ear", sx, 0.086, 0.010, 0.034, 0.007, M("GunMetalDark"),
            cy=-0.019)
        cyl_z(nm + "_post", sx, 0.068, 0.098, 0.0032, M("GunMetalMid"))
    cyl_y("rs_dial", 0.058, 0.080, 0.009, 0.044, M("GunMetalDark"), verts=14)
    # attachments: red dot / suppressor / longer grip-mag only
    red_dot(0.275, 0.065, scale=0.85)
    suppressor(0.462, 0.132, 0.017)
    prism("ext_mag", [(0.180, -0.060), (0.216, -0.060), (0.214, -0.282),
                      (0.182, -0.282)], 0.032, M("GunMagSteel"),
          group="attach_ext_mag")
    box("ext_mag_base", 0.198, -0.287, 0.046, 0.011, 0.034, M("GunMetalDark"),
        group="attach_ext_mag")
    return "gun_mp5_world.glb"  # same path: weapons.gd filename unchanged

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
