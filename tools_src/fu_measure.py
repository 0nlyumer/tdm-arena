#!/usr/bin/env python3
"""FU ROI measure: edge density / lum sd / dark frac in detail ROIs.
Usage: fu_measure.py <tag>  (screenshots/v88ew-<tag>-*.png)"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "ft-after"
ROIS = [
 ("marksman_floorplate", "close-mag-marksman", (420, 640, 790, 735)),
 ("marksman_checker", "close-stock-marksman", (1430, 500, 1710, 690)),
 ("longshot_mag", "close-mag-longshot", (815, 365, 1135, 730)),
 ("longshot_mag_spineband", "close-mag-longshot", (950, 365, 1010, 730)),
 ("crossbow_limb_top", "top-crossbow", (1425, 0, 1710, 430)),
 ("crossbow_limb_bot", "top-crossbow", (1425, 650, 1710, 1080)),
 ("crossbow_fore", "close-recv-crossbow", (1500, 700, 1830, 1080)),
]
for name, shot, (x1, y1, x2, y2) in ROIS:
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    px = im.load(); vals = []; edges = 0; n = 0; dark = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1; dark += v < 40
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: edges += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: edges += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={edges/n:.4f} dark_frac={dark/n:.3f}")
