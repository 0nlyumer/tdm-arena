# TDM Arena v4.0 categories — own procedural models (no ripped assets).
# Mid sniper / DMR / SMG / pistol / pump shotgun / crossbow / melee /
# grenades. Metre scale, +X muzzle, helpers reused from build_guns_v36.
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/build_guns_v40.py -- all|ridge|kite|...
import math, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(ROOT, "tools_src/build_guns_v36.py")).read()
exec(src.split("# ================= VIPER")[0])
exec(src[src.index("def export(fname):"):src.index("BUILDERS =")])

def scope(cx, rail_z, length=0.26, r=0.021, group="attach_scope_4x"):
    cyl_x("scope_tube", cx - length/2, cx + length/2, r, M("GunMetalDark"), group, cz=rail_z + 0.045, verts=24)
    cyl_x("scope_obj", cx + length/2 - 0.05, cx + length/2, r*1.45, M("GunMetalDark"), group, cz=rail_z + 0.045, verts=24)
    cyl_x("scope_lens", cx + length/2 - 0.004, cx + length/2, r*1.25, M("GunLensDark"), group, cz=rail_z + 0.045, verts=24)
    cyl_x("scope_eye", cx - length/2, cx - length/2 + 0.045, r*1.25, M("GunRubber"), group, cz=rail_z + 0.045, verts=24)
    cyl_z("scope_turret", cx, rail_z + 0.062, rail_z + 0.082, 0.013, M("GunMetalMid"), group)
    cyl_y("scope_wind", cx, rail_z + 0.045, 0.012, 0.062, M("GunMetalMid"), group)
    for dx in (-0.07, 0.07):
        box("scope_ring", cx + dx, rail_z + 0.018, 0.018, 0.038, 0.036, M("GunMetalDark"), group)

def stock_prism(x1, x2, ztop, zbot, w, material):
    prism("stock", [(x1, ztop), (x2, ztop - 0.01), (x2 + 0.02, zbot + 0.03),
                    (x1 + 0.05, zbot), (x1, zbot + 0.015)], w, material)
    box("buttpad", x1 + 0.006, (ztop + zbot)/2, 0.014, ztop - zbot, w + 0.004, M("GunRubber"))

def grip_prism(cx, ztop, length=0.11, w=0.034):
    prism("grip", [(cx - 0.021, ztop), (cx + 0.021, ztop),
                   (cx - 0.002, ztop - length), (cx - 0.042, ztop - length + 0.012)],
          w, M("GunPolymer"))

# ---- RIDGE: P-24 mid bolt sniper (M24-type, 1.09 m + suppressor) ----
# Child AF remaining-detail pass: hinged floorplate (internal mag, no
# detachable box), round-top long action + ejection port, swept bolt,
# heavy straight-taper barrel with crown/thread cap (no brake), HS
# stock with cheek riser + palm swell, folded bipod under beavertail
# forend. AABB/grip/fore fracs unchanged (grip .36, fore .68).
def build_ridge():
    clear(); setup_mats()
    stock_tex = make_tex("tex_stockgrey", (0.085, 0.088, 0.092), 0.38)
    mat("GunStockGrey", None, 0.85, 0.0, stock_tex)
    # HS-style stock: high comb, palm swell wrist, beavertail forend
    prism("stock", [(0.0, 0.038), (0.30, 0.034), (0.36, 0.012),
                    (0.34, -0.028), (0.28, -0.052), (0.10, -0.072),
                    (0.0, -0.068)], 0.047, M("GunStockGrey"))
    box("buttpad", 0.004, -0.015, 0.016, 0.112, 0.050, M("GunRubber"))
    box("butt_spacer", 0.016, -0.015, 0.008, 0.104, 0.048,
        M("GunPolymer"))
    box("cheek", 0.135, 0.047, 0.21, 0.020, 0.052, M("GunStockGrey"))
    for sy in (0.0245, -0.0245):  # stipple grip panels on wrist
        box("stipple", 0.290, -0.028, 0.070, 0.032, 0.003,
            M("GunPolymer"), cy=sy, rot_y=0.30, bevel=0.001)
    # stock belly under the action (floorplate sits in it, no gap)
    prism("belly", [(0.33, -0.006), (0.54, -0.006), (0.54, -0.050),
                    (0.36, -0.055)], 0.044, M("GunStockGrey"))
    prism("forend", [(0.50, -0.008), (0.80, -0.004), (0.845, -0.038),
                     (0.82, -0.052), (0.53, -0.055)], 0.050,
          M("GunStockGrey"))
    for sy in (0.0255, -0.0255):  # forend side panels, flat bottom
        box("fore_panel", 0.66, -0.028, 0.24, 0.030, 0.003,
            M("GunPolymer"), cy=sy, bevel=0.001)
    # folded bipod: mount block + legs tucked along forend underside
    box("bipod_mount", 0.76, -0.062, 0.055, 0.022, 0.040,
        M("GunMetalDark"))
    for sy in (0.021, -0.021):
        cyl_x("bipod_leg", 0.58, 0.765, 0.006, M("GunMetalMid"),
              cz=-0.066, cy=sy, verts=10)
        cyl_x("bipod_foot", 0.565, 0.585, 0.009, M("GunRubber"),
              cz=-0.066, cy=sy, verts=10)
    # round-top long action
    cyl_x("receiver", 0.315, 0.565, 0.027, M("GunMetalDark"),
          cz=0.020, verts=24)
    box("receiver_flat", 0.44, 0.002, 0.25, 0.030, 0.046,
        M("GunMetalDark"))
    box("eject_port", 0.455, 0.028, 0.085, 0.022, 0.004,
        M("GunRubber"), cy=0.025)
    cyl_x("bolt_shroud", 0.300, 0.330, 0.020, M("GunMetalMid"),
          cz=0.020, verts=18)
    box("rail", 0.44, 0.052, 0.24, 0.012, 0.034, M("GunMetalMid"))
    # swept bolt handle + ball (right side, cy+)
    cyl_y("bolt_stem", 0.355, 0.006, 0.006, 0.045, M("GunMetalMid"),
          cy=0.038)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12,
        radius=0.015, location=(0.348, 0.066, -0.004))
    knob = bpy.context.active_object; knob.name = "bolt_ball"
    finish(knob, M("GunMetalDark"), "body", 0)
    box("safety", 0.322, 0.036, 0.020, 0.010, 0.008, M("GunMetalMid"),
        cy=0.024)
    # heavy barrel, crown + thread cap (no muzzle brake on M24-type)
    cyl_x("barrel", 0.55, 1.065, 0.0145, M("GunMetalMid"), cz=0.020,
          verts=24)
    cyl_x("barrel_step", 0.55, 0.62, 0.017, M("GunMetalDark"),
          cz=0.020, verts=24)
    cyl_x("thread_cap", 1.055, 1.09, 0.016, M("GunMetalDark"),
          cz=0.020, verts=24)
    cyl_x("crown", 1.088, 1.092, 0.006, M("GunRubber"), cz=0.020,
          verts=14)
    grip_prism(0.36, -0.03)
    trigger_group(0.40, 0.46, -0.035, -0.075)
    # hinged floorplate flush with stock (internal 5rd), latch + hinge
    box("floorplate", 0.495, -0.052, 0.105, 0.014, 0.036,
        M("GunMetalDark"), group="mag")
    box("floor_latch", 0.545, -0.058, 0.016, 0.010, 0.020,
        M("GunMetalMid"), group="mag")
    cyl_y("floor_hinge", 0.445, -0.052, 0.007, 0.038,
          M("GunMetalMid"), group="mag")
    cyl_y("action_screw1", 0.40, -0.020, 0.006, 0.052,
          M("GunMetalMid"))
    cyl_y("action_screw2", 0.53, -0.020, 0.006, 0.052,
          M("GunMetalMid"))
    scope(0.44, 0.055, 0.28, 0.022, "attach_scope_4x")
    suppressor(1.03, 0.19, 0.020)
    # extended-mag attachment = deeper detachable conversion mag
    box("ext_mag", 0.50, -0.085, 0.080, 0.075, 0.036,
        M("GunMagSteel"), group="attach_ext_mag")
    box("ext_mag_base", 0.50, -0.125, 0.086, 0.010, 0.040,
        M("GunRubber"), group="attach_ext_mag")
    return "gun_ridge_world.glb"


