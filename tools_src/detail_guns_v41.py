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
    """CB torx screw (v36 screw_torx helper, BZ system)."""
    screw_torx(x, z, cy, r, group)

def pin(x, z, half_w, r=0.004):
    """CB domed pin dono siron par."""
    pin_domed(x, z, half_w, r)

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
        cyl_y("crossbolt", 0.560, -0.023, 0.009, 0.004, MM(), cy=sy,
              verts=12)  # GG groove se oopar wood par; funding
        screw(0.625, -0.014, sy + (0.003 if sy > 0 else -0.003), 0.0035)
        screw(0.865, -0.010, sy + (0.003 if sy > 0 else -0.003), 0.0035)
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
              DK(), cz=0.014, verts=12)  # GG funding
    # rear-sight graduation ticks + front hood screw
    for i in range(5):
        box("rs_tick", 0.492 + i * 0.009, 0.047 + i * 0.0015, 0.003, 0.003,
            0.022, DK(), bevel=0.0003)
    screw(1.035, 0.026, 0.015, 0.0032); screw(1.035, 0.026, -0.015, 0.0032)
    # cleaning rod under barrel + muzzle bore + buttplate screws
    cyl_x("clean_rod", 0.700, 0.925, 0.0035, MM(), cz=-0.040, verts=8)
    cyl_x("rod_tip", 0.920, 0.930, 0.005, MD(), cz=-0.040, verts=8)
    cyl_x("muzzle_bore", 1.106, 1.110, 0.0045, DK(), cz=0.012, verts=12)  # CC AABB exact
    screw(0.004, -0.020, 0.014, 0.0035); screw(0.004, -0.105, 0.014, 0.0035)
    sling_stud(0.760, -0.058)
    turret_knurl(0.400, 0.079, "attach_scope_4x")
    # FU floorplate spine: stamped longitudinal spine + transverse
    # stiffeners dono taraf (flat grey strip read khatam). 10 bevel-0
    # boxes = 120 tris, funding builder knob/disc seg.
    for sy in (0.0195, -0.0195):
        box("floor_spine", 0.423, -0.068, 0.068, 0.0035, 0.0025, MM(),  # FU host-mat, slot nahi
            cy=sy, bevel=0)
        for fx in (0.395, 0.414, 0.433, 0.452):
            box("floor_rib", fx, -0.068, 0.003, 0.010, 0.0025, MM(),
                cy=sy, bevel=0)

# ================= TWIN (S686 over/under) =================
def detail_twin():
    for sy in (0.027, -0.027):
        screw(0.318, 0.018, sy); screw(0.318, -0.028, sy)
        # CG engraved recess plate + domed hinge builder mein
        # child AB: X-box checkering hata di (laces jaisi lagti thi);
        # walnut 512 grain + wrist ribs hi surface read dete hain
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
    # CG choke knurl_ring builder mein

