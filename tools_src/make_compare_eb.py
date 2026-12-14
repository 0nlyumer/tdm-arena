#!/usr/bin/env python3
"""Child EB before/after: glint ghula, tick patli + digit seedhay,
ring band light-catch khatam, rear lens convex + inner ring,
obj ring grey rim + turret tick flush. 13 guns + standalone."""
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
    grid([[(f"v88eb-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v88eb-after-close-fitted-{wid}.png", f"after {wid} fitted close (glint ghula, band gehra)")],
          [(f"v88eb-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88eb-after-close-{third}-{wid}.png", f"after {wid} {third} (unchanged)")]],
         f"v88eb-compare-{wid}.png")
grid([[(f"v88eb-before-standalone-scope_8x-knobcap.png", "before 8x tick chaura block, digit bend"),
       (f"v88eb-after-standalone-scope_8x-knobcap.png", "after 8x tick patli line, digit seedhay baray")],
      [(f"v88eb-before-standalone-scope_8x-objclose.png", "before 8x glint teal leaf, band silver arc"),
       (f"v88eb-after-standalone-scope_8x-objclose.png", "after 8x glint ghuli jhalak, band/ring gehra")],
      [(f"v88eb-before-standalone-scope_8x-eyerear.png", "before 8x rear lens flat, tunnel kaala"),
       (f"v88eb-after-standalone-scope_8x-eyerear.png", "after 8x rear lens convex + inner ring")],
      [(f"v88eb-before-standalone-scope_8x-ringband.png", "before 8x ring band roshni pakarta"),
       (f"v88eb-after-standalone-scope_8x-ringband.png", "after 8x band untextured gehra")],
      [(f"v88eb-before-standalone-scope_8x-turrettop.png", "before 8x turret top"),
       (f"v88eb-after-standalone-scope_8x-turrettop.png", "after 8x turret tick flush patli")],
      [(f"v88eb-before-standalone-scope_2x-knobcap.png", "before 2x knobcap"),
       (f"v88eb-after-standalone-scope_2x-knobcap.png", "after 2x tick patli, digit seedhay")],
      [(f"v88eb-before-standalone-scope_2x-objclose.png", "before 2x objclose"),
       (f"v88eb-after-standalone-scope_2x-objclose.png", "after 2x glint ghula, ring gehra")],
      [(f"v88eb-before-standalone-scope_2x-eyerear.png", "before 2x eyerear flat"),
       (f"v88eb-after-standalone-scope_2x-eyerear.png", "after 2x convex + inner ring")],
      [(f"v88eb-before-standalone-scope_4x-extreme.png", "before 4x extreme tunnel"),
       (f"v88eb-after-standalone-scope_4x-extreme.png", "after 4x inner ring parhta")],
      [(f"v88eb-before-standalone-reddot-battery.png", "before red_dot battery"),
       (f"v88eb-after-standalone-reddot-battery.png", "after red_dot battery pura wahi")],
      [(f"v88eb-before-standalone-reddot-front.png", "before red_dot front glint"),
       (f"v88eb-after-standalone-reddot-front.png", "after red_dot glint ghula")],
      [(f"v88eb-before-standalone-extmag.png", "before ext_mag"),
       (f"v88eb-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v88eb-compare-standalone.png")
