# TDM Arena v4.0 gun DETAIL pass (Omer: basic/blocky khatam, realistic
# detail real-gun reference se). Own procedural parts only, no assets.
# Rebuilds Viper/Bear/Wasp/Falcon from the v3.6/v3.7 builders, then adds
# receiver screws/pins, panel lines, rail slots, mag ribs/witness holes,
# grip/stock texture ribs, charging-handle/selector detail, muzzle slots,
# sight detail. Skins untouched (material names same -> WeaponSkins works).
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/detail_guns_v40.py -- viper|bear|wasp|falcon|all
import os, sys, math
_here = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(_here, "build_guns_v37.py")).read()
exec(_src.split("\nBUILDERS =")[0])  # v36 helpers/builders + v37 falcon etc.

DK = lambda: mat("GunDetailDark", (0.012, 0.012, 0.014), 0.95, 0.0)  # groove/shadow
MD = lambda: M("GunMetalDark")
MM = lambda: M("GunMetalMid")

def screw(x, z, cy, r=0.0045):
    """Slotted screw head proud of a receiver side (cy = side offset)."""
    cyl_y("screw", x, z, r, 0.005, MM(), cy=cy, verts=12)
    box("screw_slot", x, z, r * 1.5, 0.0016, 0.006, DK(), cy=cy, bevel=0.0004)

def pin(x, z, half_w, r=0.004):
    cyl_y("pin", x, z, r, half_w * 2 + 0.004, MM(), verts=12)

def panel_line(x1, x2, z, cy):
    box("panel_line", (x1 + x2) / 2, z, x2 - x1, 0.0022, 0.003, DK(),
        cy=cy, bevel=0.0004)

def grip_ribs(cx, z_top, z_bot, half_w, rake=0.28, n=6):
    """Diagonal texture ribs on both grip faces."""
    for i in range(n):
        t = i / max(n - 1, 1)
        z = z_top + (z_bot - z_top) * t
        x = cx - (z_top - z) * math.tan(rake) * 0.55
        for sy in (half_w, -half_w):
            box("grip_rib", x, z, 0.034, 0.004, 0.003, DK(), cy=sy,
                rot_y=rake, bevel=0.0005)

def mag_detail(centreline, half_thick, width, group="mag"):
    """Witness holes down the mag spine (ribs already in mag_curve)."""
    for i in range(1, len(centreline)):
        x, z = centreline[i]
        for sy in (width / 2, -width / 2):
            cyl_y("mag_witness", x, z - 0.014, 0.0032, 0.004, DK(),
                  group, cy=sy, verts=10)

def muzzle_slots(x1, x2, r, n=4):
    """Birdcage/brake slots: dark flats around the muzzle cylinder."""
    for i in range(n):
        ang = i * math.pi / 2 + math.pi / 4
        cy = math.cos(ang) * r * 0.92
        cz = math.sin(ang) * r * 0.92
        box("muzzle_slot", (x1 + x2) / 2, cz, x2 - x1, 0.006, 0.006, DK(),
            cy=cy, bevel=0.0005)

def rail_grooves(x1, x2, z, half_w, step=0.0185):
    x = x1
    while x < x2:
        for sy in (half_w, -half_w):
            box("rail_groove", x, z, 0.003, 0.010, 0.002, DK(), cy=sy,
                bevel=0.0003)
        x += step

def vent_holes(x1, x2, z, cy, n=7, r=0.004):
    for i in range(n):
        x = x1 + (x2 - x1) * i / max(n - 1, 1)
        cyl_y("vent", x, z, r, 0.004, DK(), cy=cy, verts=10)

