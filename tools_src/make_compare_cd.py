#!/usr/bin/env python3
# Child CD composites: sheet | before | after per char (full+face),
# aspect preserved, label strip above each cell (head nahi dhakta).
import glob
from PIL import Image, ImageDraw
ROOT = "/home/hatch/workspace/game-tdm"
SHEET_CX = {6: 350, 7: 362, 8: 396, 9: 335}
SHEET = {6: 1, 7: 2, 8: 3, 9: 4}
def sheet_crop(ch, face=False):
    p = glob.glob(f"{ROOT}/reference/media-generation-char-sheet-{SHEET[ch]}-*.webp")[0]
    im = Image.open(p).convert("RGB"); cx = SHEET_CX[ch]
    return im.crop((cx-95, 35, cx+95, 260)) if face else im.crop((cx-165, 35, cx+165, 1045))
def game_crop(ch, tag, view):
    im = Image.open(f"{ROOT}/screenshots/v72cd-{tag}-char{ch}-{view}.png").convert("RGB")
    return im.crop((560, 60, 1040, 640)) if view == "face" else im.crop((590, 0, 1010, 900))
def cell(im, w, h, text):
    im = im.copy(); im.thumbnail((w, h))
    out = Image.new("RGB", (w, h + 30), (235, 235, 235))
    out.paste(im, ((w - im.width)//2, 30 + (h - im.height)//2))
    ImageDraw.Draw(out).text((8, 8), text, fill=(20, 20, 20))
    return out
for ch in (6, 7, 8, 9):
    out = Image.new("RGB", (1680, 1110), "white")
    for i, (src, txt) in enumerate([(sheet_crop(ch), f"CHAR{ch} SHEET"),
            (game_crop(ch, "before", "front"), f"CHAR{ch} BEFORE"),
            (game_crop(ch, "after", "front"), f"CHAR{ch} AFTER CD")]):
        out.paste(cell(src, 560, 660, txt), (i*560, 0))
    for i, (src, txt) in enumerate([(sheet_crop(ch, True), f"CHAR{ch} SHEET FACE"),
            (game_crop(ch, "before", "face"), f"CHAR{ch} BEFORE FACE"),
            (game_crop(ch, "after", "face"), f"CHAR{ch} AFTER FACE")]):
        out.paste(cell(src, 560, 390, txt), (i*560, 690))
    out.save(f"{ROOT}/screenshots/v72cd-char{ch}-sheet-before-after.png"); print("wrote", ch)
out = Image.new("RGB", (2240, 1320), "white")
for i, ch in enumerate((6, 7, 8, 9)):
    out.paste(cell(sheet_crop(ch), 560, 410, f"CHAR{ch} SHEET"), (i*560, 0))
    out.paste(cell(game_crop(ch, "before", "front"), 560, 410, f"CHAR{ch} BEFORE"), (i*560, 440))
    out.paste(cell(game_crop(ch, "after", "front"), 560, 410, f"CHAR{ch} AFTER CD"), (i*560, 880))
out.save(f"{ROOT}/screenshots/v72cd-chars6-9-sheet-before-after.png"); print("wrote wide")
