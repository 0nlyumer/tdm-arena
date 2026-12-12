# Child CI standalone attachment GLBs (models_v07) — BZ shared_tex
# detailing. AABB/origin pehle walay exact retain (optic swap fit):
#   scope_2x .169x.075x.060  scope_4x .212x.077x.065
#   scope_8x .260x.079x.071  red_dot .083x.080x.034
#   suppressor .046x.163x.046 (vertical)  foregrip .057x.107x.034
#   ext_mag .100x.210x.030  laser .070x.044x.026
# Godot min-y: scopes/red_dot mount bottom -0.007/-0.008, x centred.
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/build_attach_ci.py -- all|scope_4x|...
import math, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(ROOT, "tools_src/build_guns_v36.py")).read()
exec(src.split("# ================= VIPER")[0])
exec(src[src.index("def export(fname):"):src.index("BUILDERS =")])
OUT = os.path.join(ROOT, "project/assets/models_v07")

def build_scope(name, length, width, height):
    clear(); setup_mats()
    g = "attach_" + name
    top = height - 0.007
    cz = top - 0.040
    r_obj = width / 2
    r = r_obj / 1.45
    cyl_x("scope_tube", -length/2, length/2, r, M("GunMetalDark"), g, cz=cz, verts=28)
    loft_x("scope_obj", [(length/2 - 0.055, cz, r * 1.02, r * 1.02),
                         (length/2 - 0.028, cz, r * 1.32, r * 1.32),
                         (length/2 - 0.006, cz, r_obj, r_obj)],
           M("GunMetalDark"), g, seg=24, exp=0.98)
    cyl_x("scope_obj_ring", length/2 - 0.008, length/2, r_obj, M("GunMetalMid"), g, cz=cz, verts=28)
    cyl_x("scope_lens_recess", length/2 - 0.006, length/2 - 0.002, r_obj * 0.88, M("GunDetailDark"), g, cz=cz, verts=28)
    cyl_x("scope_lens", length/2 - 0.004, length/2 - 0.001, r_obj * 0.78, M("GunLensDark"), g, cz=cz, verts=28)
    cyl_x("scope_eye", -length/2, -length/2 + 0.045, r * 1.25, M("GunRubber"), g, cz=cz, verts=24)
    for i in range(3):
        xx = -length/2 + 0.008 + i * 0.013
        cyl_x("scope_eye_rib", xx, xx + 0.004, r * 1.30, M("GunDetailDark"), g, cz=cz, verts=24)
    cyl_x("scope_lens_rear", -length/2, -length/2 + 0.003, r * 0.95, M("GunLensDark"), g, cz=cz, verts=24)
    knurl_ring_x(-length/2 + 0.058, r * 1.12, g, cz=cz, n=18, w=0.016)
    cyl_z("scope_turret", 0, cz + r * 0.6, top, 0.013, M("GunMetalMid"), g, verts=24)
    for i in range(16):
        a = i * math.pi / 8
        box("scope_turret_knurl", math.cos(a) * 0.0135, top - 0.010,
            0.0028, 0.016, 0.0028, M("GunMetalDark"), g,
            cy=math.sin(a) * 0.0135, bevel=0.0004)
    cyl_z("scope_turret_cap", 0, top - 0.003, top, 0.010, M("GunMetalDark"), g, verts=20)
    cyl_y("scope_wind", 0, cz, 0.012, width - 0.004, M("GunMetalMid"), g, verts=20)
    for sy in (width/2 - 0.005, -(width/2 - 0.005)):
        cyl_y("scope_wind_cap", 0, cz, 0.0135, 0.006, M("GunMetalDark"), g, cy=sy, verts=20)
    cyl_y("scope_parallax", 0.045, cz, 0.011, width - 0.012, M("GunMetalMid"), g, verts=18)
    for dx in (-length * 0.27, length * 0.27):
        box("scope_ring", dx, (cz - 0.007) / 2, 0.018, cz + 0.007, 0.036, M("GunMetalDark"), g)
        cyl_x("scope_ring_band", dx - 0.009, dx + 0.009, r * 1.14, M("GunMetalMid"), g, cz=cz, verts=24)
        box("scope_ring_base", dx, -0.0035, 0.026, 0.007, 0.042, M("GunMetalMid"), g)
        for sy in (0.019, -0.019):
            screw_torx(dx, 0.010, sy, 0.0032, g)
    decal("made", -0.035, cz, 0.042, 0.010, -(r + 0.0012), g, atlas="cb")
    return "attach_%s.glb" % name

