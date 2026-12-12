#!/usr/bin/env python3
"""Child BM composites from BI (before) + BM (after) screenshots."""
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


grid([[("v67bi-char9-fringe.png", "BI char9 fringe"),
       ("v68bm-char9-fringe.png", "BM char9 fringe")],
      [("v67bi-char9-hairside.png", "BI char9 side"),
       ("v68bm-char9-hairside.png", "BM char9 side")],
      [("v67bi-char5-neckfront.png", "BI char5 neck/strap"),
       ("v68bm-char5-neckfront.png", "BM char5 neck/strap")],
      [("v67bi-lobbygrip-left.png", "BI lobby left grip"),
       ("v68bm-lobbygrip-left.png", "BM lobby left grip")]],
     "v68bm-before-after.png")
grid([[("v68bm-char%d-facefront.png" % c, "BM char%d face" % c)
       for c in range(5, 10)]],
     "v68bm-faces-composite.png")
grid([[("v68bm-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3)],
      [("v68bm-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3, 6)]],
     "v68bm-sneeze-sequence.png")
grid([[("v68bm-char5-full.png", "BM char5"),
       ("v68bm-char9-full.png", "BM char9"),
       ("v68bm-height-lineup.png", "BM height lineup 1-9")]],
     "v68bm-sheet-composite.png")
grid([[("v68bm-char9-crown.png", "BM char9 crown"),
       ("v68bm-char5-jawside.png", "BM char5 jaw side"),
       ("v68bm-char5-hands.png", "BM char5 hands"),
       ("v68bm-char9-feet.png", "BM char9 feet")],
      [("v68bm-char5-joints.png", "BM char5 joints"),
       ("v68bm-char9-chest.png", "BM char9 chest"),
       ("v68bm-char5-rewear.png", "BM char5 rewear"),
       ("v68bm-char8-rewear.png", "BM char8 rewear")]],
     "v68bm-detail-composite.png")
