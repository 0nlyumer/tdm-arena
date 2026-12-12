#!/usr/bin/env python3
"""Child W composites from screenshots/v59w-*.png (+ before shots).
Run: python3 project/tools_src/make_char_gate_w_composites.py"""
from PIL import Image

S = "screenshots/"


def load(name):
    return Image.open(S + name).convert("RGB")


def grid(rows, out, cell_w=640):
    # rows: list of lists of image names; scale each to cell_w wide
    scaled = []
    for row in rows:
        r = []
        for n in row:
            im = load(n)
            r.append(im.resize((cell_w, int(im.height * cell_w / im.width))))
        scaled.append(r)
    W = max(sum(i.width for i in r) for r in scaled)
    H = sum(max(i.height for i in r) for r in scaled)
    canvas = Image.new("RGB", (W, H), (240, 240, 240))
    y = 0
    for r in scaled:
        x = 0
        for im in r:
            canvas.paste(im, (x, y))
            x += im.width
        y += max(i.height for i in r)
    canvas.save(S + out, optimize=True)
    print("wrote", out, canvas.size)


def main():
    grid([["v59w-char5-full.png", "v59w-char5-chest.png",
           "v59w-char5-face.png"],
          ["v59w-char5-feet.png", "v59w-char5-hands.png",
           "v59w-char5-rewear.png"]],
         "v59w-char5-composite.png")
    grid([["v59w-char6-full.png", "v59w-char7-full.png",
           "v59w-char8-full.png", "v59w-char9-full.png"],
          ["v59w-char6-face.png", "v59w-char7-face.png",
           "v59w-char8-face.png", "v59w-char9-face.png"]],
         "v59w-sheet4-composite.png", cell_w=480)
    grid([["v59w-char5-hairline.png", "v59w-char6-hairline.png",
           "v59w-char8-hairline.png", "v59w-char9-hairline.png"],
          ["v59w-char5-side.png", "v59w-char6-side.png",
           "v59w-char8-side.png", "v59w-char9-side.png"]],
         "v59w-hairline-composite.png", cell_w=480)
    grid([["v59w-before-char5-full.png", "v59w-char5-full.png"],
          ["v59w-before-char5-chest.png", "v59w-char5-chest.png"],
          ["v59w-before-char9-face.png", "v59w-char9-face.png"],
          ["v59w-before-char5-feet.png", "v59w-char5-feet.png"]],
         "v59w-before-after.png", cell_w=640)


if __name__ == "__main__":
    main()
