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
    # CI attachment detail: objective bell loft, lens depth, knurled
    # turrets, ring mounts with torx, mag ring — extents exact
    # (length, objective r*1.45, turret top rail_z+0.082, wind 0.062).
    cz = rail_z + 0.045
    cyl_x_open("scope_tube", cx - length/2, cx + length/2, r, M("GunMetalDark"), group, cz=cz, verts=24)  # FR inner-ring seg24 funding -8
    loft_x("scope_obj", [(cx + length/2 - 0.055, cz, r * 0.99, r * 0.99),  # DW bell rear kinara tube andar tuck, scallop/hollow khatam
                         (cx + length/2 - 0.028, cz, r * 1.32, r * 1.32),
                         (cx + length/2 - 0.006, cz, r * 1.45, r * 1.45)],
           M("GunMetalDark"), group, seg=28, exp=0.98, caps="none")  # DS bell caps chhupay, sleeve funding
    cyl_x_open("scope_obj_ring", cx + length/2 - 0.008, cx + length/2, r * 1.45, M("GunBandTex"), group, cz=cz, verts=28)  # ED obj ring matte grey rim khatam
    cyl_x_open("scope_obj_sleeve", cx + length/2 - 0.008, cx + length/2, r * 1.40, M("GunDetailDark"), group, cz=cz, verts=20)  # FR inner-ring seg24 funding -16, tunnel dark
    cyl_x_cap1("scope_lens_recess", cx + length/2 - 0.006, cx + length/2 - 0.002, r * 1.28, M("GunDetailDark"), group, cz=cz, verts=28, cap_at="x2")  # DS sirf visible cap
    # DB objective convex lens, seg18 loft -4 tris, extent exact
    loft_x("scope_lens", [(cx + length/2 - 0.004, cz, r * 1.12, r * 1.12),
                          (cx + length/2 - 0.0022, cz, r * 1.15, r * 1.15),
                          (cx + length/2 - 0.001, cz, r * 0.89, r * 0.89)],
           M("GunLensDark"), group, seg=20, exp=0.98)  # DN lens seg
    lens_glint(cx + length/2 - 0.001, cz, r * 1.15, group)  # DD
    # CW eyecup chhota (0.045->0.038) compact scope jaisa, taake
    # mag ring peechay jaye aur decal zone barhay (crossbow chhota tha)
    # DY eyecup open (cap/rear-lens z-fight speckle khatam), rear
    # lens recessed; cap bachat se verts wapas, net 0 (attach jaisa)
    cyl_x_open("scope_eye", cx - length/2, cx - length/2 + 0.038, r*1.25, M("GunEyecup"), group, cz=cz, verts=24)
    for i in range(3):  # eyecup ribs
        xx = cx - length/2 + 0.007 + i * 0.010
        cyl_x("scope_eye_rib", xx, xx + 0.004, r * 1.30, M("GunBandMatte"), group, cz=cz, verts=18)  # EF rib flat grey khatam + dome funding
    scope_rear_lens(cx - length/2 + 0.004, cx - length/2 + 0.007, r * 0.95, group, cz=cz)  # EB convex + inner ring
    # magnification ring (knurled) peechay tube par, eyecup se chipka
    knurl_ring_x(cx - length/2 + 0.043, r * 1.12, group, cz=cz, n=18, w=0.010, verts=24)  # DY mag base verts wapas
    # elevation turret: knurl daant + cap + index tick
    cyl_z_open("scope_turret", cx, rail_z + 0.060, rail_z + 0.082, 0.013, M("GunMetalMid"), group, verts=20)  # DW knurl dhaka funding
    for i in range(16):
        a = i * math.pi / 8
        box("scope_turret_knurl", cx + math.cos(a) * 0.0135, rail_z + 0.072,
            0.0028, 0.016, 0.0028, M("GunMetalDark"), group,
            cy=math.sin(a) * 0.0135, bevel=0)
    cyl_z_cap1("scope_turret_cap", cx, rail_z + 0.079, rail_z + 0.0818, 0.010, M("GunMetalKnob"), group, verts=20)  # DY verts wapas  # DW neechay cap chhupa funding
    turret_tick(cx, rail_z + 0.082, group)  # ED coplanar z-fight khatam
    # windage turret dono taraf knurled caps
    cyl_y_open("scope_wind", cx, cz, 0.012, 0.062, M("GunMetalMid"), group, verts=11)  # DY verts wapas  # DW cap peechay funding
    for sy in (0.028, -0.028):
        knob_y("scope_wind_cap", cx, cz, 0.0135, 0.006, M("GunMetalKnob"), group, cy=sy)  # DS knurl flat disc khatam
    # parallax knob far side aagay
    knob_y("scope_parallax", cx, cz, 0.012, 0.012, M("GunMetalKnob"), group, cy=0.025)  # DS far-side only knurl layered
    # ring mounts: base + band + torx screws dono taraf
    dx_rear = -0.085 if length < 0.25 else -0.07  # CW chhoti scope mount mag ring se peechay
    # DW front ring band bell slope par tha (scallop jagged kinara):
    # band seedhi tube par, bell shuru se 2mm peechay khatam
    dx_front = min(0.07, length / 2 - 0.066)
    for dx in (dx_rear, dx_front):
        box("scope_ring", cx + dx, rail_z + 0.018, 0.018, 0.038, 0.036, M("GunMetalDark"), group)
        cyl_x("scope_ring_band", cx + dx - 0.009, cx + dx + 0.009, r * 1.14, M("GunBandTex"), group, cz=cz, verts=24)  # ED band matte silver arc khatam
        box("scope_ring_base", cx + dx, rail_z + 0.003, 0.026, 0.007, 0.042, M("GunMetalMid"), group)
        for sy in (0.019, -0.019):
            screw_torx(cx + dx, rail_z + 0.016, sy, 0.0032, group)
    # CV/CW decal clear zone: mag ring right kinara se windage cap
    # tak, right-aligned; CW crossbow sx 0.0255->0.0355, kite cap 0.042
    _dl = cx - length / 2 + 0.0495
    _dr = cx - 0.015
    _dsx = min(0.042, _dr - _dl)
    decal("made", _dr - _dsx / 2, cz, _dsx, min(0.010, _dsx * 0.30),
          -(r + 0.0012), group, atlas="cb")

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
    stock_tex = make_tex("tex_stockgrey", (0.085, 0.088, 0.092), 0.38,
                         rough_base=0.85)
    mat("GunStockGrey", None, 0.85, 0.0, stock_tex)
    # HS-style stock: high comb, palm swell wrist, beavertail forend
    # CB loft stock: gol cross-section, cheek swell hw bump se (prism
    # slab + panel edge khatam, BW ridge gap #1)
    loft_x("stock", [(0.002, -0.015, 0.053, 0.0235),
                     (0.100, -0.017, 0.055, 0.0245),
                     (0.200, -0.014, 0.050, 0.024),
                     (0.280, -0.010, 0.042, 0.022),
                     (0.340, -0.008, 0.034, 0.021),
                     (0.362, -0.006, 0.020, 0.019)], M("GunStockGrey"))
    box("buttpad", 0.004, -0.015, 0.016, 0.112, 0.050, M("GunRubber"),
        bevel=0.004)
    box("butt_spacer", 0.016, -0.015, 0.008, 0.104, 0.048,
        M("GunPolymer"))
    loft_x("cheek", [(0.035, 0.046, 0.010, 0.023),
                     (0.135, 0.048, 0.011, 0.026),
                     (0.235, 0.046, 0.010, 0.023)], M("GunStockGrey"))
    for sy in (0.0235, -0.0235):  # stipple grip panels on wrist, recess
        recess_panel(0.290, -0.028, 0.070, 0.032, sy,
                     inner=M("GunPolymer"), frame=M("GunStockGrey"))
    # stock belly under the action (floorplate sits in it, no gap)
    prism("belly", [(0.33, -0.006), (0.54, -0.006), (0.54, -0.050),
                    (0.36, -0.055)], 0.044, M("GunStockGrey"))
    loft_x("forend", [(0.500, -0.031, 0.023, 0.024),
                      (0.650, -0.030, 0.026, 0.026),
                      (0.800, -0.028, 0.024, 0.024),
                      (0.845, -0.030, 0.013, 0.017)], M("GunStockGrey"))
    for sy in (0.0255, -0.0255):  # forend side panels, recess frame
        recess_panel(0.66, -0.028, 0.24, 0.030, sy,
                     inner=M("GunPolymer"), frame=M("GunStockGrey"))
    # folded bipod: mount block + legs tucked along forend underside
    box("bipod_mount", 0.76, -0.062, 0.055, 0.022, 0.040,
        M("GunMetalDark"))
    for sy in (0.021, -0.021):
        cyl_x("bipod_leg", 0.58, 0.765, 0.006, M("GunMetalMid"),
              cz=-0.066, cy=sy, verts=12)  # HM bolt loft funding
        cyl_x("bipod_foot", 0.565, 0.585, 0.009, M("GunRubber"),
              cz=-0.066, cy=sy, verts=14)
        # CB leg joints + tension rings + foot pad ribs
        cyl_x("bipod_joint", 0.735, 0.752, 0.0085, M("GunMetalDark"),
              cz=-0.066, cy=sy, verts=14)
        for bx in (0.620, 0.690):
            cyl_x("bipod_ring", bx, bx + 0.007, 0.0075,
                  M("GunMetalDark"), cz=-0.066, cy=sy, verts=14)
    # round-top long action
    cyl_x("receiver", 0.315, 0.565, 0.027, M("GunMetalDark"),
          cz=0.020, verts=20)  # HR bolt groove funding -8
    box("receiver_flat", 0.44, 0.002, 0.25, 0.030, 0.046,
        M("GunMetalDark"), bevel=0.004)
    # CB receiver recess dono taraf + eject port VISIBLE -Y par frame
    # ke saath (pehle far side tha, armory mein port nazar nahi aata tha)
    for sy in (0.0235, -0.0235):
        recess_panel(0.440, 0.002, 0.200, 0.020, sy)
    recess_panel(0.455, 0.028, 0.090, 0.026, -0.0245, open_port=True)  # GW
    # HM back plate bahar (outer 26.3): pehle outer 24.2 receiver
    # cylinder (bolt z par satah 25.8) ke peechay chhupa tha, bolt ke
    # gird cavity floor nazar nahi aata tha. Tris/AABB wahi.
    eject_open(0.455, 0.028, 0.082, 0.023, -0.0255, back_off=0.0015)  # HU floor outer 26.3->25.5 lip se gehra, bolt proud wahi AABB exact
    # GM eject silver plate (midgrey .412): bolt body patla, andar
    # recessed, blued GunMetalMid, wear nahi.
    # HM bolt seedha cylinder sausage parhta tha (centre receiver
    # satah se 3.65mm bahar, 9.95 lip se proud = AABB extent, jagah
    # nahi badal sakti). Ab stepped loft: peechay taper, main body,
    # agey taper — asal bolt profile, outer -37.45 exact. +48 tris,
    # funding barrel/barrel2/receiver/shroud/bipod verts (neechay).
    # HR bolt position AABB extent hai (-37.45, lip se 9.95 proud,
    # jagah nahi badal sakti baghair AABB tode) — sausage read
    # profile se todo: extractor groove + doosra step, outer exact.
    # +4 station seg12 = +96 tris, funding barrel/shroud/receiver.
    loft_x("bolt_body", [(0.420, 0.028, 0.0068, 0.0068, -0.02945),
                         (0.432, 0.028, 0.0080, 0.0080, -0.02945),
                         (0.448, 0.028, 0.0080, 0.0080, -0.02945),
                         (0.450, 0.028, 0.0067, 0.0067, -0.02945),
                         (0.460, 0.028, 0.0067, 0.0067, -0.02945),  # HU groove gehra/chaura extractor read, outer -37.45 exact tris wahi
                         (0.462, 0.028, 0.0080, 0.0080, -0.02945),
                         (0.478, 0.028, 0.0080, 0.0080, -0.02945),
                         (0.492, 0.028, 0.0066, 0.0066, -0.02945)],
           M("GunMetalMid"), seg=12, exp=1.0)  # HM3 seg13 pole miss, AABB 0.120->0.119 tha; seg12 exact, -8 tris barrel wapas
    box("extractor", 0.490, 0.034, 0.014, 0.005, 0.004,
        M("GunDetailDark"), cy=-0.027, bevel=0.0005)  # HU extractor dark slot read
    # GQ bolt_detail slot+plus gol bolt par floating tha — hata diya
    cyl_x("bolt_shroud", 0.300, 0.330, 0.020, M("GunMetalMid"),
          cz=0.020, verts=22)  # HM bolt loft funding
    for i in range(3):  # shroud ribs
        cyl_x("shroud_rib", 0.304 + i * 0.008, 0.307 + i * 0.008,
              0.021, M("GunDetailDark"), cz=0.020, verts=22)  # HR funding -24
    cyl_x("cocking_pin", 0.292, 0.302, 0.005, M("GunSteelBright"),
          cz=0.020, verts=14)  # HR funding balance +8
    # CB asal picatinny profile (box rail + grooves khatam)
    picatinny(0.325, 0.555, 0.046)
    decal("rail_num", 0.440, 0.048, 0.170, 0.009, -0.0175, atlas="cb")
    decal("ridge_name", 0.440, -0.030, 0.125, 0.015, -0.0225, atlas="cb")
    decal("ridge_cal", 0.440, -0.030, 0.095, 0.015, 0.0225, atlas="cb")
    decal("serial", 0.150, -0.020, 0.090, 0.014, 0.0245, atlas="cb")
    # swept bolt handle + ball (right side, cy+) — CB swept stem angle
    # par, flattened ball, root collar
    cyl_y("bolt_collar", 0.358, 0.012, 0.010, 0.016, M("GunMetalDark"),
          cy=0.028, verts=16)
    stem = cyl_y("bolt_stem", 0.352, 0.002, 0.0055, 0.048,
                 M("GunMetalMid"), cy=0.042, verts=14)
    stem.rotation_euler = (math.radians(90) + 0.22, 0, 0.18)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=14,
        radius=0.0155, location=(0.346, 0.068, -0.006))
    knob = bpy.context.active_object; knob.name = "bolt_ball"
    knob.scale = (1.05, 0.92, 0.95)
    bpy.ops.object.transform_apply(location=False, rotation=False,
                                   scale=True)
    finish(knob, M("GunMetalDark"), "body", 0)
    box("safety", 0.322, 0.036, 0.022, 0.011, 0.009, M("GunMetalMid"),
        cy=0.024, rot_y=0.25)
    cyl_y("safety_dot", 0.330, 0.030, 0.003, 0.004, M("GunLensRed"),
          cy=-0.024, verts=11)  # HR funding balance +4
    decal("ridge_sel", 0.368, -0.019, 0.055, 0.011, -0.0225, atlas="cb")
    # heavy barrel, crown + thread cap (no muzzle brake on M24-type)
    # CB tapered barrel teen step + fluting grooves + knurled cap
    cyl_x("barrel", 0.55, 0.80, 0.0155, M("GunMetalMid"), cz=0.020,
          verts=25)  # HR bolt groove funding -24
    cyl_x("barrel2", 0.80, 1.065, 0.0138, M("GunMetalMid"), cz=0.020,
          verts=21)  # HR bolt groove funding -20
    cyl_x("barrel_step", 0.55, 0.62, 0.017, M("GunMetalDark"),
          cz=0.020, verts=23)  # HR bolt groove funding -20
    for i in range(6):  # fluting: lambay gehre grooves circumference par
        ang = i * math.pi / 3 + 0.26
        fl = box("flute", 0.815, 0.020 + math.sin(ang) * 0.0142, 0.40,
                 0.0035, 0.0035, M("GunMetalDark"),
                 cy=math.cos(ang) * 0.0142, bevel=0.0006)
        fl.rotation_euler = (ang, 0, 0)
    cyl_x("thread_cap", 1.055, 1.09, 0.016, M("GunMetalDark"),
          cz=0.020, verts=23)  # HR bolt groove funding -20
    knurl_ring_x(1.072, 0.0168, cz=0.020, n=18, w=0.012)
    cyl_x("crown", 1.088, 1.092, 0.006, M("GunDetailDark"), cz=0.020,
          verts=18)  # HR funding balance +8
    # CB grip loft palm swell (grip_prism slab khatam, frac wahi)
    loft_z("grip", [(-0.028, 0.360, 0.021, 0.017),
                    (-0.070, 0.352, 0.023, 0.0185),
                    (-0.110, 0.342, 0.022, 0.018),
                    (-0.138, 0.336, 0.020, 0.017)], M("GunPolymer"))
    box("grip_cap", 0.336, -0.141, 0.042, 0.008, 0.036, M("GunRubber"),
        rot_y=-0.18)
    trigger_group(0.40, 0.46, -0.035, -0.075)
    # hinged floorplate flush with stock (internal 5rd), latch + hinge
    box("floorplate", 0.495, -0.052, 0.105, 0.014, 0.036,
        M("GunMetalDark"), group="mag", bevel=0.003)
    for sy in (0.0185, -0.0185):  # CB floorplate recess + ribs
        recess_panel(0.495, -0.052, 0.090, 0.009, sy, group="mag")
    for i in range(3):
        box("floor_rib", 0.470 + i * 0.025, -0.060, 0.006, 0.004, 0.034,
            M("GunMetalMid"), group="mag", bevel=0.0005)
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
    # CB mag loft ribs ke saath (box slab khatam)
    mag_loft("ext_mag", [(0.500, -0.048), (0.502, -0.088),
                         (0.505, -0.122)], 0.040, 0.036,
             M("GunMagSteel"), group="attach_ext_mag")
    return "gun_ridge_world.glb"


