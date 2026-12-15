#!/usr/bin/env python3
"""Child ER before/after: glint rim crescent, band cyl-UV,
rear 3-step core, ribs rubber, tick mid-grey. 13 guns + standalone."""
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
    grid([[(f"v88er-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v88er-after-close-fitted-{wid}.png", f"after {wid} fitted close (glint broken wisp, band cap dark matte)")],
          [(f"v88er-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88er-after-close-{third}-{wid}.png", f"after {wid} {third} (unchanged)")]],
         f"v88er-compare-{wid}.png")
grid([[(f"v88er-before-standalone-scope_8x-knobcap.png", "before 8x knobcap"),
       (f"v88er-after-standalone-scope_8x-knobcap.png", "after 8x knobcap (tick wahi)")],
      [(f"v88er-before-standalone-scope_8x-objclose.png", "before 8x glint broken faint flash, band cap matte arc"),
       (f"v88er-after-standalone-scope_8x-objclose.png", "after 8x glint broken faint, band cap dark")],
      [(f"v88er-before-standalone-scope_8x-eyerear.png", "before 8x rear offset oval, ribs grey"),
       (f"v88er-after-standalone-scope_8x-eyerear.png", "after 8x rear eccentric core, ribs darker")],
      [(f"v88er-before-standalone-scope_8x-ringband.png", "before 8x ringband"),
       (f"v88er-after-standalone-scope_8x-ringband.png", "after 8x ringband cap dark, grain wahi")],
      [(f"v88er-before-standalone-scope_8x-turrettop.png", "before 8x turrettop"),
       (f"v88er-after-standalone-scope_8x-turrettop.png", "after 8x turrettop wahi")],
      [(f"v88er-before-standalone-scope_2x-knobcap.png", "before 2x knobcap"),
       (f"v88er-after-standalone-scope_2x-knobcap.png", "after 2x knobcap wahi")],
      [(f"v88er-before-standalone-scope_2x-objclose.png", "before 2x objclose"),
       (f"v88er-after-standalone-scope_2x-objclose.png", "after 2x glint broken wisp, band cap dark matte")],
      [(f"v88er-before-standalone-scope_2x-eyerear.png", "before 2x eyerear offset"),
       (f"v88er-after-standalone-scope_2x-eyerear.png", "after 2x rear offset")],
      [(f"v88er-before-standalone-scope_4x-extreme.png", "before 4x extreme"),
       (f"v88er-after-standalone-scope_4x-extreme.png", "after 4x rear eccentric + band cap dark")],
      [(f"v88er-before-standalone-reddot-battery.png", "before red_dot battery"),
       (f"v88er-after-standalone-reddot-battery.png", "after red_dot battery wahi")],
      [(f"v88er-before-standalone-reddot-front.png", "before red_dot warm glint"),
       (f"v88er-after-standalone-reddot-front.png", "after red_dot glint broken faint")],
      [(f"v88er-before-standalone-extmag.png", "before ext_mag"),
       (f"v88er-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v88er-compare-standalone.png")