# ================= LONGSHOT (AWM) =================
def detail_longshot():
    for sy in (0.030, -0.030):
        screw(0.370, 0.040, sy); screw(0.570, 0.040, sy)
        screw(0.370, -0.002, sy); screw(0.570, -0.002, sy)
    pin(0.400, 0.005, 0.029, 0.0035)
    # CG recess/picatinny/vent_hole builder mein
    # cheek-riser screws + stock texture lines + thumbhole edge line
    # GE cheek wheels (r 12mm) se clear screws
    screw(0.100, 0.052, 0.027, 0.0035); screw(0.185, 0.046, 0.027, 0.0035)
    screw(0.100, 0.052, -0.027, 0.0035); screw(0.185, 0.046, -0.027, 0.0035)
    # CG loft stock/forend par panel lines float karti theen — hata di
    # grip stipple/recess builder mein
    butt_ribs(0.001, -0.120, 0.030, 0.050, n=6)  # CG AABB lambai exact
    # safety + bolt-shroud ribs + mag ribs/witness (body + ext)
    box("safety", 0.345, 0.048, 0.020, 0.010, 0.010, MM(), cy=-0.024)
    for i in range(3):
        cyl_x("shroud_rib", 0.344 + i * 0.008, 0.347 + i * 0.008, 0.022,
              DK(), cz=0.030, verts=14)
    mag_witness([(0.511, -0.046), (0.511, -0.066)], 0.0175)
    # CG mag_loft radius ribs builder mein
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
    # FU mag spine: segmented vertical stiffener dono taraf, body +
    # ext (spine band edge_frac mag se aadha tha — plain spine).
    # 20 bevel-0 boxes = 240 tris, funding builder seg trims.
    for sy in (0.0172, -0.0172):
        for i in range(4):
            box("mag_spine", 0.511, -0.032 - i * 0.019, 0.006, 0.014,
                0.0025, M("GunMagSteel"), "mag", cy=sy, bevel=0)  # FU host-mat
    for sy in (0.0207, -0.0207):
        for i in range(6):
            box("mag_spine", 0.509, -0.040 - i * 0.021, 0.007, 0.016,
                0.0025, M("GunMagSteel"), "attach_ext_mag", cy=sy, bevel=0)
    turret_knurl(0.470, 0.105, "attach_scope_8x", r=0.0155)
    for rx in (0.585, 0.610):  # objective bell rings
        cyl_x("obj_ring", rx, rx + 0.008, 0.0335, DK(),
              "attach_scope_8x", cz=0.105, verts=20)
    # CG thumbhole loft kinara hi trim hai

# ================= BUZZSAW (M249) =================
def detail_buzzsaw():
    for sy in (0.035, -0.035):
        for rx, rz in [(0.270, 0.035), (0.270, -0.025), (0.420, 0.040),
                       (0.565, 0.035), (0.565, -0.025)]:
            cyl_y("rivet", rx, rz, 0.0035, 0.004, MM(), cy=sy, verts=10)
        panel(0.255, 0.585, -0.040, sy)
        panel(0.300, 0.560, 0.082, sy * 0.88)      # feed-cover seam
    pin(0.320, -0.010, 0.034, 0.0035); pin(0.520, -0.010, 0.034, 0.0035)
    # CG picatinny builder mein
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
    # CG loft handle/grip + vent_hole builder mein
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
    # child AF: floorplate/bolt/bipod now in builder; detail = screws,
    # panel lines, rail grooves, grip stipple rows, butt ribs, studs
    for sy in (0.026, -0.026):
        screw(0.335, 0.032, sy); screw(0.545, 0.032, sy)
        panel(0.315, 0.565, -0.008, sy)
        panel(0.040, 0.300, -0.030, sy * 0.90)     # stock texture line
        panel(0.540, 0.820, -0.040, sy * 0.96)     # forend panel line
    pin(0.380, 0.000, 0.025, 0.0032)
    # CB rail grooves/grip ribs khatam — picatinny teeth + stipple
    # normal map asal kaam karte hain; cheek riser posts + action screws
    for px in (0.070, 0.200):
        cyl_z("cheek_post", px, 0.030, 0.042, 0.005, MM(), verts=12)
    screw(0.060, 0.047, 0.026, 0.0035); screw(0.200, 0.047, 0.026, 0.0035)
    screw(0.060, 0.047, -0.026, 0.0035); screw(0.200, 0.047, -0.026, 0.0035)
    screw(0.400, -0.020, 0.026, 0.005); screw(0.400, -0.020, -0.026, 0.005)
    screw(0.530, -0.020, 0.026, 0.005); screw(0.530, -0.020, -0.026, 0.005)
    butt_ribs(0.001, -0.065, 0.025, 0.048)
    sling_stud(0.720, -0.055); sling_stud(0.100, -0.078)
    turret_knurl(0.440, 0.100, "attach_scope_4x")


