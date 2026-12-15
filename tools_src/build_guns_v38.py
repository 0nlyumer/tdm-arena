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
    green_tex = make_tex("tex_green", (0.075, 0.105, 0.058), 0.25,
                         camo=True, rough_base=0.80)  # CG camo PBR set
    mat("GunGreen", None, 0.82, 0.0, green_tex)
    mat("GunGreenDark", (0.045, 0.07, 0.04), 0.85, 0.0)
    # CG receiver grey bhi shared tex_metal par (flat slab khatam,
    # naya texture pack mein nahi barhta)
    _mm = M("GunMetalMid")
    _maps = tuple(n.image for n in _mm.node_tree.nodes
                  if n.type == 'TEX_IMAGE')
    mat("GunReceiverGrey", None, 0.46, 0.78, _maps)
    belt_tex = make_tex("tex_beltbox", (0.055, 0.062, 0.045), 0.35,
                        rough_base=0.88)  # CG canvas stipple PBR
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
    # CG loft butt/cheek (prism slab khatam, thumbhole kinara wohi)
    # GF thumbhole chhota/gol: void ~149x99mm rectangular tha
    # (light_frac 0.329), asal AWM ~90x55. Butt agla kinara andar,
    # spine moti, bar oopar, grip pillar chaura — station count
    # wahi, tri delta 0, bahari AABB/grip point wahi.
    loft_x("butt", [(0.014, -0.045, 0.083, 0.024),
                    (0.070, -0.044, 0.082, 0.025),
                    (0.120, -0.038, 0.070, 0.024),
                    (0.168, -0.028, 0.052, 0.022)], G, exp=0.52)  # GG flat-side
    loft_x("cheek_riser", [(0.028, 0.044, 0.014, 0.024),
                           (0.100, 0.046, 0.016, 0.0255),
                           (0.170, 0.044, 0.014, 0.024),
                           (0.210, 0.037, 0.007, 0.020)], G)
    # GE cheek knobs: pin_domed kaale gole (r 8.75mm sphere) -> asal
    # knurled thumb-wheels (r 12mm, teeth13) dono taraf + shaft +
    # riser slot. Tris: pin_domed 444/knob -> shaft44+2x170+slot24
    # =408, bachat 36x2=72 barrel/receiver seg par wapas (neeche).
    for kx in (0.062, 0.152):
        cyl_y("cheek_shaft", kx, 0.040, 0.005, 0.052, M("GunMetalMid"),
              verts=12)
        for sy in (0.0275, -0.0275):
            knob_y("cheek_wheel", kx, 0.040, 0.012, 0.007,
                   M("GunMetalDark"), cy=sy, teeth=13,
                   numbering=False)  # GI turret numbering cheek par thi
            box("cheek_slot", kx, 0.040, 0.006, 0.026, 0.002,
                M("GunDetailDark"), cy=sy * 0.95, bevel=0)
    box("butt_spacer", 0.010, -0.045, 0.010, 0.168, 0.050, M("GunEyecup"))  # GI checker strip khatam
    box("butt_spacer2", 0.016, -0.045, 0.004, 0.160, 0.048, M("GunRubber"))
    box("buttpad", 0.003, -0.045, 0.008, 0.176, 0.052, M("GunRubber"))
    # GG spine/bar gol tube thay — flat-side exp + patli chauraai,
    # asal AWM polymer slab-side stock. Station/AABB z wahi.
    loft_x("stock_spine", [(0.130, 0.022, 0.019, 0.0215),
                           (0.260, 0.017, 0.020, 0.0215),
                           (0.350, 0.014, 0.019, 0.0205),
                           (0.372, 0.006, 0.006, 0.019)], G, exp=0.46)
    loft_x("stock_bar", [(0.112, -0.104, 0.017, 0.0205),
                         (0.200, -0.102, 0.020, 0.0215),
                         (0.290, -0.102, 0.017, 0.0195)], G, exp=0.46)
    # GG thumbhole rectangle tha (void fill 0.903) — chaar konon par
    # arc-approx fillet wedge, void octagonal/gol. 4 quad prism=48.
    # GI fillet host kinare par khatam hota tha: spike tip void mein
    # + seam frame. Ab hex profile host (spine/butt/bar/grip) ke
    # andar ghusa hua, sirf arc boundary void mein parhti hai.
    # +8/fillet=+32, funding cheek numbering -48, bore seg +16.
    # GK fillet 38mm spine/bar 43mm se recessed = seam frame; void
    # fill .819 bara. Ab rear fillet 44mm butt/spine flush, front
    # 40mm grip flush, arc 5mm void andar (void chhota/gol).
    # GQ thumbhole arc angular thi (3 arc pt) -> 5 arc pt, extent wahi;
    # +32 tris funding barrel seg neeche.
    for _prof, _fw in (([(0.150, 0.012), (0.205, 0.012), (0.203, -0.004),
                   (0.197, -0.014), (0.188, -0.023), (0.178, -0.030),
                   (0.166, -0.035), (0.150, -0.038)], 0.044),
                  ([(0.310, 0.012), (0.255, 0.012), (0.257, -0.004),
                   (0.263, -0.014), (0.272, -0.023), (0.282, -0.030),
                   (0.294, -0.035), (0.310, -0.038)], 0.040),
                  ([(0.150, -0.102), (0.205, -0.102), (0.203, -0.086),
                   (0.197, -0.076), (0.188, -0.067), (0.178, -0.060),
                   (0.166, -0.055), (0.150, -0.052)], 0.044),
                  ([(0.310, -0.102), (0.255, -0.102), (0.257, -0.086),
                   (0.263, -0.076), (0.272, -0.067), (0.282, -0.060),
                   (0.294, -0.055), (0.310, -0.052)], 0.040)):
        prism("thumb_fillet", _prof, _fw, G, bevel=0)  # GK flush
    # raked grip = front pillar of the thumbhole (BF patla, grip x wohi)
    # GE grip rake: centre shift sirf 8mm/146mm (~5deg, vertical slab
    # parhta tha) -> bottom 21mm peeche, asal raked grip; top/grip
    # point wahi, stock_bar sirra (0.290) bottom se milta hai
    loft_z("grip", [(-0.002, 0.317, 0.026, 0.018),
                    (-0.060, 0.310, 0.023, 0.019),
                    (-0.110, 0.298, 0.021, 0.018),
                    (-0.148, 0.288, 0.018, 0.017)], G, exp=0.55)  # GF pillar; GG flat-side
    for sy in (0.0195, -0.0195):  # grip recess panels dono taraf
        # GD frame+inner host-green (halka frame sticker tha; dark
        # flat inner bhi halka parha, X-crosshatch laces jaisa —
        # dono hata kar host step + finger ribs)
        recess_panel(0.304, -0.072, 0.020, 0.052, sy,  # GF panel chhota, flap nahi
                     inner=G, frame=G)
    box("grip_cap", 0.286, -0.147, 0.037, 0.007, 0.034, M("GunEyecup"), rot_y=-0.25)  # GI footprint flush, grey slab nahi
    cyl_z("monopod", 0.105, -0.163, -0.110, 0.009, M("GunMetalDark"), verts=12)  # GG bar se juda (gap 33-67px tha)
    cyl_z("monopod_foot", 0.105, -0.163, -0.157, 0.014, M("GunMetalMid"), verts=13)  # FU exact
    # receiver + bolt (large knob) + top rail
    # GO receiver slab -> tapered loft, beech height/width exact
    loft_x("receiver", [(0.340, 0.018, 0.024, 0.023),
                        (0.390, 0.018, 0.030, 0.028),
                        (0.560, 0.018, 0.030, 0.028),
                        (0.600, 0.018, 0.024, 0.024)],
           M("GunMetalDark"), seg=20, exp=0.52)  # GO tri exact
    cyl_x("receiver_top", 0.345, 0.595, 0.024, M("GunMetalDark"),
          cz=0.044, verts=23)  # GX eject funding
    for px in (0.380, 0.560):
        cyl_y("recv_pin", px, 0.004, 0.004, 0.060, M("GunMetalMid"), verts=10)
    box("safety", 0.352, 0.002, 0.030, 0.010, 0.004, M("GunMetalMid"),
        cy=-0.030, rot_y=0.4)
    box("mag_release", 0.452, -0.016, 0.020, 0.016, 0.006,
        M("GunMetalMid"), cy=-0.030)
    for sy in (0.0285, -0.0285):  # GO silver nameplate -> host dark
        recess_panel(0.470, 0.000, 0.200, 0.030, sy,
                     inner=M("GunMetalDark"), frame=M("GunMetalDark"))
    recess_panel(0.500, 0.035, 0.085, 0.024, -0.0285, open_port=True)  # GW eject frame
    eject_open(0.500, 0.035, 0.075, 0.020, -0.029)  # GX port bara (open 10->16.8mm)
    # GK eject silver plate (midgrey .351) port se proud — ab
    # recessed blued bolt, wear strip nahi. -12 funding barrel seg.
    bolt_flat(0.500, 0.035, 0.046, 0.0072, -0.0300)  # GX flat carrier
    decal("longshot_name", 0.490, 0.000, 0.155, 0.015, -0.0305, atlas="cb")
    decal("longshot_cal", 0.470, 0.000, 0.120, 0.014, 0.0305, atlas="cb")
    cyl_x("bolt_body", 0.360, 0.440, 0.018, M("GunMetalMid"), cz=0.030, verts=14)  # FU
    box("bolt_shroud", 0.355, 0.030, 0.030, 0.042, 0.040, M("GunMetalDark"))
    cyl_y("bolt_stem", 0.405, 0.018, 0.007, 0.050, M("GunMetalMid"), cy=-0.042)
    cyl_z("bolt_drop", 0.405, -0.040, 0.014, 0.007, M("GunMetalMid"), cy=-0.066)
    # GO knob ball 34mm -> 29mm, AABB width extent exact wahi
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10,
                                         radius=0.0145, location=(0.405, -0.0661, -0.046))
    knob = bpy.context.active_object
    knob.name = "bolt_knob"
    knob.scale = (1.05, 0.85, 0.95)  # CG flattened gol knob
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(knob, M("GunPolymer"), "body", 0)
    picatinny(0.350, 0.600, 0.060)  # CG asal profile
    decal("rail_num", 0.475, 0.0635, 0.180, 0.007, -0.0175, atlas="cb")
    trigger_group(0.360, 0.425, -0.014, -0.058)
    # short straight 5rd box mag, slight rake (body mag node)
    mag_loft("mag", [(0.513, -0.012), (0.512, -0.060), (0.510, -0.096)],
             0.035, 0.033, M("GunMagSteel"))  # CG gol mag + radius ribs
    # deep forend under the barrel
    loft_x("forend", [(0.555, -0.009, 0.025, 0.028),
                      (0.650, -0.021, 0.035, 0.029),
                      (0.800, -0.021, 0.029, 0.028),
                      (0.850, -0.022, 0.020, 0.025),
                      (0.866, -0.020, 0.010, 0.020)], G)  # CG gol chassis
    for sy in (0.0295, -0.0295):
        for i in range(6):  # chassis vents: rim + inset + barrel jhalak
            vent_hole(0.615 + i * 0.036, -0.016, sy, 0.005)
        recess_panel(0.710, -0.040, 0.180, 0.016, sy * 0.96,
                     inner=G, frame=G)  # GD host frame+inner
    decal("made", 0.710, -0.040, 0.100, 0.011, -0.0300, atlas="cb")
    # folded bipod along the forend underside (NOT deployed)
    box("bipod_mount", 0.815, -0.062, 0.045, 0.026, 0.040, M("GunMetalDark"))
    for sy in (0.033, -0.033):
        cyl_x("bipod_leg", 0.615, 0.820, 0.0075, M("GunMetalDark"),
              cz=-0.074, cy=sy, verts=10)  # GD funding wapas
        box("bipod_foot", 0.605, -0.074, 0.030, 0.016, 0.020,
            M("GunMetalMid"), cy=sy)
        cyl_x("bipod_collar", 0.775, 0.800, 0.010, M("GunMetalMid"),
              cz=-0.074, cy=sy, verts=10)  # GD funding wapas
    # heavy barrel (660 mm class) + big muzzle brake
    cyl_x("barrel_shank", 0.575, 0.700, 0.021, M("GunMetalDark"), cz=0.028, verts=20)  # GE seg wapas
    cyl_x("barrel", 0.690, 1.100, 0.0165, M("GunMetalDark"), cz=0.028, verts=17)  # GQ thumbhole funding -32
    cyl_x("barrel_tip", 1.095, 1.195, 0.0145, M("GunMetalDark"), cz=0.028, verts=22)  # GG seg wapas
    for i in range(6):  # longitudinal barrel flutes (AWM heavy barrel)
        ang = i * math.pi / 3
        box("flute", 0.930, 0.028 + math.sin(ang) * 0.0155, 0.340,
            0.004, 0.004, M("GunRubber"), cy=math.cos(ang) * 0.0155,
            bevel=0.001)
    cyl_x("muzzle_brake", 1.188, 1.250, 0.023, M("GunMetalDark"), cz=0.028, verts=24)  # GG seg wapas
    for i in range(3):
        cyl_x("brake_slot", 1.200 + i * 0.016, 1.208 + i * 0.016, 0.0235,
              M("GunRubber"), cz=0.028, verts=22)  # GE seg wapas
    knurl_ring_x(1.196, 0.024, cz=0.028, n=18, w=0.009)
    cyl_x("bore", 1.248, 1.252, 0.009, M("GunRubber"), cz=0.028, verts=21)  # GI numbering bachat wapas
    # attachments: big 8x scope fitted, suppressor, ext box mag, laser
    scope(0.470, 0.073, 0.320, 0.018, 0.032, "attach_scope_8x")
    suppressor(1.218, 0.200, 0.021)
    for obj, g in PARTS:  # suppressor() builds at z=0; bore line z=0.028
        if g == "attach_suppressor":
            obj.location.z += 0.028
    mag_loft("ext_mag", [(0.512, -0.012), (0.510, -0.090),
                         (0.507, -0.168)], 0.048, 0.040,
             M("GunMagSteel"), group="attach_ext_mag")
    laser(0.640, -0.028, -0.042)
    return "gun_awm_world.glb"

