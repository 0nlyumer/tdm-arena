#!/usr/bin/env python3
"""GK ROI measure: eject-bolt silver plate (marksman/longshot/falcon),
marksman groove tip light point, crossbow guard square U, AWM
thumbhole void/seam. Usage: gk_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "gi-after"

def load(shot):
    return Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")

def roi(name, shot, box):
    im = load(shot); x1, y1, x2, y2 = box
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

# eject bolt plate ROIs (close-fitted, plate located by grey-run scan)
roi("marksman_eject", "close-fitted-marksman", (830, 715, 1040, 785))
roi("longshot_eject", "close-fitted-longshot", (940, 655, 1245, 725))
roi("falcon_eject", "close-fitted-falcon", (985, 650, 1225, 715))
# receiver context (plate contrast vs host)
roi("marksman_recv", "close-fitted-marksman", (500, 650, 800, 850))
roi("falcon_recv", "close-fitted-falcon", (400, 600, 900, 800))

# marksman groove: centre vs tips (close-mag, GI rows 554-639)
roi("marksman_groove_centre", "close-mag-marksman", (1000, 550, 1150, 645))
roi("marksman_groove_tipL", "close-mag-marksman", (880, 550, 990, 645))
roi("marksman_groove_tipR", "close-mag-marksman", (1160, 550, 1280, 645))
im = load("close-mag-marksman"); px = im.load()
for x in range(860, 1320, 40):
    col = [px[x, y] for y in range(545, 650)]
    print("groove_col", x, "maxlum", max(col), "mean", round(st.mean(col), 1))

# crossbow guard: corner boxes (GI) + bottom-bar row widths + tube sheen
roi("crossbow_guard", "close-grip-crossbow", (1050, 300, 1450, 520))
roi("crossbow_guard_cornerBL", "close-grip-crossbow", (1085, 435, 1145, 495))
roi("crossbow_guard_cornerBR", "close-grip-crossbow", (1330, 435, 1395, 495))
px = load("close-grip-crossbow").load()
for y in (420, 445, 460, 475, 490, 505):
    xs = [x for x in range(1000, 1500) if px[x, y] < 70]
    print("crossbow_guard_row", y, (min(xs), max(xs)) if xs else None,
          "n=", len(xs))
for x in (1080, 1120, 1380):
    col = [y for y in range(150, 560) if px[x, y] < 70]
    print("crossbow_guard_col", x, (min(col), max(col)) if col else None)

# longshot thumbhole void + seam (GI method)
im = load("close-stock-longshot"); px = im.load()
pts = [(x, y) for y in range(380, 720) for x in range(980, 1460)
       if px[x, y] > 180]
if pts:
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    print(f"longshot_thumbhole_void bbox={bw}x{bh} fill={len(pts)/(bw*bh):.3f} "
          f"x={min(xs)}..{max(xs)} y={min(ys)}..{max(ys)} light_px={len(pts)}")
roi("longshot_thumbhole", "close-stock-longshot", (480, 300, 1250, 900))
roi("longshot_fillet_top", "close-stock-longshot", (1000, 330, 1470, 470))
