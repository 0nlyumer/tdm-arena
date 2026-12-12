# TDM Arena v3.8 guns part 3 (final 2) — own procedural models.
# Longshot (AWM proportions, thumbhole stock) / Buzzsaw (M249, belt box,
# folded bipod, carry handle). Unified metre scale: 1 unit = 1 m,
# +X muzzle, Z up (Blender). Helpers/materials/scope reused from v36/v37.
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/build_guns_v38.py -- longshot|buzzsaw|all
import os, sys
_here = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(_here, "build_guns_v37.py")).read()
exec(_src.split("\nBUILDERS =")[0])  # v36 helpers + v37 scope()/setup37()

def setup38():
    setup37()
    green_tex = make_tex("tex_green", (0.075, 0.105, 0.058), 0.25, camo=True)  # AV olive drab
    mat("GunGreen", None, 0.82, 0.0, green_tex)
    mat("GunGreenDark", (0.045, 0.07, 0.04), 0.85, 0.0)
    mat("GunBeltBox", (0.035, 0.040, 0.032), 0.8, 0.0)
    mat("GunReceiverGrey", (0.125, 0.132, 0.148), 0.44, 0.78)  # AV darker steel

# ================= LONGSHOT (AWM proportions, 1.25 m) =================
def build_longshot():
    clear(); setup38()
    G = M("GunGreen")
    # --- thumbhole stock built around a REAL opening (the AWM tell):
    # butt block (rear) + top spine + bottom bar + raked grip pillar
    # (front) leave a clear hole x~0.18-0.29, z~-0.01..-0.08.
    prism("butt", [(0.014, 0.038), (0.175, 0.036), (0.185, -0.010),
                   (0.170, -0.095), (0.120, -0.132), (0.014, -0.128)],
          0.048, G)
    prism("cheek_riser", [(0.024, 0.060), (0.178, 0.060), (0.212, 0.038),
                          (0.024, 0.032)], 0.048, G)  # AV olive riser
    for kx in (0.062, 0.152):  # riser adjustment knobs
        cyl_y("riser_knob", kx, 0.034, 0.007, 0.052, M("GunMetalDark"), verts=12)
    box("butt_spacer", 0.010, -0.045, 0.010, 0.168, 0.050, M("GunBakelite"))
    box("butt_spacer2", 0.016, -0.045, 0.004, 0.160, 0.048, M("GunRubber"))
    box("buttpad", 0.003, -0.045, 0.008, 0.176, 0.052, M("GunRubber"))
    prism("stock_spine", [(0.150, 0.038), (0.370, 0.030), (0.375, -0.006),
                          (0.170, -0.012)], 0.046, G)
    prism("stock_bar", [(0.115, -0.088), (0.292, -0.072), (0.300, -0.118),
                        (0.135, -0.134)], 0.044, G)
    # raked grip = front pillar of the thumbhole
    prism("grip", [(0.296, -0.004), (0.346, -0.010), (0.340, -0.060),
                   (0.328, -0.148), (0.282, -0.138), (0.288, -0.070)],
          0.036, G)  # AV slimmer thumbhole pillar
    box("grip_cap", 0.302, -0.146, 0.052, 0.010, 0.040, M("GunRubber"), rot_y=-0.25)
    for i in range(3):  # grip ribs, flush
        box("grip_rib", 0.302 + i * 0.004, -0.075 - i * 0.024, 0.036, 0.005,
            0.037, M("GunGreenDark"), rot_y=-0.25, bevel=0.001)
    box("monopod", 0.105, -0.148, 0.020, 0.030, 0.020, M("GunMetalDark"))
    # receiver + bolt (large knob) + top rail
    box("receiver", 0.470, 0.022, 0.260, 0.068, 0.058, M("GunMetalDark"))
    box("eject_port", 0.500, 0.032, 0.085, 0.026, 0.004, M("GunRubber"), cy=-0.030)
    cyl_x("bolt_body", 0.360, 0.440, 0.018, M("GunMetalMid"), cz=0.030, verts=16)
    box("bolt_shroud", 0.355, 0.030, 0.030, 0.042, 0.040, M("GunMetalDark"))
    cyl_y("bolt_stem", 0.405, 0.018, 0.007, 0.050, M("GunMetalMid"), cy=-0.042)
    cyl_z("bolt_drop", 0.405, -0.040, 0.014, 0.007, M("GunMetalMid"), cy=-0.064)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10,
                                         radius=0.017, location=(0.405, -0.064, -0.046))
    knob = bpy.context.active_object
    knob.name = "bolt_knob"
    finish(knob, M("GunPolymer"), "body", 0)
    box("top_rail", 0.475, 0.061, 0.250, 0.011, 0.034, M("GunMetalDark"))
    for i in range(13):
        box("rail_tooth", 0.365 + i * 0.0185, 0.069, 0.009, 0.007, 0.036,
            M("GunMetalDark"), bevel=0.0008)
    trigger_group(0.360, 0.425, -0.014, -0.058)
    # short straight 5rd box mag, slight rake (body mag node)
    prism("mag", [(0.478, -0.012), (0.548, -0.012), (0.544, -0.096),
                  (0.476, -0.092)], 0.033, M("GunMagSteel"), group="mag")
    box("mag_base", 0.510, -0.099, 0.078, 0.010, 0.038, M("GunRubber"), group="mag")
    box("mag_rib", 0.511, -0.062, 0.076, 0.007, 0.037, M("GunMetalMid"),
        group="mag", bevel=0.001)
    # deep forend under the barrel
    prism("forend", [(0.555, 0.016), (0.840, 0.010), (0.868, -0.014),
                     (0.828, -0.050), (0.585, -0.056), (0.552, -0.028)],
          0.058, G)  # AV slimmer chassis forend
    for sy in (0.0295, -0.0295):
        for i in range(6):  # chassis vent slots (real AWM tell)
            box("forend_vent", 0.615 + i * 0.036, -0.016, 0.020, 0.007,
                0.003, M("GunRubber"), cy=sy, bevel=0.001)
        for i in range(4):  # grip grooves, dark recessed
            box("forend_groove", 0.640 + i * 0.045, -0.038, 0.007, 0.026,
                0.003, M("GunRubber"), cy=sy * 0.97, rot_y=0.3, bevel=0.001)
    # folded bipod along the forend underside (NOT deployed)
    box("bipod_mount", 0.815, -0.062, 0.045, 0.026, 0.040, M("GunMetalDark"))
    for sy in (0.033, -0.033):
        cyl_x("bipod_leg", 0.615, 0.820, 0.0075, M("GunMetalDark"),
              cz=-0.074, cy=sy, verts=12)
        box("bipod_foot", 0.605, -0.074, 0.030, 0.016, 0.020,
            M("GunMetalMid"), cy=sy)
        cyl_x("bipod_collar", 0.775, 0.800, 0.010, M("GunMetalMid"),
              cz=-0.074, cy=sy, verts=12)
    # heavy barrel (660 mm class) + big muzzle brake
    cyl_x("barrel_shank", 0.575, 0.700, 0.021, M("GunMetalDark"), cz=0.028, verts=20)
    cyl_x("barrel", 0.690, 1.100, 0.0165, M("GunMetalDark"), cz=0.028, verts=20)
    cyl_x("barrel_tip", 1.095, 1.195, 0.0145, M("GunMetalDark"), cz=0.028, verts=20)
    for i in range(6):  # longitudinal barrel flutes (AWM heavy barrel)
        ang = i * math.pi / 3
        box("flute", 0.930, 0.028 + math.sin(ang) * 0.0155, 0.340,
            0.004, 0.004, M("GunRubber"), cy=math.cos(ang) * 0.0155,
            bevel=0.001)
    cyl_x("muzzle_brake", 1.188, 1.250, 0.023, M("GunMetalDark"), cz=0.028, verts=22)
    for i in range(3):
        cyl_x("brake_slot", 1.200 + i * 0.016, 1.208 + i * 0.016, 0.0235,
              M("GunRubber"), cz=0.028, verts=22)
    cyl_x("bore", 1.248, 1.252, 0.009, M("GunRubber"), cz=0.028, verts=16)
    # attachments: big 8x scope fitted, suppressor, ext box mag, laser
    scope(0.470, 0.073, 0.320, 0.018, 0.032, "attach_scope_8x")
    suppressor(1.218, 0.200, 0.021)
    for obj, g in PARTS:  # suppressor() builds at z=0; bore line z=0.028
        if g == "attach_suppressor":
            obj.location.z += 0.028
    prism("ext_mag", [(0.464, -0.012), (0.560, -0.012), (0.552, -0.168),
                      (0.462, -0.162)], 0.040, M("GunMagSteel"),
          group="attach_ext_mag")
    box("ext_mag_base", 0.507, -0.171, 0.100, 0.013, 0.046, M("GunRubber"),
        group="attach_ext_mag")
    laser(0.640, -0.028, -0.042)
    return "gun_awm_world.glb"

