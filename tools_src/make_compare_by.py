# Child BY composites: reference vs before vs after (wide/clear)
import os
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.expanduser("~/workspace/game-tdm")
S = f"{ROOT}/screenshots"

def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def panel(img, w, h):
    img = img.convert("RGB")
    img.thumbnail((w, h))
    out = Image.new("RGB", (w, h), (28, 30, 34))
    out.paste(img, ((w - img.width) // 2, (h - img.height) // 2))
    return out

def strip(items, pw, ph, out_name):
    W = pw * len(items); H = ph + 44
    canvas = Image.new("RGB", (W, H), (18, 19, 22))
    d = ImageDraw.Draw(canvas)
    for i, (label, img) in enumerate(items):
        canvas.paste(panel(img, pw, ph), (i * pw, 44))
        d.text((i * pw + 12, 12), label, fill=(245, 222, 170), font=font(24))
    canvas.save(f"{S}/{out_name}")
    print(out_name, canvas.size)

ref = Image.open(f"{ROOT}/reference/free-characters-young2/vitruvian-full1.jpg")
ref_face = ref.crop((int(ref.width * 0.40), int(ref.height * 0.145),
                     int(ref.width * 0.72), int(ref.height * 0.335)))
def shot(n):
    im = Image.open(f"{S}/{n}")
    return im.crop((int(im.width*0.27), 0, int(im.width*0.73), im.height))

strip([("REFERENCE full", ref),
       ("BEFORE full (BQ halat)", shot("v70by-before-char5-full.png")),
       ("AFTER full (BY rebuild)", shot("v70by-after-char5-full.png")),
       ("REFERENCE face/hair", ref_face),
       ("BEFORE face", shot("v70by-before-char5-facefront.png")),
       ("AFTER face (BY)", shot("v70by-after-char5-facefront.png"))],
      560, 860, "v70by-char5-ref-vs-before-after.png")

strip([(f"Char{c} fresh full", shot(f"v70by-after-char{c}-full.png"))
       for c in (1, 2, 3, 4, 5)] +
      [(f"Char{c} face", shot(f"v70by-after-char{c}-facefront.png"))
       for c in (1, 2, 3, 4)],
      420, 640, "v70by-chars1-5-fresh.png")

strip([("BEFORE chest", shot("v70by-before-char5-chest.png")),
       ("AFTER chest/straps", shot("v70by-after-char5-chest.png")),
       ("BEFORE jawside collar", shot("v70by-before-char5-jawside.png")),
       ("AFTER jawside aik shell", shot("v70by-after-char5-jawside.png")),
       ("AFTER side", shot("v70by-after-char5-side.png")),
       ("AFTER back", shot("v70by-after-char5-back.png")),
       ("AFTER rewear", shot("v70by-after-char5-rewear.png")),
       ("AFTER lobby grip", shot("v70by-lobbygrip-full.png"))],
      520, 700, "v70by-char5-detail.png")