# ---- KITE: DMR semi (SKS proportions, 1.02 m, laminated wood) ----
# Real SKS (reference/guns-real/sks.jpeg): ONE-PIECE wood stock with
# wrist (NO pistol grip), flush fixed mag, silver bolt carrier, leaf
# rear sight, gas tube over barrel, folded bayonet under barrel,
# cleaning rod, hooded front sight.
def build_kite():
    clear(); setup_mats()
    # one-piece stock: butt -> wrist -> fore-end under receiver
    prism("stock", [(0.0, 0.026), (0.10, 0.030), (0.22, 0.030),
                    (0.32, 0.024), (0.40, 0.010), (0.58, -0.006),
                    (0.84, -0.010), (0.872, -0.026), (0.860, -0.042),
                    (0.60, -0.052), (0.46, -0.056), (0.39, -0.074),
                    (0.33, -0.084), (0.27, -0.078), (0.18, -0.090),
                    (0.08, -0.100), (0.0, -0.102)],
          0.046, M("GunWood"), bevel=0.006)  # BB gol comb/wrist
    box("buttplate", 0.005, -0.038, 0.012, 0.138, 0.048, M("GunMetalDark"))
    # wrist swell where the firing hand wraps (no pistol grip on SKS)
    prism("wrist", [(0.300, -0.010), (0.400, -0.018), (0.410, -0.066),
                    (0.330, -0.086), (0.295, -0.055)], 0.047, M("GunWood"),
          bevel=0.007)  # BJ patch outline blend
    # receiver + silver bolt carrier + charging handle
    box("receiver", 0.460, 0.022, 0.300, 0.046, 0.044, M("GunMetalDark"))
    cyl_x("receiver_cover", 0.318, 0.545, 0.021, M("GunMetalDark"),
          cz=0.042, verts=18)  # BB gol cover
    box("bolt_carrier", 0.455, 0.046, 0.190, 0.014, 0.040,
        M("GunSteelBright"))
    for px in (0.345, 0.575):
        cyl_y("recv_pin", px, 0.012, 0.004, 0.048, M("GunMetalMid"), verts=10)
    box("safety_lever", 0.515, 0.000, 0.052, 0.008, 0.003,
        M("GunMetalDark"), cy=-0.024, rot_y=0.30)  # SKS lever
    cyl_y("stock_bolt", 0.150, -0.045, 0.008, 0.048, M("GunMetalMid"),
          verts=14)
    cyl_y("charging", 0.545, 0.042, 0.009, 0.040, M("GunMetalMid"),
          cy=-0.040, verts=12)  # BR visible -Y
    box("receiver_cover", 0.345, 0.046, 0.090, 0.022, 0.042,
        M("GunMetalDark"))
    # BJ stock groove lines + cheek swell + receiver stamped panel
    for sy in (0.0235, -0.0235):
        box("stock_groove", 0.292, -0.020, 0.090, 0.003, 0.002,
            M("GunBakelite"), cy=sy, rot_y=0.03, bevel=0.0005)  # BR cheek se bahar
        box("stock_groove2", 0.288, -0.064, 0.085, 0.003, 0.002,
            M("GunBakelite"), cy=sy, rot_y=-0.02, bevel=0.0005)
        box("fore_groove", 0.680, -0.028, 0.300, 0.003, 0.002,
            M("GunBakelite"), cy=sy, bevel=0.0005)
        # BN cheek: do stepped gol layer, sharp panel outline khatam
        prism("cheek", [(0.046, -0.022), (0.085, -0.012), (0.140, -0.010),
                        (0.195, -0.016), (0.230, -0.032), (0.232, -0.052),
                        (0.198, -0.070), (0.138, -0.078), (0.082, -0.068),
                        (0.050, -0.044)],
              0.0016, M("GunWood"), cy=sy * 0.99, bevel=0.0022)  # BR
        prism("cheek2", [(0.090, -0.024), (0.140, -0.020), (0.185, -0.030),
                         (0.192, -0.050), (0.152, -0.062), (0.108, -0.056),
                         (0.086, -0.040)],
              0.0016, M("GunWood"), cy=sy * 1.03, bevel=0.0022)
        box("recv_recess", 0.460, 0.018, 0.200, 0.034, 0.002,
            M("GunDetailDark"), cy=sy * 0.96, bevel=0.001)
        box("recv_frame_t", 0.460, 0.037, 0.210, 0.004, 0.003,
            M("GunMetalMid"), cy=sy * 0.96, bevel=0.0008)
        box("recv_frame_b", 0.460, -0.001, 0.210, 0.004, 0.003,
            M("GunMetalMid"), cy=sy * 0.96, bevel=0.0008)
    box("eject_port", 0.500, 0.026, 0.070, 0.018, 0.003,
        M("GunRubber"), cy=-0.0235)  # BR asal visible -Y
    box("eject_bolt", 0.495, 0.026, 0.046, 0.010, 0.003,
        M("GunSteelBright"), cy=-0.0240)
    # leaf rear sight on barrel block
    box("rs_block", 0.605, 0.048, 0.045, 0.026, 0.036, M("GunMetalDark"))
    box("rs_leaf", 0.595, 0.066, 0.060, 0.007, 0.020, M("GunMetalMid"),
        rot_y=-0.18)
    # wood upper handguard + gas tube + barrel
    prism("handguard", [(0.625, 0.038), (0.855, 0.034), (0.860, 0.002),
                        (0.630, -0.002)], 0.044, M("GunWood"))
    cyl_x("gas_tube", 0.610, 0.875, 0.011, M("GunMetalDark"), cz=0.020,
          verts=16)
    for sy in (0.0225, -0.0225):
        for i in range(3):
            box("hg_vent", 0.680 + i * 0.065, 0.018, 0.030, 0.008, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0008)
    cyl_x("barrel", 0.600, 1.005, 0.0105, M("GunMetalDark"), cz=-0.006,
          verts=18)  # BB blued, silver nahi
    box("gas_block", 0.868, 0.008, 0.030, 0.052, 0.032, M("GunMetalDark"))
    cyl_x("muzzle", 0.995, 1.022, 0.013, M("GunMetalDark"), cz=-0.006,
          verts=16)
    # hooded front sight
    box("fs_base", 0.965, 0.014, 0.024, 0.034, 0.026, M("GunMetalDark"))
    box("fs_ear", 0.965, 0.048, 0.008, 0.040, 0.006, M("GunMetalDark"),
        cy=0.014)
    box("fs_ear", 0.965, 0.048, 0.008, 0.040, 0.006, M("GunMetalDark"),
        cy=-0.014)
    cyl_z("fs_post", 0.965, 0.028, 0.064, 0.003, M("GunMetalMid"))
    # folded bayonet under barrel (silver blade, the SKS tell)
    prism("bayonet", [(0.660, -0.047), (0.920, -0.044), (0.950, -0.050),
                      (0.925, -0.056), (0.670, -0.060)], 0.006,
          M("GunSteelBright"), bevel=0.001)
    box("bayonet_fuller", 0.795, -0.052, 0.240, 0.003, 0.007,
        M("GunMetalMid"), bevel=0.0005)
    cyl_x("bayonet_handle", 0.925, 0.965, 0.011, M("GunMetalDark"),
          cz=-0.052, verts=12)
    cyl_x("clean_rod", 0.640, 0.950, 0.0032, M("GunMetalMid"), cz=-0.020,
          verts=8)
    for sy in (0.0225, -0.0225):  # BJ handguard grain grooves
        box("hg_groove", 0.740, 0.028, 0.210, 0.003, 0.002,
            M("GunBakelite"), cy=sy, bevel=0.0005)
        box("hg_groove2", 0.740, 0.006, 0.210, 0.003, 0.002,
            M("GunBakelite"), cy=sy, bevel=0.0005)
    box("bayonet_edge", 0.800, -0.058, 0.250, 0.002, 0.007,
        M("GunSteelBright"), bevel=0.0005)
    for i in range(3):  # BJ bayonet handle rings
        cyl_x("bayonet_ring", 0.932 + i * 0.011, 0.936 + i * 0.011,
              0.012, M("GunMetalMid"), cz=-0.052, verts=12)
    # trigger group inside stock wrist + flush fixed magazine
    trigger_group(0.400, 0.470, -0.050, -0.100)
    box("tg_rear", 0.402, -0.075, 0.007, 0.050, 0.010, M("GunMetalDark"),
        rot_y=-0.12)  # BB guard band, L nahi
    prism("mag", [(0.495, -0.040), (0.565, -0.040), (0.570, -0.082),
                  (0.500, -0.088)], 0.032, M("GunMetalDark"), group="mag")
    box("mag_floor", 0.533, -0.088, 0.078, 0.009, 0.036, M("GunMetalMid"),
        group="mag")
    for mz in (-0.058, -0.072):  # BJ mag ribs
        box("mag_rib", 0.533, mz, 0.072, 0.004, 0.034,
            M("GunMetalMid"), group="mag", bevel=0.0008)
    # sling swivels
    box("sling_rear", 0.120, -0.100, 0.026, 0.014, 0.008, M("GunMetalMid"),
        rot_y=0.3)
    box("sling_front", 0.800, -0.052, 0.026, 0.014, 0.008, M("GunMetalMid"),
        rot_y=0.3)
    # attachments: scope rail + scope, suppressor, ext curved mag, laser
    box("rail", 0.460, 0.062, 0.220, 0.010, 0.032, M("GunMetalMid"),
        group="attach_scope_4x")  # BB rail sirf scope ke saath
    scope(0.460, 0.064, 0.22, 0.019, "attach_scope_4x")
    suppressor(0.990, 0.170, 0.018)
    for obj, g in PARTS:  # bore line z=-0.006
        if g == "attach_suppressor":
            obj.location.z -= 0.006
    mag_curve("ext_mag", [(0.530, -0.045), (0.538, -0.110),
                          (0.562, -0.175)], 0.026, 0.030, M("GunMagSteel"),
              group="attach_ext_mag")
    laser(0.800, -0.012, 0.036)
    return "gun_kite_world.glb"

