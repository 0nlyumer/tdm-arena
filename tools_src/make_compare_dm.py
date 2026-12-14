#!/usr/bin/env python3
"""Child DM before/after: fitted close (decal pura + battery seg16 + glint smooth, scope decal) +
mag close (rib misalign), 13 sample guns + standalone attach."""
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
    grid([[(f"v88dm-before-close-fitted-{wid}.png", f"before {wid} fitted close"),
           (f"v88dm-after-close-fitted-{wid}.png", f"after {wid} fitted close (decal pura + battery seg16 + glint smooth)")],
          [(f"v88dm-before-close-{third}-{wid}.png", f"before {wid} {third}"),
           (f"v88dm-after-close-{third}-{wid}.png", f"after {wid} {third} (mag (unchanged))")]],
         f"v88dm-compare-{wid}.png")
grid([[(f"v88dm-before-standalone-reddot-front.png", "before red_dot front glint n=8"),
       (f"v88dm-after-standalone-reddot-front.png", "after red_dot front glint n=9 span kam")],
      [(f"v88dm-before-standalone-scope_2x.png", "before scope_2x eyecup 22"),
       (f"v88dm-after-standalone-scope_2x.png", "after scope_2x eyecup 24, decal 26.2mm exact")],
      [(f"v88dm-before-standalone-scope_4x.png", "before scope_4x decal"),
       (f"v88dm-after-standalone-scope_4x.png", "after scope_4x ring gap saaf")],
      [(f"v88dm-before-standalone-scope_8x.png", "before scope_8x ring squeezed"),
       (f"v88dm-after-standalone-scope_8x.png", "after scope_8x ring gap saaf")],
      [(f"v88dm-before-standalone-reddot-rear.png", "before red_dot rear"),
       (f"v88dm-after-standalone-reddot-rear.png", "after red_dot rear (unchanged seg)")],
      [(f"v88dm-before-standalone-reddot-side.png", "before glint side proud 0.20mm"),
       (f"v88dm-after-standalone-reddot-side.png", "after glint side proud wahi 0.20mm")],
      [(f"v88dm-before-standalone-reddot-decal.png", "before decal ARENA kata (body bulge)"),
       (f"v88dm-after-standalone-reddot-decal.png", "after decal pura TDM ARENA, battery door")],
      [(f"v88dm-before-standalone-scope_4x-rear.png", "before scope_4x eyecup 22-vert"),
       (f"v88dm-after-standalone-scope_4x-rear.png", "after scope_4x eyecup 24-vert")],
      [(f"v88dm-before-standalone-scope_4x-front.png", "before scope_4x objective"),
       (f"v88dm-after-standalone-scope_4x-front.png", "after scope_4x objective glint n=9")],
      [(f"v88dm-before-standalone-extmag.png", "before ext_mag"),
       (f"v88dm-after-standalone-extmag.png", "after ext_mag (unchanged)")]],
     "v88dm-compare-standalone.png")
