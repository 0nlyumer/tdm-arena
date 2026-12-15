#!/usr/bin/env python3
"""FT before=fr-after/after=ft-after wide compares: 13 guns + standalone.
FR script before bhi after file thi — yahan asal before fr-after hai."""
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
    grid([[(f"v88ew-fr-after-close-fitted-{wid}.png", f"before {wid} fitted close (FR)"),
           (f"v88ew-ft-after-close-fitted-{wid}.png", f"after {wid} fitted close (FT rear slope/rim/glint)")],
          [(f"v88ew-fr-after-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88ew-ft-after-close-{third}-{wid}.png", f"after {wid} {third}")]],
         f"v88ew-ft-compare-{wid}.png")
grid([[(f"v88ew-fr-after-standalone-scope_8x-rear.png", "before 8x rear core oval + rim line"),
       (f"v88ew-ft-after-standalone-scope_8x-rear.png", "after 8x rear slope linear")],
      [(f"v88ew-fr-after-standalone-scope_8x-extreme.png", "before 8x extreme glint leaf"),
       (f"v88ew-ft-after-standalone-scope_8x-extreme.png", "after 8x extreme glint chaura/naram")],
      [(f"v88ew-fr-after-standalone-scope_8x-eyerear.png", "before 8x eyerear"),
       (f"v88ew-ft-after-standalone-scope_8x-eyerear.png", "after 8x eyerear rim")],
      [(f"v88ew-fr-after-standalone-scope_8x-knobcap.png", "before 8x knobcap"),
       (f"v88ew-ft-after-standalone-scope_8x-knobcap.png", "after 8x knobcap cap wahi (annulus had)")],
      [(f"v88ew-fr-after-standalone-scope_8x-ringband.png", "before 8x ringband"),
       (f"v88ew-ft-after-standalone-scope_8x-ringband.png", "after 8x ringband wahi")],
      [(f"v88ew-fr-after-standalone-scope_2x-rear.png", "before 2x rear"),
       (f"v88ew-ft-after-standalone-scope_2x-rear.png", "after 2x rear")],
      [(f"v88ew-fr-after-standalone-scope_4x-extreme.png", "before 4x extreme"),
       (f"v88ew-ft-after-standalone-scope_4x-extreme.png", "after 4x extreme glint")],
      [(f"v88ew-fr-after-standalone-reddot-front.png", "before red_dot warm glint"),
       (f"v88ew-ft-after-standalone-reddot-front.png", "after red_dot wahi untouched")],
      [(f"v88ew-fr-after-standalone-extmag.png", "before ext_mag"),
       (f"v88ew-ft-after-standalone-extmag.png", "after ext_mag unchanged")]],
     "v88ew-ft-compare-standalone.png")
