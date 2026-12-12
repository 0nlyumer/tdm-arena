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

# ---- RIDGE: mid bolt sniper (M24-type proportions, 1.09 m) ----
def build_ridge():
    clear(); setup_mats()
    stock_prism(0.0, 0.34, 0.035, -0.075, 0.046, M("GunPolymer"))
    box("cheek", 0.13, 0.045, 0.20, 0.022, 0.050, M("GunPolymer"))
    box("receiver", 0.44, 0.018, 0.26, 0.055, 0.050, M("GunMetalDark"))
    box("rail", 0.44, 0.052, 0.24, 0.012, 0.034, M("GunMetalMid"))
    cyl_x("barrel", 0.56, 1.06, 0.0135, M("GunMetalMid"), verts=24)
    cyl_x("muzzle", 1.04, 1.09, 0.017, M("GunMetalDark"), verts=24)
    prism("forend", [(0.52, -0.01), (0.82, -0.005), (0.84, -0.045), (0.54, -0.055)], 0.048, M("GunPolymer"))
    grip_prism(0.36, -0.03)
    trigger_group(0.40, 0.46, -0.035, -0.075)
    box("mag", 0.50, -0.075, 0.075, 0.075, 0.034, M("GunMagSteel"), group="mag")
    cyl_y("bolt", 0.40, 0.02, 0.008, 0.075, M("GunMetalMid"))
    for i in range(3):
        box("mag_rib", 0.50, -0.055 - i*0.024, 0.079, 0.007, 0.038, M("GunMetalDark"), group="mag")
        box("fore_slot", 0.62 + i*0.07, -0.03, 0.04, 0.012, 0.052, M("GunMetalDark"))
        box("brake_slot", 1.055 + i*0.012, 0.0, 0.006, 0.038, 0.02, M("GunMetalMid"))
    cyl_y("bolt_ball", 0.40, -0.005, 0.016, 0.05, M("GunMetalDark"), cy=0.045)
    cyl_y("screw1", 0.36, 0.01, 0.006, 0.056, M("GunMetalMid"))
    cyl_y("screw2", 0.52, 0.01, 0.006, 0.056, M("GunMetalMid"))
    box("floorplate", 0.50, -0.115, 0.08, 0.008, 0.038, M("GunMetalDark"), group="mag")
    scope(0.44, 0.055, 0.28, 0.022, "attach_scope_4x")
    suppressor(1.03, 0.19, 0.020)
    box("ext_mag", 0.50, -0.095, 0.080, 0.115, 0.036, M("GunMagSteel"), group="attach_ext_mag")
    return "gun_ridge_world.glb"

# ---- KITE: DMR semi (SKS-type proportions, 1.02 m, wood) ----
def build_kite():
    clear(); setup_mats()
    stock_prism(0.0, 0.36, 0.030, -0.070, 0.044, M("GunWood"))
    box("receiver", 0.46, 0.022, 0.28, 0.058, 0.048, M("GunMetalDark"))
    prism("handguard", [(0.58, 0.035), (0.86, 0.030), (0.87, -0.025), (0.59, -0.030)], 0.046, M("GunWood"))
    cyl_x("barrel", 0.84, 1.00, 0.010, M("GunMetalMid"), verts=20)
    cyl_x("muzzle", 0.99, 1.02, 0.013, M("GunMetalDark"), verts=20)
    grip_prism(0.38, -0.028)
    trigger_group(0.42, 0.48, -0.032, -0.070)
    mag_curve("mag", [(0.53, -0.05), (0.535, -0.10), (0.55, -0.145)], 0.024, 0.028, M("GunMagSteel"))
    box("rail", 0.46, 0.058, 0.22, 0.010, 0.032, M("GunMetalMid"))
    box("sight_front", 0.94, 0.045, 0.012, 0.055, 0.030, M("GunMetalDark"))
    scope(0.46, 0.060, 0.22, 0.019, "attach_scope_4x")
    suppressor(0.97, 0.17, 0.018)
    mag_curve("ext_mag", [(0.53, -0.05), (0.54, -0.12), (0.565, -0.185)], 0.026, 0.030, M("GunMagSteel"), group="attach_ext_mag")
    laser(0.80, -0.01, 0.036)
    return "gun_kite_world.glb"