def build_red_dot():
    clear(); setup_mats()
    g = "attach_red_dot"
    # AABB .083 x .080 x .034, min (-.041,-.008,-.017)
    box("rd_mount", 0, -0.001, 0.058, 0.014, 0.030, M("GunMetalDark"), g)
    box("rd_clamp", 0, -0.005, 0.050, 0.006, 0.034, M("GunMetalMid"), g)
    for dx in (-0.018, 0.018):
        screw_torx(dx, -0.001, -0.015, 0.0032, g)
    loft_x("rd_body", [(-0.038, 0.032, 0.022, 0.015),
                       (0.0, 0.034, 0.024, 0.017),
                       (0.038, 0.032, 0.022, 0.015)], M("GunPolymer"), g)
    for sy in (0.0155, -0.0155):
        recess_panel(0, 0.032, 0.046, 0.028, sy, g,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    cyl_x("rd_lens_ring", 0.034, 0.0415, 0.019, M("GunMetalDark"), g, cz=0.034, verts=24)
    cyl_x("rd_lens", 0.038, 0.0415, 0.016, M("GunLensRed"), g, cz=0.034, verts=24)
    cyl_x("rd_rear_ring", -0.0415, -0.034, 0.018, M("GunMetalDark"), g, cz=0.034, verts=24)
    cyl_x("rd_rear", -0.0415, -0.038, 0.015, M("GunLensDark"), g, cz=0.034, verts=24)
    cyl_z("rd_turret", -0.006, 0.054, 0.072, 0.012, M("GunMetalMid"), g, verts=20)
    for i in range(12):
        a = i * math.pi / 6
        box("rd_turret_knurl", -0.006 + math.cos(a) * 0.0125, 0.064,
            0.0025, 0.012, 0.0025, M("GunMetalDark"), g,
            cy=math.sin(a) * 0.0125, bevel=0.0004)
    cyl_y("rd_battery", 0.020, 0.024, 0.009, 0.034, M("GunMetalMid"), g, verts=16)
    decal("made", 0, 0.032, 0.036, 0.009, -0.0168, g, atlas="cb")
    return "attach_red_dot.glb"

def build_suppressor():
    clear(); setup_mats()
    g = "attach_suppressor"
    # horizontal X axis: AABB .163 x .046 x .046, x centred
    cyl_x("supp", -0.0815, 0.0815, 0.0215, M("GunMetalDark"), g, verts=32)
    cyl_x("supp_rear", -0.0815, -0.058, 0.023, M("GunMetalMid"), g, verts=32)
    knurl_ring_x(-0.070, 0.021, g, n=18, w=0.014)
    for xx in (-0.030, 0.012, 0.052):  # weld rings + seams
        cyl_x("supp_weld", xx, xx + 0.004, 0.023, M("GunMetalMid"), g, verts=32)
        cyl_x("supp_seam", xx + 0.005, xx + 0.0065, 0.022, M("GunDetailDark"), g, verts=32)
    cyl_x("supp_cap", 0.068, 0.0815, 0.020, M("GunMetalMid"), g, verts=32)
    cyl_x("supp_cap_recess", 0.079, 0.0815, 0.012, M("GunDetailDark"), g, verts=24)
    cyl_x("supp_bore", 0.080, 0.0825, 0.007, M("GunRubber"), g, verts=16)
    decal("made", 0.010, 0.0, 0.055, 0.012, -0.0225, g, atlas="cb")
    return "attach_suppressor.glb"

def build_foregrip():
    clear(); setup_mats()
    g = "attach_foregrip"
    # AABB .057 x .107 x .034, min (-.031,-.098,-.017): mount top .009
    box("fg_mount", 0, 0.002, 0.057, 0.014, 0.032, M("GunMetalDark"), g)
    box("fg_clamp", 0, 0.007, 0.044, 0.005, 0.034, M("GunMetalMid"), g)
    screw_torx(0, 0.002, -0.015, 0.0035, g)
    loft_z("fg_grip", [(-0.004, 0.002, 0.020, 0.016),
                       (-0.040, 0.000, 0.019, 0.017),
                       (-0.075, -0.003, 0.018, 0.016),
                       (-0.096, -0.005, 0.019, 0.015)], M("GunPolymer"), g)
    for i in range(4):  # finger ribs
        box("fg_rib", 0.017 - i * 0.0015, -0.030 - i * 0.017, 0.006, 0.007,
            0.032, M("GunRubber"), g, bevel=0.001)
    for sy in (0.015, -0.015):
        recess_panel(-0.001, -0.052, 0.026, 0.062, sy, g,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    box("fg_cap", -0.005, -0.095, 0.040, 0.006, 0.032, M("GunRubber"), g)
    cyl_z("fg_cap_screw", -0.005, -0.098, -0.092, 0.006, M("GunMetalMid"), g, verts=14)
    return "attach_foregrip.glb"

def build_ext_mag():
    clear(); setup_mats()
    g = "attach_ext_mag"
    # AABB .100 x .210 x .030, min (-.031,-.191,-.016)
    mag_loft("ext_mag", [(-0.008, 0.014), (0.000, -0.065),
                         (0.022, -0.138), (0.042, -0.176)],
             0.021, 0.028, M("GunMagSteel"), group=g)
    box("ext_mag_feed", -0.010, 0.012, 0.040, 0.014, 0.024, M("GunMetalMid"), g)
    for i in range(4):
        cyl_y("ext_mag_witness", 0.016 + i * 0.007, -0.100 - i * 0.018,
              0.003, 0.030, M("GunRubber"), g, verts=10)
    decal("mag35", 0.032, -0.155, 0.028, 0.024, -0.0155, g, atlas="cb")
    decal("made", 0.004, -0.060, 0.040, 0.011, 0.0155, g, atlas="cb")
    return "attach_ext_mag.glb"

def build_laser():
    clear(); setup_mats()
    g = "attach_laser"
    # AABB .070 x .044 x .026, min (-.029,-.017,-.013)
    loft_x("laser", [(-0.029, 0.004, 0.016, 0.011),
                     (0.004, 0.005, 0.018, 0.013),
                     (0.032, 0.004, 0.015, 0.011)], M("GunPolymer"), g)
    recess_panel(0.0, 0.004, 0.038, 0.020, -0.0115, g,
                 inner=M("GunPolymer"), frame=M("GunPolymer"))
    screw_torx(-0.018, 0.011, -0.012, 0.0028, g)
    screw_torx(0.016, -0.003, -0.012, 0.0028, g)
    cyl_x("laser_ring", 0.030, 0.038, 0.010, M("GunMetalDark"), g, cz=0.004, verts=20)
    cyl_x("laser_lens", 0.037, 0.041, 0.0065, M("GunLensRed"), g, cz=0.004, verts=16)
    box("laser_switch", -0.016, 0.021, 0.020, 0.007, 0.014, M("GunRubber"), g)
    for i in range(3):
        box("laser_switch_rib", -0.022 + i * 0.006, 0.0245, 0.003, 0.003,
            0.015, M("GunDetailDark"), g, bevel=0.0005)
    box("laser_clamp", 0.002, -0.014, 0.036, 0.007, 0.020, M("GunMetalMid"), g)
    decal("made", 0.0, 0.004, 0.032, 0.009, 0.0128, g, atlas="cb")
    return "attach_laser.glb"

BUILDERS = {
    "scope_2x": lambda: build_scope("scope_2x", 0.169, 0.060, 0.074),
    "scope_4x": lambda: build_scope("scope_4x", 0.212, 0.065, 0.076),
    "scope_8x": lambda: build_scope("scope_8x", 0.260, 0.071, 0.078),
    "red_dot": build_red_dot,
    "suppressor": build_suppressor,
    "foregrip": build_foregrip,
    "ext_mag": build_ext_mag,
    "laser": build_laser,
}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
