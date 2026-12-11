"""v3.2.0 child A textures (original painting + CC0 MakeHuman skin source).

- mh_skin1..4.jpg 1024 face-weighted: CC0 diffuse graded less orange than
  v2.8 512, pore/blemish noise, per-char painted detail placed by head
  vert pos+UV scatter (head_uv_v32.json): stubble 1/4, bare-cheek tone 2,
  makeup blush/lips/lid-shadow 3, lip/nostril definition all.
- outfit textures repainted at sheet scale: tee drape folds, denim twill +
  orange stitching, hoodie fleece, bomber quilt small diamonds, check
  smaller squares, khaki/cargo weave+stitch, boot leather grain+stitch.
- hair card alpha contrast (strand gaps, less solid helmet), char3/4 darker,
  char2 curl arcs; eye iris smaller/darker (less bulging read).
"""
import os, json, math, random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.expanduser("~/workspace/game-tdm")
OUT = ROOT + "/project/assets/textures"
random.seed(32)

# ------------------------------------------------------------- skin 1024
src = Image.open(ROOT + "/tools/head_proto/mh_assets/young_lightskinned_male_diffuse3.png").convert("RGB")
head_uv = json.load(open(ROOT + "/tools/character_v24/head_uv_v32.json"))
GRADE = {1: ((0.95, 0.87, 0.81), 1.05), 2: ((0.90, 0.82, 0.76), 1.06),
         3: ((0.99, 0.90, 0.85), 1.10), 4: ((0.97, 0.89, 0.83), 1.04)}


def grade(im, mul, sat):
    r, g, b = im.split()
    im = Image.merge("RGB", (r.point(lambda v: min(255, int(v * mul[0]))),
                             g.point(lambda v: min(255, int(v * mul[1]))),
                             b.point(lambda v: min(255, int(v * mul[2])))))
    return ImageEnhance.Color(im).enhance(sat)


for char in (1, 2, 3, 4):
    mul, sat = GRADE[char]
    im = grade(src.resize((1024, 1024), Image.LANCZOS), mul, sat)
    if char == 3:
        im = Image.blend(im, im.filter(ImageFilter.GaussianBlur(1.6)), 0.30)
    ov = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)

    def splat(u, v, rad, col):
        x, y = u * 1024, (1 - v) * 1024
        d.ellipse([x - rad, y - rad, x + rad, y + rad], fill=col)

    for (x, y, z, u, v) in head_uv[str(char)]:
        if z < 0:
            continue
        # pore detail on the face front
        if z > 5 and 186 < y < 200 and random.random() < 0.30:
            splat(u, v, 1.1, (120, 85, 70, 26))
        # lips definition
        if abs(x) < 3.1 and 187.6 < y < 189.0 and z > 8:
            a = 80 if char == 3 else 44
            splat(u, v, 3.2, (168, 92, 88, a))
        # nostril shadow
        if 0.6 < abs(x) < 1.9 and 189.8 < y < 190.8 and z > 10:
            splat(u, v, 2.0, (90, 60, 50, 70))
        # stubble jaw (char1 light, char4 lighter)
        if char in (1, 4) and 184.3 < y < 189.6 and z > 1.5 and (abs(x) > 2.2 or y < 186.2):
            if random.random() < (0.75 if char == 1 else 0.45):
                splat(u, v, 1.0, (48, 38, 32, 58 if char == 1 else 42))
        # char2 bare cheek tone above beard line
        if char == 2 and 190.5 < y < 193.5 and abs(x) > 4 and z > 4:
            splat(u, v, 3.0, (150, 105, 85, 30))
        # char3 makeup: blush, lid shadow
        if char == 3 and 4.2 < abs(x) < 7.6 and 190.6 < y < 193.0 and z > 6:
            splat(u, v, 4.2, (205, 130, 120, 34))
        if char == 3 and 2.2 < abs(x) < 5.2 and 196.2 < y < 197.4 and z > 8:
            splat(u, v, 2.6, (130, 95, 85, 52))
    # a few blemishes / moles (face front verts)
    front = [p for p in head_uv[str(char)] if p[2] > 7 and 188 < p[1] < 198]
    for p in random.sample(front, 7):
        splat(p[3], p[4], 1.6, (110, 72, 58, 90))
    im = Image.alpha_composite(im.convert("RGBA"), ov.filter(ImageFilter.GaussianBlur(0.7))).convert("RGB")
    im = im.filter(ImageFilter.UnsharpMask(radius=2, percent=55, threshold=2))
    path = os.path.join(OUT, "mh_skin%d.jpg" % char)
    im.save(path, quality=88)
    print(path, os.path.getsize(path))

