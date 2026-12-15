#!/usr/bin/env python3
"""GG ROI measure: marksman groove nok + checker flat plate, crossbow
guard square kona + panel rib protrusion, AWM thumbhole rectangle +
monopod gap. Usage: gg_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "gf-after"

def load(shot):
    return Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")

def roi(name, shot, box):
    im = load(shot); x1, y1, x2, y2 = box
    px = im.load(); vals = []; eh = ev = n = dark = light = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1
            dark += v < 40; light += v > 180
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} dark_frac={dark/n:.3f} "
          f"light_frac={light/n:.3f}")

def dark_height(shot, x, yr, thr=45):
    px = load(shot).load(); runs = []; s = None
    for y in range(*yr):
        d = px[x, y] < thr
        if d and s is None: s = y
        if not d and s is not None:
            runs.append((s, y - 1)); s = None
    return runs

def dark_frac_box(shot, box, thr=60):
    px = load(shot).load(); x1, y1, x2, y2 = box
    n = d = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            n += 1; d += px[x, y] < thr
    return d / n

# --- marksman: groove nok (tip height vs centre height) + checker
for x in (935, 970, 1050, 1200):
    print("marksman_groove_col", x, dark_height("close-mag-marksman", x, (500, 640)))
roi("marksman_checker", "close-mag-marksman", (1450, 525, 1910, 625))
roi("marksman_forend_side", "close-mag-marksman", (1000, 560, 1350, 700))

# --- crossbow: guard konay square fill + panel rib protrusion
print("crossbow_guard_corner_BL dark_frac=%.3f" %
      dark_frac_box("close-grip-crossbow", (1085, 435, 1145, 495)))
print("crossbow_guard_corner_BR dark_frac=%.3f" %
      dark_frac_box("close-grip-crossbow", (1330, 435, 1395, 495)))
px = load("close-grip-crossbow").load()
# grip panel right edge per row (dark run ending <1070), rib rows spike
edges = []
for y in range(390, 720, 6):
    xs = [x for x in range(840, 1070) if px[x, y] < 60]
    if xs: edges.append((y, max(xs)))
print("crossbow_grip_right_edge min=%d max=%d spread=%d" %
      (min(e for _, e in edges), max(e for _, e in edges),
       max(e for _, e in edges) - min(e for _, e in edges)))
roi("crossbow_grip", "close-grip-crossbow", (830, 380, 1100, 780))

# --- longshot: thumbhole void fill + monopod gap + spine tube
im = load("close-stock-longshot"); px = im.load()
# void = light pixels inside thumbhole ROI; fill = light / bbox area
pts = [(x, y) for y in range(380, 720) for x in range(980, 1460)
       if px[x, y] > 180]
if pts:
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    print(f"longshot_thumbhole_void bbox={bw}x{bh} fill={len(pts)/(bw*bh):.3f}")
roi("longshot_thumbhole", "close-stock-longshot", (480, 300, 1250, 900))
# monopod column: darkest column cluster below stock bar, x 550..750
for x in (760, 780):
    print("longshot_monopod_col", x,
          dark_height("close-stock-longshot", x, (700, 1080), thr=110))
roi("longshot_spine", "close-stock-longshot", (800, 150, 1450, 380))
