# TDM Arena v4.1 gun DETAIL pass part 2 (remaining 9 guns; v4.0 did
# Viper/Bear/Wasp/Falcon). Own procedural parts only, no assets.
# Rebuilds each gun from its builder, then adds receiver screws/pins,
# panel lines, rail grooves, mag ribs/witness holes, grip/stock texture
# ribs, selector/safety detail, muzzle slots/bores, sight detail.
# Material names unchanged -> WeaponSkins/attachments keep working.
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/detail_guns_v41.py -- old|new|<gun>
#   old = marksman/twin/longshot/buzzsaw (v37/v38 builders)
#   new = ridge/kite/hornet/pistol/pump/crossbow (v40 builders)
import os, sys, math
_here = os.path.dirname(os.path.abspath(__file__))
_arg = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "old"
OLD = ["marksman", "twin", "longshot", "buzzsaw"]
NEW = ["ridge", "kite", "hornet", "pistol", "pump", "crossbow"]
if _arg in OLD or _arg == "old":
    _src = open(os.path.join(_here, "build_guns_v38.py")).read()
    exec(_src.split("\nBUILDERS =")[0])  # v36 helpers + v37 + v38 builders
else:
    _src = open(os.path.join(_here, "build_guns_v40.py")).read()
    exec(_src.split("\nBUILDERS =")[0])  # v36 helpers + v40 builders

DK = lambda: mat("GunDetailDark", (0.012, 0.012, 0.014), 0.95, 0.0)
MD = lambda: M("GunMetalDark")
MM = lambda: M("GunMetalMid")

def screw(x, z, cy, r=0.0045, group="body"):
    cyl_y("screw", x, z, r, 0.005, MM(), group, cy=cy, verts=12)
    box("screw_slot", x, z, r * 1.5, 0.0016, 0.006, DK(), group, cy=cy,
        bevel=0.0004)

def pin(x, z, half_w, r=0.004):
    cyl_y("pin", x, z, r, half_w * 2 + 0.004, MM(), verts=12)

def panel(x1, x2, z, cy):
    box("panel_line", (x1 + x2) / 2, z, x2 - x1, 0.0022, 0.003, DK(),
        cy=cy, bevel=0.0004)

def grip_ribs(cx, z_top, z_bot, half_w, rake=0.28, n=6, w=0.034):
    for i in range(n):
        t = i / max(n - 1, 1)
        z = z_top + (z_bot - z_top) * t
        x = cx - (z_top - z) * math.tan(rake) * 0.55
        for sy in (half_w, -half_w):
            box("grip_rib", x, z, w, 0.004, 0.003, DK(), cy=sy,
                rot_y=rake, bevel=0.0005)

def checkering(x1, x2, z, cy, n=7, h=0.045, rake=0.5):
    """Diagonal wood checkering grooves on a stock/forend face."""
    for i in range(n):
        x = x1 + (x2 - x1) * i / max(n - 1, 1)
        box("checker", x, z, 0.0018, h * 0.62, 0.0025, DK(), cy=cy,
            rot_y=rake, bevel=0.0003)
        box("checker2", x, z, 0.0018, h * 0.62, 0.0025, DK(), cy=cy,
            rot_y=-rake, bevel=0.0003)

def rail_grooves(x1, x2, z, half_w, step=0.0185):
    x = x1
    while x < x2:
        for sy in (half_w, -half_w):
            box("rail_groove", x, z, 0.003, 0.010, 0.002, DK(), cy=sy,
                bevel=0.0003)
        x += step

def vents(x1, x2, z, cy, n=6, r=0.0038):
    for i in range(n):
        x = x1 + (x2 - x1) * i / max(n - 1, 1)
        cyl_y("vent", x, z, r, 0.004, DK(), cy=cy, verts=10)

def mag_witness(xs_zs, half_w, group="mag"):
    for x, z in xs_zs:
        for sy in (half_w, -half_w):
            cyl_y("mag_witness", x, z, 0.0032, 0.004, DK(), group, cy=sy,
                  verts=10)

