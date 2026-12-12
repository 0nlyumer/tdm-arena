# Original procedural weapon-skin textures for TDM Arena (no downloads,
# no ripped game art). Tileable 512px finishes: camo / gold / black-gold /
# crimson / glacier ice / dragon flame / violet nebula.
# Gun UVs are box-mapped world coords x6 (build_guns_v36.py), so one tile
# covers ~16.7 cm at uv1_scale 1; weapon_skins.gd scales per finish.
import os
import numpy as np
from PIL import Image, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures", "skins")
os.makedirs(OUT, exist_ok=True)
S = 512
Y, X = np.mgrid[0:S, 0:S].astype(np.float64) / S


def fbm(seed, octaves=5, base=3):
    """Tileable value noise: sum of integer-frequency sinusoids."""
    rng = np.random.default_rng(seed)
    out = np.zeros((S, S))
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        f = base * (2 ** o)
        for _ in range(6):
            fx = int(rng.integers(-f, f + 1))
            fy = int(rng.integers(-f, f + 1))
            if fx == 0 and fy == 0:
                fx = f
            ph = rng.uniform(0, 2 * np.pi)
            out += amp * np.sin(2 * np.pi * (fx * X + fy * Y) + ph)
            tot += amp
        amp *= 0.55
    out /= max(tot, 1e-6)
    return (out - out.min()) / max(out.max() - out.min(), 1e-6)


def save(name, rgb):
    img = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))
    img = img.filter(ImageFilter.GaussianBlur(0.6))
    img.save(os.path.join(OUT, name), quality=90)
    print(name)


def mix(a, b, t):
    a = np.array(a, dtype=np.float64)
    b = np.array(b, dtype=np.float64)
    return a[None, None, :] * (1 - t[..., None]) + b[None, None, :] * t[..., None]


def grain(rgb, seed, amt=7):
    rng = np.random.default_rng(seed)
    return rgb + rng.normal(0, amt, (S, S, 1))


def camo(name, palette, seed):
    n1, n2, n3 = fbm(seed, 5, 3), fbm(seed + 1, 5, 4), fbm(seed + 2, 4, 6)
    rgb = np.tile(np.array(palette[0], dtype=np.float64), (S, S, 1))
    rgb = np.where((n1 > 0.52)[..., None], np.array(palette[1], float), rgb)
    rgb = np.where((n2 > 0.58)[..., None], np.array(palette[2], float), rgb)
    rgb = np.where((n3 > 0.66)[..., None], np.array(palette[3], float), rgb)
    rgb = np.where((n1 < 0.30)[..., None], np.array(palette[4], float), rgb)
    # soft edge shading so blotches read painted, not flat vector
    rgb *= (0.92 + 0.16 * fbm(seed + 3, 6, 8))[..., None]
    save(name, grain(rgb, seed + 4, 6))


def brushed(seed, streak=26):
    n = fbm(seed, 4, 2)
    lines = 0.5 + 0.5 * np.sin(2 * np.pi * (streak * Y + 0.35 * n))
    fine = fbm(seed + 1, 6, 24)
    return 0.82 + 0.18 * lines * 0.5 + 0.14 * (fine - 0.5) + 0.10 * (n - 0.5)


def diamond(u, v):
    d = np.abs(((u + v) % 1.0) - 0.5) + np.abs(((u - v) % 1.0) - 0.5)
    return d


# --- camo pair ---
camo("skin_desert.jpg",
     [(176, 152, 108), (148, 122, 82), (198, 176, 132), (110, 88, 58), (128, 106, 72)], 101)
camo("skin_desert_accent.jpg",
     [(120, 100, 68), (98, 80, 52), (140, 118, 84), (74, 60, 40), (88, 72, 48)], 111)
camo("skin_jungle.jpg",
     [(74, 96, 58), (48, 70, 40), (104, 122, 70), (30, 44, 28), (88, 84, 52)], 121)
camo("skin_jungle_accent.jpg",
     [(44, 58, 36), (30, 44, 26), (62, 78, 46), (20, 30, 18), (54, 56, 36)], 131)

