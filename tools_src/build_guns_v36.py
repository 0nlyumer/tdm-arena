# TDM Arena v3.6 guns part 1 — own procedural models (no ripped assets).
# Unified metre scale: 1 unit = 1 m, +X = muzzle, Z up (Blender) ->
# glTF/Godot +X muzzle, +Y up. view_scale = 1.0 for these guns.
# Run: tools/blender -b --factory-startup -noaudio --python tools_src/build_guns_v36.py -- viper|bear|wasp|all
import bpy, bmesh, math, os, random, sys
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "project/assets/models_v03")
random.seed(36)
PARTS = []  # (obj, group)

def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    PARTS.clear()
    if '_DECAL_MATS' in globals():
        _DECAL_MATS.clear()  # factory reset ne atlas/material ura diye

# ---------- procedural textures (own, painted in code) ----------
def _vnoise_grid(n, seed):
    rng = random.Random(seed)
    return [[rng.random() for _ in range(n)] for _ in range(n)]

def _vnoise(grid, u, v):
    n = len(grid)
    x, y = u * n, v * n
    x0, y0 = int(x) % n, int(y) % n
    x1, y1 = (x0 + 1) % n, (y0 + 1) % n
    fx, fy = x - int(x), y - int(y)
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
    a = grid[y0][x0] * (1 - fx) + grid[y0][x1] * fx
    b = grid[y1][x0] * (1 - fx) + grid[y1][x1] * fx
    return a * (1 - fy) + b * fy

def make_tex(name, base, vary, wood=False, camo=False, rough_base=0.62):
    # Child BZ detailing system (BW plan Phase A): 1024px base-color +
    # procedural NORMAL (height->OpenGL, bx_pbr.py wala formula) +
    # ROUGHNESS map, teeno ek hi height field se taake grain/stipple/
    # checkering roshni mein asal depth parhay, painted-on nahi.
    # Height: wood = grain lines + laminate bands; polymer/bakelite =
    # diamond checkering/stipple; metal = machining lines + blotch +
    # scratch wear. Roughness height/wear se ulta chalta hai (ghisa
    # kinara zyada chamakta, gaddha zyada rough).
    S = 1024
    _seed = sum((i + 1) * ord(c) for i, c in enumerate(name))
    g1 = _vnoise_grid(8, _seed)
    g2 = _vnoise_grid(32, _seed * 7 + 1)
    g3 = _vnoise_grid(128, _seed * 13 + 2)
    kind = ("wood" if wood else "camo" if camo else
            "mag" if "magsteel" in name else
            "checker" if "bakelite" in name else
            "poly" if ("poly" in name or "stockgrey" in name or "tan" in name
                       or "beltbox" in name) else "metal")
    px = [0.0] * (S * S * 4)
    ht = [0.0] * (S * S)
    for y in range(S):
        v = y / S
        for x in range(S):
            u = x / S
            lo = _vnoise(g1, u, v)
            mid = _vnoise(g2, u, v)
            hi = _vnoise(g3, u, v)
            if kind == "wood":
                # grain runs along U: streak noise stretched in U,
                # thin dark grain lines warped by low-freq noise,
                # laminate bands (AK plywood tell) across V
                # CM: regular stripes kam — line/band amplitude aadhi,
                # warp zyada taake grain be-tarteeb parhay, print nahi
                streak = _vnoise(g2, u * 0.18, v * 4.0)
                line = 0.5 + 0.5 * math.sin(v * 340.0 + lo * 11.0
                                            + streak * 7.0 + mid * 2.5)
                band = 0.5 + 0.5 * math.sin(v * 26.0 + lo * 3.0
                                            + streak * 2.0)
                f = (0.88 + 0.11 * streak + 0.015 * band
                     - 0.04 * max(0.0, line - 0.90) * 4.0
                     + (hi - 0.5) * 0.05)
                r = base[0] * f * (1.0 + 0.05 * band)
                gg = base[1] * f
                b = base[2] * f * (1.0 - 0.06 * band)
                h = (0.55 + 0.14 * streak + 0.04 * band
                     - 0.12 * max(0.0, line - 0.90) * 3.0
                     + (hi - 0.5) * 0.06)
            elif kind == "camo":
                blotch = lo * 0.65 + mid * 0.35
                if blotch > 0.58:
                    f = 0.72 + (hi - 0.5) * 0.08
                elif blotch < 0.40:
                    f = 1.18 + (hi - 0.5) * 0.08
                else:
                    f = 0.96 + (hi - 0.5) * 0.08
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
                h = 0.5 + (mid - 0.5) * 0.25 + (hi - 0.5) * 0.18
            elif kind in ("poly", "checker"):
                # diamond checkering: do diagonal groove families;
                # poly par halka stipple, bakelite par gehra checker
                d1 = abs(((x + y) % 32) - 16) / 16.0
                d2 = abs(((x - y) % 32) - 16) / 16.0
                dia = min(d1, d2)
                depth = 0.55 if kind == "checker" else 0.16
                f = (1.0 - vary * 0.30 + (lo - 0.5) * vary * 0.55
                     + (mid - 0.5) * vary * 0.30 + (hi - 0.5) * 0.07
                     - (1.0 - dia) * (0.16 if kind == "checker" else 0.07))
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
                h = 0.35 + dia * depth + (hi - 0.5) * 0.10
            elif kind == "mag":
                # CW stamped steel mag; CZ wavy repeat khatam — band
                # phase seedha (lo warp band kinare lehrata tha), zor
                # blotch se badalta hai taake print-repeat na parhay,
                # groove/ridge naram taake geometry ribs se double
                # bump na banay. Period V ~0.16 tile = z ~32mm.
                band = (v * 6.25) % 1.0
                amp = 0.62 + 0.55 * lo
                groove = max(0.0, 1.0 - abs(band - 0.18) / 0.10) * amp
                ridge = max(0.0, 1.0 - abs(band - 0.34) / 0.09) * amp
                # DD bareek ribs: har main cycle mein 3 fine ribs —
                # peak ridge (0.34) par, trough groove (0.18) par,
                # darmiyan do extra bareek ribs geometry tris baghair
                fine = 0.5 + 0.5 * math.cos(
                    2 * math.pi * (band - 0.34) * 3.0)
                streak = _vnoise(g2, u * 6.0, v * 0.35)
                f = (1.0 - vary * 0.30 + (lo - 0.5) * vary * 0.85
                     + (mid - 0.5) * vary * 0.55 + (hi - 0.5) * 0.10
                     - groove * 0.26 + ridge * 0.22
                     + (fine - 0.5) * 0.11 * amp
                     + max(0.0, streak - 0.72) * 0.55)
                h = (0.54 + (mid - 0.5) * 0.18 + (hi - 0.5) * 0.10
                     - groove * 0.22 + ridge * 0.12
                     + (fine - 0.5) * 0.08 * amp)
                if (x + 3 * y) % 1543 == 0:
                    f *= 1.55; h -= 0.14   # bright scratch
                if (2 * x - y) % 2011 == 0:
                    f *= 0.55; h -= 0.10   # dark scuff
                r, gg, b = base[0] * f, base[1] * f, base[2] * f * 1.04
            else:  # metal: blued blotch, machining, scratch wear
                f = (1.0 - vary * 0.28 + (lo - 0.5) * vary * 0.55
                     + (mid - 0.5) * vary * 0.30 + (hi - 0.5) * 0.07)
                h = 0.52 + (mid - 0.5) * 0.16 + (hi - 0.5) * 0.10
                if (x + 2 * y) % 1223 == 0:
                    f *= 1.65; h -= 0.18   # bright scratch / edge wear
                if (x - 3 * y) % 2093 == 0:
                    f *= 1.35; h -= 0.12
                if (3 * x - y) % 1777 == 0:
                    f *= 0.55; h -= 0.10   # dark scuff
                if y % 4 == 0:
                    f *= 0.97; h -= 0.035  # fine machining lines
                r, gg, b = base[0] * f, base[1] * f, base[2] * f
            i = (y * S + x) * 4
            px[i] = round(min(max(r, 0.0), 1.0) * 48) / 48
            px[i + 1] = round(min(max(gg, 0.0), 1.0) * 48) / 48
            px[i + 2] = round(min(max(b, 0.0), 1.0) * 48) / 48
            px[i + 3] = 1.0
            ht[y * S + x] = h
    img = bpy.data.images.new(name, S, S)
    img.pixels = px
    img.pack()
    # normal (OpenGL Y+) + roughness from the same height field
    strength = {"wood": 1.9, "checker": 3.2, "poly": 2.2,
                "metal": 1.6, "camo": 1.8, "mag": 2.2}[kind]
    npx = [0.0] * (S * S * 4)
    rpx = [0.0] * (S * S * 4)
    for y in range(S):
        ym = ((y - 1) % S) * S
        yp = ((y + 1) % S) * S
        row = y * S
        for x in range(S):
            xm = (x - 1) % S
            xp = (x + 1) % S
            gx = (ht[row + xp] - ht[row + xm]) * strength
            gy = (ht[yp + x] - ht[ym + x]) * strength
            inv = 1.0 / math.sqrt(gx * gx + gy * gy + 1.0)
            i = (row + x) * 4
            npx[i] = round(((-gx * inv) * 0.5 + 0.5) * 64) / 64
            npx[i + 1] = round(((gy * inv) * 0.5 + 0.5) * 64) / 64
            npx[i + 2] = round((inv * 0.5 + 0.5) * 64) / 64
            npx[i + 3] = 1.0
            # uncha/ghisah hissa kam rough (chamak), gaddha zyada rough
            rv = rough_base + (0.52 - ht[row + x]) * 0.34
            rv = round(min(max(rv, 0.08), 1.0) * 32) / 32
            rpx[i] = rpx[i + 1] = rpx[i + 2] = rv
            rpx[i + 3] = 1.0
    nimg = bpy.data.images.new(name + "_normal", S, S)
    nimg.colorspace_settings.name = 'Non-Color'
    nimg.pixels = npx
    nimg.pack()
    rimg = bpy.data.images.new(name + "_rough", S, S)
    rimg.colorspace_settings.name = 'Non-Color'
    rimg.pixels = rpx
    rimg.pack()
    return (img, nimg, rimg)

MATS = {}
def mat(name, color, rough=0.6, metal=0.0, tex=None, emit=None,
        emit_strength=2.0):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if tex:
        # BZ: tex = (base, normal, rough) tuple from make_tex; puranay
        # single-image callers bhi chalte hain
        maps = tex if isinstance(tex, tuple) else (tex,)
        t = m.node_tree.nodes.new("ShaderNodeTexImage")
        t.image = maps[0]
        t.extension = 'REPEAT'
        m.node_tree.links.new(t.outputs["Color"], bsdf.inputs["Base Color"])
        if len(maps) > 1 and maps[1]:
            nt = m.node_tree.nodes.new("ShaderNodeTexImage")
            nt.image = maps[1]
            nt.extension = 'REPEAT'
            nm = m.node_tree.nodes.new("ShaderNodeNormalMap")
            nm.inputs["Strength"].default_value = 0.85
            m.node_tree.links.new(nt.outputs["Color"], nm.inputs["Color"])
            m.node_tree.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
        if len(maps) > 2 and maps[2]:
            rt = m.node_tree.nodes.new("ShaderNodeTexImage")
            rt.image = maps[2]
            rt.extension = 'REPEAT'
            m.node_tree.links.new(rt.outputs["Color"], bsdf.inputs["Roughness"])
    else:
        bsdf.inputs["Base Color"].default_value = (*color, 1)
    if emit:
        bsdf.inputs["Emission Color"].default_value = (*emit, 1)
        bsdf.inputs["Emission Strength"].default_value = emit_strength
    MATS[name] = m
    return m

