#!/usr/bin/env python3
"""GF before=ge-after/after=gf-after wide compares: 13 guns +
standalone + GE shape rows (crossbow top, marksman/longshot stock)."""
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
    rows = [[(f"v88ew-ge-after-close-fitted-{wid}.png", f"before {wid} fitted close (GE)"),
             (f"v88ew-gf-after-close-fitted-{wid}.png", f"after {wid} fitted close (GF shape)")],
            [(f"v88ew-ge-after-close-{third}-{wid}.png", f"before {wid} {third}"),
             (f"v88ew-gf-after-close-{third}-{wid}.png", f"after {wid} {third}")]]
    if wid == "crossbow":
        rows.append([(f"v88ew-ge-after-top-crossbow.png", "before crossbow top (GE chord taper, moti limb)"),
                     (f"v88ew-gf-after-top-crossbow.png", "after crossbow top (GF patli limb taper)")])
    if wid in ("marksman", "longshot"):
        rows.append([(f"v88ew-ge-after-close-stock-{wid}.png", f"before {wid} stock"),
                     (f"v88ew-gf-after-close-stock-{wid}.png", f"after {wid} stock GF")])
    grid(rows, f"v88ew-gf-compare-{wid}.png")
grid([[(f"v88ew-ge-after-standalone-scope_8x-rear.png", "before 8x rear"),
       (f"v88ew-gf-after-standalone-scope_8x-rear.png", "after 8x rear unchanged")],
      [(f"v88ew-ge-after-standalone-scope_4x-extreme.png", "before 4x extreme"),
       (f"v88ew-gf-after-standalone-scope_4x-extreme.png", "after 4x extreme unchanged")],
      [(f"v88ew-ge-after-standalone-reddot-front.png", "before red_dot"),
       (f"v88ew-gf-after-standalone-reddot-front.png", "after red_dot unchanged")],
      [(f"v88ew-ge-after-standalone-extmag.png", "before ext_mag"),
       (f"v88ew-gf-after-standalone-extmag.png", "after ext_mag unchanged")]],
     "v88ew-gf-compare-standalone.png")