# ================= KITE (SKS-type DMR) =================
def detail_kite():
    # SKS coords (child Q: one-piece stock, no checkering on real wood)
    for sy in (0.024, -0.024):
        screw(0.350, 0.030, sy); screw(0.575, 0.030, sy)
        panel(0.325, 0.600, 0.006, sy)
        # stock cross-bolt + fore-end pin (real SKS furniture tells)
        cyl_y("cross_bolt", 0.520, -0.028, 0.007, 0.004, MM(), cy=sy,
              verts=12)
        cyl_y("stock_pin", 0.240, -0.045, 0.006, 0.004, MM(), cy=sy,
              verts=12)
    pin(0.400, 0.018, 0.024, 0.0032)
    rail_grooves(0.360, 0.565, 0.062, 0.017)
    for i in range(4):  # rear leaf graduation ticks
        box("rs_tick", 0.575 + i * 0.010, 0.068 + i * 0.0018, 0.003,
            0.004, 0.022, DK(), bevel=0.0003)
    mag_witness([(0.533, -0.062)], 0.017)
    mag_witness([(0.540, -0.095), (0.552, -0.140)], 0.016,
                "attach_ext_mag")
    muzzle_slots(0.998, 1.018, 0.013, cz=-0.006)
    cyl_x("muzzle_bore", 1.018, 1.022, 0.004, DK(), cz=-0.006, verts=12)  # CC AABB exact
    butt_ribs(0.001, -0.085, 0.012, 0.046)
    turret_knurl(0.460, 0.109, "attach_scope_4x")

# ================= HORNET (P-UMP, child AB rebuild) =================
def detail_hornet():
    for sy in (0.029, -0.029):
        screw(0.210, 0.045, sy); screw(0.520, 0.045, sy)
        screw(0.210, -0.010, sy)
        panel(0.190, 0.540, 0.062, sy)             # receiver/top split
        panel(0.190, 0.460, -0.020, sy)            # lower seam
    pin(0.240, 0.005, 0.028, 0.0032); pin(0.500, 0.005, 0.028, 0.0032)
    # CB rail grooves khatam — asal picatinny teeth builder mein
    for i in range(3):  # selector detent marks
        box("sel_mark", 0.322, -0.026 + i * 0.014, 0.009, 0.002, 0.003,
            MM(), cy=-0.029, bevel=0.0003)
    # CB grip ribs/mag box-ribs khatam — stipple normal + mag loft ribs
    mag_witness([(0.433, -0.105), (0.433, -0.155)], 0.017)
    mag_witness([(0.435, -0.120), (0.435, -0.185)], 0.018,
                "attach_ext_mag")
    # stock strut ribs + buttpad ribs + charging-knob grooves
    for i in range(4):
        box("strut_rib", 0.055 + i * 0.028, 0.038, 0.006, 0.018, 0.034,
            DK(), bevel=0.0005)
    butt_ribs(-0.002, -0.060, 0.045, 0.044)
    for i in range(3):
        cyl_y("charge_groove", 0.575, 0.040, 0.014, 0.003, DK(),
              cy=0.056 + i * 0.007, verts=12)

# ================= PISTOL (P-92 Beretta, child AB rebuild) =================
def detail_pistol():
    for sy in (0.017, -0.017):
        panel(0.025, 0.205, 0.018, sy)             # slide/frame split
        # CG bakelite checker normal builder recess mein
    # extractor + slide-stop serrations + sight dots
    box("extractor", 0.070, 0.050, 0.020, 0.006, 0.003, MM(), cy=-0.019)
    for i in range(3):
        box("stop_serr", 0.082 + i * 0.009, 0.012, 0.003, 0.008, 0.004,
            DK(), cy=-0.021, bevel=0.0003)
    cyl_x("dot_rear", 0.016, 0.019, 0.003, MM(), cz=0.064, cy=0.009,
          verts=8)
    cyl_x("dot_rear", 0.016, 0.019, 0.003, MM(), cz=0.064, cy=-0.009,
          verts=8)
    cyl_x("dot_front", 0.200, 0.203, 0.0028, MM(), cz=0.064, verts=8)
    # front-strap grooves + mag base ribs + ext witness
    for i in range(4):
        box("frontstrap", 0.092 - i * 0.003, -0.035 - i * 0.022, 0.005,
            0.006, 0.034, DK(), rot_y=0.18, bevel=0.0003)
    for i in range(3):
        box("magbase_rib", 0.036 + i * 0.016, -0.136, 0.004, 0.016,
            0.038, DK(), "mag", bevel=0.0003)
    # CG ext mag_loft ribs builder mein
    mag_witness([(0.054, -0.164)], 0.018, "attach_ext_mag")