# ================= BUZZSAW (M249 proportions, 1.035 m) =================
def build_buzzsaw():
    clear(); setup38()
    # solid stock + shoulder-rest flip piece + buttpad
    prism("stock", [(0.014, 0.034), (0.120, 0.034), (0.200, 0.026),
                    (0.255, 0.012), (0.268, -0.028), (0.210, -0.048),
                    (0.140, -0.066), (0.070, -0.088), (0.014, -0.104)],
          0.052, M("GunPolymer"))
    # cheek swell + wrist taper (real M249 stock is not a flat wedge)
    prism("stock_swell", [(0.020, 0.026), (0.150, 0.024), (0.190, -0.010),
                          (0.120, -0.058), (0.020, -0.080)], 0.058,
          M("GunPolymer"))
    box("stock_sling", 0.030, 0.048, 0.020, 0.022, 0.010, M("GunMetalDark"))
    box("buttpad", 0.007, -0.035, 0.014, 0.146, 0.054, M("GunRubber"), rot_y=0.04)
    box("shoulder_rest", 0.052, 0.044, 0.058, 0.007, 0.034,
        M("GunMetalDark"), rot_y=-0.18)  # AV seated flip rest
    box("stock_hinge", 0.262, 0.000, 0.026, 0.082, 0.058, M("GunMetalDark"))
    # boxy receiver + top feed cover + rail
    box("receiver", 0.420, 0.006, 0.340, 0.108, 0.068, M("GunMetalDark"))
    box("receiver_low", 0.420, -0.056, 0.300, 0.018, 0.060, M("GunMetalMid"))
    prism("feed_cover", [(0.285, 0.060), (0.575, 0.060), (0.590, 0.082),
                         (0.560, 0.090), (0.300, 0.090), (0.282, 0.078)],
          0.060, M("GunMetalDark"))
    box("feed_latch", 0.292, 0.068, 0.018, 0.030, 0.040, M("GunMetalDark"))
    box("top_rail", 0.430, 0.094, 0.240, 0.010, 0.034, M("GunMetalDark"))
    for i in range(12):
        box("rail_tooth", 0.325 + i * 0.0185, 0.102, 0.009, 0.007, 0.036,
            M("GunMetalDark"), bevel=0.0008)
    # two-tone receiver: grey steel side plates (real M249 read) +
    # feed-tray / charging slot detail on both faces
    for sy in (0.0355, -0.0355):
        box("recv_plate", 0.352, 0.002, 0.170, 0.072, 0.003,
            M("GunReceiverGrey"), cy=sy * 0.985, bevel=0.0015)
        box("recv_plate2", 0.508, -0.002, 0.130, 0.064, 0.003,
            M("GunReceiverGrey"), cy=sy * 0.985, bevel=0.0015)
        box("recv_slot", 0.460, 0.026, 0.120, 0.010, 0.003,
            M("GunMetalDark"), cy=sy * 1.02, bevel=0.0006)
        box("recv_rib", 0.415, -0.030, 0.280, 0.008, 0.003,
            M("GunMetalMid"), cy=sy * 1.02, bevel=0.0006)
    box("eject_port", 0.470, 0.018, 0.075, 0.030, 0.004, M("GunRubber"), cy=-0.037)
    cyl_y("charging", 0.545, -0.018, 0.009, 0.040, M("GunMetalMid"), cy=-0.048)
    box("charging_knob", 0.545, -0.018, 0.034, 0.020, 0.018, M("GunPolymer"), cy=-0.070)
    # rear aperture sight on feed-cover rear
    box("rs_base", 0.300, 0.104, 0.030, 0.014, 0.036, M("GunMetalDark"))
    box("rs_ear", 0.300, 0.122, 0.008, 0.026, 0.006, M("GunMetalDark"), cy=0.015)
    box("rs_ear", 0.300, 0.122, 0.008, 0.026, 0.006, M("GunMetalDark"), cy=-0.015)
    # grip + trigger
    prism("grip", [(0.292, -0.045), (0.338, -0.048), (0.328, -0.100),
                   (0.314, -0.152), (0.276, -0.138), (0.282, -0.095)],
          0.037, M("GunPolymer"))
    box("grip_cap", 0.299, -0.149, 0.046, 0.010, 0.038, M("GunRubber"), rot_y=-0.28)
    trigger_group(0.345, 0.405, -0.055, -0.098)
    # BELT BOX under receiver (the M249 read — not a stick mag), wider
    # than the receiver, with lid, ribs and a belt strip up the side
    prism("belt_box", [(0.415, -0.058), (0.580, -0.058), (0.588, -0.160),
                       (0.560, -0.178), (0.435, -0.178), (0.410, -0.155)],
          0.088, M("GunBeltBox"), group="mag")
    box("belt_lid", 0.498, -0.062, 0.178, 0.016, 0.094, M("GunMetalDark"), group="mag")
    for i in range(3):
        box("belt_rib", 0.452 + i * 0.046, -0.122, 0.012, 0.100, 0.092,
            M("GunGreenDark"), group="mag", bevel=0.001)
    box("belt_base", 0.498, -0.180, 0.140, 0.012, 0.090, M("GunRubber"), group="mag")
    for sx in (0.452, 0.545):  # ammo-box flap straps
        box("belt_strap", sx, -0.120, 0.016, 0.105, 0.094, M("GunRubber"),
            group="mag", bevel=0.001)
    for i in range(8):  # linked belt climbing the left side to the feed tray
        t = i / 7.0
        bx = 0.570 - 0.050 * t
        bz = -0.058 + 0.110 * t
        box("belt_link", bx, bz, 0.018, 0.014, 0.010, M("GunMetalDark"),
            group="mag", cy=-0.050, rot_y=0.42, bevel=0.001)
        cyl_x("belt_round", bx - 0.009, bx + 0.010, 0.0042, M("GunBrass"),
              "mag", cz=bz + 0.005, cy=-0.048, verts=10)
        cyl_x("belt_tip", bx + 0.010, bx + 0.018, 0.0026, M("GunMetalMid"),
              "mag", cz=bz + 0.005, cy=-0.048, verts=8)
    # heat-shield handguard with slots + barrel/gas-tube pair
    prism("heat_shield", [(0.590, 0.038), (0.700, 0.046), (0.830, 0.042),
                          (0.845, 0.020), (0.845, -0.032), (0.600, -0.036),
                          (0.588, -0.010)], 0.060, M("GunPolymer"))
    for sy in (0.0292, -0.0292):  # AV recessed slots
        for i in range(5):
            box("shield_slot", 0.628 + i * 0.044, 0.020, 0.022, 0.007, 0.003,
                M("GunRubber"), cy=sy, bevel=0.001)
            box("shield_slot", 0.650 + i * 0.044, -0.008, 0.022, 0.007, 0.003,
                M("GunRubber"), cy=sy, bevel=0.001)
    cyl_x("barrel", 0.575, 0.990, 0.011, M("GunMetalDark"), cz=0.028, verts=18)
    cyl_x("gas_tube", 0.600, 0.875, 0.011, M("GunMetalMid"), cz=-0.020, verts=16)
    box("gas_block", 0.862, 0.010, 0.040, 0.085, 0.040, M("GunMetalDark"))
    cyl_x("gas_reg", 0.875, 0.905, 0.014, M("GunMetalMid"), cz=-0.020, verts=14)
    # front sight post with ears on the gas block
    box("fs_base", 0.862, 0.056, 0.030, 0.012, 0.034, M("GunMetalDark"))
    box("fs_ear", 0.862, 0.078, 0.008, 0.034, 0.006, M("GunMetalDark"), cy=0.015)
    box("fs_ear", 0.862, 0.078, 0.008, 0.034, 0.006, M("GunMetalDark"), cy=-0.015)
    cyl_z("fs_post", 0.862, 0.060, 0.092, 0.003, M("GunMetalMid"))
    # flash hider
    cyl_x("flash_hider", 0.982, 1.035, 0.0135, M("GunMetalDark"), cz=0.028, verts=18)
    for i in range(3):
        cyl_x("fh_slot", 0.992 + i * 0.014, 0.998 + i * 0.014, 0.016,
              M("GunRubber"), cz=0.028, verts=18)
    cyl_x("bore", 1.033, 1.037, 0.007, M("GunRubber"), cz=0.028, verts=14)
    # heat-shield top vent holes row (real M249 tell)
    for i in range(7):
        cyl_z("shield_hole", 0.628 + i * 0.032, 0.048, 0.056, 0.008,
              M("GunRubber"), verts=12)
    # barrel step rings + front-sight protective ring
    cyl_x("barrel_step", 0.905, 0.922, 0.0135, M("GunMetalDark"), cz=0.028, verts=16)
    cyl_x("barrel_step2", 0.945, 0.958, 0.0125, M("GunMetalDark"), cz=0.028, verts=16)
    # offset carry handle above the barrel, angled like the real one
    box("handle_post_r", 0.640, 0.076, 0.016, 0.056, 0.014, M("GunMetalDark"), cy=0.016)
    box("handle_post_f", 0.795, 0.072, 0.016, 0.052, 0.014, M("GunMetalDark"),
        cy=0.016, rot_y=0.30)
    box("carry_handle", 0.715, 0.106, 0.162, 0.022, 0.023,
        M("GunPolymer"), cy=0.016, rot_y=0.16, bevel=0.007)
    for i in range(5):  # handle finger grooves follow the tilt
        box("handle_groove", 0.662 + i * 0.027, 0.114 - i * 0.0043,
            0.005, 0.023, 0.024, M("GunRubber"), cy=0.016, rot_y=0.16,
            bevel=0.001)
    # FOLDED bipod along the handguard underside (not deployed/tall)
    box("bipod_mount", 0.852, -0.038, 0.040, 0.030, 0.044, M("GunMetalDark"))
    for sy in (0.036, -0.036):
        cyl_x("bipod_leg", 0.628, 0.855, 0.0075, M("GunMetalDark"),
              cz=-0.052, cy=sy, verts=12)
        box("bipod_foot", 0.618, -0.052, 0.028, 0.015, 0.020,
            M("GunMetalMid"), cy=sy)
        cyl_x("bipod_collar", 0.805, 0.830, 0.010, M("GunMetalMid"),
              cz=-0.052, cy=sy, verts=12)
    # attachments: 2x scope fitted, suppressor, bigger belt box, grip, laser
    scope(0.430, 0.099, 0.165, 0.019, 0.025, "attach_scope_2x")
    suppressor(1.005, 0.180, 0.020)
    for obj, g in PARTS:  # bore line z=0.028
        if g == "attach_suppressor":
            obj.location.z += 0.028
    prism("ext_belt_box", [(0.408, -0.058), (0.588, -0.058), (0.598, -0.182),
                           (0.566, -0.204), (0.430, -0.204), (0.402, -0.178)],
          0.096, M("GunBeltBox"), group="attach_ext_mag")
    box("ext_belt_lid", 0.498, -0.062, 0.188, 0.016, 0.102, M("GunMetalDark"),
        group="attach_ext_mag")
    box("ext_belt_base", 0.498, -0.206, 0.150, 0.012, 0.098, M("GunRubber"),
        group="attach_ext_mag")
    prism("foregrip", [(0.682, -0.050), (0.718, -0.050), (0.712, -0.142),
                       (0.680, -0.138)], 0.033, M("GunPolymer"),
          group="attach_foregrip")
    laser(0.790, 0.005, -0.044)
    return "gun_lmg.glb"

BUILDERS = {"longshot": build_longshot, "buzzsaw": build_buzzsaw}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