# ---- KITE: DMR semi (SKS proportions, 1.02 m, laminated wood) ----
# Real SKS (reference/guns-real/sks.jpeg): ONE-PIECE wood stock with
# wrist (NO pistol grip), flush fixed mag, silver bolt carrier, leaf
# rear sight, gas tube over barrel, folded bayonet under barrel,
# cleaning rod, hooded front sight.
def build_kite():
    clear(); setup_mats()
    # one-piece stock: butt -> wrist -> fore-end under receiver
    # CC loft one-piece wood stock: cheek/wrist swell cross-section
    # mein, prism slab + cheek panel outline khatam
    loft_x("stock", [(0.000, -0.038, 0.064, 0.023),
                     (0.100, -0.035, 0.065, 0.0245),
                     (0.220, -0.030, 0.060, 0.023),
                     (0.300, -0.030, 0.054, 0.0215),
                     (0.360, -0.035, 0.045, 0.0205),
                     (0.460, -0.023, 0.033, 0.020),
                     (0.650, -0.021, 0.025, 0.019),
                     (0.840, -0.026, 0.016, 0.017),
                     (0.872, -0.034, 0.008, 0.013)], M("GunWood"))
    box("buttplate", 0.005, -0.038, 0.012, 0.138, 0.048, M("GunMetalDark"))
    for sy in (0.0215, -0.0215):  # wrist grip recess panels
        recess_panel(0.330, -0.045, 0.070, 0.045, sy,
                     inner=M("GunWood"), frame=M("GunBakelite"))
    decal("kite_name", 0.140, -0.020, 0.105, 0.015, -0.0255, atlas="cb")
    decal("kite_cal", 0.140, -0.020, 0.075, 0.013, 0.0255, atlas="cb")
    # receiver + silver bolt carrier + charging handle
    box("receiver", 0.460, 0.022, 0.300, 0.046, 0.044, M("GunMetalDark"))
    cyl_x("receiver_cover", 0.318, 0.545, 0.021, M("GunMetalDark"),
          cz=0.042, verts=18)  # BB gol cover
    loft_x("bolt_carrier", [(0.365, 0.046, 0.008, 0.019),
                            (0.420, 0.048, 0.009, 0.020),
                            (0.540, 0.048, 0.009, 0.020),
                            (0.555, 0.046, 0.007, 0.017)],
           M("GunMetalMid"), exp=0.55)  # GM gol carrier blued (silver stripe thi)
    for px in (0.345, 0.575):
        cyl_y("recv_pin", px, 0.012, 0.004, 0.048, M("GunMetalMid"), verts=10)
    box("safety_lever", 0.515, 0.000, 0.052, 0.008, 0.003,
        M("GunMetalDark"), cy=-0.024, rot_y=0.30)  # SKS lever
    cyl_y("stock_bolt", 0.150, -0.045, 0.008, 0.048, M("GunMetalMid"),
          verts=14)
    cyl_y("charging", 0.545, 0.042, 0.007, 0.032, M("GunMetalMid"),
          cy=-0.036, verts=12)  # BR visible -Y
    bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=12,
        radius=0.011, location=(0.545, -0.050, 0.042))  # CC width exact
    _ck = bpy.context.active_object; _ck.name = "charging_knob"
    _ck.scale = (1.0, 0.9, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(_ck, M("GunMetalMid"), "body", 0)
    box("receiver_cover", 0.345, 0.046, 0.090, 0.022, 0.042,
        M("GunMetalDark"))
    # CC receiver recess dono taraf + eject frame visible -Y
    for sy in (0.0225, -0.0225):  # GQ silver receiver strip host-dark
        # HM panel z-1..29 port (z21.5-38.5) par overlap, inner plate
        # carrier ke neechay hisay se agey thi — panel neechay/chhota
        recess_panel(0.460, 0.010, 0.210, 0.022, sy,
                     inner=M("GunMetalDark"), frame=M("GunMetalDark"))
    recess_panel(0.500, 0.030, 0.070, 0.020, -0.0225, open_port=True)  # GX frame bara
    eject_open(0.500, 0.030, 0.062, 0.017, -0.0235)  # GX port bara (open 6->13.8mm)
    # GM eject silver plate (midgrey .320): bolt chhota recessed blued.
    # GQ flat bolt slot+plus -> gol carrier port andar recessed
    bolt_flat(0.500, 0.030, 0.042, 0.0059, -0.0245)  # GX flat carrier, grey strip khatam
    decal("serial", 0.460, 0.014, 0.080, 0.011, 0.0245, atlas="cb")
    # leaf rear sight on barrel block
    box("rs_block", 0.605, 0.048, 0.045, 0.026, 0.036, M("GunMetalDark"))
    box("rs_leaf", 0.595, 0.066, 0.060, 0.007, 0.020, M("GunMetalMid"),
        rot_y=-0.18)
    # wood upper handguard + gas tube + barrel
    loft_x("handguard", [(0.625, 0.018, 0.020, 0.021),
                         (0.680, 0.019, 0.021, 0.0225),
                         (0.820, 0.017, 0.019, 0.0215),
                         (0.860, 0.012, 0.012, 0.017)],
           M("GunWood"))  # CC gol upper wood
    cyl_x("gas_tube", 0.610, 0.875, 0.011, M("GunMetalDark"), cz=0.020,
          verts=13)  # GX eject funding
    for sy in (0.0225, -0.0225):  # CC asal vent holes rim+inset
        for i in range(4):
            vent_hole(0.665 + i * 0.052, 0.018, sy, 0.006)
    cyl_x("barrel", 0.600, 1.005, 0.0105, M("GunMetalDark"), cz=-0.006,
          verts=15)  # GX eject funding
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
    for sy in (0.0035, -0.0035):  # CC fuller dono taraf
        box("bayonet_fuller", 0.795, -0.052, 0.240, 0.003, 0.002,
            M("GunMetalMid"), cy=sy, bevel=0.0005)
    cyl_x("bayonet_handle", 0.925, 0.965, 0.011, M("GunMetalDark"),
          cz=-0.052, verts=12)
    cyl_x("clean_rod", 0.640, 0.950, 0.0032, M("GunMetalMid"), cz=-0.020,
          verts=8)
    box("bayonet_edge", 0.800, -0.058, 0.250, 0.002, 0.007,
        M("GunSteelBright"), bevel=0.0005)
    for i in range(3):  # BJ bayonet handle rings
        cyl_x("bayonet_ring", 0.932 + i * 0.011, 0.936 + i * 0.011,
              0.012, M("GunMetalMid"), cz=-0.052, verts=12)
    # trigger group inside stock wrist + flush fixed magazine
    trigger_group(0.400, 0.470, -0.050, -0.100)
    box("tg_rear", 0.402, -0.075, 0.007, 0.050, 0.010, M("GunMetalDark"),
        rot_y=-0.12)  # BB guard band, L nahi
    mag_loft("mag", [(0.530, -0.038), (0.531, -0.060),
                     (0.532, -0.078)], 0.034, 0.032,
             M("GunMagSteel"), group="mag")  # CC flush mag loft ribs
    for sy in (0.0165, -0.0165):
        recess_panel(0.533, -0.062, 0.055, 0.028, sy, group="mag")
    cyl_y("mag_hinge", 0.500, -0.082, 0.006, 0.036,
          M("GunMetalMid"), group="mag", verts=12)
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
    # CB buttplate loft gol kinare, struts gol loft, hinge recess+pin
    loft_z("buttplate", [(0.052, 0.018, 0.012, 0.021),
                         (0.000, 0.020, 0.014, 0.022),
                         (-0.058, 0.022, 0.012, 0.021),
                         (-0.072, 0.016, 0.008, 0.019)], M("GunPolymer"))
    box("buttpad", 0.004, -0.008, 0.010, 0.128, 0.046, M("GunRubber"),
        bevel=0.004)
    for sz in (0.038, -0.038):
        loft_x("stock_strut", [(0.028, sz, 0.008, 0.015),
                               (0.095, sz, 0.009, 0.016),
                               (0.165, sz, 0.008, 0.015)], M("GunPolymer"))
    box("stock_hinge", 0.175, 0.0, 0.035, 0.095, 0.050,
        M("GunPolymer"), bevel=0.004)
    for sy in (0.0255, -0.0255):
        recess_panel(0.175, -0.010, 0.026, 0.055, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    pin_domed(0.175, 0.030, 0.027, 0.008)
    # boxy polymer receiver + top rail + rear drum sight
    # CB receiver bevel + recess panels dono taraf (sab se bara flat
    # slab tha, BW hornet gap #1), asal picatinny profile
    box("receiver", 0.360, 0.018, 0.370, 0.092, 0.056, M("GunPolymer"),
        bevel=0.005)
    loft_x("receiver_top", [(0.190, 0.068, 0.009, 0.020),
                            (0.360, 0.070, 0.010, 0.022),
                            (0.530, 0.068, 0.009, 0.020)], M("GunPolymer"))
    for sy in (0.0285, -0.0285):
        # HH2 measured asal root cause: ye panel (x210-450) eject port
        # (397-463) ko dhakta tha, inner plate outer 28.9 carrier face
        # 28.5 se aagay — carrier kabhi dikha hi nahi, port andar
        # polymer plate thi. Panel chhota, port se peechay khatam.
        recess_panel(0.295, 0.022, 0.170, 0.052, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
        recess_panel(0.330, -0.020, 0.200, 0.016, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    picatinny(0.275, 0.530, 0.078)
    decal("rail_num", 0.400, 0.080, 0.180, 0.009, -0.0175, atlas="cb")
    cyl_x("rear_drum", 0.225, 0.255, 0.020, M("GunMetalDark"),
          cz=0.082, verts=24)
    knurl_ring_x(0.240, 0.0205, cz=0.082, n=16, w=0.010)
    cyl_x("drum_hole", 0.222, 0.258, 0.006, M("GunDetailDark"),
          cz=0.082, verts=14)
    decal("hornet_name", 0.300, 0.030, 0.140, 0.016, -0.0295, atlas="cb")
    decal("hornet_cal", 0.300, 0.030, 0.080, 0.016, 0.0295, atlas="cb")
    decal("serial", 0.300, 0.002, 0.090, 0.013, 0.0295, atlas="cb")
    # ejection port + bolt + selector both sides
    # CB port recess frame mein (proud grey slab khatam)
    recess_panel(0.430, 0.038, 0.074, 0.030, -0.0285,
                 inner=M("GunMetalDark"), frame=M("GunPolymer"),
                 open_port=True)  # GW bolt khula
    eject_open(0.430, 0.038, 0.066, 0.024, -0.0295)  # GW open port  # GM grey plate thi
    # GM eject silver plate (midgrey .322): bolt chhota recessed blued.
    # GQ flat bolt slot+plus -> gol bolt port andar recessed
    bolt_flat(0.430, 0.038, 0.038, 0.0089, -0.0305)  # GX flat carrier
    decal("hornet_sel", 0.345, 0.000, 0.100, 0.012, -0.0295, atlas="cb")
    cyl_y("selector", 0.295, -0.012, 0.010, 0.062, M("GunMetalDark"),
          verts=12)
    box("selector_lever", 0.282, -0.012, 0.034, 0.010, 0.007,
        M("GunMetalDark"), cy=-0.033)
    box("selector_ambi", 0.306, -0.012, 0.026, 0.009, 0.007,
        M("GunMetalDark"), cy=0.033)
    # grip + BIG trigger guard loop (UMP tell)
    # CB grip loft palm swell + finger ledge bump
    loft_z("grip", [(-0.028, 0.284, 0.022, 0.018),
                    (-0.070, 0.282, 0.024, 0.0195),
                    (-0.110, 0.278, 0.023, 0.019),
                    (-0.140, 0.274, 0.021, 0.018)], M("GunPolymer"))
    for sy in (0.0195, -0.0195):
        recess_panel(0.280, -0.085, 0.034, 0.080, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    box("grip_cap", 0.276, -0.142, 0.044, 0.010, 0.038,
        M("GunRubber"), rot_y=-0.16)
    box("tg_front", 0.398, -0.062, 0.008, 0.070, 0.009,
        M("GunPolymer"), rot_y=0.16)
    box("tg_bot", 0.352, -0.096, 0.098, 0.008, 0.009, M("GunPolymer"))
    box("trigger", 0.338, -0.066, 0.009, 0.052, 0.008,
        M("GunMetalMid"), rot_y=0.38)
    # straight long .45 mag + paddle release behind it
    # CB mag loft gol cross-section + ribs (straight slab khatam)
    mag_loft("mag", [(0.430, -0.038), (0.433, -0.130), (0.436, -0.210)],
             0.022, 0.032, M("GunMagSteel"), group="mag")
    decal("mag25", 0.435, -0.190, 0.028, 0.024, -0.0175, group="mag",
          atlas="cb")
    box("mag_base", 0.436, -0.222, 0.052, 0.014, 0.038,
        M("GunRubber"), group="mag")
    box("mag_paddle", 0.398, -0.070, 0.010, 0.045, 0.020,
        M("GunMetalDark"), rot_y=0.25)
    # vented handguard + bottom rail + front ring sight + charging knob
    # CB handguard loft gol + asal vent holes (rim+inset+barrel)
    loft_x("handguard", [(0.470, 0.006, 0.046, 0.026),
                         (0.550, 0.006, 0.047, 0.0275),
                         (0.625, 0.005, 0.043, 0.026),
                         (0.638, 0.005, 0.028, 0.020)], M("GunPolymer"))
    for sy in (0.0275, -0.0275):
        recess_panel(0.550, 0.003, 0.140, 0.062, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
        for i in range(4):
            vent_hole(0.500 + i * 0.034, 0.018, sy, 0.0055)
            vent_hole(0.500 + i * 0.034, -0.012, sy, 0.0055)
    # bottom picatinny (ulte teeth neechay ki taraf)
    box("bot_rail_base", 0.550, -0.043, 0.150, 0.005, 0.032,
        M("GunMetalDark"), bevel=0.001)
    for i in range(7):
        prism("bot_rail_tooth",
              [(0.488 + i * 0.021, -0.045), (0.500 + i * 0.021, -0.045),
               (0.498 + i * 0.021, -0.052), (0.490 + i * 0.021, -0.052)],
              0.032, M("GunMetalDark"), bevel=0.0008)
    cyl_y("charging_stem", 0.575, 0.040, 0.006, 0.035,
          M("GunMetalDark"), cy=0.040, verts=14)
    # CB charging knob gol + knurl grooves (detail pass mein)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=12,
        radius=0.014, location=(0.575, 0.062, 0.040))
    knob = bpy.context.active_object; knob.name = "charging_knob"
    knob.scale = (0.95, 1.15, 0.95)
    bpy.ops.object.transform_apply(location=False, rotation=False,
                                   scale=True)
    finish(knob, M("GunPolymer"), "body", 0)
    box("fs_base", 0.615, 0.072, 0.028, 0.040, 0.030,
        M("GunMetalDark"))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.017,
        minor_radius=0.0035, major_segments=18, minor_segments=8,
        location=(0.615, 0, 0.098), rotation=(0, math.radians(90), 0))
    finish(bpy.context.active_object, M("GunMetalDark"), "body", 0)
    cyl_z("fs_post", 0.615, 0.078, 0.100, 0.003, M("GunMetalMid"))
    # barrel + thread protector muzzle
    cyl_x("barrel", 0.625, 0.688, 0.011, M("GunMetalDark"), cz=0.012,
          verts=16)  # GX eject funding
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
    mag_loft("ext_mag", [(0.430, -0.038), (0.434, -0.150),
                         (0.438, -0.258)], 0.024, 0.035,
             M("GunMagSteel"), group="attach_ext_mag")
    decal("mag35", 0.437, -0.235, 0.030, 0.026, -0.019,
          group="attach_ext_mag", atlas="cb")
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
    # CG loft alloy frame/dustcover (box slab khatam)
    loft_x("frame", [(0.013, 0.004, 0.015, 0.016),
                     (0.100, 0.004, 0.016, 0.0165),
                     (0.170, 0.000, 0.014, 0.015),
                     (0.212, -0.002, 0.011, 0.014)],
           M("GunMetalDark"), seg=12, exp=0.55)  # GX slide funding
    for sy in (0.0165, -0.0165):  # GQ silver nameplate strip host-dark
        recess_panel(0.130, 0.002, 0.110, 0.015, sy,
                     inner=M("GunMetalDark"), frame=M("GunMetalDark"))
    decal("pistol_name", 0.130, 0.002, 0.090, 0.011, -0.0180, atlas="cb")
    decal("pistol_cal", 0.130, 0.002, 0.060, 0.010, 0.0180, atlas="cb")
    for sy in (0.017, -0.017):  # frame pins torx
        screw_torx(0.030, -0.002, sy, 0.0035)
        screw_torx(0.185, 0.000, sy * 0.94, 0.0035)
    for i in range(3):  # rail grooves under dustcover (flush)
        box("rail_groove", 0.150 + i * 0.020, -0.013, 0.005, 0.004,
            0.032, M("GunRubber"), bevel=0.0005)
    # OPEN SLIDE: two side rails + front/rear bridges, barrel exposed
    for sy in (0.0145, -0.0145):  # GX matte + darmiyan stations (110mm quad diagonal khatam)
        # HH2 measured: exp .26 par bhi diagonal baqi — seg10 side band
        # aur top band ke darmiyan face angle ~29deg, edge-split 38deg
        # se kam, smooth normal interpolation quad diagonal par crease.
        # seg8: face angle ~70deg, edge-split side ko flat karta hai.
        # Tris: rail 120->112/rail, bachat 16 barrel verts par.
        _rail = loft_x("slide_rail", [(0.0175, 0.033, 0.010, 0.0035, sy),
                              (0.060, 0.033, 0.013, 0.0035, sy),
                              (0.097, 0.033, 0.013, 0.0035, sy),
                              (0.115, 0.033, 0.013, 0.0035, sy),
                              (0.133, 0.033, 0.013, 0.0035, sy),
                              (0.170, 0.033, 0.013, 0.0035, sy),
                              (0.2125, 0.033, 0.010, 0.0035, sy)],
               M("GunMetalMatte"), seg=8, exp=0.26)
        # HH3: seg8 par bhi diagonal baqi tha — top-edge vertex normal
        # weighted blend se tilta hai, side band mein interpolation
        # quad diagonal par crease. Rail asal mein rectangular bar hai,
        # flat shading hi sahi: har band apna face normal, crease khatam.
        for _p in _rail.data.polygons:
            _p.use_smooth = False
    loft_x("slide_front", [(0.182, 0.046, 0.013, 0.018),
                           (0.214, 0.046, 0.013, 0.017)],
           M("GunMetalMatte"), exp=0.30)  # HH
    loft_x("slide_rear", [(0.012, 0.046, 0.013, 0.017),
                          (0.052, 0.046, 0.013, 0.018)],
           M("GunMetalMatte"), exp=0.30)  # HH
    cyl_x("barrel", 0.055, 0.222, 0.0105, M("GunMetalMatte"),  # GX matte sheen kam
          cz=0.042, verts=24)  # HH2 rail seg bachat, barrel gol
    cyl_x("barrel_muzzle", 0.210, 0.224, 0.0115, M("GunMetalMatte"),  # GX matte
          cz=0.042, verts=12)  # GX funding
    knurl_ring_x(0.216, 0.012, cz=0.042, n=12, w=0.007)
    cyl_x("muzzle_bore", 0.222, 0.226, 0.0045, M("GunRubber"),
          cz=0.042, verts=10)
    box("locking_block", 0.075, 0.028, 0.035, 0.016, 0.024,
        M("GunMetalMid"))
    # rear slide serrations + safety/decocker levers (92 tell)
    for i in range(5):
        box("serration", 0.038 + i * 0.010, 0.036, 0.004, 0.024,
            0.037, M("GunDetailDark"), bevel=0.0008)  # CG gehre grooves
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
    loft_z("grip", [(-0.008, 0.070, 0.028, 0.016),
                    (-0.060, 0.062, 0.027, 0.017),
                    (-0.110, 0.055, 0.025, 0.0165),
                    (-0.132, 0.052, 0.023, 0.0155)],
           M("GunMetalDark"), seg=13)  # GX slide funding
    for sy in (0.0175, -0.0175):  # checkered bakelite recess panels
        recess_panel(0.060, -0.068, 0.040, 0.085, sy,
                     inner=M("GunBakelite"), frame=M("GunPolymer"))
        screw_torx(0.066, -0.045, sy * 1.09, 0.004)
        screw_torx(0.058, -0.100, sy * 1.09, 0.004)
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
    mag_loft("ext_mag", [(0.054, -0.130), (0.054, -0.165),
                         (0.054, -0.198)], 0.025, 0.034,
             M("GunMagSteel"), group="attach_ext_mag")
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
    # CC loft wood stock: cheek/wrist swell cross-section mein
    loft_x("stock", [(0.008, -0.016, 0.044, 0.023),
                     (0.090, -0.0165, 0.0485, 0.0245),
                     (0.180, -0.0185, 0.0495, 0.0235),
                     (0.260, -0.025, 0.047, 0.0215),
                     (0.320, -0.030, 0.040, 0.020),
                     (0.345, -0.031, 0.017, 0.018)], M("GunWood"))
    for sy in (0.0215, -0.0215):  # wrist checkering recess panels
        recess_panel(0.285, -0.040, 0.055, 0.040, sy,
                     inner=M("GunWood"), frame=M("GunBakelite"))
    decal("pump_name", 0.140, -0.005, 0.110, 0.015, -0.0255, atlas="cb")
    decal("pump_cal", 0.140, -0.005, 0.080, 0.013, 0.0255, atlas="cb")
    box("buttplate", 0.004, -0.018, 0.009, 0.102, 0.048, M("GunMetalDark"),
        rot_y=0.06)
    # receiver: slimmer, open top with bolt slide + EXPOSED HAMMER
    box("receiver", 0.440, 0.010, 0.230, 0.056, 0.048, M("GunMetalDark"))
    cyl_x("receiver_top", 0.335, 0.550, 0.022, M("GunMetalDark"),
          cz=0.036, verts=18)  # BB gol top
    for px in (0.365, 0.520):
        cyl_y("recv_pin", px, -0.002, 0.004, 0.052, M("GunMetalMid"), verts=10)
    box("load_port", 0.460, -0.020, 0.070, 0.006, 0.030, M("GunRubber"))
    cyl_x("bolt_slide", 0.355, 0.445, 0.009, M("GunMetalMid"),
          cz=0.040, verts=22)  # GQ flat slide slab -> gol bolt body, tri funding eject
    prism("hammer", [(0.318, 0.020), (0.348, 0.024), (0.344, 0.052),
                     (0.322, 0.068), (0.306, 0.060), (0.312, 0.036)],
          0.016, M("GunMetalDark"))
    box("hammer_spur", 0.314, 0.066, 0.026, 0.010, 0.020, M("GunMetalMid"),
        rot_y=0.5)
    for i in range(3):  # spur checkering
        box("spur_rib", 0.306 + i * 0.008, 0.068 - i * 0.003, 0.003,
            0.008, 0.021, M("GunRubber"), rot_y=0.5, bevel=0.0005)
    pin_domed(0.332, 0.026, 0.025, 0.007)
    recess_panel(0.475, 0.028, 0.080, 0.026, -0.0245, open_port=True)  # GW eject frame
    eject_open(0.475, 0.028, 0.072, 0.021, -0.026)  # GX port bara
    # GM eject silver plate (midgrey .361): bolt chhota recessed blued.
    # GQ flat bolt slot+plus -> gol bolt port andar recessed
    bolt_flat(0.475, 0.028, 0.048, 0.0077, -0.0270, detail=3)  # GX flat, tri exact
    cyl_y("eject_shell", 0.500, 0.028, 0.007, 0.005,
          M("GunBrass"), cy=-0.027, verts=14)  # port mein shell rim
    for sy in (0.0245, -0.0245):  # GQ silver serial strip host-dark
        # HM panel z-16..20 port (z17.5-38.5) ke neechay band par
        # overlap tha — neechay khiska, tris wahi
        recess_panel(0.410, 0.000, 0.140, 0.034, sy,
                     inner=M("GunMetalDark"), frame=M("GunMetalDark"))
    decal("serial", 0.410, 0.002, 0.080, 0.011, 0.0265, atlas="cb")
    trigger_group(0.355, 0.425, -0.020, -0.068)
    box("tg_rear", 0.357, -0.044, 0.007, 0.048, 0.010, M("GunMetalDark"),
        rot_y=-0.12)
    # barrel + magazine tube + takedown collar
    cyl_x("barrel", 0.545, 0.760, 0.0145, M("GunMetalDark"), cz=0.034, verts=27)  # GM wear -12
    cyl_x("barrel2", 0.755, 1.020, 0.0125, M("GunMetalDark"), cz=0.034,
          verts=24)  # BB blued taper, silver nahi
    cyl_x("tube", 0.545, 0.965, 0.0115, M("GunMetalDark"), cz=-0.006, verts=20)
    cyl_x("takedown_collar", 0.545, 0.575, 0.020, M("GunMetalDark"),
          cz=0.014, verts=18)
    cyl_x("tube_cap", 0.945, 0.968, 0.014, M("GunMetalMid"), cz=-0.006,
          verts=20)
    knurl_ring_x(0.956, 0.0148, cz=-0.006, n=16, w=0.010)  # CC knurl daant
    # CORNCOB forend: walnut sleeve, many thin ribs around tube
    # CC corncob: loft sleeve + GOL ribs (box ribs khatam, BW pump gap)
    loft_x("pump", [(0.612, -0.011, 0.020, 0.020),
                    (0.640, -0.011, 0.025, 0.024),
                    (0.800, -0.011, 0.025, 0.024),
                    (0.826, -0.014, 0.016, 0.018)], M("GunWood"))
    for i in range(11):
        cyl_x("corncob_rib", 0.6305 + i * 0.017, 0.6395 + i * 0.017,
              0.027, M("GunWood"), cz=-0.011, verts=24)
        if i < 10:
            cyl_x("corncob_groove", 0.641 + i * 0.017,
                  0.644 + i * 0.017, 0.0255, M("GunBakelite"),
                  cz=-0.011, verts=24)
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
    # CI BZ detailing: loft stock/grip/fore, asal picatinny, riser
    # recess+screws, tapered split limbs, eccentric cam, serving wrap,
    # broadhead bolt, loft quiver, decals. AABB/grip/fore exact:
    # bolt tip 0.885, cam width +-0.364, grip 0.32 (frac .36 of .885),
    # fore ~0.585 (frac .66).
    clear(); setup_mats()
    limb_tex = make_tex("tex_limb", (0.055, 0.058, 0.062), 0.42, rough_base=0.45)
    mat("GunLimb", None, 0.45, 0.25, limb_tex)
    # loft stock (slab prism khatam) + cheek riser + buttpad ribs
    loft_x("stock", [(0.004, -0.020, 0.048, 0.022),
                     (0.080, -0.018, 0.047, 0.023),
                     (0.180, -0.012, 0.042, 0.022),
                     (0.280, -0.006, 0.034, 0.020),
                     (0.320, -0.002, 0.026, 0.019)], M("GunPolymer"))
    loft_x("cheek", [(0.060, 0.036, 0.010, 0.023),
                     (0.140, 0.040, 0.011, 0.024),
                     (0.220, 0.034, 0.009, 0.022)], M("GunRubber"))
    box("buttpad", 0.004, -0.020, 0.014, 0.100, 0.047, M("GunRubber"))
    for i in range(5):
        box("buttpad_rib", 0.004, -0.052 + i * 0.016, 0.014, 0.004,
            0.048, M("GunDetailDark"), bevel=0.0008)
    for sy in (0.0225, -0.0225):  # stock recess + decal dono taraf
        recess_panel(0.160, -0.018, 0.130, 0.036, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    decal("crossbow_name", 0.160, -0.014, 0.110, 0.016, -0.0240, atlas="cb")
    decal("made", 0.160, -0.014, 0.070, 0.013, 0.0240, atlas="cb")
    # rail body loft + groove + retainer + safety + trigger housing
    loft_x("rail_body", [(0.240, 0.016, 0.021, 0.019),
                         (0.480, 0.016, 0.022, 0.020),
                         (0.720, 0.016, 0.021, 0.019)], M("GunMetalDark"))
    box("rail_groove", 0.52, 0.039, 0.46, 0.006, 0.010, M("GunRubber"))
    picatinny(0.300, 0.560, 0.036, width=0.034)
    decal("rail_num", 0.430, 0.032, 0.120, 0.007, -0.0205, atlas="cb")  # GO stretched numbers chhotay
    box("retainer", 0.60, 0.046, 0.055, 0.006, 0.012, M("GunMetalMid"),
        rot_y=-0.12)
    cyl_y("retainer_pin", 0.578, 0.044, 0.004, 0.030, M("GunMetalMid"), verts=13)  # GO tri exact
    box("safety", 0.345, 0.030, 0.024, 0.012, 0.010, M("GunMetalMid"),
        cy=-0.022)
    box("safety_lever", 0.338, 0.036, 0.014, 0.004, 0.006, M("GunShellRed"),  # GO red slab patla
        cy=-0.024, rot_y=0.3)
    for sy in (0.0205, -0.0205):
        # GF host-mat: halki grey recess plate slab parhti thi
        recess_panel(0.430, 0.010, 0.200, 0.024, sy,
                     inner=M("GunMetalDark"), frame=M("GunMetalDark"))
    decal("serial", 0.430, 0.010, 0.070, 0.012, 0.0220, atlas="cb")
    # loft pistol grip (grip_frac point) + recess panels
    loft_z("grip", [(-0.020, 0.325, 0.023, 0.018),
                    (-0.070, 0.320, 0.022, 0.019),
                    (-0.115, 0.312, 0.021, 0.018),
                    (-0.135, 0.308, 0.022, 0.017)], M("GunPolymer"))
    for sy in (0.0185, -0.0185):
        # GF panel flap chhota hua lekin GG: ab bhi rectangular plate
        # + ribs panel se bahar (grip right-edge spread 55px).
        # Tapered raked panel (grip silhouette follow, neeche patla)
        # + inner step + andar groove strips. Recess 156 -> 60/side.
        _s = 1.0 if sy > 0 else -1.0
        prism("grip_panel", [(0.303, -0.047), (0.327, -0.047),
                             (0.317, -0.103), (0.295, -0.103)],
              0.0028, M("GunEyecup"), cy=sy, bevel=0)  # GI2 rubber grey plate thi, eyecup dark
        prism("grip_panel_in", [(0.306, -0.052), (0.324, -0.052),
                                (0.315, -0.098), (0.298, -0.098)],
              0.0028, M("GunEyecup"), cy=sy + _s * 0.0006, bevel=0)  # GI2
        for _gz in (-0.062, -0.075, -0.088):
            box("grip_panel_groove", 0.3105 + (_gz + 0.075) * 0.16,
                _gz, 0.015, 0.0022, 0.0028, M("GunDetailDark"),
                cy=sy + _s * 0.0010, bevel=0)
    # GF trigger guard peeche se juda nahi tha (close-grip mein grip
    # se 126px khaali gap, L-shape floating). Rear raked post grip
    # front se milta hai, bottom bar lambi. 4 bevel-0 box puranay
    # 3 bevel box se sasti — bachat seg par wapas (neeche cam).
    # GG guard square konay (corner dark_frac .73/.66) — bevel wapas
    # + neechay konon par gol disc, trigger housing tak lamba
    # (pehle oopar 10mm floating tha).
    # GI guard posts rail se 7-10px floating thay — dono post rail
    # body ke andar tak lambay, bottom/corner wahi, tris wahi.
    # Corner disc r5.2 bar half-thick 3.5 se bara = knob; r3.5 flush.
    # GK guard square U (bevel bar + corner disc) -> asal swept tube:
    # elliptical ring (7mm XZ x 10mm Y, purana extent wahi) rail andar
    # se raked rear post, gol konay, bottom, front post rail tak.
    # GM guard bottom faceted tha (10 station) — konon par ghane
    # station, extent wahi; +80 tris cam seg se (neeche).
    # GO guard bottom faceted (steps>=3px 19) -> 18 station,
    # bottom arc ghana, extent exact; funding cam verts neeche.
    _gpath = [(0.342, 0.008), (0.345, -0.008), (0.348, -0.028),
              (0.350, -0.036), (0.353, -0.047), (0.357, -0.055),
              (0.363, -0.0605), (0.371, -0.0635), (0.380, -0.065),
              (0.390, -0.065), (0.400, -0.065), (0.406, -0.064),
              (0.412, -0.0605), (0.416, -0.055), (0.419, -0.047),
              (0.420, -0.036), (0.420, -0.020), (0.420, -0.008),
              (0.420, 0.008), (0.420, 0.012)]  # GW 20 station control pts
    # GX Catmull-Rom resample 28 station: seedhay segment konon par
    # steps 17 thay, gol arc ab musalsal; extent control pts ke andar
    # (bottom -0.065 wahi, x 0.342..0.420 wahi), ring 15->12.
    _gctrl = [(0.342, 0.020)] + _gpath + [(0.420, 0.020)]
    # HH measured: uniform-u CR station seg 1.9-13.3mm, lambay segment
    # front post par shading band, konon par ghane station zaya.
    # Arc-length resample: dense CR sample, phir barabar faaslay par
    # 30 station. Tris/extent wahi, band khatam.
    _dense = []
    for _i in range(401):
        _u = _i / 400 * (len(_gctrl) - 3)
        _k = min(int(_u), len(_gctrl) - 4); _t = _u - _k
        _p = [_gctrl[_k + _j] for _j in range(4)]
        _dense.append(tuple(
            0.5 * ((2 * _p[1][_c]) + (-_p[0][_c] + _p[2][_c]) * _t +
                   (2 * _p[0][_c] - 5 * _p[1][_c] + 4 * _p[2][_c] - _p[3][_c]) * _t * _t +
                   (-_p[0][_c] + 3 * _p[1][_c] - 3 * _p[2][_c] + _p[3][_c]) * _t ** 3)
            for _c in range(2)))
    # HM HH uniform spacing par kinks 1->3, steps 17 wahi: konon par
    # chord sagitta asal faceting hai, seedhay hisay par station zaya.
    # Curvature-weighted resample (konon par ghana, seedha lamba) +
    # 36 station x ring10 (720 tris exact pehle jitnay, ring facet
    # 36deg edge-split 38 ke andar smooth).
    _cum = [0.0]
    for _i in range(len(_dense) - 1):
        _a, _b = _dense[_i], _dense[_i + 1]
        _seg = math.hypot(_b[0] - _a[0], _b[1] - _a[1])
        _p = _dense[max(_i - 4, 0)]; _n = _dense[min(_i + 5, len(_dense) - 1)]
        _v1 = (_a[0] - _p[0], _a[1] - _p[1]); _v2 = (_n[0] - _b[0], _n[1] - _b[1])
        _l1 = math.hypot(*_v1) or 1e-9; _l2 = math.hypot(*_v2) or 1e-9
        _cos = max(-1.0, min(1.0, (_v1[0] * _v2[0] + _v1[1] * _v2[1]) / (_l1 * _l2)))
        _turn = math.acos(_cos)
        _cum.append(_cum[-1] + _seg * (1.0 + 35.0 * _turn))  # HR w20->35: st34 par path sag max .115 HO .123 se kam (sim hr_measure)
    _gpath = []
    _j = 0
    for _i in range(36):  # HR2 st34 steps 15->16 kink 1, station 36 wapas ring12 (+144, funding neeche)
        _d = _cum[-1] * _i / 35
        while _j < len(_cum) - 2 and _cum[_j + 1] < _d:
            _j += 1
        _f = (_d - _cum[_j]) / max(_cum[_j + 1] - _cum[_j], 1e-9)
        _gpath.append(tuple(_dense[_j][_c] +
                            (_dense[_j + 1][_c] - _dense[_j][_c]) * _f
                            for _c in range(2)))
    _grings = []
    for _i, (_gx, _gz) in enumerate(_gpath):
        _px, _pz = _gpath[max(_i - 1, 0)]
        _nx, _nz = _gpath[min(_i + 1, len(_gpath) - 1)]
        _tx, _tz = _nx - _px, _nz - _pz
        _tl = math.hypot(_tx, _tz); _tx, _tz = _tx / _tl, _tz / _tl
        _grings.append([(_gx - _tz * math.cos(_a) * 0.0035,
                         math.sin(_a) * 0.005,
                         _gz + _tx * math.cos(_a) * 0.0035)
                        for _a in [j * 2 * math.pi / 14 for j in range(14)]])  # HU ring14 x 36 station = 1008 tris (+144 funded neeche); ring sagitta Y .170->.125 xz .119->.088 facet 30->25.7deg, path sag .111 wahi
    _loft_mesh("tg_guard", _grings, M("GunMetalDark"), "body")
    # GM trigger blade seedha slab floating tha — curved blade
    # profile, nok peeche ki taraf, housing se juda.
    prism("trigger", [(0.380, 0.002), (0.387, 0.002), (0.390, -0.016),
                      (0.388, -0.034), (0.383, -0.049), (0.378, -0.047),
                      (0.381, -0.031), (0.380, -0.015)],
          0.006, M("GunMetalMid"), bevel=0.001)  # GO blade patla
    # angled fore grip loft (fore_frac) + finger scallops + recess
    # GE fore slab: hx 38/34/28mm (76mm chaura, armory 121px) ->
    # 27/24/20mm asal fore-grip chauraai, centre/fore_frac wahi
    loft_z("fore", [(-0.006, 0.588, 0.027, 0.019),
                    (-0.050, 0.582, 0.024, 0.018),
                    (-0.098, 0.572, 0.020, 0.017)], M("GunPolymer"))
    for i in range(3):
        box("fore_scallop", 0.559 - i * 0.002, -0.045 - i * 0.020,
            0.006, 0.009, 0.038, M("GunRubber"), bevel=0.001)
    for sy in (0.0185, -0.0185):
        # GG fore panel bhi tapered (grip panel usool, recess 156->60)
        _s = 1.0 if sy > 0 else -1.0
        prism("fore_panel", [(0.568, -0.024), (0.600, -0.024),
                             (0.590, -0.082), (0.562, -0.082)],
              0.0028, M("GunEyecup"), cy=sy, bevel=0)  # GI2 rubber grey plate thi, eyecup dark
        prism("fore_panel_in", [(0.572, -0.029), (0.596, -0.029),
                                (0.587, -0.077), (0.566, -0.077)],
              0.0028, M("GunEyecup"), cy=sy + _s * 0.0006, bevel=0)  # GI2
        for _gz in (-0.040, -0.053, -0.066):
            box("fore_panel_groove", 0.5805 + (_gz + 0.053) * 0.17,
                _gz, 0.018, 0.0022, 0.0028, M("GunDetailDark"),
                cy=sy + _s * 0.0010, bevel=0)
    # riser block: recess dono taraf, limb pockets, torx bolts
    box("riser", 0.755, 0.022, 0.075, 0.062, 0.150, M("GunMetalDark"))
    box("riser_cut", 0.755, 0.022, 0.050, 0.034, 0.154, M("GunRubber"))
    for sy in (0.076, -0.076):
        recess_panel(0.755, 0.022, 0.052, 0.038, sy)
        screw_torx(0.735, 0.038, sy, 0.0045)
        screw_torx(0.775, 0.006, sy, 0.0045)
    for side in (-1, 1):
        # split limbs: GD plan-view chord taper loft (pehle prism
        # extrusion: top view width 282px root=tip, taper_ratio 1.000
        # square paddle). Root station asal profile exact (AABB
        # x 0.800 / z 0.072 cap), tip chord 0.68x + sweep back +
        # thickness taper — asal compound limb silhouette.
        for dz in (0.018, -0.014):
            prof = [(0.782, 0.020), (0.800, 0.032), (0.792, 0.044),
                    (0.730, 0.054), (0.682, 0.052), (0.670, 0.040),
                    (0.700, 0.028), (0.760, 0.016)]
            if side > 0:
                prof = prof[::-1]  # loft winding dono taraf bahar
            rings = []
            # GE thickness taper gehra: tip szs 0.86 -> 0.68 (limb
            # slab mota tha), root station/AABB z 0.072 exact wahi
            for ay, sx, szs, xsh in ((0.0575, 1.00, 1.00, 0.0),
                                     (0.090, 0.975, 0.97, -0.001),
                                     (0.120, 0.95, 0.94, -0.002),
                                     (0.155, 0.91, 0.90, -0.0035),
                                     (0.185, 0.87, 0.86, -0.005),
                                     (0.220, 0.825, 0.81, -0.007),
                                     (0.250, 0.78, 0.76, -0.009),
                                     (0.3125, 0.68, 0.68, -0.014)):
                rings.append([(0.735 + (px - 0.735) * sx + xsh,
                               side * ay,
                               0.035 + dz + (pz - 0.035) * szs)
                              for px, pz in prof])
            _loft_mesh("limb", rings, M("GunLimb"), "body")
            # limb pocket sleeve root par
            box("limb_pocket", 0.772, 0.030 + dz, 0.045, 0.030, 0.060,
                M("GunMetalDark"), cy=side * 0.088, rot_y=0.08)
        cyl_z("limb_bolt", 0.765, -0.002, 0.058, 0.009,
              M("GunMetalMid"), cy=side * 0.085, verts=14)  # HU guard ring14 funding -32
        pin_domed(0.765, 0.052, 0.085, 0.005)
        # eccentric cam: disc + hub + spoke recess + axle + timing mark
        cyl_z("cam", 0.682, 0.016, 0.052, 0.034, M("GunMetalMid"),
              cy=side * 0.330, verts=18)  # HB guard funding
        cyl_z("cam_groove", 0.682, 0.028, 0.040, 0.034, M("GunDetailDark"),
              cy=side * 0.330, verts=20)  # HU guard ring14 funding -48
        cyl_z("cam_hub", 0.682, 0.012, 0.056, 0.012, M("GunMetalDark"),
              cy=side * 0.330, verts=18)  # HU guard ring14 funding -32
        for ang in (0.5, 2.6, 4.7):
            cyl_z("cam_spoke", 0.682 + 0.020 * math.cos(ang),
                  0.014, 0.054, 0.0075, M("GunRubber"),
                  cy=side * 0.330 + 0.020 * math.sin(ang) * side,
                  verts=12)
        cyl_z("cam_axle", 0.682, 0.008, 0.060, 0.005, M("GunSteelBright"),
              cy=side * 0.330, verts=12)
        box("cam_timing", 0.682, 0.054, 0.004, 0.004, 0.020,
            M("GunShellRed"), cy=side * 0.330, bevel=0.0005)
        cyl_z("dampener", 0.720, 0.030, 0.046, 0.013, M("GunRubber"),
              cy=side * 0.255, verts=13)  # HU guard ring14 funding -32 (kul -144 exact)
    # string + serving wrap rings + cables + silencers
    _tube("string", (0.682, -0.330, 0.038), (0.682, 0.330, 0.038),
          0.0032, M("GunRubber"))
    box("serving", 0.682, 0.038, 0.012, 0.011, 0.16, M("GunMetalMid"))
    for i in range(9):
        cyl_y("serving_wrap", 0.682, 0.038, 0.0075, 0.004,
              M("GunDetailDark"), cy=-0.064 + i * 0.016, verts=10)  # HR guard ring funding -72
    for side in (-1, 1):
        _tube("cable", (0.682, side * 0.322, 0.024),
              (0.745, -side * 0.060, 0.010), 0.0024, M("GunRubber"))
        _tube("cable2", (0.682, side * 0.322, 0.050),
              (0.700, side * 0.120, 0.052), 0.0024, M("GunRubber"))
        cyl_y("silencer", 0.682, 0.038, 0.009, 0.030, M("GunRubber"),
              cy=side * 0.24, verts=12)
        for i in range(3):
            cyl_y("silencer_rib", 0.682, 0.038, 0.010, 0.004,
                  M("GunDetailDark"), cy=side * (0.228 + i * 0.012), verts=13)  # HR guard ring funding -24
    # carbon bolt: shaft rings, nock, broadhead blades, fletching
    cyl_x("bolt", 0.45, 0.845, 0.0038, M("GunMetalDark"), cz=0.045,
          verts=14)  # HB guard funding
    for bx in (0.55, 0.68, 0.80):
        cyl_x("bolt_ring", bx, bx + 0.008, 0.0044, M("GunShellRed"),
              cz=0.045, verts=14)
    cyl_x("bolt_nock", 0.442, 0.452, 0.005, M("GunRubber"), cz=0.045, verts=12)
    prism("bolt_tip", [(0.845, 0.037), (0.885, 0.045), (0.845, 0.053)],
          0.003, M("GunSteelBright"))
    prism("bolt_tip2", [(0.845, 0.045), (0.885, 0.045), (0.845, 0.045)],
          0.016, M("GunSteelBright"), bevel=0.0005)
    cyl_x("bolt_ferrule", 0.838, 0.848, 0.006, M("GunBrass"), cz=0.045, verts=11)  # HR2 guard station funding -8
    for ang in (0.0, 2.094, 4.189):
        box("vane", 0.475, 0.045 + math.sin(ang) * 0.007, 0.045,
            0.011, 0.002, M("GunShellRed"), cy=math.cos(ang) * 0.007,
            bevel=0.0003)
    # loft quiver + hood + bracket + spare bolts (attach_quiver)
    loft_x("quiver", [(0.185, -0.088, 0.020, 0.024),
                      (0.300, -0.088, 0.022, 0.026),
                      (0.415, -0.088, 0.020, 0.024)],
           M("GunPolymer"), "attach_quiver")
    box("quiver_hood", 0.405, -0.088, 0.030, 0.046, 0.054,
        M("GunRubber"), group="attach_quiver")
    for qx in (0.230, 0.370):
        box("quiver_bracket", qx, -0.062, 0.018, 0.030, 0.040,
            M("GunMetalDark"), group="attach_quiver")
        screw_torx(qx, -0.088, -0.027, 0.0035, "attach_quiver")
    decal("made", 0.300, -0.088, 0.080, 0.014, -0.0270,
          group="attach_quiver", atlas="cb")
    for i, dy in enumerate((-0.016, 0.0, 0.016)):
        cyl_x("quiver_bolt", 0.20, 0.40, 0.0032, M("GunMetalDark"),
              cz=-0.088, cy=dy, group="attach_quiver", verts=10)
        box("quiver_vane", 0.215, -0.088, 0.040, 0.016, 0.002,
            M("GunShellRed"), group="attach_quiver", cy=dy,
            bevel=0.0003)
    # folding stirrup: arms + bar + grip ribs
    for sy in (0.045, -0.045):
        cyl_x("stirrup_arm", 0.735, 0.805, 0.0055, M("GunMetalDark"),
              cz=-0.038, cy=sy, verts=12)
    cyl_y("stirrup_bar", 0.805, -0.038, 0.0055, 0.100,
          M("GunMetalDark"), verts=12)
    for i in range(5):
        cyl_y("stirrup_rib", 0.805, -0.038, 0.0068, 0.006,
              M("GunRubber"), cy=-0.032 + i * 0.016, verts=10)  # HR2 guard station funding -40
    scope(0.42, 0.042, 0.20, 0.018, "attach_scope_4x")
    return "gun_crossbow_world.glb"


# ---- PAN melee (cast iron skillet: sloped wall, riveted handle) ----
# Child AB detail/texture: cast-iron tex, seasoned inner floor, rim
# lip, helper handle opposite, 2 rivets, hanging hole.
def build_pan():
    # CI BZ: cast-iron shared PBR, rim roll, seasoned floor rings,
    # tapered handle + domed rivets, helper handle. AABB exact
    # (0.005..0.512 x, rim r 0.148+0.006).
    clear(); setup_mats()
    cast_tex = make_tex("tex_castiron", (0.055, 0.055, 0.06), 0.45, rough_base=0.80)
    mat("GunCastIron", None, 0.80, 0.35, cast_tex)
    mat("GunSeasoned", None, 0.42, 0.25, cast_tex)  # same shared set
    bpy.ops.mesh.primitive_cone_add(vertices=64, radius1=0.118,
        radius2=0.148, depth=0.045, location=(0.34, 0, 0.008))
    finish(bpy.context.active_object, M("GunCastIron"), "body", 0)
    cyl_z("pan_floor", 0.34, 0.024, 0.032, 0.132, M("GunSeasoned"),
          verts=64)
    for rr in (0.045, 0.080, 0.112):  # seasoned wear rings floor par
        bpy.ops.mesh.primitive_torus_add(major_radius=rr,
            minor_radius=0.0018, major_segments=48, minor_segments=6,
            location=(0.34, 0, 0.0325))
        finish(bpy.context.active_object, M("GunCastIron"), "body", 0)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.146,
        minor_radius=0.006, major_segments=64, minor_segments=10,
        location=(0.34, 0, 0.032))
    finish(bpy.context.active_object, M("GunCastIron"), "body", 0)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.147,
        minor_radius=0.0022, major_segments=64, minor_segments=6,
        location=(0.34, 0, 0.037))
    finish(bpy.context.active_object, M("GunSteelBright"), "body", 0)
    cyl_z("pan_base_ring", 0.34, -0.016, -0.010, 0.105,
          M("GunCastIron"), verts=48)
    cyl_z("pan_base_recess", 0.34, -0.017, -0.014, 0.082,
          M("GunDetailDark"), verts=48)
    # tapered handle loft-ish prism + centre rib + hanging hole rim
    prism("handle", [(0.005, 0.016), (0.060, 0.020), (0.160, 0.023),
                     (0.218, 0.024), (0.228, 0.002), (0.160, -0.004),
                     (0.060, -0.006), (0.020, -0.006)], 0.036,
          M("GunCastIron"), bevel=0.004)
    box("handle_rib", 0.115, 0.018, 0.170, 0.007, 0.014,
        M("GunCastIron"))
    for i in range(4):  # handle grip grooves
        box("handle_groove", 0.055 + i * 0.028, 0.020, 0.006, 0.006,
            0.030, M("GunDetailDark"), bevel=0.001)
    cyl_z("hang_hole", 0.028, -0.008, 0.022, 0.010, M("GunRubber"),
          verts=18)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.011,
        minor_radius=0.0025, major_segments=20, minor_segments=6,
        location=(0.028, 0, 0.018))
    finish(bpy.context.active_object, M("GunSteelBright"), "body", 0)
    for rx in (0.185, 0.210):  # domed rivets handle->wall
        cyl_z("rivet", rx, 0.018, 0.026, 0.007, M("GunSteelBright"),
              verts=16)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8,
            radius=0.0075, location=(rx, 0, 0.026))
        o = bpy.context.active_object
        o.name = "rivet_dome"
        o.scale = (1.0, 1.0, 0.55)
        bpy.ops.object.transform_apply(location=False, rotation=False,
                                       scale=True)
        finish(o, M("GunSteelBright"), "body", 0)
    prism("helper", [(0.478, 0.020), (0.512, 0.016), (0.512, 0.000),
                     (0.480, -0.002)], 0.030, M("GunCastIron"), bevel=0.003)
    cyl_z("helper_hole", 0.500, -0.004, 0.020, 0.007, M("GunRubber"),
          verts=16)
    return "gun_pan_world.glb"

# ---- MACHETE melee (clip point, fuller, wood scales + rivets) ----
def build_machete():
    # CI BZ: blade shared PBR, grind bevel, fuller recess dono taraf,
    # loft guard, scale recess, domed brass rivets, lanyard tube.
    clear(); setup_mats()
    steel_tex = make_tex("tex_blade", (0.34, 0.36, 0.39), 0.30, rough_base=0.34)
    mat("GunBladeSteel", None, 0.34, 0.9, steel_tex)
    prism("blade", [(0.145, -0.030), (0.340, -0.027), (0.500, -0.024),
                    (0.565, -0.002), (0.595, 0.010), (0.560, 0.040),
                    (0.430, 0.048), (0.150, 0.040)], 0.006,
          M("GunBladeSteel"), bevel=0.0015)
    prism("edge", [(0.155, -0.036), (0.500, -0.030), (0.595, 0.008),
                   (0.500, -0.018), (0.155, -0.024)], 0.004,
          M("GunSteelBright"), bevel=0.001)
    prism("grind", [(0.155, -0.024), (0.500, -0.018), (0.580, 0.006),
                    (0.500, -0.006), (0.155, -0.012)], 0.0065,
          M("GunMetalMid"), bevel=0.0008)
    for sy in (0.0038, -0.0038):  # fuller recess dono faces
        box("fuller", 0.320, 0.014, 0.300, 0.008, 0.0016,
            M("GunDetailDark"), cy=sy, rot_y=0.02, bevel=0.0008)
        box("fuller_lip", 0.320, 0.020, 0.300, 0.002, 0.0016,
            M("GunSteelBright"), cy=sy, rot_y=0.02, bevel=0.0005)
    decal("made", 0.240, 0.028, 0.070, 0.013, -0.0042, atlas="cb")
    box("ricasso", 0.152, 0.004, 0.018, 0.072, 0.009, M("GunMetalMid"))
    loft_z("guard", [(-0.041, 0.138, 0.009, 0.011),
                     (0.004, 0.138, 0.010, 0.012),
                     (0.049, 0.138, 0.009, 0.011)], M("GunMetalDark"))
    box("tang", 0.070, 0.004, 0.130, 0.034, 0.026, M("GunMetalDark"))
    for sy in (0.016, -0.016):  # wood scales + recess frame
        prism("scale", [(0.012, 0.024), (0.128, 0.026), (0.130, -0.018),
                        (0.014, -0.020)], 0.006, M("GunWood"), cy=sy,
              bevel=0.002)
        recess_panel(0.070, 0.003, 0.088, 0.030, sy + (0.0035 if sy > 0 else -0.0035),
                     inner=M("GunWood"), frame=M("GunWood"))
    for rx in (0.035, 0.070, 0.105):
        pin_domed(rx, 0.004, 0.019, 0.0055)
        # brass washers rivet ke gird (pin steel, washer brass)
        for sy in (0.0195, -0.0195):
            cyl_y("rivet_washer", rx, 0.004, 0.008, 0.002, M("GunBrass"),
                  cy=sy, verts=16)
    cyl_y("lanyard_tube", 0.018, 0.004, 0.006, 0.042, M("GunBrass"), verts=14)
    cyl_y("lanyard_hole", 0.018, 0.004, 0.004, 0.044, M("GunRubber"), verts=12)
    loft_z("pommel", [(-0.020, 0.006, 0.008, 0.017),
                      (0.004, 0.006, 0.009, 0.018),
                      (0.028, 0.006, 0.008, 0.017)], M("GunMetalDark"))
    return "gun_machete_world.glb"


# ---- CROWBAR melee (0.60 m, worn red hex bar + claw fork) ----
def build_crowbar():
    # CI BZ: red shared PBR, hex shaft, paint chips, rubber grip ribs,
    # tapered chisel, curved claw arc + tapered fork prongs.
    clear(); setup_mats()
    red_tex = make_tex("tex_crowbar_red", (0.40, 0.055, 0.04), 0.5, rough_base=0.48)
    mat("GunCrowbarRed", None, 0.48, 0.55, red_tex)
    cyl_x("shaft", 0.05, 0.50, 0.0135, M("GunCrowbarRed"), verts=6)
    cyl_x("grip", 0.015, 0.155, 0.0165, M("GunRubber"), verts=20)
    for i in range(6):
        cyl_x("grip_rib", 0.028 + i * 0.021, 0.034 + i * 0.021, 0.0178,
              M("GunDetailDark"), verts=20)
    cyl_x("grip_cap", 0.008, 0.018, 0.0175, M("GunCrowbarRed"), verts=20)
    for i in range(8):  # paint chips: bare steel flecks shaft par
        cyl_x("chip", 0.185 + i * 0.038, 0.191 + i * 0.038, 0.0140,
              M("GunSteelBright"), verts=6)
    prism("chisel", [(-0.035, -0.004), (-0.010, -0.010), (0.02, -0.013),
                     (0.02, 0.013), (-0.010, 0.010), (-0.035, 0.004)],
          0.020, M("GunSteelBright"), bevel=0.0015)
    box("chisel_edge", -0.034, 0.0, 0.004, 0.009, 0.021,
        M("GunMetalMid"), bevel=0.0008)
    # curved claw: arc segments shaft se fork tak
    claw_pts = [(0.495, 0.000), (0.525, -0.014), (0.545, -0.038),
                (0.556, -0.066), (0.560, -0.092)]
    for i in range(len(claw_pts) - 1):
        (x1, z1), (x2, z2) = claw_pts[i], claw_pts[i + 1]
        ang = math.atan2(z2 - z1, x2 - x1)
        seg_len = math.hypot(x2 - x1, z2 - z1) + 0.012
        box("claw", (x1 + x2) / 2, (z1 + z2) / 2, seg_len,
            0.025 - i * 0.002, 0.026 - i * 0.002, M("GunCrowbarRed"),
            rot_y=-ang, bevel=0.003)
    for side in (-1, 1):  # tapered fork prongs, V notch darmiyan
        prism("fork", [(0.548, -0.078), (0.560, -0.104), (0.572, -0.112),
                       (0.566, -0.088), (0.556, -0.072)],
              0.010, M("GunSteelBright"), cy=side * 0.011, bevel=0.0015)
    return "gun_crowbar_world.glb"

# ---- SICKLE melee (serrated inner edge + wood handle) ----
def build_sickle():
    # CI BZ: tapered arc blade (28 stations), edge bevel, arc fuller,
    # fine teeth, turned loft handle, knurled brass ferrule, domed cap.
    clear(); setup_mats()
    steel_tex = make_tex("tex_blade", (0.34, 0.36, 0.39), 0.30, rough_base=0.34)
    mat("GunBladeSteel", None, 0.34, 0.9, steel_tex)
    loft_x("handle", [(0.000, 0.0, 0.017, 0.017),
                      (0.030, 0.0, 0.015, 0.015),
                      (0.070, 0.0, 0.0165, 0.0165),
                      (0.110, 0.0, 0.015, 0.015),
                      (0.150, 0.0, 0.016, 0.016)], M("GunWood"),
           seg=20, exp=0.95)
    for i in range(4):  # turned grooves
        cyl_x("handle_groove", 0.025 + i * 0.032, 0.030 + i * 0.032,
              0.0168, M("GunBakelite"), verts=20)
    cyl_x("pommel", -0.008, 0.008, 0.019, M("GunMetalDark"), verts=20)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=10,
        radius=0.017, location=(-0.008, 0, 0))
    o = bpy.context.active_object
    o.name = "pommel_dome"
    o.scale = (0.55, 1.0, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(o, M("GunMetalDark"), "body", 0)
    cyl_x("ferrule", 0.145, 0.175, 0.018, M("GunBrass"), verts=20)
    knurl_ring_x(0.160, 0.0185, n=16, w=0.014)
    pin_domed(0.160, 0.0, 0.016, 0.004)
    cx, cz = 0.32, 0.10
    def arc_t(r0, r1, a0, a1, n=28):
        # tapered arc: radius a0 par r0, a1 par r1 (tip patla)
        return [(cx + (r0 + (r1 - r0) * i / n) *
                 math.cos(math.radians(a0 + (a1 - a0) * i / n)),
                 cz + (r0 + (r1 - r0) * i / n) *
                 math.sin(math.radians(a0 + (a1 - a0) * i / n)))
                for i in range(n + 1)]
    outer = arc_t(0.212, 0.208, 218, 18)
    inner = arc_t(0.160, 0.164, 18, 218)
    prism("blade", outer + inner, 0.005, M("GunBladeSteel"), bevel=0.0012)
    edge = arc_t(0.176, 0.172, 30, 205) + arc_t(0.164, 0.162, 205, 30)
    prism("edge", edge, 0.0035, M("GunSteelBright"), bevel=0.0008)
    fuller = arc_t(0.192, 0.182, 40, 200) + arc_t(0.186, 0.176, 200, 40)
    prism("fuller", fuller, 0.0058, M("GunMetalMid"), bevel=0.0006)
    for i in range(22):  # serration teeth inner edge par
        a = math.radians(32 + i * 8.2)
        tx, tz = cx + 0.161 * math.cos(a), cz + 0.161 * math.sin(a)
        box("tooth", tx, tz, 0.007, 0.007, 0.004, M("GunSteelBright"),
            rot_y=-a, bevel=0.0005)
    box("tang", 0.175, -0.012, 0.045, 0.034, 0.010, M("GunMetalDark"), rot_y=-0.35)
    screw_torx(0.182, -0.006, -0.006, 0.0035)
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
