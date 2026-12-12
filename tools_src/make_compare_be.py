#!/usr/bin/env python3
"""Child BE composites from BA (before) + BE (after) screenshots."""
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


grid([[("v65ba-char9-fringe.png", "BA char9 fringe"),
       ("v66be-char9-fringe.png", "BE char9 fringe")],
      [("v65ba-char9-hairside.png", "BA char9 side"),
       ("v66be-char9-hairside.png", "BE char9 side")],
      [("v65ba-char5-neckfront.png", "BA char5 neck/strap"),
       ("v66be-char5-neckfront.png", "BE char5 neck/strap")],
      [("v65ba-lobbygrip-left.png", "BA lobby left grip"),
       ("v66be-lobbygrip-left.png", "BE lobby left grip")]],
     "v66be-before-after.png")
grid([[("v66be-char%d-facefront.png" % c, "BE char%d face" % c)
       for c in range(5, 10)]],
     "v66be-faces-composite.png")
grid([[("v66be-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3)],
      [("v66be-sneeze-%d.png" % i, "sneeze %d" % i) for i in range(3, 6)]],
     "v66be-sneeze-sequence.png")
grid([[("v66be-char5-full.png", "BE char5"),
       ("v66be-char9-full.png", "BE char9"),
       ("v66be-height-lineup.png", "BE height lineup 1-9")]],
     "v66be-sheet-composite.png")
grid([[("v66be-char9-crown.png", "BE char9 crown"),
       ("v66be-char5-jawside.png", "BE char5 jaw side"),
       ("v66be-char5-rewear.png", "BE char5 rewear"),
       ("v66be-char8-rewear.png", "BE char8 rewear")]],
     "v66be-detail-composite.png")