def setup_mats():
    MATS.clear()
    metal_tex = make_tex("tex_metal", (0.16, 0.17, 0.19), 0.35, rough_base=0.37)
    poly_tex = make_tex("tex_poly", (0.10, 0.10, 0.11), 0.30, rough_base=0.82)
    wood_tex = make_tex("tex_wood", (0.27, 0.135, 0.062), 0.2, wood=True, rough_base=0.54)
    bake_tex = make_tex("tex_bakelite", (0.135, 0.052, 0.028), 0.2, rough_base=0.50)
    mag_tex = make_tex("tex_magsteel", (0.235, 0.24, 0.245), 0.34,  # CW stamped band/scratch, flat grey nahi
                       rough_base=0.46)
    mat("GunMetalDark", None, 0.37, 0.88, metal_tex)  # AV blued sheen
    # CB: mid metal (rail teeth/screws/bolt) bhi shared tex_metal par —
    # flat grey slab read khatam, naya texture pack mein nahi barhta
    mat("GunMetalMid", None, 0.5, 0.8, metal_tex)
    # bright worn steel: bolt carriers, M249 grey receiver, SKS bayonet
    mat("GunSteelBright", None, 0.34, 0.9, metal_tex)  # CG shared PBR
    mat("GunPolymer", None, 0.82, 0.0, poly_tex)
    mat("GunPolymerGrey", (0.20, 0.21, 0.22), 0.85, 0.0)
    mat("GunWood", None, 0.54, 0.0, wood_tex)  # AV oiled wood
    mat("GunBakelite", None, 0.5, 0.0, bake_tex)
    mat("GunShellRed", (0.42, 0.05, 0.04), 0.55, 0.0)
    mat("GunBrass", (0.45, 0.32, 0.12), 0.35, 0.9)
    mat("GunMagSteel", None, 0.48, 0.35, mag_tex)  # CW steel sheen, band roshni pakray
    mat("GunRubber", (0.05, 0.05, 0.06), 0.95, 0.0)
    mat("GunDetailDark", (0.006, 0.006, 0.007), 0.98, 0.0)  # BB recess gehra
    # CR: recess inner kaala slot tha — mid-tone stamped steel (flat,
    # metallic kam taake diffuse parhay); bolt silver flat (textured
    # SteelBright metallic zyada honay se kaala parhta tha); eyecup
    # asal rubber kaala (GunRubber 0.05 grey parhta tha)
    mat("GunRecessInner", (0.034, 0.036, 0.040), 0.62, 0.35)
    mat("GunBoltSilver", (0.145, 0.152, 0.16), 0.46, 0.32)  # CT safed rectangle naram, worn steel
    mat("GunBoltWear", (0.285, 0.29, 0.295), 0.28, 0.55)  # CW wear kinara door se bhi parhay
    mat("GunEyecup", (0.013, 0.013, 0.014), 0.96, 0.0)
    MATS["GunEyecup"].use_backface_culling = False  # DY open eyecup andar wall parhay, khokhla nahi
    mat("GunLensRed", (0.25, 0.02, 0.02), 0.25, 0.0, emit=(1, 0.08, 0.05))
    # CW red-dot lens: coated gehra ruby glass, halki laal jhalak —
    # side se orange emissive disc nahi (dot alag chhota bright hai)
    # DB coated reflection: purple-ruby base + rough 0.04/metal 0.62,
    # convex shoulder par safed highlight + rang-birangi jhalak parhay
    mat("GunLensDot", (0.020, 0.003, 0.014), 0.10, 0.35,
        emit=(0.30, 0.015, 0.01), emit_strength=0.10)  # DS metal kam, reflection stripes naram
    mat("GunDotBright", (0.30, 0.01, 0.01), 0.3, 0.0,
        emit=(1, 0.05, 0.03), emit_strength=0.9)
    # DB scope coating: gehra neela glass, rough 0.05/metal 0.65 —
    # objective par asal coated reflection, flat grey-blue disc nahi
    # DS lens cap grey vertical reflection stripes: metal 0.65->0.30,
    # rough 0.05->0.16, gehra neela + halki coated emission — cap ab
    # coated glass parhta hai, grey mirror disc nahi
    mat("GunLensDark", (0.006, 0.016, 0.040), 0.16, 0.30,
        emit=(0.10, 0.25, 0.55), emit_strength=0.05)
    # DS side-knob/turret-cap untextured metal: textured cap face par
    # box-UV stripes parhti theen, knurl shading saaf parhay
    mat("GunMetalKnob", (0.011, 0.0115, 0.0125), 0.48, 0.62)  # EF cap flat grey disc khatam, anodized tube jaisa
    # DD lens refraction glint: coated glass ke andar offset inner
    # element jaisi cyan crescent jhalak (env probe nahi hai, is
    # liye geometry crescent shoulder par — highlight har angle par
    # lens ke andar parhta hai, painted safed dot nahi)
    # DF glint kinara naram: core halka gehra/kam emission, bahar
    # faint halo layer — sakht cyan sticker ki jagah 2-step gradient
    # DW glint painted sticker read kam: core gehra/kam saturated,
    # halo aur faint — 2-step gradient naram, cap par chipka nahi
    # DY glint aur ghula: rang desaturate (teal leaf read kam),
    # emission kam — lens coating jhalak, painted sticker nahi
    # EB glint painted leaf khatam: rang lens coating ke qareeb,
    # emission aadhi se kam — jhalak ghuli, sticker kinara nahi
    # ED glint dark crescent silhouette tha (lens se gehra) — rang
    # lens coating neelay ke qareeb halka, emission aur kam: jhalak
    # lens ke andar ghuli, painted kinara nahi
    # EF glint painted leaf aur ghula: halo rang lens base ke bilkul
    # qareeb + emission aadhi, core chhota/gehra — silhouette nahi,
    # sirf coating jhalak. Red-dot ruby par neela crescent alag
    # parhta tha: warm magenta-ruby glint alag material.
    # EH glint kaala leaf parhta tha (lens gradient se gehra) — ab
    # lens se halka bright coating crescent, rim arc geometry ke saath
    # EJ glint phir bhi gehra teal leaf parhta tha (halo lens
    # gradient se gehra) — rang aur bright, geometry rim-hug
    # crescent (lens_glint) ke saath patli coating jhalak
    mat("GunLensGlint", (0.058, 0.128, 0.200), 0.08, 0.20,
        emit=(0.35, 0.55, 0.72), emit_strength=0.060)
    mat("GunLensGlintSoft", (0.030, 0.072, 0.118), 0.10, 0.20,
        emit=(0.35, 0.55, 0.72), emit_strength=0.026)
    mat("GunLensGlintWarm", (0.150, 0.032, 0.092), 0.08, 0.20,
        emit=(0.65, 0.16, 0.40), emit_strength=0.065)
    mat("GunLensGlintWarmSoft", (0.085, 0.018, 0.055), 0.10, 0.20,
        emit=(0.65, 0.16, 0.40), emit_strength=0.028)
    # ED ring band smooth sheen patti: matte gehra untextured
    # (rough .52->.84, metal .45->.22) — chauri chamak tube mein ghuli
    mat("GunBandMatte", (0.0055, 0.0058, 0.0065), 0.92, 0.05)  # EJ eyecup ribs halki grey metallic banden theen: asal rubber matte gehra (band ab GunBandTex par hai, ye sirf ribs)
    # EH ring band extreme close par smooth slab tha, tube textured —
    # band/obj-ring ab wahi shared tex_metal (naya texture nahi), UV
    # scale tube jaisa 5.0 taake grain kinare par musalsal parhay.
    # Eyecup ribs GunBandMatte dark hi rehti hain (rubber read).
    mat("GunBandTex", None, 0.45, 0.80, metal_tex)
    # ED rear lens flat neela wash khatam: gehra coating, kam
    # emission, zyada specular — dome par gradient highlight parhay
    # EF rear flat navy: rough kam/metal zyada + emission kam —
    # 2-ring dome par asal specular gradient, flat wash nahi
    mat("GunLensRear", (0.005, 0.013, 0.037), 0.05, 0.68,
        emit=(0.06, 0.16, 0.38), emit_strength=0.018)
    # EH rear dome highlight light angle par nahi aata tha, lens flat
    # navy — centre fan halka coating core (inner element jhalak),
    # outer ring gehra: 2-step gradient, tris wahi
    # EJ core kinara sakht circle tha: darmiyani ring band alag
    # mid material, core specular zyada/emission kam — 3-step
    # gradient, har qadam chhota, tris wahi
    mat("GunLensRearMid", (0.007, 0.018, 0.046), 0.06, 0.62,
        emit=(0.08, 0.21, 0.47), emit_strength=0.024)
    mat("GunLensRearCore", (0.010, 0.025, 0.060), 0.04, 0.70,
        emit=(0.10, 0.26, 0.56), emit_strength=0.028)
    # EB eyecup inner element ring; ED halka metallic taake kinara
    # roshni pakray, tunnel mein retaining ring saaf parhay
    mat("GunInnerRing", (0.030, 0.031, 0.033), 0.45, 0.60)
    MATS["GunInnerRing"].use_backface_culling = False

M = lambda n: MATS[n]

UV_SCALE = {"GunWood": 2.4, "GunWalnut": 2.4, "GunBakelite": 5.0,
            "GunPolymer": 6.0, "GunMetalDark": 5.0, "GunMetalMid": 5.0,
            "GunMagSteel": 5.0, "GunTan": 5.0,
            "GunTanLight": 5.0, "GunTanDark": 5.0, "GunGreen": 3.0, "GunStockGrey": 5.0,
            "GunNickel": 5.0, "GunBeltBox": 5.0, "GunReceiverGrey": 5.0,
            "GunSteelBright": 5.0, "GunLimb": 5.0, "GunCastIron": 5.0,
            "GunBladeSteel": 5.0, "GunCrowbarRed": 5.0, "GunBandTex": 5.0}

def finish(obj, material, group="body", bevel=0.0025, keep_uv=False):
    if material:
        obj.data.materials.append(material)
    bpy.context.view_layer.objects.active = obj
    if bevel > 0:
        # BZ: bevel segments 1 -> 2-3, sharp prism kinare gol parhen
        mod = obj.modifiers.new("bev", 'BEVEL')
        mod.width = bevel
        mod.segments = 3 if bevel >= 0.0035 else 2 if bevel >= 0.0015 else 1
        mod.limit_method = 'ANGLE'
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except Exception:
            obj.modifiers.remove(mod)
    # BZ smooth shading: sab smooth, 38deg se tez kinara edge-split se
    # flat rehta hai, weighted normals bevel/gol surface saaf karte hain.
    # Faceted barrel/scope/suppressor khatam (BW systemic gap #1).
    me = obj.data
    for poly in me.polygons:
        poly.use_smooth = True
    for mname, mtype in (("esplit", 'EDGE_SPLIT'),
                         ("wnorm", 'WEIGHTED_NORMAL')):
        mod = obj.modifiers.new(mname, mtype)
        if mtype == 'EDGE_SPLIT':
            mod.split_angle = math.radians(38)
        else:
            mod.keep_sharp = True
            mod.weight = 50
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except Exception:
            obj.modifiers.remove(mod)
    if not keep_uv:
        # box-mapping UVs from world coords; BZ part-wise scale:
        # wood grain bara + lambai ke saath (side/top face par U = X),
        # metal/polymer fine. Scale material se, caller ko kuch nahi.
        scale = UV_SCALE.get(material.name, 4.0) if material else 4.0
        if not me.uv_layers:
            me.uv_layers.new(name="UVMap")
        uv = me.uv_layers.active.data
        mw = obj.matrix_world
        for poly in me.polygons:
            n = poly.normal
            ax = max(range(3), key=lambda i: abs(n[i]))
            for li in poly.loop_indices:
                v = mw @ me.vertices[me.loops[li].vertex_index].co
                a, b = [v[i] for i in range(3) if i != ax]
                uv[li].uv = (a * scale, b * scale)
    PARTS.append((obj, group))
    return obj

def box(name, cx, cz, sx, sz, width, material, group="body", cy=0.0, rot_y=0.0, bevel=0.0025):
    bpy.ops.mesh.primitive_cube_add(location=(cx, cy, cz))
    o = bpy.context.active_object
    o.name = name
    o.dimensions = (sx, width, sz)
    o.rotation_euler = (0, rot_y, 0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, material, group, min(bevel, min(sx, sz, width) * 0.3))

def bolt_detail(cx, cz, sx, sz, cy):
    """CV/CW: flat silver bolt rectangle par wear/groove — oopar
    bright ghisa kinara (CW mota + halka proud, door se parhay),
    darmiyan gehra groove, aagay extractor notch.
    3 bevel-0 box = 36 tris, bolt extent ke andar."""
    s = 1.0 if cy >= 0 else -1.0
    box("bolt_wear", cx - sx * 0.02, cz + sz * 0.30, sx * 0.90,
        max(0.0022, sz * 0.30), 0.0049, M("GunBoltWear"),
        cy=cy + s * 0.0002, bevel=0)
    box("bolt_groove", cx, cz - sz * 0.10, sx * 0.92,
        max(0.0024, sz * 0.22), 0.0045, M("GunDetailDark"), cy=cy, bevel=0)
    box("bolt_notch", cx + sx * 0.34, cz, max(0.003, sx * 0.07),
        sz * 0.72, 0.0045, M("GunDetailDark"), cy=cy, bevel=0)

def _band_cyl_uv(o, r, length):
    """EJ band box-UV side angle par vertical dhaariyan deta tha
    (dominant-axis switch par seam/stretch). Primitive cylinder
    ki wrap UV rakho, tube grain jaisi orientation/scale: texture
    U gun axis (length*5), V gird (circumference*5)."""
    me = o.data
    if not me.uv_layers:
        return False
    uv = me.uv_layers.active.data
    for loop in uv:
        u, v = loop.uv
        loop.uv = (v * length * 5.0, u * 2.0 * math.pi * r * 5.0)
    return True

def cyl_x(name, x1, x2, r, material, group="body", cz=0.0, cy=0.0, verts=20):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=abs(x2 - x1),
                                        location=((x1 + x2) / 2, cy, cz),
                                        rotation=(0, math.radians(90), 0))
    o = bpy.context.active_object
    o.name = name
    keep = bool(material and material.name == "GunBandTex"
                and _band_cyl_uv(o, r, abs(x2 - x1)))
    return finish(o, material, group, 0, keep_uv=keep)

def cyl_x_open(name, x1, x2, r, material, group="body", cz=0.0, cy=0.0, verts=20):
    # DN objective ring: cap wala cylinder lens/glint dhak deta tha
    # (front flat striped disc). Open tube = asal recess depth,
    # tris side-only 2*verts (cap bachat seg oopar par kharch).
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r,
                                        depth=abs(x2 - x1),
                                        end_fill_type='NOTHING',
                                        location=((x1 + x2) / 2, cy, cz),
                                        rotation=(0, math.radians(90), 0))
    o = bpy.context.active_object
    o.name = name
    keep = bool(material and material.name == "GunBandTex"
                and _band_cyl_uv(o, r, abs(x2 - x1)))
    return finish(o, material, group, 0, keep_uv=keep)

