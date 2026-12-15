#!/usr/bin/env python3
"""GQ ROI: remaining-10 flat bolt slot+plus + pistol barrel/nameplate,
crossbow guard, falcon/longshot lower slab, marksman knob.
Usage: gq_measure.py <tag>  (go-after = before)"""
import sys, statistics as st
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "go-after"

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

# close-recv centre band har remaining gun (eject isi band mein)
for g in ("viper","bear","wasp","buzzsaw","ridge","kite","hornet","pump"):
    roi(f"{g}_recvband", f"close-recv-{g}", (600, 300, 1400, 700))
roi("viper_eject_slot", "close-recv-viper", (930, 480, 1260, 600))
roi("viper_nameplate", "close-recv-viper", (530, 710, 1010, 780))
roi("bear_eject", "close-recv-bear", (920, 440, 1240, 560))
roi("bear_serialstrip", "close-recv-bear", (350, 585, 680, 645))
roi("buzzsaw_eject_slot", "close-recv-buzzsaw", (1000, 450, 1330, 570))
roi("pistol_barrel", "close-recv-pistol", (400, 180, 1750, 300))
roi("pistol_nameplate", "close-recv-pistol", (620, 700, 1720, 900))
roi("falcon_lower", "close-fitted-falcon", (500, 700, 1200, 950))
roi("longshot_lower", "close-fitted-longshot", (500, 800, 1300, 1000))
roi("marksman_knobarea", "close-fitted-marksman", (430, 620, 800, 900))
roi("crossbow_guard_cornerBL", "close-grip-crossbow", (1085, 435, 1145, 495))
roi("crossbow_guard_cornerBR", "close-grip-crossbow", (1330, 435, 1395, 495))
px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
prof = []
for x in range(1100, 1380, 4):
    ys = [y for y in range(380, 620) if px[x, y] < 70]
    prof.append(max(ys) if ys else 0)
steps = sum(1 for a, b in zip(prof, prof[1:]) if abs(b - a) >= 3)
print("crossbow_guard_bottom_steps>=3px", steps, "range", min(prof), max(prof))
