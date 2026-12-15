# Child CI standalone attachment GLBs (models_v07) — BZ shared_tex
# detailing. AABB/origin pehle walay exact retain (optic swap fit):
#   scope_2x .169x.075x.060  scope_4x .212x.077x.065
#   scope_8x .260x.079x.071  red_dot .083x.080x.034
#   suppressor .046x.163x.046 (vertical)  foregrip .057x.107x.034
#   ext_mag .100x.210x.030  laser .070x.044x.026
# Godot min-y: scopes/red_dot mount bottom -0.007/-0.008, x centred.
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/build_attach_ci.py -- all|scope_4x|...
import math, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(ROOT, "tools_src/build_guns_v36.py")).read()
exec(src.split("# ================= VIPER")[0])
exec(src[src.index("def export(fname):"):src.index("BUILDERS =")])
OUT = os.path.join(ROOT, "project/assets/models_v07")

def build_scope(name, length, width, height):
    clear(); setup_mats()
    g = "attach_" + name
    top = height - 0.007
    cz = top - 0.040
    r_obj = width / 2
    r = r_obj / 1.45
    cyl_x_open("scope_tube", -length/2, length/2, r, M("GunMetalDark"), g, cz=cz, verts=24)  # FR inner-ring seg24 funding -8
    # DW bell chhoti scope par aagay: front ring band bell slope ko
    # kaat raha tha (scallop) — bell band ke baad shuru, rear kinara
    # tube andar tuck (hollow/scallop dono khatam), tris wahi
    _bo, _bm = {"scope_2x": (0.028, 0.014), "scope_4x": (0.038, 0.019),
                "scope_8x": (0.048, 0.024)}[name]
    loft_x("scope_obj", [(length/2 - _bo, cz, r * 0.99, r * 0.99),
                         (length/2 - _bm, cz, r * 1.32, r * 1.32),
                         (length/2 - 0.006, cz, r_obj, r_obj)],
           M("GunMetalDark"), g, seg=28, exp=0.98, caps="none")  # DS bell caps chhupay, sleeve funding
    cyl_x_open("scope_obj_ring", length/2 - 0.008, length/2, r_obj, M("GunBandTex"), g, cz=cz, verts=28)  # ED obj ring matte grey rim khatam, lens/glint nazar
    cyl_x_open("scope_obj_sleeve", length/2 - 0.008, length/2, r_obj * 0.965, M("GunDetailDark"), g, cz=cz, verts=20)  # FR inner-ring seg24 funding -16, tunnel dark
    cyl_x_cap1("scope_lens_recess", length/2 - 0.006, length/2 - 0.002, r_obj * 0.88, M("GunDetailDark"), g, cz=cz, verts=28, cap_at="x2")  # DS sirf visible cap
    # DB objective convex lens (flat disc nahi), seg18 loft -4 tris,
    # front extent length/2-0.001 exact pehle jaisa
    loft_x("scope_lens", [(length/2 - 0.004, cz, r_obj * 0.78, r_obj * 0.78),
                          (length/2 - 0.0022, cz, r_obj * 0.80, r_obj * 0.80),
                          (length/2 - 0.001, cz, r_obj * 0.62, r_obj * 0.62)],
           M("GunLensDark"), g, seg=20, exp=0.98)  # DN lens seg
    lens_glint(length/2 - 0.001, cz, r_obj * 0.80, g)  # DD refraction
    # DY eyecup open (cap rear lens se z-fight speckle tha): andar
    # wall double-sided, rear lens 4mm recessed depth ke saath.
    # Cap bachat 21 = rear lens 20->24 (+12) + mag base 23->24 (+4)
    # + turret cap 19->20 (+3) + wind tube 10->11 (+2), net 0 —
    # DW vert tradeoff wapas (item4 check: faceting halki thi)
    cyl_x_open("scope_eye", -length/2, -length/2 + 0.045, r * 1.25, M("GunEyecup"), g, cz=cz, verts=24)
    for i in range(3):
        xx = -length/2 + 0.008 + i * 0.013
        cyl_x("scope_eye_rib", xx, xx + 0.004, r * 1.30, M("GunBandMatte"), g, cz=cz, verts=17)  # EF rib flat grey khatam + dome funding
    scope_rear_lens(-length/2 + 0.004, -length/2 + 0.007, r * 0.95, g, cz=cz)  # EB convex + inner ring
    # CZ decal zone: mag ring eyecup se chipka + patla, turret/
    # windage halka aagay (asal scopes jaisa), windage cap chhota —
    # tube par saaf zone bara, AABB/mount bases exact pehle jaisay.
    knurl_ring_x(-length/2 + (0.0485 if name == "scope_2x" else 0.050), r * 1.12, g, cz=cz, n=18, w=(0.010 if name == "scope_2x" else 0.012), verts=24)  # DY mag base verts wapas (DN 2x mag ring peechay+patla: band tuck 3.5mm -> 1mm gap, decal 26.2 exact
    # DD 4x: turret halka aagay taake rear ring aagay aanay ke baad
    # decal zone bacha rahay (47.6->35.7mm, pura text ab bhi saaf)
    tx = length * (0.10 if name == "scope_4x" else
                    0.14 if name == "scope_2x" else 0.07)  # DI 2x turret halka aur aagay, decal bara
    cyl_z_open("scope_turret", tx, cz + r * 0.6, top, 0.013, M("GunMetalMid"), g, verts=20)  # DW knurl dhaka funding
    for i in range(16):
        a = i * math.pi / 8
        box("scope_turret_knurl", tx + math.cos(a) * 0.0135, top - 0.010,
            0.0028, 0.016, 0.0028, M("GunMetalDark"), g,
            cy=math.sin(a) * 0.0135, bevel=0.0004)
    cyl_z_cap1("scope_turret_cap", tx, top - 0.003, top - 0.0002, 0.010, M("GunMetalKnob"), g, verts=20)  # DY verts wapas  # DW neechay cap chhupa funding
    turret_tick(tx, top, g)  # ED coplanar z-fight khatam
    cyl_y_open("scope_wind", tx, cz, 0.0105, width - 0.004, M("GunMetalMid"), g, verts=11)  # DY verts wapas  # DW funding
    for sy in (width/2 - 0.005, -(width/2 - 0.005)):
        knob_y("scope_wind_cap", tx, cz, 0.012, 0.006, M("GunMetalKnob"), g, cy=sy)  # DS knurl flat disc khatam
    knob_y("scope_parallax", tx, cz, 0.0115, 0.012, M("GunMetalKnob"), g, cy=width/2 - 0.006)  # DS far-side only knurl, AABB exact
    # DB 8x squeezed fix: rear ring band mag-ring se overlap karta
    # tha (-79..-61 vs mag -86..-74). 8x par rear ring aagay
    # (-66..-48, mag se 8mm saaf gap), AABB/mount height exact.
    # DD 4x ring overlap: rear band (-66..-48) mag ring (-62..-50)
    # ke andar chhupa tha. 4x rear ring aagay + patla (centre -38,
    # band -46..-30, mag se 4mm saaf gap), AABB/mount height exact.
    # DF 2x ring chhupa: rear band (-56..-36) eyecup/mag ring ke
    # andar tha. 2x rear ring aagay + patla (centre -21, band
    # -29..-13, mag se sirf 0.5mm tuck), turret aagay (tx 0.13L)
    # taake decal 24.8->19.5mm par bhi pura parhay. AABB exact.
    # DI 2x decal chhota: rear ring aur patla (14->10mm, centre
    # -21->-24, band -30..-18, mag se 1.5mm tuck) + turret tx
    # 0.13->0.14L — decal zone 19.5->26.2mm (CZ 24.8 se bhi bara),
    # band phir bhi eyecup se alag tube par saaf. AABB exact.
    # DK 2x ring chaura (10->12mm, centre -24->-25, band r*1.22):
    # decal zone exact 26.2mm, band presence wapas, AABB exact.
    _rear_dx = (-0.057 if name == "scope_8x" else
                -0.038 if name == "scope_4x" else
                -0.025 if name == "scope_2x" else -length * 0.27)
    _rear_rw = (0.012 if name == "scope_2x" else
                0.014 if name == "scope_4x" else 0.018)
    for dx in (_rear_dx, length * 0.27):
        _rw = _rear_rw if dx == _rear_dx else 0.018
        box("scope_ring", dx, (cz - 0.007) / 2, _rw, cz + 0.007, 0.036, M("GunMetalDark"), g)
        cyl_x("scope_ring_band", dx - _rw / 2 - 0.001, dx + _rw / 2 + 0.001, r * (1.22 if (name == "scope_2x" and dx == _rear_dx) else 1.14), M("GunBandTex"), g, cz=cz, verts=24)  # ED band matte sheen khatam untextured gehra, silver arc light-catch khatam
        box("scope_ring_base", dx, -0.0035, _rw + 0.008, 0.007, 0.042, M("GunMetalMid"), g)
        for sy in (0.019, -0.019):
            screw_torx(dx, 0.010, sy, 0.0032, g)
    # CZ decal clear zone: mag-ring agla kinara se windage cap tak,
    # ring band se bhi aagay — 2x 20->24.8mm, 4x 32->47.6mm, 8x 42->52mm
    _z0 = max(-length/2 + 0.056,
              _rear_dx + _rear_rw / 2 + (0.0 if name == "scope_8x" else 0.001)) + 0.002  # DI band kinara, 8x exact
    _z1 = tx - 0.012 - 0.0015
    _sx = min(0.052, _z1 - _z0)
    decal("made", (_z0 + _z1) / 2, cz, _sx, min(0.012, _sx * 0.42),
          -(r + 0.0012), g, atlas="cb")
    return "attach_%s.glb" % name

