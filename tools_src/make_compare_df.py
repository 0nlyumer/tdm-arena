#!/usr/bin/env python3
"""Child DF before/after: fitted close (lens glint feather, scope decal) +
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
    grid([[(f"v86df-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v86df-after-close-fitted-{wid}.png", f"after {wid} fitted close (lens glint feather)")],
          [(f"v86df-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v86df-after-close-{third}-{wid}.png", f"after {wid} {third} (mag (unchanged))")]],
         f"v86df-compare-{wid}.png")
grid([[(f"v86df-before-standalone-reddot-front.png", "before red_dot front (glint sakht)"),
       (f"v86df-after-standalone-reddot-front.png", "after red_dot front (glint feather)")],
      [(f"v86df-before-standalone-scope_2x.png", "before scope_2x ring chhupa"),
       (f"v86df-after-standalone-scope_2x.png", "after scope_2x ring saaf")],
      [(f"v86df-before-standalone-scope_4x.png", "before scope_4x decal"),
       (f"v86df-after-standalone-scope_4x.png", "after scope_4x ring gap saaf")],
      [(f"v86df-before-standalone-scope_8x.png", "before scope_8x ring squeezed"),
       (f"v86df-after-standalone-scope_8x.png", "after scope_8x ring gap saaf")],
      [(f"v86df-before-standalone-extmag.png", "before ext_mag"),
       (f"v86df-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v86df-compare-standalone.png")
