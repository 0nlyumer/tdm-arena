#!/usr/bin/env python3
"""Child X big compare sheets: REAL (internal ref) / BEFORE / AFTER.
Own procedural models only; real photos never enter game assets."""
from PIL import Image, ImageDraw
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SH = os.path.join(ROOT, "screenshots")
REF = os.path.join(ROOT, "reference/guns-real")
GUNS = [
    ("buzzsaw", "P-249", "m249.jpg"),
    ("bear", "P-47", "akm.png"),
    ("wasp", "P-Uzi", "uzi-micro.jpg"),
    ("pump", "P-1897", "m1897.jpg"),
    ("longshot", "P-AWM", "awm.jpg"),
    ("marksman", "P-98", "kar98.png"),
]
W = 1920

def fit(img, w, h):
    img = img.convert("RGB")
    img.thumbnail((w, h), Image.LANCZOS)
    canvas = Image.new("RGB", (w, h), (238, 238, 238))
    canvas.paste(img, ((w - img.width) // 2, (h - img.height) // 2))
    return canvas

def crop_gun(path):
    """Crop armory shot to gun band (centre), keep full width."""
    img = Image.open(path).convert("RGB")
    return img.crop((0, 300, img.width, 780))

for wid, name, ref in GUNS:
    rows = [
        (f"{name} REAL (internal ref only)",
         fit(Image.open(os.path.join(REF, ref)), W, 620)),
        (f"{name} BEFORE (child Q state)",
         fit(crop_gun(os.path.join(SH, f"v58x-before-armory-{wid}.png")), W, 520)),
        (f"{name} AFTER (child X procedural)",
         fit(crop_gun(os.path.join(SH, f"v58x-after-armory-{wid}.png")), W, 520)),
    ]
    H = sum(r[1].height + 34 for r in rows)
    sheet = Image.new("RGB", (W, H), (238, 238, 238))
    d = ImageDraw.Draw(sheet)
    y = 0
    for label, img in rows:
        d.text((18, y + 9), label, fill=(20, 20, 20))
        sheet.paste(img, (0, y + 34))
        y += img.height + 34
    out = os.path.join(SH, f"v58x-compare-{wid}.png")
    sheet.save(out)
    print(out, sheet.size)

# hand wrap before/after (bear grip + fore)
for kind in ("handgrip", "handfore"):
    imgs = []
    for tag in ("before", "after"):
        img = Image.open(os.path.join(
            SH, f"v58x-{tag}-{kind}-bear.png")).convert("RGB")
        imgs.append(fit(img.crop((560, 240, 1360, 840)), 960, 720))
    sheet = Image.new("RGB", (W, 754), (238, 238, 238))
    d = ImageDraw.Draw(sheet)
    d.text((18, 9), f"P-47 {kind} BEFORE", fill=(20, 20, 20))
    d.text((978, 9), f"P-47 {kind} AFTER (finger wrap)", fill=(20, 20, 20))
    sheet.paste(imgs[0], (0, 34))
    sheet.paste(imgs[1], (960, 34))
    out = os.path.join(SH, f"v58x-compare-{kind}-bear.png")
    sheet.save(out)
    print(out, sheet.size)