# ================= BUZZSAW (M249 proportions, 1.035 m) =================
def build_buzzsaw():
    clear(); setup38()
    # BF: stock wedge khatam — upar seedhi comb, neeche concave curve
    # wrist notch tak (asal M249 stock), butt gehra, aage patla gala
    # CG loft stock (wedge/prism slab khatam, comb + concave belly wohi)
    loft_x("stock", [(0.014, -0.035, 0.069, 0.026),
                     (0.080, -0.028, 0.062, 0.027),
                     (0.160, -0.009, 0.039, 0.026),
                     (0.220, -0.010, 0.030, 0.025),
                     (0.268, -0.012, 0.028, 0.024)], M("GunPolymer"))
    loft_x("cheek", [(0.025, -0.001, 0.031, 0.030),
                     (0.130, 0.000, 0.030, 0.031),
                     (0.175, -0.004, 0.016, 0.027)], M("GunPolymer"))
    for sy in (0.0260, -0.0260):  # stamped side recess + stiffening ribs
        recess_panel(0.100, -0.052, 0.090, 0.028, sy,
                     inner=M("GunRecessInner"), frame=M("GunPolymer"))
        for i in range(3):
            box("stock_rib", 0.098, -0.044 - i * 0.011, 0.070, 0.004,
                0.002, M("GunPolymer"), cy=sy * 1.03, rot_y=0.10,
                bevel=0.0008)
    box("stock_sling", 0.030, 0.048, 0.020, 0.022, 0.010, M("GunMetalDark"))
    box("buttpad", 0.007, -0.035, 0.014, 0.146, 0.054, M("GunRubber"), rot_y=0.04)
    for i in range(5):
        box("butt_rib", 0.001, -0.085 + i * 0.026, 0.004, 0.010, 0.050,
            M("GunPolymer"), bevel=0.001)
    box("shoulder_rest", 0.052, 0.044, 0.058, 0.007, 0.034,
        M("GunMetalDark"), rot_y=-0.18)  # AV seated flip rest
    box("stock_hinge", 0.262, 0.000, 0.026, 0.082, 0.058, M("GunMetalDark"))
    # boxy receiver + top feed cover + rail
    box("receiver", 0.420, 0.010, 0.340, 0.096, 0.064, M("GunMetalDark"))
    box("receiver_step", 0.420, 0.052, 0.330, 0.014, 0.056, M("GunMetalDark"))
    box("receiver_low", 0.420, -0.050, 0.300, 0.016, 0.056, M("GunMetalDark"))
    box("recv_seam", 0.420, -0.040, 0.304, 0.003, 0.058, M("GunRubber"))
    loft_x("feed_cover", [(0.285, 0.075, 0.015, 0.030),
                          (0.430, 0.076, 0.016, 0.031),
                          (0.575, 0.075, 0.015, 0.030),
                          (0.590, 0.071, 0.011, 0.026)],
           M("GunMetalDark"), exp=0.55)  # CG gol cover
    decal("buzzsaw_name", 0.435, 0.075, 0.160, 0.016, -0.0320, atlas="cb")
    decal("buzzsaw_cal", 0.435, 0.075, 0.110, 0.014, 0.0320, atlas="cb")
    box("feed_latch", 0.292, 0.068, 0.018, 0.030, 0.040, M("GunMetalDark"))
    for hx in (0.340, 0.450, 0.545):
        cyl_y("feed_hinge", hx, 0.088, 0.006, 0.058, M("GunMetalMid"), verts=10)
    for i in range(5):
        box("feed_rib", 0.330 + i * 0.055, 0.072, 0.007, 0.024, 0.061,
            M("GunMetalDark"), bevel=0.001)
    picatinny(0.310, 0.550, 0.091)  # CG asal profile
    decal("rail_num", 0.430, 0.0945, 0.170, 0.007, -0.0175, atlas="cb")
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
    recess_panel(0.470, 0.018, 0.080, 0.032, -0.0355, open_port=True)  # GW eject frame
    eject_open(0.470, 0.018, 0.070, 0.027, -0.036)  # GX port bara
    # GM eject silver plate (midgrey .271): bolt chhota recessed blued.
    # GQ flat bolt slot+plus -> gol bolt port andar recessed
    bolt_flat(0.470, 0.018, 0.042, 0.0102, -0.0370)  # GX flat carrier
    box("extractor", 0.489, 0.022, 0.010, 0.004, 0.003,
        M("GunMetalMid"), cy=-0.0340, bevel=0)  # HB carrier recess saath
    decal("buzzsaw_sel", 0.330, -0.055, 0.070, 0.010, -0.0345, atlas="cb")
    decal("serial", 0.470, -0.055, 0.070, 0.010, 0.0345, atlas="cb")
    cyl_y("charging", 0.545, -0.018, 0.009, 0.040, M("GunMetalMid"), cy=-0.048)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=14,
        radius=0.016, location=(0.545, -0.068, -0.018))  # CG width exact
    _ck = bpy.context.active_object; _ck.name = "charging_knob"
    _ck.scale = (1.10, 0.70, 0.75)  # CG gol knob, box khatam
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(_ck, M("GunPolymer"), "body", 0)
    # rear aperture sight on feed-cover rear
    box("rs_base", 0.300, 0.104, 0.030, 0.014, 0.036, M("GunMetalDark"))
    box("rs_ear", 0.300, 0.122, 0.008, 0.026, 0.006, M("GunMetalDark"), cy=0.015)
    box("rs_ear", 0.300, 0.122, 0.008, 0.026, 0.006, M("GunMetalDark"), cy=-0.015)
    # grip + trigger
    loft_z("grip", [(-0.045, 0.315, 0.023, 0.0185),
                    (-0.100, 0.305, 0.021, 0.019),
                    (-0.152, 0.295, 0.019, 0.018)], M("GunPolymer"))
    for sy in (0.0195, -0.0195):
        recess_panel(0.303, -0.098, 0.026, 0.070, sy,
                     inner=M("GunRecessInner"), frame=M("GunPolymer"))
    box("grip_cap", 0.299, -0.149, 0.046, 0.010, 0.038, M("GunRubber"), rot_y=-0.28)
    trigger_group(0.345, 0.405, -0.055, -0.098)
    # BELT BOX under receiver (the M249 read — not a stick mag), wider
    # than the receiver, with lid, ribs and a belt strip up the side
    loft_x("belt_box", [(0.415, -0.118, 0.060, 0.044),
                        (0.500, -0.118, 0.062, 0.045),
                        (0.580, -0.115, 0.057, 0.043)],
           M("GunBeltBox"), group="mag", exp=0.50)  # CG gol canvas box
    decal("made", 0.498, -0.118, 0.085, 0.014, -0.0470, group="mag",
          atlas="cb")
    box("belt_lid", 0.498, -0.062, 0.178, 0.016, 0.094, M("GunMetalDark"), group="mag")
    for i in range(3):
        box("belt_rib", 0.452 + i * 0.046, -0.122, 0.012, 0.100, 0.092,
            M("GunRubber"), group="mag", bevel=0.001)
    box("belt_base", 0.498, -0.180, 0.140, 0.012, 0.090, M("GunRubber"), group="mag")
    for sy in (0.046, -0.046):
        box("belt_seam", 0.498, -0.140, 0.150, 0.004, 0.002, M("GunRubber"),
            group="mag", cy=sy)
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
    loft_x("heat_shield", [(0.592, 0.008, 0.026, 0.028),
                           (0.660, 0.005, 0.039, 0.029),
                           (0.780, 0.005, 0.039, 0.029),
                           (0.836, 0.005, 0.029, 0.027),
                           (0.846, -0.006, 0.018, 0.024)],
           M("GunPolymer"), exp=0.60)  # CG gol shield
    for sy in (0.0295, -0.0295):  # vent holes rim+inset dono taraf
        for i in range(5):
            vent_hole(0.628 + i * 0.044, 0.018, sy, 0.0055)
            vent_hole(0.650 + i * 0.044, -0.010, sy, 0.0055)
    cyl_x("barrel", 0.575, 0.990, 0.011, M("GunMetalDark"), cz=0.028, verts=15)  # GX eject funding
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
        cyl_z("shield_hole", 0.628 + i * 0.032, 0.040, 0.046, 0.008,
              M("GunRubber"), verts=12)
    # barrel step rings + front-sight protective ring
    cyl_x("barrel_step", 0.905, 0.922, 0.0135, M("GunMetalDark"), cz=0.028, verts=16)
    cyl_x("barrel_step2", 0.945, 0.958, 0.0125, M("GunMetalDark"), cz=0.028, verts=16)
    # offset carry handle above the barrel, angled like the real one
    box("handle_post_r", 0.640, 0.076, 0.016, 0.056, 0.014, M("GunMetalDark"), cy=0.016)
    box("handle_post_f", 0.795, 0.072, 0.016, 0.052, 0.014, M("GunMetalDark"),
        cy=0.016, rot_y=0.30)
    loft_x("carry_handle", [(0.640, 0.118, 0.011, 0.0115, 0.016),
                            (0.715, 0.106, 0.012, 0.012, 0.016),
                            (0.790, 0.094, 0.011, 0.0115, 0.016)],
           M("GunPolymer"))  # CG gol handle, tilt wohi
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
    loft_x("ext_belt_box", [(0.408, -0.131, 0.073, 0.048),
                            (0.500, -0.131, 0.075, 0.049),
                            (0.588, -0.128, 0.070, 0.047)],
           M("GunBeltBox"), group="attach_ext_mag", exp=0.50)
    decal("made", 0.498, -0.118, 0.085, 0.014, -0.0510,
          group="attach_ext_mag", atlas="cb")
    box("ext_belt_lid", 0.498, -0.062, 0.188, 0.016, 0.102, M("GunMetalDark"),
        group="attach_ext_mag")
    box("ext_belt_base", 0.498, -0.206, 0.150, 0.012, 0.098, M("GunRubber"),
        group="attach_ext_mag")
    loft_z("foregrip", [(-0.050, 0.700, 0.018, 0.0165),
                        (-0.100, 0.698, 0.019, 0.0175),
                        (-0.142, 0.696, 0.017, 0.016)],
           M("GunPolymer"), group="attach_foregrip")
    laser(0.790, 0.005, -0.044)
    return "gun_lmg.glb"

BUILDERS = {"longshot": build_longshot, "buzzsaw": build_buzzsaw}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
