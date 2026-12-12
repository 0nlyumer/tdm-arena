#!/usr/bin/env python3
"""Child P character-gate texture repaint (chars 5-9).

Fixes baked-in reads that geometry alone cannot:
- char5 tank/sleeve: blue horizontal bands -> grey ribbed knit
  (reference outfit), no cylinder banding.
- hair shells 5-9: uniform vertical strands + horizontal seams
  (helmet) -> diagonal strand flow with clump shading; char5
  auburn side-part sweep direction.
- face 6-9: painted fringe stripes + full eye rings + nose
  outline softened into skin (geometry lids/lashes carry the eye);
  char5 forehead rectangle removed.
Run: python3 project/tools_src/gen_char_gate_p.py
"""
import numpy as np
from PIL import Image, ImageFilter

TEX = "project/assets/textures/"
rng = np.random.default_rng(5905)


def save(a, name):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(TEX + name, optimize=True)
    print("wrote", name, a.shape)


def knit(size, base, rib_amp=14.0):
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    rib = np.sin(x * 2 * np.pi / 9.0) * rib_amp
    rib += np.sin(x * 2 * np.pi / 3.0 + 1.3) * rib_amp * 0.35
    rows = np.sin(y * 2 * np.pi / 5.0) * 3.0
    noise = rng.normal(0, 2.4, (size, size))
    # soft vertical fold shading, wraps (integer cycles)
    fold = np.sin(x * 2 * np.pi * 7 / size + 0.8) * 9.0
    fold += np.sin(x * 2 * np.pi * 13 / size + 2.1) * 5.0
    lum = rib + rows + noise + fold
    out = np.zeros((size, size, 3))
    for c in range(3):
        out[:, :, c] = base[c] + lum * (0.92 + 0.06 * c)
    return out


def hair(size, dark, mid, light, sweep=0.35, curl=0.0, seed=1):
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    u = x / size
    v = y / size
    # strand coordinate: diagonal flow (side sweep), wavy for curls
    s = (x + sweep * y + curl * 26.0 * np.sin(y * 2 * np.pi / 90.0
         + x * 2 * np.pi / 300.0))
    strand = np.sin(s * 2 * np.pi / 4.5) * 0.5 + np.sin(s * 2 * np.pi / 11.0 + 2.0) * 0.5
    fine = r.normal(0, 0.16, (size, size))
    fine = np.asarray(Image.fromarray(
        ((fine - fine.min()) / (fine.ptp() + 1e-9) * 255).astype(np.uint8)
    ).filter(ImageFilter.GaussianBlur(0.7))).astype(np.float64) / 255.0 - 0.5
    # clump shading: low-freq patches, wraps in x
    clump = (np.sin(u * 2 * np.pi * 9 + v * 5.0) * 0.5
             + np.sin(u * 2 * np.pi * 17 - v * 9.0 + 1.7) * 0.35
             + np.sin(v * 2 * np.pi * 3 + 0.6) * 0.35)
    # root (top of shell UV) darker, ends warmer/lighter; soft sheen band
    grad = np.clip(v * 1.15 - 0.08, 0, 1)
    sheen = np.exp(-((v - 0.34) / 0.16) ** 2) * 0.35
    t = np.clip(0.30 + 0.42 * grad + 0.20 * strand + 0.16 * clump
                + 0.30 * fine + sheen, 0, 1)
    out = np.zeros((size, size, 3))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    return out


def feather_mask(size, boxes, blur=26):
    m = Image.new("L", (size, size), 0)
    px = np.zeros((size, size), np.uint8)
    for (x0, y0, x1, y1) in boxes:
        px[y0:y1, x0:x1] = 255
    m = Image.fromarray(px).filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(m).astype(np.float64) / 255.0


def face(n):
    im = Image.open(TEX + f"vit_face{n}.png").convert("RGB")
    a = np.asarray(im).astype(np.float64)
    blur = np.asarray(im.filter(ImageFilter.GaussianBlur(30))).astype(np.float64)
    if n == 5:
        boxes = [(415, 120, 635, 225)]  # forehead rectangle
        m = feather_mask(1024, boxes, 20)[..., None]
        out = a * (1 - m) + blur * m
    else:
        # fringe stripes + eye rings + nose outline -> skin
        boxes = [(345, 175, 685, 345),      # fringe stripes
                 (385, 395, 495, 525),      # eye ring L
                 (530, 395, 640, 525),      # eye ring R
                 (488, 430, 540, 640)]      # nose outline
        m = feather_mask(1024, boxes, 22)[..., None]
        out = a * (1 - m * 0.96) + blur * (m * 0.96)
        # re-add a whisper of socket shading above each eye only
        y, x = np.mgrid[0:1024, 0:1024].astype(np.float64)
        for cx in (440, 585):
            g = np.exp(-(((x - cx) / 52.0) ** 2 + ((y - 438) / 30.0) ** 2))
            out *= (1 - 0.10 * g[..., None])
        # soften painted brows (geometry brows sit on top)
        mb = feather_mask(1024, [(370, 330, 655, 400)], 14)[..., None]
        out = out * (1 - mb * 0.45) + blur * (mb * 0.45)
    # fine skin grain so inpainted areas do not read airbrushed
    grain = rng.normal(0, 1.5, (1024, 1024, 1))
    save(out + grain, f"vit_face{n}.png")


def main():
    save(knit(1024, (138, 140, 143)), "vit_tank5.png")
    save(knit(1024, (122, 126, 132)), "vit_sleeve5.png")
    # char5 auburn bob, strong side sweep
    save(hair(1024, (58, 26, 14), (122, 58, 30), (186, 104, 58),
              sweep=0.55, seed=55), "vit_hair_shell5.png")
    save(hair(1024, (26, 19, 15), (62, 47, 36), (110, 88, 68),
              sweep=0.30, seed=56), "vit_hair_shell6.png")
    save(hair(1024, (16, 13, 11), (44, 36, 30), (84, 70, 58),
              sweep=0.18, curl=1.0, seed=57), "vit_hair_shell7.png")
    save(hair(1024, (34, 24, 18), (76, 56, 42), (128, 100, 76),
              sweep=0.25, seed=58), "vit_hair_shell8.png")
    save(hair(1024, (38, 27, 19), (86, 64, 46), (142, 112, 84),
              sweep=0.42, curl=0.45, seed=59), "vit_hair_shell9.png")
    for n in (5, 6, 7, 8, 9):
        face(n)


if __name__ == "__main__":
    main()
