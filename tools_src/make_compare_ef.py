#!/usr/bin/env python3
"""Child EF before/after: glint silhouette khatam, digit 2 pura,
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
    grid([[(f"v88ef-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v88ef-after-close-fitted-{wid}.png", f"after {wid} fitted close (warm glint, band anodized)")],
          [(f"v88ef-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88ef-after-close-{third}-{wid}.png", f"after {wid} {third} (unchanged)")]],
         f"v88ef-compare-{wid}.png")
grid([[(f"v88ef-before-standalone-scope_8x-knobcap.png", "before 8x knob cap flat grey"),
       (f"v88ef-after-standalone-scope_8x-knobcap.png", "after 8x cap anodized dark")],
      [(f"v88ef-before-standalone-scope_8x-objclose.png", "before 8x glint leaf, band flat grey"),
       (f"v88ef-after-standalone-scope_8x-objclose.png", "after 8x glint ghula, band tube-blend")],
      [(f"v88ef-before-standalone-scope_8x-eyerear.png", "before 8x rear flat navy, ribs grey"),
       (f"v88ef-after-standalone-scope_8x-eyerear.png", "after 8x 2-ring dome, ribs dark")],
      [(f"v88ef-before-standalone-scope_8x-ringband.png", "before 8x band flat grey patti"),
       (f"v88ef-after-standalone-scope_8x-ringband.png", "after 8x band anodized gradient")],
      [(f"v88ef-before-standalone-scope_8x-turrettop.png", "before 8x turrettop"),
       (f"v88ef-after-standalone-scope_8x-turrettop.png", "after 8x cap dark")],
      [(f"v88ef-before-standalone-scope_2x-knobcap.png", "before 2x knobcap"),
       (f"v88ef-after-standalone-scope_2x-knobcap.png", "after 2x cap dark")],
      [(f"v88ef-before-standalone-scope_2x-objclose.png", "before 2x objclose"),
       (f"v88ef-after-standalone-scope_2x-objclose.png", "after 2x glint ghula, ring anodized")],
      [(f"v88ef-before-standalone-scope_2x-eyerear.png", "before 2x eyerear flat navy"),
       (f"v88ef-after-standalone-scope_2x-eyerear.png", "after 2x 2-ring dome")],
      [(f"v88ef-before-standalone-scope_4x-extreme.png", "before 4x extreme"),
       (f"v88ef-after-standalone-scope_4x-extreme.png", "after 4x dome/ribs dark")],
      [(f"v88ef-before-standalone-reddot-battery.png", "before red_dot battery"),
       (f"v88ef-after-standalone-reddot-battery.png", "after red_dot battery wahi")],
      [(f"v88ef-before-standalone-reddot-front.png", "before red_dot neela crescent alag"),
       (f"v88ef-after-standalone-reddot-front.png", "after red_dot warm ruby glint ghula")],
      [(f"v88ef-before-standalone-extmag.png", "before ext_mag"),
       (f"v88ef-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v88ef-compare-standalone.png")
