#!/usr/bin/env python3
"""HR measure (light, no blender/godot): checker height-field variants,
crossbow guard station/ring sim, GLB AABB/materials, HO ROI baseline.
Usage: hr_measure.py [tag]  (tag default ho-after)"""
import json, math, os, struct, sys
import numpy as np
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "ho-after"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SH = os.path.join(ROOT, "project/assets/models_v03/shared_tex")

# ---------- 1. checker height field ----------
S = 1024
x = np.arange(S)[None, :].repeat(S, 0)
y = np.arange(S)[:, None].repeat(S, 1)
d1 = np.abs(((x + y) % 32) - 16) / 16.0
d2 = np.abs(((x - y) % 32) - 16) / 16.0
dia = np.minimum(d1, d2)

def checker(name, k, depth, cap=None, strength=3.2, nstr=1.18):
    hh = np.maximum(k - np.abs(d1 - d2), 0.0) / k
    dia_h = dia - hh * hh * k * 0.25
    if cap:
        dia_h = np.minimum(dia_h, cap)
    h = 0.35 + dia_h * depth  # hi-noise omitted (common to all)
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength * nstr
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength * nstr
    slope = np.sqrt(gx * gx + gy * gy)
    # tip proxy: pixels near diamond peak (dia>0.9) with strong slope
    # change = specular dot source; plateau frac = flat-top area
    lap = np.abs(np.roll(h, -1, 1) + np.roll(h, 1, 1) +
                 np.roll(h, -1, 0) + np.roll(h, 1, 0) - 4 * h)
    print(f"checker {name}: slope_mean={slope.mean():.3f} "
          f"slope_p95={np.percentile(slope,95):.3f} "
          f"flat_frac={np.mean(slope<0.05):.3f} "
          f"wall_frac={np.mean(slope>0.35):.3f} "
          f"lap_p99={np.percentile(lap,99):.4f} "
          f"peak_lap_mean={lap[dia>0.9].mean():.4f} "
          f"h_range={h.min():.3f}..{h.max():.3f}")

checker("HO k.62 d.50", 0.62, 0.50)
checker("cap.80", 0.62, 0.50, cap=0.80)
checker("cap.72", 0.62, 0.50, cap=0.72)
checker("cap.64", 0.62, 0.50, cap=0.64)
checker("cap.72 d.58", 0.62, 0.58, cap=0.72)
checker("cap.72 d.66", 0.62, 0.66, cap=0.72)
checker("k.38 cap.72 d.58", 0.38, 0.58, cap=0.72)
# base colours: flat checker base vs wood tex mean (linear approx)
for nm in ("tex_wood", "tex_bakelite", "tex_metal"):
    im = np.asarray(Image.open(os.path.join(SH, nm + ".jpg"))
                    .convert("RGB"), float) / 255.0
    print(nm, "srgb_mean", np.round(im.mean(axis=(0, 1)), 3),
          "lum", round(float((im @ [0.299, 0.587, 0.114]).mean() * 255), 1))
print("GunWalnutChecker flat base linear (0.016,0.008,0.004) -> srgb",
      [round(255 * c ** (1 / 2.2)) for c in (0.016, 0.008, 0.004)])
print("GunMetalMatte flat base linear (0.032,0.034,0.038) -> srgb",
      [round(255 * c ** (1 / 2.2)) for c in (0.032, 0.034, 0.038)])

# ---------- 2. crossbow guard sim ----------
_gpath = [(0.342, 0.008), (0.345, -0.008), (0.348, -0.028),
          (0.350, -0.036), (0.353, -0.047), (0.357, -0.055),
          (0.363, -0.0605), (0.371, -0.0635), (0.380, -0.065),
          (0.390, -0.065), (0.400, -0.065), (0.406, -0.064),
          (0.412, -0.0605), (0.416, -0.055), (0.419, -0.047),
          (0.420, -0.036), (0.420, -0.020), (0.420, -0.008),
          (0.420, 0.008), (0.420, 0.012)]
