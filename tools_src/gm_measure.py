#!/usr/bin/env python3
"""GM ROI measure: remaining silver eject plates (viper/bear/buzzsaw/
wasp/ridge/kite/hornet/pump) on close-recv, crossbow trigger/guard
on close-grip, marksman bolt knob on close-recv.
Usage: gm_measure.py <tag>"""
import sys
from PIL import Image
import statistics as st
tag = sys.argv[1] if len(sys.argv) > 1 else "gk-after"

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

# eject plate ROIs (close-recv, plate located by neutral-grey scan)
roi("viper_eject", "close-recv-viper", (520, 505, 1000, 575))
roi("bear_eject", "close-recv-bear", (915, 440, 1210, 560))
roi("buzzsaw_eject", "close-recv-buzzsaw", (995, 475, 1325, 565))
roi("wasp_eject", "close-recv-wasp", (1155, 335, 1665, 525))
roi("ridge_eject", "close-recv-ridge", (600, 430, 950, 510))
roi("kite_eject", "close-recv-kite", (955, 435, 1205, 485))
roi("hornet_eject", "close-recv-hornet", (795, 395, 1165, 525))
roi("pump_eject", "close-recv-pump", (1195, 435, 1445, 525))
# receiver context
roi("viper_recv", "close-recv-viper", (320, 430, 500, 640))
roi("bear_recv", "close-recv-bear", (250, 450, 700, 650))
roi("wasp_recv", "close-recv-wasp", (100, 650, 900, 850))

# crossbow guard corners + trigger blade (close-grip, GK boxes)
roi("crossbow_guard_cornerBL", "close-grip-crossbow", (1085, 435, 1145, 495))
roi("crossbow_guard_cornerBR", "close-grip-crossbow", (1330, 435, 1395, 495))
roi("crossbow_trigger", "close-grip-crossbow", (1180, 320, 1300, 500))
px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
for y in (460, 475, 490, 505):
    xs = [x for x in range(1000, 1500) if px[x, y] < 70]
    print("crossbow_guard_row", y, (min(xs), max(xs)) if xs else None,
          "n=", len(xs))

# marksman bolt knob silhouette (close-recv): dark blob width per row
roi("marksman_knob", "close-recv-marksman", (350, 380, 750, 700))
px = Image.open(f"screenshots/v88ew-{tag}-close-recv-marksman.png").convert("L").load()
for y in range(400, 700, 40):
    xs = [x for x in range(300, 900) if px[x, y] < 70]
    print("marksman_row", y, (min(xs), max(xs), len(xs)) if xs else None)