def mag_ribs_h(x, zs, sx, width, group="mag"):
    for z in zs:
        box("mag_rib2", x, z, sx, 0.005, width, DK(), group, bevel=0.0005)

def muzzle_slots(x1, x2, r, cz=0.0, n=4):
    for i in range(n):
        ang = i * math.pi / 2 + math.pi / 4
        box("muzzle_slot", (x1 + x2) / 2, cz + math.sin(ang) * r * 0.92,
            x2 - x1, 0.006, 0.006, DK(), cy=math.cos(ang) * r * 0.92,
            bevel=0.0005)

def butt_ribs(x, z1, z2, width, n=5):
    for i in range(n):
        z = z1 + (z2 - z1) * i / max(n - 1, 1)
        box("butt_rib", x, z, 0.004, 0.009, width, DK(), bevel=0.0005)

def sling_stud(x, z):
    cyl_z("sling_stud", x, z - 0.014, z, 0.004, MM(), verts=10)
    cyl_y("sling_loop", x, z - 0.016, 0.008, 0.003, MM(), verts=12)

def turret_knurl(cx, cz, group, r=0.0145):
    for i in range(6):
        ang = i * math.pi / 3
        box("turret_knurl", cx + math.cos(ang) * r, cz, 0.003, 0.016,
            0.003, DK(), group, cy=math.sin(ang) * r, bevel=0.0003)

# ================= MARKSMAN (Kar98) =================
def detail_marksman():
    for sy in (0.024, -0.024):
        screw(0.325, 0.008, sy); screw(0.465, 0.008, sy)
        panel(0.305, 0.488, -0.014, sy)            # receiver/stock line
        cyl_y("crossbolt", 0.560, -0.030, 0.009, 0.004, MM(), cy=sy,
              verts=14)                            # stock crossbolt disc
        screw(0.625, -0.014, sy + (0.003 if sy > 0 else -0.003), 0.0035)
        screw(0.865, -0.010, sy + (0.003 if sy > 0 else -0.003), 0.0035)
        checkering(0.620, 0.820, -0.032, sy * 0.96, n=8, h=0.038)
        panel(0.520, 0.885, 0.020, sy * 0.82)      # handguard seam
    pin(0.360, -0.002, 0.023, 0.0032)
    # floorplate screws + trigger-guard screws
    screw(0.395, -0.068, 0.019, 0.0035); screw(0.450, -0.068, 0.019, 0.0035)
    screw(0.395, -0.068, -0.019, 0.0035); screw(0.450, -0.068, -0.019, 0.0035)
    # safety flag + extractor claw + bolt-shroud ribs
    box("safety_flag", 0.272, 0.040, 0.014, 0.022, 0.008, MM(), rot_y=0.3)
    box("extractor", 0.345, 0.028, 0.050, 0.006, 0.004, MM(), cy=-0.019)
    for i in range(3):
        cyl_x("shroud_rib", 0.272 + i * 0.008, 0.275 + i * 0.008, 0.021,
              DK(), cz=0.014, verts=14)
    # rear-sight graduation ticks + front hood screw
    for i in range(5):
        box("rs_tick", 0.492 + i * 0.009, 0.047 + i * 0.0015, 0.003, 0.003,
            0.022, DK(), bevel=0.0003)
    screw(1.035, 0.026, 0.015, 0.0032); screw(1.035, 0.026, -0.015, 0.0032)
    # cleaning rod under barrel + muzzle bore + buttplate screws
    cyl_x("clean_rod", 0.700, 0.925, 0.0035, MM(), cz=-0.040, verts=8)
    cyl_x("rod_tip", 0.920, 0.930, 0.005, MD(), cz=-0.040, verts=8)
    cyl_x("muzzle_bore", 1.108, 1.112, 0.0045, DK(), cz=0.012, verts=12)
    screw(0.004, -0.020, 0.014, 0.0035); screw(0.004, -0.105, 0.014, 0.0035)
    sling_stud(0.760, -0.058)
    turret_knurl(0.400, 0.079, "attach_scope_4x")

