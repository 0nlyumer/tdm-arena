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
    mat("GunReceiverGrey", (0.082, 0.088, 0.098), 0.46, 0.78)  # BB gehra steel, slab nahi
    belt_tex = make_tex("tex_beltbox", (0.055, 0.062, 0.045), 0.35)
    mat("GunBeltBox", None, 0.88, 0.0, belt_tex)  # BB canvas wear

# ================= LONGSHOT (AWM proportions, 1.25 m) =================
def build_longshot():
    clear(); setup38()
    G = M("GunGreen")
    # --- thumbhole stock built around a REAL opening (the AWM tell):
    # butt block (rear) + top spine + bottom bar + raked grip pillar
    # (front) leave a clear hole x~0.18-0.29, z~-0.01..-0.08.
    # BB: gol thumbhole — har kinara multi-point curve, trapezoid khatam
    # BF: thumbhole bara — butt ka agla kinara peeche, spine patli,
    # bar neeche, grip pillar patla; bahari AABB wohi, hole ~+35% area
    prism("butt", [(0.014, 0.038), (0.100, 0.038), (0.132, 0.026),
                   (0.146, 0.002), (0.148, -0.032), (0.140, -0.068),
                   (0.122, -0.102), (0.096, -0.126), (0.062, -0.133),
                   (0.014, -0.128)], 0.048, G, bevel=0.006)
    prism("cheek_riser", [(0.028, 0.058), (0.090, 0.062), (0.160, 0.060),
                          (0.196, 0.048), (0.210, 0.036), (0.150, 0.030),
                          (0.040, 0.030), (0.024, 0.042)], 0.048, G,
          bevel=0.005)  # BB rounded riser
    for kx in (0.062, 0.152):  # riser adjustment knobs
        cyl_y("riser_knob", kx, 0.034, 0.007, 0.052, M("GunMetalDark"), verts=12)
    box("butt_spacer", 0.010, -0.045, 0.010, 0.168, 0.050, M("GunBakelite"))
    box("butt_spacer2", 0.016, -0.045, 0.004, 0.160, 0.048, M("GunRubber"))
    box("buttpad", 0.003, -0.045, 0.008, 0.176, 0.052, M("GunRubber"))
    prism("stock_spine", [(0.130, 0.038), (0.260, 0.034), (0.350, 0.030),
                          (0.372, 0.012), (0.366, 0.000), (0.300, 0.004),
                          (0.225, 0.004), (0.175, 0.000), (0.148, 0.010)],
          0.046, G, bevel=0.005)
    prism("stock_bar", [(0.112, -0.104), (0.180, -0.098), (0.252, -0.094),
                        (0.290, -0.098), (0.296, -0.112), (0.270, -0.128),
                        (0.198, -0.133), (0.130, -0.131), (0.104, -0.116)],
          0.044, G, bevel=0.005)
    # raked grip = front pillar of the thumbhole (BF patla, grip x wohi)
    prism("grip", [(0.300, -0.002), (0.334, -0.006), (0.346, -0.022),
                   (0.344, -0.055), (0.336, -0.100), (0.326, -0.142),
                   (0.306, -0.150), (0.292, -0.140), (0.290, -0.100),
                   (0.294, -0.052), (0.296, -0.020)],
          0.036, G, bevel=0.006)  # BB palm-swell gol pillar, grip x wohi
    box("grip_cap", 0.302, -0.146, 0.052, 0.010, 0.040, M("GunRubber"), rot_y=-0.25)
    for i in range(3):  # grip ribs, flush
        box("grip_rib", 0.302 + i * 0.004, -0.075 - i * 0.024, 0.036, 0.005,
            0.037, M("GunGreenDark"), rot_y=-0.25, bevel=0.001)
    box("monopod", 0.105, -0.148, 0.020, 0.030, 0.020, M("GunMetalDark"))
    # receiver + bolt (large knob) + top rail
    box("receiver", 0.470, 0.018, 0.260, 0.060, 0.056, M("GunMetalDark"))
    cyl_x("receiver_top", 0.345, 0.595, 0.024, M("GunMetalDark"),
          cz=0.044, verts=20)  # BB gol top, slab nahi
    for px in (0.380, 0.560):
        cyl_y("recv_pin", px, 0.004, 0.004, 0.060, M("GunMetalMid"), verts=10)
    box("safety", 0.352, 0.002, 0.030, 0.010, 0.004, M("GunMetalMid"),
        cy=-0.030, rot_y=0.4)
    box("mag_release", 0.452, -0.016, 0.020, 0.016, 0.006,
        M("GunMetalMid"), cy=-0.030)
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
    prism("forend", [(0.555, 0.016), (0.720, 0.012), (0.838, 0.008),
                     (0.866, -0.010), (0.850, -0.034), (0.800, -0.050),
                     (0.680, -0.056), (0.590, -0.054), (0.556, -0.034)],
          0.056, G, bevel=0.006)  # BB gol chassis forend
    for sy in (0.0295, -0.0295):
        for i in range(6):  # chassis vent slots (real AWM tell)
            box("forend_vent", 0.615 + i * 0.036, -0.016, 0.020, 0.006,
                0.002, M("GunDetailDark"), cy=sy * 0.94, bevel=0.0008)
        for i in range(4):  # grip grooves, dark recessed
            box("forend_groove", 0.640 + i * 0.045, -0.038, 0.006, 0.024,
                0.002, M("GunDetailDark"), cy=sy * 0.94, rot_y=0.3, bevel=0.0008)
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
    # BF: stock wedge khatam — upar seedhi comb, neeche concave curve
    # wrist notch tak (asal M249 stock), butt gehra, aage patla gala
    prism("stock", [(0.014, 0.034), (0.130, 0.034), (0.205, 0.028),
                    (0.252, 0.014), (0.268, -0.010), (0.262, -0.034),
                    (0.228, -0.040), (0.192, -0.038), (0.158, -0.046),
                    (0.122, -0.062), (0.084, -0.082), (0.046, -0.098),
                    (0.014, -0.104)],
          0.052, M("GunPolymer"), bevel=0.005)
    # cheek swell sirf upari hisse par (poora wedge nahi)
    prism("stock_swell", [(0.022, 0.028), (0.140, 0.026), (0.185, 0.006),
                          (0.150, -0.022), (0.070, -0.034), (0.022, -0.028)],
          0.058, M("GunPolymer"), bevel=0.005)
    for sy in (0.0275, -0.0275):  # BF stamped side panel: recess + frame
        prism("stock_panel", [(0.040, -0.038), (0.150, -0.034),
                              (0.175, -0.052), (0.120, -0.078),
                              (0.052, -0.090), (0.036, -0.062)],
              0.002, M("GunDetailDark"), cy=sy, bevel=0.001)
        for i in range(3):  # panel ke andar horizontal stiffening ribs
            box("stock_rib", 0.098, -0.052 - i * 0.013, 0.082, 0.004,
                0.002, M("GunPolymer"), cy=sy * 1.03, rot_y=0.10,
                bevel=0.0008)
    box("stock_sling", 0.030, 0.048, 0.020, 0.022, 0.010, M("GunMetalDark"))
    box("buttpad", 0.007, -0.035, 0.014, 0.146, 0.054, M("GunRubber"), rot_y=0.04)
    for i in range(5):
        box("butt_rib", 0.001, -0.085 + i * 0.026, 0.004, 0.010, 0.050,
            M("GunPolymer"), bevel=0.001)
    prism("cheek", [(0.025, 0.030), (0.130, 0.030), (0.175, 0.012),
                    (0.150, -0.020), (0.060, -0.032), (0.025, -0.010)],
          0.060, M("GunPolymer"), bevel=0.006)
    box("shoulder_rest", 0.052, 0.044, 0.058, 0.007, 0.034,
        M("GunMetalDark"), rot_y=-0.18)  # AV seated flip rest
    box("stock_hinge", 0.262, 0.000, 0.026, 0.082, 0.058, M("GunMetalDark"))
    # boxy receiver + top feed cover + rail
    box("receiver", 0.420, 0.010, 0.340, 0.096, 0.064, M("GunMetalDark"))
    box("receiver_step", 0.420, 0.052, 0.330, 0.014, 0.056, M("GunMetalDark"))
    box("receiver_low", 0.420, -0.050, 0.300, 0.016, 0.056, M("GunMetalDark"))
    box("recv_seam", 0.420, -0.040, 0.304, 0.003, 0.058, M("GunRubber"))
    prism("feed_cover", [(0.285, 0.060), (0.575, 0.060), (0.590, 0.082),
                         (0.560, 0.090), (0.300, 0.090), (0.282, 0.078)],
          0.060, M("GunMetalDark"))
    box("feed_latch", 0.292, 0.068, 0.018, 0.030, 0.040, M("GunMetalDark"))
    for hx in (0.340, 0.450, 0.545):
        cyl_y("feed_hinge", hx, 0.088, 0.006, 0.058, M("GunMetalMid"), verts=10)
    for i in range(5):
        box("feed_rib", 0.330 + i * 0.055, 0.072, 0.007, 0.024, 0.061,
            M("GunMetalDark"), bevel=0.001)
    box("top_rail", 0.430, 0.094, 0.240, 0.010, 0.034, M("GunMetalDark"))
    for i in range(12):
        box("rail_tooth", 0.325 + i * 0.0185, 0.102, 0.009, 0.007, 0.036,
            M("GunMetalDark"), bevel=0.0008)
    # two-tone receiver: grey steel side plates (real M249 read) +
    # feed-tray / charging slot detail on both faces
    for sy in (0.0335, -0.0335):
        # BB teen segmented panels; BF stamped depth: utha hua frame,
        # andar recessed gehra panel, vertical stiffening ribs —
        # flat grey rectangle read khatam
        for pcx, pw in [(0.318, 0.088), (0.420, 0.096), (0.522, 0.088)]:
            box("recv_plate", pcx, 0.004, pw, 0.062, 0.002,
                M("GunDetailDark"), cy=sy * 0.97, bevel=0.002)
            box("recv_plate_in", pcx, 0.004, pw - 0.016, 0.046, 0.003,
                M("GunReceiverGrey"), cy=sy * 1.01, bevel=0.002)
            for fz in (0.033, -0.025):  # frame top/bottom uthi patri
                box("recv_frame", pcx, fz, pw, 0.006, 0.004,
                    M("GunReceiverGrey"), cy=sy * 1.04, bevel=0.001)
            for fx in (pcx - pw / 2 + 0.003, pcx + pw / 2 - 0.003):
                box("recv_frame_v", fx, 0.004, 0.006, 0.062, 0.004,
                    M("GunReceiverGrey"), cy=sy * 1.04, bevel=0.001)
            for i in range(3):  # andar ki stiffening ribs
                box("recv_stiff", pcx - pw / 4 + i * pw / 4, 0.004,
                    0.005, 0.042, 0.002, M("GunDetailDark"),
                    cy=sy * 1.06, bevel=0.0008)
        for i in range(9):  # rivet row
            cyl_y("recv_rivet", 0.285 + i * 0.034, -0.032, 0.0032, 0.004,
                  M("GunMetalMid"), cy=sy * 1.04, verts=8)
        box("recv_slot", 0.460, 0.030, 0.110, 0.008, 0.0025,
            M("GunRubber"), cy=sy * 1.05, bevel=0.0006)
        box("recv_rib", 0.415, -0.022, 0.270, 0.005, 0.0025,
            M("GunRubber"), cy=sy * 1.05, bevel=0.0006)
    # side mag port (M249 tell) + selector
    box("mag_port", 0.395, -0.014, 0.040, 0.028, 0.003, M("GunDetailDark"),
        cy=-0.035, rot_y=0.25)
    box("selector", 0.330, -0.038, 0.034, 0.009, 0.005, M("GunMetalMid"),
        cy=-0.036, rot_y=-0.3)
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
    for i in range(3):
        box("grip_rib", 0.306 - i * 0.004, -0.085 - i * 0.022, 0.034, 0.004,
            0.038, M("GunRubber"), rot_y=-0.28, bevel=0.0008)
    trigger_group(0.345, 0.405, -0.055, -0.098)
    # BELT BOX under receiver (the M249 read — not a stick mag), wider
    # than the receiver, with lid, ribs and a belt strip up the side
    prism("belt_box", [(0.415, -0.058), (0.580, -0.058), (0.588, -0.160),
                       (0.560, -0.178), (0.435, -0.178), (0.410, -0.155)],
          0.088, M("GunBeltBox"), group="mag")
    box("belt_lid", 0.498, -0.062, 0.178, 0.016, 0.094, M("GunMetalDark"), group="mag")
    for i in range(3):
        box("belt_rib", 0.452 + i * 0.046, -0.122, 0.012, 0.100, 0.092,
            M("GunRubber"), group="mag", bevel=0.001)
    box("belt_base", 0.498, -0.180, 0.140, 0.012, 0.090, M("GunRubber"), group="mag")
    for sy in (0.045, -0.045):
        box("belt_seam", 0.498, -0.140, 0.150, 0.004, 0.002, M("GunRubber"),
            group="mag", cy=sy)
        box("belt_patch", 0.498, -0.098, 0.052, 0.024, 0.0015,
            M("GunBeltBox"), group="mag", cy=sy)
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
    prism("heat_shield", [(0.592, 0.034), (0.660, 0.044), (0.780, 0.044),
                          (0.836, 0.034), (0.846, 0.012), (0.840, -0.024),
                          (0.780, -0.034), (0.630, -0.034), (0.592, -0.018)],
          0.056, M("GunPolymer"), bevel=0.006)
    for sy in (0.0272, -0.0272):  # BB recessed gehre slots
        for i in range(5):
            box("shield_slot", 0.628 + i * 0.044, 0.018, 0.022, 0.006, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0008)
            box("shield_slot", 0.650 + i * 0.044, -0.010, 0.022, 0.006, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0008)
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
        box("handle_groove", 0.662 + i * 0.027, 0.106 - i * 0.0043,
            0.004, 0.021, 0.0235, M("GunRubber"), cy=0.016, rot_y=0.16,
            bevel=0.0008)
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
