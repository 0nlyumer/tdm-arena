#!/usr/bin/env python3
"""Child W character-gate texture repaint (chars 5-9, after v5.8).

Fixes reads geometry cannot:
- char5 chest patch: vit_skin5 was a brown mottle that read as a
  dirty bib against the pale face/upper-arm shells. Repainted as
  clean pale skin with fine grain only (face-matched tone).
- char5 face: the old forehead rectangle (blur-box scar from the
  child-P pass) and the dense freckle blotch are gone; soft sparse
  freckles, blush and lip tint on a clean skin base.
- char5 hair: shell + cards repainted bright copper (reference
  bob), diagonal strand flow; material tint no longer darkens it.
- hair cards 6-9: needle-thin vertical strands read as icicles /
  bald gaps at the side hairline. Repainted as wider clump strands
  with narrow gaps and blunt tapered tips (alpha-scissor friendly).
Run: python3 project/tools_src/gen_char_gate_w.py
"""
import numpy as np
from PIL import Image, ImageFilter

TEX = "project/assets/textures/"
rng = np.random.default_rng(5909)


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def skin(size, base):
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    # very soft large-scale tone variation (wraps in x), fine grain
    tone = (np.sin(x * 2 * np.pi * 3 / size + 1.1) * 3.0
            + np.sin(y * 2 * np.pi * 2 / size + 0.4) * 2.5
            + np.sin((x + y) * 2 * np.pi * 5 / size) * 1.5)
    grain = rng.normal(0, 0.45, (size, size))  # child W: light grain, PNG size
    lum = tone + grain
    out = np.zeros((size, size, 3))
    for c in range(3):
        out[:, :, c] = base[c] + lum * (1.0 - 0.08 * c)
    return out


def face5():
    size = 1024
    out = skin(size, (224, 188, 162))
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    # soft blush on both cheeks
    for cx in (430, 594):
        g = np.exp(-(((x - cx) / 78.0) ** 2 + ((y - 575) / 52.0) ** 2))
        out[:, :, 0] += 13.0 * g
        out[:, :, 1] += 2.0 * g
        out[:, :, 2] -= 3.0 * g
    # sparse soft freckles across nose/cheeks only (reference: light)
    r = np.random.default_rng(515)
    freck = np.zeros((size, size))
    for _ in range(105):
        cx = r.normal(512, 72)
        cy = r.normal(552, 42)
        if 360 < cx < 664 and 470 < cy < 640:
            freck[int(cy), int(cx)] = r.uniform(0.35, 0.8)
    freck = np.asarray(Image.fromarray(
        (freck * 255).astype(np.uint8)).filter(
        ImageFilter.GaussianBlur(1.6))).astype(np.float64) / 255.0
    out *= (1 - 0.13 * freck[..., None])
    out[:, :, 0] *= (1 - 0.05 * freck)
    # lip tint (mouth geometry sits over this)
    lip = np.exp(-(((x - 512) / 44.0) ** 2 + ((y - 682) / 13.0) ** 2))
    out[:, :, 0] += 26.0 * lip
    out[:, :, 1] -= 12.0 * lip
    out[:, :, 2] -= 8.0 * lip
    # gentle jaw/neck shadow at the bottom of the face panel
    sh = np.clip((y - 760) / 264.0, 0, 1) ** 2
    out *= (1 - 0.10 * sh[..., None])
    save(out, "vit_face5.png")


def hair_shell(size, dark, mid, light, sweep=0.5, seed=1):
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    u, v = x / size, y / size
    s = x + sweep * y + 14.0 * np.sin(y * 2 * np.pi / 210.0
                                      + x * 2 * np.pi / 420.0)
    strand = (np.sin(s * 2 * np.pi / 5.0) * 0.5
              + np.sin(s * 2 * np.pi / 13.0 + 2.0) * 0.5)
    clump = (np.sin(u * 2 * np.pi * 8 + v * 4.0) * 0.5
             + np.sin(u * 2 * np.pi * 15 - v * 8.0 + 1.7) * 0.35)
    grad = np.clip(v * 1.2 - 0.10, 0, 1)
    sheen = np.exp(-((v - 0.30) / 0.15) ** 2) * 0.38
    fine = r.normal(0, 0.022, (size, size))  # light: PNG size
    t = np.clip(0.34 + 0.40 * grad + 0.18 * strand + 0.14 * clump
                + fine + sheen, 0, 1)
    out = np.zeros((size, size, 3))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    return out


def hair_cards(dark, mid, light, seed, sweep_px=26.0):
    """Wider clump strands, narrow gaps, blunt tips. 512 RGBA."""
    size = 512
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    # strand coordinate with a gentle diagonal sweep + wave
    s = (x - sweep_px * (y / size)
         + 5.0 * np.sin(y * 2 * np.pi / 150.0 + x * 2 * np.pi / 256.0))
    # clumps ~9px with a 2px shadow gap, plus fine strand detail
    clump_phase = (s % 11.0) / 11.0
    gap = np.clip((np.abs(clump_phase - 0.5) - 0.27) / 0.20, 0, 1)
    fine = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 2.6)
    # per-clump brightness variation
    clump_id = np.floor(s / 11.0).astype(int) % 64
    clump_tone = r.uniform(0.72, 1.12, 64)[clump_id]
    # root darker, ends lighter; sheen band
    v = y / size
    t = np.clip(0.30 + 0.48 * v + 0.07 * fine
                + 0.30 * np.exp(-((v - 0.34) / 0.16) ** 2), 0, 1)
    t = np.clip(t * clump_tone, 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    # alpha: solid at root, gaps open toward tips, blunt taper at end
    tip = np.clip((1.0 - v) / 0.14, 0, 1)          # last 14% fades
    gap_open = np.clip((v - 0.35) / 0.65, 0, 1)    # gaps widen downward
    alpha = 255.0 * (1.0 - gap * (0.25 + 0.75 * gap_open))
    alpha *= np.clip(tip * 1.6, 0, 1)
    # soften alpha edges so scissor cuts read as strand clumps
    alpha = np.asarray(Image.fromarray(
        np.clip(alpha, 0, 255).astype(np.uint8)).filter(
        ImageFilter.GaussianBlur(0.8))).astype(np.float64)
    out[:, :, 3] = alpha
    return out


def main():
    save(skin(1024, (222, 186, 160)), "vit_skin5.png")
    face5()
    # char5 bright copper bob (reference), strong side sweep
    save(hair_shell(1024, (86, 38, 18), (168, 82, 40), (224, 140, 84),
                    sweep=0.55, seed=65), "vit_hair_shell5.png")
    save(hair_cards((92, 42, 20), (176, 88, 44), (232, 148, 92),
                    seed=65, sweep_px=34.0), "vit_hair_cards5.png", "RGBA")
    save(hair_cards((24, 18, 14), (56, 43, 34), (96, 78, 62),
                    seed=66), "vit_hair_cards6.png", "RGBA")
    save(hair_cards((16, 13, 11), (40, 33, 27), (74, 63, 52),
                    seed=67), "vit_hair_cards7.png", "RGBA")
    save(hair_cards((32, 23, 17), (68, 51, 38), (112, 88, 68),
                    seed=68), "vit_hair_cards8.png", "RGBA")
    save(hair_cards((35, 26, 18), (76, 57, 41), (124, 98, 74),
                    seed=69, sweep_px=30.0), "vit_hair_cards9.png", "RGBA")


if __name__ == "__main__":
    main()
