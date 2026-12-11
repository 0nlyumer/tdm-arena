"""Char1 skin for MH head: CC0 young_asian_male diffuse tinted to sheet tone
+ painted brows/stubble via hm08 vertex UV scatter (original painting)."""
import gzip, os, random
from PIL import Image, ImageDraw, ImageFilter
BASE = os.path.expanduser("~/workspace/game-tdm/tools/head_proto")
verts, uvs, pairs, cur = [], [], [], None
for line in open(BASE + "/mpfb2/src/mpfb/data/3dobjs/base.obj"):
    if line.startswith("v "): verts.append([float(t) for t in line.split()[1:4]])
    elif line.startswith("vt "): uvs.append(tuple(float(t) for t in line.split()[1:3]))
    elif line.startswith("g "): cur = line.strip()[2:]
    elif line.startswith("f ") and cur == "body":
        for t in line.split()[1:]:
            a = t.split("/"); pairs.append((int(a[0]) - 1, int(a[1]) - 1))
MORPHS = [("macrodetails/asian-male-young", .55), ("macrodetails/caucasian-male-young", .45),
          ("macrodetails/universal-male-young-maxmuscle-averageweight", .55),
          ("chin/chin-prominent-incr", .45), ("chin/chin-width-incr", .30),
          ("head/head-scale-horiz-incr", .18), ("eyebrows/eyebrows-trans-down", .25)]
for rel, w in MORPHS:
    for line in gzip.open(BASE + "/mpfb2/src/mpfb/data/targets/" + rel + ".target.gz", "rt"):
        t = line.split()
        if len(t) == 4:
            i = int(t[0])
            for k in range(3): verts[i][k] += float(t[1 + k]) * w
im = Image.open(BASE + "/mh_assets/young_lightskinned_male_diffuse3.png").convert("RGB")
# warm tint toward char1 sheet skin (216,170,138); source is pale
tint = Image.new("RGB", im.size, (219, 188, 164))
im = Image.blend(im, Image.blend(im, tint, 0.0), 0.0)
px = im.load()
# multiply tint (fast via point per channel)
r, g, b = im.split()
im = Image.merge("RGB", (r.point(lambda v: int(v * 0.88)),
                         g.point(lambda v: int(v * 0.76)),
                         b.point(lambda v: int(v * 0.66))))
S = im.size[0]
def scatter(cond, col, alpha, rad, jitter=0.0, seed=1):
    random.seed(seed)
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    n = 0
    seen = set()
    for v, u in pairs:
        if v in seen: continue
        p = verts[v]
        if cond(p):
            seen.add(v); n += 1
            x, y = uvs[u][0] * S, (1 - uvs[u][1]) * S
            if jitter:
                x += random.uniform(-jitter, jitter); y += random.uniform(-jitter, jitter)
            d.ellipse([x - rad, y - rad, x + rad, y + rad], fill=col + (alpha,))
    layer = layer.filter(ImageFilter.GaussianBlur(rad * 0.7))
    im.paste(Image.alpha_composite(im.convert("RGBA"), layer).convert("RGB"), (0, 0))
    print("scatter", n)
# brows: ridge above eyes (eyes y~7.56dm), strong dark like sheet
scatter(lambda p: 7.70 < p[1] < 7.88 and p[2] > 1.22 and 0.10 < abs(p[0]) < 0.64,
        (46, 32, 22), 0, 3, seed=2)  # brow scatter stripes in UV - off
# stubble: jaw/chin/cheeks low + upper lip, light speckle
scatter(lambda p: 6.36 < p[1] < 6.78 and p[2] > 0.85 and abs(p[0]) < 0.78,
        (70, 54, 42), 45, 4, jitter=4, seed=3)
scatter(lambda p: 6.78 < p[1] < 6.98 and p[2] > 1.15 and 0.30 < abs(p[0]) < 0.72,
        (70, 54, 42), 35, 4, jitter=4, seed=4)
im = im.resize((1024, 1024), Image.LANCZOS)
out = BASE + "/mh_assets/skin_char1_proto.png"
im.save(out); print(out, os.path.getsize(out))
# original painted eyeball texture (equirect; iris at u=0.5,v=0.5 front pole)
eye = Image.new("RGB", (512, 256), (238, 234, 228))
ed = ImageDraw.Draw(eye)
ed.ellipse([256-52, 128-52, 256+52, 128+52], fill=(92, 58, 34))
ed.ellipse([256-44, 128-44, 256+44, 128+44], fill=(64, 38, 20))
ed.ellipse([256-20, 128-20, 256+20, 128+20], fill=(12, 10, 10))
ed.ellipse([256+10, 128-30, 256+24, 128-16], fill=(255, 255, 255))
eye.save(BASE + "/mh_assets/eye_brown_proto.png")
print("eye saved")