# ------------------------------------------------------------- eye
eye = Image.new("RGB", (256, 128), (214, 208, 200))
ed = ImageDraw.Draw(eye)
for x in range(256):
    dd = abs(x - 128) / 128.0
    ed.line([(x, 0), (x, 128)], fill=(int(214 - 60 * dd), int(208 - 58 * dd), int(200 - 52 * dd)))
ed.ellipse([128 - 14, 64 - 14, 128 + 14, 64 + 14], fill=(82, 52, 30))
ed.ellipse([128 - 11, 64 - 11, 128 + 11, 64 + 11], fill=(54, 34, 18))
ed.ellipse([128 - 5, 64 - 5, 128 + 5, 64 + 5], fill=(8, 7, 7))
ed.ellipse([128 + 3, 64 - 9, 128 + 7, 64 - 5], fill=(245, 245, 245))
eye.save(os.path.join(OUT, "mh_eye.jpg"), quality=90)
print("mh_eye.jpg done")

# ------------------------------------------------------------- hair cards
for char in (1, 2, 3, 4):
    p = os.path.join(OUT, "mh_hair%d.png" % char)
    im = Image.open(p).convert("RGBA")
    r, g, b, a = im.split()
    # alpha gamma: strand gaps open up, less solid helmet read
    a = a.point(lambda v: int(255 * (v / 255.0) ** 1.18))
    if char in (3, 4):  # sheet hair darker than v2.9 pale read
        f = 0.72 if char == 3 else 0.78
        r = r.point(lambda v: int(v * f)); g = g.point(lambda v: int(v * f * 0.94)); b = b.point(lambda v: int(v * f * 0.88))
    im = Image.merge("RGBA", (r, g, b, a))
    if char == 2:  # curl arcs painted into the card diffuse
        d = ImageDraw.Draw(im)
        for _ in range(900):
            x, y = random.randrange(512), random.randrange(512)
            rad = random.randrange(5, 13)
            col = (18, 14, 12, 90) if random.random() < 0.6 else (92, 74, 60, 70)
            d.arc([x - rad, y - rad, x + rad, y + rad], random.randrange(360),
                  random.randrange(360), fill=col, width=2)
    im.save(p)
    print(p, os.path.getsize(p))

# ------------------------------------------------------------- outfits
S = 512


def noise_over(im, amp, seed=1):
    random.seed(seed)
    px = im.load()
    for y in range(S):
        for x in range(S):
            n = random.randint(-amp, amp)
            r, g, b = px[x, y]
            px[x, y] = (max(0, min(255, r + n)), max(0, min(255, g + n)), max(0, min(255, b + n)))
    return im


def save(im, name):
    path = os.path.join(OUT, name)
    im.save(path, quality=88)
    print(path, os.path.getsize(path))


# tee white: drape fold shading + hem stitch
im = Image.new("RGB", (S, S), (226, 225, 220)); d = ImageDraw.Draw(im)
for x in range(S):
    f = int(13 * math.sin(x * 0.055) + 7 * math.sin(x * 0.021 + 2))
    d.line([(x, 0), (x, S)], fill=(226 + f, 225 + f, 220 + f))
for yy in (40, 472):
    for x in range(0, S, 14):
        d.line([(x, yy), (x + 8, yy)], fill=(196, 194, 188), width=2)
save(noise_over(im, 4, 11), "char_tee_white.jpg")

# tee black
im = Image.new("RGB", (S, S), (26, 26, 28)); d = ImageDraw.Draw(im)
for x in range(S):
    f = int(8 * math.sin(x * 0.05))
    d.line([(x, 0), (x, S)], fill=(26 + f, 26 + f, 28 + f))
save(noise_over(im, 4, 12), "char_tee_black.jpg")

