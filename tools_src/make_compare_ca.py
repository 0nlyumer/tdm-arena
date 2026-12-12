# Child CA wide before/after composites (v71ca).
# Run: python3 tools_src/make_compare_ca.py
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.expanduser("~/workspace/game-tdm")
SH = f"{ROOT}/screenshots"


def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()


def tile(path, w, h, label):
    img = Image.open(path).convert("RGB")
    # centre crop to aspect then resize
    tw, th = img.size
    scale = max(w / tw, h / th)
    img = img.resize((int(tw * scale), int(th * scale)))
    x = (img.size[0] - w) // 2
    y = (img.size[1] - h) // 2
    img = img.crop((x, y, x + w, y + h))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, w, 34], fill=(18, 18, 22))
    d.text((10, 7), label, fill=(255, 255, 255), font=font(20))
    return img


def composite(name, rows):
    # rows: list of list of (file, label)
    W, H = 560, 420
    cols = max(len(r) for r in rows)
    out = Image.new("RGB", (cols * W, len(rows) * H), (18, 18, 22))
    for ri, row in enumerate(rows):
        for ci, (f, label) in enumerate(row):
            out.paste(tile(f"{SH}/{f}", W, H, label), (ci * W, ri * H))
    out.save(f"{SH}/{name}")
    print(name, out.size)


composite("v71ca-hands-before-after.png", [
    [("v71ca-before-char1-handL.png", "BEFORE char1 handL (tube)"),
     ("v71ca-after-char1-handL.png", "AFTER char1 handL (mesh)"),
     ("v71ca-before-char5-handL.png", "BEFORE char5 glove disc"),
     ("v71ca-after-char5-handL.png", "AFTER char5 glove shell")],
    [("v71ca-before-char9-handL.png", "BEFORE char9 glove disc"),
     ("v71ca-after-char9-handL.png", "AFTER char9 glove pad"),
     ("v71ca-before-char4-handL.png", "BEFORE char4 handL"),
     ("v71ca-after-char4-handL.png", "AFTER char4 handL")],
])
composite("v71ca-outfit-before-after.png", [
    [("v71ca-before-char5-full.png", "BEFORE char5 full"),
     ("v71ca-after-char5-full.png", "AFTER char5 full"),
     ("v71ca-before-char5-outfit3q.png", "BEFORE outfit 3/4"),
     ("v71ca-after-char5-outfit3q.png", "AFTER outfit 3/4")],
    [("v71ca-before-char5-chest.png", "BEFORE chest/straps"),
     ("v71ca-after-char5-chest.png", "AFTER chest/straps"),
     ("v71ca-before-char5-legs.png", "BEFORE pants/boots"),
     ("v71ca-after-char5-legs.png", "AFTER pants/boots")],
])
composite("v71ca-lobby-before-after.png", [
    [("v71ca-before-lobby-full.png", "BEFORE lobby full"),
     ("v71ca-after-lobby-full.png", "AFTER lobby full"),
     ("v71ca-before-lobby-left.png", "BEFORE left grip thumb 42mm"),
     ("v71ca-after-lobby-left.png", "AFTER left grip opposition")],
    [("v71ca-before-lobby-right.png", "BEFORE right grip"),
     ("v71ca-after-lobby-right.png", "AFTER right grip"),
     ("v71ca-before-lobby-lefttop.png", "BEFORE left top"),
     ("v71ca-after-lobby-lefttop.png", "AFTER left top")],
])