# ---- HORNET: compact SMG (Vector-type proportions, 0.64 m) ----
def build_hornet():
    clear(); setup_mats()
    box("stock", 0.07, 0.01, 0.14, 0.075, 0.042, M("GunPolymer"))
    box("buttpad", 0.006, 0.0, 0.014, 0.095, 0.046, M("GunRubber"))
    box("receiver", 0.30, 0.015, 0.34, 0.085, 0.054, M("GunPolymer"))
    box("upper", 0.32, 0.068, 0.30, 0.030, 0.048, M("GunMetalDark"))
    box("rail", 0.32, 0.088, 0.30, 0.010, 0.032, M("GunMetalMid"))
    prism("fore", [(0.44, -0.02), (0.52, -0.02), (0.50, -0.115), (0.43, -0.11)], 0.038, M("GunPolymer"))
    grip_prism(0.24, -0.028, 0.105)
    trigger_group(0.28, 0.34, -0.03, -0.068)
    box("mag", 0.385, -0.115, 0.042, 0.17, 0.032, M("GunMagSteel"), group="mag")
    cyl_x("barrel", 0.47, 0.60, 0.011, M("GunMetalMid"), verts=20)
    cyl_x("muzzle", 0.59, 0.64, 0.015, M("GunMetalDark"), verts=20)
    # detail: panel lines, port, selector, mag/fore ribs, rail slots
    for side in (-1, 1):
        box("panel", 0.30, 0.02, 0.26, 0.045, 0.004, M("GunMetalDark"), cy=side*0.028)
        box("port", 0.36, 0.045, 0.07, 0.022, 0.004, M("GunMetalMid"), cy=side*0.029)
    cyl_y("selector", 0.27, -0.005, 0.009, 0.062, M("GunMetalMid"))
    cyl_y("pin1", 0.18, 0.03, 0.006, 0.060, M("GunMetalMid"))
    cyl_y("pin2", 0.44, 0.03, 0.006, 0.060, M("GunMetalMid"))
    for i in range(5):
        box("mag_rib", 0.385, -0.06 - i*0.032, 0.046, 0.008, 0.036, M("GunMetalDark"), group="mag")
        box("rail_slot", 0.20 + i*0.055, 0.094, 0.012, 0.006, 0.034, M("GunMetalDark"))
    for i in range(3):
        box("fore_rib", 0.475, -0.05 - i*0.028, 0.055, 0.009, 0.042, M("GunMetalDark"))
    box("cheek", 0.07, 0.055, 0.12, 0.02, 0.046, M("GunRubber"))
    red_dot(0.32, 0.092, scale=0.9)
    suppressor(0.58, 0.15, 0.017)
    box("ext_mag", 0.385, -0.145, 0.046, 0.23, 0.034, M("GunMagSteel"), group="attach_ext_mag")
    laser(0.46, 0.03, 0.038)
    return "gun_hornet_world.glb"

# ---- SIDEARM: pistol (0.22 m) ----
def build_pistol():
    clear(); setup_mats()
    box("slide", 0.115, 0.035, 0.20, 0.042, 0.034, M("GunMetalDark"))
    box("frame", 0.105, 0.002, 0.18, 0.028, 0.032, M("GunPolymer"))
    cyl_x("barrel", 0.20, 0.225, 0.009, M("GunMetalMid"), cz=0.035, verts=16)
    for i in range(5):
        box("serration", 0.035 + i*0.012, 0.035, 0.005, 0.036, 0.037, M("GunMetalMid"), bevel=0.0008)
    box("sight_rear", 0.025, 0.062, 0.018, 0.014, 0.030, M("GunMetalDark"))
    box("sight_front", 0.20, 0.062, 0.008, 0.014, 0.008, M("GunMetalDark"))
    prism("grip", [(0.045, -0.01), (0.095, -0.01), (0.075, -0.135), (0.030, -0.125)], 0.034, M("GunPolymer"))
    trigger_group(0.10, 0.15, -0.012, -0.05)
    box("mag_base", 0.052, -0.138, 0.052, 0.014, 0.036, M("GunRubber"), group="mag")
    for i in range(4):
        box("serration_f", 0.165 + i*0.012, 0.035, 0.005, 0.036, 0.037, M("GunMetalMid"), bevel=0.0008)
        box("grip_rib", 0.055 - i*0.004, -0.045 - i*0.024, 0.048, 0.007, 0.037, M("GunMetalDark"), bevel=0.0008)
    for side in (-1, 1):
        box("port", 0.13, 0.04, 0.055, 0.02, 0.003, M("GunMetalMid"), cy=side*0.018)
    box("beavertail", 0.028, -0.008, 0.03, 0.014, 0.03, M("GunPolymer"))
    cyl_y("mag_release", 0.085, -0.02, 0.007, 0.04, M("GunMetalMid"))
    box("takedown", 0.115, -0.002, 0.03, 0.008, 0.036, M("GunMetalMid"))
    red_dot(0.09, 0.055, scale=0.62)
    suppressor(0.21, 0.13, 0.015)
    box("ext_mag", 0.052, -0.165, 0.046, 0.07, 0.034, M("GunMagSteel"), group="attach_ext_mag")
    laser(0.16, -0.012, 0.0)
    return "gun_pistol_world.glb"

