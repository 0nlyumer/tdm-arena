#!/usr/bin/env python3
"""Child AB compare sheets: BEFORE / AFTER armory profile, 1920 wide.
Own procedural models only."""
from PIL import Image, ImageDraw
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SH = os.path.join(ROOT, "screenshots")
GUNS = [("viper", "P-416"), ("falcon", "P-SCAR"), ("hornet", "P-UMP"),
        ("twin", "P-686"), ("pistol", "P-92"), ("pan", "P-Pan"),
        ("machete", "P-Machete"), ("crowbar", "P-Crowbar"),
        ("sickle", "P-Sickle")]
W = 1920


def fit(img, w, h):
    img = img.convert("RGB")
    img.thumbnail((w, h), Image.LANCZOS)
    canvas = Image.new("RGB", (w, h), (238, 238, 238))
    canvas.paste(img, ((w - img.width) // 2, (h - img.height) // 2))
    return canvas


def crop_gun(path, wid=""):
    img = Image.open(path).convert("RGB")
    if wid in ("pistol", "sickle"):  # tall profile, crop band cuts it
        return img.crop((0, 90, img.width, 990))
    return img.crop((0, 260, img.width, 820))


for wid, name in GUNS:
    rows = [
        (f"{name} BEFORE", fit(crop_gun(os.path.join(
            SH, f"v59ab-before-armory-{wid}.png"), wid), W, 520)),
        (f"{name} AFTER (child AB procedural)", fit(crop_gun(os.path.join(
            SH, f"v59ab-after-armory-{wid}.png"), wid), W, 520)),
    ]
    H = sum(r[1].height + 34 for r in rows)
    sheet = Image.new("RGB", (W, H), (238, 238, 238))
    d = ImageDraw.Draw(sheet)
    y = 0
    for label, img in rows:
        d.text((18, y + 9), label, fill=(20, 20, 20))
        sheet.paste(img, (0, y + 34))
        y += img.height + 34
    out = os.path.join(SH, f"v59ab-compare-{wid}.png")
    sheet.save(out)
    print(out, sheet.size)

# finger proof: grip + fore after (correct camera), viper + longshot
for wid, name in [("viper", "P-416"), ("longshot", "P-AWM")]:
    imgs = []
    for kind in ("handgrip", "handfore"):
        img = Image.open(os.path.join(
            SH, f"v59ab-after-{kind}-{wid}.png")).convert("RGB")
        imgs.append(fit(img, 960, 720))
    sheet = Image.new("RGB", (W, 754), (238, 238, 238))
    d = ImageDraw.Draw(sheet)
    d.text((18, 9), f"{name} grip hand AFTER", fill=(20, 20, 20))
    d.text((978, 9), f"{name} fore hand AFTER", fill=(20, 20, 20))
    sheet.paste(imgs[0], (0, 34))
    sheet.paste(imgs[1], (960, 34))
    out = os.path.join(SH, f"v59ab-compare-hands-{wid}.png")
    sheet.save(out)
    print(out, sheet.size)
