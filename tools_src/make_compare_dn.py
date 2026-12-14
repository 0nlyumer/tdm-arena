#!/usr/bin/env python3
"""Child DN before/after: fitted close (decal pura + battery seg16 + glint smooth, scope decal) +
mag close (rib misalign), 13 sample guns + standalone attach."""
from PIL import Image, ImageDraw
S = "screenshots/"
def load(n, w=960):
    im = Image.open(S + n).convert("RGB")
    return im.resize((w, int(im.height * w / im.width)))
def grid(rows, out, label_h=30):
    cols = max(len(r) for r in rows)
    cw = max(load(n).width for r in rows for n, _ in r)
    rh = [max(load(n).height for n, _ in r) + label_h for r in rows]
    canvas = Image.new("RGB", (cw * cols, sum(rh)), (24, 24, 28))
    d = ImageDraw.Draw(canvas); y = 0
    for r, row in enumerate(rows):
        x = 0
        for n, lab in row:
            canvas.paste(load(n), (x, y + label_h))
            d.text((x + 10, y + 8), lab, fill=(255, 255, 255)); x += cw
        y += rh[r]
    canvas.save(S + out); print(out, canvas.size)
for wid in ["viper","bear","wasp","falcon","marksman","longshot","buzzsaw","ridge","kite","hornet","pistol","pump","crossbow"]:
    third = "grip" if wid == "crossbow" else "mag"
    grid([[(f"v88dn-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v88dn-after-close-fitted-{wid}.png", f"after {wid} fitted close (objective open + parallax far + turret/dot restore)")],
          [(f"v88dn-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88dn-after-close-{third}-{wid}.png", f"after {wid} {third} (mag (unchanged))")]],
         f"v88dn-compare-{wid}.png")
grid([[(f"v88dn-before-standalone-reddot-front.png", "before red_dot front"),
       (f"v88dn-after-standalone-reddot-front.png", "after red_dot front dot 10-gon")],
      [(f"v88dn-before-standalone-scope_2x.png", "before scope_2x"),
       (f"v88dn-after-standalone-scope_2x.png", "after scope_2x decal 26.2mm exact, band gap")],
      [(f"v88dn-before-standalone-scope_4x.png", "before scope_4x decal"),
       (f"v88dn-after-standalone-scope_4x.png", "after scope_4x ring gap saaf")],
      [(f"v88dn-before-standalone-scope_8x.png", "before scope_8x ring squeezed"),
       (f"v88dn-after-standalone-scope_8x.png", "after scope_8x ring gap saaf")],
      [(f"v88dn-before-standalone-reddot-rear.png", "before red_dot rear"),
       (f"v88dn-after-standalone-reddot-rear.png", "after red_dot rear (unchanged seg)")],
      [(f"v88dn-before-standalone-reddot-side.png", "before glint side proud 0.20mm"),
       (f"v88dn-after-standalone-reddot-side.png", "after glint side proud wahi 0.20mm")],
      [(f"v88dn-before-standalone-reddot-decal.png", "before decal"),
       (f"v88dn-after-standalone-reddot-decal.png", "after decal pura TDM ARENA")],
      [(f"v88dn-before-standalone-scope_4x-rear.png", "before scope_4x rear"),
       (f"v88dn-after-standalone-scope_4x-rear.png", "after scope_4x rear")],
      [(f"v88dn-before-standalone-scope_4x-front.png", "before scope_4x objective"),
       (f"v88dn-after-standalone-scope_4x-front.png", "after scope_4x objective open lens")],
      [(f"v88dn-before-standalone-scope_2x-objclose.png", "before 2x objective capped disc, ring 24"),
       (f"v88dn-after-standalone-scope_2x-objclose.png", "after 2x open ring 28, recess+lens depth")],
      [(f"v88dn-before-standalone-scope_2x-parallax.png", "before 2x parallax crescent bell mein"),
       (f"v88dn-after-standalone-scope_2x-parallax.png", "after 2x near side saaf, parallax far-side")],
      [(f"v88dn-before-standalone-scope_2x-parallaxfar.png", "before 2x far side"),
       (f"v88dn-after-standalone-scope_2x-parallaxfar.png", "after 2x far parallax 19-gon turret-x")],
      [(f"v88dn-before-standalone-scope_2x-band.png", "before 2x band tuck 3.5mm mag ring"),
       (f"v88dn-after-standalone-scope_2x-band.png", "after 2x mag ring peechay, 1mm gap, decal exact")],
      [(f"v88dn-before-standalone-reddot-turrettop.png", "before red-dot turret 12-gon"),
       (f"v88dn-after-standalone-reddot-turrettop.png", "after red-dot turret 16-gon")],
      [(f"v88dn-before-standalone-reddot-dot.png", "before dot 7-gon"),
       (f"v88dn-after-standalone-reddot-dot.png", "after dot 10-gon")],
      [(f"v88dn-before-standalone-scope_4x-parallax.png", "before 4x parallax 15-gon near"),
       (f"v88dn-after-standalone-scope_4x-parallax.png", "after 4x near saaf far parallax")],
      [(f"v88dn-before-standalone-extmag.png", "before ext_mag"),
       (f"v88dn-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v88dn-compare-standalone.png")