def build_red_dot():
    clear(); setup_mats()
    g = "attach_red_dot"
    # AABB .083 x .080 x .034, min (-.041,-.008,-.017)
    box("rd_mount", 0, -0.001, 0.058, 0.014, 0.030, M("GunMetalDark"), g)
    box("rd_clamp", 0, -0.005, 0.050, 0.006, 0.034, M("GunMetalMid"), g)
    for dx in (-0.018, 0.018):
        screw_torx(dx, -0.001, -0.015, 0.0032, g, verts=12)  # DN funding turret/dot
    loft_x("rd_body", [(-0.038, 0.032, 0.022, 0.015),
                       (0.0, 0.034, 0.024, 0.017),
                       (0.038, 0.032, 0.022, 0.015)], M("GunPolymer"), g)
    for sy in (0.0155, -0.0155):
        recess_panel(-0.010, 0.032, 0.046, 0.028, sy, g,  # DY panel peechay: battery/slot/numbering pura saaf
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    # CZ gol dot + convex lens depth, front extent 0.0415 exact,
    # ring/rear verts kam karke net tris -28 (in-gun jaisa)
    # DB gehra convex lens in-gun jaisa, net -4 tris, extent 0.0415 exact
    cyl_x_cap1("rd_lens_ring", 0.034, 0.0400, 0.019, M("GunMetalDark"), g, cz=0.034, verts=19, cap_at="x2")  # DW rear cap andar funding
    loft_x("rd_lens", [(0.0365, 0.034, 0.0165, 0.0165),
                       (0.0392, 0.034, 0.0169, 0.0169),
                       (0.0404, 0.034, 0.0138, 0.0138),
                       (0.0410, 0.034, 0.0108, 0.0108)],
           M("GunLensDot"), g, seg=16, exp=0.98)  # DI decagon fix, ribbon bachat
    lens_glint(0.0410, 0.034, 0.0169, g, warm=True)  # EF ruby warm
    cyl_x_cap1("rd_dot", 0.0407, 0.0415, 0.0018, M("GunDotBright"), g, cz=0.034, verts=10, cap_at="x2")  # DW rear cap lens andar
    cyl_x("rd_rear_ring", -0.0415, -0.034, 0.018, M("GunMetalDark"), g, cz=0.034, verts=16)  # DK rear ring seg
    cyl_x_cap1("rd_rear", -0.0415, -0.038, 0.015, M("GunLensDark"), g, cz=0.034, verts=15, cap_at="x1")  # DW front cap andar, exact balance
    cyl_z("rd_turret", -0.006, 0.054, 0.072, 0.012, M("GunMetalKnob"), g, verts=16)  # DS cap face stripes khatam
    for i in range(12):
        a = i * math.pi / 6
        box("rd_turret_knurl", -0.006 + math.cos(a) * 0.0125, 0.064,
            0.0025, 0.012, 0.0025, M("GunMetalDark"), g,
            cy=math.sin(a) * 0.0125, bevel=0.0004)
    # DW battery cap flat disc khatam: coin slot + numbering dono
    # faces (face 0.12mm andar, decal AABB exact), turret tick
    cyl_y("rd_battery", 0.022, 0.022, 0.009, 0.03276, M("GunMetalMid"), g, verts=15)
    for _s in (1, -1):
        box("rd_battery_slot", 0.022, 0.022, 0.012, 0.0022, 0.0012,
            M("GunDetailDark"), g, cy=_s * 0.0159, bevel=0)
        decal("rail_num", 0.0255, 0.0172, 0.010, 0.0035, _s * 0.0165,
              g, atlas="cb")  # DW panel kinare se bahar
    box("rd_turret_tick", -0.006, 0.0714, 0.013, 0.0012, 0.003,
        M("GunSteelBright"), g, bevel=0)
    decal("made", -0.008, 0.032, 0.025, 0.0085, -0.0176, g, atlas="cb")  # DM body bulge (hw .017) se bahar, frame outer .0178 ke andar, battery se 8.5mm gap
    return "attach_red_dot.glb"

def build_suppressor():
    clear(); setup_mats()
    g = "attach_suppressor"
    # horizontal X axis: AABB .163 x .046 x .046, x centred
    cyl_x("supp", -0.0815, 0.0815, 0.0215, M("GunMetalDark"), g, verts=32)
    cyl_x("supp_rear", -0.0815, -0.058, 0.023, M("GunMetalMid"), g, verts=32)
    knurl_ring_x(-0.070, 0.021, g, n=18, w=0.014)
    for xx in (-0.030, 0.012, 0.052):  # weld rings + seams
        cyl_x("supp_weld", xx, xx + 0.004, 0.023, M("GunMetalMid"), g, verts=32)
        cyl_x("supp_seam", xx + 0.005, xx + 0.0065, 0.022, M("GunDetailDark"), g, verts=32)
    cyl_x("supp_cap", 0.068, 0.0815, 0.020, M("GunMetalMid"), g, verts=32)
    cyl_x("supp_cap_recess", 0.079, 0.0815, 0.012, M("GunDetailDark"), g, verts=24)
    cyl_x("supp_bore", 0.080, 0.0825, 0.007, M("GunRubber"), g, verts=16)
    decal("made", 0.010, 0.0, 0.055, 0.012, -0.0225, g, atlas="cb")
    return "attach_suppressor.glb"

def build_foregrip():
    clear(); setup_mats()
    g = "attach_foregrip"
    # AABB .057 x .107 x .034, min (-.031,-.098,-.017): mount top .009
    box("fg_mount", 0, 0.002, 0.057, 0.014, 0.032, M("GunMetalDark"), g)
    box("fg_clamp", 0, 0.007, 0.044, 0.005, 0.034, M("GunMetalMid"), g)
    screw_torx(0, 0.002, -0.015, 0.0035, g)
    loft_z("fg_grip", [(-0.004, 0.002, 0.020, 0.016),
                       (-0.040, 0.000, 0.019, 0.017),
                       (-0.075, -0.003, 0.018, 0.016),
                       (-0.096, -0.005, 0.019, 0.015)], M("GunPolymer"), g)
    for i in range(4):  # finger ribs
        box("fg_rib", 0.017 - i * 0.0015, -0.030 - i * 0.017, 0.006, 0.007,
            0.032, M("GunRubber"), g, bevel=0.001)
    for sy in (0.015, -0.015):
        recess_panel(-0.001, -0.052, 0.026, 0.062, sy, g,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    box("fg_cap", -0.005, -0.095, 0.040, 0.006, 0.032, M("GunRubber"), g)
    cyl_z("fg_cap_screw", -0.005, -0.098, -0.092, 0.006, M("GunMetalMid"), g, verts=14)
    return "attach_foregrip.glb"

def build_ext_mag():
    clear(); setup_mats()
    g = "attach_ext_mag"
    # AABB .100 x .210 x .030, min (-.031,-.191,-.016)
    mag_loft("ext_mag", [(-0.008, 0.014), (0.000, -0.065),
                         (0.022, -0.138), (0.042, -0.176)],
             0.021, 0.028, M("GunMagSteel"), group=g)
    box("ext_mag_feed", -0.010, 0.012, 0.040, 0.014, 0.024, M("GunMetalMid"), g)
    for i in range(4):
        cyl_y("ext_mag_witness", 0.016 + i * 0.007, -0.100 - i * 0.018,
              0.003, 0.030, M("GunRubber"), g, verts=10)
    decal("mag35", 0.032, -0.155, 0.028, 0.024, -0.0155, g, atlas="cb")
    decal("made", 0.004, -0.060, 0.040, 0.011, 0.0155, g, atlas="cb")
    return "attach_ext_mag.glb"

def build_laser():
    clear(); setup_mats()
    g = "attach_laser"
    # AABB .070 x .044 x .026, min (-.029,-.017,-.013)
    loft_x("laser", [(-0.029, 0.004, 0.016, 0.011),
                     (0.004, 0.005, 0.018, 0.013),
                     (0.032, 0.004, 0.015, 0.011)], M("GunPolymer"), g)
    recess_panel(0.0, 0.004, 0.038, 0.020, -0.0115, g,
                 inner=M("GunPolymer"), frame=M("GunPolymer"))
    screw_torx(-0.018, 0.011, -0.012, 0.0028, g)
    screw_torx(0.016, -0.003, -0.012, 0.0028, g)
    cyl_x("laser_ring", 0.030, 0.038, 0.010, M("GunMetalDark"), g, cz=0.004, verts=20)
    cyl_x("laser_lens", 0.037, 0.041, 0.0065, M("GunLensRed"), g, cz=0.004, verts=16)
    box("laser_switch", -0.016, 0.021, 0.020, 0.007, 0.014, M("GunRubber"), g)
    for i in range(3):
        box("laser_switch_rib", -0.022 + i * 0.006, 0.0245, 0.003, 0.003,
            0.015, M("GunDetailDark"), g, bevel=0.0005)
    box("laser_clamp", 0.002, -0.014, 0.036, 0.007, 0.020, M("GunMetalMid"), g)
    decal("made", 0.0, 0.004, 0.032, 0.009, 0.0128, g, atlas="cb")
    return "attach_laser.glb"

BUILDERS = {
    "scope_2x": lambda: build_scope("scope_2x", 0.169, 0.060, 0.074),
    "scope_4x": lambda: build_scope("scope_4x", 0.212, 0.065, 0.076),
    "scope_8x": lambda: build_scope("scope_8x", 0.260, 0.071, 0.078),
    "red_dot": build_red_dot,
    "suppressor": build_suppressor,
    "foregrip": build_foregrip,
    "ext_mag": build_ext_mag,
    "laser": build_laser,
}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