# ---- PUMP: pump shotgun (1.04 m) ----
def build_pump():
    clear(); setup_mats()
    stock_prism(0.0, 0.34, 0.032, -0.072, 0.046, M("GunWood"))
    box("receiver", 0.44, 0.018, 0.24, 0.068, 0.052, M("GunMetalDark"))
    cyl_x("barrel", 0.54, 1.02, 0.014, M("GunMetalMid"), cz=0.032, verts=24)
    cyl_x("tube", 0.54, 0.96, 0.012, M("GunMetalDark"), cz=-0.008, verts=20)
    prism("pump", [(0.62, 0.012), (0.82, 0.012), (0.83, -0.038), (0.63, -0.040)], 0.052, M("GunWood"))
    for i in range(6):
        box("pump_rib", 0.65 + i*0.03, -0.014, 0.010, 0.056, 0.055, M("GunWood"), bevel=0.001)
    grip_prism(0.36, -0.03)
    trigger_group(0.40, 0.46, -0.035, -0.075)
    box("sight", 0.98, 0.058, 0.010, 0.022, 0.010, M("GunMetalDark"))
    cyl_x("choke", 1.00, 1.06, 0.017, M("GunMetalDark"), cz=0.032, group="attach_choke", verts=24)
    for i in range(4):
        cyl_z("shell", 0.10 + i*0.045, -0.055, -0.005, 0.011, M("GunWood"), group="attach_bullet_loops", cy=0.032, verts=12)
    return "gun_pump_world.glb"

# ---- CROSSBOW (0.85 m) ----
def build_crossbow():
    clear(); setup_mats()
    stock_prism(0.0, 0.30, 0.028, -0.068, 0.044, M("GunPolymer"))
    box("rail_body", 0.48, 0.018, 0.52, 0.045, 0.042, M("GunMetalDark"))
    grip_prism(0.32, -0.025)
    trigger_group(0.36, 0.42, -0.028, -0.065)
    prism("fore", [(0.55, -0.01), (0.63, -0.01), (0.61, -0.10), (0.54, -0.095)], 0.038, M("GunPolymer"))
    # limbs swept back + string
    for side in (-1, 1):
        prism("limb", [(0.78, 0.02), (0.84, 0.03), (0.70, 0.045), (0.66, 0.03)],
              0.30, M("GunPolymer"), cy=side*0.17)
        box("cam", 0.68, 0.035, 0.05, 0.05, 0.018, M("GunMetalMid"), cy=side*0.33)
    box("string", 0.68, 0.038, 0.006, 0.006, 0.68, M("GunRubber"))
    cyl_x("bolt", 0.45, 0.84, 0.004, M("GunMetalMid"), cz=0.045, verts=10)
    prism("bolt_tip", [(0.84, 0.038), (0.88, 0.045), (0.84, 0.052)], 0.008, M("GunMetalMid"))
    box("quiver", 0.30, -0.09, 0.26, 0.05, 0.06, M("GunPolymer"), group="attach_quiver")
    for side in (-1, 1):
        cyl_z("cam_disc", 0.68, 0.012, 0.058, 0.032, M("GunMetalDark"), cy=side*0.33)
        box("limb_tip", 0.80, 0.032, 0.07, 0.03, 0.05, M("GunMetalDark"), cy=side*0.10)
        box("fletch", 0.48, 0.045, 0.05, 0.004, 0.03, M("GunRubber"), cy=side*0.016)
    for i in range(6):
        box("rail_slot", 0.34 + i*0.06, 0.043, 0.014, 0.006, 0.034, M("GunMetalMid"))
    box("stirrup", 0.80, -0.045, 0.10, 0.012, 0.16, M("GunMetalDark"))
    box("cheek", 0.14, 0.04, 0.16, 0.02, 0.048, M("GunRubber"))
    box("serving", 0.68, 0.038, 0.014, 0.012, 0.20, M("GunMetalMid"))
    scope(0.42, 0.042, 0.20, 0.018, "attach_scope_4x")
    return "gun_crossbow_world.glb"

