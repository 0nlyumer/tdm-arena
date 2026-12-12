#!/usr/bin/env python3
"""Child AA composites from screenshots/v60aa-*.png (+ v60aa-before-*).
Run: python3 project/tools_src/make_char_gate_aa_composites.py"""
from PIL import Image

S = "screenshots/"


def load(name):
    return Image.open(S + name).convert("RGB")


def grid(rows, out, cell_w=640):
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
    grid([["v60aa-char5-full.png", "v60aa-char5-chest.png",
           "v60aa-char5-face.png"],
          ["v60aa-char5-arm.png", "v60aa-char5-hands.png",
           "v60aa-char5-feet.png"],
          ["v60aa-char5-back.png", "v60aa-char5-rewear.png",
           "v60aa-char5-side.png"]],
         "v60aa-char5-composite.png")
    grid([["v60aa-char6-full.png", "v60aa-char7-full.png",
           "v60aa-char8-full.png", "v60aa-char9-full.png"],
          ["v60aa-char6-face.png", "v60aa-char7-face.png",
           "v60aa-char8-face.png", "v60aa-char9-face.png"],
          ["v60aa-char6-chest.png", "v60aa-char7-chest.png",
           "v60aa-char8-chest.png", "v60aa-char9-chest.png"]],
         "v60aa-sheet4-composite.png", cell_w=480)
    grid([["v60aa-char5-hairline.png", "v60aa-char6-hairline.png",
           "v60aa-char8-hairline.png", "v60aa-char9-hairline.png"],
          ["v60aa-char5-side.png", "v60aa-char6-side.png",
           "v60aa-char8-side.png", "v60aa-char9-side.png"],
          ["v60aa-char6-hands.png", "v60aa-char7-hands.png",
           "v60aa-char8-hands.png", "v60aa-char9-hands.png"]],
         "v60aa-hairline-composite.png", cell_w=480)
    grid([["v60aa-before-char5-full.png", "v60aa-char5-full.png"],
          ["v60aa-before-char5-chest.png", "v60aa-char5-chest.png"],
          ["v60aa-before-char5-face.png", "v60aa-char5-face.png"],
          ["v60aa-before-char9-face.png", "v60aa-char9-face.png"],
          ["v60aa-before-char9-full.png", "v60aa-char9-full.png"]],
         "v60aa-before-after.png", cell_w=640)


if __name__ == "__main__":
    main()