_gctrl = [(0.342, 0.020)] + _gpath + [(0.420, 0.020)]
_dense = []
for _i in range(401):
    _u = _i / 400 * (len(_gctrl) - 3)
    _k = min(int(_u), len(_gctrl) - 4); _t = _u - _k
    _p = [_gctrl[_k + _j] for _j in range(4)]
    _dense.append(tuple(
        0.5 * ((2 * _p[1][_c]) + (-_p[0][_c] + _p[2][_c]) * _t +
               (2 * _p[0][_c] - 5 * _p[1][_c] + 4 * _p[2][_c] -
                _p[3][_c]) * _t * _t +
               (-_p[0][_c] + 3 * _p[1][_c] - 3 * _p[2][_c] +
                _p[3][_c]) * _t ** 3)
        for _c in range(2)))

def guard(nst, ring, w):
    cum = [0.0]
    for i in range(len(_dense) - 1):
        a, b = _dense[i], _dense[i + 1]
        seg = math.hypot(b[0] - a[0], b[1] - a[1])
        p = _dense[max(i - 4, 0)]; n = _dense[min(i + 5, len(_dense) - 1)]
        v1 = (a[0] - p[0], a[1] - p[1]); v2 = (n[0] - b[0], n[1] - b[1])
        l1 = math.hypot(*v1) or 1e-9; l2 = math.hypot(*v2) or 1e-9
        cos = max(-1.0, min(1.0, (v1[0]*v2[0]+v1[1]*v2[1])/(l1*l2)))
        cum.append(cum[-1] + seg * (1.0 + w * math.acos(cos)))
    pts, idx, j = [], [], 0
    for i in range(nst):
        d = cum[-1] * i / (nst - 1)
        while j < len(cum) - 2 and cum[j + 1] < d:
            j += 1
        f = (d - cum[j]) / max(cum[j + 1] - cum[j], 1e-9)
        pts.append(tuple(_dense[j][c] +
                         (_dense[j + 1][c] - _dense[j][c]) * f
                         for c in range(2)))
        idx.append(j)
    # max chord sagitta: dense slice between station indices only
    sag = []
    for si, (a, b) in enumerate(zip(pts, pts[1:])):
        ab = (b[0] - a[0], b[1] - a[1]); lab = math.hypot(*ab) or 1e-9
        m = 0.0
        for p in _dense[idx[si]:idx[si + 1] + 2]:
            m = max(m, abs((p[0]-a[0])*ab[1] - (p[1]-a[1])*ab[0]) / lab)
        sag.append(m * 1000)
    tris = (nst - 1) * ring * 2 + ring * 2
    ring_sag_y = 5.0 * (1 - math.cos(math.pi / ring))
    ring_sag_xz = 3.5 * (1 - math.cos(math.pi / ring))
    print(f"guard st{nst} ring{ring} w{w}: tris={tris} "
          f"path_sag_max={max(sag):.3f}mm mean={np.mean(sag):.3f} "
          f"ring_sag_y={ring_sag_y:.3f} xz={ring_sag_xz:.3f} "
          f"facet={360/ring:.0f}deg")

guard(36, 10, 20)   # HO
guard(30, 12, 20); guard(30, 12, 35); guard(30, 12, 55)
guard(36, 12, 20); guard(40, 12, 20); guard(36, 12, 35)
guard(32, 12, 35)
guard(34, 12, 20); guard(34, 12, 35); guard(34, 12, 55)

# ---------- 3. GLB AABB + materials ----------
def glb(path):
    d = open(path, "rb").read()
    ln = struct.unpack("<I", d[12:16])[0]
    return json.loads(d[20:20 + ln])

