#!/usr/bin/env python3
"""Original TDM Arena app icon + splash (helmet / target motif).

100% procedural vector-style drawing with PIL - no downloaded art.
Outputs project/assets/icon/: launcher densities, adaptive icon
foreground/background, and the boot splash.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")
os.makedirs(OUT, exist_ok=True)

NAVY_TOP = (13, 26, 38)
NAVY_BOT = (7, 14, 22)
TEAL = (26, 191, 184)
ORANGE = (250, 140, 38)
OLIVE = (92, 104, 62)
OLIVE_DARK = (62, 72, 42)
OLIVE_LITE = (122, 134, 84)
VISOR = (10, 18, 24)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background(size, rounded=True):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for y in range(size):
        d.line([(0, y), (size, y)], fill=lerp(NAVY_TOP, NAVY_BOT, y / size) + (255,))
    # subtle diagonal sheen bands (overlay + composite: ImageDraw
    # replaces alpha instead of blending on RGBA images)
    ov = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    for i in range(-2, 6):
        x = i * size // 3
        od.polygon([(x, size), (x + size // 5, size), (x + size // 5 + size // 2, 0),
                    (x + size // 2, 0)], fill=(255, 255, 255, 14))
    img.alpha_composite(ov)
    if rounded:
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, size - 1, size - 1], radius=size // 5, fill=255)
        img.putalpha(mask)
    return img


def draw_motif(img, cx, cy, r):
    """Target rings + crosshair ticks behind an olive helmet. r = motif radius."""
    d = ImageDraw.Draw(img, "RGBA")
    # target rings
    for frac, col, w in [(1.00, ORANGE, 0.055), (0.78, TEAL, 0.035)]:
        rr = r * frac
        d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr],
                  outline=col + (235,), width=max(2, int(r * w)))
    # crosshair ticks (N/E/S/W, outside the outer ring)
    tw = max(2, int(r * 0.06))
    for ang in (90, 270, 0, 180):
        a = math.radians(ang)
        x1, y1 = cx + math.cos(a) * r * 1.04, cy - math.sin(a) * r * 1.04
        x2, y2 = cx + math.cos(a) * r * 1.20, cy - math.sin(a) * r * 1.20
        d.line([(x1, y1), (x2, y2)], fill=ORANGE + (255,), width=tw)

    # ---- helmet (front view, geometric) ----
    hw = r * 0.62          # half width of dome
    top = cy - r * 0.62    # dome top
    brim_y = cy + r * 0.10  # brim line
    # neck guard / lower shell
    d.polygon([(cx - hw * 0.92, brim_y), (cx + hw * 0.92, brim_y),
               (cx + hw * 0.78, cy + r * 0.62), (cx - hw * 0.78, cy + r * 0.62)],
              fill=OLIVE_DARK + (255,))
    # face shadow under brim
    d.polygon([(cx - hw * 0.72, brim_y), (cx + hw * 0.72, brim_y),
               (cx + hw * 0.58, cy + r * 0.52), (cx - hw * 0.58, cy + r * 0.52)],
              fill=VISOR + (255,))
    # visor glow slit (teal, two eyes)
    vy = cy + r * 0.24
    vh = r * 0.085
    for sgn in (-1, 1):
        x0 = cx + sgn * hw * 0.14
        x1 = cx + sgn * hw * 0.56
        d.rounded_rectangle([min(x0, x1), vy, max(x0, x1), vy + vh],
                            radius=vh / 2, fill=TEAL + (255,))
    # chin strap V
    d.line([(cx - hw * 0.70, cy + r * 0.30), (cx, cy + r * 0.56)],
           fill=ORANGE + (255,), width=max(2, int(r * 0.045)))
    d.line([(cx + hw * 0.70, cy + r * 0.30), (cx, cy + r * 0.56)],
           fill=ORANGE + (255,), width=max(2, int(r * 0.045)))
    # dome
    d.pieslice([cx - hw, top, cx + hw, top + (brim_y - top) * 2],
               start=180, end=360, fill=OLIVE + (255,))
    d.rectangle([cx - hw, (top + brim_y) / 2, cx + hw, brim_y], fill=OLIVE + (255,))
    # dome highlight (left) + centre ridge stripe
    d.pieslice([cx - hw * 0.82, top + r * 0.07, cx - hw * 0.05,
                top + (brim_y - top) * 1.7], start=180, end=320,
               fill=lerp(OLIVE, OLIVE_LITE, 0.55) + (255,))
    d.rectangle([cx - r * 0.045, top + r * 0.02, cx + r * 0.045, brim_y],
                fill=ORANGE + (255,))
    # brim bar
    bw = hw * 1.14
    d.rounded_rectangle([cx - bw, brim_y - r * 0.045, cx + bw, brim_y + r * 0.055],
                        radius=r * 0.05, fill=OLIVE_DARK + (255,))
    d.rectangle([cx - bw, brim_y + r * 0.035, cx + bw, brim_y + r * 0.055],
                fill=TEAL + (255,))


def make_icon(size):
    ss = 1024
    img = background(ss)
    draw_motif(img, ss // 2, ss // 2 + 10, int(ss * 0.36))
    return img.resize((size, size), Image.LANCZOS)


def main():
    for size in (48, 72, 96, 144, 192, 512):
        make_icon(size).save(os.path.join(OUT, "icon_%d.png" % size))
    # adaptive icon: foreground = motif in safe zone on transparency,
    # background = full-bleed navy (launcher applies its own mask)
    fg = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    draw_motif(fg, 512, 522, int(1024 * 0.30))
    fg.resize((432, 432), Image.LANCZOS).save(
        os.path.join(OUT, "adaptive_foreground_432.png"))
    background(1024, rounded=False).resize((432, 432), Image.LANCZOS).save(
        os.path.join(OUT, "adaptive_background_432.png"))

    # ---- splash 1920x1080 ----
    W, H = 1920, 1080
    img = Image.new("RGBA", (W, H), NAVY_BOT + (255,))
    d = ImageDraw.Draw(img, "RGBA")
    for y in range(H):
        d.line([(0, y), (W, y)], fill=lerp(NAVY_TOP, NAVY_BOT, y / H) + (255,))
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    for i in range(-2, 10):  # sheen bands
        x = i * W // 5
        od.polygon([(x, H), (x + W // 9, H), (x + W // 9 + W // 3, 0),
                    (x + W // 3, 0)], fill=(255, 255, 255, 10))
    img.alpha_composite(ov)
    d = ImageDraw.Draw(img, "RGBA")
    d.rectangle([0, H - 14, W, H], fill=ORANGE + (255,))
    d.rectangle([0, H - 22, W, H - 14], fill=TEAL + (255,))
    draw_motif(img, W // 2, 400, 250)
    bold = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
    f_title = ImageFont.truetype(bold, 118)
    f_sub = ImageFont.truetype(bold, 44)
    f_small = ImageFont.truetype(bold, 30)
    d.text((W // 2, 760), "TDM  ARENA", font=f_title, anchor="mm",
           fill=(245, 248, 250, 255))
    d.text((W // 2, 855), "4 v 4   T E A M   D E A T H M A T C H", font=f_sub,
           anchor="mm", fill=TEAL + (255,))
    d.text((W // 2, 945), "DEPOT YARD", font=f_small, anchor="mm",
           fill=(255, 255, 255, 140))
    img.convert("RGB").save(os.path.join(OUT, "splash.png"))
    print("icon + splash written to", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
