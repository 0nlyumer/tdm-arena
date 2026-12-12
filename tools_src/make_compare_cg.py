#!/usr/bin/env python3
"""Child CG remaining firearms batch before/after composites: armory + receiver close +
stock close, same camera dono taraf (harness dev_v74cg_guns)."""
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


for wid, nm in [("buzzsaw", "P-249 buzzsaw"), ("longshot", "P-AWM longshot"), ("twin", "P-686 twin"), ("pistol", "P-92 pistol")]:
    grid([[(f"v74cg-before-armory-{wid}.png", f"before {nm} armory"),
           (f"v74cg-after2-armory-{wid}.png", f"after {nm} armory")],
          [(f"v74cg-before-close-recv-{wid}.png", f"before {nm} receiver close"),
           (f"v74cg-after2-close-recv-{wid}.png", f"after {nm} receiver close")],
          [(f"v74cg-before-close-stock-{wid}.png", f"before {nm} stock/grip close"),
           (f"v74cg-after2-close-stock-{wid}.png", f"after {nm} stock/grip close")]],
         f"v74cg-compare-{wid}.png")