# ================= TWIN (S686 over/under) =================
def detail_twin():
    for sy in (0.027, -0.027):
        screw(0.318, 0.018, sy); screw(0.318, -0.028, sy)
        panel(0.300, 0.440, 0.036, sy)             # receiver engraving line
        panel(0.300, 0.440, -0.036, sy)
        cyl_y("hinge_cap", 0.428, -0.018, 0.013, 0.004, MM(), cy=sy,
              verts=14)
        checkering(0.470, 0.680, -0.034, sy * 0.96, n=8, h=0.040)
        checkering(0.055, 0.165, -0.055, sy * 0.90, n=6, h=0.055)
    pin(0.360, -0.030, 0.026, 0.0035)              # ejector pin
    # top-lever thumb ribs + safety ribs
    for i in range(4):
        box("lever_rib", 0.312 + i * 0.011, 0.058, 0.004, 0.004, 0.018,
            DK(), bevel=0.0003)
        box("safety_rib", 0.292 + i * 0.006, 0.046, 0.003, 0.003, 0.016,
            DK(), bevel=0.0003)
    # ventilated-rib cross grooves + barrel web panel lines
    x = 0.470
    while x < 1.060:
        box("rib_groove", x, 0.059, 0.003, 0.003, 0.016, DK(), bevel=0.0003)
        x += 0.024
    for sy in (0.011, -0.011):
        panel(0.460, 1.060, 0.015, sy)
    # forend latch screw, buttpad ribs, choke knurl rings
    screw(0.575, -0.060, 0.013, 0.0035); screw(0.575, -0.060, -0.013, 0.0035)
    butt_ribs(0.001, -0.115, -0.010, 0.046)
    for cz in (0.030, 0.000):
        for i in range(3):
            cyl_x("choke_knurl", 1.060 + i * 0.008, 1.063 + i * 0.008,
                  0.0195, DK(), "attach_choke", cz=cz, verts=18)

# ================= LONGSHOT (AWM) =================
def detail_longshot():
    for sy in (0.030, -0.030):
        screw(0.370, 0.040, sy); screw(0.570, 0.040, sy)
        screw(0.370, -0.002, sy); screw(0.570, -0.002, sy)
        panel(0.345, 0.595, 0.012, sy)
        vents(0.620, 0.800, -0.018, sy * 1.05, n=6)
    pin(0.400, 0.005, 0.029, 0.0035)
    rail_grooves(0.360, 0.590, 0.061, 0.018)
    # cheek-riser screws + stock texture lines + thumbhole edge line
    screw(0.060, 0.048, 0.027, 0.0035); screw(0.165, 0.048, 0.027, 0.0035)
    screw(0.060, 0.048, -0.027, 0.0035); screw(0.165, 0.048, -0.027, 0.0035)
    for sy in (0.025, -0.025):
        panel(0.030, 0.165, -0.040, sy)
        panel(0.180, 0.360, 0.018, sy * 0.94)
        checkering(0.600, 0.800, -0.042, sy * 1.28, n=7, h=0.034)
    grip_ribs(0.312, -0.030, -0.125, 0.020, rake=-0.22, n=6, w=0.040)
    butt_ribs(-0.001, -0.120, 0.030, 0.050, n=6)
    # safety + bolt-shroud ribs + mag ribs/witness (body + ext)
    box("safety", 0.345, 0.048, 0.020, 0.010, 0.010, MM(), cy=-0.024)
    for i in range(3):
        cyl_x("shroud_rib", 0.344 + i * 0.008, 0.347 + i * 0.008, 0.022,
              DK(), cz=0.030, verts=14)
    mag_ribs_h(0.511, [-0.035, -0.088], 0.078, 0.037)
    mag_witness([(0.511, -0.048), (0.511, -0.075)], 0.018)
    mag_ribs_h(0.507, [-0.045, -0.095, -0.140], 0.096, 0.043,
               "attach_ext_mag")
    mag_witness([(0.507, -0.070), (0.507, -0.118)], 0.021,
                "attach_ext_mag")
    # bipod leg segment rings + foot ribs + muzzle-brake dark slots
    for sy in (0.033, -0.033):
        for bx in (0.660, 0.720):
            cyl_x("bipod_ring", bx, bx + 0.008, 0.009, MM(), cz=-0.074,
                  cy=sy, verts=12)
        for i in range(3):
            box("foot_rib", 0.596 + i * 0.009, -0.074, 0.003, 0.018,
                0.022, DK(), cy=sy, bevel=0.0003)
    muzzle_slots(1.196, 1.242, 0.023, cz=0.028)
    sling_stud(0.700, -0.068); sling_stud(0.120, -0.136)
    turret_knurl(0.470, 0.105, "attach_scope_8x", r=0.0155)