# ================= VIPER (M416) detail =================
def detail_viper():
    for sy in (0.027, -0.027):  # receiver screws/pins both faces
        screw(0.270, 0.028, sy); screw(0.480, -0.038, sy)
        panel_line(0.255, 0.500, -0.004, sy)          # upper/lower split
        panel_line(0.255, 0.470, 0.044, sy)           # top edge line
    pin(0.285, -0.010, 0.026); pin(0.462, -0.012, 0.026)   # takedown pins
    pin(0.345, -0.030, 0.024, 0.0032)                      # trigger pin
    # ejection-port cover hinge + brass deflector + forward-assist serrations
    cyl_x("port_hinge", 0.398, 0.472, 0.0035, MM(), cz=0.038, cy=0.028, verts=8)
    prism("deflector", [(0.385, 0.010), (0.405, 0.036), (0.388, 0.038)],
          0.008, MD(), cy=0.027)
    for i in range(4):
        box("fa_serr", 0.475, 0.004 + i * 0.005, 0.016, 0.002, 0.004, DK(),
            cy=0.036, bevel=0.0003)
    # selector detent marks + ambi lever stub, mag-catch fence
    for i, dz in enumerate((-0.030, -0.018, -0.006)):
        box("sel_mark", 0.332, dz, 0.010, 0.002, 0.003, MM(), cy=-0.025,
            bevel=0.0003)
    box("mag_fence", 0.475, -0.020, 0.026, 0.030, 0.004, MD(), cy=0.025)
    # charging handle: wider latch wings + serrations
    for sy in (0.038, -0.038):
        box("charge_wing", 0.232, 0.036, 0.030, 0.016, 0.016, MD(), cy=sy)
        for i in range(3):
            box("charge_serr", 0.224 + i * 0.008, 0.036, 0.003, 0.012,
                0.004, DK(), cy=sy + (0.009 if sy > 0 else -0.009),
                bevel=0.0003)
    # grip texture + beavertail + finger groove
    grip_ribs(0.300, -0.055, -0.132, 0.018)
    prism("beavertail", [(0.262, -0.030), (0.296, -0.038), (0.272, -0.062)],
          0.032, M("GunPolymer"))
    # stock: adjustment holes row + sling slot + cheek texture lines
    for i in range(5):
        cyl_y("stock_hole", 0.075 + i * 0.026, -0.048, 0.004, 0.046, DK(),
              verts=10)
    box("sling_slot", 0.055, 0.012, 0.055, 0.010, 0.046, DK(), bevel=0.001)
    for sy in (0.022, -0.022):
        panel_line(0.030, 0.190, -0.018, sy)
    # handguard heat vents (2 rows/side) + rail grooves + barrel steps
    for sy in (0.029, -0.029):
        vent_holes(0.535, 0.765, 0.020, sy, 8)
        vent_holes(0.535, 0.765, -0.014, sy, 8)
    rail_grooves(0.262, 0.795, 0.054, 0.018)
    cyl_x("barrel_step", 0.812, 0.820, 0.0135, MD())
    cyl_x("gas_tube", 0.760, 0.795, 0.004, MM(), cz=0.034, verts=8)
    muzzle_slots(0.886, 0.898, 0.0145)
    cyl_x("muzzle_bore", 0.898, 0.901, 0.005, DK(), verts=12)
    # flip-sight aperture ring + detent screws
    for sx in (0.272, 0.790):
        screw(sx, 0.068, 0.018, 0.0035); screw(sx, 0.068, -0.018, 0.0035)
    mag_detail([(0.432, -0.065), (0.434, -0.108), (0.442, -0.148),
                (0.456, -0.184)], 0.026, 0.026)
    mag_detail([(0.432, -0.065), (0.434, -0.115), (0.444, -0.165),
                (0.462, -0.212)], 0.0285, 0.030, "attach_ext_mag")

