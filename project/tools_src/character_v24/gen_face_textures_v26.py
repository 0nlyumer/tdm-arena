"""v2.6 painted face textures, one per approved character (PIL, original).

Face panel UV on the base mesh (measured from soldier_pre_v24.glb,
Soldier_Glass verts): u = 0.25 + x_cm*0.0212, v = 0.565 + (y_cm-184.8)*0.0257
(x right, y up, eyes y=195.5 x=+-3.7, brow y~197.4, nose tip y~191.5,
mouth y~187.6, chin y~184.8). Features are painted in centimetre face
coordinates through that mapping so they land on the geometry.
Sheet reads: 1 fair warm, strong brows, light jaw stubble; 2 medium warm,
thick brows, full beard edge high on cheeks; 3 fair, soft makeup, lashes,
pink lips, arched brows; 4 fair, youthful, clean-shaven, soft brows.
Output: project/assets/textures/char_face{1..4}.png (512, face in left-top
UV region, rest skin base for mip bleed)."""
import math, random
from PIL import Image, ImageDraw, ImageFilter

OUT = "/home/hatch/workspace/game-tdm/project/assets/textures/"
S = 512

def px(x_cm, y_cm):
    return ((0.25 + x_cm * 0.0212) * S,
            (1.0 - (0.565 + (y_cm - 184.8) * 0.0257)) * S)

def sx(cm):  # cm -> px horizontally
    return cm * 0.0212 * S

def sy(cm):
    return cm * 0.0257 * S

CHARS = {
    1: dict(skin=(216, 170, 138), shadow=(176, 128, 100), deep=(146, 100, 76),
            blush=(214, 150, 122), lip=(168, 104, 92), lip_hi=(196, 138, 122),
            brow=(52, 36, 26), brow_w=0.62, brow_arch=0.25, iris=(74, 48, 30),
            stubble=0.55, beard=0.0, makeup=0.0, lash=0.35, jaw=1.0, seed=11),
    2: dict(skin=(198, 150, 118), shadow=(160, 116, 88), deep=(128, 88, 64),
            blush=(196, 138, 108), lip=(150, 94, 82), lip_hi=(176, 122, 106),
            brow=(34, 24, 18), brow_w=0.78, brow_arch=0.15, iris=(52, 34, 22),
            stubble=0.2, beard=1.0, makeup=0.0, lash=0.3, jaw=1.08, seed=22),
    3: dict(skin=(224, 182, 154), shadow=(196, 150, 124), deep=(164, 120, 98),
            blush=(226, 158, 140), lip=(196, 116, 116), lip_hi=(224, 156, 150),
            brow=(74, 50, 36), brow_w=0.42, brow_arch=0.55, iris=(84, 56, 36),
            stubble=0.0, beard=0.0, makeup=1.0, lash=1.0, jaw=0.88, seed=33),
    4: dict(skin=(221, 176, 146), shadow=(190, 142, 112), deep=(156, 112, 86),
            blush=(220, 158, 130), lip=(176, 112, 98), lip_hi=(204, 146, 128),
            brow=(88, 60, 40), brow_w=0.5, brow_arch=0.35, iris=(96, 64, 40),
            stubble=0.08, beard=0.0, makeup=0.15, lash=0.45, jaw=0.94, seed=44),
}

def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def soft_ellipse(im, cx, cy, rx, ry, col, alpha):
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    X, Y = px(cx, cy)
    d.ellipse([X - sx(rx), Y - sy(ry), X + sx(rx), Y + sy(ry)],
              fill=col + (alpha,))
    layer = layer.filter(ImageFilter.GaussianBlur(max(2.0, sx(rx) * 0.45)))
    im.alpha_composite(layer)

def stroke(im, pts_cm, col, alpha, width_cm, blur=1.2):
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    pts = [px(x, y) for x, y in pts_cm]
    d.line(pts, fill=col + (alpha,), width=max(1, int(sx(width_cm))),
           joint="curve")
    if blur:
        layer = layer.filter(ImageFilter.GaussianBlur(blur))
    im.alpha_composite(layer)

