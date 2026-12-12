#!/usr/bin/env python3
"""Child AM composites: before (AI/AF) over after (AM)."""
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
    grid([[f"v61am-char5-{n}.png" for n in ("full", "side", "face", "chest")],
          [f"v61am-char5-{n}.png" for n in
           ("shoulder", "shoulderfront", "arm", "hands")]],
         "v61am-char5-composite.png", 560)
    # sheet4: chars 6-9 full / facefront / chest
    grid([[f"v61am-char{c}-full.png" for c in (6, 7, 8, 9)],
          [f"v61am-char{c}-facefront.png" for c in (6, 7, 8, 9)],
          [f"v61am-char{c}-chest.png" for c in (6, 7, 8, 9)]],
         "v61am-sheet4-composite.png", 560)
    # faces identity row 5-9 front
    grid([[f"v61am-char{c}-facefront.png" for c in (5, 6, 7, 8, 9)]],
         "v61am-faces-composite.png", 480)
    # hairline/fringe row (6-8 hairline shots not in AM subset runs;
    # facefront carries the hairline read for those)
    grid([["v61am-char5-hairline.png", "v61am-char6-facefront.png",
           "v61am-char7-facefront.png", "v61am-char8-facefront.png",
           "v61am-char9-fringe.png"]],
         "v61am-hairline-composite.png", 480)
    # before/after labelled
    labelled([
        ("BEFORE char5 shoulder (AI)", "v60ai-char5-shoulder.png"),
        ("AFTER char5 shoulder (AM)", "v61am-char5-shoulder.png"),
        ("BEFORE char9 face/fringe (AI)", "v60ai-char9-fringe.png"),
        ("AFTER char9 fringe (AM)", "v61am-char9-fringe.png"),
        ("BEFORE machete handgrip (before)", "v60af-am-before-handgrip-machete.png"),
        ("AFTER machete handgrip (AM)", "v60af-am-after-handgrip-machete.png"),
        ("BEFORE viper handfore (before)", "v60af-am-before-handfore-viper.png"),
        ("AFTER viper handfore (AM)", "v60af-am-after-handfore-viper.png"),
        ("BEFORE pan handgrip (before)", "v60af-am-before-handgrip-pan.png"),
        ("AFTER pan handgrip (AM)", "v60af-am-after-handgrip-pan.png"),
        ("BEFORE char5 full (AI)", "v60ai-char5-full.png"),
        ("AFTER char5 full (AM)", "v61am-char5-full.png"),
    ], "v61am-before-after.png", 800)

    labelled([
        ("BEFORE faces 5-9 (AI)", "v60ai-faces-composite.png"),
        ("AFTER faces 5-9 (AM)", "v61am-faces-composite.png"),
        ("BEFORE char9 fringe (AI)", "v60ai-char9-fringe.png"),
        ("AFTER char9 fringeleft (AM)", "v61am-char9-fringeleft.png"),
        ("BEFORE char5 shoulderfront (AI)", "v60ai-char5-shoulderfront.png"),
        ("AFTER char5 shoulderfront (AM)", "v61am-char5-shoulderfront.png"),
        ("BEFORE viper handgrip (before)", "v60af-am-before-handgrip-viper.png"),
        ("AFTER viper handgrip (AM)", "v60af-am-after-handgrip-viper.png"),
    ], "v61am-identity-composite.png", 800)
