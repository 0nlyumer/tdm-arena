#!/usr/bin/env python3
"""Child AE character-gate texture repaint (chars 5-9, after v5.9).

- Hair cards 5-9: wider clumps (28px vs AA 15px), narrower shadow
  gaps, alpha solid to a blunt tip -- fringe stops reading as teeth
  at close zoom (char9 worst).
- Faces 6-9 identity: AA faces were one Vitruvian family with a
  rectangular beard/stubble block. Beard/stubble is reshaped to a
  jaw mask (sideburns high, cheek line diagonal, rounded chin,
  mouth window), plus per-char nose shading width, lip shape/tone,
  cheek contour/blush, socket shadow, mole/freckle marks.
  6 square athletic light stubble, 7 heavy full beard,
  8 narrow female makeup/blush, 9 slim patchy stubble.
All own procedural paint. Run: python3 project/tools_src/gen_char_gate_ae.py
"""
import numpy as np
from PIL import Image, ImageFilter

TEX = "project/assets/textures/"


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def hair_cards(dark, mid, light, seed, name, sweep_px=26.0):
    """Wide clumps, blunt solid tips (child AE anti-teeth)."""
    size = 512
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    s = (x - sweep_px * (y / size)
         + 6.0 * np.sin(y * 2 * np.pi / 170.0 + x * 2 * np.pi / 300.0))
    # clumps ~24px, 2px shadow gap (AA: 15px clumps read as teeth)
    phase = (s % 28.0) / 28.0
    gap = np.clip((np.abs(phase - 0.5) - 0.42) / 0.08, 0, 1)
    fine = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 3.4)
    clump_id = np.floor(s / 28.0).astype(int) % 64
    clump_tone = r.uniform(0.82, 1.08, 64)[clump_id]
    v = y / size
    t = np.clip(0.30 + 0.46 * v + 0.06 * fine
                + 0.30 * np.exp(-((v - 0.34) / 0.16) ** 2), 0, 1)
    t = np.clip(t * clump_tone, 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    # alpha: solid to 92% length, then blunt cut; gaps narrow
    tip = np.clip((1.0 - v) / 0.07, 0, 1)
    alpha = 255.0 * (1.0 - gap * 0.08) * np.clip(tip * 2.6, 0, 1)
    alpha = np.asarray(Image.fromarray(
        np.clip(alpha, 0, 255).astype(np.uint8)).filter(
        ImageFilter.GaussianBlur(0.6))).astype(np.float64)
    out[:, :, 3] = alpha
    save(out, name, "RGBA")


def smooth(a, rad=6.0):
    return np.asarray(Image.fromarray(
        np.clip(a * 255, 0, 255).astype(np.uint8)).filter(
        ImageFilter.GaussianBlur(rad))).astype(np.float64) / 255.0


def face(ch):
    """Reshape beard/stubble block + per-char identity paint."""
    im = Image.open(TEX + f"vit_face{ch}.png").convert("RGB")
    a = np.asarray(im).astype(np.float64)
    size = a.shape[0]
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    cx = size * 0.5
    # skin tone from a clean forehead patch
    skin = np.median(a[180:300, 430:594].reshape(-1, 3), axis=0)
    # --- jaw beard/stubble mask (UV: mouth ~ (512,692) at 1024)
    u = (x - cx) / 168.0
    top = 668.0 - 58.0 * np.clip(np.abs(u), 0, 1) ** 1.4   # sideburns high
    bottom = 902.0 - 78.0 * np.clip(np.abs(u), 0, 1) ** 2  # rounded chin
    jaw = (np.clip((y - top) / 26.0, 0, 1)
           * np.clip((bottom - y) / 30.0, 0, 1)
           * np.clip((1.04 - np.abs(u)) / 0.16, 0, 1))
    mouth = np.exp(-(((x - cx) / 62.0) ** 2 + ((y - 694) / 24.0) ** 2))
    jaw *= (1.0 - np.clip(mouth * 1.6, 0, 1))
    jaw = smooth(jaw, 5.0)
    # existing darkness (beard block) kept only inside the jaw mask;
    # outside it, blend back to skin (kills the rectangle corners)
    lum = a.mean(axis=2)
    dark = np.clip((skin.mean() - lum) / 90.0, 0, 1)
    beard_zone = smooth(np.clip(dark - 0.25, 0, 1), 4.0)
    keep = jaw
    strength = {6: 0.55, 7: 1.0, 8: 0.0, 9: 0.42}[ch]
    if ch == 9:  # patchy stubble
        r = np.random.default_rng(909)
        patch = np.asarray(Image.fromarray(
            (r.random((64, 64)) * 255).astype(np.uint8)).resize(
            (size, size), Image.BILINEAR).filter(
            ImageFilter.GaussianBlur(18))).astype(np.float64) / 255.0
        keep = jaw * (0.45 + 0.75 * patch)
    # repaint: skin base where the old block was, beard inside mask
    block = beard_zone * np.clip((y - 560) / 60.0, 0, 1)
    for c in range(3):
        a[:, :, c] = a[:, :, c] * (1 - block) + skin[c] * block
    beard_col = {6: (74, 58, 46), 7: (38, 30, 26),
                 8: skin, 9: (82, 66, 54)}[ch]
    grain_r = np.random.default_rng(600 + ch)
    grain = grain_r.random((size, size))
    grain = np.asarray(Image.fromarray(
        (grain * 255).astype(np.uint8)).filter(
        ImageFilter.GaussianBlur(0.8))).astype(np.float64) / 255.0
    bmask = np.clip(keep * strength * (0.72 + 0.5 * grain), 0, 1)
    # moustache band above the mouth for 6/7/9
    if ch in (6, 7, 9):
        mous = np.exp(-(((x - cx) / 58.0) ** 2
                        + ((y - 664) / 15.0) ** 2))
        bmask = np.maximum(bmask, mous * strength * 0.95)
    for c in range(3):
        a[:, :, c] = a[:, :, c] * (1 - bmask) + beard_col[c] * bmask
    # --- identity paint: nose, lips, cheeks, sockets, marks
    nose_w = {6: 30.0, 7: 40.0, 8: 22.0, 9: 24.0}[ch]
    for sx in (-1, 1):  # nose side shadow
        g = np.exp(-(((x - cx - sx * nose_w) / 13.0) ** 2
                     + ((y - 575) / 78.0) ** 2))
        a *= (1 - 0.09 * g[..., None])
    nb = np.exp(-(((x - cx) / 17.0) ** 2 + ((y - 560) / 85.0) ** 2))
    a *= (1 + 0.045 * nb[..., None])  # bridge highlight
    nostril = np.exp(-(((x - cx) / (nose_w * 0.95)) ** 2
                       + ((y - 642) / 13.0) ** 2))
    a *= (1 - 0.13 * nostril[..., None])
    lip_w, lip_h, lip_tone = {
        6: (46, 12, (28, -14, -8)), 7: (42, 10, (18, -10, -6)),
        8: (44, 15, (42, -18, -10)), 9: (40, 11, (30, -14, -8))}[ch]
    lip = np.exp(-(((x - cx) / lip_w) ** 2 + ((y - 694) / lip_h) ** 2))
    for c in range(3):
        a[:, :, c] += lip_tone[c] * lip
    mouth_line = np.exp(-(((x - cx) / (lip_w * 0.92)) ** 2
                          + ((y - 694) / 3.2) ** 2))
    a *= (1 - 0.22 * mouth_line[..., None])
    for sx in (-1, 1):  # cheek contour / blush + socket shadow
        cheek = np.exp(-(((x - cx - sx * 118) / 62.0) ** 2
                         + ((y - 600) / 52.0) ** 2))
        if ch == 8:
            a[:, :, 0] += 15.0 * cheek
            a[:, :, 2] -= 4.0 * cheek
        else:
            a *= (1 - 0.055 * cheek[..., None])
        sock = np.exp(-(((x - cx - sx * 82) / 58.0) ** 2
                        + ((y - 452) / 36.0) ** 2))
        a *= (1 - (0.10 if ch == 7 else 0.065) * sock[..., None])
    # distinct marks: 6 mole left cheek, 9 freckle bridge, 8 beauty spot
    marks = {6: [(402, 612, 5)], 7: [], 8: [(596, 668, 4)],
             9: [(478, 618, 3), (512, 626, 3), (546, 618, 3),
                 (494, 634, 2), (532, 634, 2)]}[ch]
    for mx, my, mr in marks:
        g = np.exp(-(((x - mx) / mr) ** 2 + ((y - my) / mr) ** 2))
        a *= (1 - 0.35 * g[..., None])
    save(a, f"vit_face{ch}.png")


def main():
    hair_cards((92, 42, 20), (176, 88, 44), (232, 148, 92),
               165, "vit_hair_cards5.png", sweep_px=34.0)
    hair_cards((24, 18, 14), (56, 43, 34), (96, 78, 62),
               166, "vit_hair_cards6.png")
    hair_cards((16, 13, 11), (40, 33, 27), (74, 63, 52),
               167, "vit_hair_cards7.png")
    hair_cards((32, 23, 17), (68, 51, 38), (112, 88, 68),
               168, "vit_hair_cards8.png")
    hair_cards((35, 26, 18), (76, 57, 41), (124, 98, 74),
               169, "vit_hair_cards9.png", sweep_px=30.0)
    for ch in (6, 7, 8, 9):
        face(ch)


if __name__ == "__main__":
    main()
