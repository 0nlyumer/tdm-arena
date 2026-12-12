#!/usr/bin/env python3
"""v5.7 lobby-bg options: procedural detail textures + neutralised 2K
albedos derived from the CC0 Poly Haven sets in assets/pbr2k.
Outputs into assets/pbr2k/. Deterministic (seeded)."""
import os, random
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

ROOT = os.path.join(os.path.dirname(__file__), "..", "assets", "pbr2k")
random.seed(57)

def neutral(src, dst, warm=(1.04, 1.0, 0.94), lift=1.12, keep=0.18):
    """Desaturate a hue-carrying albedo to warm-neutral, keep some hue."""
    im = Image.open(os.path.join(ROOT, src)).convert("RGB")
    g = im.convert("L")
    out = Image.blend(Image.merge("RGB", (g, g, g)), im, keep)
    r, gg, b = out.split()
    r = r.point(lambda v: min(255, int(v * lift * warm[0])))
    gg = gg.point(lambda v: min(255, int(v * lift * warm[1])))
    b = b.point(lambda v: min(255, int(v * lift * warm[2])))
    Image.merge("RGB", (r, gg, b)).save(os.path.join(ROOT, dst), quality=92)
    print(dst)

neutral("corrugated_albedo.jpg", "container_neutral_albedo.jpg", keep=0.12)
neutral("asphalt_albedo.jpg", "asphalt_neutral_albedo.jpg", keep=0.35, lift=1.05)
neutral("metal_roof_albedo.jpg", "roof_neutral_albedo.jpg", keep=0.30)

# ---- building facade: weathered concrete + window grid (albedo+emission)
W = H = 1024
fac = Image.new("RGB", (W, H), (96, 94, 90))
d = ImageDraw.Draw(fac, "RGBA")
for _ in range(26000):  # concrete grain / stains
    x, y = random.randrange(W), random.randrange(H)
    v = random.randint(-26, 22)
    d.point((x, y), fill=(96 + v, 94 + v, 90 + v, 255))
for _ in range(90):  # vertical grime streaks
    x = random.randrange(W); y0 = random.randrange(H // 2)
    ln = random.randint(60, 420)
    d.line([(x, y0), (x + random.randint(-4, 4), y0 + ln)],
           fill=(52, 50, 46, random.randint(28, 80)), width=random.randint(2, 9))
emi = Image.new("RGB", (W, H), (0, 0, 0))
de = ImageDraw.Draw(emi)
cols, rows = 8, 10
cw, ch = W // cols, H // rows
for r in range(rows):
    for c in range(cols):
        x0, y0 = c * cw + 22, r * ch + 18
        x1, y1 = (c + 1) * cw - 22, (r + 1) * ch - 22
        lit = random.random()
        if lit < 0.34:      # warm lit window
            col = (random.randint(196, 240), random.randint(140, 175), random.randint(70, 105))
            d.rectangle([x0, y0, x1, y1], fill=col)
            de.rectangle([x0, y0, x1, y1], fill=col)
            if random.random() < 0.5:  # blind / curtain half
                d.rectangle([x0, y0, x1, (y0 + y1) // 2], fill=(120, 92, 60))
                de.rectangle([x0, y0, x1, (y0 + y1) // 2], fill=(60, 42, 22))
        elif lit < 0.44:    # cool lit
            col = (150, 175, 195)
            d.rectangle([x0, y0, x1, y1], fill=col)
            de.rectangle([x0, y0, x1, y1], fill=(70, 92, 110))
        else:               # dark glass, slight sky reflection gradient
            for yy in range(y0, y1):
                t = (yy - y0) / max(1, y1 - y0)
                d.line([(x0, yy), (x1, yy)],
                       fill=(int(38 + 30 * (1 - t)), int(48 + 34 * (1 - t)), int(60 + 40 * (1 - t))))
        d.line([(x0 + x1) // 2, y0, (x0 + x1) // 2, y1], fill=(30, 30, 30), width=3)  # mullion
        d.rectangle([x0, y0, x1, y1], outline=(34, 33, 31), width=4)
        d.line([(x0 - 4, y1 + 3), (x1 + 4, y1 + 3)], fill=(60, 58, 54), width=4)  # sill
fac = fac.filter(ImageFilter.GaussianBlur(0.6))
fac.save(os.path.join(ROOT, "facade_albedo.jpg"), quality=92)
emi.save(os.path.join(ROOT, "facade_emission.jpg"), quality=92)
print("facade_albedo.jpg facade_emission.jpg")

# ---- warehouse roller door
W2, H2 = 1024, 1024
door = Image.new("RGB", (W2, H2), (104, 108, 110))
d = ImageDraw.Draw(door, "RGBA")
slat = 64
for y in range(0, H2, slat):
    for yy in range(y, min(y + slat, H2)):
        t = (yy - y) / slat
        v = int(118 - 44 * t)
        d.line([(0, yy), (W2, yy)], fill=(v, v + 3, v + 6))
    d.line([(0, y), (W2, y)], fill=(40, 42, 44), width=3)
for _ in range(160):  # rust weep + scuffs
    x = random.randrange(W2); y0 = random.randrange(H2)
    d.line([(x, y0), (x + random.randint(-3, 3), y0 + random.randint(30, 260))],
           fill=(112, 70, 40, random.randint(30, 95)), width=random.randint(2, 7))
for _ in range(60):
    x, y = random.randrange(W2), random.randrange(H2)
    d.line([(x, y), (x + random.randint(-90, 90), y + random.randint(-14, 14))],
           fill=(150, 152, 150, 70), width=2)
d.rectangle([0, H2 - 46, W2, H2], fill=(58, 56, 52))  # bottom bar
door.save(os.path.join(ROOT, "roller_door_albedo.jpg"), quality=92)
print("roller_door_albedo.jpg")

# ---- worn painted stripe (alpha) for yard/roof markings
S = 512
stripe = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(stripe)
d.rectangle([0, 0, S, S], fill=(214, 200, 170, 235))
for _ in range(9000):  # wear holes
    x, y = random.randrange(S), random.randrange(S)
    r = random.randint(1, 7)
    d.ellipse([x - r, y - r, x + r, y + r], fill=(0, 0, 0, 0))
stripe.save(os.path.join(ROOT, "worn_stripe.png"))
print("worn_stripe.png")

# ---- radial contact-shadow blob (alpha)
S = 256
blob = Image.new("RGBA", (S, S), (0, 0, 0, 0))
px = blob.load()
for y in range(S):
    for x in range(S):
        dx, dy = (x - S / 2) / (S / 2), (y - S / 2) / (S / 2)
        dist = (dx * dx + dy * dy) ** 0.5
        a = max(0.0, 1.0 - dist) ** 1.8
        px[x, y] = (8, 8, 10, int(200 * a))
blob.save(os.path.join(ROOT, "contact_shadow.png"))
print("contact_shadow.png")