# ---- HORNET: P-UMP (UMP45 proportions, 0.69 m, stock extended) ----
# Child AB identity rebuild: was Vector-type (galat). Real UMP45 =
# boxy polymer receiver, skeleton folding stock, straight long mag,
# big trigger guard, front charging handle, rear drum + front ring
# sight, vented handguard, paddle mag release behind mag.
def build_hornet():
    clear(); setup_mats()
    # skeleton folding stock (extended): buttplate + twin struts
    prism("buttplate", [(0.006, 0.052), (0.030, 0.048), (0.034, -0.058),
                        (0.010, -0.072)], 0.042, M("GunPolymer"))
    box("buttpad", 0.004, -0.008, 0.010, 0.128, 0.046, M("GunRubber"))
    for sz in (0.038, -0.038):
        box("stock_strut", 0.095, sz, 0.145, 0.016, 0.030,
            M("GunPolymer"), rot_y=0.03 if sz > 0 else -0.03)
    box("stock_hinge", 0.175, 0.0, 0.035, 0.095, 0.050,
        M("GunPolymer"))
    cyl_y("hinge_pin", 0.175, 0.030, 0.009, 0.056, M("GunMetalMid"),
          verts=12)
    # boxy polymer receiver + top rail + rear drum sight
    box("receiver", 0.360, 0.018, 0.370, 0.092, 0.056, M("GunPolymer"))
    box("receiver_top", 0.360, 0.070, 0.350, 0.016, 0.044,
        M("GunPolymer"))
    box("rail", 0.400, 0.084, 0.260, 0.010, 0.032, M("GunMetalDark"))
    for i in range(12):
        box("rail_tooth", 0.285 + i * 0.021, 0.092, 0.010, 0.007,
            0.034, M("GunMetalDark"), bevel=0.0008)
    cyl_x("rear_drum", 0.225, 0.255, 0.020, M("GunMetalDark"),
          cz=0.082, verts=16)
    cyl_x("drum_hole", 0.222, 0.258, 0.006, M("GunRubber"), cz=0.082,
          verts=10)
    # ejection port + bolt + selector both sides
    box("eject_port", 0.430, 0.038, 0.070, 0.026, 0.004,
        M("GunRubber"), cy=-0.029)
    box("bolt_face", 0.432, 0.038, 0.045, 0.017, 0.003,
        M("GunMetalMid"), cy=-0.030)
    cyl_y("selector", 0.295, -0.012, 0.010, 0.062, M("GunMetalDark"),
          verts=12)
    box("selector_lever", 0.282, -0.012, 0.034, 0.010, 0.007,
        M("GunMetalDark"), cy=-0.033)
    box("selector_ambi", 0.306, -0.012, 0.026, 0.009, 0.007,
        M("GunMetalDark"), cy=0.033)
    # grip + BIG trigger guard loop (UMP tell)
    prism("grip", [(0.262, -0.028), (0.306, -0.030), (0.296, -0.142),
                   (0.256, -0.134)], 0.036, M("GunPolymer"))
    box("grip_cap", 0.276, -0.142, 0.044, 0.010, 0.038,
        M("GunRubber"), rot_y=-0.16)
    box("tg_front", 0.398, -0.062, 0.008, 0.070, 0.009,
        M("GunPolymer"), rot_y=0.16)
    box("tg_bot", 0.352, -0.096, 0.098, 0.008, 0.009, M("GunPolymer"))
    box("trigger", 0.338, -0.066, 0.009, 0.052, 0.008,
        M("GunMetalMid"), rot_y=0.38)
    # straight long .45 mag + paddle release behind it
    prism("mag", [(0.408, -0.040), (0.452, -0.040), (0.458, -0.215),
                  (0.414, -0.218)], 0.032, M("GunMagSteel"), group="mag")
    box("mag_base", 0.436, -0.222, 0.052, 0.014, 0.038,
        M("GunRubber"), group="mag")
    box("mag_paddle", 0.398, -0.070, 0.010, 0.045, 0.020,
        M("GunMetalDark"), rot_y=0.25)
    # vented handguard + bottom rail + front ring sight + charging knob
    prism("handguard", [(0.470, 0.052), (0.625, 0.048), (0.638, 0.010),
                        (0.625, -0.038), (0.475, -0.040)], 0.054,
          M("GunPolymer"))
    for sy in (0.028, -0.028):
        for i in range(4):
            box("hg_vent", 0.500 + i * 0.034, 0.018, 0.018, 0.010,
                0.004, M("GunRubber"), cy=sy, bevel=0.001)
            box("hg_vent2", 0.500 + i * 0.034, -0.012, 0.018, 0.010,
                0.004, M("GunRubber"), cy=sy, bevel=0.001)
    for i in range(6):
        box("bot_rail", 0.490 + i * 0.024, -0.046, 0.010, 0.010,
            0.032, M("GunMetalDark"), bevel=0.0008)
    cyl_y("charging_stem", 0.575, 0.040, 0.006, 0.035,
          M("GunMetalDark"), cy=0.040, verts=10)
    cyl_y("charging_knob", 0.575, 0.040, 0.013, 0.024,
          M("GunPolymer"), cy=0.062, verts=12)
    box("fs_base", 0.615, 0.072, 0.028, 0.040, 0.030,
        M("GunMetalDark"))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.017,
        minor_radius=0.0035, major_segments=18, minor_segments=8,
        location=(0.615, 0, 0.098), rotation=(0, math.radians(90), 0))
    finish(bpy.context.active_object, M("GunMetalDark"), "body", 0)
    cyl_z("fs_post", 0.615, 0.078, 0.100, 0.003, M("GunMetalMid"))
    # barrel + thread protector muzzle
    cyl_x("barrel", 0.625, 0.688, 0.011, M("GunMetalDark"), cz=0.012,
          verts=16)
    cyl_x("muzzle", 0.678, 0.695, 0.0145, M("GunMetalMid"), cz=0.012,
          verts=16)
    cyl_x("muzzle_bore", 0.693, 0.697, 0.006, M("GunRubber"), cz=0.012,
          verts=10)
    # attachments: red dot / suppressor / longer straight mag / laser
    red_dot(0.400, 0.089, scale=0.9)
    suppressor(0.680, 0.145, 0.017)
    for obj, g in PARTS:  # bore line z=0.012
        if g == "attach_suppressor":
            obj.location.z += 0.012
    prism("ext_mag", [(0.406, -0.040), (0.454, -0.040),
                      (0.462, -0.262), (0.414, -0.265)], 0.035,
          M("GunMagSteel"), group="attach_ext_mag")
    box("ext_mag_base", 0.438, -0.270, 0.056, 0.014, 0.040,
        M("GunRubber"), group="attach_ext_mag")
    laser(0.560, 0.005, -0.038)
    return "gun_hornet_world.glb"


