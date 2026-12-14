#!/usr/bin/env python3
"""Child ED before/after: glint silhouette khatam, digit 2 pura,
band matte sheen khatam, rear dome gehra + ring metallic,
turret tick z-fight khatam, knob tick patla. 13 guns + standalone."""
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
    grid([[(f"v88ed-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v88ed-after-close-fitted-{wid}.png", f"after {wid} fitted close (glint ghula, band matte)")],
          [(f"v88ed-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88ed-after-close-{third}-{wid}.png", f"after {wid} {third} (unchanged)")]],
         f"v88ed-compare-{wid}.png")
grid([[(f"v88ed-before-standalone-scope_8x-knobcap.png", "before 8x digit 2 kata, tick chunky"),
       (f"v88ed-after-standalone-scope_8x-knobcap.png", "after 8x digit 2 pura, tick patla")],
      [(f"v88ed-before-standalone-scope_8x-objclose.png", "before 8x glint dark crescent, band sheen"),
       (f"v88ed-after-standalone-scope_8x-objclose.png", "after 8x glint ghuli, band matte")],
      [(f"v88ed-before-standalone-scope_8x-eyerear.png", "before 8x rear lens flat neela"),
       (f"v88ed-after-standalone-scope_8x-eyerear.png", "after 8x dome gehra, ring metallic")],
      [(f"v88ed-before-standalone-scope_8x-ringband.png", "before 8x band smooth sheen patti"),
       (f"v88ed-after-standalone-scope_8x-ringband.png", "after 8x band matte, sheen ghuli")],
      [(f"v88ed-before-standalone-scope_8x-turrettop.png", "before 8x turret tick z-fight dhaariyan"),
       (f"v88ed-after-standalone-scope_8x-turrettop.png", "after 8x tick quad saaf, dhaariyan khatam")],
      [(f"v88ed-before-standalone-scope_2x-knobcap.png", "before 2x knobcap"),
       (f"v88ed-after-standalone-scope_2x-knobcap.png", "after 2x digit 2 pura")],
      [(f"v88ed-before-standalone-scope_2x-objclose.png", "before 2x objclose"),
       (f"v88ed-after-standalone-scope_2x-objclose.png", "after 2x glint ghula, ring matte")],
      [(f"v88ed-before-standalone-scope_2x-eyerear.png", "before 2x eyerear flat neela"),
       (f"v88ed-after-standalone-scope_2x-eyerear.png", "after 2x dome + metallic ring")],
      [(f"v88ed-before-standalone-scope_4x-extreme.png", "before 4x extreme"),
       (f"v88ed-after-standalone-scope_4x-extreme.png", "after 4x inner ring metallic")],
      [(f"v88ed-before-standalone-reddot-battery.png", "before red_dot battery"),
       (f"v88ed-after-standalone-reddot-battery.png", "after red_dot battery pura wahi")],
      [(f"v88ed-before-standalone-reddot-front.png", "before red_dot glint teal crescent"),
       (f"v88ed-after-standalone-reddot-front.png", "after red_dot glint chhota ghula")],
      [(f"v88ed-before-standalone-extmag.png", "before ext_mag"),
       (f"v88ed-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v88ed-compare-standalone.png")
