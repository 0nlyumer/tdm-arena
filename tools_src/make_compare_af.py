#!/usr/bin/env python3
"""Child AF compare sheets: BEFORE upar / AFTER neeche, 1920 wide.
Usage: python3 tools_src/make_compare_af.py [name ...]
Names are shot suffixes, e.g. handgrip-viper armory-ridge
skin-viper-crimson. Default set below."""
import os
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = os.path.join(ROOT, "screenshots")
DEFAULT = [
    "handgrip-viper", "handfore-viper", "stand-viper",
    "handgrip-pan", "handgrip-machete", "handgrip-crowbar",
    "handgrip-sickle", "stand-pan",
    "armory-ridge", "armory-crossbow",
    "skin-ridge-crimson", "skin-crossbow-glacier",
    "skin-viper-midnight_gold", "skin-pan-dragon_flame",
]


def sheet(name):
    before = os.path.join(SHOTS, "v60af-before-%s.png" % name)
    after = os.path.join(SHOTS, "v60af-after-%s.png" % name)
    if not (os.path.exists(before) and os.path.exists(after)):
        print("skip (missing)", name)
        return
    imgs = []
    for path, label in ((before, "BEFORE"), (after, "AFTER")):
        im = Image.open(path).convert("RGB")
        im = im.resize((1920, int(1920 * im.height / im.width)))
        d = ImageDraw.Draw(im)
        d.rectangle([0, 0, 300, 54], fill=(12, 12, 14))
        d.text((18, 14), "%s  %s" % (label, name), fill=(255, 220, 120))
        imgs.append(im)
    out = Image.new("RGB", (1920, sum(i.height for i in imgs)))
    y = 0
    for im in imgs:
        out.paste(im, (0, y))
        y += im.height
    dest = os.path.join(SHOTS, "v60af-compare-%s.png" % name)
    out.save(dest)
    print("wrote", dest, out.size)


if __name__ == "__main__":
    for name in (sys.argv[1:] or DEFAULT):
        sheet(name)