def cyl_y(name, cx, cz, r, length, material, group="body", cy=0.0, verts=14):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=length,
                                        location=(cx, cy, cz), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def cyl_z(name, cx, z1, z2, r, material, group="body", cy=0.0, verts=14):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=abs(z2 - z1),
                                        location=(cx, cy, (z1 + z2) / 2))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def cyl_y_open(name, cx, cz, r, length, material, group="body", cy=0.0, verts=14):
    # DS hidden caps funding (windage tube caps cap/tube ke andar thay)
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=length,
                                        end_fill_type='NOTHING',
                                        location=(cx, cy, cz), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def cyl_z_open(name, cx, z1, z2, r, material, group="body", cy=0.0, verts=14):
    # DS hidden caps funding (turret caps cap/tube ke andar thay)
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=abs(z2 - z1),
                                        end_fill_type='NOTHING',
                                        location=(cx, cy, (z1 + z2) / 2))
    o = bpy.context.active_object
    o.name = name
    return finish(o, material, group, 0)

def cyl_x_cap1(name, x1, x2, r, material, group="body", cz=0.0, cy=0.0,
               verts=20, cap_at="x2", dome=0.0):
    """DS tube + sirf visible cap fan (3*verts tris): doosra cap hamesha
    andar chhupa tha, us ki bachat knob knurl par kharch."""
    rings = []
    for x in (x1, x2):
        rings.append([(x, cy + r * math.cos(j * 2 * math.pi / verts),
                       cz + r * math.sin(j * 2 * math.pi / verts))
                      for j in range(verts)])
    verts_list = [v for ring in rings for v in ring]
    faces = [(j, (j + 1) % verts, verts + (j + 1) % verts, verts + j)
             for j in range(verts)]
    ci = len(verts_list)
    if cap_at == "x2":
        verts_list.append((x2 + dome, cy, cz))  # EB convex centre, tris wahi
        faces += [(ci, verts + j, verts + (j + 1) % verts)
                  for j in range(verts)]
    else:
        verts_list.append((x1 - dome, cy, cz))  # EB convex centre, tris wahi
        faces += [(ci, (j + 1) % verts, j) for j in range(verts)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts_list, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, material, group, 0)

def scope_rear_lens(x1, x2, r, group, cz=0.0):
    """EB rear lens flat cap nahi: cap fan centre 1.8mm peechay
    convex dome (tris wahi, smooth shading gol highlight) +
    inner element annulus ring (seg12, 24 tris; funding eyecup
    ribs verts -2 har site) — eyecup tunnel gehra kaala khokhla
    nahi, andar retaining ring parhta hai. Dome centre eyecup
    kinare se ab bhi recessed (x1 pehle jaisa)."""
    # ED dome 1.8->3.0mm (centre eyecup kinare se ab bhi ~1mm
    # recessed, AABB exact), rear coating material alag
    # EF single centre fan cone jaisa flat parhta tha: 2-ring dome
    # (mid ring rho .58r, x -2.16mm) gol normal gradient deta hai,
    # highlight dome par phailta hai. +48 tris, funding eyecup
    # ribs verts -4 har site (net 0).
    _seg = 24
    _rings = [(x2, r), (x1, r), (x1 - 0.00216, r * 0.58)]
    _vl = [(x, rho * math.cos(j * 2 * math.pi / _seg),
            cz + rho * math.sin(j * 2 * math.pi / _seg))
           for x, rho in _rings for j in range(_seg)]
    _ci = len(_vl); _vl.append((x1 - 0.0030, 0.0, cz))
    _fc = []
    for k in range(2):
        _fc += [(k * _seg + j, k * _seg + (j + 1) % _seg,
                 (k + 1) * _seg + (j + 1) % _seg, (k + 1) * _seg + j)
                for j in range(_seg)]
    _fc += [(_ci, 2 * _seg + (j + 1) % _seg, 2 * _seg + j)
            for j in range(_seg)]
    _me = bpy.data.meshes.new("scope_lens_rear")
    _me.from_pydata(_vl, [], _fc); _me.update()
    _o = bpy.data.objects.new("scope_lens_rear", _me)
    bpy.context.collection.objects.link(_o)
    bpy.context.view_layer.objects.active = _o
    # EH centre fan halka core; EJ darmiyani band mid material —
    # 3-step gradient, sakht aik circle ki jagah do naram qadam
    _me.materials.append(M("GunLensRear"))
    _me.materials.append(M("GunLensRearMid"))
    _me.materials.append(M("GunLensRearCore"))
    for _pi, _poly in enumerate(_me.polygons):
        _poly.material_index = (2 if _pi >= 2 * _seg
                                else 1 if _pi >= _seg else 0)
    finish(_o, None, group, 0)
    seg, xa = 12, x1 + 0.0002
    verts_list = []
    for rho in (r * 0.88, r * 1.22):
        for j in range(seg):
            a = j * 2 * math.pi / seg
            verts_list.append((xa, rho * math.cos(a), cz + rho * math.sin(a)))
    faces = [(j, seg + j, seg + (j + 1) % seg, (j + 1) % seg)
             for j in range(seg)]
    me = bpy.data.meshes.new("scope_eye_inner_ring")
    me.from_pydata(verts_list, [], faces); me.update()
    o = bpy.data.objects.new("scope_eye_inner_ring", me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, M("GunInnerRing"), group, 0)

def turret_tick(cx, top, group):
    """ED turret tick box cap top se coplanar tha (z-fight dhaariyan
    turrettop crop mein) — ab patla quad exact top par, cap 0.2mm
    neechay (caller), AABB exact, box 12 -> quad 2 tris."""
    verts = [(cx - 0.0009, -0.007, top), (cx + 0.0009, -0.007, top),
             (cx + 0.0009, 0.007, top), (cx - 0.0009, 0.007, top)]
    me = bpy.data.meshes.new("scope_turret_tick")
    me.from_pydata(verts, [], [(0, 1, 2, 3)]); me.update()
    o = bpy.data.objects.new("scope_turret_tick", me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, M("GunBoltWear"), group, 0)

def cyl_z_cap1(name, cx, z1, z2, r, material, group="body", cy=0.0,
               verts=20):
    """DW tube + sirf oopar cap fan (3*verts tris): turret cap ka
    neechay wala cap turret tube ke andar chhupa tha, bachat knob
    cap tick/numbering par kharch."""
    rings = []
    for z in (z1, z2):
        rings.append([(cx + r * math.cos(j * 2 * math.pi / verts),
                       cy + r * math.sin(j * 2 * math.pi / verts), z)
                      for j in range(verts)])
    verts_list = [v for ring in rings for v in ring]
    faces = [(j, (j + 1) % verts, verts + (j + 1) % verts, verts + j)
             for j in range(verts)]
    ci = len(verts_list)
    verts_list.append((cx, cy, z2))
    faces += [(ci, verts + j, verts + (j + 1) % verts)
              for j in range(verts)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts_list, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, material, group, 0)

def knob_y(name, cx, cz, r, length, material, group="body", cy=0.0, teeth=11):
    """DS side knob knurl: alternating-radius daant (seg 2*teeth) +
    outer bevel step ring (0.84r) + flat cap — plain disc khatam.
    Outer face cy+-length/2 exact (AABB wahi), max radius r exact.
    Tris: 3 rings side 4*seg... side 2 band*2*seg + caps 2*seg = 6*seg
    (teeth11 seg22 = 132; capped cyl cap ngon tris 4v-4 math)."""
    seg = teeth * 2
    s = 1.0 if cy >= 0 else -1.0
    y_in, y_out = cy - s * length / 2, cy + s * length / 2
    # DW cap face 0.12mm andar: numbering decal plane outer face
    # exact AABB par, tick flush — cap saada disc nahi raha
    y_face = y_out - s * 0.00012
    rings = []
    for y, rr, alt in ((y_in, r, True), (y_face - s * 0.0016, r, True),
                       (y_face, r * 0.84, False)):
        ring = []
        for j in range(seg):
            a = j * 2 * math.pi / seg
            rad = rr * (0.93 if alt and j % 2 else 1.0)
            ring.append((cx + rad * math.cos(a), y, cz + rad * math.sin(a)))
        rings.append(ring)
    verts_list = [v for ring in rings for v in ring]
    faces = []
    for i in range(2):
        for j in range(seg):
            k = (j + 1) % seg
            faces.append((i * seg + j, i * seg + k,
                          (i + 1) * seg + k, (i + 1) * seg + j))
    c0 = len(verts_list); verts_list.append((cx, y_in, cz))
    c1 = len(verts_list); verts_list.append((cx, y_face, cz))
    for j in range(seg):
        k = (j + 1) % seg
        faces.append((c0, k, j))
        faces.append((c1, 2 * seg + j, 2 * seg + k))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts_list, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    finish(o, material, group, 0)
    # DY tick safed parhay: textured GunSteelBright saaye mein kaala
    # slot tha — untextured GunBoltWear quad (box 12 -> quad 2 tris,
    # bachat numbering arc par). Numbering seedhi line ki jagah gol
    # arc strip (6 seg, rail_num cb atlas wahi, naya texture nahi):
    # digit top centre ki taraf, asal knob tartib. Kul 14 tris/knob
    # exact pehle jaisay, outer face y_out exact AABB.
    # EB tick chaura block nahi: 3.4mm -> 1.6mm patli index line
    # ED tick ab bhi chunky rectangle tha: 1.6->1.1mm, lambai kam
    # EH tick extreme close par chunky grey rectangle tha: 1.1->0.7mm,
    # lambai r*.48-.78 -> .56-.78, rang BoltWear->BoltSilver gehra
    # EJ tick ab bhi safed rectangle parhta tha: 0.7->0.55mm,
    # lambai .58-.76, rang RecessInner mid-grey (cap se contrast
    # barqarar, safed block nahi)
    _tv = [(cx - 0.000275, y_out, cz + r * 0.58),
           (cx + 0.000275, y_out, cz + r * 0.58),
           (cx + 0.000275, y_out, cz + r * 0.76),
           (cx - 0.000275, y_out, cz + r * 0.76)]
    _tm = bpy.data.meshes.new(name + "_tick")
    _tm.from_pydata(_tv, [], [(0, 1, 2, 3) if s < 0 else (0, 3, 2, 1)])
    _tm.update()
    _to = bpy.data.objects.new(name + "_tick", _tm)
    bpy.context.collection.objects.link(_to)
    bpy.context.view_layer.objects.active = _to
    finish(_to, M("GunRecessInner"), group, 0)  # EJ tick mid-grey
    # EB numbering: musalsal arc strip digit ko bend karti thi —
    # ab har number alag seedha quad (6 quad = 12 tris, strip
    # jitnay hi), radial tartib wahi, UV glyph par cropped
    # (rail_num "2 4 6 8 10 12": scale6, cell mein glyph
    # x 25+ci*36, y 39..81/120) taake digit bara/saaf parhay
    _mat_d = _decal_atlas("cb")
    _cu0, _cv0, _cu1, _cv1 = DECAL_CELLS["cb"]["rail_num"]
    # ED "2" oopar kinara kata tha: glyph UV exact kinare par tha
    # (39..81/120), filtering clip karti thi — padding ke saath
    # 36..84/120, quad thora bara taake digit size wahi rahay
    _vb = _cv0 + 0.30 * (_cv1 - _cv0)
    _vt = _cv0 + 0.70 * (_cv1 - _cv0)
    _av, _af, _auv = [], [], []
    for _i, (_ci, _ln) in enumerate(((0, 1), (2, 1), (4, 1),
                                     (6, 1), (8, 2), (11, 2))):
        _a = -math.pi / 2 + (_i - 2.5) * 0.36
        _d = (math.cos(_a), math.sin(_a))
        _t = (-math.sin(_a), math.cos(_a))
        _cc = (cx + r * 0.60 * _d[0], cz + r * 0.60 * _d[1])
        _hw = r * (0.055 if _ln == 1 else 0.095)
        _hr = r * 0.095
        _px0, _px1 = 22 + _ci * 36, 28 + (_ci + _ln) * 36 - 6
        _ua = _cu0 + (_px0 / 512) * (_cu1 - _cu0)
        _ub = _cu0 + (_px1 / 512) * (_cu1 - _cu0)
        if s > 0:
            _ua, _ub = _ub, _ua
        _base = len(_av)
        for _st, _sd, _uv in ((-1, 1, (_ua, _vb)), (1, 1, (_ub, _vb)),
                              (1, -1, (_ub, _vt)), (-1, -1, (_ua, _vt))):
            _av.append((_cc[0] + _st * _hw * _t[0] + _sd * _hr * _d[0],
                        y_out,
                        _cc[1] + _st * _hw * _t[1] + _sd * _hr * _d[1]))
            _auv.append(_uv)
        _af.append((_base, _base + 1, _base + 2, _base + 3))
    _am = bpy.data.meshes.new(name + "_num")
    _am.from_pydata(_av, [], _af); _am.update()
    _uvl = _am.uv_layers.new(name="UVMap")
    for _li, _loop in enumerate(_am.loops):
        _uvl.data[_li].uv = _auv[_loop.vertex_index]
    _ao = bpy.data.objects.new(name + "_num", _am)
    bpy.context.collection.objects.link(_ao)
    bpy.context.view_layer.objects.active = _ao
    finish(_ao, _mat_d, group, 0, keep_uv=True)
    return o

def prism(name, profile, width, material, group="body", cy=0.0, bevel=0.003):
    """Extrude side profile [(x,z),...] along Y."""
    n = len(profile)
    verts = [(x, cy - width / 2, z) for x, z in profile] + \
            [(x, cy + width / 2, z) for x, z in profile]
    faces = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))]
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, j + n, i + n))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, material, group, bevel)

