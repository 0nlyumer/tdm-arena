# Original procedural camouflage + fabric textures for TDM Arena (no downloads).
import random, os
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures")
os.makedirs(OUT, exist_ok=True)
S = 512

def camo(name, palette, seed):
    rng = random.Random(seed)
    img = Image.new("RGB", (S, S), palette[0])
    d = ImageDraw.Draw(img, "RGBA")
    # layered organic blotches, drawn wrapped for tiling
    for layer, col in enumerate(palette[1:]):
        n = [90, 70, 46][min(layer, 2)]
        rmin, rmax = [(26, 74), (16, 46), (8, 26)][min(layer, 2)]
        for _ in range(n):
            cx, cy = rng.uniform(0, S), rng.uniform(0, S)
            r = rng.uniform(rmin, rmax)
            pts = []
            for k in range(9):
                a = k / 9 * 6.283
                rr = r * rng.uniform(0.45, 1.15)
                pts.append((cx + rr * __import__("math").cos(a), cy + rr * __import__("math").sin(a) * 0.62))
            for ox in (-S, 0, S):
                for oy in (-S, 0, S):
                    d.polygon([(x + ox, y + oy) for x, y in pts], fill=col + (235,))
    img = img.filter(ImageFilter.GaussianBlur(1.1))
    # fabric weave + grain
    px = img.load()
    for y in range(S):
        for x in range(S):
            r, g, b = px[x, y]
            weave = 7 if (x + y) % 2 == 0 else -7
            grain = rng.randint(-9, 9)
            px[x, y] = tuple(max(0, min(255, v + weave + grain)) for v in (r, g, b))
    img.save(os.path.join(OUT, name), quality=92)
    print(name)

camo("camo_woodland.jpg", [(86, 92, 62), (58, 66, 44), (112, 104, 72), (38, 42, 32), (74, 62, 44)], 11)
camo("camo_desert.jpg", [(168, 150, 112), (140, 120, 86), (188, 172, 134), (104, 88, 62), (156, 132, 96)], 23)
camo("camo_dark.jpg", [(52, 56, 54), (36, 40, 40), (70, 72, 66), (24, 26, 26), (58, 54, 46)], 37)
# skin-ish subtle texture
rng = random.Random(5)
img = Image.new("RGB", (256, 256), (172, 124, 96))
px = img.load()
for y in range(256):
    for x in range(256):
        n = rng.randint(-7, 7)
        px[x, y] = (172 + n, 124 + n, 96 + n)
img.filter(ImageFilter.GaussianBlur(0.6)).save(os.path.join(OUT, "skin.jpg"), quality=92)
print("skin.jpg")
