#!/usr/bin/env python3
"""Child BI composites from BE (before) + BI (after) screenshots."""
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


grid([[("v66be-char9-fringe.png", "BE char9 fringe"),
       ("v67bi-char9-fringe.png", "BI char9 fringe")],
      [("v66be-char9-hairside.png", "BE char9 side"),
       ("v67bi-char9-hairside.png", "BI char9 side")],
      [("v66be-char5-neckfront.png", "BE char5 neck/strap"),
       ("v67bi-char5-neckfront.png", "BI char5 neck/strap")],
      [("v66be-lobbygrip-left.png", "BE lobby left grip"),
       ("v67bi-lobbygrip-left.png", "BI lobby left grip")]],
     "v67bi-before-after.png")
grid([[("v67bi-char%d-facefront.png" % c, "BI char%d face" % c)
       for c in range(5, 10)]],
     "v67bi-faces-composite.png")
grid([[("v67bi-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3)],
      [("v67bi-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3, 6)]],
     "v67bi-sneeze-sequence.png")
grid([[("v67bi-char5-full.png", "BI char5"),
       ("v67bi-char9-full.png", "BI char9"),
       ("v67bi-height-lineup.png", "BI height lineup 1-9")]],
     "v67bi-sheet-composite.png")
grid([[("v67bi-char9-crown.png", "BI char9 crown"),
       ("v67bi-char5-jawside.png", "BI char5 jaw side"),
       ("v67bi-char5-hands.png", "BI char5 hands"),
       ("v67bi-char9-feet.png", "BI char9 feet")],
      [("v67bi-char5-joints.png", "BI char5 joints"),
       ("v67bi-char9-chest.png", "BI char9 chest"),
       ("v67bi-char5-rewear.png", "BI char5 rewear"),
       ("v67bi-char8-rewear.png", "BI char8 rewear")]],
     "v67bi-detail-composite.png")