# ================= BUZZSAW (M249) =================
def detail_buzzsaw():
    for sy in (0.035, -0.035):
        for rx, rz in [(0.270, 0.035), (0.270, -0.025), (0.420, 0.040),
                       (0.565, 0.035), (0.565, -0.025)]:
            cyl_y("rivet", rx, rz, 0.0035, 0.004, MM(), cy=sy, verts=10)
        panel(0.255, 0.585, -0.040, sy)
        panel(0.300, 0.560, 0.082, sy * 0.88)      # feed-cover seam
    pin(0.320, -0.010, 0.034, 0.0035); pin(0.520, -0.010, 0.034, 0.0035)
    rail_grooves(0.320, 0.545, 0.094, 0.018)
    # feed-cover ribs + latch ribs + selector marks
    for i in range(6):
        box("cover_rib", 0.330 + i * 0.042, 0.091, 0.008, 0.004, 0.058,
            DK(), bevel=0.0004)
    for i in range(3):
        box("sel_mark", 0.330, -0.030 + i * 0.013, 0.010, 0.002, 0.003,
            MM(), cy=-0.035, bevel=0.0003)
    # belt-box latch + panel lines (mag + ext), carry-handle ribs
    for grp, hw, zbot in [("mag", 0.045, -0.150),
                          ("attach_ext_mag", 0.049, -0.172)]:
        box("belt_latch", 0.498, -0.085, 0.040, 0.030, 0.006, MM(), grp,
            cy=hw, bevel=0.001)
        box("belt_latch", 0.498, -0.085, 0.040, 0.030, 0.006, MM(), grp,
            cy=-hw, bevel=0.001)
        for sy in (hw, -hw):
            box("belt_panel", 0.498, zbot, 0.150, 0.003, 0.003, DK(), grp,
                cy=sy, bevel=0.0004)
    for i in range(7):
        cyl_x("handle_rib", 0.652 + i * 0.022, 0.656 + i * 0.022, 0.014,
              DK(), cz=0.108, cy=0.016, verts=14)
    grip_ribs(0.308, -0.060, -0.135, 0.019, rake=0.24, n=6, w=0.038)
    for sy in (0.027, -0.027):
        panel(0.030, 0.240, -0.030, sy)
        vents(0.620, 0.810, 0.038, sy * 1.22, n=5, r=0.0032)
    butt_ribs(0.001, -0.100, 0.030, 0.052, n=6)
    # charging-knob ribs + gas-reg knurl + bipod rings + fh slots
    for i in range(3):
        box("charge_rib", 0.535 + i * 0.010, -0.018, 0.003, 0.022, 0.020,
            DK(), cy=-0.070, bevel=0.0003)
    for i in range(3):
        cyl_x("gas_knurl", 0.882 + i * 0.007, 0.885 + i * 0.007, 0.015,
              DK(), cz=-0.020, verts=14)
    for sy in (0.036, -0.036):
        cyl_x("bipod_ring", 0.700, 0.708, 0.009, MM(), cz=-0.052, cy=sy,
              verts=12)
    muzzle_slots(0.990, 1.028, 0.017, cz=0.028)

