#!/usr/bin/env python3
"""Child AN composites: before/after labelled pairs."""
from PIL import Image, ImageDraw
import os

S = "screenshots/"


def load(name):
    p = S + name
    return Image.open(p).convert("RGB") if os.path.exists(p) else None


def labelled(pairs, out, cell_w=800):
    rows = [pairs[i:i + 2] for i in range(0, len(pairs), 2)]
    cells = []
    for row in rows:
        r = []
        for label, name in row:
            im = load(name)
            if im is None:
                im = Image.new("RGB", (cell_w, cell_w * 9 // 16), (40, 40, 40))
            h = int(im.height * cell_w / im.width)
            im = im.resize((cell_w, h))
            bar = Image.new("RGB", (cell_w, 34), (18, 18, 18))
            ImageDraw.Draw(bar).text((12, 9), label, fill=(240, 240, 240))
            cell = Image.new("RGB", (cell_w, h + 34))
            cell.paste(bar, (0, 0))
            cell.paste(im, (0, 34))
            r.append(cell)
        cells.append(r)
    W = cell_w * 2
    H = sum(max(i.height for i in r) for r in cells)
    canvas = Image.new("RGB", (W, H), (24, 24, 24))
    y = 0
    for r in cells:
        x = 0
        for i in r:
            canvas.paste(i, (x, y))
            x += cell_w
        y += max(i.height for i in r)
    canvas.save(S + out, optimize=True)
    print("wrote", out, canvas.size)


def pair(label, name):
    return [(f"BEFORE {label}", f"v62an-before-{name}.png"),
            (f"AFTER {label}", f"v62an-after-{name}.png")]


if __name__ == "__main__":
    pairs = []
    for wid in ("bear", "wasp", "marksman", "pistol"):
        pairs += pair(wid + " kitA", f"gun-{wid}-kita")
    labelled(pairs, "v62an-compare-guns1.png")
    pairs = []
    for wid in ("twin", "crossbow", "buzzsaw"):
        pairs += pair(wid + " kitA", f"gun-{wid}-kita")
    pairs += pair("viper holo+angled closeup",
                  "closeup-viper-holo-angled")
    labelled(pairs, "v62an-compare-guns2.png")
    pairs = []
    for label, name in (("marksman kitB cheek+scope6", "gun-marksman-kitb"),
                        ("twin kitB loops", "gun-twin-kitb")):
        pairs += pair(label, name)
    labelled(pairs, "v62an-compare-guns3.png")
    pairs = []
    for c in (5, 6, 7, 8, 9):
        pairs += pair(f"char{c} vest front", f"vest-char{c}-front")
    labelled(pairs, "v62an-compare-vest-chars.png", 640)
    pairs = []
    for label, name in (("char5 vest side", "vest-char5-side"),
                        ("char8 vest side", "vest-char8-side"),
                        ("vest skin dragon", "vest-skin-dragon-front"),
                        ("vest skin glacier", "vest-skin-glacier-front")):
        pairs += pair(label, name)
    labelled(pairs, "v62an-compare-vest-skins.png")
