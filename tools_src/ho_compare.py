#!/usr/bin/env python3
"""HO wide compares: before hm-after, after ho-after. 1920 wide +
2560 montage + texture diagonal strip (nickel/blade/crowbar crops)."""
from PIL import Image, ImageDraw
S = "screenshots/"
GUNS = ["viper", "bear", "wasp", "falcon", "marksman", "longshot",
        "buzzsaw", "ridge", "kite", "hornet", "pistol", "pump",
        "crossbow"]
def load(n, w=960):
    im = Image.open(S + n).convert("RGB")
    return im.resize((w, int(im.height * w / im.width)))
for g in GUNS:
    rows = [[(f"v88ew-hm-after-close-recv-{g}.png", f"BEFORE HM {g} recv"),
             (f"v88ew-ho-after-close-recv-{g}.png",
              f"AFTER HO {g} recv diag-outside+pistol-grain+checker+falcon-depth")],
            [(f"v88ew-hm-after-armory-{g}.png", f"BEFORE HM {g} armory"),
             (f"v88ew-ho-after-armory-{g}.png", f"AFTER HO {g} armory")]]
    cw, lh = 960, 30
    rh = [max(load(n).height for n, _ in r) + lh for r in rows]
    c = Image.new("RGB", (cw * 2, sum(rh)), (24, 24, 28))
    d = ImageDraw.Draw(c); y = 0
    for r, row in enumerate(rows):
        for i, (n, lab) in enumerate(row):
            c.paste(load(n), (i * cw, y + lh))
            d.text((i * cw + 10, y + 8), lab, fill=(255, 255, 0))
        y += rh[r]
    c.save(S + f"v88ew-ho-compare-{g}.png"); print(g, c.size)
tiles = [(g, load(f"v88ew-ho-after-close-recv-{g}.png", 640))
         for g in GUNS]
cols = 4; rows = (len(tiles) + cols - 1) // cols
th = tiles[0][1].height + 24
c = Image.new("RGB", (640 * cols, th * rows), (24, 24, 28))
d = ImageDraw.Draw(c)
for i, (g, im) in enumerate(tiles):
    x, y = (i % cols) * 640, (i // cols) * th
    c.paste(im, (x, y + 24)); d.text((x + 10, y + 6), g,
                                     fill=(255, 255, 0))
c.save(S + "v88ew-ho-montage-recv.png"); print("montage", c.size)
# checker + pistol detail compare (stock/grip crops, 1920 wide)
for name, shot in (("marksman-stock", "close-stock-marksman"),
                   ("pistol-recv", "close-recv-pistol"),
                   ("crossbow-grip", "close-grip-crossbow")):
    a = load(f"v88ew-hm-after-{shot}.png"); b = load(
        f"v88ew-ho-after-{shot}.png")
    c = Image.new("RGB", (1920, a.height + 30), (24, 24, 28))
    d = ImageDraw.Draw(c)
    c.paste(a, (0, 30)); c.paste(b, (960, 30))
    d.text((10, 8), f"BEFORE HM {name}", fill=(255, 255, 0))
    d.text((970, 8), f"AFTER HO {name}", fill=(255, 255, 0))
    c.save(S + f"v88ew-ho-compare-{name}.png"); print(name, c.size)
