#!/usr/bin/env python3
"""Child CZ before/after: fitted close (gol dot/lens, scope decal) +
mag close (wavy band), 13 sample guns + standalone attach."""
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
    grid([[(f"v83cz-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v83cz-after-close-fitted-{wid}.png", f"after {wid} fitted close (gol dot/lens)")],
          [(f"v83cz-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v83cz-after-close-{third}-{wid}.png", f"after {wid} {third} (mag band seedha)")]],
         f"v83cz-compare-{wid}.png")
grid([[(f"v83cz-before-standalone-reddot-front.png", "before red_dot front (square dot)"),
       (f"v83cz-after-standalone-reddot-front.png", "after red_dot front (gol dot, lens depth)")],
      [(f"v83cz-before-standalone-scope_2x.png", "before scope_2x decal"),
       (f"v83cz-after-standalone-scope_2x.png", "after scope_2x decal bara")],
      [(f"v83cz-before-standalone-scope_4x.png", "before scope_4x decal"),
       (f"v83cz-after-standalone-scope_4x.png", "after scope_4x decal bara")],
      [(f"v83cz-before-standalone-extmag.png", "before ext_mag wavy band"),
       (f"v83cz-after-standalone-extmag.png", "after ext_mag band seedha")]],
     "v83cz-compare-standalone.png")