# ================= RIDGE (M24) =================
def detail_ridge():
    for sy in (0.026, -0.026):
        screw(0.335, 0.032, sy); screw(0.545, 0.032, sy)
        screw(0.335, 0.002, sy)
        panel(0.315, 0.565, -0.008, sy)
        vents(0.600, 0.780, -0.028, sy * 0.96, n=6)
        panel(0.040, 0.300, -0.030, sy * 0.90)     # stock texture line
    pin(0.380, 0.000, 0.025, 0.0032)
    rail_grooves(0.330, 0.555, 0.052, 0.018)
    screw(0.060, 0.045, 0.026, 0.0035); screw(0.200, 0.045, 0.026, 0.0035)
    screw(0.060, 0.045, -0.026, 0.0035); screw(0.200, 0.045, -0.026, 0.0035)
    # bolt knob (sphere) + safety + extractor
    cyl_y("bolt_stem", 0.400, 0.012, 0.006, 0.030, MM(), cy=-0.045)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10,
        radius=0.014, location=(0.400, -0.062, -0.002))
    knob = bpy.context.active_object; knob.name = "bolt_knob"
    finish(knob, MD(), "body", 0)
    box("safety", 0.330, 0.038, 0.018, 0.010, 0.008, MM(), cy=-0.022)
    box("extractor", 0.420, 0.030, 0.045, 0.006, 0.004, MM(), cy=-0.026)
    grip_ribs(0.348, -0.050, -0.125, 0.018, n=6)
    mag_ribs_h(0.500, [-0.055, -0.095], 0.077, 0.037)
    mag_witness([(0.500, -0.075)], 0.018)
    mag_ribs_h(0.500, [-0.065, -0.110], 0.082, 0.039, "attach_ext_mag")
    mag_witness([(0.500, -0.088), (0.500, -0.132)], 0.019,
                "attach_ext_mag")
    muzzle_slots(1.050, 1.082, 0.017)
    cyl_x("muzzle_bore", 1.088, 1.092, 0.005, DK(), verts=12)
    butt_ribs(0.001, -0.065, 0.025, 0.048)
    sling_stud(0.720, -0.055); sling_stud(0.100, -0.078)
    turret_knurl(0.440, 0.100, "attach_scope_4x")

# ================= KITE (SKS-type DMR) =================
def detail_kite():
    for sy in (0.025, -0.025):
        screw(0.345, 0.038, sy); screw(0.575, 0.038, sy)
        panel(0.325, 0.595, 0.000, sy)
        checkering(0.620, 0.830, -0.002, sy * 0.96, n=8, h=0.042)
        checkering(0.060, 0.200, -0.028, sy * 0.90, n=6, h=0.045)
        vents(0.640, 0.820, 0.022, sy * 0.96, n=5, r=0.0032)
    pin(0.400, 0.005, 0.024, 0.0032)
    rail_grooves(0.360, 0.565, 0.058, 0.017)
    # charging handle + ejection port + selector
    cyl_y("charging", 0.540, 0.030, 0.007, 0.035, MM(), cy=-0.038)
    box("charge_knob", 0.540, 0.030, 0.030, 0.018, 0.016, MD(), cy=-0.058)
    box("eject_port", 0.470, 0.034, 0.070, 0.020, 0.003, DK(), cy=-0.025)
    for i in range(3):
        box("sel_mark", 0.385, -0.012 + i * 0.012, 0.009, 0.002, 0.003,
            MM(), cy=-0.025, bevel=0.0003)
    grip_ribs(0.368, -0.048, -0.122, 0.018, n=6)
    mag_witness([(0.538, -0.085), (0.546, -0.122)], 0.015)
    mag_witness([(0.540, -0.095), (0.552, -0.145)], 0.016,
                "attach_ext_mag")
    # front sight hood + post, gas tube, cleaning rod, bayonet lug
    bpy.ops.mesh.primitive_torus_add(major_radius=0.015, minor_radius=0.003,
        major_segments=18, minor_segments=8, location=(0.940, 0, 0.062),
        rotation=(0, math.radians(90), 0))
    hood = bpy.context.active_object; hood.name = "fs_hood"
    finish(hood, MD(), "body", 0)
    cyl_z("fs_post", 0.940, 0.045, 0.068, 0.0028, MM())
    cyl_x("gas_tube", 0.600, 0.860, 0.008, MM(), cz=0.042, verts=12)
    cyl_x("clean_rod", 0.620, 0.920, 0.0032, MM(), cz=-0.038, verts=8)
    box("bayonet_lug", 0.900, -0.022, 0.028, 0.012, 0.010, MD())
    muzzle_slots(0.994, 1.016, 0.013)
    cyl_x("muzzle_bore", 1.018, 1.022, 0.004, DK(), verts=12)
    butt_ribs(0.001, -0.060, 0.020, 0.046)
    sling_stud(0.760, -0.042)
    turret_knurl(0.460, 0.105, "attach_scope_4x")

