#!/usr/bin/env python3
"""HH measure: hornet carrier blend root cause + checker edge collapse +
pistol diagonal + crossbow guard station spacing. Usage: hh_measure.py <tag>"""
import sys, statistics as st, math
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "hb-after"

print("== hornet blend root cause (mm): receiver hw 28.0, carrier face 28.5")
print("   (sirf 0.5 proud), eject lip outer 31.5, cavity back plate outer")
print("   24.0 = receiver solid ke ANDAR chhupa; cavity floor asal mein")
print("   polymer receiver face hai (lum ~49.5) aur carrier lum ~47.7 ->")
print("   blend. Baqi guns receiver dark/tan hai is liye carrier parhta hai.")
print("   Fix: eject_back off 7.0 -> 2.8mm, back outer carrier face se")
print("   0.3mm peechay, lip se 3.3mm gehra dark cavity floor har gun par.")
print("== checker: HB rough .64 ne diamond specular mara (edge .0126->.0019")
print("   grip ROI), field lum 57.5 stock 91 se gehra theek. Fix nstr")
print("   .85->1.4 + rough .64->.52 + base halka gehra, field wahi, edge wapas.")
print("== pistol diagonal: slide rail seg10 superellipse exp.38, side band")
print("   quad 37x10.6mm, vertex normal gradient diagonal par crease.")
print("   Fix exp .38->.26 (side flat, top corner tez, edge-split 38deg).")
print("== crossbow guard: uniform-u CR station seg 1.9-13.3mm, lambay")
print("   segment front post par shading band; silhouette smooth hai")
print("   (max|d2| 3px) steps metric slope gin raha tha. Fix arc-length")
print("   resample 30 station, seg barabar ~6.5mm, tris/extent wahi.")
print("== ridge bolt measured: bolt_body cy-29.45 r8 outer 37.45, lip")
print("   outer 27.5 -> 9.95mm lip se bahar; wahi AABB width extent hai,")
print("   AABB preserve rule se ridge untouched, gap barqarar.")

def roi(name, shot, box):
    try:
        im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    except FileNotFoundError:
        print(name, "MISSING", shot); return
    x1, y1, x2, y2 = box; px = im.load(); vals = []
    eh = ev = n = dark = light = mid = 0
    for y in range(y1, y2):
        for x in range(x1, x2):
            v = px[x, y]; vals.append(v); n += 1
            dark += v < 40; light += v > 180; mid += 95 < v < 180
            if x + 1 < x2 and abs(px[x + 1, y] - v) > 18: ev += 1
            if y + 1 < y2 and abs(px[x, y + 1] - v) > 18: eh += 1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} dark_frac={dark/n:.3f} "
          f"midgrey_frac={mid/n:.3f} light_frac={light/n:.3f}")

roi("hornet_port_interior", "close-recv-hornet", (880, 410, 1120, 510))
roi("hornet_receiver", "close-recv-hornet", (500, 410, 740, 470))
roi("hornet_eject_hb", "close-recv-hornet", (850, 380, 1150, 520))
roi("falcon_port", "close-recv-falcon", (1050, 260, 1350, 400))
roi("falcon_eject_hb", "close-recv-falcon", (1000, 230, 1400, 430))
roi("viper_eject_hb", "close-recv-viper", (950, 250, 1350, 450))
roi("checker_grip", "close-stock-marksman", (1420, 510, 1580, 610))
roi("stock_wood", "close-stock-marksman", (700, 430, 1100, 560))
roi("marksman_checker_hb", "close-fitted-marksman", (700, 650, 1250, 900))
roi("pistol_slide_mid", "close-recv-pistol", (700, 200, 1600, 380))
roi("pistol_slide_hb", "close-recv-pistol", (300, 150, 1800, 420))
roi("pistol_barrel_hb", "close-recv-pistol", (400, 180, 1750, 300))
try:
    px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
    prof = []
    for x in range(1100, 1380, 2):
        ys = [y for y in range(380, 620) if px[x, y] < 70]
        prof.append(max(ys) if ys else 0)
    d1 = [b - a for a, b in zip(prof, prof[1:])]
    d2 = [abs(b - a) for a, b in zip(d1, d1[1:])]
    steps = sum(1 for a, b in zip(prof[::2], prof[2::2]) if abs(b - a) >= 3)
    print("crossbow_guard steps4px", steps, "max|d2|", max(d2),
          "mean|d2|", round(st.mean(d2), 2), "kinks>=3",
          sum(1 for v in d2 if v >= 3), "range", min(prof), max(prof))
except FileNotFoundError:
    print("crossbow guard shot MISSING")
