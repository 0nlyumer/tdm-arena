#!/usr/bin/env python3
"""Child BN before/after composites: weakest guns cheek/selector + helmet/bag/vest."""
from PIL import Image, ImageDraw
S = "screenshots/"


def load(n, w=640):
    im = Image.open(S + n).convert("RGB")
    return im.resize((w, int(im.height * w / im.width)))


def grid(rows, out, label_h=28):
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
            d.text((x + 8, y + 7), lab, fill=(255, 255, 255))
            x += cw
        y += rh[r]
    canvas.save(S + out)
    print(out, canvas.size)


for wid, nm in [("bear", "P-47"), ("marksman", "P-98"), ("wasp", "P-Uzi"), ("kite", "P-SKS"), ("pump", "P-1897")]:
    grid([[(f"v66bf-after-armory-{wid}.png" if wid in ("bear","marksman") else f"v67bj-after-armory-{wid}.png", f"before {nm}"),
           (f"v68bn-after-armory-{wid}.png", f"after {nm}")]],
         f"v68bn-compare-{wid}.png")
grid([[("v67bj-after-helm2-front.png", "before helm2 (BJ after)"),
       ("v68bn-after-helm2-front.png", "after helm2")],
      [("v67bj-after-bag3-back.png", "before bag3 (BJ after)"),
       ("v68bn-after-bag3-back.png", "after bag3 back")],
      [("v67bj-after-vest2-front.png", "before vest2 (BJ after)"),
       ("v68bn-after-vest2-front.png", "after vest2")]],
     "v68bn-compare-gear.png")
