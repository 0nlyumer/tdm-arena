#!/usr/bin/env python3
"""Child BQ char9 + char5 hair textures. IDEMPOTENT, fixed seeds.
BE gap: char9 crown strips still chunky slabs at close zoom --
BE alpha separation only started at v=0.40, so the crown half of
every card quad rendered solid. BI: separation from v=0.16 at
0.94 depth, 3px clumps (BE 4), 0.7px strands, tips 0.80-1.0,
contrast narrowed (no black blotch); shell 6px clumps (BE 8) /
0.85px strands, gap darkening 0.03. Char5 copper bob read as
wood grain (BE jawside shot): shell/cards repainted with fine
0.9px strands, low contrast, no wide sine bands. Own paint.
Run: python3 project/tools_src/gen_char_gate_bq.py
"""
import numpy as np
from PIL import Image

TEX = "project/assets/textures/"


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def paint(size, seed, clump_px, strand_px, dark, mid, light,
          drift, wave_amp, wave_y, wave_x, streak_px,
          t_base, t_v, t_streak, t_bump, t_bump_c, t_bump_w,
          gap_dark, clump_lo, clump_hi):
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    s = x - drift * v + wave_amp * np.sin(
        y * 2 * np.pi / wave_y + x * 2 * np.pi / wave_x)
    phase = (s % clump_px) / clump_px
    gap = np.clip((np.abs(phase - 0.5) - 0.34) / 0.16, 0, 1)
    n_clump = int(size / clump_px) + 8
    clump_id = np.floor(s / clump_px).astype(int) % n_clump
    clump_tone = r.uniform(clump_lo, clump_hi, n_clump + 64)[clump_id]
    n_strand = int(size / strand_px) + 8
    strand_id = np.floor(s / strand_px).astype(int) % n_strand
    strand_tone = r.uniform(0.94, 1.05, n_strand + 64)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / streak_px
                                + 1.7 * np.sin(y / (size * 0.22)
                                               + strand_id))
    t = np.clip(t_base + t_v * v + t_streak * streak
                + t_bump * np.exp(-((v - t_bump_c) / t_bump_w) ** 2),
                0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - gap_dark * gap),
                0, 1)
    out = np.zeros((size, size, 3))
    dark = np.array(dark, dtype=np.float64)
    mid = np.array(mid, dtype=np.float64)
    light = np.array(light, dtype=np.float64)
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8,
                                                      0, 1)
    return out, gap, strand_id, n_strand, v, r


def hair_cards9():
    out, gap, strand_id, n_strand, v, r = paint(
        512, 681, 2.5, 0.65, [62, 50, 38], [102, 80, 60],
        [140, 112, 84], 11.0, 1.5, 300.0, 460.0, 0.85,
        0.36, 0.30, 0.05, 0.14, 0.32, 0.17, 0.03, 0.98, 1.01)
    rgba = np.zeros((512, 512, 4))
    rgba[:, :, :3] = out
    tip_len = r.uniform(0.80, 1.0, n_strand + 64)[strand_id]
    alpha = np.clip((tip_len - v) / 0.03, 0, 1)
    # BI: separation from v=0.16 (BE 0.40) so crown reads strands,
    # shell underneath carries the fill (no bald read).
    alpha *= 1.0 - 0.84 * gap * np.clip((v - 0.06) / 0.45, 0, 1)  # BQ crown: fuller cards cover shell patch
    rgba[:, :, 3] = 255.0 * alpha
    save(rgba, "vit_hair_cards9.png", "RGBA")


def hair_shell9():
    out, *_ = paint(
        1024, 682, 4.5, 0.8, [70, 56, 43], [110, 87, 65],
        [148, 118, 88], 70.0, 4.0, 560.0, 900.0, 1.05,
        0.38, 0.28, 0.05, 0.12, 0.30, 0.18, 0.015, 0.98, 1.01)
    save(out, "vit_hair_shell9.png")


def hair_shell5():
    # copper bob: fine strands, low contrast, no wood-grain bands
    out, *_ = paint(
        1024, 673, 5.0, 0.9, [104, 47, 24], [172, 90, 47],
        [222, 134, 78], 60.0, 3.0, 640.0, 980.0, 1.1,
        0.32, 0.38, 0.07, 0.16, 0.34, 0.20, 0.05, 0.97, 1.015)
    save(out, "vit_hair_shell5.png")


def hair_cards5():
    out, gap, strand_id, n_strand, v, r = paint(
        512, 674, 3.0, 0.75, [120, 57, 29], [182, 98, 53],
        [228, 142, 86], 10.0, 1.4, 320.0, 480.0, 0.9,
        0.36, 0.34, 0.05, 0.15, 0.34, 0.20, 0.04, 0.975, 1.01)
    rgba = np.zeros((512, 512, 4))
    rgba[:, :, :3] = out
    tip_len = r.uniform(0.86, 1.0, n_strand + 64)[strand_id]
    alpha = np.clip((tip_len - v) / 0.03, 0, 1)
    alpha *= 1.0 - 0.85 * gap * np.clip((v - 0.18) / 0.55, 0, 1)  # BQ bob strand separation earlier (flat helmet kam)
    rgba[:, :, 3] = 255.0 * alpha
    save(rgba, "vit_hair_cards5.png", "RGBA")


if __name__ == "__main__":
    hair_cards9()
    hair_shell9()
    hair_shell5()
    hair_cards5()
