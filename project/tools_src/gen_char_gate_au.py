#!/usr/bin/env python3
"""Child AU char9 hair textures (12 Dec 2026). IDEMPOTENT: both
textures are regenerated from scratch with fixed seeds (no paint
over the previous file), so rerunning is safe -- unlike the AQ
face paint, which must never rerun.

AQ left the card-strip GEOMETRY silhouette chunky: 13px clumps on
the cards + 26px shell clumps still read as blocks at the fringe
and side edges. AU: cards 9px clumps / ~1.5px strands with deeper
inter-clump alpha separation through the lower third (scissor
threshold raised in character_look.gd), shell 18px clumps / 2px
strands, lower contrast so the shell blends behind the cards
instead of reading as its own slab. All own procedural paint.
Run: python3 project/tools_src/gen_char_gate_au.py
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
    r = np.random.default_rng(641)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    s = x - 11.0 * v + 1.5 * np.sin(y * 2 * np.pi / 300.0
                                     + x * 2 * np.pi / 460.0)
    # finer clumps (AQ 13px -> 9px), shadow line lower contrast
    phase = (s % 9.0) / 9.0
    gap = np.clip((np.abs(phase - 0.5) - 0.38) / 0.12, 0, 1)
    clump_id = np.floor(s / 9.0).astype(int) % 128
    clump_tone = r.uniform(0.93, 1.04, 128)[clump_id]
    # ~1.5px strands
    strand_id = np.floor(s / 1.5).astype(int) % 341
    strand_tone = r.uniform(0.86, 1.12, 341)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 1.6
                                + 1.7 * np.sin(y / 110.0 + strand_id))
    dark = np.array([34, 25, 18], dtype=np.float64)
    mid = np.array([74, 56, 41], dtype=np.float64)
    light = np.array([116, 90, 66], dtype=np.float64)
    t = np.clip(0.27 + 0.42 * v + 0.09 * streak
                + 0.24 * np.exp(-((v - 0.32) / 0.17) ** 2), 0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - 0.10 * gap), 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    # per-strand tip length over the last 13% (AQ 10%): the fringe
    # edge breaks into individual strands, not card teeth
    tip_len = r.uniform(0.87, 1.0, 341)[strand_id]
    alpha = np.clip((tip_len - v) / 0.03, 0, 1)
    # inter-clump alpha separation through the lower third (AQ only
    # near the tip): strips read as strand bundles, silhouette finer
    alpha *= 1.0 - 0.72 * gap * np.clip((v - 0.62) / 0.38, 0, 1)
    out[:, :, 3] = 255.0 * alpha
    save(out, "vit_hair_cards9.png", "RGBA")


def hair_shell9():
    size = 1024
    r = np.random.default_rng(642)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    v = y / size
    s = x - 70.0 * v + 4.0 * np.sin(y * 2 * np.pi / 560.0
                                    + x * 2 * np.pi / 900.0)
    # finer clumps (AQ 26px -> 18px), 2px strands, low contrast
    phase = (s % 18.0) / 18.0
    gap = np.clip((np.abs(phase - 0.5) - 0.40) / 0.10, 0, 1)
    clump_id = np.floor(s / 18.0).astype(int) % 128
    clump_tone = r.uniform(0.94, 1.03, 128)[clump_id]
    strand_id = np.floor(s / 2.0).astype(int) % 512
    strand_tone = r.uniform(0.88, 1.10, 512)[strand_id]
    streak = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 2.2
                                + 1.7 * np.sin(y / 200.0 + strand_id))
    dark = np.array([37, 27, 19], dtype=np.float64)
    mid = np.array([80, 60, 43], dtype=np.float64)
    light = np.array([128, 100, 73], dtype=np.float64)
    t = np.clip(0.25 + 0.44 * v + 0.09 * streak
                + 0.26 * np.exp(-((v - 0.30) / 0.18) ** 2), 0, 1)
    t = np.clip(t * clump_tone * strand_tone * (1.0 - 0.09 * gap), 0, 1)
    out = np.zeros((size, size, 3))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    save(out, "vit_hair_shell9.png")


if __name__ == "__main__":
    hair_cards9()
    hair_shell9()
