#!/usr/bin/env python3
"""v1.8.0 visual loop: neutralised albedo variants of the CC0 PBR sets.

Root cause of the cartoon look in v1.7 shots: the source albedos carry a
strong fixed hue that every material tint multiplies through -
  corrugated   = flat GREEN  (mean 93,136,81)  -> every container green-cast
  painted_metal= dark TEAL   (mean 41,62,76)   -> warehouse/backdrop teal slab
  metal_roof   = rust BROWN  (mean 87,41,24)   -> every roof brown
  asphalt      = dark BROWN  (mean 70,56,46)   -> lanes read as dirt tracks
So tints could never produce a blue container, a pale warehouse or a grey
roof. These variants keep the original luminance detail (scuffs, rust,
grain) but normalise hue toward warm-neutral and lift mean luminance, then
bake in the detail the flat albedos lacked (container ribs/seams/rust
weep, panel seams/rivets, roof corrugation). Originals untouched; normal
and roughness maps are reused as-is. Deterministic (seeded).
"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

PBR = "assets/pbr/"
rng = np.random.default_rng(1800)


def load(name):
    return np.asarray(Image.open(PBR + name + "_albedo.jpg").convert("RGB"),
                      dtype=np.float64)


def lum(rgb):
    return rgb @ np.array([0.299, 0.587, 0.114])


def normalise(rgb, target_mean, contrast=1.0, warm=0.04):
    """Luminance -> warm-neutral RGB at target mean (0..255)."""
    l = lum(rgb)
    l = (l - l.mean()) * contrast + target_mean
    out = np.stack([l * (1 + warm), l, l * (1 - warm)], axis=-1)
    return np.clip(out, 0, 255)


def speckle(img, amp=5.0):
    return np.clip(img + rng.normal(0, amp, img.shape[:2])[..., None], 0, 255)


def streaks(draw, w, h, count, colour, alpha=(28, 70), length=(0.25, 0.9)):
    for _ in range(count):
        x = rng.uniform(0, w)
        y0 = rng.uniform(0, h * 0.25)
        ln = rng.uniform(*length) * h
        wd = rng.uniform(2, 9)
        a = int(rng.uniform(*alpha))
        for i in range(int(ln)):
            fade = 1.0 - i / ln
            draw.line([(x, y0 + i), (x + wd * fade, y0 + i)],
                      fill=colour + (int(a * fade),))


def bottom_grime(img, strength=0.38, frac=0.22):
    h = img.shape[0]
    grad = np.ones(h)
    n = int(h * frac)
    grad[-n:] = np.linspace(1.0, 1.0 - strength, n)
    return img * grad[:, None, None]


def composite(base_img, overlay):
    """Alpha-composite an RGBA overlay (drawn detail) over an RGB array.
    (ImageDraw on RGBA replaces pixels incl. alpha; a plain convert('RGB')
    would make every semi-transparent streak fully opaque.)"""
    base = Image.fromarray(np.clip(base_img, 0, 255).astype(np.uint8)).convert("RGBA")
    return np.asarray(Image.alpha_composite(base, overlay).convert("RGB"),
                      dtype=np.float64)


def save(img, name):
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(
        PBR + name + "_albedo.jpg", quality=88)
    print(name, "mean", tuple(round(c) for c in
          np.clip(img, 0, 255).reshape(-1, 3).mean(axis=0)))


# --- container side: ribs, seams, rails, rust weep, grime -----------------
src = load("corrugated")
img = normalise(src, 198, contrast=2.2)  # source lum is near-flat: stretch
h, w = img.shape[:2]
x = np.arange(w)
ribs = 12  # per tile; tile spans ~3.3 m on a container side -> 0.28 m pitch
phase = (x / w * ribs) % 1.0
rib_shade = 1.0 + 0.13 * np.sin(phase * 2 * np.pi - np.pi / 2) \
    - 0.10 * np.exp(-((phase - 0.02) ** 2) / 0.001) \
    + 0.07 * np.exp(-((phase - 0.52) ** 2) / 0.002)
img *= rib_shade[None, :, None]
pil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
d = ImageDraw.Draw(pil, "RGBA")
for i in range(0, ribs + 1, 3):  # welded panel seams every 3 ribs
    sx = i / ribs * w
    d.line([(sx, 0), (sx, h)], fill=(40, 38, 36, 90), width=3)
    d.line([(sx + 3, 0), (sx + 3, h)], fill=(255, 252, 245, 45), width=2)
d.rectangle([0, 0, w, h * 0.045], fill=(52, 50, 48, 110))       # top rail
d.rectangle([0, h * 0.955, w, h], fill=(46, 44, 42, 130))       # bottom rail
streaks(d, w, h, 20, (96, 62, 40), alpha=(16, 42))                              # rust weep
streaks(d, w, h, 10, (60, 58, 55), alpha=(12, 30))              # grime runs
for _ in range(40):                                             # scratches
    sx, sy = rng.uniform(0, w), rng.uniform(0, h)
    d.line([(sx, sy), (sx + rng.uniform(-30, 30), sy + rng.uniform(-6, 6))],
           fill=(235, 230, 220, int(rng.uniform(25, 70))), width=1)
img = composite(img, pil.filter(ImageFilter.GaussianBlur(1.2)))
img = bottom_grime(speckle(img, 4.0), 0.34)
save(img, "container_neutral")

# --- painted metal: panel seams + rivets, scuffs, streaks -----------------
src = load("painted_metal")
img = normalise(src, 196, contrast=1.15)
h, w = img.shape[:2]
pil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
d = ImageDraw.Draw(pil, "RGBA")
for sx in range(0, w + 1, w // 4):  # vertical panel seams
    d.line([(sx, 0), (sx, h)], fill=(45, 46, 45, 95), width=3)
    d.line([(sx + 3, 0), (sx + 3, h)], fill=(255, 252, 245, 40), width=2)
    for ry in range(28, h, 64):     # rivets
        d.ellipse([sx + 9, ry, sx + 16, ry + 7], fill=(70, 70, 68, 120))
        d.ellipse([sx + 10, ry + 1, sx + 13, ry + 4],
                  fill=(240, 238, 230, 90))
for sy in (h // 2,):                # one horizontal seam
    d.line([(0, sy), (w, sy)], fill=(45, 46, 45, 80), width=3)
streaks(d, w, h, 18, (88, 64, 44), alpha=(18, 48))
streaks(d, w, h, 12, (58, 58, 56), alpha=(16, 40))
img = composite(img, pil.filter(ImageFilter.GaussianBlur(1.2)))
img = bottom_grime(speckle(img, 4.0), 0.30)
save(img, "painted_neutral")

# --- metal roof: keep muted rust patches, grey base, corrugation ----------
src = load("metal_roof")
grey = normalise(src, 152, contrast=1.1)
# rust hue survives at 10% strength, luminance-normalised to the grey base
rust = src / np.maximum(lum(src)[..., None], 1.0) * lum(grey)[..., None]
img = np.clip(grey * 0.90 + rust * 0.10, 0, 255)
h, w = img.shape[:2]
x = np.arange(w)
phase = (x / w * 16) % 1.0
img *= (1.0 + 0.10 * np.sin(phase * 2 * np.pi - np.pi / 2))[None, :, None]
pil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
d = ImageDraw.Draw(pil, "RGBA")
for sy in range(0, h + 1, h // 3):  # sheet laps
    d.line([(0, sy), (w, sy)], fill=(48, 44, 40, 90), width=4)
    d.line([(0, sy + 4), (w, sy + 4)], fill=(255, 250, 240, 35), width=2)
streaks(d, w, h, 16, (92, 60, 38), alpha=(22, 55))
img = composite(img, pil.filter(ImageFilter.GaussianBlur(1.2)))
save(speckle(img, 4.0), "roof_neutral")

# --- asphalt: desaturate + lift so lanes read grey, not dirt --------------
src = load("asphalt")
grey = normalise(src, 118, contrast=1.05, warm=0.02)
warm_src = src / np.maximum(lum(src)[..., None], 1.0) * lum(grey)[..., None]
img = np.clip(grey * 0.72 + warm_src * 0.28, 0, 255)
save(speckle(img, 3.0), "asphalt_neutral")
