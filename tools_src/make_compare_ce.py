#!/usr/bin/env python3
# CE wide composites: sheet | before | after, full + face har char.
from PIL import Image, ImageDraw
import glob
ROOT = "/home/hatch/workspace/game-tdm"
sheets = sorted(glob.glob(f"{ROOT}/reference/media-generation-char-sheet-*.webp"))

def sheet_crops(path):
    im = Image.open(path).convert("RGB")
    W, H = im.size
    left = im.crop((0, 0, W // 4, H))
    # figure bbox: pixels far from grey bg (corner colour)
    import numpy as np
    a = np.asarray(left).astype(int)
    bg = a[5, 5]
    mask = np.abs(a - bg).sum(2) > 60
    ys, xs = np.where(mask)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    full = left.crop((max(0, x0 - 15), max(0, y0 - 10), x1 + 15, min(H, y1 + 5)))
    fh = int((y1 - y0) * 0.16)
    face = left.crop((max(0, x0 - 10), max(0, y0 - 10), x1 + 10, y0 + fh))
    return full, face

def tile(im, w, h):
    im = im.copy(); im.thumbnail((w, h))
    out = Image.new("RGB", (w, h), (24, 26, 30))
    out.paste(im, ((w - im.width) // 2, (h - im.height) // 2))
    return out

def game(ch, kind, when):
    im = Image.open(f"{ROOT}/screenshots/v73ce-{when}-char{ch}-{kind}.png").convert("RGB")
    W, H = im.size
    if kind == "full":
        return im.crop((W // 2 - 330, 0, W // 2 + 330, H))
    return im.crop((W // 2 - 520, 0, W // 2 + 520, H))

# per char: 3 cols (sheet/before/after) x 2 rows (full/face), 1680x1110
for ch in range(1, 5):
    sfull, sface = sheet_crops(sheets[ch - 1])
    cols = [("SHEET", sfull, sface),
            ("BEFORE", game(ch, "full", "before"), game(ch, "face", "before")),
            ("AFTER CE", game(ch, "full", "after"), game(ch, "face", "after"))]
    W, H = 1680, 1110
    out = Image.new("RGB", (W, H), (15, 15, 18)); d = ImageDraw.Draw(out)
    cw = W // 3
    for i, (lab, full, face) in enumerate(cols):
        d.text((i * cw + 14, 10), f"Char{ch} {lab} full", fill=(255, 230, 160))
        out.paste(tile(full, cw, 640), (i * cw, 34))
        d.text((i * cw + 14, 684), f"Char{ch} {lab} face", fill=(255, 230, 160))
        out.paste(tile(face, cw, 400), (i * cw, 708))
    out.save(f"{ROOT}/screenshots/v73ce-char{ch}-sheet-before-after.png")
    print("wrote char", ch)

# all chars full sheet|before|after rows
W, H = 2240, 1320
out = Image.new("RGB", (W, H), (15, 15, 18)); d = ImageDraw.Draw(out)
for ch in range(1, 5):
    sfull, _ = sheet_crops(sheets[ch - 1])
    y = (ch - 1) * (H // 4)
    for i, (lab, im) in enumerate([("sheet", sfull), ("before", game(ch, "full", "before")),
                                   ("after", game(ch, "full", "after"))]):
        d.text((i * (W // 3) + 12, y + 6), f"Char{ch} {lab}", fill=(255, 230, 160))
        out.paste(tile(im, W // 3, H // 4 - 28), (i * (W // 3), y + 26))
out.save(f"{ROOT}/screenshots/v73ce-chars1-4-sheet-before-after.png")
print("wrote all")
