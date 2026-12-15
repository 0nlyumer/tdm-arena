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
    tan_tex = make_tex("tex_tan", (0.42, 0.33, 0.20), 0.22, rough_base=0.78)
    walnut_tex = make_tex("tex_walnut", (0.235, 0.115, 0.052), 0.2, wood=True, rough_base=0.50)
    mat("GunTan", None, 0.8, 0.0, tan_tex)
    tan_light = make_tex("tex_tan_light", (0.50, 0.40, 0.25), 0.20, rough_base=0.76)
    mat("GunTanLight", None, 0.78, 0.0, tan_light)
    nickel_tex = make_tex("tex_nickel", (0.42, 0.43, 0.45), 0.16,
                          rough_base=0.34)  # CG engraved nickel PBR
    mat("GunNickel", None, 0.38, 0.85, nickel_tex)
    tan_dark = make_tex("tex_tan_dark", (0.15, 0.11, 0.06), 0.20, rough_base=0.80)
    mat("GunTanDark", None, 0.82, 0.0, tan_dark)  # CC flat slab khatam
    mat("GunWalnut", None, 0.54, 0.0, walnut_tex)  # AV oiled walnut
    mat("GunBrass", (0.45, 0.32, 0.10), 0.35, 0.85)
    mat("GunShellRed", (0.42, 0.05, 0.04), 0.55, 0.0)

def scope(cx, rail_z, length, r_tube, r_obj, group):
    """CM: v37 scope CI detail par (pehle simple tube tha) — objective
    bell loft, lens depth, eyecup ribs, mag knurl, turret knurl+cap,
    windage caps, parallax, ring torx, decal. Extents pehle exact:
    x cx-L/2-0.018 .. cx+L/2+0.010, top cz+r_tube+0.018, width 0.052."""
    cz = rail_z + 0.032
    top = cz + r_tube + 0.018
    cyl_x_open("scope_tube", cx - length / 2, cx + length / 2, r_tube,
          M("GunMetalDark"), group, cz=cz, verts=24)  # FR inner-ring seg24 funding -8
    loft_x("scope_obj", [(cx + length / 2 - 0.045, cz, r_tube * 0.99, r_tube * 0.99),  # DW bell rear tube andar tuck
                         (cx + length / 2 - 0.018, cz, r_obj * 0.92, r_obj * 0.92),
                         (cx + length / 2 + 0.002, cz, r_obj, r_obj)],
           M("GunMetalDark"), group, seg=28, exp=0.98, caps="none")  # DS bell caps chhupay, sleeve funding
    cyl_x_open("scope_obj_ring", cx + length / 2 + 0.002, cx + length / 2 + 0.008,
          r_obj, M("GunBandTex"), group, cz=cz, verts=28)  # EH obj ring textured matte grey rim khatam
    cyl_x_open("scope_obj_sleeve", cx + length / 2 + 0.002, cx + length / 2 + 0.008,
          r_obj * 0.965, M("GunDetailDark"), group, cz=cz, verts=20)  # FR inner-ring seg24 funding -16, tunnel dark
    cyl_x_cap1("scope_lens_recess", cx + length / 2 + 0.004, cx + length / 2 + 0.009,
          r_obj * 0.88, M("GunDetailDark"), group, cz=cz, verts=28, cap_at="x2")  # DS sirf visible cap
    # DB objective convex lens, seg18 loft -4 tris, extent exact
    loft_x("scope_lens", [(cx + length / 2 + 0.006, cz, r_obj * 0.78, r_obj * 0.78),
                          (cx + length / 2 + 0.0082, cz, r_obj * 0.80, r_obj * 0.80),
                          (cx + length / 2 + 0.010, cz, r_obj * 0.62, r_obj * 0.62)],
           M("GunLensDark"), group, seg=20, exp=0.98)  # DN lens seg
    lens_glint(cx + length / 2 + 0.010, cz, r_obj * 0.80, group)  # DD
    # DY eyecup open (z-fight speckle khatam), rear lens recessed,
    # cap bachat se verts wapas net 0 (attach jaisa)
    cyl_x_open("scope_eye", cx - length / 2 - 0.018, cx - length / 2 + 0.012,
          r_tube * 1.25, M("GunEyecup"), group, cz=cz, verts=24)
    for i in range(3):
        xx = cx - length / 2 - 0.014 + i * 0.009
        cyl_x("scope_eye_rib", xx, xx + 0.0035, r_tube * 1.30,
              M("GunBandMatte"), group, cz=cz, verts=18)  # EF rib flat grey khatam + dome funding
    scope_rear_lens(cx - length / 2 - 0.014, cx - length / 2 - 0.011,
          r_tube * 0.95, group, cz=cz)  # EB convex + inner ring
    knurl_ring_x(cx - length / 2 + 0.028, r_tube * 1.14, group, cz=cz,
                 n=18, w=0.014, verts=24)  # DY mag base verts wapas
    cyl_z_open("scope_turret", cx, cz + r_tube - 0.004, top - 0.003, 0.013,
          M("GunMetalMid"), group, verts=20)  # DW knurl dhaka funding
    for i in range(16):
        a = i * math.pi / 8
        box("scope_turret_knurl", cx + math.cos(a) * 0.0135,
            (cz + r_tube + top) / 2 - 0.002, 0.0028, 0.013, 0.0028,
            M("GunMetalDark"), group, cy=math.sin(a) * 0.0135, bevel=0)
    cyl_z_cap1("scope_turret_cap", cx, top - 0.003, top - 0.0002, 0.010,
          M("GunMetalKnob"), group, verts=20)  # DY verts wapas  # DW neechay cap chhupa funding
    turret_tick(cx, top, group)  # ED coplanar z-fight khatam
    cyl_y_open("scope_wind", cx, cz, 0.012, 0.046, M("GunMetalMid"), group, verts=11)  # DY verts wapas  # DW funding
    for sy in (0.023, -0.023):
        knob_y("scope_wind_cap", cx, cz, 0.0135, 0.006, M("GunMetalKnob"),
              group, cy=sy)  # DS knurl daant + bevel step, flat disc khatam
    knob_y("scope_parallax", cx, cz, 0.012, 0.012,
          M("GunMetalKnob"), group, cy=0.020)  # DS far-side only, knurl, layered read bara
    # DW front ring bell slope se hata kar seedhi tube par (scallop)
    for mx in (cx - length * 0.30,
               cx + min(length * 0.30, length / 2 - 0.055)):
        box("scope_mount", mx, rail_z + 0.010, 0.020, 0.024, 0.034,
            M("GunMetalDark"), group)
        cyl_x("scope_ring", mx - 0.008, mx + 0.008, r_tube + 0.004,
              M("GunBandTex"), group, cz=cz, verts=24)  # EH band textured silver arc khatam
        box("scope_ring_base", mx, rail_z + 0.002, 0.026, 0.006, 0.040,
            M("GunMetalMid"), group)
        for sy in (0.018, -0.018):
            screw_torx(mx, rail_z + 0.010, sy, 0.0032, group)
    decal("made", cx - length * 0.165, cz, min(0.044, length * 0.16), 0.009,
          -(r_tube + 0.0012), group, atlas="cb")

