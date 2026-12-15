#!/usr/bin/env python3
"""GF ROI measure: marksman handguard/forend smoothness, crossbow
pistol-grip panel flap + trigger-guard gap, AWM thumbhole void.
Usage: gf_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "ge-after"

def roi(name, shot, box):
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    x1, y1, x2, y2 = box
    px = im.load(); vals = []; eh = ev = n = dark = light = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1
            dark += v < 40; light += v > 180
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} hedge={eh/n:.4f} vedge={ev/n:.4f} "
          f"dark_frac={dark/n:.3f} light_frac={light/n:.3f}")

def col_runs(name, shot, rows, xr, thr=110):
    """dark runs per row: gap between grip and trigger guard visible."""
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    px = im.load()
    for y in rows:
        runs = []; s = None
        for x in range(*xr):
            d = px[x, y] < thr
            if d and s is None: s = x
            if not d and s is not None:
                if x - s >= 4: runs.append((s, x - 1))
                s = None
        print(name, "row", y, "dark_runs", runs)

# marksman handguard upper tube (close-mag, right of receiver) +
# forend stock side between receiver and first band
roi("marksman_handguard", "close-mag-marksman", (1000, 430, 1500, 560))
roi("marksman_forend_side", "close-mag-marksman", (1000, 560, 1350, 700))
# crossbow pistol grip + panel (close-grip) and guard gap rows
roi("crossbow_grip", "close-grip-crossbow", (830, 380, 1100, 780))
col_runs("crossbow_grip_guard", "close-grip-crossbow", (400, 450, 500),
         (800, 1500))
# AWM thumbhole void (close-stock): light frac = khaali jagah
roi("longshot_thumbhole", "close-stock-longshot", (480, 300, 1250, 900))
col_runs("longshot_stock", "close-stock-longshot", (400, 600, 800),
         (150, 1750), thr=150)
