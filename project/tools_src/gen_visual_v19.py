#!/usr/bin/env python3
"""v1.9.0 visual leftovers: cloud + hazard texture regeneration.
Original procedural textures (same family as gen_textures.py).

- cloud.png: v1.8 alpha max was 35/255, so clouds were invisible
  against the sky at any placement. Alpha is now a real billow
  (max ~210) with warm lit tops and blue-grey bellies for depth.
- hazard.png: safety yellow (0.92,0.72,0.10) read neon on the LMG
  plinth even tinted down. Now worn ochre with grime/scuff variation
  and faded charcoal stripes; still unmistakably hazard marking.
"""
import math, os
import numpy as np
from PIL import Image, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures")


def fbm(w, h, seed, octaves=(4, 8, 16, 32, 64)):
    rng = np.random.default_rng(seed)
    total = np.zeros((h, w), np.float32)
    amp, norm = 1.0, 0.0
    for cells in octaves:
        small = rng.random((max(2, cells * h // w), cells)).astype(np.float32)
        img = Image.fromarray((small * 255).astype(np.uint8)).resize(
            (w, h), Image.BICUBIC)
        total += np.asarray(img, np.float32) / 255.0 * amp
        norm += amp
        amp *= 0.55
    return total / norm


# ---------------------------------------------------------------- cloud
W, H = 512, 256
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
a = np.zeros((H, W), np.float32)
crng = np.random.default_rng(141)
for _ in range(30):
    cx, cy = crng.normal(W / 2, W * 0.21), crng.normal(H / 2, H * 0.14)
    rx, ry = crng.uniform(48, 118), crng.uniform(20, 46)
    d2 = ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
    a = np.maximum(a, np.clip(1 - d2, 0, 1) ** 1.35
                   * crng.uniform(0.55, 1.0))
n1 = fbm(W, H, seed=142)
a = np.clip(a * (0.72 + 0.62 * n1), 0, 1)
# soft rectangle-free edge falloff
edge = (np.clip(1 - np.abs(xx - W / 2) / (W / 2), 0, 1) ** 0.35
        * np.clip(1 - np.abs(yy - H / 2) / (H / 2), 0, 1) ** 0.5)
a = np.clip(a * edge, 0, 1)
# vertical shading: warm white top -> blue-grey belly
t = yy / H
r = 1.00 - 0.24 * t
g = 0.99 - 0.22 * t
b = 0.96 - 0.14 * t
shade = 0.92 + 0.14 * n1
cloud = np.dstack([r * shade, g * shade, b * shade, a * 0.86])
img = Image.fromarray(np.clip(cloud * 255, 0, 255).astype(np.uint8))
img = img.filter(ImageFilter.GaussianBlur(3))
img.save(os.path.join(OUT, "cloud.png"))
print("cloud.png alpha max", int(np.asarray(img)[:, :, 3].max()),
      "mean", round(float(np.asarray(img)[:, :, 3].mean()), 1))

# --------------------------------------------------------------- hazard
S = 256
yy, xx = np.mgrid[0:S, 0:S]
stripe = (((xx + yy) // 32) % 2).astype(np.float32)
grime = fbm(S, S, seed=121)
scuff = fbm(S, S, seed=122, octaves=(16, 32, 64, 128))
# worn ochre, desaturated vs the old (0.92, 0.72, 0.10) safety yellow
ochre = np.dstack([np.full((S, S), 0.66), np.full((S, S), 0.52),
                   np.full((S, S), 0.20)])
charcoal = np.dstack([np.full((S, S), 0.16), np.full((S, S), 0.16),
                      np.full((S, S), 0.17)])
img_arr = ochre * (1 - stripe[:, :, None]) + charcoal * stripe[:, :, None]
img_arr *= (0.72 + 0.5 * grime)[:, :, None]          # grime variation
wear = np.clip((scuff - 0.62) * 2.2, 0, 0.55)       # paint worn through
concrete = np.dstack([np.full((S, S), 0.52), np.full((S, S), 0.50),
                      np.full((S, S), 0.46)])
img_arr = img_arr * (1 - wear[:, :, None]) + concrete * wear[:, :, None]
Image.fromarray(np.clip(img_arr * 255, 0, 255).astype(np.uint8)).save(
    os.path.join(OUT, "hazard.png"))
print("hazard.png worn ochre mean rgb",
      [round(float(img_arr[:, :, i].mean()), 3) for i in range(3)])
