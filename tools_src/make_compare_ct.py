#!/usr/bin/env python3
"""Child CT before/after: fitted close + receiver close + mag close, 14 guns."""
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
for wid in ["viper","bear","wasp","falcon","marksman","twin","longshot","buzzsaw","ridge","kite","hornet","pistol","pump","crossbow"]:
    grid([[(f"v80ct-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v80ct-after-close-fitted-{wid}.png", f"after {wid} fitted close")],
          [(f"v80ct-before-close-recv-{wid}.png", f"before {wid} receiver/recess/bolt"),
           (f"v80ct-after-close-recv-{wid}.png", f"after {wid} receiver/recess/bolt")],
          [(f"v80ct-before-close-mag-{wid}.png", f"before {wid} mag/stock"),
           (f"v80ct-after-close-mag-{wid}.png", f"after {wid} mag/stock")]],
         f"v80ct-compare-{wid}.png")
grid([[("v80ct-before-standalone-reddot.png", "before standalone red_dot decal"),
       ("v80ct-after-standalone-reddot.png", "after standalone red_dot decal")]],
     "v80ct-compare-reddot.png")
