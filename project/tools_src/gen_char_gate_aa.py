#!/usr/bin/env python3
"""Child AA character-gate texture repaint (chars 5-9, after content v2).

Geometry (character_look _gate_vertex) fixes the slab/jagged reads;
this repaint fixes what geometry cannot:
- char5 tank: dark binding band along the scoop/hem edges (UV v=1 top,
  v=0 hem) so the neckline reads finished cloth, bust shading, finer
  rib, less washed grey. Straps share the texture (v from height).
- char5 corset: tan leather (reference) instead of dark brown, edge
  stitching top/bottom.
- char5 sleeve/wrap: grey-blue with darker band stripes + cuff edge.
- char5 skin/face: one warm tone family (face was washed pale vs arm),
  soft freckles/blush kept, jaw shadow gentler.
- char5 hair shell: stronger strand separation, dark part line,
  root shadow, copper sheen band -- de-slabs the bob at close zoom.
- hair cards 6-9: wider clumps, blunt solid tips (alpha stays high
  to the tip, then cuts) so fringe stops reading as icicle teeth.
- tattoo: softer brown line art (was harsh black print).
All own procedural paint. Run: python3 project/tools_src/gen_char_gate_aa.py
"""
import numpy as np
from PIL import Image, ImageFilter

TEX = "project/assets/textures/"
rng = np.random.default_rng(6011)


def save(a, name, mode="RGB"):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(
        TEX + name, optimize=True)
    print("wrote", name, a.shape)


