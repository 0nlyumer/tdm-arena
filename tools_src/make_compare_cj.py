#!/usr/bin/env python3
# CJ wide composites: reference | before | after (slim/blurry nahi)
from PIL import Image, ImageDraw, ImageFont
import os
ROOT = "/home/hatch/workspace/game-tdm"
S = f"{ROOT}/screenshots"

def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",):
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def panel(path, w, h, crop=None):
    im = Image.open(path).convert("RGB")
    if crop:
        im = im.crop(crop)
    elif im.width > im.height * 1.2 and "full" not in path and "lineup" not in path and "side" not in path and "rewear" not in path:
        c = im.width // 2; half = im.height // 2
        im = im.crop((c - half, 0, c + half, im.height))
    im.thumbnail((w, h))
    out = Image.new("RGB", (w, h), (24, 24, 28))
    out.paste(im, ((w - im.width) // 2, (h - im.height) // 2))
    return out

def strip(tiles, out_name, tw=560, th=620):
    W, H = tw * len(tiles), th + 44
    img = Image.new("RGB", (W, H), (18, 18, 22))
    d = ImageDraw.Draw(img)
    for i, (label, path, crop) in enumerate(tiles):
        img.paste(panel(path, tw, th, crop), (i * tw, 44))
        d.text((i * tw + 14, 10), label, fill=(240, 220, 170), font=font(26))
    img.save(f"{S}/{out_name}")
    print(out_name, img.size)

ref = f"{ROOT}/reference/free-characters-young2/vitruvian-full1.jpg"
# reference face crop (upper centre)
rim = Image.open(ref); rw, rh = rim.size
face_crop = (int(rw*0.24), int(rh*0.02), int(rw*0.76), int(rh*0.30))
full_crop = (int(rw*0.08), 0, int(rw*0.92), rh)

strip([("REFERENCE face/hair", ref, face_crop),
       ("BEFORE char5 face", f"{S}/v75cj-before-char5-face.png", None),
       ("AFTER char5 face (CJ)", f"{S}/v75cj-after-char5-face.png", None),
       ("AFTER char5 side", f"{S}/v75cj-after-char5-side.png", None)],
      "v75cj-char5-ref-before-after.png")
strip([("REFERENCE full", ref, full_crop),
       ("BEFORE char5 full", f"{S}/v75cj-before-char5-full.png", None),
       ("AFTER char5 full (CJ)", f"{S}/v75cj-after-char5-full.png", None),
       ("AFTER chest/straps", f"{S}/v75cj-after-char5-chest.png", None)],
      "v75cj-char5-full-ref-before-after.png")
strip([("BEFORE char7 face", f"{S}/v75cj-before-char7-face.png", None),
       ("AFTER char7 face (CJ)", f"{S}/v75cj-after-char7-face.png", None),
       ("BEFORE char8 chest", f"{S}/v75cj-before-char8-chest.png", None),
       ("AFTER char8 chest (CJ)", f"{S}/v75cj-after-char8-chest.png", None)],
      "v75cj-char78-before-after.png")
strip([("BEFORE char9 chest", f"{S}/v75cj-before-char9-chest.png", None),
       ("AFTER char9 chest (CJ)", f"{S}/v75cj-after-char9-chest.png", None),
       ("AFTER char5 rewear", f"{S}/v75cj-after-char5-rewear.png", None),
       ("AFTER height lineup", f"{S}/v75cj-after-height-lineup.png", None)],
      "v75cj-char9-rewear-height.png")
print("CJ COMPOSITES DONE")