# denim: twill diagonal, fade, orange double stitch seams
im = Image.new("RGB", (S, S), (66, 84, 112)); d = ImageDraw.Draw(im)
for i in range(-S, S, 4):
    d.line([(i, 0), (i + S // 3, S)], fill=(76, 94, 124), width=1)
for x in range(S):
    f = int(16 * math.exp(-((x - 128) / 70) ** 2) + 16 * math.exp(-((x - 384) / 70) ** 2))
    d.line([(x, 0), (x, S)], fill=(66 + f, 84 + f, 112 + f))
for sx in (24, 38, 274, 288):
    for y in range(0, S, 16):
        d.line([(sx, y), (sx, y + 9)], fill=(196, 128, 62), width=3)
save(noise_over(im, 5, 13), "char_denim.jpg")

# hoodie fleece charcoal + rib lines
im = Image.new("RGB", (S, S), (34, 34, 37)); d = ImageDraw.Draw(im)
for x in range(0, S, 6):
    d.line([(x, 0), (x, S)], fill=(40, 40, 44), width=2)
save(noise_over(im, 6, 14), "char_hoodie.jpg")

# bomber quilt: small diamonds, puff shading, dashed stitch
im = Image.new("RGB", (S, S), (86, 94, 70)); d = ImageDraw.Draw(im)
cell = 64
for cy in range(-1, S // cell + 1):
    for cx in range(-1, S // cell + 1):
        x0, y0 = cx * cell, cy * cell
        pts = [(x0 + cell // 2, y0), (x0 + cell, y0 + cell // 2),
               (x0 + cell // 2, y0 + cell), (x0, y0 + cell // 2)]
        d.polygon(pts, fill=(92, 100, 75))
        inner = [(x0 + cell // 2, y0 + 9), (x0 + cell - 9, y0 + cell // 2),
                 (x0 + cell // 2, y0 + cell - 9), (x0 + 9, y0 + cell // 2)]
        d.polygon(inner, fill=(100, 108, 82))
        d.line(pts + [pts[0]], fill=(58, 64, 47), width=3)
save(noise_over(im, 4, 15), "char_quilt.jpg")

# check shirt: sheet-scale squares (was 4 across, now 8)
im = Image.new("RGB", (S, S), (240, 240, 240)); d = ImageDraw.Draw(im)
cell = 64
for cy in range(S // cell):
    for cx in range(S // cell):
        if (cx + cy) % 2 == 0:
            d.rectangle([cx * cell, cy * cell, cx * cell + cell, cy * cell + cell], fill=(28, 28, 30))
        else:
            d.rectangle([cx * cell, cy * cell, cx * cell + cell // 2, cy * cell + cell], fill=(150, 150, 152))
            d.rectangle([cx * cell, cy * cell, cx * cell + cell, cy * cell + cell // 2], fill=(170, 170, 172))
save(noise_over(im, 3, 16), "char_check.jpg")


def weave(name, base, stitch, seed):
    im = Image.new("RGB", (S, S), base); d = ImageDraw.Draw(im)
    for i in range(0, S, 3):
        d.line([(i, 0), (i, S)], fill=tuple(min(255, c + 7) for c in base), width=1)
        d.line([(0, i), (S, i)], fill=tuple(max(0, c - 6) for c in base), width=1)
    for sx in (30, 286):
        for y in range(0, S, 16):
            d.line([(sx, y), (sx, y + 9)], fill=stitch, width=3)
    save(noise_over(im, 5, seed), name)


weave("char_khaki.jpg", (168, 152, 118), (120, 104, 74), 17)
weave("char_cargo_olive.jpg", (92, 98, 76), (62, 68, 50), 18)
weave("char_navy.jpg", (42, 52, 88), (28, 36, 62), 19)

# boot leather: grain blotches + stitch rows
im = Image.new("RGB", (S, S), (104, 70, 46)); d = ImageDraw.Draw(im)
random.seed(20)
for _ in range(2600):
    x, y, r = random.randrange(S), random.randrange(S), random.randrange(2, 9)
    c = random.choice([(92, 60, 38), (118, 82, 54), (84, 54, 34)])
    d.ellipse([x - r, y - r, x + r, y + r], fill=c)
for yy in (60, 452):
    for x in range(0, S, 16):
        d.line([(x, yy), (x + 9, yy)], fill=(196, 158, 104), width=3)
save(noise_over(im.filter(ImageFilter.GaussianBlur(0.6)), 4, 21), "char_leather_brown.jpg")
print("TEXTURES V32 DONE")
