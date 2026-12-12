# TDM Arena v3.7 guns part 2 — own procedural models (no ripped assets).
# Falcon (SCAR-L proportions) / Marksman (Kar98) / Twin (S686 over/under).
# Unified metre scale like v3.6: 1 unit = 1 m, +X muzzle, Z up (Blender).
# Helpers/materials reused from build_guns_v36.py (exec up to its builders).
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/build_guns_v37.py -- falcon|marksman|twin|all
import os, sys
_here = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(_here, "build_guns_v36.py")).read()
exec(_src.split("BUILDERS =")[0])  # helpers + export(); v36 builders unused

def setup37():
    setup_mats()
    tan_tex = make_tex("tex_tan", (0.42, 0.33, 0.20), 0.22)
    walnut_tex = make_tex("tex_walnut", (0.235, 0.115, 0.052), 0.2, wood=True)
    mat("GunTan", None, 0.8, 0.0, tan_tex)
    tan_light = make_tex("tex_tan_light", (0.50, 0.40, 0.25), 0.20)
    mat("GunTanLight", None, 0.78, 0.0, tan_light)
    nickel_tex = make_tex("tex_nickel", (0.42, 0.43, 0.45), 0.16)
    mat("GunNickel", None, 0.38, 0.85, nickel_tex)
    mat("GunTanDark", (0.15, 0.11, 0.06), 0.82, 0.0)
    mat("GunWalnut", None, 0.54, 0.0, walnut_tex)  # AV oiled walnut
    mat("GunBrass", (0.45, 0.32, 0.10), 0.35, 0.85)
    mat("GunShellRed", (0.42, 0.05, 0.04), 0.55, 0.0)

def scope(cx, rail_z, length, r_tube, r_obj, group):
    """Long slim scope tube on two ring mounts; centre x=cx."""
    cz = rail_z + 0.032
    cyl_x("scope_tube", cx - length / 2, cx + length / 2, r_tube,
          M("GunMetalDark"), group, cz=cz, verts=20)
    cyl_x("scope_objective", cx + length / 2 - 0.035, cx + length / 2 + 0.008,
          r_obj, M("GunMetalDark"), group, cz=cz, verts=20)
    cyl_x("scope_lens", cx + length / 2 + 0.007, cx + length / 2 + 0.010,
          r_obj * 0.82, M("GunLensDark"), group, cz=cz, verts=20)
    cyl_x("scope_ocular", cx - length / 2 - 0.018, cx - length / 2 + 0.012,
          r_tube * 1.25, M("GunRubber"), group, cz=cz, verts=18)
    cyl_z("scope_turret_top", cx, cz + r_tube - 0.004, cz + r_tube + 0.018,
          0.013, M("GunMetalMid"), group)
    cyl_y("scope_turret_side", cx, cz, 0.013, 0.052, M("GunMetalMid"), group)
    for mx in (cx - length * 0.30, cx + length * 0.30):
        box("scope_mount", mx, rail_z + 0.010, 0.020, 0.024, 0.034,
            M("GunMetalDark"), group)
        cyl_x("scope_ring", mx - 0.008, mx + 0.008, r_tube + 0.004,
              M("GunMetalMid"), group, cz=cz, verts=18)

