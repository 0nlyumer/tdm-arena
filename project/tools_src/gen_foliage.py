#!/usr/bin/env python3
"""v1.3.0 tree foliage alpha cards (original, procedural).

Two 512x512 cluster sprites used on crossed MultiMesh quads:
  foliage_pine.png  - layered conifer silhouette (wide skirt, pointed top)
  foliage_round.png - broadleaf canopy blob
Each is thousands of small leaf ellipses with a dark core, mid body and
sun-lit rim, so alpha-scissor cards read as foliage instead of flat cones.
Deterministic seeds; rerun to regenerate identical output.
"""
import math
import random
from PIL import Image, ImageDraw

OUT = "assets/textures/"


def leaf(draw, x, y, r, rng, tone):
    """One leaf cluster dab: elongated ellipse, tone 0=dark .. 1=sunlit."""
    ang = rng.uniform(0, math.pi)
    w = r * rng.uniform(0.45, 0.75)
    pts = []
    for k in range(8):
        a = k / 8.0 * math.tau
        px = math.cos(a) * r
        py = math.sin(a) * w
        pts.append((x + px * math.cos(ang) - py * math.sin(ang),
                    y + px * math.sin(ang) + py * math.cos(ang)))
    # deep green -> yellow-green ramp
    dark = (13, 27, 13)
    mid = (29, 51, 25)
    lite = (66, 90, 41)
    if tone < 0.5:
        t = tone * 2.0
        col = tuple(int(dark[i] + (mid[i] - dark[i]) * t) for i in range(3))
    else:
        t = (tone - 0.5) * 2.0
        col = tuple(int(mid[i] + (lite[i] - mid[i]) * t) for i in range(3))
    jitter = rng.randint(-9, 9)
    col = tuple(max(0, min(255, c + jitter)) for c in col) + (255,)
    draw.polygon(pts, fill=col)


def pine(path):
    rng = random.Random(1301)
    img = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # silhouette: half-width profile from top (y=18) to skirt (y=500)
    def half_w(y):
        t = (y - 18) / 482.0
        return 14 + 218 * (t ** 1.25)
    # dark core first, then mid, then lit rim (top-left light)
    for layer, (count, rmin, rmax) in enumerate(
            [(2600, 13, 24), (2400, 10, 19), (1500, 7, 14)]):
        for _ in range(count):
            y = 18 + 482 * (rng.random() ** 0.82)
            hw = half_w(y)
            # denser toward centre, ragged edge
            xoff = (rng.random() * 2 - 1)
            xoff = math.copysign(abs(xoff) ** 0.72, xoff) * hw
            x = 256 + xoff
            edge = abs(xoff) / max(hw, 1.0)
            if edge > 0.78 and rng.random() < (edge - 0.78) * 2.6:
                continue  # ragged silhouette holes
            if layer == 2 and math.sin(y * 0.055) > 0.86:
                continue  # branch-layer shadow bands
            tone = 0.12 + 0.55 * (1.0 - y / 512.0) + 0.30 * edge
            tone += 0.10 if xoff < 0 else -0.04  # sun from the left
            if layer == 0:
                tone *= 0.45
            elif layer == 2:
                tone = min(1.0, tone + 0.22)
            leaf(d, x, y, rng.uniform(rmin, rmax), rng,
                 max(0.0, min(1.0, tone + rng.uniform(-0.1, 0.1))))
    # drooping skirt tips
    for _ in range(260):
        x = 256 + rng.uniform(-225, 225)
        y = rng.uniform(468, 508)
        leaf(d, x, y, rng.uniform(7, 13), rng, rng.uniform(0.05, 0.3))
    img.save(path)


def round_canopy(path):
    rng = random.Random(1302)
    img = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # three overlapping lobes
    lobes = [(256, 235, 205, 185), (150, 320, 130, 115), (365, 320, 130, 115),
             (256, 130, 140, 110)]
    for layer, (count, rmin, rmax) in enumerate(
            [(2800, 13, 24), (2500, 10, 19), (1600, 7, 14)]):
        for _ in range(count):
            cx, cy, rx, ry = lobes[rng.randrange(len(lobes))]
            a = rng.random() * math.tau
            rr = math.sqrt(rng.random())
            x = cx + math.cos(a) * rx * rr
            y = cy + math.sin(a) * ry * rr
            if rr > 0.82 and rng.random() < (rr - 0.82) * 3.2:
                continue  # ragged canopy edge
            tone = 0.15 + 0.5 * (1.0 - y / 512.0) + 0.28 * rr
            tone += 0.09 if x < 256 else -0.04
            if layer == 0:
                tone *= 0.45
            elif layer == 2:
                tone = min(1.0, tone + 0.22)
            leaf(d, x, y, rng.uniform(rmin, rmax), rng,
                 max(0.0, min(1.0, tone + rng.uniform(-0.1, 0.1))))
    img.save(path)


if __name__ == "__main__":
    pine(OUT + "foliage_pine.png")
    round_canopy(OUT + "foliage_round.png")
    print("foliage textures written")
