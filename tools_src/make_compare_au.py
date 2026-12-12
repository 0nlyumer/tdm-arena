#!/usr/bin/env python3
"""Child AU composites: before (AQ) over after (AU)."""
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
    grid([[f"v64au-char5-{n}.png" for n in ("full", "side", "face", "chest")],
          [f"v64au-char5-{n}.png" for n in
           ("shoulder", "shoulderfront", "arm", "hands")]],
         "v64au-char5-composite.png", 560)
    grid([[f"v64au-char{c}-full.png" for c in (6, 7, 8, 9)],
          [f"v64au-char{c}-facefront.png" for c in (6, 7, 8, 9)],
          [f"v64au-char{c}-chest.png" for c in (6, 7, 8, 9)]],
         "v64au-sheet4-composite.png", 560)
    grid([[f"v64au-char{c}-facefront.png" for c in (5, 6, 7, 8, 9)]],
         "v64au-faces-composite.png", 480)
    # 6-8 hairline shots not in AU subset runs; facefront carries it
    grid([["v64au-char5-hairline.png", "v64au-char6-facefront.png",
           "v64au-char7-facefront.png", "v64au-char8-facefront.png",
           "v64au-char9-fringe.png"]],
         "v64au-hairline-composite.png", 480)
    labelled([
        ("BEFORE faces 5-9 (AQ)", "v63aq-faces-composite.png"),
        ("AFTER faces 5-9 (AU)", "v64au-faces-composite.png"),
        ("BEFORE char9 fringe (AQ)", "v63aq-char9-fringe.png"),
        ("AFTER char9 fringe (AU)", "v64au-char9-fringe.png"),
        ("BEFORE char9 fringeleft (AQ)", "v63aq-char9-fringeleft.png"),
        ("AFTER char9 fringeleft (AU)", "v64au-char9-fringeleft.png"),
        ("BEFORE char5 shoulderfront (AQ)", "v63aq-char5-shoulderfront.png"),
        ("AFTER char5 shoulderfront (AU)", "v64au-char5-shoulderfront.png"),
        ("BEFORE char5 chest (AQ)", "v63aq-char5-chest.png"),
        ("AFTER char5 chest (AU)", "v64au-char5-chest.png"),
        ("BEFORE machete handside (AU before)", "v64au-aubefore-handside-machete.png"),
        ("AFTER machete handside (AU)", "v64au-auafter-handside-machete.png"),
        ("BEFORE viper foreside (AU before)", "v64au-aubefore-foreside-viper.png"),
        ("AFTER viper foreside (AU)", "v64au-auafter-foreside-viper.png"),
        ("BEFORE pan handside (AU before)", "v64au-aubefore-handside-pan.png"),
        ("AFTER pan handside (AU)", "v64au-auafter-handside-pan.png"),
        ("BEFORE viper handgrip (AU before)", "v64au-aubefore-handgrip-viper.png"),
        ("AFTER viper handgrip (AU)", "v64au-auafter-handgrip-viper.png"),
        ("BEFORE char5 neckfront (AQ shoulderfront)", "v63aq-char5-shoulderfront.png"),
        ("AFTER char5 neckfront (AU)", "v64au-char5-neckfront.png"),
        ("AFTER char9 hairside (AU)", "v64au-char9-hairside.png"),
        ("AFTER char9 hairback (AU)", "v64au-char9-hairback.png"),
        ("LOBBY viper palm verify (AU)", "v64au-auafter-lobby-viper.png"),
        ("LOBBY machete palm verify (AU)", "v64au-auafter-lobby-machete.png"),
    ], "v64au-identity-composite.png", 800)
    labelled([
        ("BEFORE char5 full (AQ)", "v63aq-char5-full.png"),
        ("AFTER char5 full (AU)", "v64au-char5-full.png"),
        ("BEFORE char9 full (AQ)", "v63aq-char9-full.png"),
        ("AFTER char9 full (AU)", "v64au-char9-full.png"),
        ("BEFORE char5 shoulder (AQ)", "v63aq-char5-shoulder.png"),
        ("AFTER char5 shoulder (AU)", "v64au-char5-shoulder.png"),
        ("BEFORE machete handgrip (AU before)", "v64au-aubefore-handgrip-machete.png"),
        ("AFTER machete handgrip (AU)", "v64au-auafter-handgrip-machete.png"),
    ], "v64au-before-after.png", 800)