# ================= PUMP (P-1897) =================
def detail_pump():
    # child X 1897 coords: hammer receiver, corncob forend, wrist stock
    for sy in (0.026, -0.026):
        screw(0.365, 0.030, sy); screw(0.525, 0.030, sy)
        screw(0.365, -0.004, sy)
        panel(0.340, 0.545, -0.012, sy)
    pin(0.420, 0.002, 0.025, 0.0035); pin(0.505, 0.002, 0.025, 0.0035)
    box("carrier", 0.440, -0.020, 0.070, 0.010, 0.032, MM())
    box("action_release", 0.395, -0.026, 0.018, 0.014, 0.008, MM(),
        cy=-0.027)
    # CC tube cap knurl_ring builder mein
    for i in range(3):  # choke knurl (attach)
        cyl_x("choke_knurl", 1.008 + i * 0.014, 1.012 + i * 0.014, 0.0175,
              DK(), "attach_choke", cz=0.034, verts=18)
    butt_ribs(0.001, -0.058, 0.022, 0.046)
    sling_stud(0.900, -0.020); sling_stud(0.110, -0.052)  # CC loop AABB ke andar

# ================= CROSSBOW (XB-1) =================
def detail_crossbow():
    # child AF: cams/cables/stirrup/quiver bolts now in builder;
    # detail = screws, panel lines, rail grooves, grip ribs, butt
    for sy in (0.022, -0.022):
        screw(0.280, 0.028, sy); screw(0.680, 0.028, sy)
        panel(0.240, 0.720, 0.002, sy)
        panel(0.040, 0.280, -0.025, sy)            # stock texture line
    rail_grooves(0.300, 0.700, 0.042, 0.016)
    # CV: ribs grip centre par (cx 0.308 peechay tha, kinare spike
    # ban kar bahar nikaltay thay); w 0.034->0.030, rake grip lean jitna
    grip_ribs(0.311, -0.048, -0.112, 0.0195, rake=0.16, n=6, w=0.017)  # GG ribs panel andar
    for i in range(4):
        box("quiver_rib", 0.210 + i * 0.060, -0.088, 0.008, 0.046, 0.056,
            DK(), "attach_quiver", bevel=0.0005)
    butt_ribs(0.001, -0.058, 0.018, 0.046)
    turret_knurl(0.420, 0.087, "attach_scope_4x")
    # FU limb spine: top-face longitudinal spine har split limb par +
    # transverse limb bands + fore-grip side spine (top view limb
    # plain black paddle tha, edge_frac .011). 12 bevel-0 boxes =
    # 144 tris, funding builder cam/hub/dampener seg.
    for side in (-1, 1):
        for lz in (0.069, 0.041):  # GE patli limb top face follow, root AABB 0.072 wahi
            box("limb_spine", 0.730, lz, 0.012, 0.002, 0.200, M("GunLimb"),
                cy=side * 0.185, bevel=0)  # GD taper centre follow
        for ly, bsx, bx in ((0.120, 0.105, 0.733), (0.185, 0.095, 0.730),
                            (0.250, 0.082, 0.726)):  # GD band chord taper
            box("limb_band", bx, 0.052, bsx, 0.040, 0.006, M("GunLimb"),
                cy=side * ly, bevel=0)
    for sy in (0.0195, -0.0195):
        box("fore_spine", 0.582, -0.052, 0.005, 0.070, 0.0025, M("GunPolymer"),
            cy=sy, bevel=0)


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