# ================= FALCON (SCAR-L proportions, 0.89 m) =================
# Child AB: real SCAR FDE is famously TWO-TONE (light upper, darker
# lower/stock) -- that mismatch IS the identity. Plus upper screw row,
# gas regulator, ambi controls, rail covers.
def build_falcon():
    clear(); setup37()
    # folding "boot" stock: tall angled butt, concave underside, cheek riser
    prism("stock", [(0.018, 0.038), (0.232, 0.036), (0.246, 0.002),
                    (0.205, -0.026), (0.135, -0.014), (0.082, -0.042),
                    (0.052, -0.084), (0.018, -0.086)], 0.044, M("GunTan"))
    prism("cheek_riser", [(0.022, 0.060), (0.165, 0.060), (0.205, 0.038),
                          (0.022, 0.028)], 0.047, M("GunTanDark"))
    box("buttpad", 0.014, -0.024, 0.016, 0.132, 0.047, M("GunRubber"), rot_y=0.06)
    box("stock_hinge", 0.248, 0.012, 0.030, 0.078, 0.054, M("GunMetalDark"))
    cyl_y("hinge_pin", 0.248, 0.030, 0.009, 0.060, M("GunMetalMid"))
    box("stock_latch", 0.228, -0.018, 0.040, 0.013, 0.020, M("GunTanDark"), rot_y=0.2)
    # boxy monolithic upper receiver + lower (tan, dark controls)
    box("upper", 0.475, 0.038, 0.455, 0.072, 0.056, M("GunTanLight"))
    box("lower", 0.405, -0.018, 0.215, 0.062, 0.050, M("GunTan"))
    prism("magwell", [(0.410, -0.038), (0.492, -0.038), (0.500, -0.095),
                      (0.424, -0.098)], 0.042, M("GunTanDark"))
    box("eject_port", 0.455, 0.042, 0.080, 0.028, 0.004, M("GunRubber"), cy=-0.029)
    cyl_y("selector", 0.335, -0.020, 0.010, 0.058, M("GunMetalDark"))
    box("selector_lever", 0.322, -0.020, 0.036, 0.010, 0.007, M("GunMetalDark"), cy=-0.031)
    box("mag_release", 0.498, -0.018, 0.018, 0.022, 0.009, M("GunMetalDark"), cy=-0.028)
    box("bolt_release", 0.405, 0.006, 0.014, 0.034, 0.007, M("GunMetalDark"), cy=-0.028)
    # large reciprocating charging-handle knob (side tell)
    cyl_y("charging_stem", 0.585, 0.034, 0.007, 0.040, M("GunMetalDark"), cy=-0.040)
    cyl_y("charging_knob", 0.585, 0.034, 0.014, 0.026, M("GunPolymer"), cy=-0.062)
    # grip + trigger
    prism("grip", [(0.302, -0.038), (0.344, -0.042), (0.322, -0.148),
                   (0.280, -0.136)], 0.035, M("GunPolymer"))
    box("grip_cap", 0.301, -0.145, 0.046, 0.010, 0.037, M("GunRubber"), rot_y=-0.28)
    trigger_group(0.350, 0.408, -0.050, -0.090)
    # short railed handguard (front of monolithic upper) + side/bottom stubs
    box("handguard", 0.640, 0.018, 0.175, 0.082, 0.062, M("GunTanLight"))
    for i in range(6):
        x = 0.575 + i * 0.027
        box("hg_side_rail", x, 0.012, 0.010, 0.052, 0.008, M("GunTanDark"), cy=0.034, bevel=0.001)
        box("hg_side_rail", x, 0.012, 0.010, 0.052, 0.008, M("GunTanDark"), cy=-0.034, bevel=0.001)
        box("hg_bot_rail", x, -0.028, 0.010, 0.011, 0.034, M("GunTanDark"), bevel=0.001)
    # uninterrupted top rail receiver -> handguard
    box("top_rail", 0.490, 0.080, 0.470, 0.013, 0.036, M("GunTanDark"))
    for i in range(25):
        box("rail_tooth", 0.268 + i * 0.0185, 0.089, 0.009, 0.007, 0.038,
            M("GunTanDark"), bevel=0.0008)
    # barrel, gas block + tall flip front sight, rear flip sight, muzzle brake
    cyl_x("barrel", 0.715, 0.862, 0.011, M("GunMetalDark"))
    box("gas_block", 0.745, 0.032, 0.036, 0.075, 0.036, M("GunMetalDark"))
    box("sight_front_base", 0.745, 0.074, 0.030, 0.014, 0.034, M("GunMetalDark"))
    box("sight_front_ear", 0.745, 0.096, 0.008, 0.034, 0.006, M("GunMetalDark"), cy=0.015)
    box("sight_front_ear", 0.745, 0.096, 0.008, 0.034, 0.006, M("GunMetalDark"), cy=-0.015)
    cyl_z("sight_front_post", 0.745, 0.078, 0.110, 0.003, M("GunMetalMid"))
    box("sight_rear_base", 0.285, 0.094, 0.032, 0.012, 0.036, M("GunMetalDark"))
    box("sight_rear_ear", 0.285, 0.108, 0.008, 0.020, 0.006, M("GunMetalDark"), cy=0.014)
    box("sight_rear_ear", 0.285, 0.108, 0.008, 0.020, 0.006, M("GunMetalDark"), cy=-0.014)
    cyl_x("muzzle_brake", 0.855, 0.890, 0.016, M("GunMetalDark"))
    for i in range(3):
        cyl_x("brake_slot", 0.862 + i * 0.009, 0.866 + i * 0.009, 0.017,
              M("GunMetalMid"), verts=18)
    # upper receiver screw row + ejection cover + brass deflector
    for sy in (0.029, -0.029):
        for sx in (0.300, 0.410, 0.520, 0.630):
            cyl_y("upper_screw", sx, 0.058, 0.005, 0.004,
                  M("GunMetalDark"), cy=sy, verts=10)
    box("eject_cover", 0.455, 0.042, 0.084, 0.032, 0.003,
        M("GunTanDark"), cy=-0.0295)
    prism("deflector", [(0.408, 0.028), (0.428, 0.056), (0.410, 0.058)],
          0.008, M("GunTanDark"), cy=-0.028)
    # gas regulator knob at gas block + barrel profile steps
    cyl_z("gas_reg", 0.745, 0.060, 0.076, 0.012, M("GunMetalMid"),
          verts=12)
    cyl_x("barrel_step", 0.800, 0.812, 0.014, M("GunMetalDark"))
    # rail covers on side rails (ribbed polymer panels)
    for sy in (0.037, -0.037):
        box("rail_cover", 0.640, 0.012, 0.130, 0.046, 0.005,
            M("GunTanDark"), cy=sy, bevel=0.002)
        for i in range(6):
            box("cover_rib", 0.590 + i * 0.020, 0.012, 0.006, 0.040,
                0.003, M("GunRubber"), cy=sy * 1.08, bevel=0.0008)
    # curved STANAG mag, correct size (dark against tan)
    mag_curve("mag", [(0.454, -0.065), (0.456, -0.110), (0.465, -0.150),
                      (0.480, -0.186)], 0.027, 0.027, M("GunMagSteel"))
    # attachments re-proportioned (2x fitted optic)
    scope(0.400, 0.093, 0.165, 0.019, 0.025, "attach_scope_2x")
    suppressor(0.862, 0.180, 0.019)
    mag_curve("ext_mag", [(0.454, -0.065), (0.456, -0.118), (0.467, -0.168),
                          (0.487, -0.214)], 0.0295, 0.031, M("GunMagSteel"),
              group="attach_ext_mag")
    prism("foregrip", [(0.618, -0.020), (0.654, -0.020), (0.648, -0.128),
                       (0.616, -0.124)], 0.033, M("GunPolymer"),
          group="attach_foregrip")
    laser(0.700, 0.012, -0.044)
    return "gun_scarl_world.glb"