# ================= FALCON (SCAR-L proportions, 0.89 m) =================
# Child AB: real SCAR FDE is famously TWO-TONE (light upper, darker
# lower/stock) -- that mismatch IS the identity. Plus upper screw row,
# gas regulator, ambi controls, rail covers.
def build_falcon():
    clear(); setup37()
    # folding "boot" stock: CC loft gol cross-section (prism slab khatam),
    # cheek swell hw bump se, cheek riser bhi loft
    loft_x("stock", [(0.018, -0.024, 0.062, 0.022),
                     (0.070, -0.022, 0.060, 0.0235),
                     (0.120, -0.010, 0.042, 0.022),
                     (0.180, -0.006, 0.038, 0.021),
                     (0.246, 0.002, 0.020, 0.020)], M("GunTan"))  # boot notch
    loft_x("cheek_riser", [(0.022, 0.044, 0.016, 0.0235),
                           (0.100, 0.048, 0.014, 0.025),
                           (0.165, 0.046, 0.013, 0.024),
                           (0.205, 0.038, 0.008, 0.020)], M("GunTanDark"))
    box("buttpad", 0.014, -0.024, 0.016, 0.132, 0.047, M("GunRubber"), rot_y=0.06)
    box("stock_hinge", 0.248, 0.012, 0.030, 0.078, 0.054, M("GunMetalDark"))
    for sy in (0.0275, -0.0275):  # hinge recess dono taraf
        recess_panel(0.248, 0.000, 0.020, 0.040, sy)
    pin_domed(0.248, 0.030, 0.027, 0.009)
    box("stock_latch", 0.228, -0.018, 0.040, 0.013, 0.020, M("GunTanDark"), rot_y=0.2)
    # boxy monolithic upper receiver + lower (tan, dark controls)
    # GO upper slab box -> tapered loft (rear/front patla, beech
    # height/width exact, top rail seat exact)
    # HR receiver-solid root cause: tan satah port par 28.0 flat thi,
    # cavity floor 28.1 se gehra ja hi nahi sakta tha (lip se 2.9mm).
    # Port range mein upper loft hw 28.0->26.2 machined dip (dono
    # taraf symmetric, ramp 10mm), floor/carrier andar ja sakte hain.
    # +4 station seg20 = +160 tris, funding barrel/brake/screw/stem.
    loft_x("upper", [(0.248, 0.038, 0.030, 0.024),
                     (0.300, 0.038, 0.036, 0.028),
                     (0.415, 0.038, 0.036, 0.028),
                     (0.425, 0.038, 0.036, 0.0254),
                     (0.485, 0.038, 0.036, 0.0254),  # HU dip 26.2->25.4 floor/carrier aur gehra, station/tris/AABB wahi, boolean nahi
                     (0.495, 0.038, 0.036, 0.028),
                     (0.620, 0.038, 0.036, 0.028),
                     (0.702, 0.038, 0.031, 0.025)],
           M("GunTanLight"), seg=20, exp=0.50)  # GO tri exact
    # GQ lower slab box -> tapered gol loft (beech height/width exact)
    loft_x("lower", [(0.298, -0.018, 0.024, 0.021),
                     (0.345, -0.018, 0.031, 0.025),
                     (0.465, -0.018, 0.031, 0.025),
                     (0.512, -0.018, 0.025, 0.022)],
           M("GunTan"), seg=16, exp=0.50)  # GQ tri exact funding knob
    prism("magwell", [(0.410, -0.038), (0.492, -0.038), (0.500, -0.095),
                      (0.424, -0.098)], 0.042, M("GunTanDark"))
    # CC receiver recess dono taraf (bara tan slab khatam) + eject frame
    for sy in (0.0285, -0.0285):
        # HH2 hornet wala masla: panel x270-420 port (419-491) ke
        # left hisay ko dhakta tha. Panel chhota, port clear.
        recess_panel(0.325, 0.038, 0.110, 0.042, sy,
                     inner=M("GunTanDark"), frame=M("GunTanLight"))
    for sy in (0.0255, -0.0255):
        recess_panel(0.365, -0.018, 0.140, 0.038, sy,
                     inner=M("GunTanDark"), frame=M("GunTan"))
    recess_panel(0.455, 0.042, 0.080, 0.028, -0.0285,
                 inner=M("GunDetailDark"), frame=M("GunTanDark"),
                 open_port=True)  # GW
    # HM tan band root cause: upper hw28.0 = carrier face 28.0 flush,
    # cavity back outer 27.7 tan receiver face ke PEECHAY chhupa —
    # carrier ke gird tan floor band (port tan_frac .404). Carrier
    # 1.3mm bahar (face 29.3, lip 31 se recessed), back plate bahar
    # (outer 28.6, receiver se agey, carrier se 0.7 peechay) — kaala
    # cavity floor har taraf, AABB lip hi extent hai.
    # HO depth: HM floor lip se sirf 2.4mm peechay thi. Floor outer
    # 28.6->28.1 (tan receiver 28.0 se phir bhi agey), carrier face
    # 29.3->28.4 (lip 31 se 2.6 recessed, floor se 0.3 agey).
    # HR dip ke baad floor outer 28.1->26.7 (tan dip 26.2 se agey,
    # lip 31 se 4.3 gehra), carrier face 28.4->27.1 (lip se 3.9).
    eject_open(0.455, 0.042, 0.072, 0.024, -0.029, back_off=0.0046)  # HU floor outer 26.7->25.9 lip31 se 5.1 gehra (tan dip25.4 se agey plate dhakti hai)
    # GK eject silver plate cover se proud thi (midgrey .574) — ab
    # cover face se recessed, dark carrier steel, wear strip nahi.
    bolt_flat(0.455, 0.042, 0.044, 0.0089, -0.0287)  # HU carrier face 27.1->26.7 lip se 4.3 gehra, floor se 0.8 agey
    decal("falcon_name", 0.345, 0.038, 0.125, 0.015, -0.0305, atlas="cb")  # selector se nahi chhupta
    decal("falcon_cal", 0.345, 0.038, 0.085, 0.013, 0.0305, atlas="cb")
    decal("serial", 0.465, -0.018, 0.070, 0.011, 0.0275, atlas="cb")
    for sy in (0.0275, -0.0275):
        decal("falcon_sel", 0.335, -0.042, 0.070, 0.010, sy, atlas="cb")
    cyl_y("selector", 0.335, -0.020, 0.010, 0.058, M("GunMetalDark"))
    box("selector_lever", 0.322, -0.020, 0.036, 0.010, 0.007, M("GunMetalDark"), cy=-0.031)
    box("mag_release", 0.498, -0.018, 0.018, 0.022, 0.009, M("GunMetalDark"), cy=-0.028)
    box("bolt_release", 0.405, 0.006, 0.014, 0.034, 0.007, M("GunMetalDark"), cy=-0.028)
    # large reciprocating charging-handle knob (side tell)
    cyl_y("charging_stem", 0.585, 0.034, 0.007, 0.040, M("GunMetalDark"), cy=-0.040, verts=12)  # HR dip funding -12
    # CC gol charging knob (flat disc khatam)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=13, ring_count=11,  # GQ lower loft funding -20
        radius=0.015, location=(0.585, -0.062, 0.034))
    knob = bpy.context.active_object; knob.name = "charging_knob"
    knob.scale = (1.0, 0.92, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(knob, M("GunPolymer"), "body", 0)
    # grip + trigger: CC loft palm swell
    loft_z("grip", [(-0.038, 0.323, 0.021, 0.0175),
                    (-0.080, 0.312, 0.022, 0.0185),
                    (-0.120, 0.300, 0.021, 0.018),
                    (-0.148, 0.290, 0.021, 0.0175)], M("GunPolymer"))
    for sy in (0.0185, -0.0185):  # grip recess panels
        recess_panel(0.308, -0.095, 0.026, 0.070, sy,
                     inner=M("GunRecessInner"), frame=M("GunPolymer"))
    box("grip_cap", 0.301, -0.145, 0.046, 0.010, 0.037, M("GunRubber"), rot_y=-0.28)
    trigger_group(0.350, 0.408, -0.050, -0.090)
    # short railed handguard: CC loft (box slab khatam) + vent holes
    loft_x("handguard", [(0.552, 0.018, 0.038, 0.029),
                         (0.590, 0.018, 0.041, 0.031),
                         (0.700, 0.018, 0.041, 0.031),
                         (0.728, 0.018, 0.036, 0.028)],
           M("GunTanLight"), exp=0.55)
    for sy in (0.0315, -0.0315):
        for i in range(5):
            vent_hole(0.585 + i * 0.027, 0.048, sy, 0.005)
    for i in range(6):
        x = 0.575 + i * 0.027
        box("hg_side_rail", x, 0.012, 0.010, 0.052, 0.008, M("GunTanDark"), cy=0.034, bevel=0.001)
        box("hg_side_rail", x, 0.012, 0.010, 0.052, 0.008, M("GunTanDark"), cy=-0.034, bevel=0.001)
        box("hg_bot_rail", x, -0.028, 0.010, 0.011, 0.034, M("GunTanDark"), bevel=0.001)
    # uninterrupted top rail: CC asal picatinny profile + rail numbers
    picatinny(0.255, 0.725, 0.081, material=M("GunTanDark"))
    decal("rail_num", 0.490, 0.0825, 0.200, 0.007, -0.0175, atlas="cb")
    # barrel, gas block + tall flip front sight, rear flip sight, muzzle brake
    cyl_x("barrel", 0.715, 0.862, 0.011, M("GunMetalDark"), verts=17)  # HR dip funding -24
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
              M("GunMetalMid"), verts=13)  # HR dip funding -60
    # upper receiver screw row + ejection cover + brass deflector
    for sy in (0.029, -0.029):
        for sx in (0.300, 0.410, 0.520, 0.630):
            cyl_y("upper_screw", sx, 0.058, 0.005, 0.004,
                  M("GunMetalDark"), cy=sy, verts=8)  # HR dip funding -64
    # HB measured: cover plate 78x26 outer -31 carrier face -30 ke
    # SAAMNE thi — GX flat carrier pura dhaka, port khaali slab.
    # Wahi box ab port ke oopar hinge rail strip, carrier khula.
    box("eject_cover", 0.455, 0.0585, 0.078, 0.005, 0.003,
        M("GunTanDark"), cy=-0.0295)
    # HM deflector port ke left kinare (419) par overlap tha —
    # peechay khiska, asal jagah port ke peechay hai, tris wahi
    prism("deflector", [(0.388, 0.030), (0.408, 0.042), (0.406, 0.056),
                        (0.388, 0.056)],
          0.008, M("GunTanDark"), cy=-0.028, bevel=0)  # GO triangle fold khatam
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
    loft_z("foregrip", [(-0.020, 0.636, 0.018, 0.0165),
                        (-0.070, 0.634, 0.019, 0.0175),
                        (-0.128, 0.632, 0.018, 0.0165)],
           M("GunPolymer"), group="attach_foregrip")
    laser(0.700, 0.012, -0.044)
    return "gun_scarl_world.glb"