# --- midnight black + gold ---
b = brushed(201)
rgb = mix((16, 16, 20), (38, 38, 46), fbm(202, 5, 3)) * b[..., None]
chev = np.abs(((X * 3 + np.abs(Y - 0.5) * 1.6) % 1.0) - 0.5)
gold_line = np.clip(1.0 - np.abs(chev - 0.46) / 0.035, 0, 1)
rgb = mix(rgb.reshape(-1, 3)[0], (0, 0, 0), np.zeros((S, S)))  # noop keep shape
rgb = np.where((gold_line > 0.25)[..., None],
               np.array([212, 164, 62], float) * (0.75 + 0.45 * gold_line)[..., None], rgb)
save("skin_midnight_gold.jpg", grain(rgb, 203, 4))
b = brushed(211)
d = diamond(X * 4, Y * 4)
rgb = mix((150, 108, 34), (232, 186, 84), fbm(212, 4, 3)) * b[..., None]
rgb *= np.where(d > 0.92, 0.62, 1.0)[..., None]
rgb *= np.where(d < 0.14, 1.18, 1.0)[..., None]
save("skin_midnight_gold_accent.jpg", grain(rgb, 213, 4))

# --- royal gold ---
b = brushed(221)
rgb = mix((168, 118, 36), (244, 200, 96), fbm(222, 4, 2)) * b[..., None]
d = diamond(X * 5, Y * 5)
rgb *= np.where(d > 0.94, 0.66, 1.0)[..., None]
rgb *= np.where(d < 0.10, 1.22, 1.0)[..., None]
save("skin_royal_gold.jpg", grain(rgb, 223, 4))
b = brushed(231)
rgb = mix((196, 144, 52), (255, 222, 130), fbm(232, 4, 2)) * b[..., None]
save("skin_royal_gold_accent.jpg", grain(rgb, 233, 4))

# --- crimson carbon ---
weave = (((X * 42).astype(int) + (Y * 42).astype(int)) % 2).astype(float)
diag = 0.5 + 0.5 * np.sin(2 * np.pi * (X * 21 + Y * 21))
smoke = fbm(302, 5, 3)
rgb = mix((96, 10, 16), (178, 24, 32), smoke)
rgb *= (0.78 + 0.30 * weave * diag + 0.10 * (1 - weave))[..., None]
rgb = np.where((smoke < 0.24)[..., None], np.array([22, 8, 10], float), rgb)
save("skin_crimson.jpg", grain(rgb, 303, 5))
rgb = mix((18, 16, 20), (44, 40, 48), smoke)
rgb *= (0.80 + 0.28 * weave * diag)[..., None]
edge = np.clip(1.0 - np.abs(smoke - 0.30) / 0.05, 0, 1)
rgb = np.where((edge > 0.3)[..., None], np.array([190, 30, 38], float), rgb)
save("skin_crimson_accent.jpg", grain(rgb, 313, 5))

# --- glacier ice (toroidal voronoi facets + cracks) ---
def voronoi(seed, n=90):
    rng = np.random.default_rng(seed)
    pts = rng.uniform(0, 1, (n, 2))
    f1 = np.full((S, S), 9.0)
    f2 = np.full((S, S), 9.0)
    cell = np.zeros((S, S), int)
    for i, (px, py) in enumerate(pts):
        dx = np.abs(X - px); dx = np.minimum(dx, 1 - dx)
        dy = np.abs(Y - py); dy = np.minimum(dy, 1 - dy)
        dist = np.sqrt(dx * dx + dy * dy)
        closer = dist < f1
        f2 = np.where(closer, f1, np.minimum(f2, dist))
        cell = np.where(closer, i, cell)
        f1 = np.where(closer, dist, f1)
    return f1, f2, cell

f1, f2, cell = voronoi(401)
rng = np.random.default_rng(402)
shade = rng.uniform(0.72, 1.08, 90)[cell]
rgb = mix((86, 150, 205), (196, 232, 248), fbm(403, 5, 3)) * shade[..., None]
crack = np.clip(1.0 - (f2 - f1) / 0.012, 0, 1)
rgb = np.where((crack > 0.35)[..., None],
               np.array([240, 252, 255], float), rgb)