# ---- SIDEARM: P-92 (Beretta 92 proportions, 0.217 m) ----
# Child AB identity rebuild: was generic polymer pistol. Real 92 =
# OPEN SLIDE with exposed barrel, skeleton hammer, slide-mounted
# safety/decocker levers, rounded trigger guard, checkered grip
# panels with screws, lanyard loop, alloy frame dustcover.
def build_pistol():
    clear(); setup_mats()
    # alloy frame + dustcover
    box("frame", 0.108, 0.004, 0.190, 0.030, 0.032, M("GunMetalDark"))
    box("dustcover", 0.170, -0.002, 0.085, 0.024, 0.030,
        M("GunMetalDark"))
    for i in range(3):  # rail grooves under dustcover (flush)
        box("rail_groove", 0.150 + i * 0.020, -0.013, 0.005, 0.004,
            0.032, M("GunRubber"), bevel=0.0005)
    # OPEN SLIDE: two side rails + front/rear bridges, barrel exposed
    for sy in (0.0145, -0.0145):
        box("slide_rail", 0.115, 0.033, 0.195, 0.026, 0.007,
            M("GunMetalDark"), cy=sy)
    box("slide_front", 0.198, 0.046, 0.032, 0.026, 0.036,
        M("GunMetalDark"))
    box("slide_rear", 0.032, 0.046, 0.040, 0.026, 0.036,
        M("GunMetalDark"))
    cyl_x("barrel", 0.055, 0.222, 0.0105, M("GunSteelBright"),
          cz=0.042, verts=16)
    cyl_x("barrel_muzzle", 0.210, 0.224, 0.0115, M("GunMetalMid"),
          cz=0.042, verts=16)
    cyl_x("muzzle_bore", 0.222, 0.226, 0.0045, M("GunRubber"),
          cz=0.042, verts=10)
    box("locking_block", 0.075, 0.028, 0.035, 0.016, 0.024,
        M("GunMetalMid"))
    # rear slide serrations + safety/decocker levers (92 tell)
    for i in range(5):
        box("serration", 0.038 + i * 0.010, 0.038, 0.004, 0.030,
            0.038, M("GunMetalMid"), bevel=0.0008)
    for sy in (0.021, -0.021):
        box("safety_lever", 0.045, 0.052, 0.032, 0.010, 0.006,
            M("GunMetalMid"), cy=sy, rot_y=-0.25)
        cyl_y("safety_pivot", 0.055, 0.052, 0.006, 0.006,
              M("GunMetalDark"), cy=sy, verts=10)
    # skeleton hammer + beavertail
    prism("hammer", [(0.008, 0.018), (0.028, 0.024), (0.026, 0.052),
                     (0.010, 0.058), (0.004, 0.040)], 0.012,
          M("GunMetalDark"))
    cyl_y("hammer_hole", 0.016, 0.042, 0.005, 0.014, M("GunRubber"),
          verts=10)
    box("beavertail", 0.022, 0.002, 0.034, 0.014, 0.030,
        M("GunMetalDark"), rot_y=0.2)
    # sights: rear notch block + integral front blade, white dots
    box("sight_rear", 0.028, 0.064, 0.020, 0.014, 0.030,
        M("GunMetalDark"))
    box("sight_front", 0.205, 0.064, 0.008, 0.014, 0.008,
        M("GunMetalDark"))
    # controls: slide stop, takedown lever, mag release
    box("slide_stop", 0.092, 0.012, 0.034, 0.009, 0.005,
        M("GunMetalMid"), cy=-0.018)
    box("takedown", 0.125, 0.000, 0.028, 0.010, 0.005,
        M("GunMetalMid"), cy=0.018)
    cyl_y("mag_release", 0.088, -0.014, 0.007, 0.038,
          M("GunMetalDark"), verts=12)
    # grip: alloy core + checkered panels + screws + lanyard loop
    prism("grip", [(0.042, -0.008), (0.098, -0.008), (0.080, -0.132),
                   (0.030, -0.124)], 0.032, M("GunMetalDark"))
    for sy in (0.0175, -0.0175):
        prism("grip_panel", [(0.048, -0.020), (0.092, -0.020),
                             (0.078, -0.118), (0.040, -0.112)], 0.004,
              M("GunPolymer"), cy=sy)
        cyl_y("panel_screw", 0.066, -0.045, 0.005, 0.004,
              M("GunSteelBright"), cy=sy * 1.12, verts=10)
        cyl_y("panel_screw2", 0.058, -0.100, 0.005, 0.004,
              M("GunSteelBright"), cy=sy * 1.12, verts=10)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.011,
        minor_radius=0.0028, major_segments=14, minor_segments=6,
        location=(0.038, 0, -0.140), rotation=(0, 0, 0))
    finish(bpy.context.active_object, M("GunMetalMid"), "body", 0)
    # rounded trigger guard + curved trigger
    box("tg_front", 0.152, -0.032, 0.009, 0.042, 0.010,
        M("GunMetalDark"), rot_y=0.30)
    box("tg_bot", 0.122, -0.052, 0.068, 0.008, 0.010,
        M("GunMetalDark"), rot_y=-0.08)
    box("trigger", 0.112, -0.032, 0.008, 0.040, 0.007,
        M("GunMetalMid"), rot_y=0.42)
    box("mag_base", 0.054, -0.136, 0.056, 0.014, 0.036,
        M("GunRubber"), group="mag")
    red_dot(0.090, 0.058, scale=0.62)
    suppressor(0.212, 0.128, 0.015)
    for obj, g in PARTS:  # bore line z=0.042
        if g == "attach_suppressor":
            obj.location.z += 0.042
    box("ext_mag", 0.054, -0.163, 0.050, 0.068, 0.034,
        M("GunMagSteel"), group="attach_ext_mag")
    box("ext_mag_base", 0.054, -0.200, 0.056, 0.012, 0.038,
        M("GunRubber"), group="attach_ext_mag")
    laser(0.165, -0.020, 0.0)
    return "gun_pistol_world.glb"


