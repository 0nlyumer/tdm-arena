#!/usr/bin/env python3
"""GE ROI measure: crossbow fore slab width, marksman diamond border
dark ring, AWM cheek knob blob + grip rake. Usage: ge_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "gd-after"

def roi(name, shot, box):
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    x1, y1, x2, y2 = box
    px = im.load(); vals = []; eh = ev = n = dark = vdark = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1
            dark += v < 40; vdark += v < 35
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} hedge={eh/n:.4f} vedge={ev/n:.4f} "
          f"dark_frac={dark/n:.3f} vdark_frac={vdark/n:.3f}")

def row_widths(name, shot, rows, xr, thr=110):
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    px = im.load(); out = []
    for y in rows:
        xs = [x for x in range(*xr) if px[x, y] < thr]
        out.append((y, (max(xs) - min(xs) + 1) if xs else 0,
                    round((min(xs) + max(xs)) / 2) if xs else 0))
    print(name, "row_width_centre", out)

# crossbow fore-grip slab (armory): width per row = slab read
row_widths("crossbow_fore", "armory-crossbow", (510, 550, 590, 630),
           (1080, 1320))
roi("crossbow_fore", "armory-crossbow", (1125, 485, 1265, 655))
# marksman diamond border (close stock + armory forend)
roi("marksman_diamond", "close-stock-marksman", (1400, 500, 1720, 680))
roi("marksman_forend", "armory-marksman", (950, 460, 1400, 590))
# AWM cheek knobs (close stock) + grip rake centres
roi("longshot_cheek", "close-stock-longshot", (480, 120, 980, 260))
row_widths("longshot_knob", "close-stock-longshot", (175, 195, 215),
           (500, 960), thr=45)
row_widths("longshot_grip", "close-stock-longshot", (450, 650, 850),
           (1480, 1760), thr=150)
roi("longshot_grip", "armory-longshot", (555, 475, 645, 665))