# ================= HORNET (Vector-type SMG) =================
def detail_hornet():
    for sy in (0.028, -0.028):
        screw(0.160, 0.040, sy); screw(0.440, 0.040, sy)
        screw(0.160, -0.012, sy); screw(0.440, -0.012, sy)
        panel(0.140, 0.465, 0.052, sy)             # upper/lower split
        panel(0.020, 0.130, 0.010, sy * 0.80)      # stock texture
        vents(0.180, 0.420, 0.068, sy * 0.90, n=6, r=0.0032)
    pin(0.200, 0.005, 0.027, 0.0032); pin(0.410, 0.005, 0.027, 0.0032)
    rail_grooves(0.180, 0.465, 0.088, 0.017)
    # ejection port + charging handle + selector marks
    box("eject_port", 0.360, 0.038, 0.060, 0.022, 0.003, DK(), cy=-0.028)
    cyl_y("charging", 0.180, 0.045, 0.007, 0.030, MM(), cy=-0.040)
    for i in range(3):
        box("sel_mark", 0.262, -0.016 + i * 0.012, 0.009, 0.002, 0.003,
            MM(), cy=-0.028, bevel=0.0003)
    grip_ribs(0.228, -0.048, -0.120, 0.018, rake=0.18, n=6)
    grip_ribs(0.472, -0.035, -0.100, 0.020, rake=-0.10, n=5, w=0.038)
    mag_ribs_h(0.385, [-0.070, -0.115, -0.160], 0.044, 0.035)
    mag_witness([(0.385, -0.092), (0.385, -0.138)], 0.017)
    mag_ribs_h(0.385, [-0.085, -0.145, -0.205], 0.048, 0.037,
               "attach_ext_mag")
    mag_witness([(0.385, -0.115), (0.385, -0.175)], 0.018,
                "attach_ext_mag")
    muzzle_slots(0.600, 0.632, 0.015)
    cyl_x("muzzle_bore", 0.638, 0.642, 0.0045, DK(), verts=12)
    butt_ribs(0.001, -0.038, 0.038, 0.044)
    pin(0.135, 0.010, 0.024, 0.005)                # stock hinge pin

