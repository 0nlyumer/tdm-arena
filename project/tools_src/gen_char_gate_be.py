#!/usr/bin/env python3
"""Child BE char9 hair textures. IDEMPOTENT, fixed seeds.
BA gap: crown/side card strips chunky at close zoom, dark blotches.
BE: cards 4px clumps (BA 6), alpha separation from v=0.32 (BA 0.45)
at 0.88 depth, per-strand tips 0.80-1.0, lower contrast (no black
blotch); shell 8px clumps (BA 12) / 1.0px strands, gap darkening
halved. Scissor 0.46 -> 0.52 in character_look.gd. Own paint.
Run: python3 project/tools_src/gen_char_gate_be.py
"""
import numpy as np
from PIL import Image

TEX = "project/assets/textures/"


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def hair_cards9():
    size = 512
    r = np.random.default_rng(661)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    s = x - 11.0 * v + 1.5 * np.sin(y * 2 * np.pi / 300.0
                                     + x * 2 * np.pi / 460.0)
    phase = (s % 4.0) / 4.0
    gap = np.clip((np.abs(phase - 0.5) - 0.36) / 0.14, 0, 1)
    clump_id = np.floor(s / 4.0).astype(int) % 256
    clump_tone = r.uniform(0.96, 1.02, 256)[clump_id]
    strand_id = np.floor(s / 0.8).astype(int) % 640
    strand_tone = r.uniform(0.92, 1.06, 911)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 0.95
                                + 1.7 * np.sin(y / 110.0 + strand_id))
    dark = np.array([40, 30, 22], dtype=np.float64)
    mid = np.array([80, 61, 45], dtype=np.float64)
    light = np.array([122, 96, 71], dtype=np.float64)
    t = np.clip(0.30 + 0.40 * v + 0.08 * streak
                + 0.22 * np.exp(-((v - 0.32) / 0.17) ** 2), 0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - 0.06 * gap), 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    tip_len = r.uniform(0.83, 1.0, 640)[strand_id]
    alpha = np.clip((tip_len - v) / 0.03, 0, 1)
    alpha *= 1.0 - 0.85 * gap * np.clip((v - 0.40) / 0.60, 0, 1)
    out[:, :, 3] = 255.0 * alpha
    save(out, "vit_hair_cards9.png", "RGBA")


def hair_shell9():
    size = 1024
    r = np.random.default_rng(662)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    s = x - 70.0 * v + 4.0 * np.sin(y * 2 * np.pi / 560.0
                                    + x * 2 * np.pi / 900.0)
    phase = (s % 8.0) / 8.0
    gap = np.clip((np.abs(phase - 0.5) - 0.38) / 0.12, 0, 1)
    clump_id = np.floor(s / 8.0).astype(int) % 256
    clump_tone = r.uniform(0.96, 1.015, 256)[clump_id]
    strand_id = np.floor(s / 1.0).astype(int) % 1024
    strand_tone = r.uniform(0.92, 1.06, 1213)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 1.25
                                + 1.7 * np.sin(y / 200.0 + strand_id))
    dark = np.array([43, 33, 24], dtype=np.float64)
    mid = np.array([86, 65, 47], dtype=np.float64)
    light = np.array([134, 106, 78], dtype=np.float64)
    t = np.clip(0.28 + 0.42 * v + 0.08 * streak
                + 0.24 * np.exp(-((v - 0.30) / 0.18) ** 2), 0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - 0.045 * gap), 0, 1)
    out = np.zeros((size, size, 3))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    save(out, "vit_hair_shell9.png")


if __name__ == "__main__":
    hair_cards9()
    hair_shell9()