def grain(size, amp=1.6, seed=3):
    r = np.random.default_rng(seed)
    g = r.normal(0, amp, (size // 4, size // 4))
    im = Image.fromarray(np.clip(g * 8 + 128, 0, 255).astype(np.uint8))
    im = im.resize((size, size), Image.BILINEAR).filter(
        ImageFilter.GaussianBlur(1.2))
    return (np.asarray(im).astype(np.float64) - 128) / 8.0


def tank():
    size = 1024
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    u, v = x / size, 1.0 - y / size  # v=1 top edge (UV v=t, image flipped)
    # rib knit: fine vertical ribs + soft cloth tone
    rib = 7.0 * np.sin(x * 2 * np.pi / 7.0) + 3.0 * np.sin(x * 2 * np.pi / 23.0)
    tone = 6.0 * np.sin(u * 2 * np.pi * 2 + 0.8) + grain(size, 1.4, 5)
    lum = rib + tone
    base = np.array([118.0, 126.0, 140.0])  # grey-blue (reference)
    out = np.zeros((size, size, 3))
    for c in range(3):
        out[:, :, c] = base[c] + lum * (1.0 - 0.06 * c)
    # bust shading: soft shadow under bust + centre highlight
    # front of tank is u~0.5 (a=0 front, u=0.5+a/2pi in builder grid)
    bust = np.exp(-(((u - 0.5) / 0.16) ** 2 + ((v - 0.78) / 0.10) ** 2))
    under = np.exp(-(((u - 0.5) / 0.20) ** 2 + ((v - 0.66) / 0.05) ** 2))
    out *= (1 + 0.10 * bust[..., None] - 0.13 * under[..., None])
    # waist wrinkle shadows
    wr = np.exp(-((v - 0.34) / 0.05) ** 2) * (
        0.5 + 0.5 * np.sin(u * 2 * np.pi * 14))
    out *= (1 - 0.05 * wr[..., None])
    # binding bands: scoop top edge + hem (dark rib trim + stitch line)
    for edge_v, wdt in ((1.0, 0.030), (0.0, 0.022)):
        d = np.abs(v - edge_v)
        band = np.clip(1 - d / wdt, 0, 1)
        out = out * (1 - 0.38 * band[..., None]) \
            + np.array([52.0, 58.0, 70.0]) * (0.38 * band[..., None])
        stitch = np.exp(-((d - wdt * 1.25) / 0.004) ** 2)
        dash = 0.5 + 0.5 * np.sign(np.sin(u * 2 * np.pi * 90))
        out *= (1 - 0.18 * stitch[..., None] * dash[..., None])
    save(out, "vit_tank5.png")


def corset():
    size = 1024
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    u, v = x / size, 1.0 - y / size
    base = np.array([150.0, 124.0, 96.0])  # tan leather (reference)
    lum = grain(size, 2.2, 7) + 5.0 * np.sin(u * 2 * np.pi * 3 + 1.0)
    # vertical panel seams
    seam = np.zeros((size, size))
    for su in (0.08, 0.30, 0.70, 0.92):
        seam += np.exp(-(((u - su) / 0.004) ** 2))
    lum -= 16.0 * np.clip(seam, 0, 1)
    out = np.zeros((size, size, 3))
    for c in range(3):
        out[:, :, c] = base[c] + lum * (1.0 - 0.10 * c)
    # edge shading + stitch rows top/bottom
    for edge_v in (1.0, 0.0):
        d = np.abs(v - edge_v)
        out *= (1 - 0.22 * np.clip(1 - d / 0.05, 0, 1)[..., None])
        stitch = np.exp(-((d - 0.045) / 0.005) ** 2)
        dash = 0.5 + 0.5 * np.sign(np.sin(u * 2 * np.pi * 110))
        out *= (1 - 0.28 * stitch[..., None] * dash[..., None])
    # centre lace panel shadow (front u~0.5)
    panel = np.exp(-(((u - 0.5) / 0.085) ** 2))
    out *= (1 - 0.10 * panel[..., None])
    save(out, "vit_corset5.png")


def sleeve():
    size = 1024
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    u, v = x / size, y / size
    base = np.array([128.0, 138.0, 152.0])
    lum = grain(size, 1.8, 9) + 4.0 * np.sin(x * 2 * np.pi / 9.0)
    out = np.zeros((size, size, 3))
    for c in range(3):
        out[:, :, c] = base[c] + lum * (1.0 - 0.05 * c)
    # wrap bands: diagonal darker stripes (reads as wound cloth)
    band = 0.5 + 0.5 * np.sin((u * 3.0 + v * 9.0) * 2 * np.pi)
    out *= (1 - 0.16 * np.clip(band - 0.55, 0, 1)[..., None] * 2)
    # cuff edge
    out *= (1 - 0.20 * np.clip(1 - np.abs(v - 1.0) / 0.04, 0, 1)[..., None])
    save(out, "vit_sleeve5.png")


def skin_face():
    size = 1024
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    # one warm family: skin slightly deeper, face matched (not washed)
    for name, base, seed in (("vit_skin5.png", (214, 172, 142), 11),
                             ("vit_face5.png", (219, 179, 150), 13)):
        tone = (np.sin(x * 2 * np.pi * 3 / size + 1.1) * 2.6
                + np.sin(y * 2 * np.pi * 2 / size + 0.4) * 2.2)
        lum = tone + grain(size, 1.1, seed)
        out = np.zeros((size, size, 3))
        for c in range(3):
            out[:, :, c] = base[c] + lum * (1.0 - 0.08 * c)
        if "face" in name:
            for cx in (430, 594):  # blush
                g = np.exp(-(((x - cx) / 80.0) ** 2 + ((y - 575) / 54.0) ** 2))
                out[:, :, 0] += 12.0 * g
                out[:, :, 2] -= 3.0 * g
            r = np.random.default_rng(515)  # sparse freckles
            freck = np.zeros((size, size))
            for _ in range(95):
                cx = r.normal(512, 70)
                cy = r.normal(552, 40)
                if 360 < cx < 664 and 470 < cy < 640:
                    freck[int(cy), int(cx)] = r.uniform(0.35, 0.75)
            freck = np.asarray(Image.fromarray(
                (freck * 255).astype(np.uint8)).filter(
                ImageFilter.GaussianBlur(1.6))).astype(np.float64) / 255.0
            out *= (1 - 0.12 * freck[..., None])
            lip = np.exp(-(((x - 512) / 44.0) ** 2 + ((y - 682) / 13.0) ** 2))
            out[:, :, 0] += 24.0 * lip
            out[:, :, 1] -= 11.0 * lip
            # nose bridge highlight + socket soft shadow
            nb = np.exp(-(((x - 512) / 26.0) ** 2 + ((y - 520) / 90.0) ** 2))
            out *= (1 + 0.05 * nb[..., None])
            for cx in (430, 594):
                sk = np.exp(-(((x - cx) / 62.0) ** 2 + ((y - 452) / 34.0) ** 2))
                out *= (1 - 0.07 * sk[..., None])
            sh = np.clip((y - 780) / 244.0, 0, 1) ** 2
            out *= (1 - 0.08 * sh[..., None])
        save(out, name)


def hair_shell5():
    size = 1024
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    u, v = x / size, y / size  # v: 0 top(crown) .. 1 tips in image
    # diagonal strand flow (side part sweep), strong separation
    s = x + 0.55 * y + 16.0 * np.sin(y * 2 * np.pi / 190.0
                                      + x * 2 * np.pi / 380.0)
    strand = (np.sin(s * 2 * np.pi / 4.2) * 0.55
              + np.sin(s * 2 * np.pi / 11.0 + 2.0) * 0.45)
    clump = (np.sin(u * 2 * np.pi * 9 + v * 5.0) * 0.5
             + np.sin(u * 2 * np.pi * 17 - v * 9.0 + 1.7) * 0.35)
    # dark part line near u~0.38 (part on -x) running crown->fringe
    part = np.exp(-(((u - 0.38 - 0.05 * v) / 0.012) ** 2)) \
        * np.clip(1 - v * 1.4, 0, 1)
    sheen = np.exp(-((v - 0.30) / 0.14) ** 2) * 0.42
    root = np.clip(1 - v * 3.0, 0, 1) * 0.25
    t = np.clip(0.36 + 0.34 * v + 0.20 * strand + 0.15 * clump
                + sheen - root - 0.55 * part, 0, 1)
    dark, mid, light = (74, 32, 15), (162, 78, 38), (228, 144, 88)
    out = np.zeros((size, size, 3))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    save(out, "vit_hair_shell5.png")


def hair_cards(dark, mid, light, seed, name, sweep_px=26.0):
    """Wide clumps, blunt solid tips (child AA anti-icicle)."""
    size = 512
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    s = (x - sweep_px * (y / size)
         + 5.0 * np.sin(y * 2 * np.pi / 150.0 + x * 2 * np.pi / 256.0))
    # clumps ~15px, 2px shadow gap
    phase = (s % 15.0) / 15.0
    gap = np.clip((np.abs(phase - 0.5) - 0.36) / 0.14, 0, 1)
    fine = 0.5 + 0.5 * np.sin(s * 2 * np.pi / 2.8)
    clump_id = np.floor(s / 15.0).astype(int) % 64
    clump_tone = r.uniform(0.78, 1.10, 64)[clump_id]
    v = y / size
    t = np.clip(0.30 + 0.46 * v + 0.07 * fine
                + 0.30 * np.exp(-((v - 0.34) / 0.16) ** 2), 0, 1)
    t = np.clip(t * clump_tone, 0, 1)
    out = np.zeros((size, size, 4))
    for c in range(3):
        lo = dark[c] + (mid[c] - dark[c]) * np.clip(t * 1.6, 0, 1)
        out[:, :, c] = lo + (light[c] - lo) * np.clip((t - 0.55) * 1.8, 0, 1)
    # alpha: solid to 88% length, then blunt cut (no needle taper);
    # gaps stay narrow all the way down
    tip = np.clip((1.0 - v) / 0.10, 0, 1)
    alpha = 255.0 * (1.0 - gap * 0.55) * np.clip(tip * 2.2, 0, 1)
    alpha = np.asarray(Image.fromarray(
        np.clip(alpha, 0, 255).astype(np.uint8)).filter(
        ImageFilter.GaussianBlur(0.7))).astype(np.float64)
    out[:, :, 3] = alpha
    save(out, name, "RGBA")


def tattoo():
    # soften existing line art toward brown, lower contrast
    im = Image.open(TEX + "vit_tattoo5.png").convert("RGBA")
    a = np.asarray(im).astype(np.float64)
    a[:, :, 0] = a[:, :, 0] * 0.75 + 62
    a[:, :, 1] = a[:, :, 1] * 0.75 + 44
    a[:, :, 2] = a[:, :, 2] * 0.75 + 34
    a[:, :, 3] *= 0.88
    # fade alpha at patch borders (no rectangular board edge)
    h, w = a.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    fade = np.clip(np.minimum(np.minimum(xx, w - xx) / (0.16 * w),
                              np.minimum(yy, h - yy) / (0.16 * h)), 0, 1)
    a[:, :, 3] *= fade
    save(a, "vit_tattoo5.png", "RGBA")


def main():
    tank()
    corset()
    sleeve()
    skin_face()
    hair_shell5()
    hair_cards((92, 42, 20), (176, 88, 44), (232, 148, 92),
               65, "vit_hair_cards5.png", sweep_px=34.0)
    hair_cards((24, 18, 14), (56, 43, 34), (96, 78, 62),
               66, "vit_hair_cards6.png")
    hair_cards((16, 13, 11), (40, 33, 27), (74, 63, 52),
               67, "vit_hair_cards7.png")
    hair_cards((32, 23, 17), (68, 51, 38), (112, 88, 68),
               68, "vit_hair_cards8.png")
    hair_cards((35, 26, 18), (76, 57, 41), (124, 98, 74),
               69, "vit_hair_cards9.png", sweep_px=30.0)
    tattoo()


if __name__ == "__main__":
    main()