for name in ("gun_ridge_world", "gun_scarl_world", "gun_pistol_world",
             "gun_bolt_rifle_ph", "gun_crossbow_world"):
    j = glb(os.path.join(ROOT, "project/assets/models_v03",
                         name + ".glb"))
    mn = [1e9] * 3; mx = [-1e9] * 3
    for m in j.get("meshes", []):
        for pr in m["primitives"]:
            a = j["accessors"][pr["attributes"]["POSITION"]]
            for i in range(3):
                mn[i] = min(mn[i], a["min"][i]); mx[i] = max(mx[i], a["max"][i])
    print(name, "rawAABB min", [round(v, 4) for v in mn],
          "max", [round(v, 4) for v in mx],
          "size", [round(mx[i] - mn[i], 4) for i in range(3)],
          "nodes", len(j.get("nodes", [])))
    for mat in j.get("materials", []):
        if mat["name"] in ("GunMetalMatte", "GunWalnutChecker",
                           "GunBakelite"):
            p = mat.get("pbrMetallicRoughness", {})
            print("  ", mat["name"], "baseF",
                  [round(v, 4) for v in p.get("baseColorFactor", [])],
                  "baseTex", "baseColorTexture" in p,
                  "roughF", p.get("roughnessFactor"),
                  "metalF", p.get("metallicFactor"),
                  "normalScale", mat.get("normalTexture", {}).get("scale"),
                  "roughTex", "metallicRoughnessTexture" in p)

# falcon upper loft surface hw at port z (superellipse exp .5,
# cz .038 hh .036 hw .028): sy = sign(cos)|cos|^.5, sz likewise;
# |sz|=(|dz|/hh) -> |cos| = sqrt(1-|sin|^2), sin = sign*|dz/hh|^2
for dz in (0.0, 0.004, 0.008, 0.012, 0.016):
    s = (dz / 0.036) ** 2
    hw = 0.028 * math.sqrt(max(0.0, 1 - s * s)) ** 0.5
    print(f"falcon tan hw at dz={dz*1000:.0f}mm: {hw*1000:.2f}mm")

# ---------- 4. ROI baseline (same boxes as ho_measure) ----------
import statistics as st
def roi(name, shot, box):
    try:
        im = Image.open(os.path.join(
            ROOT, f"screenshots/v88ew-{tag}-{shot}.png"))
    except FileNotFoundError:
        print(name, "MISSING", shot); return
    x1, y1, x2, y2 = box
    px = im.convert("L").load(); vals = []
    eh = ev = n = dark = bright = 0
    for yy in range(y1, y2):
        for xx in range(x1, x2):
            v = px[xx, yy]; vals.append(v); n += 1
            dark += v < 40; bright += v > 90
            if xx + 1 < x2 and abs(px[xx + 1, yy] - v) > 18: ev += 1
            if yy + 1 < y2 and abs(px[xx, yy + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} dark_frac={dark/n:.3f} "
          f"bright_frac={bright/n:.4f}")

roi("checker_grip", "close-stock-marksman", (1420, 510, 1580, 610))
roi("stock_wood", "close-stock-marksman", (700, 430, 1100, 560))
roi("pistol_slide", "close-recv-pistol", (800, 320, 1700, 520))
roi("falcon_port", "close-recv-falcon", (950, 395, 1250, 470))
roi("ridge_recv", "close-recv-ridge", (700, 300, 1300, 520))
try:
    px = Image.open(os.path.join(
        ROOT, f"screenshots/v88ew-{tag}-close-grip-crossbow.png")
    ).convert("L").load()
    prof = []
    for xx in range(1100, 1380, 2):
        ys = [yy for yy in range(380, 620) if px[xx, yy] < 70]
        prof.append(max(ys) if ys else 0)
    d1_ = [b - a for a, b in zip(prof, prof[1:])]
    d2_ = [abs(b - a) for a, b in zip(d1_, d1_[1:])]
    steps = sum(1 for a, b in zip(prof[::2], prof[2::2])
                if abs(b - a) >= 3)
    print("crossbow_guard steps4px", steps, "max|d2|", max(d2_),
          "mean|d2|", round(st.mean(d2_), 2), "kinks>=3",
          sum(1 for v in d2_ if v >= 3))
except FileNotFoundError:
    print("crossbow guard shot MISSING")