# ================= MARKSMAN (Kar98 proportions, 1.11 m) =================
def build_marksman():
    clear(); setup37()
    # full-length wood stock: dropped butt, straight wrist, fore-stock to
    # near the muzzle. NO pistol grip, NO protruding magazine.
    prism("stock", [(0.012, 0.004), (0.215, -0.004), (0.295, -0.016),
                    (0.540, -0.012), (0.890, -0.004), (0.928, -0.020),
                    (0.895, -0.046), (0.545, -0.066), (0.375, -0.074),
                    (0.315, -0.096), (0.255, -0.078), (0.105, -0.114),
                    (0.012, -0.128)], 0.044, M("GunWalnut"))
    box("buttplate", 0.006, -0.062, 0.012, 0.140, 0.046, M("GunMetalDark"), rot_y=0.05)
    for sy in (0.0225, -0.0225):  # AV framed sling slot, dark recess
        box("sling_frame", 0.150, -0.062, 0.052, 0.016, 0.003, M("GunMetalDark"), cy=sy)
        box("sling_slot", 0.150, -0.062, 0.042, 0.008, 0.004, M("GunRubber"), cy=sy)
    for i in range(4):  # wrist checkering ribs
        box("wrist_rib", 0.268 + i * 0.012, -0.052, 0.005, 0.055, 0.047,
            M("GunWalnut"), rot_y=0.5, bevel=0.001)
    for sy in (0.023, -0.023):  # BF stock groove + fore groove line
        box("stock_groove", 0.238, -0.048, 0.070, 0.004, 0.002,
            M("GunDetailDark"), cy=sy, rot_y=0.10, bevel=0.0008)  # BR cheek se bahar
        box("fore_groove", 0.700, -0.030, 0.330, 0.005, 0.002,
            M("GunDetailDark"), cy=sy, bevel=0.0008)
    # receiver + barrel (600 mm) + stepped muzzle
    box("receiver", 0.395, 0.008, 0.190, 0.052, 0.046, M("GunMetalDark"))
    cyl_x("receiver_top", 0.305, 0.490, 0.020, M("GunMetalDark"),
          cz=0.030, verts=18)  # BF gol top, slab nahi
    # BN: ejection port visible side par (pehle far side tha) +
    # receiver stamped panel dono taraf + soft cheek swell
    box("eject_port", 0.420, 0.016, 0.070, 0.022, 0.003,
        M("GunRubber"), cy=-0.024, bevel=0.001)  # BR asal visible -Y
    box("eject_bolt", 0.415, 0.016, 0.044, 0.012, 0.003,
        M("GunSteelBright"), cy=-0.025)
    box("eject_frame", 0.420, 0.029, 0.076, 0.003, 0.003,
        M("GunMetalMid"), cy=-0.024, bevel=0.0008)
    for sy in (0.0235, -0.0235):
        box("recv_recess", 0.395, -0.002, 0.150, 0.026, 0.002,
            M("GunDetailDark"), cy=sy, bevel=0.001)
        box("recv_frame_b", 0.395, -0.017, 0.160, 0.003, 0.003,
            M("GunMetalMid"), cy=sy, bevel=0.0008)
        prism("cheek", [(0.040, -0.024), (0.075, -0.014), (0.125, -0.012),
                        (0.172, -0.020), (0.200, -0.038), (0.196, -0.060),
                        (0.160, -0.080), (0.105, -0.086), (0.062, -0.074),
                        (0.040, -0.048)],
              0.0016, M("GunWalnut"), cy=sy * 0.98, bevel=0.0022)  # BR
        prism("cheek2", [(0.082, -0.028), (0.125, -0.024), (0.162, -0.034),
                         (0.166, -0.054), (0.132, -0.068), (0.094, -0.060),
                         (0.078, -0.042)],
              0.0016, M("GunWalnut"), cy=sy * 1.02, bevel=0.0022)
        box("hg_groove", 0.700, 0.014, 0.300, 0.003, 0.002,
            M("GunDetailDark"), cy=sy * 0.82, bevel=0.0005)
    for px in (0.330, 0.470):
        cyl_y("recv_pin", px, -0.006, 0.0035, 0.050, M("GunMetalMid"), verts=10)
    cyl_x("receiver_ring", 0.465, 0.495, 0.026, M("GunMetalDark"), cz=0.012, verts=18)
    cyl_x("barrel_rear", 0.480, 0.760, 0.0135, M("GunMetalDark"), cz=0.012)
    cyl_x("barrel_front", 0.755, 1.095, 0.0095, M("GunMetalDark"), cz=0.012)  # AV blued, stepped
    cyl_x("muzzle", 1.088, 1.110, 0.013, M("GunMetalDark"), cz=0.012)
    # wood top handguard over most of the barrel
    prism("handguard", [(0.508, 0.030), (0.720, 0.028), (0.885, 0.024),
                        (0.905, 0.006), (0.700, -0.002), (0.508, -0.002)],
          0.036, M("GunWalnut"))  # AV tapered top wood
    # two barrel bands (frame around stock + barrel)
    for bx, top, bot in [(0.625, 0.032, -0.062), (0.865, 0.028, -0.050)]:
        box("band_top", bx, top, 0.011, 0.006, 0.046, M("GunMetalDark"))
        box("band_bot", bx, bot, 0.011, 0.006, 0.046, M("GunMetalDark"))
        box("band_side", bx, (top + bot) / 2, 0.011, top - bot, 0.005,
            M("GunMetalDark"), cy=0.024)
        box("band_side", bx, (top + bot) / 2, 0.015, top - bot, 0.006,
            M("GunMetalDark"), cy=-0.024)
    # internal magazine: flush floorplate only, barely proud of the stock
    prism("floorplate", [(0.375, -0.058), (0.472, -0.058), (0.468, -0.078),
                         (0.382, -0.080)], 0.036, M("GunMetalDark"))
    for sx2 in (0.392, 0.455):  # BN floorplate screws
        cyl_z("floor_screw", sx2, -0.082, -0.074, 0.0035,
              M("GunMetalMid"), verts=10)
    trigger_group(0.312, 0.372, -0.052, -0.092)
    # turned-down bolt handle with round knob (reload tell)
    cyl_x("bolt_body", 0.285, 0.360, 0.017, M("GunMetalMid"), cz=0.014, verts=16)
    box("bolt_shroud", 0.282, 0.014, 0.028, 0.040, 0.038, M("GunMetalDark"))
    cyl_y("bolt_stem", 0.330, 0.008, 0.006, 0.045, M("GunMetalMid"), cy=-0.038)
    cyl_z("bolt_drop", 0.330, -0.038, 0.006, 0.006, M("GunMetalMid"), cy=-0.058)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10,
                                         radius=0.0145, location=(0.330, -0.058, -0.042))
    knob = bpy.context.active_object
    knob.name = "bolt_knob"
    finish(knob, M("GunMetalMid"), "body", 0)  # AV worn steel knob
    # tangent rear sight + hooded front sight
    box("rs_base", 0.515, 0.040, 0.055, 0.014, 0.034, M("GunMetalDark"))
    box("rs_leaf", 0.510, 0.050, 0.052, 0.007, 0.020, M("GunMetalMid"), rot_y=-0.16)
    box("fs_base", 1.035, 0.026, 0.034, 0.020, 0.028, M("GunMetalDark"))
    cyl_z("fs_post", 1.035, 0.030, 0.058, 0.003, M("GunMetalMid"))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.013, minor_radius=0.0028,
                                     major_segments=18, minor_segments=8,
                                     location=(1.035, 0, 0.048),
                                     rotation=(0, math.radians(90), 0))
    hood = bpy.context.active_object
    hood.name = "fs_hood"
    finish(hood, M("GunMetalDark"), "body", 0)
    prism("nose_cap", [(0.906, 0.006), (0.928, 0.002), (0.928, -0.040),
                       (0.906, -0.046)], 0.044, M("GunMetalDark"))
    box("bayonet_lug", 0.945, -0.016, 0.045, 0.012, 0.014, M("GunMetalDark"))
    cyl_y("stock_disc", 0.185, -0.058, 0.011, 0.047, M("GunMetalDark"), verts=16)
    cyl_y("disc_hole", 0.185, -0.058, 0.004, 0.049, M("GunRubber"), verts=10)
    # scope mounts on receiver (bases stay with body) + long slim 4x scope.
    # Extended mag is INTERNAL: no attach_ext_mag mesh at all.
    for mx in (0.345, 0.455):
        box("scope_base", mx, 0.040, 0.030, 0.014, 0.036, M("GunMetalDark"))
    scope(0.400, 0.047, 0.275, 0.016, 0.024, "attach_scope_4x")
    suppressor(1.082, 0.200, 0.018)
    # suppressor() builds around z=0; barrel line is z=0.012 — shift its parts
    for obj, g in PARTS:
        if g == "attach_suppressor":
            obj.location.z += 0.012
    return "gun_bolt_rifle_ph.glb"