# ---- PUMP: P-1897 (Winchester 1897 proportions, 1.04 m) ----
# Child X identity rebuild: EXPOSED HAMMER + corncob forend + walnut
# semi-pistol wrist stock (NO separate pistol grip), open-top
# receiver, takedown collar, brass bead. Length/AABB/grip+fore
# fracs unchanged (grip x~0.36 wrist, fore x~0.71 corncob).
def build_pump():
    clear(); setup_mats()
    # walnut stock: comb, wrist swell, belly (one piece to receiver)
    prism("stock", [(0.008, 0.028), (0.090, 0.032), (0.180, 0.031),
                    (0.260, 0.022), (0.320, 0.008), (0.345, -0.014),
                    (0.330, -0.048), (0.300, -0.070), (0.250, -0.072),
                    (0.170, -0.068), (0.090, -0.065), (0.008, -0.060)],
          0.046, M("GunWood"), bevel=0.006)  # BB gol comb/wrist
    for sy in (0.0235, -0.0235):  # wrist checkering
        for i in range(4):
            box("wrist_check", 0.272 + i * 0.013, -0.038, 0.004, 0.034,
                0.002, M("GunBakelite"), cy=sy, rot_y=0.35, bevel=0.0005)
    box("buttplate", 0.004, -0.018, 0.009, 0.102, 0.048, M("GunMetalDark"),
        rot_y=0.06)
    # receiver: slimmer, open top with bolt slide + EXPOSED HAMMER
    box("receiver", 0.440, 0.010, 0.230, 0.056, 0.048, M("GunMetalDark"))
    cyl_x("receiver_top", 0.335, 0.550, 0.022, M("GunMetalDark"),
          cz=0.036, verts=18)  # BB gol top
    for px in (0.365, 0.520):
        cyl_y("recv_pin", px, -0.002, 0.004, 0.052, M("GunMetalMid"), verts=10)
    box("load_port", 0.460, -0.020, 0.070, 0.006, 0.030, M("GunRubber"))
    box("bolt_slide", 0.400, 0.040, 0.090, 0.016, 0.030, M("GunSteelBright"))
    prism("hammer", [(0.318, 0.020), (0.348, 0.024), (0.344, 0.052),
                     (0.322, 0.068), (0.306, 0.060), (0.312, 0.036)],
          0.016, M("GunMetalDark"))
    box("hammer_spur", 0.314, 0.066, 0.026, 0.010, 0.020, M("GunMetalMid"),
        rot_y=0.5)
    for i in range(3):  # spur checkering
        box("spur_rib", 0.306 + i * 0.008, 0.068 - i * 0.003, 0.003,
            0.008, 0.021, M("GunRubber"), rot_y=0.5, bevel=0.0005)
    cyl_y("hammer_pin", 0.332, 0.026, 0.007, 0.054, M("GunMetalMid"),
          verts=12)
    box("eject_port", 0.475, 0.028, 0.080, 0.026, 0.004, M("GunRubber"),
        cy=-0.026)  # BR asal visible -Y (BN tak far side tha)
    box("eject_bolt", 0.468, 0.028, 0.052, 0.016, 0.004,
        M("GunSteelBright"), cy=-0.0265)
    box("eject_frame_t", 0.475, 0.043, 0.086, 0.004, 0.003,
        M("GunSteelBright"), cy=-0.026, bevel=0.0008)
    box("eject_frame_b", 0.475, 0.013, 0.086, 0.004, 0.003,
        M("GunSteelBright"), cy=-0.026, bevel=0.0008)
    cyl_y("eject_shell", 0.500, 0.028, 0.007, 0.005,
          M("GunBrass"), cy=-0.027, verts=14)  # port mein shell rim
    for sy in (0.0245, -0.0245):
        # BJ stamped receiver panel + stock grooves/cheek
        box("recv_recess", 0.410, 0.002, 0.130, 0.038, 0.002,
            M("GunDetailDark"), cy=sy, bevel=0.001)
        box("recv_frame_b", 0.410, -0.019, 0.140, 0.004, 0.003,
            M("GunMetalMid"), cy=sy, bevel=0.0008)
        box("stock_groove", 0.268, -0.010, 0.085, 0.003, 0.002,
            M("GunBakelite"), cy=sy * 0.96, rot_y=0.02, bevel=0.0005)  # BR cheek se bahar
        box("stock_groove2", 0.262, -0.050, 0.080, 0.003, 0.002,
            M("GunBakelite"), cy=sy * 0.96, bevel=0.0005)
        prism("cheek", [(0.038, -0.014), (0.078, -0.004), (0.135, -0.002),
                        (0.190, -0.010), (0.216, -0.026), (0.212, -0.044),
                        (0.178, -0.056), (0.118, -0.058), (0.068, -0.048),
                        (0.040, -0.030)],
              0.0016, M("GunWood"), cy=sy * 0.97, bevel=0.0022)  # BR
        prism("cheek2", [(0.082, -0.016), (0.128, -0.012), (0.168, -0.020),
                         (0.180, -0.036), (0.148, -0.046), (0.104, -0.042),
                         (0.080, -0.028)],
              0.0016, M("GunWood"), cy=sy * 1.01, bevel=0.0022)
    trigger_group(0.355, 0.425, -0.020, -0.068)
    box("tg_rear", 0.357, -0.044, 0.007, 0.048, 0.010, M("GunMetalDark"),
        rot_y=-0.12)
    # barrel + magazine tube + takedown collar
    cyl_x("barrel", 0.545, 0.760, 0.0145, M("GunMetalDark"), cz=0.034, verts=24)
    cyl_x("barrel2", 0.755, 1.020, 0.0125, M("GunMetalDark"), cz=0.034,
          verts=24)  # BB blued taper, silver nahi
    cyl_x("tube", 0.545, 0.965, 0.0115, M("GunMetalDark"), cz=-0.006, verts=20)
    cyl_x("takedown_collar", 0.545, 0.575, 0.020, M("GunMetalDark"),
          cz=0.014, verts=18)
    cyl_x("tube_cap", 0.945, 0.968, 0.014, M("GunMetalMid"), cz=-0.006,
          verts=16)
    # CORNCOB forend: walnut sleeve, many thin ribs around tube
    prism("pump", [(0.618, 0.012), (0.700, 0.016), (0.800, 0.014),
                   (0.826, -0.002), (0.818, -0.028), (0.760, -0.038),
                   (0.660, -0.038), (0.620, -0.026), (0.612, -0.006)],
          0.052, M("GunWood"), bevel=0.006)  # BB gol corncob
    for i in range(11):
        box("corncob_rib", 0.635 + i * 0.017, -0.011, 0.009, 0.052,
            0.056, M("GunWood"), bevel=0.0035)
        if i < 10:
            box("corncob_groove", 0.6435 + i * 0.017, -0.011, 0.003, 0.050,
                0.053, M("GunBakelite"), bevel=0.001)
    for sy in (0.018, -0.018):  # action bars receiver -> forend
        box("action_bar", 0.575, 0.002, 0.090, 0.007, 0.004,
            M("GunSteelBright"), cy=sy)
    for rx in (0.600, 0.880):  # BJ mag-tube bands
        cyl_x("tube_band", rx, rx + 0.012, 0.0135, M("GunMetalMid"),
              cz=-0.006, verts=16)
    cyl_x("muzzle_ring", 0.985, 0.997, 0.0145, M("GunMetalMid"),
          cz=0.034, verts=20)
    box("carrier", 0.460, -0.026, 0.090, 0.008, 0.028,
        M("GunMetalMid"))  # BJ shell carrier under receiver
    cyl_z("bead", 0.995, 0.048, 0.058, 0.0035, M("GunBrass"))
    cyl_x("muzzle_bore", 1.018, 1.022, 0.008, M("GunRubber"), cz=0.034,
          verts=14)
    cyl_x("choke", 1.000, 1.055, 0.0165, M("GunMetalDark"), cz=0.034,
          group="attach_choke", verts=24)
    for i in range(4):  # shell loops: red hull + brass head
        sx = 0.085 + i * 0.045
        cyl_z("shell_body", sx, -0.058, -0.018, 0.0105, M("GunShellRed"),
              group="attach_bullet_loops", cy=-0.032, verts=12)  # BR visible -Y
        cyl_z("shell_brass", sx, -0.018, -0.006, 0.011, M("GunBrass"),
              group="attach_bullet_loops", cy=-0.032, verts=12)
        box("loop_strap", sx, -0.036, 0.026, 0.014, 0.006, M("GunRubber"),
            group="attach_bullet_loops", cy=-0.040, bevel=0.001)
    return "gun_pump_world.glb"