# ---------- BZ detail helpers (BW plan Phase A.6) ----------
def recess_panel(cx, cz, sx, sz, cy, group="body", inner=None, frame=None):
    """Stamped recess asal depth ke saath (CM): bahar wala frame proud,
    phir do stepped kinare andar utarte hue, inner plate sab se gehra
    (+0.4mm) aur bare panel par stiffening ribs. Outer extent pehle
    jaisa exact (cy+2.3mm) — AABB/grip fit nahi badalta, lekin flat
    plate ki jagah roshni mein asal seedhi (step) parhti hai."""
    inner = inner or M("GunRecessInner")  # CR
    frame = frame or M("GunMetalDark")
    s = 1.0 if cy >= 0 else -1.0
    box("recess_in", cx, cz, sx, sz, 0.0012, inner, group,
        cy=cy - s * 0.0002, bevel=0)
    # stepped kinare: (inset, rail width, thickness, centre offset)
    for inset, rw, th, off in ((0.0, 0.0035, 0.003, 0.0008),
                               (0.0032, 0.0028, 0.0022, 0.0002),
                               (0.0062, 0.0020, 0.0016, -0.0001)):
        ix = min(inset, sx * 0.16); iz = min(inset, sz * 0.16)
        for dz in (sz / 2 - iz, -sz / 2 + iz):
            box("recess_fr", cx, cz + dz, sx + 0.004 - ix * 2, rw, th,
                frame, group, cy=cy + s * off, bevel=0)
        for dx in (sx / 2 - ix, -sx / 2 + ix):
            box("recess_fr", cx + dx, cz, rw, max(sz - iz * 2, 0.004), th,
                frame, group, cy=cy + s * off, bevel=0)
    if sx >= 0.045 and sz >= 0.020:  # stamped stiffening ribs andar
        for dz in (sz * 0.22, -sz * 0.22):
            box("recess_rib", cx, cz + dz, sx - 0.018, 0.0022, 0.0018,
                frame, group, cy=cy, bevel=0)

def screw_torx(x, z, cy, r=0.0045, group="body", verts=16):
    """Torx screw: head + cross slot + centre hole, side par proud."""
    cyl_y("screw", x, z, r, 0.004, M("GunMetalMid"), group, cy=cy, verts=verts)
    box("screw_slot", x, z, r * 1.5, 0.0016, 0.005, M("GunDetailDark"),
        group, cy=cy, bevel=0.0004)
    box("screw_slot2", x, z, 0.0016, r * 1.5, 0.005, M("GunDetailDark"),
        group, cy=cy, bevel=0.0004)

def pin_domed(x, z, half_w, r=0.004, group="body"):
    """Through pin, dono siron par domed caps (flat disc nahi)."""
    cyl_y("pin", x, z, r, half_w * 2, M("GunMetalMid"), group, verts=14)
    for s in (1, -1):
        bpy.ops.mesh.primitive_uv_sphere_add(
            segments=14, ring_count=8, radius=r * 1.25,
            location=(x, s * half_w, z))
        o = bpy.context.active_object
        o.name = "pin_dome"
        o.scale = (1.0, 0.55, 1.0)
        bpy.ops.object.transform_apply(location=False, rotation=False,
                                       scale=True)
        finish(o, M("GunMetalMid"), group, 0)

def vent_hole(x, z, cy, r=0.006, group="body", barrel=True):
    """Heat vent: rim ring + gehra inset + andar barrel jhalak."""
    s = 1.0 if cy >= 0 else -1.0
    cyl_y("vent_rim", x, z, r * 1.25, 0.003, M("GunMetalDark"), group,
          cy=cy, verts=12)
    cyl_y("vent_in", x, z, r, 0.004, M("GunDetailDark"), group,
          cy=cy - s * 0.001, verts=12)
    if barrel:
        cyl_y("vent_barrel", x, z, r * 0.34, 0.004, M("GunMetalMid"),
              group, cy=cy - s * 0.002, verts=12)

def knurl_ring_x(x, r, group="body", cz=0.0, n=16, w=0.008, verts=24):
    """Knurled ring barrel/muzzle axis par: chhotay daant circumference par."""
    cyl_x("knurl_base", x - w / 2, x + w / 2, r, M("GunMetalMid"), group,
          cz=cz, verts=verts)  # DW scope mag base 23 funding
    for i in range(n):
        ang = i * 2 * math.pi / n
        o = box("knurl_tooth", x, cz + math.sin(ang) * r, w * 0.8, 0.0035,
                0.0035, M("GunMetalDark"), group,
                cy=math.cos(ang) * r, bevel=0.0006)
        o.rotation_euler = (ang, 0, 0)

def picatinny(x1, x2, z_base, width=0.034, group="body", step=0.0185, material=None):
    """Asal picatinny profile: trapezoid teeth + gehra slot floor.
    z_base = rail neechay ki satah, teeth upar +0.008 tak."""
    box("rail_base", (x1 + x2) / 2, z_base + 0.002, x2 - x1, 0.005,
        width, material or M("GunMetalMid"), group, bevel=0.001)
    box("rail_slotfloor", (x1 + x2) / 2, z_base + 0.0048, x2 - x1, 0.0016,
        width * 0.72, M("GunDetailDark"), group, bevel=0.0005)
    x = x1 + step / 2
    while x < x2 - 0.004:
        prism("rail_tooth",
              [(x - 0.0062, z_base + 0.004), (x + 0.0062, z_base + 0.004),
               (x + 0.0042, z_base + 0.0115), (x - 0.0042, z_base + 0.0115)],
              width, material or M("GunMetalMid"), group, bevel=0.0008)
        x += step

def _superellipse(a, exp=0.72):
    c = math.cos(a)
    return math.copysign(abs(c) ** exp, c), \
        math.copysign(abs(math.sin(a)) ** exp, math.sin(a))

def _loft_mesh(name, rings, material, group, uv_rows=None, caps="both"):
    """rings: list of vertex rings (same count), caps dono siron par.
    uv_rows (DB mag): har ring ke liye v, u = j/seg*2 — texture band
    centreline ke saath chalta hai, world-Z box UV se misalign nahi."""
    seg = len(rings[0])
    # DD UV seam fix: uv_rows ho to har ring ka pehla vertex akhir
    # mein duplicate (u=2.0) — pehle wrap quad u 1.857->0 poori
    # texture ulta sample karta tha, mag ke aglay kinare par seam
    # smeared band parhta tha. Tris +0, sirf duplicate verts.
    stride = seg + 1 if uv_rows is not None else seg
    if uv_rows is not None:
        rings = [ring + [ring[0]] for ring in rings]
    verts = [v for ring in rings for v in ring]
    faces = []
    for i in range(len(rings) - 1):
        for j in range(seg):
            k = j + 1 if uv_rows is not None else (j + 1) % seg
            faces.append((i * stride + j, i * stride + k,
                          (i + 1) * stride + k, (i + 1) * stride + j))
    # DS caps option: bell loft ke dono cap chhupay thay (rear tube
    # andar, front recess peechay) — bachat inner sleeve par
    c0 = c1 = None
    if caps in ("both", "rear"):
        c0 = len(verts)
        verts.append(tuple(sum(v[i] for v in rings[0][:seg]) / seg
                           for i in range(3)))
    if caps in ("both", "front"):
        c1 = len(verts)
        verts.append(tuple(sum(v[i] for v in rings[-1][:seg]) / seg
                           for i in range(3)))
    base = (len(rings) - 1) * stride
    for j in range(seg):
        k = j + 1 if uv_rows is not None else (j + 1) % seg
        if c0 is not None:
            faces.append((c0, k, j))
        if c1 is not None:
            faces.append((c1, base + j, base + k))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    if uv_rows is not None:
        uv_layer = me.uv_layers.new(name="UVMap")
        for poly in me.polygons:
            for li in poly.loop_indices:
                vi = me.loops[li].vertex_index
                if vi < len(rings) * stride:
                    uv_layer.data[li].uv = ((vi % stride) / seg * 2.0,
                                            uv_rows[vi // stride])
                else:  # caps: darmiyan v
                    uv_layer.data[li].uv = (0.5, uv_rows[0] if vi == c0
                                            else uv_rows[-1])
        return finish(o, material, group, 0, keep_uv=True)
    return finish(o, material, group, 0)

def loft_x(name, stations, material, group="body", seg=14, exp=0.72, caps="both"):
    """Gol cross-section loft lambai (X) ke saath — stock/handguard/
    receiver cover. stations: (x, cz, half_h, half_w[, cy])."""
    rings = []
    for st in stations:
        x, cz, hh, hw = st[:4]
        cy = st[4] if len(st) > 4 else 0.0
        ring = []
        for j in range(seg):
            a = j * 2 * math.pi / seg
            sy, sz = _superellipse(a, exp)
            ring.append((x, cy + sy * hw, cz + sz * hh))
        rings.append(ring)
    return _loft_mesh(name, rings, material, group, caps=caps)

def loft_z(name, stations, material, group="body", seg=14, exp=0.72):
    """Gol cross-section loft grip axis (Z) ke saath, palm swell ke liye.
    stations: (z, cx, half_x, half_y)."""
    rings = []
    for z, cx, hx, hy in stations:
        ring = []
        for j in range(seg):
            a = j * 2 * math.pi / seg
            sx, sy = _superellipse(a, exp)
            ring.append((cx + sx * hx, sy * hy, z))
        rings.append(ring)
    return _loft_mesh(name, rings, material, group)

def lens_glint(x_front, cz, r, group, warm=False):
    """DK arc-ribbon glint (proud kam 0.08/0.20mm, n=8): DI DF 2-layer loft ka core close crop mein
    octagon polygon shard parhta tha (seg8 cap silhouette). Ab dono
    layer lens shoulder ke saath tapered arc ribbon hain (halo chaura
    faint, core patla tez, siron par width sin-taper se zero, ends
    andar curl) — kinara gol curve, shard khatam. 10 seg x 2 layer
    = 40 tris (pehle 96), bachat 56 lens seg wapas oopar (decagon
    faceting fix) par kharch, net <=0 har site. Ribbon lens cap se
    0.15/0.35mm proud, bahar kinara slope drop follow karta hai;
    front extent ring/dot ke andar (falcon scope par lens hi front
    hai, wahan +0.35mm, gun AABB muzzle se peechay)."""
    def ribbon(name, span, rho_out, width, proud, material):
        # EJ symmetric taper+curl leaf/shark-fin deta tha (nok
        # andar ki taraf). Ab asymmetric crescent: bahar kinara
        # rim circle par sabit, andar kinara taper se bahar
        # kinare se milta hai — sliver rim se chipka, leaf nahi.
        n = 9  # DM kinara smooth (funding battery/eyecup site par)
        theta0 = 0.75  # DS oopar-left zyada wazeh  # oopar + decal side (-y), DF wahi jagah
        verts = []
        for i in range(n + 1):
            t = i / n
            theta = theta0 + (t - 0.5) * span
            taper = math.sin(math.pi * t) ** 1.5
            for rho in (r * (rho_out - width * taper),
                        r * rho_out):
                drop = r * 0.55 * max(0.0, rho / r - 0.72) ** 2
                verts.append((x_front + proud - drop,
                              -rho * math.sin(theta),
                              cz + rho * math.cos(theta)))
        faces = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2)
                 for i in range(n)]
        me = bpy.data.meshes.new(name)
        me.from_pydata(verts, [], faces)
        me.update()
        o = bpy.data.objects.new(name, me)
        bpy.context.collection.objects.link(o)
        bpy.context.view_layer.objects.active = o
        return finish(o, material, group, 0)
    # DW painted crescent naram: halo chaura/faint, core patla/
    # chhota span, proud kam (0.05/0.12mm) — sticker kinara khatam,
    # jhalak lens ke andar ghuli parhay, tris wahi
    # DY halo chaura/faint, core patla/chhota span — kinara ghula
    # EB halo leaf silhouette ghula: span/width kam, proud
    # 0.02/0.06mm, core patla chhota — painted crescent nahi
    # ED halo/core aur chhotay patlay: painted crescent silhouette
    # khatam, sirf halki coating jhalak (tris wahi)
    # EF halo chaura lekin lens-rang/faint (gradient ghulna), core
    # chhota patla — painted crescent silhouette khatam; warm =
    # red-dot ruby coating jhalak, neela alag nahi
    # EH leaf lens ke darmiyan tairta tha — ab rim ke saath patli arc
    # (rho .70/.74, halo half-w .13->.065, core span .50->.85):
    # coating crescent kinare par, painted leaf nahi. Tris wahi.
    # EJ halo bahar rho .765 (lens cap kinara ~.775r), chauraai
    # .13r sirf darmiyan mein; core .755 par patli .035r line
    ribbon("lens_glint_soft", 1.35, 0.765, 0.13, 0.00002,
           M("GunLensGlintWarmSoft" if warm else "GunLensGlintSoft"))
    ribbon("lens_glint", 0.95, 0.755, 0.035, 0.00005,
           M("GunLensGlintWarm" if warm else "GunLensGlint"))


