#!/usr/bin/env python3
"""Child CW before/after: fitted close (red-dot/scope) + receiver close
(bolt wear/groove) + mag/grip close, 12 sample guns."""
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
    grid([[(f"v82cw-before-close-fitted-{wid}.png", f"before {wid} fitted close (red-dot/scope)"),
           (f"v82cw-after-close-fitted-{wid}.png", f"after {wid} fitted close (red-dot/scope)")],
          [(f"v82cw-before-close-recv-{wid}.png", f"before {wid} receiver/bolt"),
           (f"v82cw-after-close-recv-{wid}.png", f"after {wid} receiver/bolt wear-kinara")],
          [(f"v82cw-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v82cw-after-close-{third}-{wid}.png", f"after {wid} {third}")]],
         f"v82cw-compare-{wid}.png")