# ================= TWIN (S686 over/under rebuild, 1.08 m) =================
# Child AB: 686 Silver Pigeon identity = NICKEL engraved low-profile
# receiver (was black), schnabel forend, scroll medallion, tang
# safety/selector, single trigger, blued barrels, walnut checkering.
def build_twin():
    clear(); setup37()
    # walnut stock with pistol-grip wrist
    prism("stock", [(0.012, 0.002), (0.200, 0.000), (0.272, -0.012),
                    (0.300, -0.040), (0.278, -0.105), (0.240, -0.118),
                    (0.205, -0.082), (0.105, -0.110), (0.012, -0.126)],
          0.046, M("GunWalnut"))
    box("buttpad", 0.007, -0.062, 0.014, 0.136, 0.048, M("GunRubber"), rot_y=0.05)
    for i in range(4):
        box("grip_rib", 0.252 + i * 0.011, -0.072, 0.005, 0.070, 0.049,
            M("GunWood"), rot_y=0.45, bevel=0.001)
    # break-action receiver: hinge pin, top lever, safety, fences
    box("receiver", 0.368, -0.002, 0.150, 0.080, 0.052, M("GunNickel"))
    box("receiver_top", 0.380, 0.048, 0.120, 0.012, 0.044, M("GunNickel"))
    # engraved side plates: border line + scroll medallion oval
    for sy in (0.027, -0.027):
        prism("side_plate", [(0.308, 0.026), (0.428, 0.026),
                             (0.438, -0.006), (0.428, -0.034),
                             (0.308, -0.034), (0.298, -0.004)],
              0.003, M("GunNickel"), cy=sy)
        cyl_y("medallion", 0.368, -0.004, 0.017, 0.003,
              M("GunMetalMid"), cy=sy * 1.06, verts=20)
        cyl_y("medallion_in", 0.368, -0.004, 0.010, 0.004,
              M("GunNickel"), cy=sy * 1.06, verts=16)
        for ex in (0.322, 0.414):  # scroll curls (small rings)
            cyl_y("scroll", ex, -0.004, 0.007, 0.003,
                  M("GunMetalMid"), cy=sy * 1.06, verts=12)
    cyl_y("hinge_pin", 0.428, -0.018, 0.011, 0.058, M("GunMetalMid"))
    box("top_lever", 0.330, 0.052, 0.055, 0.010, 0.016, M("GunMetalMid"), rot_y=-0.12)
    box("safety", 0.300, 0.040, 0.022, 0.010, 0.014, M("GunMetalMid"))
    box("fence", 0.438, 0.018, 0.020, 0.075, 0.056, M("GunNickel"))
    trigger_group(0.282, 0.340, -0.042, -0.082)
    # TWIN barrels, stacked over/under (figure-8 muzzle) — the identity
    cyl_x("barrel_upper", 0.430, 1.080, 0.0165, M("GunMetalDark"), cz=0.030, verts=22)
    cyl_x("barrel_lower", 0.430, 1.080, 0.0165, M("GunMetalDark"), cz=0.000, verts=22)
    cyl_x("bore_upper", 1.078, 1.082, 0.010, M("GunRubber"), cz=0.030, verts=18)
    cyl_x("bore_lower", 1.078, 1.082, 0.010, M("GunRubber"), cz=0.000, verts=18)
    box("barrel_web", 0.750, 0.015, 0.640, 0.010, 0.020, M("GunMetalDark"))
    # ventilated rib + bead sight
    for i in range(9):
        box("rib_post", 0.470 + i * 0.072, 0.049, 0.030, 0.008, 0.013,
            M("GunMetalDark"), bevel=0.001)
    box("rib", 0.755, 0.055, 0.630, 0.006, 0.015, M("GunMetalMid"))
    cyl_z("bead", 1.055, 0.056, 0.066, 0.004, M("GunBrass"))
    # walnut forend under the barrels (no pump, no mag tube)
    prism("forend", [(0.445, -0.008), (0.700, -0.010), (0.728, -0.026),
                     (0.716, -0.048), (0.688, -0.058), (0.470, -0.058),
                     (0.442, -0.038)], 0.050, M("GunWalnut"))
    prism("schnabel", [(0.688, -0.040), (0.730, -0.028), (0.728, -0.050),
                       (0.700, -0.062)], 0.044, M("GunWalnut"))
    for i in range(5):
        box("forend_groove", 0.505 + i * 0.040, -0.038, 0.008, 0.038, 0.053,
            M("GunWood"), rot_y=0.25, bevel=0.001)
    box("forend_latch", 0.575, -0.060, 0.045, 0.010, 0.024, M("GunMetalDark"))
    # attachments: choke tubes + bullet loops only (PUBG S686 identity).
    # No red dot, no suppressor, no ext tube, no laser.
    for cz in (0.030, 0.000):
        cyl_x("choke", 1.055, 1.088, 0.019, M("GunMetalMid"),
              "attach_choke", cz=cz, verts=22)
        cyl_x("choke_bore", 1.086, 1.089, 0.010, M("GunRubber"),
              "attach_choke", cz=cz, verts=18)
    for i in range(4):  # shells in loops on the stock side
        sx = 0.085 + i * 0.034
        cyl_z("shell_body", sx, -0.082, -0.038, 0.0105, M("GunShellRed"),
              "attach_bullet_loops", cy=-0.030, verts=14)
        cyl_z("shell_brass", sx, -0.038, -0.024, 0.011, M("GunBrass"),
              "attach_bullet_loops", cy=-0.030, verts=14)
        box("loop_strap", sx, -0.062, 0.026, 0.014, 0.006, M("GunRubber"),
            "attach_bullet_loops", cy=-0.038, bevel=0.001)
    return "gun_shotgun_world.glb"

BUILDERS = {"falcon": build_falcon, "marksman": build_marksman, "twin": build_twin}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
