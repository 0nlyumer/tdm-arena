#!/usr/bin/env python3
"""Child CI crossbow/melee/attachments before/after composites: armory + receiver close +
stock close, same camera dono taraf (harness dev_v75ci_guns)."""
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


for wid, nm in [("crossbow", "P-Crossbow"), ("pan", "P-Pan"),
                ("machete", "P-Machete"), ("crowbar", "P-Crowbar"),
                ("sickle", "P-Sickle")]:
    grid([[(f"v75ci-before-armory-{wid}.png", f"before {nm} armory"),
           (f"v75ci-after-armory-{wid}.png", f"after {nm} armory")],
          [(f"v75ci-before-close-recv-{wid}.png", f"before {nm} close"),
           (f"v75ci-after-close-recv-{wid}.png", f"after {nm} close")],
          [(f"v75ci-before-close-stock-{wid}.png", f"before {nm} handle/stock close"),
           (f"v75ci-after-close-stock-{wid}.png", f"after {nm} handle/stock close")]],
         f"v75ci-compare-{wid}.png")

grid([[(f"v75ci-before-standalone-{a}.png", f"before attach {a}"),
       (f"v75ci-after-standalone-{a}.png", f"after attach {a}")]
      for a in ["scope_4x", "scope_8x", "red_dot", "suppressor",
                "foregrip", "ext_mag", "laser", "scope_2x"]],
     "v75ci-compare-attachments.png")

grid([[(f"v75ci-before-aj-{g}-{l}.png", f"before {g} {l}"),
       (f"v75ci-after-aj-{g}-{l}.png", f"after {g} {l}")]
      for g, l in [("viper", "holo-comp-angled-quick-tactical-laser"),
                   ("falcon", "scope6-flash-half-extended"),
                   ("longshot", "cheekpad-quickdraw"),
                   ("pump", "choke-bulletloops-vertical")]],
     "v75ci-compare-aj.png")
