#!/usr/bin/env python3
"""HM measure: tex_metal/magsteel diagonal line energy (shared jpg),
falcon tan cavity band, checker white tips, crossbow guard kinks,
ridge bolt proud. Usage: hm_measure.py <tag>"""
import sys, os, statistics as st, math
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "hh-after"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# --- texture diagonal contrast: scratch-line pixels vs neighbour
# offset, Blender bottom-up -> jpg V-flip (y_src = 1023-y_jpg).
def diag_contrast(path, fams):
    px = Image.open(path).convert("L").load()
    out = {}
    for name, fn in fams:
        on = [px[x, y] for y in range(1024) for x in range(1024)
              if fn(x, 1023 - y) == 0]
        off = [px[x, y] for y in range(1024) for x in range(1024)
               if fn(x, 1023 - y) == 5]
        out[name] = round(st.mean(on) - st.mean(off), 1)
    return out

for tex, fams in (
        ("tex_metal", [("(x+2y)%1223", lambda x, y: (x + 2 * y) % 1223),
                       ("(x-3y)%2093", lambda x, y: (x - 3 * y) % 2093),
                       ("(3x-y)%1777", lambda x, y: (3 * x - y) % 1777)]),
        ("tex_metal_normal",
         [("(x+2y)%1223", lambda x, y: (x + 2 * y) % 1223)]),
        ("tex_magsteel", [("(x+3y)%1543", lambda x, y: (x + 3 * y) % 1543),
                          ("(2x-y)%2011", lambda x, y: (2 * x - y) % 2011)])):
    p = os.path.join(ROOT, "project/assets/models_v03/shared_tex",
                     tex + ".jpg")
    print(tex, os.path.getsize(p), "B diag_contrast", diag_contrast(p, fams))

def roi(name, shot, box, color=False):
    try:
        im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png")
    except FileNotFoundError:
        print(name, "MISSING", shot); return
    x1, y1, x2, y2 = box
    if color:
        px = im.convert("RGB").load(); vals = []; tan = dark = n = 0
        for y in range(y1, y2):
            for x in range(x1, x2):
                r, g, b = px[x, y]; n += 1
                lum = 0.299 * r + 0.587 * g + 0.114 * b; vals.append(lum)
                tan += (r > g + 18 and g > b + 12 and lum > 85)
                dark += lum < 40
        print(f"{name} lum_mean={st.mean(vals):.1f} sd={st.pstdev(vals):.1f} "
              f"tan_frac={tan/n:.3f} dark_frac={dark/n:.3f}")
        return
    px = im.convert("L").load(); vals = []
    eh = ev = n = dark = bright = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1
            dark += v < 40; bright += v > 90
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} dark_frac={dark/n:.3f} "
          f"bright_frac={bright/n:.4f}")

# falcon port interior (carrier + bands) and below-carrier band only
# HM3 ROI theek: pehle wala box port ke oopar receiver par tha
roi("falcon_port", "close-recv-falcon", (950, 395, 1250, 470), color=True)
roi("falcon_below_carrier", "close-recv-falcon", (950, 445, 1250, 468), color=True)
roi("falcon_above_carrier", "close-recv-falcon", (950, 398, 1250, 420), color=True)
roi("falcon_receiver_tan", "close-recv-falcon", (1350, 300, 1550, 420), color=True)
roi("checker_grip", "close-stock-marksman", (1420, 510, 1580, 610))
roi("stock_wood", "close-stock-marksman", (700, 430, 1100, 560))
roi("ridge_port", "close-recv-ridge", (700, 400, 1150, 540), color=True)
roi("ridge_receiver", "close-recv-ridge", (350, 400, 650, 540))
roi("viper_eject", "close-recv-viper", (950, 250, 1350, 450), color=True)
try:
    px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
    prof = []
    for x in range(1100, 1380, 2):
        ys = [y for y in range(380, 620) if px[x, y] < 70]
        prof.append(max(ys) if ys else 0)
    d1 = [b - a for a, b in zip(prof, prof[1:])]
    d2 = [abs(b - a) for a, b in zip(d1, d1[1:])]
    steps = sum(1 for a, b in zip(prof[::2], prof[2::2]) if abs(b - a) >= 3)
    print("crossbow_guard steps4px", steps, "max|d2|", max(d2),
          "mean|d2|", round(st.mean(d2), 2), "kinks>=3",
          sum(1 for v in d2 if v >= 3), "range", min(prof), max(prof))
except FileNotFoundError:
    print("crossbow guard shot MISSING")
print("ridge bolt: body cy-29.45 r8 outer-37.45, lip outer-27.5, "
      "receiver surface at bolt z -25.8 -> bolt centre 3.65mm OUTSIDE "
      "receiver surface, 9.95 proud of lip, AABB min-Y extent")
print("falcon: upper hw28.0, carrier face 28.0 flush, cavity back outer "
      "27.7 BEHIND tan receiver face -> tan floor band around carrier; "
      "lip outer 31.0")