# ================= MARKSMAN (Kar98 proportions, 1.11 m) =================
def build_marksman():
    clear(); setup37()
    # full-length wood stock: dropped butt, straight wrist, fore-stock to
    # near the muzzle. NO pistol grip, NO protruding magazine.
    # CC loft walnut stock: cheek swell cross-section mein, panel edge/
    # groove lines khatam (BW marksman gap)
    loft_x("stock", [(0.012, -0.062, 0.066, 0.022),
                     (0.100, -0.058, 0.056, 0.0235),
                     (0.200, -0.044, 0.040, 0.022),
                     (0.260, -0.045, 0.038, 0.021),
                     (0.315, -0.056, 0.040, 0.020),
                     (0.400, -0.044, 0.032, 0.020),
                     (0.600, -0.039, 0.027, 0.019),
                     (0.800, -0.027, 0.023, 0.018),
                     (0.895, -0.025, 0.021, 0.017),
                     (0.928, -0.033, 0.013, 0.014)], M("GunWalnut"))
    box("buttplate", 0.006, -0.062, 0.012, 0.140, 0.046, M("GunMetalDark"), rot_y=0.05)
    for sy in (0.0235, -0.0235):  # sling slot recess dono taraf
        recess_panel(0.150, -0.062, 0.042, 0.009, sy)
    for sy in (0.0215, -0.0215):  # wrist checkering panels
        # GD diamond pointed-end field (rectangular recess + ribs
        # grille parhta tha); FU checker-inner/walnut-frame barqarar
        # GG carve: flat checker plate (lum_sd 13.3) -> 3-strip depth
        diamond_panel(0.285, -0.052, 0.072, 0.042, sy, carve=True,
                      inner=M("GunWalnutChecker"))  # GX asal checker normal, walnut base
    # GX wrist checker asal diagonal grooves: GW border+inner dono
    # GunWalnutDark honay se carve strips dono layers par theen
    # (160 tris); ab inner alag checker material, wohi tris groove
    # geometry par (6 box/side = 144) + barrel seg wapas (16).
    for sy in (0.0230, -0.0230):
        for gx in (0.268, 0.285, 0.302):
            for gr in (0.6, -0.6):
                box("checker_groove", gx, -0.052, 0.018, 0.0012,
                    0.0016, M("GunWalnutDark"), cy=sy, rot_y=gr,
                    bevel=0)  # GX2 bare X laces thay, chhotay/naram
    for sy in (0.0188, -0.0188):  # GD forend checkering dono taraf
        diamond_panel(0.680, -0.038, 0.170, 0.028, sy, carve=True,
                      inner=M("GunWalnutChecker"))  # GX checker normal
    # GF forend grasping groove + handguard longitudinal groove:
    # handguard/forend smooth tube tha (edge_frac 0.0273/0.0192),
    # asal Kar98 forend par lambi finger groove hoti hai. Walnut-dark
    # saaya, plate nahi. 2 hex prism (40) + 4 bevel-0 box (48) =
    # 88 tris, funding bolt knob sphere seg neeche.
    # GG groove nok-daar tha (tip height 21px vs centre 37px) — ab
    # 12-pt capsule, gol blunt siron (asal finger groove). +24/side.
    # GI groove flat dark plate thi (row lum 17 har row, concave
    # shading zero) — ab walnut concave channel grid: kinare stock
    # satah par, darmiyan 2mm gehra, siron par capsule taper.
    # 10x3 grid=60 tris/side (prism 36 thi), funding hood/knob seg.
    for sy in (0.0195, -0.0195):
        _s = 1.0 if sy > 0 else -1.0
        _verts, _faces = [], []
        # GK tip light point (maxlum 181): taper sirf 4.5mm tha, tip
        # face tez slant par roshni pakarta tha. Ab 12mm ellipse taper,
        # nonuniform stations, kinara+depth dono stock satah mein fade.
        for _j in range(4):
            _t = -1.0 + 2.0 * _j / 3
            for _off in (-0.039, -0.036, -0.031, -0.024, -0.014, 0.0,
                         0.014, 0.024, 0.031, 0.036, 0.039):
                _x = 0.5465 + _off
                _dx = max(abs(_off) - 0.027, 0.0)
                _fade = math.sqrt(max(1.0 - (_dx / 0.012) ** 2, 0.0))
                _hh = 0.0045 * (0.18 + 0.82 * _fade)
                _depth = (1.0 - _t * _t) * _fade
                _verts.append((_x, sy + _s * (
                    0.0008 * _fade - 0.0003 * (1.0 - _fade)
                    - 0.0020 * _depth), -0.038 + _t * _hh))
        for _j in range(3):
            for _i in range(10):
                _a = _j * 11 + _i
                _b, _c, _d = _a + 1, _a + 11, _a + 12
                _faces += [(_a, _b, _d), (_a, _d, _c)] if _s < 0 else \
                          [(_a, _d, _b), (_a, _c, _d)]
        _me = bpy.data.meshes.new("finger_groove")
        _me.from_pydata(_verts, [], _faces); _me.update()
        _o = bpy.data.objects.new("finger_groove", _me)
        bpy.context.collection.objects.link(_o)
        bpy.context.view_layer.objects.active = _o
        finish(_o, M("GunWalnut"), "body", 0)  # GI concave walnut
        box("hg_groove", 0.605, 0.006, 0.190, 0.0025, 0.0016,
            M("GunWalnutGroove"), cy=sy * 0.965, bevel=0)
        box("hg_groove", 0.795, 0.004, 0.170, 0.0025, 0.0016,
            M("GunWalnutGroove"), cy=sy * 0.882, bevel=0)
    decal("marksman_name", 0.150, -0.030, 0.130, 0.016, -0.0245, atlas="cb")
    decal("marksman_cal", 0.150, -0.030, 0.085, 0.014, 0.0245, atlas="cb")
    # receiver + barrel (600 mm) + stepped muzzle
    # GO receiver slab box -> tapered gol loft (ends patlay, beech
    # full height/width exact, top/bottom exact) silhouette asal
    # bolt-rifle receiver jaisi, flat diwaar khatam.
    loft_x("receiver", [(0.300, 0.008, 0.019, 0.019),
                        (0.340, 0.008, 0.026, 0.023),
                        (0.450, 0.008, 0.026, 0.023),
                        (0.490, 0.008, 0.020, 0.020)],
           M("GunMetalDark"), seg=18, exp=0.52)  # GO tri exact
    cyl_x("receiver_top", 0.305, 0.490, 0.020, M("GunMetalDark"),
          cz=0.030, verts=18)  # GI seg wapas
    # BN: ejection port visible side par (pehle far side tha) +
    # receiver stamped panel dono taraf + soft cheek swell
    # CC eject recess frame visible -Y + receiver recess dono taraf
    recess_panel(0.420, 0.016, 0.070, 0.022, -0.0235, open_port=True)  # GW
    eject_open(0.420, 0.016, 0.062, 0.019, -0.024)  # GX port bara (open 9->15.8mm)
    # GK eject silver plate (midgrey .505, recv .003): bolt port se
    # proud + bright wear = safed rectangle. Ab chhota, port andar
    # recessed, blued GunMetalMid, wear strip nahi. -12 funding neeche.
    # GO flat bolt plate slot+plus parhti thi -> gol bolt body
    # port andar recessed, curved satah par roshni gradient.
    bolt_flat(0.420, 0.016, 0.040, 0.0068, -0.0250)  # GX flat carrier
    box("extractor", 0.442, 0.019, 0.012, 0.004, 0.003,
        M("GunMetalMid"), cy=-0.0225, bevel=0.0005)  # HB carrier recess saath
    for sy in (0.0235, -0.0235):  # GO silver serial strip -> host dark
        recess_panel(0.395, -0.006, 0.150, 0.020, sy,
                     inner=M("GunMetalDark"), frame=M("GunMetalDark"))
    decal("serial", 0.395, -0.006, 0.075, 0.010, 0.0255, atlas="cb")
    for px in (0.330, 0.470):
        cyl_y("recv_pin", px, -0.006, 0.0035, 0.050, M("GunMetalMid"), verts=10)
    cyl_x("receiver_ring", 0.465, 0.495, 0.026, M("GunMetalDark"), cz=0.012, verts=18)  # GI4 exact
    cyl_x("barrel_rear", 0.480, 0.760, 0.0135, M("GunMetalDark"), cz=0.012, verts=17)  # GI4 exact
    cyl_x("barrel_front", 0.755, 1.095, 0.0095, M("GunMetalDark"), cz=0.012, verts=21)  # GX checker tri wapas
    cyl_x("muzzle", 1.088, 1.110, 0.013, M("GunMetalDark"), cz=0.012)
    # wood top handguard over most of the barrel
    loft_x("handguard", [(0.508, 0.014, 0.016, 0.018),
                         (0.650, 0.015, 0.015, 0.019),
                         (0.850, 0.012, 0.013, 0.017),
                         (0.905, 0.004, 0.008, 0.013)],
           M("GunWalnut"))  # CC gol top wood
    # two barrel bands (frame around stock + barrel)
    for bx, top, bot in [(0.625, 0.032, -0.062), (0.865, 0.028, -0.050)]:
        box("band_top", bx, top, 0.011, 0.006, 0.046, M("GunMetalDark"))
        box("band_bot", bx, bot, 0.011, 0.006, 0.046, M("GunMetalDark"))
        box("band_side", bx, (top + bot) / 2, 0.011, top - bot, 0.005,
            M("GunMetalDark"), cy=0.024)
        box("band_side", bx, (top + bot) / 2, 0.015, top - bot, 0.006,
            M("GunMetalDark"), cy=-0.024)
    for bx in (0.625, 0.865):  # CC band groove + sling loop
        box("band_groove", bx, -0.014, 0.004, 0.085, 0.052,
            M("GunDetailDark"), bevel=0.0005)
    # internal magazine: flush floorplate only, barely proud of the stock
    prism("floorplate", [(0.375, -0.058), (0.472, -0.058), (0.468, -0.078),
                         (0.382, -0.080)], 0.036, M("GunMetalDark"))
    for sx2 in (0.392, 0.455):  # BN floorplate screws
        cyl_z("floor_screw", sx2, -0.082, -0.074, 0.0035,
              M("GunMetalMid"), verts=10)
    for sy in (0.0185, -0.0185):  # CC floorplate recess dono taraf
        recess_panel(0.423, -0.068, 0.075, 0.012, sy)
    box("floor_latch", 0.465, -0.072, 0.012, 0.008, 0.020, M("GunMetalMid"))
    trigger_group(0.312, 0.372, -0.052, -0.092)
    # turned-down bolt handle with round knob (reload tell)
    cyl_x("bolt_body", 0.285, 0.360, 0.017, M("GunMetalMid"), cz=0.014, verts=16)
    box("bolt_shroud", 0.282, 0.014, 0.028, 0.040, 0.038, M("GunMetalDark"))
    cyl_y("bolt_stem", 0.330, 0.008, 0.006, 0.045, M("GunMetalMid"), cy=-0.038)
    cyl_z("bolt_drop", 0.330, -0.038, 0.006, 0.006, M("GunMetalMid"), cy=-0.058)
    # GM bolt knob ball bara tha (29mm) — 23mm teardrop, AABB y
    # extent wahi (-0.0693), stem tak pahuncha hua.
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=9,  # GO tri exact
                                         radius=0.0115, location=(0.330, -0.0601, -0.042))  # GM knob z extent wahi
    knob = bpy.context.active_object
    knob.name = "bolt_knob"
    knob.scale = (1.32, 0.80, 1.02)  # GQ gol ball -> lamba teardrop, y/z extent andar
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(knob, M("GunMetalMid"), "body", 0)  # CC gol flattened knob
    # tangent rear sight + hooded front sight
    box("rs_base", 0.515, 0.040, 0.055, 0.014, 0.034, M("GunMetalDark"))
    box("rs_leaf", 0.510, 0.050, 0.052, 0.007, 0.020, M("GunMetalMid"), rot_y=-0.16)
    box("fs_base", 1.035, 0.026, 0.034, 0.020, 0.028, M("GunMetalDark"))
    cyl_z("fs_post", 1.035, 0.030, 0.058, 0.003, M("GunMetalMid"))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.013, minor_radius=0.0028,
                                     major_segments=18, minor_segments=8,  # GM hood top AABB height wahi
                                     location=(1.035, 0, 0.048),
                                     rotation=(0, math.radians(90), 0))
    hood = bpy.context.active_object
    hood.name = "fs_hood"
    finish(hood, M("GunMetalDark"), "body", 0)
    prism("nose_cap", [(0.906, 0.006), (0.928, 0.002), (0.928, -0.040),
                       (0.906, -0.046)], 0.044, M("GunMetalDark"))
    box("bayonet_lug", 0.945, -0.016, 0.045, 0.012, 0.014, M("GunMetalDark"))
    cyl_y("stock_disc", 0.185, -0.058, 0.011, 0.047, M("GunMetalDark"), verts=16)
    cyl_y("disc_hole", 0.185, -0.058, 0.004, 0.049, M("GunRubber"), verts=5)  # GM bevel funding -20
    # scope mounts on receiver (bases stay with body) + long slim 4x scope.
    # Extended mag is INTERNAL: no attach_ext_mag mesh at all.
    for mx in (0.345, 0.455):  # GW scope-base slab -> tapered loft
        loft_x("scope_base", [(mx - 0.015, 0.040, 0.005, 0.014),
                              (mx, 0.040, 0.007, 0.018),
                              (mx + 0.015, 0.040, 0.005, 0.014)],
               M("GunMetalDark"), seg=6, exp=0.5)  # GW tri funding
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
    # CG loft walnut stock (prism slab khatam, wrist/grip swell gol)
    loft_x("stock", [(0.012, -0.062, 0.064, 0.023),
                     (0.090, -0.052, 0.052, 0.024),
                     (0.170, -0.038, 0.038, 0.023),
                     (0.225, -0.052, 0.058, 0.022),
                     (0.265, -0.058, 0.050, 0.021),
                     (0.300, -0.055, 0.028, 0.019)], M("GunWalnut"))
    box("buttpad", 0.007, -0.062, 0.014, 0.136, 0.048, M("GunRubber"), rot_y=0.05)
    for sy in (0.0225, -0.0225):  # wrist checkering recess dono taraf
        recess_panel(0.245, -0.070, 0.040, 0.048, sy,
                     inner=M("GunWalnut"), frame=M("GunWood"))
    decal("twin_name", 0.120, -0.035, 0.130, 0.016, -0.0255, atlas="cb")
    decal("twin_cal", 0.120, -0.035, 0.085, 0.014, 0.0255, atlas="cb")
    # break-action receiver: hinge pin, top lever, safety, fences
    box("receiver", 0.368, -0.002, 0.150, 0.080, 0.052, M("GunNickel"))
    box("receiver_top", 0.380, 0.048, 0.120, 0.012, 0.044, M("GunNickel"))
    # engraved side plates: border line + scroll medallion oval
    for sy in (0.027, -0.027):  # CG engraved recess plate, nickel PBR
        recess_panel(0.368, 0.000, 0.125, 0.050, sy,
                     inner=M("GunNickel"), frame=M("GunMetalMid"))
        cyl_y("medallion", 0.368, -0.004, 0.017, 0.003,
              M("GunMetalMid"), cy=sy * 1.06, verts=20)
        cyl_y("medallion_in", 0.368, -0.004, 0.010, 0.004,
              M("GunNickel"), cy=sy * 1.06, verts=16)
        for ex in (0.322, 0.414):  # scroll curls (small rings)
            cyl_y("scroll", ex, -0.004, 0.007, 0.003,
                  M("GunMetalMid"), cy=sy * 1.06, verts=12)
    pin_domed(0.428, -0.018, 0.024, 0.010)  # CG domed hinge, width trim
    decal("serial", 0.368, -0.037, 0.070, 0.009, -0.0275, atlas="cb")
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
    for cz in (0.030, 0.000):  # chamber step rings
        cyl_x("barrel_step", 0.445, 0.462, 0.018, M("GunMetalMid"),
              cz=cz, verts=22)
    # ventilated rib + bead sight
    for i in range(9):
        box("rib_post", 0.470 + i * 0.072, 0.049, 0.030, 0.008, 0.013,
            M("GunMetalDark"), bevel=0.001)
    box("rib", 0.755, 0.055, 0.630, 0.006, 0.015, M("GunMetalMid"))
    cyl_z("bead", 1.055, 0.056, 0.066, 0.004, M("GunBrass"))
    # walnut forend under the barrels (no pump, no mag tube)
    loft_x("forend", [(0.445, -0.033, 0.025, 0.025),
                      (0.550, -0.034, 0.026, 0.026),
                      (0.690, -0.036, 0.026, 0.024),
                      (0.720, -0.040, 0.020, 0.021),
                      (0.730, -0.042, 0.012, 0.017)],
           M("GunWalnut"))  # CG gol schnabel forend
    for sy in (0.0265, -0.0265):  # checkering recess dono taraf
        recess_panel(0.580, -0.038, 0.130, 0.024, sy,
                     inner=M("GunWalnut"), frame=M("GunWood"))
    box("forend_latch", 0.575, -0.060, 0.045, 0.010, 0.024, M("GunMetalDark"))
    # attachments: choke tubes + bullet loops only (PUBG S686 identity).
    # No red dot, no suppressor, no ext tube, no laser.
    for cz in (0.030, 0.000):
        cyl_x("choke", 1.055, 1.088, 0.019, M("GunMetalMid"),
              "attach_choke", cz=cz, verts=22)
        cyl_x("choke_bore", 1.086, 1.089, 0.010, M("GunRubber"),
              "attach_choke", cz=cz, verts=18)
        knurl_ring_x(1.068, 0.0195, group="attach_choke", cz=cz,
                     n=18, w=0.009)
    box("loop_panel", 0.136, -0.060, 0.130, 0.070, 0.004, M("GunRubber"),
        "attach_bullet_loops", cy=-0.026, bevel=0.001)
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