# ---- CROSSBOW: P-Crossbow compound (0.88 m) ----
# Child AF remaining-detail pass: split limbs + eccentric cams with
# spokes, string + cables, rail groove + bolt retainer, riser, slim
# quiver with bolts, carbon bolt + broadhead. AABB/grip/fore fracs
# unchanged (grip .32, fore .58, cams +-0.36, tip .88).
def _tube(name, p0, p1, r, material, group="body"):
    import mathutils
    d = mathutils.Vector(p1) - mathutils.Vector(p0)
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=r,
        depth=d.length, location=(mathutils.Vector(p0) + d / 2))
    o = bpy.context.active_object
    o.name = name
    o.rotation_mode = 'QUATERNION'
    o.rotation_quaternion = mathutils.Vector((0, 0, 1)).rotation_difference(
        d.normalized())
    return finish(o, material, group, 0)

def build_crossbow():
    clear(); setup_mats()
    limb_tex = make_tex("tex_limb", (0.055, 0.058, 0.062), 0.42)
    mat("GunLimb", None, 0.7, 0.1, limb_tex)
    stock_prism(0.0, 0.30, 0.028, -0.068, 0.044, M("GunPolymer"))
    box("cheek", 0.14, 0.040, 0.16, 0.020, 0.048, M("GunRubber"))
    box("buttpad", 0.004, -0.020, 0.014, 0.100, 0.047, M("GunRubber"))
    # rail body + groove + bolt retainer finger
    box("rail_body", 0.48, 0.016, 0.52, 0.042, 0.040, M("GunMetalDark"))
    box("rail_groove", 0.52, 0.039, 0.46, 0.006, 0.010, M("GunRubber"))
    box("retainer", 0.60, 0.046, 0.055, 0.006, 0.012, M("GunMetalMid"),
        rot_y=-0.12)
    box("safety", 0.345, 0.030, 0.024, 0.012, 0.010, M("GunMetalMid"),
        cy=-0.022)
    grip_prism(0.32, -0.025)
    trigger_group(0.36, 0.42, -0.028, -0.065)
    # angled fore grip (fore_frac point) with finger scallops
    prism("fore", [(0.545, -0.008), (0.625, -0.008), (0.605, -0.098),
                   (0.540, -0.092)], 0.036, M("GunPolymer"))
    for i in range(3):
        box("fore_scallop", 0.552 + i * 0.004, -0.045 - i * 0.020,
            0.006, 0.009, 0.038, M("GunRubber"), bevel=0.001)
    # riser block the limbs bolt into
    box("riser", 0.755, 0.022, 0.075, 0.062, 0.150, M("GunMetalDark"))
    box("riser_cut", 0.755, 0.022, 0.050, 0.034, 0.154, M("GunRubber"))
    for side in (-1, 1):
        # split limbs: two tapered arms swept back to the cam
        for dz in (0.018, -0.014):
            prism("limb", [(0.775, 0.030 + dz), (0.800, 0.038 + dz),
                           (0.700, 0.052 + dz), (0.672, 0.040 + dz)],
                  0.255, M("GunLimb"), cy=side * 0.185)
        cyl_z("limb_bolt", 0.765, -0.002, 0.058, 0.009,
              M("GunMetalMid"), cy=side * 0.085, verts=12)
        # eccentric cam: disc + hub + spoke insets + axle
        cyl_z("cam", 0.682, 0.016, 0.052, 0.034, M("GunMetalMid"),
              cy=side * 0.330, verts=24)
        cyl_z("cam_hub", 0.682, 0.012, 0.056, 0.012, M("GunMetalDark"),
              cy=side * 0.330, verts=14)
        for ang in (0.5, 2.6, 4.7):
            cyl_z("cam_spoke", 0.682 + 0.020 * math.cos(ang),
                  0.014, 0.054, 0.0075, M("GunRubber"),
                  cy=side * 0.330 + 0.020 * math.sin(ang) * side,
                  verts=10)
        # string silencers on the string, limb dampener disc
        cyl_z("dampener", 0.720, 0.030, 0.046, 0.013, M("GunRubber"),
              cy=side * 0.255, verts=12)
    # string (cam to cam) + serving centre + cables to opposite riser
    _tube("string", (0.682, -0.330, 0.038), (0.682, 0.330, 0.038),
          0.0032, M("GunRubber"))
    box("serving", 0.682, 0.038, 0.012, 0.011, 0.16, M("GunMetalMid"))
    for side in (-1, 1):
        _tube("cable", (0.682, side * 0.322, 0.024),
              (0.745, -side * 0.060, 0.010), 0.0024, M("GunRubber"))
        _tube("cable2", (0.682, side * 0.322, 0.050),
              (0.700, side * 0.120, 0.052), 0.0024, M("GunRubber"))
        cyl_y("silencer", 0.682, 0.038, 0.009, 0.030, M("GunRubber"),
              cy=side * 0.24, verts=10)
    # carbon bolt on the rail + broadhead + 3 fletching vanes
    cyl_x("bolt", 0.45, 0.845, 0.0038, M("GunMetalDark"), cz=0.045,
          verts=10)
    prism("bolt_tip", [(0.845, 0.037), (0.885, 0.045), (0.845, 0.053)],
          0.003, M("GunSteelBright"))
    prism("bolt_tip2", [(0.845, 0.045), (0.885, 0.045), (0.845, 0.045)],
          0.016, M("GunSteelBright"), bevel=0.0005)
    for ang in (0.0, 2.094, 4.189):
        box("vane", 0.475, 0.045 + math.sin(ang) * 0.007, 0.045,
            0.011, 0.002, M("GunShellRed"), cy=math.cos(ang) * 0.007,
            bevel=0.0003)
    # slim quiver under rail with 3 spare bolts (tips down-forward)
    box("quiver", 0.30, -0.088, 0.24, 0.042, 0.052, M("GunPolymer"),
        group="attach_quiver")
    for i, dy in enumerate((-0.016, 0.0, 0.016)):
        cyl_x("quiver_bolt", 0.20, 0.40, 0.0032, M("GunMetalDark"),
              cz=-0.088, cy=dy, group="attach_quiver", verts=8)
        box("quiver_vane", 0.215, -0.088, 0.040, 0.016, 0.002,
            M("GunShellRed"), group="attach_quiver", cy=dy,
            bevel=0.0003)
    for i in range(6):
        box("rail_slot", 0.34 + i * 0.06, 0.041, 0.014, 0.006, 0.032,
            M("GunMetalMid"))
    # folding stirrup at the riser
    for sy in (0.045, -0.045):
        cyl_x("stirrup_arm", 0.735, 0.805, 0.0055, M("GunMetalDark"),
              cz=-0.038, cy=sy, verts=10)
    cyl_y("stirrup_bar", 0.805, -0.038, 0.0055, 0.100,
          M("GunMetalDark"), verts=10)
    scope(0.42, 0.042, 0.20, 0.018, "attach_scope_4x")
    return "gun_crossbow_world.glb"