# ================= PISTOL (P-9) =================
def detail_pistol():
    for sy in (0.018, -0.018):
        panel(0.025, 0.205, 0.018, sy)             # slide/frame split
        panel(0.025, 0.195, 0.050, sy)             # slide top line
        checkering(0.045, 0.075, -0.072, sy, n=5, h=0.055, rake=0.45)
    # front slide serrations (rear already in builder)
    for i in range(5):
        box("serration_f", 0.168 + i * 0.011, 0.035, 0.005, 0.036, 0.037,
            MM(), bevel=0.0008)
    # ejection port + extractor + barrel hood
    box("eject_port", 0.128, 0.042, 0.042, 0.020, 0.003, DK(), cy=-0.018)
    box("extractor", 0.102, 0.048, 0.018, 0.006, 0.003, MM(), cy=-0.018)
    box("barrel_hood", 0.128, 0.054, 0.040, 0.006, 0.026, MM())
    # accessory rail grooves under frame + takedown/slide-stop/mag-release
    for i in range(4):
        box("rail_groove", 0.140 + i * 0.016, -0.014, 0.004, 0.008, 0.034,
            DK(), bevel=0.0003)
    pin(0.145, 0.002, 0.016, 0.004)
    box("slide_stop", 0.088, 0.010, 0.028, 0.008, 0.004, MD(), cy=-0.018)
    cyl_y("mag_release", 0.082, -0.018, 0.007, 0.005, MD(), cy=-0.018,
          verts=12)
    # sight dots + striker plate + backstrap ribs
    cyl_x("dot_rear", 0.015, 0.018, 0.003, MM(), cz=0.062, cy=0.009,
          verts=8)
    cyl_x("dot_rear", 0.015, 0.018, 0.003, MM(), cz=0.062, cy=-0.009,
          verts=8)
    cyl_x("dot_front", 0.203, 0.206, 0.0028, MM(), cz=0.062, verts=8)
    box("striker_plate", 0.014, 0.035, 0.004, 0.036, 0.030, DK())
    for i in range(5):
        box("backstrap_rib", 0.033 + i * 0.002, -0.040 - i * 0.018, 0.004,
            0.005, 0.036, DK(), rot_y=0.18, bevel=0.0003)
    # mag base + ext mag ribs/witness, muzzle bore
    for i in range(3):
        box("magbase_rib", 0.036 + i * 0.016, -0.138, 0.004, 0.016, 0.038,
            DK(), "mag", bevel=0.0003)
    mag_ribs_h(0.052, [-0.155, -0.180], 0.048, 0.037, "attach_ext_mag")
    mag_witness([(0.052, -0.168)], 0.018, "attach_ext_mag")
    cyl_x("muzzle_bore", 0.223, 0.227, 0.004, DK(), cz=0.035, verts=12)

# ================= PUMP (P-12) =================
def detail_pump():
    for sy in (0.027, -0.027):
        screw(0.345, 0.038, sy); screw(0.535, 0.038, sy)
        screw(0.345, -0.002, sy)
        panel(0.325, 0.555, -0.012, sy)
        checkering(0.640, 0.800, -0.014, sy, n=7, h=0.042)
        checkering(0.060, 0.200, -0.025, sy * 0.90, n=6, h=0.045)
    pin(0.400, 0.005, 0.026, 0.0035); pin(0.500, 0.005, 0.026, 0.0035)
    # ejection port + carrier + action bars
    box("eject_port", 0.470, 0.032, 0.075, 0.026, 0.003, DK(), cy=-0.027)
    box("carrier", 0.440, -0.022, 0.060, 0.010, 0.030, MM())
    for sy in (0.020, -0.020):
        box("action_bar", 0.585, -0.002, 0.110, 0.008, 0.004, MM(), cy=sy)
    # mag-tube cap knurl + barrel rib + bead + safety
    for i in range(3):
        cyl_x("tube_knurl", 0.938 + i * 0.008, 0.941 + i * 0.008, 0.013,
              DK(), cz=-0.008, verts=16)
    box("barrel_rib", 0.780, 0.048, 0.460, 0.004, 0.010, MD(), bevel=0.0005)
    cyl_z("bead", 0.985, 0.058, 0.068, 0.0035, MM())
    cyl_y("safety", 0.380, -0.018, 0.006, 0.058, MD(), verts=12)
    grip_ribs(0.348, -0.050, -0.125, 0.018, n=6)
    cyl_x("muzzle_bore", 1.018, 1.022, 0.008, DK(), cz=0.032, verts=14)
    for i in range(3):
        cyl_x("choke_knurl", 1.010 + i * 0.014, 1.014 + i * 0.014, 0.0175,
              DK(), "attach_choke", cz=0.032, verts=18)
    butt_ribs(0.001, -0.062, 0.022, 0.048)
    sling_stud(0.900, -0.024); sling_stud(0.100, -0.075)

