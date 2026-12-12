#!/usr/bin/env python3
"""Child CB P0 batch before/after composites: armory + receiver close +
stock close, same camera dono taraf (harness dev_v71cb_guns)."""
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
    d = ImageDraw.Draw(canvas)
    y = 0
    for r, row in enumerate(rows):
        x = 0
        for n, lab in row:
            canvas.paste(load(n), (x, y + label_h))
            d.text((x + 10, y + 8), lab, fill=(255, 255, 255))
            x += cw
        y += rh[r]
    canvas.save(S + out)
    print(out, canvas.size)


for wid, nm in [("ridge", "P-24 ridge"), ("hornet", "P-UMP hornet"), ("wasp", "P-Uzi wasp")]:
    grid([[(f"v71cb-before-armory-{wid}.png", f"before {nm} armory"),
           (f"v71cb-after-armory-{wid}.png", f"after {nm} armory")],
          [(f"v71cb-before-close-recv-{wid}.png", f"before {nm} receiver close"),
           (f"v71cb-after-close-recv-{wid}.png", f"after {nm} receiver close")],
          [(f"v71cb-before-close-stock-{wid}.png", f"before {nm} stock/grip close"),
           (f"v71cb-after-close-stock-{wid}.png", f"after {nm} stock/grip close")]],
         f"v71cb-compare-{wid}.png")