def build(char, c):
    random.seed(c["seed"])
    im = Image.new("RGBA", (S, S), c["skin"] + (255,))
    d = ImageDraw.Draw(im, "RGBA")
    # vertical skin gradient over the whole canvas (mip-safe base)
    for yy in range(S):
        t = yy / S
        col = mix(mix(c["skin"], (255, 240, 224), 0.16),
                  mix(c["skin"], c["shadow"], 0.55), t)
        d.line([(0, yy), (S, yy)], fill=col + (255,))
    # ---- form shading (face coords) ----
    soft_ellipse(im, 0, 198.6, 6.4, 2.2, (255, 244, 230), 70)      # forehead
    for s in (-1, 1):
        soft_ellipse(im, s * 8.6, 196.5, 2.6, 3.4, c["shadow"], 95)   # temples
        soft_ellipse(im, s * 5.6, 193.2, 3.0, 1.9, (255, 238, 222), 55)  # cheekbone
        soft_ellipse(im, s * 6.4, 190.6, 2.7, 2.3, c["shadow"], 48)   # cheek hollow
        soft_ellipse(im, s * 5.0, 191.8, 2.5, 1.7, c["blush"],
                     int(38 + 60 * c["makeup"]))                      # blush
        soft_ellipse(im, s * 3.7, 195.9, 2.5, 1.35, c["shadow"], 85)  # eye socket
        soft_ellipse(im, s * 3.7, 194.2, 2.2, 0.75, c["shadow"], 55)  # under-eye
        # jaw edge shading, width follows build
        stroke(im, [(s * 8.8 * c["jaw"], 190.5), (s * 7.6 * c["jaw"], 187.6),
                    (s * 5.2 * c["jaw"], 185.6), (s * 2.2, 184.9)],
               c["deep"], 34, 1.5, blur=4.5)
        # nasolabial fold
        stroke(im, [(s * 2.1, 190.6), (s * 2.9, 189.2), (s * 3.3, 188.0)],
               c["shadow"], 70, 0.32, blur=1.6)
    soft_ellipse(im, 0, 185.2, 5.2, 1.7, c["deep"], 115)          # under chin
    soft_ellipse(im, 0, 186.4, 2.4, 1.0, (255, 240, 226), 45)      # chin light
    # hairline shadow under the fringe/cap
    soft_ellipse(im, 0, 200.3, 8.5, 1.6, c["deep"], 110)
    # ---- nose (geometry nose sits over centre; paint sides/nostrils) ----
    stroke(im, [(0, 196.6), (0, 193.4), (0, 191.9)], (255, 244, 232), 90, 0.85, blur=2.2)
    for s in (-1, 1):
        stroke(im, [(s * 1.15, 195.8), (s * 1.35, 193.2), (s * 1.7, 191.8)],
               c["shadow"], 105, 0.55, blur=1.8)
        soft_ellipse(im, s * 1.05, 191.15, 0.5, 0.34, (84, 56, 44), 150)  # nostril
        soft_ellipse(im, s * 1.85, 191.5, 0.7, 0.6, c["shadow"], 80)       # ala
    soft_ellipse(im, 0, 191.75, 1.15, 0.75, (255, 246, 234), 95)  # tip light
    soft_ellipse(im, 0, 190.55, 1.5, 0.5, c["shadow"], 75)         # under nose
    stroke(im, [(0, 190.5), (0, 189.3)], c["shadow"], 60, 0.4, blur=1.4)  # philtrum
    # ---- eyes: painted almond + lash line behind the runtime eyeballs ----
    for s in (-1, 1):
        ex, ey = s * 3.7, 195.5
        if c["makeup"] > 0.3:  # eyeshadow wash
            soft_ellipse(im, ex, ey + 1.05, 2.3, 0.95, (150, 104, 92),
                         int(80 * c["makeup"]))
        # almond white (mostly covered by eyeball spheres, fills gaps)
        layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        X, Y = px(ex, ey)
        ld.ellipse([X - sx(1.75), Y - sy(0.72), X + sx(1.75), Y + sy(0.72)],
                   fill=(238, 232, 224, 255))
        ld.ellipse([X - sx(0.62), Y - sy(0.62), X + sx(0.62), Y + sy(0.62)],
                   fill=c["iris"] + (255,))
        ld.ellipse([X - sx(0.30), Y - sy(0.30), X + sx(0.30), Y + sy(0.30)],
                   fill=(18, 12, 10, 255))
        im.alpha_composite(layer.filter(ImageFilter.GaussianBlur(0.8)))
        # upper lash line + crease
        pts = [(ex + s * dx, ey + 0.62 - 0.30 * (dx / 1.8) ** 2)
               for dx in (-1.8, -1.1, -0.4, 0.4, 1.1, 1.8)]
        stroke(im, pts, (38, 26, 20), int(150 + 90 * c["lash"]),
               0.16 + 0.20 * c["lash"], blur=0.7)
        pts = [(ex + s * dx, ey + 1.28 - 0.34 * (dx / 1.9) ** 2)
               for dx in (-1.9, -1.0, 0.0, 1.0, 1.9)]
        stroke(im, pts, c["deep"], 105, 0.22, blur=1.3)            # lid crease
        pts = [(ex + s * dx, ey - 0.68 + 0.16 * (dx / 1.7) ** 2)
               for dx in (-1.7, -0.8, 0.0, 0.8, 1.7)]
        stroke(im, pts, c["shadow"], 90, 0.16, blur=0.9)           # lower lid
        if c["lash"] > 0.6:  # female lash flicks
            for i in range(7):
                dx = -1.5 + i * 0.5
                stroke(im, [(ex + s * dx, ey + 0.60 - 0.28 * (dx / 1.8) ** 2),
                            (ex + s * (dx + 0.16), ey + 0.98 - 0.28 * (dx / 1.8) ** 2)],
                       (30, 20, 16), 190, 0.11, blur=0.5)
        soft_ellipse(im, ex + s * 1.85, ey, 0.42, 0.34, (196, 138, 124), 130)
    # ---- brows: feathered strokes under the brow geometry ----
    for s in (-1, 1):
        base_pts = []
        for i in range(13):
            t = i / 12.0
            base_pts.append((s * (1.05 + t * 5.1),
                             197.55 + math.sin(t * math.pi) * c["brow_arch"]
                             - max(0.0, t - 0.72) * 1.5))
        stroke(im, base_pts, c["brow"], 105, c["brow_w"] * 0.95, blur=1.6)
        for i in range(46):
            t = i / 45.0
            bx = s * (1.05 + t * 5.1)
            by = 197.55 + math.sin(t * math.pi) * c["brow_arch"] \
                - max(0.0, t - 0.72) * 1.5
            w = c["brow_w"] * (0.55 + 0.45 * math.sin(min(1.0, t * 1.25) * math.pi))
            by += random.uniform(-w, w) * 0.42
            stroke(im, [(bx - s * 0.34, by - 0.10), (bx + s * 0.30, by + 0.16)],
                   c["brow"], random.randint(120, 215), 0.13, blur=0.55)
    # ---- lips ----
    mouth_y = 187.65
    lip_w = 2.45 if char == 3 else 2.65
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    X, Y = px(0, mouth_y)
    ld.ellipse([X - sx(lip_w), Y - sy(0.52), X + sx(lip_w), Y + sy(0.10)],
               fill=mix(c["lip"], c["deep"], 0.25) + (255,))       # upper lip
    ld.ellipse([X - sx(lip_w * 0.88), Y - sy(0.02), X + sx(lip_w * 0.88),
                Y + sy(0.88)], fill=c["lip"] + (255,))             # lower lip
    im.alpha_composite(layer.filter(ImageFilter.GaussianBlur(1.1)))
    soft_ellipse(im, 0, mouth_y - 0.42, 1.5, 0.34, c["lip_hi"], 130)
    stroke(im, [(-lip_w, mouth_y + 0.02), (-1.2, mouth_y - 0.10),
                (0, mouth_y - 0.04), (1.2, mouth_y - 0.10),
                (lip_w, mouth_y + 0.02)], (92, 52, 46), 215, 0.17, blur=0.7)
    for s in (-1, 1):
        soft_ellipse(im, s * (lip_w + 0.25), mouth_y, 0.4, 0.3, c["shadow"], 110)
    stroke(im, [(-1.7, 186.35), (0, 186.2), (1.7, 186.35)],
           c["shadow"], 65, 0.3, blur=1.5)                          # chin crease
    # ---- stubble / beard paint (under any beard shell) ----
    dens = c["stubble"] + c["beard"]
    if dens > 0.02:
        layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        n = int(5200 * dens)
        for _ in range(n):
            # jaw band: angle around mouth/chin, denser low + outer
            a = random.uniform(-1.25, 1.25)
            r = random.uniform(2.6, 6.4)
            x = math.sin(a) * r * 1.45 * c["jaw"]
            y = 188.9 - math.cos(a) * r * 0.72 + random.uniform(-0.5, 0.5)
            if abs(x) < lip_w + 0.9 and y > 186.4:
                continue  # keep lips clear
            if y > 188.3 and abs(x) < 6.2:
                continue  # stubble lives on jaw/chin, not cheeks
            if c["beard"] > 0.5 and y > 192.6 - abs(x) * 0.16:
                continue  # cheek beard line
            X, Y = px(x, y)
            al = random.randint(35, 120) if c["beard"] < 0.5 else random.randint(70, 190)
            ld.line([(X, Y), (X + random.uniform(-1.5, 1.5), Y + 2.2)],
                    fill=c["brow"] + (al,), width=1)
        # moustache zone
        for _ in range(int(380 * dens)):
            x = random.uniform(-2.3, 2.3)
            y = random.uniform(188.5, 189.05) - abs(x) * 0.06
            X, Y = px(x, y)
            ld.line([(X, Y), (X + random.uniform(-1, 1), Y + 2)],
                    fill=c["brow"] + (random.randint(70, 200),), width=1)
        if c["beard"] > 0.5:  # solid-ish jaw fill under the shell edges
            soft = Image.new("RGBA", im.size, (0, 0, 0, 0))
            sd = ImageDraw.Draw(soft)
            for s in (-1, 1):
                pts = [px(s * 8.7, 191.5), px(s * 8.8, 188.6),
                       px(s * 6.4, 185.6), px(s * 3.0, 184.9),
                       px(s * 3.4, 187.0), px(s * 5.6, 189.8),
                       px(s * 7.8, 191.6)]
                sd.polygon(pts, fill=c["brow"] + (72,))
            X, Y = px(0, 185.6)
            sd.ellipse([X - sx(3.6), Y - sy(1.3), X + sx(3.6), Y + sy(1.3)],
                       fill=c["brow"] + (85,))
            im.alpha_composite(soft.filter(ImageFilter.GaussianBlur(2.4)))
        im.alpha_composite(layer)
    # ---- pores / skin grain over the face panel ----
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    for _ in range(9000):
        x = random.uniform(-10.5, 10.5)
        y = random.uniform(184.6, 200.2)
        X, Y = px(x, y)
        v = random.randint(-16, 16)
        col = tuple(max(0, min(255, q + v)) for q in c["skin"])
        ld.point((X, Y), fill=col + (70,))
    im.alpha_composite(layer)
    im = im.filter(ImageFilter.GaussianBlur(0.45))
    out = OUT + "char_face%d.png" % char
    im.convert("RGB").save(out)
    print(out)

for ch in (1, 2, 3, 4):
    build(ch, CHARS[ch])