# ================= CROSSBOW (XB-1) =================
def detail_crossbow():
    for sy in (0.022, -0.022):
        screw(0.280, 0.028, sy); screw(0.680, 0.028, sy)
        panel(0.240, 0.720, 0.002, sy)
        panel(0.040, 0.280, -0.025, sy)            # stock texture line
    rail_grooves(0.300, 0.700, 0.042, 0.016)
    # limb bolts + cam screws/axles + limb panel lines
    for side in (-1, 1):
        cyl_z("limb_bolt", 0.760, 0.005, 0.055, 0.009, MM(), cy=side * 0.10,
              verts=12)
        cyl_z("cam_axle", 0.680, 0.012, 0.058, 0.008, MD(), cy=side * 0.33,
              verts=12)
        screw(0.680, 0.035, side * 0.341, 0.004)
        box("limb_line", 0.745, 0.032, 0.160, 0.003, 0.003, DK(),
            cy=side * 0.17, rot_y=0.10, bevel=0.0003)
        # string serving wraps near cams
        for i in range(4):
            box("serving", 0.680, 0.038, 0.009, 0.009, 0.006, MM(),
                cy=side * (0.26 + i * 0.018), bevel=0.0003)
    # cable slide + safety + stirrup (foot loop) at front
    box("cable_slide", 0.600, 0.010, 0.030, 0.014, 0.030, MD())
    box("safety", 0.340, 0.030, 0.022, 0.010, 0.010, MM(), cy=-0.020)
    for sy in (0.045, -0.045):
        cyl_x("stirrup_arm", 0.720, 0.800, 0.006, MD(), cz=-0.020, cy=sy,
              verts=10)
    cyl_y("stirrup_bar", 0.800, -0.020, 0.006, 0.100, MD(), verts=10)
    grip_ribs(0.308, -0.045, -0.118, 0.018, n=6)
    grip_ribs(0.578, -0.030, -0.088, 0.020, rake=-0.08, n=5, w=0.040)
    # bolt fletching vanes + quiver ribs
    for ang in (0.0, 2.094, 4.189):
        box("vane", 0.475, 0.045 + math.sin(ang) * 0.010, 0.055, 0.016,
            0.002, M("GunPolymerGrey"), cy=math.cos(ang) * 0.010,
            bevel=0.0003)
    for i in range(4):
        box("quiver_rib", 0.210 + i * 0.060, -0.090, 0.008, 0.054, 0.064,
            DK(), "attach_quiver", bevel=0.0005)
    butt_ribs(0.001, -0.058, 0.018, 0.046)
    turret_knurl(0.420, 0.087, "attach_scope_4x")

JOBS_OLD = {"marksman": (build_marksman, detail_marksman),
            "twin": (build_twin, detail_twin),
            "longshot": (build_longshot, detail_longshot),
            "buzzsaw": (build_buzzsaw, detail_buzzsaw)} \
    if (_arg in OLD or _arg == "old") else {}
JOBS_NEW = {} if JOBS_OLD else {
    "ridge": (build_ridge, detail_ridge),
    "kite": (build_kite, detail_kite),
    "hornet": (build_hornet, detail_hornet),
    "pistol": (build_pistol, detail_pistol),
    "pump": (build_pump, detail_pump),
    "crossbow": (build_crossbow, detail_crossbow)}
for name, (build, detail) in {**JOBS_OLD, **JOBS_NEW}.items():
    if _arg in ("old", "new", name):
        fname = build()
        detail()
        export(fname)
        print("[V41DETAIL] %s done parts=%d" % (name, len(PARTS)))
