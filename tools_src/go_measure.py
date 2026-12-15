#!/usr/bin/env python3
"""GO ROI measure weakest guns: marksman/longshot/falcon receiver slab +
eject flat bolt slot, crossbow guard bottom faceting + rail numbers.
Usage: go_measure.py <tag>  (gm-after = before)"""
import sys, statistics as st
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "gm-after"

def roi(name, shot, box):
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    x1, y1, x2, y2 = box
    px = im.load(); vals = []; eh = ev = n = dark = light = mid = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1
            dark += v < 40; light += v > 180; mid += 95 < v < 180
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} dark_frac={dark/n:.3f} "
          f"midgrey_frac={mid/n:.3f} light_frac={light/n:.3f}")

# close-fitted framing (1920x1080), boxes from GM fitted shots
roi("marksman_recv", "close-fitted-marksman", (430, 620, 1320, 880))
roi("marksman_eject", "close-fitted-marksman", (800, 700, 1120, 800))
roi("marksman_serialstrip", "close-fitted-marksman", (520, 830, 1200, 900))
roi("longshot_recv", "close-fitted-longshot", (340, 620, 1620, 980))
roi("longshot_eject", "close-fitted-longshot", (900, 680, 1240, 780))
roi("longshot_nameplate", "close-fitted-longshot", (500, 850, 1450, 930))
roi("falcon_upper", "close-fitted-falcon", (150, 500, 1900, 900))
roi("falcon_eject", "close-fitted-falcon", (900, 600, 1350, 780))
roi("crossbow_railnum", "close-fitted-crossbow", (600, 740, 1450, 830))
roi("crossbow_guard_cornerBL", "close-grip-crossbow", (1085, 435, 1145, 495))
roi("crossbow_guard_cornerBR", "close-grip-crossbow", (1330, 435, 1395, 495))
roi("crossbow_trigger", "close-grip-crossbow", (1180, 320, 1300, 500))
# guard bottom edge profile: lowest dark px per column, step count
px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
prof = []
for x in range(1100, 1380, 4):
    ys = [y for y in range(380, 620) if px[x, y] < 70]
    prof.append(max(ys) if ys else 0)
steps = sum(1 for a, b in zip(prof, prof[1:]) if abs(b - a) >= 3)
print("crossbow_guard_bottom_profile", prof)
print("crossbow_guard_bottom_steps>=3px", steps, "range", min(prof), max(prof))
# rail number white run widths (crossbow fitted, y scan)
px = Image.open(f"screenshots/v88ew-{tag}-close-fitted-crossbow.png").convert("L").load()
for y in (770, 785, 800):
    runs = []; s = None
    for x in range(500, 1600):
        if px[x, y] > 150 and s is None: s = x
        if px[x, y] <= 150 and s is not None:
            if x - s >= 4: runs.append((s, x - s))
            s = None
    print("crossbow_railnum_row", y, runs[:14])