# ================= BEAR (AKM) detail =================
def detail_bear():
    for sy in (0.026, -0.026):  # receiver rivets (AK tell) + panel lines
        for rx, rz in [(0.262, 0.024), (0.262, -0.010), (0.300, 0.028),
                       (0.520, 0.024), (0.520, -0.010), (0.405, -0.016)]:
            cyl_y("rivet", rx, rz, 0.0035, 0.004, MM(), cy=sy, verts=10)
        panel_line(0.255, 0.528, 0.032, sy)   # dust-cover split
    pin(0.345, -0.002, 0.025, 0.0035); pin(0.385, 0.006, 0.025, 0.0035)
    # dust-cover top rib + rear trunnion tang screws
    box("cover_rib", 0.392, 0.054, 0.240, 0.005, 0.018, MD(), bevel=0.001)
    screw(0.240, 0.010, 0.024); screw(0.240, 0.010, -0.024)
    # selector detent notches on the long lever arc
    for i in range(3):
        box("sel_notch", 0.440 + i * 0.018, 0.030 - i * 0.004, 0.008, 0.003,
            0.004, DK(), cy=0.027, bevel=0.0003)
    # charging handle knurl rings
    for i in range(3):
        cyl_y("charge_knurl", 0.495, 0.012, 0.0095, 0.004, DK(),
              cy=0.048 + i * 0.007, verts=12)
    # wood handguard finger grooves + gas-tube vents
    for sy in (0.027, -0.027):
        for i in range(4):
            box("hg_groove", 0.565 + i * 0.040, -0.016, 0.010, 0.030,
                0.003, DK(), cy=sy, rot_y=0.25, bevel=0.0005)
        vent_holes(0.560, 0.685, 0.034, sy * 0.78, 5, 0.0032)
    # stock sling swivel + buttplate screws + grip checkering
    box("sling_swivel", 0.075, -0.072, 0.030, 0.008, 0.006, MM(), rot_y=0.3)
    screw(0.006, 0.010, 0.020, 0.0035); screw(0.006, -0.075, 0.020, 0.0035)
    grip_ribs(0.312, -0.030, -0.122, 0.018, rake=0.22, n=7)
    # rear-sight graduation ticks + front-sight hood ring + bayonet lug
    for i in range(5):
        box("rs_tick", 0.498 + i * 0.009, 0.066 + i * 0.0025, 0.003, 0.004,
            0.024, DK(), bevel=0.0003)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.020, minor_radius=0.0035,
        major_segments=20, minor_segments=8, location=(0.842, 0, 0.070),
        rotation=(0, math.radians(90), 0))
    finish(bpy.context.active_object, MD())
    box("bayonet_lug", 0.795, -0.024, 0.030, 0.014, 0.012, MD())
    # muzzle nut knurl + cleaning-rod tip
    for i in range(3):
        cyl_x("muzzle_knurl", 0.856 + i * 0.007, 0.859 + i * 0.007, 0.0145,
              DK(), verts=16)
    cyl_x("rod_tip", 0.845, 0.852, 0.005, MM(), cz=-0.027, verts=8)
    mag_detail([(0.438, -0.038), (0.444, -0.088), (0.464, -0.138),
                (0.498, -0.182), (0.538, -0.208)], 0.030, 0.028)
    mag_detail([(0.438, -0.038), (0.445, -0.095), (0.468, -0.152),
                (0.508, -0.202), (0.555, -0.232)], 0.0325, 0.032,
               "attach_ext_mag")

# ================= WASP (Uzi) detail =================
def detail_wasp():
    for sy in (0.030, -0.030):  # stamped-receiver screws + seams
        screw(0.235, 0.030, sy); screw(0.485, 0.030, sy)
        screw(0.235, -0.028, sy); screw(0.485, -0.028, sy)
        panel_line(0.220, 0.500, 0.039, sy)
    pin(0.260, -0.012, 0.030); pin(0.455, -0.012, 0.030)
    # cocking-knob grooves + top-cover latch
    for i in range(4):
        box("cock_groove", 0.346 + i * 0.009, 0.070, 0.003, 0.014, 0.034,
            DK(), bevel=0.0003)
    box("cover_latch", 0.228, 0.052, 0.020, 0.010, 0.030, MM())
    # selector markings + mag-release button (grip base tell)
    for i in range(3):
        box("sel_mark", 0.288 + i * 0.012, 0.002, 0.007, 0.002, 0.003, MM(),
            cy=-0.031, bevel=0.0003)
    cyl_y("mag_release", 0.338, -0.150, 0.009, 0.046, MD(), verts=14)
    # grip panel checkering both faces
    grip_ribs(0.336, -0.045, -0.135, 0.022, rake=0.06, n=7)
    # barrel-nut knurl rings + muzzle bore
    for i in range(4):
        cyl_x("nut_knurl", 0.510 + i * 0.010, 0.514 + i * 0.010, 0.0255,
              DK(), verts=18)
    cyl_x("muzzle_bore", 0.636, 0.641, 0.0045, DK(), verts=12)
    # stock hinge pin + buttplate ribs
    pin(0.215, 0.002, 0.027, 0.006)
    for i in range(4):
        box("butt_rib", 0.001, -0.040 + i * 0.024, 0.004, 0.008, 0.040,
            DK(), bevel=0.0005)
    # rear-sight aperture plate + front post guard screws
    box("rs_aperture", 0.238, 0.078, 0.006, 0.024, 0.030, MD())
    cyl_x("rs_hole", 0.234, 0.242, 0.004, DK(), cz=0.080, verts=10)
    screw(0.488, 0.056, 0.021, 0.0035); screw(0.488, 0.056, -0.021, 0.0035)
    # grip-mag witness holes + ribs (mag group: reload travel)
    for i in range(4):
        z = -0.085 - i * 0.028
        for sy in (0.015, -0.015):
            cyl_y("mag_witness", 0.342, z, 0.0032, 0.004, DK(), "mag",
                  cy=sy, verts=10)
            box("mag_rib2", 0.342, z + 0.014, 0.032, 0.004, 0.003, DK(),
                "mag", cy=sy, bevel=0.0005)
    for i in range(5):
        z = -0.085 - i * 0.032
        for sy in (0.017, -0.017):
            cyl_y("mag_witness", 0.341, z, 0.0032, 0.004, DK(),
                  "attach_ext_mag", cy=sy, verts=10)

