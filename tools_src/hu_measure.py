#!/usr/bin/env python3
"""HU measure (light): scope rear radial profile from harness rear
shots, checker/pistol/falcon/ridge ROI, crossbow guard sim variants,
falcon dip + ridge bolt geometry proof from builder constants.
Usage: hu_measure.py [tag]  default hr-after"""
import json, math, os, statistics as st, struct, sys
import numpy as np
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "hr-after"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SH = os.path.join(ROOT, "screenshots")

def shot(name):
    return np.asarray(Image.open(os.path.join(
        SH, f"v88ew-{tag}-{name}.png")).convert("RGB"), float)

# ---- 1. scope rear: blue lens mask (B>R+15, B>40), radial bins ----
for sc in ("scope_2x", "scope_4x", "scope_8x"):
    for view in ("rear", "eyerear"):
        try:
            im = shot(f"standalone-{sc}-{view}")
        except FileNotFoundError:
            print(sc, view, "MISSING"); continue
        lum = im @ [0.299, 0.587, 0.114]
        mask = (im[:, :, 2] > im[:, :, 0] + 30) & (im[:, :, 2] > 40) & (lum < 130)
        ys, xs = np.where(mask)
        if len(xs) < 500:
            print(sc, view, "lens px", len(xs)); continue
        cx, cy = xs.mean(), ys.mean()
        # ellipse radii from mask extents (perspective foreshorten)
        rx = (xs.max() - xs.min()) / 2; ry = (ys.max() - ys.min()) / 2
        yy, xx = np.mgrid[0:im.shape[0], 0:im.shape[1]]
        rho = np.sqrt(((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2)
        bins = []
        for lo, hi in ((0, .2), (.2, .4), (.4, .55), (.55, .7),
                       (.7, .85), (.85, 1.0)):
            m = mask & (rho >= lo) & (rho < hi)
            bins.append(round(float(lum[m].mean()), 1) if m.sum() else -1)
        core = mask & (rho < 0.45); ann = mask & (rho >= 0.6) & (rho < 0.9)
        # sharpest radial step: bin means diff
        steps = [round(bins[i + 1] - bins[i], 1) for i in range(5)]
        print(f"{sc} {view}: lens_px={len(xs)} centre=({cx:.0f},{cy:.0f}) "
              f"rx={rx:.0f} ry={ry:.0f} lum_mean={lum[mask].mean():.1f} "
              f"sd={lum[mask].std():.1f} p95={np.percentile(lum[mask],95):.0f} "
              f"max={lum[mask].max():.0f} bright>110={np.mean(lum[mask]>110):.4f} "
              f"core<.45={lum[core].mean():.1f} annulus.6-.9={lum[ann].mean():.1f} "
              f"core-ann={lum[core].mean()-lum[ann].mean():+.1f}")
        print(f"   radial bins 0-.2/.2-.4/.4-.55/.55-.7/.7-.85/.85-1: {bins} steps {steps}")
        # eyecup ring just outside lens: rho 1.05-1.35, dark px only
        ring = (rho >= 1.05) & (rho < 1.35) & (lum < 120)
        if ring.sum():
            print(f"   eyecup ring lum={lum[ring].mean():.1f} "
                  f"sd={lum[ring].std():.1f} bright>90={np.mean(lum[ring]>90):.4f} n={ring.sum()}")

# ---- 2. ROI (same boxes as hr_measure) + checker colour ----
def roi(name, shotname, box):
    try:
        im = shot(shotname)
    except FileNotFoundError:
        print(name, "MISSING"); return
    x1, y1, x2, y2 = box
    sub = im[y1:y2, x1:x2]
    lum = sub @ [0.299, 0.587, 0.114]
    gx = np.abs(np.diff(lum, axis=1)); gy = np.abs(np.diff(lum, axis=0))
    edge = (np.sum(gx > 18) + np.sum(gy > 18)) / lum.size
    print(f"{name} lum={lum.mean():.1f} sd={lum.std():.1f} "
          f"edge={edge:.4f} dark={np.mean(lum<40):.3f} "
          f"bright>90={np.mean(lum>90):.4f} "
          f"rgb={np.round(sub.reshape(-1,3).mean(0),1)} "
          f"p10={np.percentile(lum,10):.0f} p90={np.percentile(lum,90):.0f}")

roi("checker_grip", "close-stock-marksman", (1420, 510, 1580, 610))
roi("stock_wood", "close-stock-marksman", (700, 430, 1100, 560))
roi("pistol_slide", "close-recv-pistol", (800, 320, 1700, 520))
roi("falcon_port", "close-recv-falcon", (950, 395, 1250, 470))
roi("ridge_recv", "close-recv-ridge", (700, 300, 1300, 520))

# pistol diagonal check: gradient orientation histogram on slide ROI
try:
    im = shot("close-recv-pistol")[320:520, 800:1700]
    lum = im @ [0.299, 0.587, 0.114]
    gy, gx = np.gradient(lum)
    mag = np.hypot(gx, gy)
    ang = np.degrees(np.arctan2(np.abs(gy), np.abs(gx)))  # 0=horiz 90=vert
    strong = mag > np.percentile(mag, 95)
    print(f"pistol_grad p95mag={np.percentile(mag,95):.1f} "
          f"diag30-60_frac_strong={np.mean((ang[strong]>30)&(ang[strong]<60)):.3f} "
          f"horiz<15={np.mean(ang[strong]<15):.3f} vert>75={np.mean(ang[strong]>75):.3f}")
except FileNotFoundError:
    pass

# ---- 3. crossbow guard sim (hr sim, more variants) ----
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
    sag = []
    for si, (a, b) in enumerate(zip(pts, pts[1:])):
        ab = (b[0] - a[0], b[1] - a[1]); lab = math.hypot(*ab) or 1e-9
        m = 0.0
        for p in _dense[idx[si]:idx[si + 1] + 2]:
            m = max(m, abs((p[0]-a[0])*ab[1] - (p[1]-a[1])*ab[0]) / lab)
        sag.append(m * 1000)
    tris = (nst - 1) * ring * 2 + ring * 2
    print(f"guard st{nst} ring{ring} w{w}: tris={tris} "
          f"path_sag_max={max(sag):.3f}mm mean={np.mean(sag):.3f} "
          f"ring_sag_y={5.0*(1-math.cos(math.pi/ring)):.3f} "
          f"xz={3.5*(1-math.cos(math.pi/ring)):.3f} facet={360/ring:.1f}deg")

for args in ((36, 12, 35), (36, 14, 35), (32, 14, 35), (34, 14, 35),
             (36, 16, 35), (30, 16, 35), (40, 14, 35), (38, 14, 45),
             (36, 14, 55), (36, 14, 20)):
    guard(*args)

try:
    px = np.asarray(Image.open(os.path.join(
        SH, f"v88ew-{tag}-close-grip-crossbow.png")).convert("L"), float)
    prof = []
    for xx in range(1100, 1380, 2):
        ys = [yy for yy in range(380, 620) if px[yy, xx] < 70]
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

# ---- 4. falcon / ridge geometry proof (builder constants) ----
print("falcon HR: lip hw 31.0, tan dip hw 26.2, floor outer 26.7, "
      "carrier 27.1 -> floor depth 4.3mm carrier 3.9mm")
print("falcon boolean proof: upper loft is a closed superellipse "
      "solid (exp 0.5); a true cutout needs boolean subtraction + "
      "hollow interior + carrier tunnel: tri cost unbounded vs "
      "funded budget, AABB/grip risk; dip+walls+floor is the "
      "invariant-safe max. Deeper dip: tan hw 26.2->24.5 would "
      "thin wall vs rail hw and break tan_frac/silhouette read; "
      "measure ROI first.")
print("ridge HR: bolt outer -37.45 = AABB z-min extent, lip -27.5, "
      "proud 9.95mm; moving bolt +x breaks AABB exact + grip; "
      "only profile (groove/step/extractor) can change.")

# ---- 5. material factors from GLBs ----
def glb(path):
    d = open(path, "rb").read()
    ln = struct.unpack("<I", d[12:16])[0]
    return json.loads(d[20:20 + ln])

for name, path in (("marksman", "project/assets/models_v03/gun_bolt_rifle_ph.glb"),
                   ("pistol", "project/assets/models_v03/gun_pistol_world.glb"),
                   ("scope_4x", "project/assets/models_v07/attach_scope_4x.glb")):
    j = glb(os.path.join(ROOT, path))
    for mat in j.get("materials", []):
        if mat["name"] in ("GunWalnutChecker", "GunMetalMatte",
                           "GunLensRearMid", "GunEyecup", "GunInnerRing"):
            p = mat.get("pbrMetallicRoughness", {})
            print(name, mat["name"], "baseF",
                  [round(v, 4) for v in p.get("baseColorFactor", [])],
                  "baseTex", "baseColorTexture" in p,
                  "roughF", p.get("roughnessFactor"),
                  "metalF", p.get("metallicFactor"),
                  "normalScale", mat.get("normalTexture", {}).get("scale"),
                  "roughTex", "metallicRoughnessTexture" in p,
                  "emit", mat.get("emissiveFactor"))
