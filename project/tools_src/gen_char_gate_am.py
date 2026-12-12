#!/usr/bin/env python3
"""Child AM character-gate face identity paint, third pass (12 Dec 2026).

Mild, run ONCE over the AI textures (same contract as AI pass):
  5 soft blush + lip tint (first paint pass for char5 face)
  6 jaw stubble + cheek-hollow shadow + nose side shadow
  7 beard/moustache denser, lower cheek line
  8 blush + lip stronger, chin highlight
  9 freckle bridge denser + patchy chin stubble
Geometry identity (jaw/cheek/nose/brow/eye/mouth) is in
character_look.gd _gate_vertex. All own procedural paint.
Run: python3 project/tools_src/gen_char_gate_am.py
"""
import numpy as np
from PIL import Image

TEX = "project/assets/textures/"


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

    if ch == 5:  # soft blush + lip tint
        for sx in (-1, 1):
            paint(gauss(x, y, cx + sx * 100 * k, 650 * k, 48 * k, 32 * k),
                  (198, 124, 108), 0.14)
        paint(gauss(x, y, cx, 694 * k, 42 * k, 16 * k),
              (172, 92, 84), 0.22)
    elif ch == 6:  # stubble + cheek hollow + nose shadow
        paint(jaw_mask(668, 902, 168), (62, 48, 38), 0.18)
        for sx in (-1, 1):
            paint(gauss(x, y, cx + sx * 118 * k, 672 * k, 42 * k, 30 * k),
                  (150, 108, 84), 0.16)  # cheek hollow
            paint(gauss(x, y, cx + sx * 30 * k, 640 * k, 12 * k, 52 * k),
                  (148, 106, 82), 0.18)  # nose side shadow
    elif ch == 7:  # denser beard + moustache
        mouth = gauss(x, y, cx, 694 * k, 58 * k, 22 * k)
        paint(jaw_mask(632, 914, 178) * (1 - np.clip(mouth * 1.7, 0, 1)),
              (30, 24, 20), 0.26)
        paint(gauss(x, y, cx, 668 * k, 52 * k, 13 * k),
              (30, 24, 20), 0.35)  # moustache band
    elif ch == 8:  # blush + lip + chin highlight
        for sx in (-1, 1):
            paint(gauss(x, y, cx + sx * 105 * k, 652 * k, 50 * k, 32 * k),
                  (200, 116, 102), 0.18)
        paint(gauss(x, y, cx, 694 * k, 44 * k, 17 * k),
              (176, 80, 76), 0.28)
        paint(gauss(x, y, cx, 838 * k, 40 * k, 26 * k),
              (238, 205, 182), 0.16)
    elif ch == 9:  # freckles + patchy chin
        r = np.random.default_rng(9092)
        for _ in range(110):
            fx = cx + r.normal(0, 62 * k)
            fy = (616 + r.normal(0, 27)) * k
            paint(gauss(x, y, fx, fy, 3.0 * k, 3.0 * k),
                  (116, 80, 56), 0.42)
        paint(gauss(x, y, cx, 848 * k, 66 * k, 40 * k),
              (78, 62, 50), 0.15)
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(
        TEX + f"vit_face{ch}.png", optimize=True)
    print("wrote", f"vit_face{ch}.png", a.shape)


if __name__ == "__main__":
    for ch in (5, 6, 7, 8, 9):
        face(ch)
