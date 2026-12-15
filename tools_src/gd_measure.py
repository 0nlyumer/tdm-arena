#!/usr/bin/env python3
"""GD ROI measure: limb width profile, checker bar signature,
AWM grip frame, fore slab. Usage: gd_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "fu-after"

def roi(name, shot, box):
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    x1, y1, x2, y2 = box
    px = im.load(); vals = []; eh = ev = n = dark = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1; dark += v < 40
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} hedge={eh/n:.4f} vedge={ev/n:.4f} "
          f"dark_frac={dark/n:.3f}")

# crossbow limb plan-view width profile (top shot, upper limb)
im = Image.open(f"screenshots/v88ew-{tag}-top-crossbow.png").convert("L")
px = im.load()
widths = []
for y in range(10, 420, 20):
    xs = [x for x in range(1350, 1800) if px[x, y] < 90]
    widths.append((y, (max(xs) - min(xs) + 1) if xs else 0))
print("crossbow_limb_widths", widths)
ws = [w for _, w in widths if w > 50]
if ws:
    print(f"crossbow_limb width root~{ws[0]} tip~{ws[-1]} "
          f"taper_ratio={ws[-1]/ws[0]:.3f} sd={st.pstdev(ws):.1f}")

roi("marksman_checker", "close-stock-marksman", (1430, 500, 1710, 690))
roi("marksman_forend", "armory-marksman", (950, 460, 1400, 590))
roi("longshot_grip", "armory-longshot", (555, 475, 645, 665))
roi("longshot_forend", "armory-longshot", (880, 455, 1240, 560))
roi("crossbow_fore", "armory-crossbow", (1125, 485, 1265, 655))
roi("crossbow_limb_top", "top-crossbow", (1425, 0, 1710, 430))
