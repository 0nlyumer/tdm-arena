#!/usr/bin/env python3
"""HO measure: diagonal contrast on ALL metal-kind shared textures
(nickel/castiron/blade/crowbar/green + metal/limb/magsteel controls),
checker + pistol ROIs from a harness tag. Usage: ho_measure.py <tag>"""
import sys, os, statistics as st
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "hm-after"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SH = os.path.join(ROOT, "project/assets/models_v03/shared_tex")

FAMS = [("(x+2y)%1223", lambda x, y: (x + 2 * y) % 1223),
        ("(x-3y)%2093", lambda x, y: (x - 3 * y) % 2093),
        ("(3x-y)%1777", lambda x, y: (3 * x - y) % 1777)]

def diag(path, fams=FAMS):
    px = Image.open(path).convert("L").load()
    out = {}
    for name, fn in fams:
        on = [px[x, y] for y in range(1024) for x in range(1024)
              if fn(x, 1023 - y) == 0]
        off = [px[x, y] for y in range(1024) for x in range(1024)
               if fn(x, 1023 - y) == 5]
        out[name] = round(st.mean(on) - st.mean(off), 1)
    return out

for tex in ("tex_metal", "tex_limb", "tex_nickel", "tex_castiron",
            "tex_blade", "tex_crowbar_red", "tex_green"):
    for suf in ("", "_normal", "_rough"):
        p = os.path.join(SH, tex + suf + ".jpg")
        print(tex + suf, os.path.getsize(p), "diag", diag(p))
print("tex_magsteel", diag(os.path.join(SH, "tex_magsteel.jpg"),
      [("(x+3y)%1543", lambda x, y: (x + 3 * y) % 1543),
       ("(2x-y)%2011", lambda x, y: (2 * x - y) % 2011)]))

def roi(name, shot, box):
    try:
        im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png")
    except FileNotFoundError:
        print(name, "MISSING", shot); return
    x1, y1, x2, y2 = box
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

roi("checker_grip", "close-stock-marksman", (1420, 510, 1580, 610))
roi("stock_wood", "close-stock-marksman", (700, 430, 1100, 560))
roi("pistol_slide", "close-recv-pistol", (800, 320, 1700, 520))
roi("falcon_port", "close-recv-falcon", (950, 395, 1250, 470))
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
          sum(1 for v in d2 if v >= 3))
except FileNotFoundError:
    print("crossbow guard shot MISSING")
# pistol close shots: list available names once
import glob
print("pistol shots:", [os.path.basename(p) for p in
      sorted(glob.glob(f"screenshots/v88ew-{tag}-*pistol*.png"))])
print("close shots:", [os.path.basename(p) for p in
      sorted(glob.glob(f"screenshots/v88ew-{tag}-close-*.png"))])
