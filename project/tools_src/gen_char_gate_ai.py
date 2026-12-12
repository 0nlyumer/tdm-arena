#!/usr/bin/env python3
"""Child AI character-gate textures (after AE/AF, 12 Dec 2026).

- Hair cards 6-9: alpha fully solid (AE gap alpha 0.08 + scissor
  threshold still cut vertical teeth into char9 fringe), clumps
  wider (36px), tip solid to 97% length. Geometry scalp-underlay
  fix in character_look.gd covers the card-quad gaps.
- Faces 6-9 identity paint, second pass over AE (mild, repeatable):
  6 jaw stubble darker + cheek mole, 7 beard denser + lower cheek
  line, 8 blush + lip tint stronger, 9 freckle bridge denser +
  patchy chin stubble. Iris colour identity is material tint.
All own procedural paint. Run: python3 project/tools_src/gen_char_gate_ai.py
"""
import numpy as np
from PIL import Image, ImageFilter

TEX = "project/assets/textures/"


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def hair_cards(dark, mid, light, seed, name, sweep_px=26.0):
    size = 512
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    s = (x - sweep_px * (y / size)
         + 6.0 * np.sin(y * 2 * np.pi / 170.0 + x * 2 * np.pi / 300.0))
    # clumps 36px, shadow line only (no alpha gap = no teeth)
    phase = (s % 36.0) / 36.0
    gap = np.clip((np.abs(phase - 0.5) - 0.44) / 0.06, 0, 1)
    fine = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 3.4)
    clump_id = np.floor(s / 36.0).astype(int) % 64
    clump_tone = r.uniform(0.84, 1.07, 64)[clump_id]
    v = y / size
    t = np.clip(0.30 + 0.46 * v + 0.06 * fine
                + 0.30 * np.exp(-((v - 0.34) / 0.16) ** 2), 0, 1)
    t = np.clip(t * clump_tone * (1.0 - 0.22 * gap), 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    tip = np.clip((1.0 - v) / 0.03, 0, 1)
    out[:, :, 3] = 255.0 * np.clip(tip * 3.0, 0, 1)
    save(out, name, "RGBA")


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

    if ch == 6:  # darker jaw stubble + cheek mole
        u = np.abs((x - cx) / (168 * k))
        jaw = (np.clip((y - (668 - 58 * np.clip(u, 0, 1) ** 1.4) * k)
                       / (26 * k), 0, 1)
               * np.clip(((902 - 78 * np.clip(u, 0, 1) ** 2) * k - y)
                         / (30 * k), 0, 1))
        paint(jaw, (66, 52, 42), 0.20)
        paint(gauss(x, y, cx + 118 * k, 640 * k, 7 * k, 7 * k),
              (52, 38, 30), 0.85)
    elif ch == 7:  # denser beard, cheek line lower
        u = np.abs((x - cx) / (175 * k))
        jaw = (np.clip((y - (640 - 50 * np.clip(u, 0, 1) ** 1.4) * k)
                       / (30 * k), 0, 1)
               * np.clip(((910 - 70 * np.clip(u, 0, 1) ** 2) * k - y)
                         / (30 * k), 0, 1))
        mouth = gauss(x, y, cx, 694 * k, 62 * k, 24 * k)
        paint(jaw * (1 - np.clip(mouth * 1.6, 0, 1)), (34, 27, 23), 0.28)
    elif ch == 8:  # blush + lip tint
        for sx in (-1, 1):
            paint(gauss(x, y, cx + sx * 105 * k, 655 * k, 52 * k, 34 * k),
                  (196, 118, 104), 0.20)
        paint(gauss(x, y, cx, 694 * k, 46 * k, 17 * k),
              (168, 84, 78), 0.30)
        paint(gauss(x, y, cx - 92 * k, 618 * k, 6 * k, 6 * k),
              (70, 50, 42), 0.8)  # beauty spot
    elif ch == 9:  # freckle bridge + patchy chin
        r = np.random.default_rng(9091)
        for _ in range(90):
            fx = cx + r.normal(0, 58 * k)
            fy = (618 + r.normal(0, 26)) * k
            paint(gauss(x, y, fx, fy, 3.2 * k, 3.2 * k),
                  (120, 84, 60), 0.45)
        paint(gauss(x, y, cx, 845 * k, 70 * k, 42 * k),
              (82, 66, 54), 0.16)
    save(a, f"vit_face{ch}.png")


if __name__ == "__main__":
    # palettes matched to AE cards (dark/mid/light per char)
    hair_cards((24, 18, 14), (56, 43, 34), (96, 78, 62), 166,
               "vit_hair_cards6.png")
    hair_cards((16, 13, 11), (40, 33, 27), (74, 63, 52), 167,
               "vit_hair_cards7.png")
    hair_cards((32, 23, 17), (68, 51, 38), (112, 88, 68), 168,
               "vit_hair_cards8.png")
    hair_cards((35, 26, 18), (76, 57, 41), (124, 98, 74), 169,
               "vit_hair_cards9.png", sweep_px=30.0)
    for ch in (6, 7, 8, 9):
        face(ch)