def mag_loft(name, centreline, half_thick, width, material, group="mag",
             ribs=True):
    """Smooth curved mag: Catmull-Rom centreline, gol cross-section,
    ribs radius-bump se curve follow karte hain (box ribs khatam)."""
    pts = [(float(x), float(z)) for x, z in centreline]
    ext = [pts[0]] + pts + [pts[-1]]
    samples = []
    nseg = 18  # DD 4 rib cycles ke liye zyada rings, seg 14->12 offset
    for i in range(len(pts) - 1):
        p0, p1, p2, p3 = ext[i], ext[i + 1], ext[i + 2], ext[i + 3]
        steps = max(2, nseg // (len(pts) - 1))
        for s in range(steps):
            t = s / steps
            t2, t3 = t * t, t * t * t
            samples.append(tuple(
                0.5 * ((2 * p1[d]) + (-p0[d] + p2[d]) * t
                       + (2 * p0[d] - 5 * p1[d] + 4 * p2[d] - p3[d]) * t2
                       + (-p0[d] + 3 * p1[d] - 3 * p2[d] + p3[d]) * t3)
                for d in range(2)))
    samples.append(pts[-1])
    rings = []
    uv_rows = []
    seg = 12
    for i, (x, z) in enumerate(samples):
        x2, z2 = samples[min(i + 1, len(samples) - 1)]
        x0, z0 = samples[max(i - 1, 0)]
        tx, tz = x2 - x0, z2 - z0
        tl = math.hypot(tx, tz) or 1.0
        nx, nz = tz / tl, -tx / tl  # thickness direction
        t = i / max(len(samples) - 1, 1)
        # DB rib alignment centreline UV par; DD 3 chaure cycles ki
        # jagah 4 bareek cycles (asal mag ribs qareeb hotay hain),
        # texture V phase waisa hi bandha — ridge (0.34) bump peak
        # par, groove (0.18) uthan se pehle, fine ribs texture mein.
        phase = (t - 0.06) / 0.88 * 4.0
        uv_rows.append(phase * 0.16 - 0.0256)
        bump = 1.0
        if ribs:
            env = (min(max((t - 0.06) / 0.06, 0.0), 1.0)
                   * min(max((0.94 - t) / 0.06, 0.0), 1.0))
            rib = 0.5 + 0.5 * math.cos(2 * math.pi * (phase - 0.5))
            bump = 1.0 + 0.068 * env * rib ** 2
        taper = 1.0 - 0.06 * t
        ring = []
        for j in range(seg):
            a = j * 2 * math.pi / seg
            sn, sy = _superellipse(a, 0.68)
            ring.append((x + nx * sn * half_thick * bump * taper,
                         sy * width / 2 * bump * taper,
                         z + nz * sn * half_thick * bump * taper))
        rings.append(ring)
    _loft_mesh(name, rings, material, group,
               uv_rows=uv_rows if ribs else None)
    (x1, z1), (x2, z2) = samples[-2], samples[-1]
    ang = math.atan2(z2 - z1, x2 - x1)
    box(name + "_base", x2, z2 - 0.003, half_thick * 2 + 0.002, 0.010,
        width + 0.002, M("GunMagSteel"), group,
        rot_y=-(ang + math.pi / 2), bevel=0.0015)

# ---------- engraving decal atlas (own markings, P- naam) ----------
_FONT = {
    'A': "01110 10001 10001 11111 10001 10001 10001",
    'B': "11110 10001 10001 11110 10001 10001 11110",
    'C': "01110 10001 10000 10000 10000 10001 01110",
    'D': "11100 10010 10001 10001 10001 10010 11100",
    'E': "11111 10000 10000 11110 10000 10000 11111",
    'F': "11111 10000 10000 11110 10000 10000 10000",
    'G': "01110 10001 10000 10111 10001 10001 01111",
    'H': "10001 10001 10001 11111 10001 10001 10001",
    'I': "01110 00100 00100 00100 00100 00100 01110",
    'K': "10001 10010 10100 11000 10100 10010 10001",
    'L': "10000 10000 10000 10000 10000 10000 11111",
    'M': "10001 11011 10101 10101 10001 10001 10001",
    'N': "10001 11001 10101 10011 10001 10001 10001",
    'O': "01110 10001 10001 10001 10001 10001 01110",
    'P': "11110 10001 10001 11110 10000 10000 10000",
    'R': "11110 10001 10001 11110 10100 10010 10001",
    'S': "01111 10000 10000 01110 00001 00001 11110",
    'T': "11111 00100 00100 00100 00100 00100 00100",
    'U': "10001 10001 10001 10001 10001 10001 01110",
    'V': "10001 10001 10001 10001 10001 01010 00100",
    'W': "10001 10001 10001 10101 10101 11011 10001",
    'Z': "11111 00001 00010 00100 01000 10000 11111",
    'J': "00111 00010 00010 00010 00010 10010 01100",
    'Q': "01110 10001 10001 10001 10101 10010 01101",
    'X': "10001 01010 00100 00100 00100 01010 10001",
    'Y': "10001 01010 00100 00100 00100 00100 00100",
    '0': "01110 10001 10011 10101 11001 10001 01110",
    '1': "00100 01100 00100 00100 00100 00100 01110",
    '2': "01110 10001 00001 00110 01000 10000 11111",
    '3': "11111 00010 00100 00010 00001 10001 01110",
    '4': "00010 00110 01010 10010 11111 00010 00010",
    '5': "11111 10000 11110 00001 00001 10001 01110",
    '6': "00110 01000 10000 11110 10001 10001 01110",
    '7': "11111 00001 00010 00100 01000 01000 01000",
    '8': "01110 10001 10001 01110 10001 10001 01110",
    '9': "01110 10001 10001 01111 00001 00010 01100",
    '-': "00000 00000 00000 01110 00000 00000 00000",
    '.': "00000 00000 00000 00000 00000 01100 01100",
    '/': "00001 00010 00010 00100 01000 01000 10000",
    ' ': "00000 00000 00000 00000 00000 00000 00000",
}
# CB: do atlas — "bz" pilot (bear/viper, UV baked, haath nahi lagana),
# "cb" batch + aane wali sab guns ke naam pehle se (shared ek file,
# har batch par naya atlas nahi). Dono shared_tex set mein external.
DECAL_TEXTS = {
    "bz": [("bear_name", "P-47 BEAR"), ("bear_cal", "7.62X39"),
           ("bear_sel", "AUTO SEMI"), ("viper_name", "P-416 VIPER"),
           ("viper_cal", "5.56 NATO"), ("viper_sel", "SAFE SEMI AUTO"),
           ("rail_num", "2 4 6 8 10 12"), ("serial", "NO 047-416"),
           ("mag30", "30"), ("made", "TDM ARENA")],
    "cb": [("ridge_name", "P-24 RIDGE"), ("ridge_cal", "7.62 NATO"),
           ("ridge_sel", "SAFE FIRE"),
           ("hornet_name", "P-UMP HORNET"), ("hornet_cal", "45 ACP"),
           ("hornet_sel", "SAFE SEMI AUTO"),
           ("wasp_name", "P-UZI WASP"), ("wasp_cal", "9X19"),
           ("wasp_sel", "SAFE SEMI AUTO"),
           ("falcon_name", "P-SCAR FALCON"), ("falcon_cal", "5.56 NATO"),
           ("falcon_sel", "SAFE SEMI AUTO"),
           ("marksman_name", "P-98 MARKSMAN"), ("marksman_cal", "7.62X54R"),
           ("longshot_name", "P-AWM LONGSHOT"),
           ("longshot_cal", "300 WIN MAG"),
           ("buzzsaw_name", "P-249 BUZZSAW"), ("buzzsaw_cal", "5.56 NATO"),
           ("buzzsaw_sel", "SAFE AUTO"),
           ("kite_name", "P-SKS KITE"), ("kite_cal", "7.62X39"),
           ("pump_name", "P-1897 PUMP"), ("pump_cal", "12 GAUGE"),
           ("twin_name", "P-686 TWIN"), ("twin_cal", "12 GAUGE"),
           ("pistol_name", "P-92 PISTOL"), ("pistol_cal", "9X19"),
           ("crossbow_name", "P-CROSSBOW"),
           ("rail_num", "2 4 6 8 10 12"), ("serial", "NO 024-UMP"),
           ("mag35", "35"), ("mag25", "25"), ("made", "TDM ARENA")],
}
DECAL_CELLS = {}   # atlas -> {name: (u0, v0, u1, v1)}
_DECAL_MATS = {}

def _decal_atlas(atlas="bz"):
    if atlas in _DECAL_MATS:
        return _DECAL_MATS[atlas]
    texts = DECAL_TEXTS[atlas]
    cols, cw = 2, 512
    rows = (len(texts) + cols - 1) // cols
    ch = 102 if atlas == "bz" else 120
    W, H = 1024, max(512, rows * ch)
    if atlas == "bz":
        H = 512
    cells = {}
    px = [0.0] * (W * H * 4)
    for idx, (key, text) in enumerate(texts):
        col, row = idx % cols, idx // cols
        ox, oy = col * cw, row * ch
        scale = max(2, min(9, (cw - 24) // max(len(text) * 6, 1)))
        tw = len(text) * 6 * scale - scale
        th = 7 * scale
        sx0 = ox + (cw - tw) // 2
        sy0 = oy + (ch - th) // 2
        for ci, ch_ in enumerate(text):
            glyph = _FONT.get(ch_, _FONT[' ']).split()
            for gy in range(7):
                for gx in range(5):
                    if glyph[gy][gx] != '1':
                        continue
                    for dy in range(scale):
                        for dx in range(scale):
                            X = sx0 + (ci * 6 + gx) * scale + dx
                            Y = sy0 + (6 - gy) * scale + dy
                            i = (Y * W + X) * 4
                            px[i] = px[i + 1] = px[i + 2] = 0.60
                            px[i + 3] = 0.88
        cells[key] = (ox / W, oy / H, (ox + cw) / W, (oy + ch) / H)
    img_name = "tex_decal_atlas" if atlas == "bz" else "tex_decal_atlas_cb"
    img = bpy.data.images.new(img_name, W, H, alpha=True)
    img.pixels = px
    img.pack()
    m = bpy.data.materials.new("GunDecal")
    m.use_nodes = True
    m.use_backface_culling = False
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.55
    bsdf.inputs["Metallic"].default_value = 0.2
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = img
    t.extension = 'CLIP'
    m.node_tree.links.new(t.outputs["Color"], bsdf.inputs["Base Color"])
    m.node_tree.links.new(t.outputs["Alpha"], bsdf.inputs["Alpha"])
    try:
        m.surface_render_method = 'BLENDED'
    except Exception:
        pass
    _DECAL_MATS[atlas] = m
    DECAL_CELLS[atlas] = cells
    MATS["GunDecal"] = m
    return m

def decal(key, cx, cz, sx, sz, cy, group="body", atlas="bz"):
    """Engraving/marking decal plane receiver side par. cy sign = side;
    far side par UV mirror taake text us taraf se seedha parha jaye."""
    mat_d = _decal_atlas(atlas)
    u0, v0, u1, v1 = DECAL_CELLS[atlas][key]
    if cy > 0:  # far side se +X ulta dikhta hai
        u0, u1 = u1, u0
    x1, x2 = cx - sx / 2, cx + sx / 2
    z1, z2 = cz - sz / 2, cz + sz / 2
    verts = [(x1, cy, z1), (x2, cy, z1), (x2, cy, z2), (x1, cy, z2)]
    me = bpy.data.meshes.new("decal_" + key)
    me.from_pydata(verts, [], [(0, 1, 2, 3)])
    me.update()
    uv_layer = me.uv_layers.new(name="UVMap")
    for li, uv in enumerate([(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
        uv_layer.data[li].uv = uv
    o = bpy.data.objects.new("decal_" + key, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    return finish(o, mat_d, group, 0, keep_uv=True)

def mag_curve(name, centreline, half_thick, width, material, group="mag", ribs=True):
    # BZ: purana prism+box-rib mag ab smooth mag_loft hai (sab builders)
    mag_loft(name, centreline, half_thick, width, material, group, ribs)

def trigger_group(x1, x2, z_top, z_bot):
    box("tg_front", x2, (z_top + z_bot) / 2, 0.007, z_top - z_bot, 0.010, M("GunMetalDark"))
    box("tg_bot", (x1 + x2) / 2, z_bot, x2 - x1, 0.007, 0.010, M("GunMetalDark"))
    box("trigger", (x1 + x2) / 2 - 0.008, (z_top + z_bot) / 2 + 0.008, 0.008,
        z_top - z_bot - 0.015, 0.008, M("GunMetalMid"), rot_y=0.35)

def red_dot(cx, rail_z, scale=1.0):
    # CI attachment detail: clamp mount + torx, hood walls, lens recess
    # rings, knurled turret, battery cap — extents pehle jaisay exact.
    g = "attach_red_dot"
    box("rd_mount", cx, rail_z + 0.007 * scale, 0.045 * scale, 0.014 * scale, 0.034, M("GunMetalDark"), g)
    box("rd_clamp", cx, rail_z + 0.003 * scale, 0.038 * scale, 0.006 * scale, 0.040, M("GunMetalMid"), g)
    for dx in (-0.014, 0.014):
        screw_torx(cx + dx * scale, rail_z + 0.007 * scale, -0.021, 0.0032, g, verts=12)  # DN funding turret/dot (3.2mm head)
    loft_x("rd_body", [(cx - 0.027 * scale, rail_z + 0.032 * scale, 0.017 * scale, 0.018),
                       (cx, rail_z + 0.033 * scale, 0.019 * scale, 0.020),
                       (cx + 0.027 * scale, rail_z + 0.032 * scale, 0.017 * scale, 0.018)],
           M("GunPolymer"), g)
    for sy in (0.019, -0.019):  # hood side walls + recess
        # DY panel peechay khiska: battery disc/slot/numbering panel
        # kinare ke peechay aadhi chhupti thi — ab pura saaf, AABB wahi
        recess_panel(cx - 0.006 * scale, rail_z + 0.032 * scale, 0.034 * scale, 0.020 * scale,
                     sy, g, inner=M("GunPolymer"), frame=M("GunPolymer"))
    # CZ gol dot + lens depth: ring peechay step, lens convex loft
    # (shoulder slope par coated highlight), dot 10-gon cylinder —
    # square dot/flat disc khatam. Front extent cx+0.030*scale exact.
    # Tris: dot +24, lens +12, ring/rear verts kam karke net -28.
    _lcz = rail_z + 0.034 * scale
    # DB lens depth: 4-station gehra convex (shoulder slope lamba,
    # front cap chhota) seg 18->14 + ring verts 20->18, net -4 tris
    cyl_x_cap1("rd_lens_ring", cx + 0.024 * scale, cx + 0.0284 * scale, 0.017 * scale, M("GunMetalDark"), g, cz=_lcz, verts=19, cap_at="x2")  # DW rear cap body andar, battery detail funding
    loft_x("rd_lens", [(cx + 0.0258 * scale, _lcz, 0.0145 * scale, 0.0145 * scale),
                       (cx + 0.0282 * scale, _lcz, 0.0149 * scale, 0.0149 * scale),
                       (cx + 0.0293 * scale, _lcz, 0.0122 * scale, 0.0122 * scale),
                       (cx + 0.0297 * scale, _lcz, 0.0095 * scale, 0.0095 * scale)],
           M("GunLensDot"), g, seg=16, exp=0.98)  # DI decagon fix, ribbon bachat
    lens_glint(cx + 0.0297 * scale, _lcz, 0.0149 * scale, g, warm=True)  # EF ruby warm
    cyl_x_cap1("rd_dot", cx + 0.0294 * scale, cx + 0.030 * scale,
          0.0017 * scale, M("GunDotBright"), g, cz=_lcz, verts=10, cap_at="x2")  # DW rear cap lens andar
    cyl_x("rd_rear_ring", cx - 0.030 * scale, cx - 0.024 * scale, 0.016 * scale, M("GunMetalDark"), g, cz=_lcz, verts=16)  # DK rear ring seg
    cyl_x_cap1("rd_rear", cx - 0.030 * scale, cx - 0.027 * scale, 0.013 * scale, M("GunLensDark"), g, cz=_lcz, verts=15, cap_at="x1")  # DW front cap andar, exact balance
    cyl_z("rd_turret", cx - 0.005, rail_z + 0.049 * scale, rail_z + 0.060 * scale, 0.011 * scale, M("GunMetalKnob"), g, verts=16)  # DS cap face stripes khatam  # DN turret 12-gon top par wazeh, restore
    for i in range(12):  # turret knurl daant
        a = i * math.pi / 6
        box("rd_turret_knurl", cx - 0.005 + math.cos(a) * 0.0115 * scale,
            rail_z + 0.055 * scale, 0.0025, 0.008 * scale, 0.0025,
            M("GunMetalDark"), g, cy=math.sin(a) * 0.0115 * scale, bevel=0)
    # DW battery cap flat disc khatam: coin slot + numbering dono
    # faces par (face 0.12mm andar, decal AABB exact), turret tick
    cyl_y("rd_battery", cx + 0.018 * scale, rail_z + 0.024 * scale, 0.008 * scale, 0.03976, M("GunMetalMid"), g, verts=15)
    for _s in (1, -1):
        box("rd_battery_slot", cx + 0.018 * scale, rail_z + 0.024 * scale,
            0.011 * scale, 0.0022, 0.0012, M("GunDetailDark"), g,
            cy=_s * 0.0194, bevel=0)
        # DW numbering recess panel kinare se bahar wale hisse par
        decal("rail_num", cx + 0.0215 * scale, rail_z + 0.0198 * scale,
              0.010 * scale, 0.0035, _s * 0.020, g, atlas="cb")
    box("rd_turret_tick", cx - 0.005, rail_z + 0.0594 * scale,
        0.012 * scale, 0.0012 * scale, 0.003, M("GunSteelBright"), g, bevel=0)
    decal("made", cx - 0.0075 * scale, rail_z + 0.032 * scale, 0.018 * scale, 0.007 * scale, -0.0205, g, atlas="cb")  # DM battery se 8.5mm gap, pura text saaf

def suppressor(x_start, length, r):
    # CI: weld rings, rear knurl, front cap recess, seam + marking.
    # Extents exact: x_start..x_start+length, radius r*1.04.
    g = "attach_suppressor"
    cyl_x("supp", x_start, x_start + length, r, M("GunMetalDark"), g, verts=28)
    cyl_x("supp_rear", x_start, x_start + 0.016, r * 1.02, M("GunMetalMid"), g, verts=28)
    knurl_ring_x(x_start + 0.008, r * 1.03, g, n=18, w=0.010)
    for i in range(3):  # weld rings (asal ubhray hue)
        xx = x_start + 0.03 + i * (length - 0.06) / 2
        cyl_x("supp_weld", xx, xx + 0.004, r * 1.035, M("GunMetalMid"), g, verts=28)
        cyl_x("supp_seam", xx + 0.005, xx + 0.0065, r * 1.01, M("GunDetailDark"), g, verts=28)
    cyl_x("supp_cap", x_start + length - 0.012, x_start + length, r * 0.92, M("GunMetalMid"), g, verts=28)
    cyl_x("supp_cap_recess", x_start + length - 0.003, x_start + length, r * 0.55, M("GunDetailDark"), g, verts=24)
    cyl_x("supp_bore", x_start + length - 0.002, x_start + length + 0.001, r * 0.32, M("GunRubber"), g, verts=16)
    decal("made", x_start + length * 0.52, 0.0, min(0.055, length * 0.4), r * 0.55,
          -(r + 0.0008), g, atlas="cb")

def laser(cx, cz, cy):
    # CI: housing recess + screws, lens ring, switch, mount clamp.
    g = "attach_laser"
    loft_x("laser", [(cx - 0.027, cz, 0.012, 0.009, cy),
                     (cx, cz, 0.014, 0.010, cy),
                     (cx + 0.027, cz, 0.012, 0.009, cy)], M("GunPolymer"), g)
    s = 1.0 if cy >= 0 else -1.0
    recess_panel(cx - 0.004, cz, 0.032, 0.016, cy + s * 0.010, g,
                 inner=M("GunPolymer"), frame=M("GunPolymer"))
    screw_torx(cx - 0.018, cz + 0.007, cy + s * 0.011, 0.0028, g)
    screw_torx(cx + 0.010, cz - 0.007, cy + s * 0.011, 0.0028, g)
    cyl_x("laser_ring", cx + 0.024, cx + 0.029, 0.009, M("GunMetalDark"), g, cz=cz, cy=cy, verts=18)
    cyl_x("laser_lens", cx + 0.028, cx + 0.031, 0.006, M("GunLensRed"), g, cz=cz, cy=cy, verts=16)
    box("laser_switch", cx - 0.020, cz + 0.015, 0.016, 0.005, 0.012, M("GunRubber"), g, cy=cy)
    box("laser_clamp", cx, cz - 0.015, 0.030, 0.005, 0.016, M("GunMetalMid"), g, cy=cy)

# ================= VIPER (HK416 proportions, 0.90 m) =================
# Child AB exact pass: HK tells -- taller upper receiver, free-float
# quad rail with round vents, rear DIOPTER DRUM sight (not flip ears),
# HK slimline stock, more-vertical grip with finger ledge, ambi
# selector, dust cover, teardrop forward assist, birdcage.
def build_viper():
    clear(); setup_mats()
    # telescoping stock (slim) + buttpad + buffer tube
    # BZ lofted stock: gol cross-section, cheek swell hw bump se
    loft_x("stock", [(0.016, -0.010, 0.049, 0.0225),
                     (0.060, -0.008, 0.047, 0.0235),
                     (0.120, -0.006, 0.043, 0.0225),
                     (0.180, -0.002, 0.036, 0.0205),
                     (0.220, 0.000, 0.026, 0.019),
                     (0.240, 0.002, 0.016, 0.017)], M("GunPolymer"))
    box("buttpad", 0.007, -0.010, 0.015, 0.104, 0.046, M("GunRubber"))
    for i in range(5):  # buttpad ribs (side se parhen)
        box("buttpad_rib", 0.007, -0.046 + i * 0.018, 0.014, 0.004,
            0.0475, M("GunDetailDark"), bevel=0.0008)
    cyl_y("qd_socket", 0.055, -0.028, 0.008, 0.046, M("GunMetalMid"),
          verts=12)
    cyl_x("buffer", 0.17, 0.26, 0.016, M("GunMetalMid"), cz=0.012)
    box("stock_lever", 0.13, -0.058, 0.07, 0.012, 0.02, M("GunMetalDark"), rot_y=0.15)
    # receiver
    box("upper", 0.375, 0.023, 0.265, 0.058, 0.052, M("GunMetalDark"))
    box("lower", 0.355, -0.028, 0.225, 0.048, 0.047, M("GunMetalDark"))
    box("dust_cover", 0.435, 0.020, 0.078, 0.030, 0.003,
        M("GunMetalMid"), cy=0.0275)
    box("bolt_catch", 0.398, -0.006, 0.016, 0.032, 0.007,
        M("GunMetalMid"), cy=-0.027)
    prism("magwell", [(0.385, -0.038), (0.468, -0.038), (0.478, -0.098), (0.402, -0.102)],
          0.040, M("GunMetalDark"))
    box("eject_port", 0.435, 0.022, 0.075, 0.026, 0.004, M("GunRubber"), cy=0.027)
    box("eject_bolt", 0.430, 0.022, 0.052, 0.015, 0.003,
        M("GunBoltSilver"), cy=0.028, bevel=0)  # CR silver bolt port mein
    bolt_detail(0.430, 0.022, 0.052, 0.015, 0.028)  # CV wear/groove
    cyl_y("selector", 0.315, -0.018, 0.009, 0.056, M("GunMetalMid"))
    box("selector_lever", 0.302, -0.018, 0.034, 0.009, 0.006, M("GunMetalMid"), cy=-0.030)
    box("selector_ambi", 0.326, -0.018, 0.028, 0.008, 0.006,
        M("GunMetalMid"), cy=0.030)
    box("mag_release", 0.475, -0.020, 0.018, 0.020, 0.008, M("GunMetalMid"), cy=0.027)
    box("charging", 0.238, 0.036, 0.022, 0.014, 0.072, M("GunMetalMid"))
    cyl_y("fwd_assist", 0.475, 0.012, 0.010, 0.020, M("GunMetalMid"), cy=0.030)
    # BZ receiver recess dono taraf + engraving decals dono taraf
    for sy in (0.0265, -0.0265):
        recess_panel(0.355, 0.023, 0.125, 0.023, sy)
        recess_panel(0.350, -0.026, 0.115, 0.021, sy * 0.92)
    decal("viper_name", 0.378, -0.028, 0.080, 0.012, -0.0255)
    decal("viper_cal", 0.330, 0.023, 0.060, 0.011, 0.0285)
    decal("serial", 0.445, -0.028, 0.050, 0.009, 0.0255)
    for sy in (0.0255, -0.0255):
        decal("viper_sel", 0.345, -0.040, 0.052, 0.009, sy)
    # grip 20 deg rake + trigger
    loft_z("grip", [(-0.040, 0.308, 0.022, 0.017),
                    (-0.070, 0.303, 0.021, 0.0175),
                    (-0.100, 0.298, 0.020, 0.018),
                    (-0.130, 0.293, 0.019, 0.017),
                    (-0.147, 0.292, 0.021, 0.0175)], M("GunPolymer"))
    box("grip_ledge", 0.322, -0.098, 0.012, 0.010, 0.036,
        M("GunPolymer"), rot_y=-0.2)
    box("grip_cap", 0.292, -0.147, 0.044, 0.010, 0.036, M("GunRubber"), rot_y=-0.18)
    trigger_group(0.335, 0.392, -0.050, -0.088)
    # quad-rail handguard + continuous top rail
    loft_x("handguard", [(0.505, 0.006, 0.030, 0.025),
                         (0.530, 0.006, 0.034, 0.028),
                         (0.760, 0.006, 0.034, 0.028),
                         (0.795, 0.006, 0.030, 0.025)],
           M("GunMetalDark"), exp=0.55)
    picatinny(0.245, 0.800, 0.052)  # BZ asal trapezoid teeth + slot
    decal("rail_num", 0.560, 0.0535, 0.150, 0.006, -0.0175)
    for i in range(12):  # side + bottom rail ribs
        x = 0.520 + i * 0.024
        box("rail_side", x, 0.002, 0.009, 0.058, 0.007, M("GunMetalDark"), cy=0.031, bevel=0.0008)
        box("rail_side", x, 0.002, 0.009, 0.058, 0.007, M("GunMetalDark"), cy=-0.031, bevel=0.0008)
        box("rail_bot", x, -0.031, 0.009, 0.010, 0.032, M("GunMetalDark"), bevel=0.0008)
    for sy in (0.0285, -0.0285):
        for i in range(7):
            vent_hole(0.545 + i * 0.036, 0.006, sy, 0.0072)
    cyl_x("barrel_nut", 0.505, 0.525, 0.030, M("GunMetalMid"), cz=0.006,
          verts=18)
    # barrel, gas block, flip sights, birdcage
    cyl_x("barrel", 0.79, 0.888, 0.011, M("GunMetalMid"))
    box("gas_block", 0.790, 0.020, 0.032, 0.062, 0.034, M("GunMetalDark"))
    # HK rear diopter DRUM (rotating aperture drum, the 416 tell)
    box("sight_rear_base", 0.272, 0.068, 0.034, 0.012, 0.034,
        M("GunMetalDark"))
    cyl_x("diopter_drum", 0.260, 0.284, 0.016, M("GunMetalDark"),
          cz=0.082, verts=18)
    cyl_x("diopter_hole", 0.258, 0.286, 0.005, M("GunRubber"),
          cz=0.082, verts=10)
    cyl_y("diopter_knob", 0.272, 0.082, 0.009, 0.046, M("GunMetalMid"),
          verts=12)
    box("sight_front_base", 0.790, 0.068, 0.030, 0.012, 0.034,
        M("GunMetalDark"))
    box("sight_front_ear", 0.790, 0.084, 0.008, 0.026, 0.006,
        M("GunMetalDark"), cy=0.014)
    box("sight_front_ear", 0.790, 0.084, 0.008, 0.026, 0.006,
        M("GunMetalDark"), cy=-0.014)
    cyl_z("sight_front_post", 0.790, 0.072, 0.094, 0.003,
          M("GunMetalMid"))
    cyl_x("muzzle", 0.884, 0.900, 0.0145, M("GunMetalDark"))
    cyl_x("muzzle_ring", 0.892, 0.896, 0.016, M("GunMetalMid"))
    # body mag: gentle STANAG curve
    mag_curve("mag", [(0.432, -0.065), (0.434, -0.108), (0.442, -0.148), (0.456, -0.184)],
              0.026, 0.026, M("GunMagSteel"))
    decal("mag30", 0.445, -0.150, 0.028, 0.018, -0.0145, group="mag")
    # attachments re-proportioned
    red_dot(0.365, 0.063)
    suppressor(0.872, 0.178, 0.019)
    mag_curve("ext_mag", [(0.432, -0.065), (0.434, -0.115), (0.444, -0.165), (0.462, -0.212)],
              0.0285, 0.030, M("GunMagSteel"), group="attach_ext_mag")
    prism("foregrip", [(0.632, -0.028), (0.668, -0.028), (0.662, -0.142), (0.630, -0.138)],
          0.032, M("GunPolymer"), group="attach_foregrip")
    laser(0.725, 0.002, 0.041)
    return "gun_m4a1_world.glb"

# ================= BEAR (AKM proportions, 0.88 m) =================
def build_bear():
    clear(); setup_mats()
    # child X: AKM stock curve — comb drop, wrist neck, belly swell
    # BZ lofted wood stock: cheek swell cross-section mein hi hai,
    # alag cheek panel + groove lines khatam (edge/scratch read gaya)
    loft_x("stock", [(0.012, -0.034, 0.056, 0.023),
                     (0.060, -0.028, 0.052, 0.0245),
                     (0.110, -0.019, 0.045, 0.025),
                     (0.160, -0.0115, 0.0375, 0.023),
                     (0.205, -0.010, 0.030, 0.0205),
                     (0.240, -0.012, 0.020, 0.019),
                     (0.254, -0.013, 0.015, 0.018)], M("GunWood"))
    box("buttplate", 0.005, -0.034, 0.010, 0.116, 0.047, M("GunMetalDark"))
    for sy in (0.0245, -0.0245):  # sling slot recess dono taraf
        recess_panel(0.078, -0.058, 0.042, 0.011, sy)
    box("receiver", 0.390, 0.006, 0.285, 0.052, 0.048, M("GunMetalDark"))
    for sy in (0.025, -0.025):  # BF stamped receiver: recessed lambi ribs
        for rz in (0.020, -0.002, -0.016):
            box("recv_stamp", 0.375, rz, 0.210, 0.005, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0008)
        box("recv_step", 0.390, -0.021, 0.270, 0.004, 0.003,
            M("GunMetalMid"), cy=sy, bevel=0.0008)
    loft_x("dust_cover", [(0.265, 0.038, 0.010, 0.020),
                          (0.300, 0.042, 0.013, 0.022),
                          (0.500, 0.042, 0.013, 0.022),
                          (0.520, 0.040, 0.011, 0.020)],
           M("GunMetalDark"), exp=0.60)  # BZ gol cover loft
    box("eject_port", 0.465, 0.020, 0.070, 0.024, 0.004, M("GunRubber"), cy=-0.026)  # BR visible -Y
    # long selector lever (right side tell) — CW fire position
    # (neechay ki taraf): pehle safe position mein bolt groove/wear
    # ka aadha hissa chhupata tha, ab ejection port khula parhta hai
    cyl_y("selector_pivot", 0.355, 0.008, 0.011, 0.056, M("GunMetalMid"))
    box("selector", 0.408, -0.007, 0.118, 0.011, 0.004, M("GunMetalDark"), cy=-0.028, rot_y=0.28)
    box("selector_tab", 0.458, -0.022, 0.020, 0.016, 0.010, M("GunMetalDark"), cy=-0.028, rot_y=0.28)
    cyl_y("charging", 0.495, 0.012, 0.008, 0.045, M("GunMetalMid"), cy=-0.038)  # BR visible -Y
    box("mag_release", 0.405, -0.045, 0.016, 0.030, 0.012, M("GunMetalMid"))
    # BZ eject recess frame visible side, far side matching panel,
    # engraving decals dono taraf (name/cal left, selector/serial right)
    recess_panel(0.465, 0.020, 0.070, 0.024, -0.0245)
    recess_panel(0.465, 0.020, 0.070, 0.024, 0.0245)
    decal("bear_name", 0.355, -0.006, 0.095, 0.015, 0.026)
    decal("bear_cal", 0.355, 0.017, 0.055, 0.010, 0.026)
    decal("bear_sel", 0.425, 0.040, 0.058, 0.009, -0.0235)
    decal("serial", 0.318, -0.010, 0.044, 0.008, -0.026)
    # grip + trigger
    loft_z("grip", [(-0.010, 0.320, 0.020, 0.017),
                    (-0.045, 0.315, 0.021, 0.0175),
                    (-0.080, 0.310, 0.020, 0.018),
                    (-0.115, 0.306, 0.019, 0.017),
                    (-0.137, 0.307, 0.020, 0.017)],
           M("GunBakelite"))  # BZ palm-swell loft + checker normal
    prism("magwell", [(0.408, -0.012), (0.472, -0.012), (0.468, -0.058), (0.416, -0.058)],
          0.040, M("GunMetalDark"))
    trigger_group(0.345, 0.400, -0.018, -0.078)
    # wood handguard + gas tube
    loft_x("handguard", [(0.530, -0.020, 0.016, 0.024),
                         (0.560, -0.021, 0.026, 0.027),
                         (0.660, -0.021, 0.026, 0.0275),
                         (0.705, -0.020, 0.020, 0.025)], M("GunWood"))
    loft_x("hg_upper", [(0.535, 0.026, 0.010, 0.018),
                        (0.560, 0.027, 0.015, 0.019),
                        (0.680, 0.027, 0.015, 0.019),
                        (0.700, 0.026, 0.012, 0.017)],
           M("GunWood"))  # BZ upper wood gas tube ko gol lapet-ta hai
    box("hg_band", 0.528, -0.012, 0.012, 0.062, 0.056, M("GunMetalDark"))
    box("hg_band2", 0.708, -0.012, 0.012, 0.062, 0.056, M("GunMetalDark"))
    cyl_x("gas_tube", 0.515, 0.725, 0.013, M("GunMetalMid"), cz=0.030)
    prism("gas_block", [(0.688, -0.012), (0.722, -0.012), (0.712, 0.052), (0.694, 0.052)],
          0.034, M("GunMetalDark"))
    cyl_x("barrel", 0.70, 0.862, 0.010, M("GunMetalDark"))  # AV blued barrel
    cyl_x("cleaning_rod", 0.545, 0.848, 0.0035, M("GunMetalMid"), cz=-0.027, verts=8)
    # tall front sight with ears + slant muzzle
    box("fs_base", 0.840, 0.012, 0.026, 0.026, 0.024, M("GunMetalDark"))
    for sy in (0.012, -0.012):  # BZ tapered open ears (hood nahi, AV)
        prism("fs_ear", [(0.835, 0.024), (0.851, 0.024), (0.848, 0.068),
                         (0.839, 0.068)], 0.004, M("GunMetalDark"), cy=sy)
    cyl_z("fs_post", 0.842, 0.032, 0.072, 0.0032, M("GunMetalMid"))
    pin_domed(0.705, 0.020, 0.018, 0.004)  # gas block pin
    cyl_x("muzzle", 0.855, 0.880, 0.0135, M("GunMetalDark"))
    box("muzzle_slant", 0.878, 0.004, 0.010, 0.026, 0.026, M("GunMetalMid"), rot_y=0.5)
    # rear tangent sight
    box("rs_base", 0.522, 0.058, 0.045, 0.014, 0.034, M("GunMetalDark"))
    box("rs_leaf", 0.514, 0.066, 0.050, 0.006, 0.020, M("GunMetalDark"), rot_y=-0.14)
    # silver bolt carrier showing in the ejection port (real AKM tell)
    box("bolt_carrier", 0.468, 0.020, 0.062, 0.018, 0.004,
        M("GunBoltSilver"), cy=-0.027)  # BR visible -Y (pehle far side)
    bolt_detail(0.468, 0.020, 0.062, 0.018, -0.027)  # CV wear/groove
    box("carrier_rail", 0.420, 0.032, 0.150, 0.006, 0.003,
        M("GunSteelBright"), cy=-0.026)
    # BZ palm swell ab handguard loft ke cross-section mein hai
    # banana mag (the AK tell) + long spine ribs down both faces
    mag_curve("mag", [(0.438, -0.038), (0.443, -0.086), (0.460, -0.132),
                      (0.490, -0.174), (0.524, -0.198)],
              0.028, 0.027, M("GunMagSteel"))  # BZ smooth mag loft
    decal("mag30", 0.468, -0.142, 0.028, 0.018, -0.015, group="mag")
    # BF: spine ribs chhoti + curve ke saath aligned (scratchy lambi
    # diagonal lines bahar nikalti theen), recessed gehra rang
    for sy in (0.0145, -0.0145):
        for dx in (-0.012, 0.0, 0.012):
            for (mx, mz, ma) in [(0.443, -0.086, 0.10), (0.452, -0.112, 0.28),
                                 (0.466, -0.140, 0.46), (0.486, -0.166, 0.62)]:
                box("mag_spine", mx + dx, mz, 0.004, 0.026, 0.002,
                    M("GunDetailDark"), group="mag", cy=sy, rot_y=ma,
                    bevel=0.0006)
    # BN weakest-gun detail: dust-cover ribs, rivet row, selector
    # detent arc (visible side), grip checkering, handguard vents,
    # soft stepped cheek swell (sharp panel outline nahi)
    for sy in (0.0275, -0.0275):  # handguard vent slots recess mein
        for vx in (0.575, 0.615, 0.655):
            recess_panel(vx, -0.020, 0.024, 0.007, sy)
    for i in range(4):  # dust-cover stiffening ribs
        box("cover_rib", 0.310 + i * 0.058, 0.0545, 0.030, 0.005, 0.046,
            M("GunMetalDark"), bevel=0.001)  # BR grey slot read nahi
    for rx in (0.285, 0.330, 0.500):  # receiver rivets, visible side
        cyl_y("recv_rivet", rx, -0.012, 0.0035, 0.052,
              M("GunMetalMid"), verts=10)
    for i, ang in enumerate((-0.5, 0.0, 0.5)):  # selector detent arc
        box("sel_detent", 0.355 + 0.030 * (i - 1), 0.030 - abs(i - 1) * 0.006,
            0.004, 0.008, 0.002, M("GunSteelBright"), cy=-0.0255,  # BR visible -Y
            rot_y=ang, bevel=0.0005)
    for sy in (0.0245, -0.0245):  # BZ stamped recess dono taraf
        recess_panel(0.345, -0.006, 0.125, 0.022, sy)
    box("mag_paddle", 0.405, -0.062, 0.020, 0.014, 0.008,
        M("GunMetalMid"), rot_y=0.25)  # mag-release paddle
    # attachments
    box("rail_adapter", 0.420, 0.056, 0.150, 0.009, 0.034, M("GunMetalDark"), group="attach_red_dot")
    red_dot(0.420, 0.060)
    suppressor(0.858, 0.182, 0.020)
    mag_curve("ext_mag", [(0.438, -0.038), (0.444, -0.092), (0.464, -0.146),
                          (0.500, -0.194), (0.540, -0.220)],
              0.030, 0.030, M("GunMagSteel"), group="attach_ext_mag")
    prism("foregrip", [(0.602, -0.044), (0.638, -0.044), (0.632, -0.132), (0.600, -0.128)],
          0.032, M("GunPolymer"), group="attach_foregrip")
    laser(0.660, -0.018, 0.037)
    return "gun_ak47_world.glb"

# ================= WASP (Micro UZI rebuild, 0.475 m, stock folded) =================
# Real Micro UZI (reference/guns-real/uzi-micro.jpg): compact stamped
# receiver, 2 long side ribs, A/F/S selector plate, ribbed grip panels
# with mag through grip, big trigger-guard loop, short compensator,
# folding stock folded DOWN under the receiver, tall ear sights.
def build_wasp():
    clear(); setup_mats()
    # receiver + top cover + tapered lower frame
    # CB: receiver bevel bara, top cover gol loft (slab khatam)
    box("receiver", 0.210, 0.008, 0.380, 0.074, 0.054, M("GunMetalDark"),
        bevel=0.004)
    box("receiver_step", 0.210, 0.040, 0.372, 0.016, 0.048, M("GunMetalDark"))
    loft_x("top_cover", [(0.035, 0.054, 0.007, 0.020),
                         (0.120, 0.056, 0.008, 0.0225),
                         (0.300, 0.056, 0.008, 0.0225),
                         (0.385, 0.054, 0.007, 0.020)], M("GunMetalDark"))
    box("cover_seam", 0.210, 0.049, 0.364, 0.003, 0.050, M("GunRubber"))
    prism("lower_frame", [(0.045, -0.028), (0.375, -0.028), (0.345, -0.062),
                          (0.120, -0.068), (0.055, -0.052)], 0.048,
          M("GunMetalDark"))
    box("rear_plate", 0.018, 0.008, 0.016, 0.096, 0.052, M("GunMetalMid"))
    cyl_y("sling_loop", 0.020, -0.052, 0.011, 0.006, M("GunMetalMid"),
          cy=0.0, verts=14)
    for sy in (0.029, -0.029):
        # two long stamped ribs (the Uzi receiver tell)
        for rz in (0.024, 0.001):
            box("recv_rib", 0.225, rz, 0.300, 0.006, 0.0025,
                M("GunDetailDark"), cy=sy * 0.96, bevel=0.001)
            box("recv_rib_hi", 0.225, rz - 0.005, 0.300, 0.002, 0.002,
                M("GunMetalMid"), cy=sy * 0.96, bevel=0.0006)
        for px in (0.055, 0.365):  # receiver pins, worn
            cyl_y("recv_pin", px, -0.018, 0.004, 0.058,
                  M("GunMetalMid"), verts=10)
        # selector plate + detent marks
        box("sel_plate", 0.195, -0.045, 0.110, 0.024, 0.004,
            M("GunMetalDark"), cy=sy * 0.93, bevel=0.002)  # BN proud
        for i in range(3):
            box("sel_mark", 0.165 + i * 0.026, -0.054, 0.005, 0.004,
                0.002, M("GunSteelBright"), cy=sy * 0.985,
                bevel=0.0004)  # CB ticks decal text ke neechay
        box("sel_lever", 0.198, -0.045, 0.030, 0.010, 0.006,
            M("GunMetalMid"), cy=sy * 0.99, bevel=0.001)  # thumb lever
    # BJ stamped receiver depth: channel shadow over each rib, vertical
    # stiffening bridges between ribs, panel seams, cover edge highlight
    for sy in (0.0285, -0.0285):
        for rz in (0.024, 0.001):
            box("rib_shadow", 0.225, rz + 0.0055, 0.300, 0.003, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0005)
        for bx in (0.105, 0.165, 0.225, 0.285, 0.345):
            box("rib_bridge", bx, 0.0125, 0.009, 0.017, 0.0025,
                M("GunMetalDark"), cy=sy, bevel=0.0008)
        for sx2 in (0.068, 0.382):
            box("panel_seam", sx2, 0.008, 0.003, 0.066, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0005)
        box("cover_edge", 0.210, 0.061, 0.356, 0.003, 0.002,
            M("GunMetalMid"), cy=sy * 0.80, bevel=0.0005)
        box("lower_step", 0.210, -0.030, 0.330, 0.004, 0.002,
            M("GunMetalMid"), cy=sy * 0.90, bevel=0.0005)
    # CB eject port: recess frame + gehra andar + bolt face groove
    recess_panel(0.300, 0.028, 0.064, 0.028, -0.0275)
    box("eject_port", 0.300, 0.028, 0.058, 0.022, 0.004, M("GunRubber"),
        cy=-0.0285)  # BR visible -Y (pehle far side)
    box("bolt_face", 0.300, 0.028, 0.038, 0.015, 0.003,
        M("GunBoltSilver"), cy=-0.0295)
    bolt_detail(0.300, 0.028, 0.038, 0.015, -0.0295)  # CV wear/groove/notch
    box("extractor", 0.322, 0.034, 0.012, 0.005, 0.004,
        M("GunMetalMid"), cy=-0.0295, bevel=0.0005)
    # CB stamped channel recess dono taraf + engraving decals
    for sy in (0.0275, -0.0275):
        recess_panel(0.225, 0.0125, 0.290, 0.013, sy)
    decal("wasp_name", 0.135, -0.013, 0.115, 0.015, -0.0275, atlas="cb")
    decal("wasp_cal", 0.135, -0.013, 0.070, 0.015, 0.0275, atlas="cb")
    decal("serial", 0.330, -0.013, 0.085, 0.013, 0.0275, atlas="cb")
    decal("wasp_sel", 0.195, -0.045, 0.105, 0.013, -0.0295, atlas="cb")
    # barrel nut (knurled) + short compensator with top slots
    cyl_x("barrel_nut", 0.398, 0.434, 0.024, M("GunMetalDark"), verts=24)
    knurl_ring_x(0.408, 0.0255, n=20, w=0.010)  # CB asal knurl daant
    knurl_ring_x(0.426, 0.0255, n=20, w=0.010)
    cyl_x("comp", 0.432, 0.475, 0.016, M("GunMetalDark"), verts=18)
    for i in range(3):
        box("comp_slot", 0.444 + i * 0.011, 0.014, 0.006, 0.010, 0.020,
            M("GunRubber"), bevel=0.0006)
    cyl_x("muzzle_bore", 0.473, 0.477, 0.006, M("GunRubber"), verts=12)
    # grip near-vertical, ribbed panels, magazine THROUGH grip
    # CB grip loft: palm swell gol cross-section (prism slab khatam)
    loft_z("grip", [(-0.052, 0.195, 0.027, 0.021),
                    (-0.100, 0.195, 0.025, 0.023),
                    (-0.150, 0.195, 0.024, 0.022),
                    (-0.168, 0.195, 0.023, 0.021)], M("GunPolymer"))
    for sy in (0.0225, -0.0225):
        recess_panel(0.196, -0.111, 0.036, 0.078, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
        for i in range(7):
            box("grip_rib", 0.197, -0.082 - i * 0.011, 0.034, 0.002,
                0.002, M("GunRubber"), cy=sy * 1.04, bevel=0.0005)
    box("grip_safety", 0.164, -0.105, 0.010, 0.080, 0.028,
        M("GunPolymer"), rot_y=0.04)
    # CB mag loft: gol cross-section + ribs radius-bump se
    mag_loft("mag", [(0.198, -0.058), (0.198, -0.150), (0.198, -0.226)],
             0.016, 0.028, M("GunMagSteel"), group="mag")
    decal("mag25", 0.198, -0.205, 0.024, 0.020, -0.0155, group="mag",
          atlas="cb")
    box("mag_base", 0.198, -0.236, 0.042, 0.010, 0.031, M("GunMetalDark"),
        group="mag")
    for i in range(4):
        cyl_y("mag_witness", 0.198, -0.185 - i * 0.013, 0.0028, 0.030,
              M("GunRubber"), group="mag", verts=8)
    box("mag_spine", 0.2145, -0.150, 0.004, 0.150, 0.020,
        M("GunMetalMid"), group="mag", bevel=0.001)  # BJ mag front spine
    box("mag_release", 0.198, -0.172, 0.034, 0.020, 0.038,
        M("GunMetalDark"), group="mag")
    # big trigger-guard loop + curved trigger
    box("tg_front", 0.332, -0.080, 0.008, 0.068, 0.009, M("GunMetalDark"),
        rot_y=0.18)
    box("tg_bot", 0.282, -0.112, 0.105, 0.008, 0.009, M("GunMetalDark"))
    box("tg_rear", 0.232, -0.085, 0.008, 0.055, 0.009, M("GunMetalDark"),
        rot_y=-0.15)
    box("trigger", 0.272, -0.078, 0.009, 0.052, 0.008, M("GunMetalMid"),
        rot_y=0.42)
    # fore handguard under front receiver (support hand) — CB loft
    loft_z("fore_panel", [(-0.036, 0.365, 0.035, 0.023),
                          (-0.062, 0.365, 0.034, 0.025),
                          (-0.086, 0.365, 0.032, 0.023)], M("GunPolymer"))
    for sy in (0.0245, -0.0245):
        recess_panel(0.365, -0.062, 0.052, 0.036, sy,
                     inner=M("GunPolymer"), frame=M("GunPolymer"))
    for i in range(4):
        box("fore_rib", 0.344 + i * 0.015, -0.062, 0.004, 0.040, 0.049,
            M("GunRubber"), bevel=0.0008)
    for sy in (0.0245, -0.0245):  # BJ fore-panel horizontal grooves
        for gz in (-0.048, -0.062, -0.076):
            box("fore_groove", 0.365, gz, 0.056, 0.003, 0.002,
                M("GunDetailDark"), cy=sy, bevel=0.0005)
    # folding stock FOLDED down: twin struts + hanging buttplate
    for sy in (0.031, -0.031):  # outboard: struts pass BESIDE grip
        box("stock_strut", 0.155, -0.080, 0.240, 0.009, 0.007,
            M("GunMetalDark"), cy=sy, rot_y=0.10)
    box("stock_hinge", 0.038, -0.062, 0.026, 0.040, 0.048,
        M("GunMetalDark"))
    loft_z("buttplate", [(-0.092, 0.272, 0.010, 0.020),
                         (-0.168, 0.275, 0.011, 0.021),
                         (-0.240, 0.277, 0.009, 0.019)], M("GunMetalDark"))
    box("butt_pad", 0.275, -0.168, 0.008, 0.148, 0.040, M("GunPolymer"),
        rot_y=0.03)
    for i in range(6):  # BJ buttpad ribs (hanging slab read khatam)
        box("butt_rib", 0.280, -0.108 - i * 0.024, 0.004, 0.007, 0.042,
            M("GunRubber"), bevel=0.001)
    cyl_y("stock_hinge_pin", 0.038, -0.062, 0.009, 0.056,
          M("GunMetalMid"), verts=12)
    cyl_y("rear_buffer", 0.028, 0.008, 0.018, 0.054,
          M("GunMetalDark"), verts=16)
    # top cocking knob + tall ear sights
    box("cock_stem", 0.205, 0.068, 0.016, 0.012, 0.016, M("GunMetalDark"))
    loft_x("cock_knob", [(0.188, 0.079, 0.0075, 0.014),
                         (0.205, 0.080, 0.0085, 0.016),
                         (0.222, 0.079, 0.0075, 0.014)], M("GunPolymer"))
    for i in range(4):
        box("cock_knurl", 0.192 + i * 0.009, 0.087, 0.003, 0.003, 0.033,
            M("GunRubber"), bevel=0.0005)
    for sx, nm in [(0.058, "sight_rear"), (0.372, "sight_front")]:
        box(nm + "_base", sx, 0.066, 0.030, 0.012, 0.044, M("GunMetalDark"))
        box(nm + "_ear", sx, 0.086, 0.010, 0.034, 0.007, M("GunMetalDark"),
            cy=0.019)
        box(nm + "_ear", sx, 0.086, 0.010, 0.034, 0.007, M("GunMetalDark"),
            cy=-0.019)
        cyl_z(nm + "_post", sx, 0.068, 0.098, 0.0032, M("GunMetalMid"))
    cyl_y("rs_dial", 0.058, 0.080, 0.009, 0.044, M("GunMetalDark"), verts=14)
    # attachments: red dot / suppressor / longer grip-mag only
    red_dot(0.275, 0.065, scale=0.85)
    suppressor(0.462, 0.132, 0.017)
    mag_loft("ext_mag", [(0.198, -0.058), (0.198, -0.180),
                         (0.198, -0.276)], 0.018, 0.032,
             M("GunMagSteel"), group="attach_ext_mag")
    decal("mag35", 0.198, -0.250, 0.026, 0.022, -0.0175,
          group="attach_ext_mag", atlas="cb")
    box("ext_mag_base", 0.198, -0.287, 0.046, 0.011, 0.034, M("GunMetalDark"),
        group="attach_ext_mag")
    return "gun_mp5_world.glb"  # same path: weapons.gd filename unchanged

def export(fname):
    # join per group (attach_* stay single named nodes; body by material)
    groups = {}
    for obj, g in PARTS:
        groups.setdefault(g, []).append(obj)
    for g, objs in groups.items():
        bpy.ops.object.select_all(action='DESELECT')
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.active_object
        joined.name = g if g.startswith("attach_") or g == "mag" else "body"
        # duplicate names get .001 suffix automatically for body chunks
    bpy.ops.object.select_all(action='SELECT')
    path = os.path.join(OUT, fname)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB',
                              export_apply=True, export_yup=True)
    # report bounds/tris
    tris = 0
    mins = [1e9] * 3; maxs = [-1e9] * 3
    for o in bpy.context.scene.objects:
        if o.type != 'MESH':
            continue
        tris += sum(len(p.vertices) - 2 for p in o.data.polygons)
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            for i in range(3):
                mins[i] = min(mins[i], w[i]); maxs[i] = max(maxs[i], w[i])
    print("[V36GUN] %s tris=%d x %.3f..%.3f (len %.3f) z %.3f..%.3f y %.3f..%.3f" % (
        fname, tris, mins[0], maxs[0], maxs[0] - mins[0], mins[2], maxs[2], mins[1], maxs[1]))

BUILDERS = {"viper": build_viper, "bear": build_bear, "wasp": build_wasp}
which = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "all"
for name, fn in BUILDERS.items():
    if which in ("all", name):
        export(fn())
