#!/usr/bin/env python3
"""Child AQ character-gate textures (12 Dec 2026).

- Char9 hair cards: AM cards read as wood-grain blocks (36px clumps,
  strong sine sweep, solid tip edge). Regen finer: 13px clumps,
  strand streaks with per-strand tone, low-contrast shadow lines,
  strand-varied alpha tip so the fringe edge breaks into fine
  strands instead of card teeth. Shell texture untouched.
- Faces 5-9 identity paint, fourth pass over AM (mild, run ONCE,
  idempotent NAHI): 5 blush/lip + nose freckles, 6 jaw stubble +
  temple shadow, 7 beard cheek line, 8 blush/lip, 9 freckle
  bridge + chin stubble. Geometry identity pass 4 is in
  character_look.gd _gate_vertex. All own procedural paint.
Run: python3 project/tools_src/gen_char_gate_aq.py
"""
import sys

import numpy as np
from PIL import Image

TEX = "project/assets/textures/"


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def hair_cards9():
    size = 512
    r = np.random.default_rng(269)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    # gentle sweep only (AM 30px + 6px sine made wood grain waves)
    s = x - 14.0 * v + 2.0 * np.sin(y * 2 * np.pi / 260.0
                                     + x * 2 * np.pi / 420.0)
    # fine clumps 13px, shadow line low contrast
    phase = (s % 13.0) / 13.0
    gap = np.clip((np.abs(phase - 0.5) - 0.40) / 0.10, 0, 1)
    clump_id = np.floor(s / 13.0).astype(int) % 96
    clump_tone = r.uniform(0.90, 1.05, 96)[clump_id]
    # per-strand streaks: 2px strands, tone varies along length
    strand_id = np.floor(s / 2.0).astype(int) % 256
    strand_tone = r.uniform(0.82, 1.14, 256)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 2.1
                                + 1.7 * np.sin(y / 90.0 + strand_id))
    dark = np.array([33, 24, 17], dtype=np.float64)
    mid = np.array([72, 54, 39], dtype=np.float64)
    light = np.array([118, 92, 68], dtype=np.float64)
    t = np.clip(0.26 + 0.44 * v + 0.10 * streak
                + 0.26 * np.exp(-((v - 0.32) / 0.17) ** 2), 0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - 0.13 * gap), 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    # strand-varied tip alpha: each 2px strand ends at its own
    # length in the last 9% so scissor cuts fine strands, not teeth
    tip_len = r.uniform(0.90, 1.0, 256)[strand_id]
    alpha = np.clip((tip_len - v) / 0.035, 0, 1)
    # inter-clump alpha dip only near the tip (fringe separation)
    alpha *= 1.0 - 0.55 * gap * np.clip((v - 0.82) / 0.18, 0, 1)
    out[:, :, 3] = 255.0 * alpha
    save(out, "vit_hair_cards9.png", "RGBA")


def hair_shell9():
    """Shell texture was the dominant wood-grain read (1024, wide
    sine waves). Fine strands, low contrast, gentle sweep."""
    size = 1024
    r = np.random.default_rng(359)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    s = x - 90.0 * v + 5.0 * np.sin(y * 2 * np.pi / 520.0
                                    + x * 2 * np.pi / 840.0)
    phase = (s % 26.0) / 26.0
    gap = np.clip((np.abs(phase - 0.5) - 0.40) / 0.10, 0, 1)
    clump_id = np.floor(s / 26.0).astype(int) % 96
    clump_tone = r.uniform(0.92, 1.04, 96)[clump_id]
    strand_id = np.floor(s / 3.0).astype(int) % 341
    strand_tone = r.uniform(0.84, 1.12, 341)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 3.2
                                + 1.7 * np.sin(y / 180.0 + strand_id))
    dark = np.array([36, 26, 18], dtype=np.float64)
    mid = np.array([82, 61, 44], dtype=np.float64)
    light = np.array([134, 105, 78], dtype=np.float64)
    t = np.clip(0.24 + 0.46 * v + 0.10 * streak
                + 0.28 * np.exp(-((v - 0.30) / 0.18) ** 2), 0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - 0.12 * gap), 0, 1)
    out = np.zeros((size, size, 3))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    save(out, "vit_hair_shell9.png")


def gauss(x, y, cx, cy, sx, sy):
    return np.exp(-(((x - cx) / sx) ** 2 + ((y - cy) / sy) ** 2))


def face(ch):
    im = Image.open(TEX + f"vit_face{ch}.png").convert("RGB")
    a = np.asarray(im).astype(np.float64)
    size = a.shape[0]
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    cx = size * 0.5
    k = size / 1024.0

    def paint(mask, col, strength):
        m = np.clip(mask * strength, 0, 1)[..., None]
        a[:] = a * (1 - m) + np.array(col, dtype=np.float64) * m

    def jaw_mask(top, bottom, half_w):
        u = np.abs((x - cx) / (half_w * k))
        return (np.clip((y - (top - 58 * np.clip(u, 0, 1) ** 1.4) * k)
                        / (26 * k), 0, 1)
                * np.clip(((bottom - 78 * np.clip(u, 0, 1) ** 2) * k - y)
                          / (30 * k), 0, 1))

    if ch == 5:
        for sx in (-1, 1):
            paint(gauss(x, y, cx + sx * 98 * k, 648 * k, 44 * k, 30 * k),
                  (202, 122, 106), 0.12)
        paint(gauss(x, y, cx, 694 * k, 40 * k, 15 * k),
              (176, 90, 82), 0.20)
        r = np.random.default_rng(505)
        for _ in range(36):  # light nose freckles, identity mark
            paint(gauss(x, y, cx + r.normal(0, 34 * k),
                        (622 + r.normal(0, 14)) * k, 2.6 * k, 2.6 * k),
                  (150, 96, 70), 0.30)
    elif ch == 6:
        paint(jaw_mask(664, 904, 166), (58, 44, 34), 0.16)
        for sx in (-1, 1):  # temple shadow, squarer read
            paint(gauss(x, y, cx + sx * 142 * k, 560 * k, 30 * k, 62 * k),
                  (146, 104, 80), 0.14)
    elif ch == 7:
        mouth = gauss(x, y, cx, 694 * k, 56 * k, 21 * k)
        paint(jaw_mask(628, 916, 180) * (1 - np.clip(mouth * 1.7, 0, 1)),
              (28, 22, 18), 0.22)
        paint(gauss(x, y, cx, 666 * k, 50 * k, 12 * k),
              (28, 22, 18), 0.30)
    elif ch == 8:
        for sx in (-1, 1):
            paint(gauss(x, y, cx + sx * 103 * k, 650 * k, 46 * k, 30 * k),
                  (204, 114, 100), 0.15)
        paint(gauss(x, y, cx, 694 * k, 42 * k, 16 * k),
              (180, 78, 74), 0.24)
    elif ch == 9:
        r = np.random.default_rng(9093)
        for _ in range(80):
            paint(gauss(x, y, cx + r.normal(0, 58 * k),
                        (614 + r.normal(0, 25)) * k, 2.8 * k, 2.8 * k),
                  (112, 78, 54), 0.36)
        paint(gauss(x, y, cx, 850 * k, 62 * k, 38 * k),
              (74, 58, 46), 0.13)
    save(a, f"vit_face{ch}.png")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "shell9":
        hair_shell9()
        raise SystemExit
    hair_cards9()
    hair_shell9()
    for ch in (5, 6, 7, 8, 9):
        face(ch)