# ---- PAN melee ----
def build_pan():
    clear(); setup_mats()
    cyl_z("pan_base", 0.34, -0.012, 0.0, 0.135, M("GunMetalDark"), verts=36)
    cyl_z("pan_rim", 0.34, 0.0, 0.035, 0.145, M("GunMetalMid"), verts=36)
    box("handle", 0.10, 0.005, 0.22, 0.016, 0.034, M("GunRubber"))
    cyl_z("hole", 0.015, -0.004, 0.016, 0.011, M("GunMetalMid"), verts=16)
    return "gun_pan_world.glb"

# ---- MACHETE melee ----
def build_machete():
    clear(); setup_mats()
    prism("blade", [(0.14, -0.028), (0.52, -0.020), (0.60, 0.012),
                    (0.55, 0.045), (0.16, 0.038)], 0.006, M("GunMetalMid"))
    prism("edge", [(0.16, -0.034), (0.52, -0.026), (0.60, 0.010),
                   (0.52, -0.018), (0.16, -0.024)], 0.004, M("GunMagSteel"))
    box("guard", 0.135, 0.004, 0.014, 0.085, 0.020, M("GunMetalDark"))
    box("handle", 0.065, 0.004, 0.13, 0.036, 0.028, M("GunWood"))
    box("pommel", 0.004, 0.004, 0.014, 0.044, 0.032, M("GunMetalDark"))
    return "gun_machete_world.glb"


# ---- CROWBAR melee (0.60 m, red painted hex bar + claw fork) ----
def build_crowbar():
    clear(); setup_mats()
    mat("GunCrowbarRed", (0.42, 0.05, 0.04), 0.45, 0.55)
    cyl_x("shaft", 0.05, 0.50, 0.0135, M("GunCrowbarRed"), verts=6)
    cyl_x("grip", 0.015, 0.155, 0.0165, M("GunRubber"), verts=14)
    for i in range(4):
        cyl_x("grip_rib", 0.035 + i*0.032, 0.043 + i*0.032, 0.0175,
              M("GunMetalDark"), verts=14)
    prism("chisel", [(-0.035, -0.004), (0.02, -0.013), (0.02, 0.013),
                     (-0.035, 0.004)], 0.020, M("GunMetalMid"))
    # bent claw: three pitched segments + split fork prongs
    box("claw1", 0.515, -0.012, 0.055, 0.024, 0.024, M("GunCrowbarRed"), rot_y=0.45)
    box("claw2", 0.548, -0.045, 0.055, 0.022, 0.026, M("GunCrowbarRed"), rot_y=0.95)
    for side in (-1, 1):
        box("fork", 0.562, -0.082, 0.050, 0.016, 0.010, M("GunMetalMid"),
            cy=side*0.011, rot_y=1.35)
    return "gun_crowbar_world.glb"

# ---- SICKLE melee (0.52 m, curved blade + wood handle) ----
def build_sickle():
    clear(); setup_mats()
    cyl_x("handle", 0.0, 0.155, 0.016, M("GunWood"), verts=14)
    cyl_x("pommel", -0.008, 0.008, 0.019, M("GunMetalDark"), verts=14)
    cyl_x("ferrule", 0.145, 0.175, 0.018, M("GunMetalMid"), verts=14)
    cx, cz = 0.32, 0.10
    def arc(r, a0, a1, n=14):
        return [(cx + r*math.cos(math.radians(a0 + (a1-a0)*i/n)),
                 cz + r*math.sin(math.radians(a0 + (a1-a0)*i/n)))
                for i in range(n+1)]
    outer = arc(0.212, 218, 18)
    inner = arc(0.164, 18, 218)
    prism("blade", outer + inner, 0.005, M("GunMetalMid"), bevel=0.001)
    edge = arc(0.176, 30, 205) + arc(0.164, 205, 30)
    prism("edge", edge, 0.0035, M("GunMagSteel"), bevel=0.0008)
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