# ---- PAN melee (cast iron skillet: sloped wall, riveted handle) ----
# Child AB detail/texture: cast-iron tex, seasoned inner floor, rim
# lip, helper handle opposite, 2 rivets, hanging hole.
def build_pan():
    clear(); setup_mats()
    cast_tex = make_tex("tex_castiron", (0.055, 0.055, 0.06), 0.45)
    mat("GunCastIron", None, 0.92, 0.35, cast_tex)
    mat("GunSeasoned", (0.09, 0.085, 0.08), 0.55, 0.2)
    bpy.ops.mesh.primitive_cone_add(vertices=40, radius1=0.118,
        radius2=0.148, depth=0.045, location=(0.34, 0, 0.008))
    finish(bpy.context.active_object, M("GunCastIron"), "body", 0)
    cyl_z("pan_floor", 0.34, 0.026, 0.032, 0.132, M("GunSeasoned"),
          verts=40)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.146,
        minor_radius=0.006, major_segments=40, minor_segments=8,
        location=(0.34, 0, 0.032))
    finish(bpy.context.active_object, M("GunCastIron"), "body", 0)
    cyl_z("pan_base_ring", 0.34, -0.016, -0.010, 0.105,
          M("GunCastIron"), verts=36)
    prism("handle", [(0.005, 0.018), (0.215, 0.024), (0.225, 0.002),
                     (0.020, -0.006)], 0.036, M("GunCastIron"))
    box("handle_rib", 0.115, 0.016, 0.170, 0.008, 0.014,
        M("GunCastIron"))
    cyl_z("hang_hole", 0.028, -0.008, 0.022, 0.010, M("GunRubber"),
          verts=14)
    for rx in (0.185, 0.210):  # handle rivets into wall
        cyl_z("rivet", rx, 0.020, 0.028, 0.007, M("GunSteelBright"),
              verts=12)
    prism("helper", [(0.478, 0.020), (0.512, 0.016), (0.512, 0.000),
                     (0.480, -0.002)], 0.030, M("GunCastIron"))
    cyl_z("helper_hole", 0.500, -0.004, 0.020, 0.007, M("GunRubber"),
          verts=12)
    return "gun_pan_world.glb"

