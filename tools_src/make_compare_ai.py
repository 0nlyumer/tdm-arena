#!/usr/bin/env python3
"""Child AI composites: before (AE/AF) over after (AI)."""
from PIL import Image, ImageDraw
import os

S = "screenshots/"


def load(name):
    p = S + name
    return Image.open(p).convert("RGB") if os.path.exists(p) else None


def grid(rows, out, cell_w=640):
    imgs = []
    for row in rows:
        r = []
        for name in row:
            im = load(name)
            if im is None:
                im = Image.new("RGB", (cell_w, cell_w * 9 // 16), (40, 40, 40))
            h = int(im.height * cell_w / im.width)
            r.append(im.resize((cell_w, h)))
        imgs.append(r)
    W = cell_w * max(len(r) for r in imgs)
    H = sum(max(i.height for i in r) for r in imgs)
    canvas = Image.new("RGB", (W, H), (24, 24, 24))
    y = 0
    for r in imgs:
        x = 0
        for i in r:
            canvas.paste(i, (x, y))
            x += cell_w
        y += max(i.height for i in r)
    canvas.save(S + out, optimize=True)
    print("wrote", out, canvas.size)


def labelled(pairs, out, cell_w=800):
    """pairs: [(label, filename)] stacked 2-col with label bar."""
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


if __name__ == "__main__":
    # char5 composite: full / shoulder / chest / face (AI after)
    grid([[f"v60ai-char5-{n}.png" for n in ("full", "side", "face", "chest")],
          [f"v60ai-char5-{n}.png" for n in
           ("shoulder", "shoulderfront", "arm", "hands")]],
         "v60ai-char5-composite.png", 560)
    # sheet4: chars 6-9 full / facefront / chest
    grid([[f"v60ai-char{c}-full.png" for c in (6, 7, 8, 9)],
          [f"v60ai-char{c}-facefront.png" for c in (6, 7, 8, 9)],
          [f"v60ai-char{c}-chest.png" for c in (6, 7, 8, 9)]],
         "v60ai-sheet4-composite.png", 560)
    # faces identity row 5-9 front
    grid([[f"v60ai-char{c}-facefront.png" for c in (5, 6, 7, 8, 9)]],
         "v60ai-faces-composite.png", 480)
    # hairline row
    grid([[f"v60ai-char{c}-hairline.png" for c in (5, 6, 7, 8, 9)]],
         "v60ai-hairline-composite.png", 480)
    # before/after labelled
    labelled([
        ("BEFORE char5 shoulder (AE)", "v60ae-char5-shoulder.png"),
        ("AFTER char5 shoulder (AI)", "v60ai-char5-shoulder.png"),
        ("BEFORE char9 face/fringe (AE)", "v60ae-char9-face.png"),
        ("AFTER char9 fringe (AI)", "v60ai-char9-fringe.png"),
        ("BEFORE machete handgrip (AF)", "v60af-after-handgrip-machete.png"),
        ("AFTER machete handgrip (AI)", "v60af-ai-after-handgrip-machete.png"),
        ("BEFORE viper handfore (AF)", "v60af-after-handfore-viper.png"),
        ("AFTER viper handfore (AI)", "v60af-ai-after-handfore-viper.png"),
        ("BEFORE pan handgrip (AF)", "v60af-after-handgrip-pan.png"),
        ("AFTER pan handgrip (AI)", "v60af-ai-after-handgrip-pan.png"),
        ("BEFORE char5 full (AE)", "v60ae-char5-full.png"),
        ("AFTER char5 full (AI)", "v60ai-char5-full.png"),
    ], "v60ai-before-after.png", 800)
