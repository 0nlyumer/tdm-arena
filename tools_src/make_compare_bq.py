#!/usr/bin/env python3
"""Child BQ composites from BM (before) + BQ (after) screenshots."""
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


grid([[("v68bm-char9-crown.png", "BM char9 crown"),
       ("v69bq-char9-crown.png", "BQ char9 crown")],
      [("v68bm-char5-jawside.png", "BM char5 jaw side"),
       ("v69bq-char5-jawside.png", "BQ char5 jaw side")],
      [("v68bm-char9-fringe.png", "BM char9 fringe"),
       ("v69bq-char9-fringe.png", "BQ char9 fringe")],
      [("v68bm-char9-hairside.png", "BM char9 side"),
       ("v69bq-char9-hairside.png", "BQ char9 side")],
      [("v68bm-char5-neckfront.png", "BM char5 neck/strap"),
       ("v69bq-char5-neckfront.png", "BQ char5 neck/strap")],
      [("v68bm-lobbygrip-left.png", "BM lobby left grip"),
       ("v69bq-lobbygrip-left.png", "BQ lobby left grip")]],
     "v69bq-before-after.png")
grid([[("v69bq-char%d-facefront.png" % c, "BQ char%d face" % c)
       for c in range(5, 10)]],
     "v69bq-faces-composite.png")
grid([[("v69bq-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3)],
      [("v69bq-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3, 6)]],
     "v69bq-sneeze-sequence.png")
grid([[("v69bq-char5-full.png", "BQ char5"),
       ("v69bq-char9-full.png", "BQ char9"),
       ("v69bq-height-lineup.png", "BQ height lineup 1-9")]],
     "v69bq-sheet-composite.png")
grid([[("v69bq-char9-crown.png", "BQ char9 crown"),
       ("v69bq-char5-jawside.png", "BQ char5 jaw side"),
       ("v69bq-char5-hands.png", "BQ char5 hands"),
       ("v69bq-char9-feet.png", "BQ char9 feet")],
      [("v69bq-char5-joints.png", "BQ char5 joints"),
       ("v69bq-char9-chest.png", "BQ char9 chest"),
       ("v69bq-char5-rewear.png", "BQ char5 rewear"),
       ("v69bq-char8-rewear.png", "BQ char8 rewear")]],
     "v69bq-detail-composite.png")