deep = np.clip(1.0 - (f2 - f1) / 0.045, 0, 1) * 0.35
rgb = rgb * (1 - deep[..., None]) + np.array([30, 80, 150], float) * deep[..., None]
save("skin_glacier.jpg", grain(rgb, 404, 4))
rgb2 = mix((24, 66, 128), (84, 150, 214), fbm(413, 5, 3)) * shade[..., None]
rgb2 = np.where((crack > 0.35)[..., None], np.array([200, 238, 255], float), rgb2)
save("skin_glacier_accent.jpg", grain(rgb2, 414, 4))
emis = np.zeros((S, S, 3))
emis[..., 0] = crack * 40; emis[..., 1] = crack * 140; emis[..., 2] = crack * 190
save("skin_glacier_emissive.jpg", emis)

# --- dragon flame: black scales + flame tongues ---
scale = diamond(X * 9, Y * 9)
rgb = mix((14, 12, 14), (40, 34, 36), fbm(501, 5, 4))
rgb *= np.where(scale > 0.90, 0.55, 1.0)[..., None]
warp = fbm(502, 5, 3)
tongue = np.sin(2 * np.pi * (X * 2.0 + 0.55 * warp) + 3.0 * Y) * 0.5 + 0.5
flame = np.clip((tongue * 0.55 + fbm(503, 5, 4) * 0.65 - 0.62) * 3.2, 0, 1)
flame = np.maximum(flame, np.clip((fbm(504, 4, 2) - 0.68) * 3.0, 0, 1) * 0.8)
fire = mix((120, 16, 8), (232, 84, 16), np.clip(flame * 1.6, 0, 1))
fire = np.where((flame > 0.72)[..., None], np.array([255, 196, 64], float), fire)
rgb = np.where((flame > 0.06)[..., None], fire, rgb)
save("skin_dragon_flame.jpg", grain(rgb, 505, 5))
rgb2 = mix((52, 10, 10), (128, 24, 16), fbm(512, 5, 3))
rgb2 *= np.where(scale > 0.90, 0.6, 1.0)[..., None]
rgb2 = np.where((flame > 0.35)[..., None], fire, rgb2)
save("skin_dragon_flame_accent.jpg", grain(rgb2, 513, 5))
emis = np.zeros((S, S, 3))
hot = np.clip(flame - 0.05, 0, 1)
emis[..., 0] = hot * 255; emis[..., 1] = hot * hot * 130; emis[..., 2] = hot ** 3 * 36
save("skin_dragon_flame_emissive.jpg", emis)

# --- violet nebula ---
neb = fbm(601, 5, 2)
rgb = mix((26, 14, 52), (96, 44, 158), neb)
rgb = np.where((fbm(602, 5, 3) > 0.62)[..., None],
               np.array([150, 70, 200], float), rgb)
rgb *= (0.85 + 0.3 * fbm(603, 6, 10))[..., None]
rng = np.random.default_rng(604)
stars = (rng.random((S, S)) > 0.9985).astype(float)
rgb += stars[..., None] * np.array([220, 220, 255], float)
save("skin_violet.jpg", grain(rgb, 605, 5))
b = brushed(611)
rgb = mix((58, 30, 104), (132, 76, 196), fbm(612, 4, 3)) * b[..., None]
save("skin_violet_accent.jpg", grain(rgb, 613, 4))
emis = np.zeros((S, S, 3))
glow = np.clip(neb - 0.55, 0, 1)
emis[..., 0] = glow * 90; emis[..., 1] = glow * 30; emis[..., 2] = glow * 160
emis += stars[..., None] * np.array([160, 160, 220], float)
save("skin_violet_emissive.jpg", emis)
print("done", len(os.listdir(OUT)))

# --- realistic finish pass: wear / scratches / grime / engraving -------
# Applied over every main+accent albedo above. Also emits one shared
# roughness + normal map per finish (scratches/engraving catch light).
from PIL import ImageDraw