# ================= FALCON (SCAR) detail =================
def detail_falcon():
    for sy in (0.029, -0.029):  # monolithic upper screws + seams
        for sx in (0.275, 0.380, 0.520, 0.660):
            screw(sx, 0.058, sy, 0.004)
        panel_line(0.255, 0.695, 0.004, sy)
        vent_holes(0.560, 0.700, 0.042, sy, 6, 0.0035)
    pin(0.285, -0.008, 0.026); pin(0.500, -0.030, 0.026)
    # ambi selector lever (other side) + detent marks
    box("selector_ambi", 0.348, -0.020, 0.036, 0.010, 0.007, MD(), cy=0.031)
    for i in range(3):
        box("sel_mark", 0.352, -0.034 + i * 0.014, 0.010, 0.002, 0.003, MM(),
            cy=-0.026, bevel=0.0003)
    # charging-knob grooves + gas regulator dial + sling mounts
    for i in range(3):
        cyl_y("charge_groove", 0.585, 0.034, 0.015, 0.003, DK(),
              cy=-0.056 - i * 0.007, verts=14)
    cyl_z("gas_dial", 0.745, 0.058, 0.072, 0.011, MM(), verts=12)
    for sx, sz in [(0.270, -0.030), (0.690, -0.020)]:
        box("sling_mount", sx, sz, 0.024, 0.010, 0.006, MD(),
            cy=0.030, rot_y=0.2)
    # cheek-riser screws + stock texture lines + buttpad ribs
    screw(0.070, 0.045, 0.025, 0.0035); screw(0.160, 0.045, 0.025, 0.0035)
    for sy in (0.023, -0.023):
        panel_line(0.035, 0.200, -0.010, sy)
    for i in range(5):
        box("butt_rib", 0.004, -0.075 + i * 0.026, 0.004, 0.010, 0.044,
            DK(), bevel=0.0005)
    grip_ribs(0.322, -0.055, -0.132, 0.0185)
    rail_grooves(0.275, 0.705, 0.084, 0.019)
    muzzle_slots(0.858, 0.888, 0.016)
    cyl_x("muzzle_bore", 0.888, 0.891, 0.005, DK(), verts=12)
    screw(0.285, 0.094, 0.019, 0.0035); screw(0.745, 0.074, 0.018, 0.0035)
    mag_detail([(0.454, -0.065), (0.456, -0.110), (0.465, -0.150),
                (0.480, -0.186)], 0.027, 0.027)
    mag_detail([(0.454, -0.065), (0.456, -0.118), (0.467, -0.168),
                (0.487, -0.214)], 0.0295, 0.031, "attach_ext_mag")

JOBS = {"viper": (build_viper, detail_viper),
        "bear": (build_bear, detail_bear),
        "wasp": (build_wasp, detail_wasp),
        "falcon": (build_falcon, detail_falcon)}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, (build, detail) in JOBS.items():
    if which in ("all", name):
        fname = build()
        detail()
        export(fname)
        print("[V40DETAIL] %s done parts=%d" % (name, len(PARTS)))
