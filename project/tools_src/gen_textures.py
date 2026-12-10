#!/usr/bin/env python3
"""Generate original procedural PBR-ish textures for Depot Yard (no external assets).
Output: project/assets/textures/*.png  (albedo + tangent-space normal maps, 512px).
Re-run: python3 tools_src/gen_textures.py   (needs Pillow + numpy)
All art is generated here from noise/shapes -> original, no licence encumbrance.
Metal/container albedos are near-white/grey so material albedo_color tints them.
"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures")
os.makedirs(OUT, exist_ok=True)
S = 512
rng = np.random.default_rng(20261211)

def font(size, bold=True):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
              "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def fbm(size=S, octaves=(4, 8, 16, 32, 64), weights=None, seed=0):
    """Tileable value-noise fbm in [0,1]."""
    r = np.random.default_rng(seed)
    weights = weights or [1.0 / (i + 1) for i in range(len(octaves))]
    acc = np.zeros((size, size), np.float32); tot = 0.0
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    for n, w in zip(octaves, weights):
        grid = r.random((n, n)).astype(np.float32)
        gx, gy = xx / size * n, yy / size * n
        x0, y0 = np.floor(gx).astype(int) % n, np.floor(gy).astype(int) % n
        x1, y1 = (x0 + 1) % n, (y0 + 1) % n
        fx, fy = gx - np.floor(gx), gy - np.floor(gy)
        fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
        v = (grid[y0, x0] * (1 - fx) * (1 - fy) + grid[y0, x1] * fx * (1 - fy) +
             grid[y1, x0] * (1 - fx) * fy + grid[y1, x1] * fx * fy)
        acc += v * w; tot += w
    acc /= tot
    return (acc - acc.min()) / max(1e-6, acc.max() - acc.min())

def grain(size=S, seed=1):
    return np.random.default_rng(seed).random((size, size)).astype(np.float32)

def save(name, arr):
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    img.save(os.path.join(OUT, name))
    print("wrote", name, img.size)

def save_img(name, img):
    img.save(os.path.join(OUT, name)); print("wrote", name, img.size)

def normal_from_height(h, strength=2.0, name=None):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength
    n = np.dstack([-dx, dy, np.ones_like(h)])  # Godot/OpenGL Y+
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    if name:
        save(name, (n * 0.5 + 0.5) * 255)
    return n

def shade(base_rgb, lum):
    """base colour (0..1 tuple) modulated by luminance array."""
    return np.dstack([np.full_like(lum, c) * lum for c in base_rgb]) * 255

def streaks(size=S, count=26, seed=7, vertical=True):
    """Rust/grime streak alpha running down from random points."""
    r = np.random.default_rng(seed)
    a = np.zeros((size, size), np.float32)
    for _ in range(count):
        x = r.integers(0, size); y0 = r.integers(0, size // 2)
        length = r.integers(size // 5, size); w = r.integers(2, 9)
        fall = np.linspace(1, 0, length, dtype=np.float32) ** 1.6
        for dx in range(-w, w + 1):
            xx = (x + dx) % size
            prof = fall * (1 - abs(dx) / (w + 1)) * r.uniform(0.25, 0.8)
            ys = (y0 + np.arange(length)) % size
            a[ys, xx] = np.maximum(a[ys, xx], prof)
    return a

def blend(base, colour, alpha):
    out = base.copy()
    for i, c in enumerate(colour):
        out[..., i] = out[..., i] * (1 - alpha) + c * 255 * alpha
    return out

# ---------------------------------------------------------------- concrete
n1, n2, g = fbm(seed=11), fbm(octaves=(32, 64, 128), seed=12), grain(seed=13)
lum = 0.72 + 0.38 * n1 + 0.16 * (n2 - 0.5) + 0.10 * (g - 0.5)
img = shade((0.62, 0.60, 0.56), lum)
img = blend(img, (0.42, 0.40, 0.36), np.clip((fbm(seed=14) - 0.62) * 2.2, 0, 0.55))  # stains
# expansion joints (tile = 2 slabs) + cracks
h = n2 * 0.5 + g * 0.2
for p in (0, S // 2):
    img[p:p + 3, :] *= 0.55; img[:, p:p + 3] *= 0.55
    h[p:p + 3, :] -= 0.6; h[:, p:p + 3] -= 0.6
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil)
r = np.random.default_rng(15)
for _ in range(7):  # hairline cracks
    x, y = r.integers(0, S, 2); pts = [(x, y)]
    for _ in range(14):
        x += r.integers(-26, 27); y += r.integers(-8, 26); pts.append((x, y))
    d.line(pts, fill=(70, 68, 62), width=1)
save_img("concrete.png", pil)
normal_from_height(h, 1.6, "concrete_n.png")

# ---------------------------------------------------------------- asphalt
n1, g = fbm(seed=21), grain(seed=22)
lum = 0.55 + 0.5 * n1 + 0.35 * (g - 0.5)
speck = (grain(seed=23) > 0.93).astype(np.float32) * 0.5 + (grain(seed=24) < 0.05) * -0.3
img = shade((0.30, 0.30, 0.31), lum + speck)
img = blend(img, (0.16, 0.16, 0.17), np.clip((fbm(seed=25) - 0.6) * 2.0, 0, 0.6))  # tar patches
save("asphalt.png", img)
normal_from_height(g * 0.6 + n1 * 0.4, 1.2, "asphalt_n.png")

# ---------------------------------------------------------------- dirt/grass apron
n1, n2, g = fbm(seed=31), fbm(octaves=(16, 32, 64, 128), seed=32), grain(seed=33)
img = shade((0.42, 0.38, 0.26), 0.7 + 0.5 * n1 + 0.15 * (g - 0.5))
img = blend(img, (0.30, 0.38, 0.20), np.clip((n2 - 0.45) * 1.8, 0, 0.75))  # scrub grass
save("dirt.png", img)
normal_from_height(n2, 1.0, "dirt_n.png")

# ---------------------------------------------------------------- corrugated metal (tintable)
x = np.arange(S, dtype=np.float32)
rib = 0.5 + 0.5 * np.sin(x / S * math.pi * 2 * 8)          # 8 ribs per tile
rib_sharp = np.clip(rib * 1.4 - 0.2, 0, 1)
lum = 0.74 + 0.34 * rib_sharp
lum = np.tile(lum, (S, 1)) * (0.88 + 0.24 * fbm(seed=41))
img = shade((0.92, 0.93, 0.94), lum)
img = blend(img, (0.52, 0.36, 0.24), streaks(seed=42, count=14) * 0.20)          # rust weep
img = blend(img, (0.35, 0.33, 0.30), np.clip((fbm(seed=43) - 0.66) * 2.4, 0, 0.5))
for p in (0, S // 2):  # horizontal panel seam + rivets
    img[p:p + 3, :] *= 0.6
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil)
for yy in (10, S // 2 + 10):
    for xx in range(16, S, 64):
        d.ellipse([xx - 3, yy - 3, xx + 3, yy + 3], fill=(120, 122, 124), outline=(70, 70, 72))
save_img("corrugated.png", pil)
normal_from_height(np.tile(rib_sharp, (S, 1)) + fbm(seed=44) * 0.08, 2.6, "corrugated_n.png")

# ---------------------------------------------------------------- container side (tintable)
img = np.array(Image.open(os.path.join(OUT, "corrugated.png"))).astype(np.float32)
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
d.rectangle([0, 0, S, 26], fill=(0, 0, 0, 70))            # top rail shadow
d.rectangle([0, S - 34, S, S], fill=(0, 0, 0, 90))        # bottom rail
d.rectangle([0, S - 34, S, S - 30], fill=(255, 255, 255, 60))
d.text((28, 52), "DY", font=font(40), fill=(255, 255, 255, 150))
d.text((30, 104), "0427", font=font(28), fill=(255, 255, 255, 120))
d.text((30, S - 92), "MAX 30480", font=font(24), fill=(255, 255, 255, 105))
save_img("container_side.png", pil)
# reuse corrugated normal as container normal (same rib pitch)
save_img("container_side_n.png", Image.open(os.path.join(OUT, "corrugated_n.png")))

# ---------------------------------------------------------------- container door (tintable)
base = np.array(Image.open(os.path.join(OUT, "corrugated.png"))).astype(np.float32)
pil = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
d.rectangle([S // 2 - 3, 0, S // 2 + 3, S], fill=(0, 0, 0, 130))       # centre split
for xx in (70, 190, S - 190, S - 70):                                    # locking rods
    d.rectangle([xx - 7, 8, xx + 7, S - 8], fill=(235, 238, 240, 255), outline=(60, 62, 64, 255))
    for yy in (60, S // 2, S - 70):
        d.rectangle([xx - 16, yy - 10, xx + 16, yy + 10], fill=(90, 92, 95, 255))
    d.rectangle([xx - 26, S // 2 + 46, xx + 26, S // 2 + 58], fill=(70, 72, 75, 255))  # handle
d.rectangle([0, 0, S, 22], fill=(0, 0, 0, 80)); d.rectangle([0, S - 26, S, S], fill=(0, 0, 0, 100))
save_img("container_door.png", pil)

# ---------------------------------------------------------------- warehouse wall panels
n1 = fbm(seed=51)
lum = 0.78 + 0.34 * n1
img = shade((0.72, 0.74, 0.75), lum)
img = blend(img, (0.40, 0.42, 0.40), np.clip((np.arange(S)[:, None] / S - 0.72) * 2.6, 0, 0.55)
            * np.ones((1, S)))                                            # grime at base
img = blend(img, (0.48, 0.28, 0.16), streaks(seed=52, count=16) * 0.4)
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
for xx in range(0, S + 1, S // 4):                                        # panel seams
    d.line([(xx, 0), (xx, S)], fill=(0, 0, 0, 90), width=3)
    d.line([(xx + 3, 0), (xx + 3, S)], fill=(255, 255, 255, 45), width=2)
d.rectangle([0, int(S * 0.30), S, int(S * 0.38)], fill=(38, 84, 120, 90))  # faded blue band
for xx in range(20, S, 128):
    for yy in (18, S - 24):
        d.ellipse([xx - 3, yy - 3, xx + 3, yy + 3], fill=(110, 112, 114, 255))
save_img("warehouse_wall.png", pil)
h = np.zeros((S, S), np.float32)
for xx in range(0, S, S // 4):
    h[:, xx:xx + 3] -= 0.8
normal_from_height(h + n1 * 0.15, 1.8, "warehouse_wall_n.png")

# ---------------------------------------------------------------- concrete block wall
n1, g = fbm(seed=61), grain(seed=62)
img = shade((0.66, 0.64, 0.60), 0.74 + 0.4 * n1 + 0.12 * (g - 0.5))
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
bh, bw = S // 6, S // 3
h = n1 * 0.3
for row in range(7):
    y = row * bh
    d.line([(0, y), (S, y)], fill=(52, 50, 46, 200), width=4); h[max(0, y - 2):y + 2, :] -= 0.7
    off = (bw // 2) if row % 2 else 0
    for xx in range(-1, 4):
        x = xx * bw + off
        d.line([(x, y), (x, y + bh)], fill=(52, 50, 46, 200), width=4)
        if 0 <= x < S:
            h[y:y + bh, max(0, x - 2):x + 2] -= 0.7
img2 = blend(np.array(pil).astype(np.float32), (0.36, 0.38, 0.30),
             np.clip((fbm(seed=63) - 0.64) * 2.2, 0, 0.45))              # moss/damp
save("block_wall.png", img2)
normal_from_height(h, 1.8, "block_wall_n.png")

# ---------------------------------------------------------------- wood planks / crate
def wood(seed, base=(0.58, 0.44, 0.29), planks=5):
    n1 = fbm(octaves=(8, 32, 128), seed=seed)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    rings = 0.5 + 0.5 * np.sin((yy * 0.55 + n1 * 46) * 0.9)               # grain along x
    lum = 0.72 + 0.34 * rings * 0.5 + 0.30 * n1
    img = shade(base, lum)
    pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
    ph = S // planks
    h = rings * 0.25
    rr = np.random.default_rng(seed + 1)
    for i in range(planks + 1):
        y = i * ph
        d.line([(0, y), (S, y)], fill=(40, 28, 16, 220), width=4)
        if 0 <= y < S:
            h[max(0, y - 2):y + 2, :] -= 0.6
    for _ in range(6):                                                     # knots
        kx, ky = rr.integers(30, S - 30, 2)
        for rad in (11, 7, 3):
            d.ellipse([kx - rad, ky - rad // 2, kx + rad, ky + rad // 2],
                      outline=(70, 48, 26, 200), width=2)
    return pil, h

pil, h = wood(71)
save_img("wood_plank.png", pil)
normal_from_height(h, 1.4, "wood_plank_n.png")

pil, h = wood(81, base=(0.62, 0.48, 0.31), planks=4)
d = ImageDraw.Draw(pil, "RGBA")
bw_ = 52
for rect in [(0, 0, S, bw_), (0, S - bw_, S, S), (0, 0, bw_, S), (S - bw_, 0, S, S)]:
    d.rectangle(rect, fill=(146, 108, 66, 255), outline=(58, 40, 20, 255), width=4)
d.line([(bw_, bw_), (S - bw_, S - bw_)], fill=(146, 108, 66, 255), width=bw_ - 8)
d.line([(bw_, bw_), (S - bw_, S - bw_)], fill=(58, 40, 20, 255), width=3)
for cx, cy in [(26, 26), (S - 26, 26), (26, S - 26), (S - 26, S - 26), (S // 2, 26), (S // 2, S - 26)]:
    d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=(80, 80, 84, 255), outline=(40, 40, 42, 255))
d.text((S // 2, S // 2 - 92), "DEPOT", font=font(40), fill=(52, 38, 22, 190), anchor="mm")
save_img("wood_crate.png", pil)
normal_from_height(h + 0.2, 1.5, "wood_crate_n.png")

# ---------------------------------------------------------------- roof standing-seam metal
x = np.arange(S, dtype=np.float32)
seam = np.exp(-((x % 64) - 32) ** 2 / 18.0)
lum = np.tile(0.70 + 0.22 * seam, (S, 1)) * (0.9 + 0.2 * fbm(seed=91))
img = shade((0.46, 0.47, 0.49), lum)
img = blend(img, (0.50, 0.30, 0.17), streaks(seed=92, count=12) * 0.35)
save("roof_metal.png", img)
normal_from_height(np.tile(seam, (S, 1)), 2.0, "roof_metal_n.png")

# ---------------------------------------------------------------- sandbag fabric (tintable)
n1, g = fbm(octaves=(16, 64, 128), seed=101), grain(seed=102)
weave = 0.5 + 0.5 * np.sin(np.arange(S)[:, None] * 2.4) * np.sin(np.arange(S)[None, :] * 2.4)
img = shade((0.80, 0.78, 0.70), 0.74 + 0.34 * n1 + 0.10 * weave + 0.08 * (g - 0.5))
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
for yy in (S // 4, S // 2, 3 * S // 4):
    for xx in range(0, S, 18):
        d.line([(xx, yy), (xx + 9, yy)], fill=(90, 84, 66, 170), width=3)
save_img("sandbag.png", pil)
normal_from_height(weave * 0.3 + n1 * 0.3, 1.2, "sandbag_n.png")

# ---------------------------------------------------------------- barrel (tintable)
lum = np.ones((S, S), np.float32) * (0.86 + 0.24 * fbm(seed=111))
for cy in (0.16, 0.5, 0.84):                                               # rolled ribs
    lum += np.exp(-((np.arange(S)[:, None] / S - cy) ** 2) / 0.0006) * 0.35
    lum -= np.exp(-((np.arange(S)[:, None] / S - cy - 0.035) ** 2) / 0.0006) * 0.16
img = shade((0.90, 0.91, 0.92), lum)
img = blend(img, (0.52, 0.36, 0.24), streaks(seed=112, count=10) * 0.22)
pil = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
d.rectangle([0, int(S * 0.60), S, int(S * 0.68)], fill=(255, 255, 255, 120))
d.text((S // 2, int(S * 0.64)), "DY FUEL", font=font(34), fill=(30, 30, 32, 200), anchor="mm")
save_img("barrel.png", pil)
normal_from_height(lum, 1.6, "barrel_n.png")

# ---------------------------------------------------------------- hazard stripes (tileable)
yy, xx = np.mgrid[0:256, 0:256]
stripe = (((xx + yy) // 32) % 2).astype(np.float32)
img = shade((0.92, 0.72, 0.10), 0.82 + 0.3 * fbm(256, seed=121))
img = blend(img, (0.10, 0.10, 0.11), stripe)
save("hazard.png", img)

# ---------------------------------------------------------------- chain-link (alpha)
img = Image.new("RGBA", (256, 256), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
for i in range(-8, 17):
    d.line([(i * 32, 0), (i * 32 + 256, 256)], fill=(190, 196, 200, 255), width=3)
    d.line([(i * 32 + 256, 0), (i * 32, 256)], fill=(160, 166, 170, 255), width=3)
save_img("chainlink.png", img)

# ---------------------------------------------------------------- window unit
pil = Image.new("RGB", (256, 256), (28, 34, 40)); d = ImageDraw.Draw(pil, "RGBA")
grad = np.linspace(0, 1, 256, dtype=np.float32)
arr = np.dstack([np.tile(0.16 + 0.30 * (1 - grad)[:, None], (1, 256)),
                 np.tile(0.24 + 0.34 * (1 - grad)[:, None], (1, 256)),
                 np.tile(0.32 + 0.36 * (1 - grad)[:, None], (1, 256))]) * 255
pil = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(pil, "RGBA")
d.polygon([(0, 256), (110, 0), (190, 0), (80, 256)], fill=(255, 255, 255, 42))  # sky sheen
d.rectangle([0, 0, 255, 255], outline=(52, 56, 60, 255), width=18)
d.line([(128, 0), (128, 256)], fill=(52, 56, 60, 255), width=12)
d.line([(0, 128), (256, 128)], fill=(52, 56, 60, 255), width=12)
save_img("window.png", pil)

# ---------------------------------------------------------------- poster (original)
pil = Image.new("RGB", (256, 384), (24, 38, 52)); d = ImageDraw.Draw(pil, "RGBA")
d.rectangle([0, 0, 256, 384], outline=(232, 176, 32), width=10)
d.ellipse([58, 36, 198, 176], fill=(232, 176, 32))
d.polygon([(128, 56), (104, 140), (152, 140)], fill=(24, 38, 52))          # chevron/star-ish mark
d.rectangle([118, 128, 138, 162], fill=(24, 38, 52))
d.text((128, 216), "TRAIN HARD", font=font(34), fill=(255, 255, 255), anchor="mm")
d.text((128, 262), "DEPOT YARD", font=font(30), fill=(232, 176, 32), anchor="mm")
d.text((128, 308), "4 v 4  ARENA", font=font(24), fill=(200, 210, 220), anchor="mm")
d.rectangle([28, 338, 228, 348], fill=(232, 176, 32))
save_img("poster.png", pil)

# ---------------------------------------------------------------- FX sprites + cloud
def radial(size, power=2.0):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    dist = np.sqrt(((xx - size / 2) / (size / 2)) ** 2 + ((yy - size / 2) / (size / 2)) ** 2)
    return np.clip(1 - dist, 0, 1) ** power

a = radial(128, 1.6)
save("fx_soft.png", np.dstack([np.full_like(a, 255)] * 3 + [a * 255]))

size = 256
yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
ang = np.arctan2(yy - size / 2, xx - size / 2)
dist = np.sqrt(((xx - size / 2) / (size / 2)) ** 2 + ((yy - size / 2) / (size / 2)) ** 2)
spikes = np.clip(np.cos(ang * 4), 0, 1) ** 6 * 0.9 + np.clip(np.cos(ang * 4 + math.pi / 4), 0, 1) ** 10 * 0.5
a = np.clip(np.clip(1 - dist, 0, 1) ** 1.4 + spikes * np.clip(1 - dist, 0, 1) ** 2.2, 0, 1)
rgb = np.dstack([np.ones_like(a), 0.82 - 0.25 * dist, 0.45 - 0.35 * dist]) * 255
save("fx_flash.png", np.dstack([rgb, a * 255]))

n1 = fbm(256, octaves=(4, 8, 16, 32), seed=131)
a = np.clip(radial(256, 1.1) * (0.35 + 1.1 * n1), 0, 1)
save("fx_smoke.png", np.dstack([np.full_like(a, 235)] * 3 + [a * 255]))

# cloud: wide soft billow, alpha (union of soft blobs, no rectangle edge)
W, H = 512, 256
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
a = np.zeros((H, W), np.float32)
crng = np.random.default_rng(141)
for _ in range(26):
    cx, cy = crng.normal(W / 2, W * 0.20), crng.normal(H / 2, H * 0.13)
    rx, ry = crng.uniform(46, 110), crng.uniform(20, 44)
    d2 = ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
    a = np.maximum(a, np.clip(1 - d2, 0, 1) ** 1.5 * crng.uniform(0.5, 0.95))
n1 = fbm(W, octaves=(8, 16, 32, 64), seed=142)[:H, :]
a = np.clip(a * (0.55 + 0.75 * n1), 0, 1)
shade_c = 0.84 + 0.16 * (1 - yy / H)
cloud_img = Image.fromarray(np.clip(np.dstack(
    [np.full_like(a, 255) * shade_c] * 3 + [a * 225]), 0, 255).astype(np.uint8))
save_img("cloud.png", cloud_img.filter(ImageFilter.GaussianBlur(6)))

# traffic cone: orange with reflective white band (v: top of texture = cone tip)
pil = Image.new("RGB", (128, 256), (216, 92, 28)); d = ImageDraw.Draw(pil, "RGBA")
d.rectangle([0, 96, 128, 150], fill=(238, 240, 242))
d.rectangle([0, 226, 128, 256], fill=(150, 58, 18))
for _ in range(160):
    x, y = rng.integers(0, 128), rng.integers(0, 256)
    d.point((x, y), fill=(90, 60, 40, 120))
save_img("cone.png", pil)

print("done ->", os.path.abspath(OUT))
