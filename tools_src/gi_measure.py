#!/usr/bin/env python3
"""GI ROI measure: marksman checker carved depth + groove concave
shading, crossbow guard floating posts + corner knob protrusion,
AWM thumbhole fillet spike/seam + cheek-wheel numbering + grip-cap
grey slab + butt checker strip. Usage: gi_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "gg-after"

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

def dark_runs(shot, x, yr, thr=60):
    px = load(shot).load(); runs = []; s = None
    for y in range(*yr):
        d = px[x, y] < thr
        if d and s is None: s = y
        if not d and s is not None:
            runs.append((s, y - 1)); s = None
    if s is not None: runs.append((s, yr[1] - 1))
    return runs

def dark_frac_box(shot, box, thr=60):
    px = load(shot).load(); x1, y1, x2, y2 = box
    n = d = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            n += 1; d += px[x, y] < thr
    return d / n

# --- marksman checker + groove shading profile (close-mag)
roi("marksman_checker", "close-mag-marksman", (1450, 525, 1910, 625))
roi("marksman_checker_wrist", "close-stock-marksman", (700, 450, 1150, 700))
# groove vertical lum profile at centre x: concave = gradient top->bot
im = load("close-mag-marksman"); px = im.load()
prof = []
for y in range(520, 640, 8):
    vals = [px[x, y] for x in range(1000, 1150)]
    prof.append((y, round(st.mean(vals), 1)))
print("marksman_groove_rowlum", prof)
for x in (970, 1050):
    print("marksman_groove_col", x, dark_runs("close-mag-marksman", x, (500, 640), 45))

# --- crossbow guard: post-top gap to rail + corner knob
for x in (1080, 1380):
    print("crossbow_guard_col", x,
          dark_runs("close-grip-crossbow", x, (150, 560), 70))
print("crossbow_guard_corner_BL dark_frac=%.3f" %
      dark_frac_box("close-grip-crossbow", (1085, 435, 1145, 495)))
print("crossbow_guard_corner_BR dark_frac=%.3f" %
      dark_frac_box("close-grip-crossbow", (1330, 435, 1395, 495)))
# knob protrusion: dark width of bottom bar row vs corner row
px = load("close-grip-crossbow").load()
for y in (430, 455, 470, 490):
    xs = [x for x in range(1050, 1450) if px[x, y] < 70]
    print("crossbow_guard_row", y, (min(xs), max(xs)) if xs else None,
          "n=", len(xs))
roi("crossbow_grip_panel", "close-grip-crossbow", (860, 400, 1040, 700))

# --- longshot thumbhole / wheels / grip cap / butt strip
im = load("close-stock-longshot"); px = im.load()
pts = [(x, y) for y in range(380, 720) for x in range(980, 1460)
       if px[x, y] > 180]
if pts:
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    print(f"longshot_thumbhole_void bbox={bw}x{bh} fill={len(pts)/(bw*bh):.3f} "
          f"x={min(xs)}..{max(xs)} y={min(ys)}..{max(ys)}")
roi("longshot_thumbhole", "close-stock-longshot", (480, 300, 1250, 900))
# spike: dark intrusion into void top rows (fillet tip below spine)
for y in (400, 430, 460, 500):
    xs = [x for x in range(900, 1500) if px[x, y] > 180]
    print("longshot_void_row", y, (min(xs), max(xs)) if xs else None)
roi("longshot_wheel1", "close-stock-longshot", (500, 120, 620, 260))
roi("longshot_wheel2", "close-stock-longshot", (855, 120, 975, 260))
roi("longshot_butt_strip", "close-stock-longshot", (325, 180, 375, 900))
roi("longshot_grip_cap", "close-stock-longshot", (1350, 915, 1570, 1005))
for x in (760,):
    print("longshot_monopod_col", x,
          dark_runs("close-stock-longshot", x, (700, 1080), 110))