FINISH_SEED = {"desert": 701, "jungle": 711, "midnight_gold": 721,
               "royal_gold": 731, "crimson": 741, "glacier": 751,
               "dragon_flame": 761, "violet": 771}
ENGRAVED = {"midnight_gold", "royal_gold", "crimson", "violet"}


def _wrap_line(d, p0, p1, fill, width=1):
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            d.line([(p0[0] + ox, p0[1] + oy), (p1[0] + ox, p1[1] + oy)],
                   fill=fill, width=width)


def finish_pass(finish, seed):
    rng = np.random.default_rng(seed)
    # shared height field: scratches + engraving + pitting
    height = np.full((S, S), 128.0)
    himg = Image.fromarray(height.astype(np.uint8)).convert("L")
    hd = ImageDraw.Draw(himg)
    scratches = []
    for _ in range(135):  # child AF: wear read barhaya
        cx, cy = rng.uniform(0, S, 2)
        ang = rng.uniform(0, np.pi)
        ln = rng.uniform(22, 165)
        p0 = (cx - np.cos(ang) * ln / 2, cy - np.sin(ang) * ln / 2)
        p1 = (cx + np.cos(ang) * ln / 2, cy + np.sin(ang) * ln / 2)
        scratches.append((p0, p1, rng.uniform(0.25, 1.0)))
        _wrap_line(hd, p0, p1, 70, 1)
    if finish in ENGRAVED:
        # fine diamond engraving lattice cut into the height field
        for k in range(-S, S * 2, 42):
            _wrap_line(hd, (k, 0), (k + S, S), 92, 1)
            _wrap_line(hd, (k + S, 0), (k, S), 92, 1)
    height = np.asarray(himg).astype(np.float64)
    height += (fbm(seed + 1, 6, 18) - 0.5) * 26  # pitting / cast texture
    # normal map from height (Sobel, wrapped)
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) / 255.0 * 2.7
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) / 255.0 * 2.7
    nz = np.ones_like(gx)
    norm = np.sqrt(gx * gx + gy * gy + nz * nz)
    nmap = np.stack([(-gx / norm * 0.5 + 0.5), (gy / norm * 0.5 + 0.5),
                     (nz / norm * 0.5 + 0.5)], -1) * 255
    Image.fromarray(nmap.astype(np.uint8)).save(
        os.path.join(OUT, "skin_%s_normal.png" % finish))
    # roughness: worn/scratch areas polish smoother (darker = smoother
    # once multiplied), grime patches rougher
    rough = 205 + (fbm(seed + 2, 5, 6) - 0.5) * 70
    rough = np.where(height < 105, rough - 85, rough)
    rough = np.clip(rough, 60, 255)
    Image.fromarray(np.repeat(rough[..., None], 3, 2).astype(np.uint8)).save(
        os.path.join(OUT, "skin_%s_rough.jpg" % finish), quality=90)
    # albedo wear overlay on main + accent
    grime = np.clip((fbm(seed + 3, 5, 3) - 0.58) * 2.4, 0, 1)
    chips = (fbm(seed + 4, 6, 26) > 0.815) & (rng.random((S, S)) > 0.32)
    for suffix in ("", "_accent"):
        path = os.path.join(OUT, "skin_%s%s.jpg" % (finish, suffix))
        rgb = np.asarray(Image.open(path)).astype(np.float64)
        rgb *= (1 - grime[..., None] * 0.34)              # oil/grime
        rgb = np.where(chips[..., None],
                       np.array([188, 192, 198], float), rgb)  # bare metal chips
        img = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))
        d = ImageDraw.Draw(img, "RGBA")
        for p0, p1, a in scratches:  # bright scratch core + dark edge
            _wrap_line(d, (p0[0], p0[1] + 1), (p1[0], p1[1] + 1),
                       (10, 10, 12, int(90 * a)), 1)
            _wrap_line(d, p0, p1, (215, 220, 226, int(190 * a)), 1)
        img.save(path, quality=90)
    print("finish", finish)


for _fin, _seed in FINISH_SEED.items():
    finish_pass(_fin, _seed)