# ---- MACHETE melee (clip point, fuller, wood scales + rivets) ----
def build_machete():
    clear(); setup_mats()
    steel_tex = make_tex("tex_blade", (0.34, 0.36, 0.39), 0.30)
    mat("GunBladeSteel", None, 0.34, 0.9, steel_tex)
    prism("blade", [(0.145, -0.030), (0.500, -0.024), (0.595, 0.010),
                    (0.560, 0.040), (0.430, 0.048), (0.150, 0.040)],
          0.006, M("GunBladeSteel"))
    prism("edge", [(0.155, -0.036), (0.500, -0.030), (0.595, 0.008),
                   (0.500, -0.018), (0.155, -0.024)], 0.004,
          M("GunSteelBright"))
    for sy in (0.0035, -0.0035):  # fuller groove both faces
        box("fuller", 0.320, 0.012, 0.300, 0.009, 0.002,
            M("GunMetalMid"), cy=sy, rot_y=0.02, bevel=0.0008)
    box("guard", 0.138, 0.004, 0.016, 0.090, 0.022, M("GunMetalDark"))
    for sy in (0.016, -0.016):  # wood scales
        prism("scale", [(0.012, 0.024), (0.128, 0.026), (0.130, -0.018),
                        (0.014, -0.020)], 0.006, M("GunWood"), cy=sy)
    box("tang", 0.070, 0.004, 0.130, 0.034, 0.026, M("GunMetalDark"))
    for rx in (0.035, 0.070, 0.105):
        cyl_y("rivet", rx, 0.004, 0.006, 0.042, M("GunBrass"), verts=12)
    cyl_y("lanyard_hole", 0.018, 0.004, 0.005, 0.044, M("GunRubber"),
          verts=10)
    box("pommel", 0.006, 0.004, 0.014, 0.048, 0.034, M("GunMetalDark"))
    return "gun_machete_world.glb"


# ---- CROWBAR melee (0.60 m, worn red hex bar + claw fork) ----
def build_crowbar():
    clear(); setup_mats()
    red_tex = make_tex("tex_crowbar_red", (0.40, 0.055, 0.04), 0.5)
    mat("GunCrowbarRed", None, 0.48, 0.55, red_tex)
    cyl_x("shaft", 0.05, 0.50, 0.0135, M("GunCrowbarRed"), verts=6)
    cyl_x("grip", 0.015, 0.155, 0.0165, M("GunRubber"), verts=14)
    for i in range(4):
        cyl_x("grip_rib", 0.035 + i*0.032, 0.043 + i*0.032, 0.0175,
              M("GunMetalDark"), verts=14)
    for i in range(5):  # paint chips: bare steel flecks on shaft
        cyl_x("chip", 0.200 + i*0.055, 0.208 + i*0.055, 0.0140,
              M("GunSteelBright"), verts=6)
    prism("chisel", [(-0.035, -0.004), (0.02, -0.013), (0.02, 0.013),
                     (-0.035, 0.004)], 0.020, M("GunSteelBright"))
    box("claw1", 0.515, -0.012, 0.055, 0.024, 0.024, M("GunCrowbarRed"), rot_y=0.45)
    box("claw2", 0.548, -0.045, 0.055, 0.022, 0.026, M("GunCrowbarRed"), rot_y=0.95)
    for side in (-1, 1):
        box("fork", 0.562, -0.082, 0.050, 0.016, 0.010, M("GunSteelBright"),
            cy=side*0.011, rot_y=1.35)
    return "gun_crowbar_world.glb"

# ---- SICKLE melee (serrated inner edge + wood handle) ----
def build_sickle():
    clear(); setup_mats()
    steel_tex = make_tex("tex_blade", (0.36, 0.38, 0.41), 0.28)
    mat("GunBladeSteel", None, 0.36, 0.9, steel_tex)
    cyl_x("handle", 0.0, 0.155, 0.016, M("GunWood"), verts=14)
    for i in range(4):  # turned handle grooves
        cyl_x("handle_groove", 0.025 + i*0.032, 0.030 + i*0.032,
              0.0168, M("GunWalnut") if "GunWalnut" in MATS else M("GunWood"),
              verts=14)
    cyl_x("pommel", -0.008, 0.008, 0.019, M("GunMetalDark"), verts=14)
    cyl_x("ferrule", 0.145, 0.175, 0.018, M("GunBrass"), verts=14)
    cx, cz = 0.32, 0.10
    def arc(r, a0, a1, n=14):
        return [(cx + r*math.cos(math.radians(a0 + (a1-a0)*i/n)),
                 cz + r*math.sin(math.radians(a0 + (a1-a0)*i/n)))
                for i in range(n+1)]
    outer = arc(0.212, 218, 18)
    inner = arc(0.164, 18, 218)
    prism("blade", outer + inner, 0.005, M("GunBladeSteel"), bevel=0.001)
    edge = arc(0.176, 30, 205) + arc(0.164, 205, 30)
    prism("edge", edge, 0.0035, M("GunSteelBright"), bevel=0.0008)
    for i in range(16):  # serration teeth along inner edge
        a = math.radians(35 + i * 10.5)
        tx, tz = cx + 0.162*math.cos(a), cz + 0.162*math.sin(a)
        box("tooth", tx, tz, 0.009, 0.009, 0.004, M("GunSteelBright"),
            rot_y=-a, bevel=0.0005)
    box("tang", 0.175, -0.012, 0.045, 0.034, 0.010, M("GunMetalDark"), rot_y=-0.35)
    return "gun_sickle_world.glb"


# ---- grenades: frag / smoke / stun / molotov ----
def build_grenade(kind):
    clear(); setup_mats()
    if kind == "molotov":
        cyl_z("bottle", 0.0, -0.09, 0.05, 0.037, M("GunWood"), verts=20)
        cyl_z("neck", 0.0, 0.05, 0.11, 0.016, M("GunWood"), verts=16)
        box("rag", 0.0, 0.125, 0.045, 0.05, 0.02, M("GunRubber"), rot_y=0.4)
        return "grenade_molotov.glb"
    cyl_z("body", 0.0, -0.055, 0.045, 0.034, M("GunMetalDark"), verts=24)
    cyl_z("cap", 0.0, 0.045, 0.075, 0.020, M("GunMetalMid"), verts=18)
    box("lever", 0.028, 0.01, 0.010, 0.11, 0.014, M("GunMetalMid"), rot_y=0.12)
    cyl_y("pin", 0.0, 0.07, 0.014, 0.006, M("GunMetalMid"), cy=0.028, verts=18)
    if kind == "frag":
        for i in range(4):
            cyl_z("rib", 0.0, -0.045 + i*0.028, -0.038 + i*0.028, 0.037, M("GunMetalMid"), verts=24)
    elif kind == "smoke":
        cyl_z("band", 0.0, -0.01, 0.02, 0.036, M("GunPolymerGrey"), verts=24)
    elif kind == "stun":
        for i in range(3):
            cyl_z("hole_row", 0.0, -0.04 + i*0.035, -0.032 + i*0.035, 0.036, M("GunRubber"), verts=24)
    return "grenade_%s.glb" % kind

BUILDERS = {"ridge": build_ridge, "kite": build_kite, "hornet": build_hornet,
            "pistol": build_pistol, "pump": build_pump,
            "crossbow": build_crossbow, "pan": build_pan,
            "machete": build_machete, "crowbar": build_crowbar,
            "sickle": build_sickle,
            "frag": lambda: build_grenade("frag"),
            "smoke": lambda: build_grenade("smoke"),
            "stun": lambda: build_grenade("stun"),
            "molotov": lambda: build_grenade("molotov")}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
