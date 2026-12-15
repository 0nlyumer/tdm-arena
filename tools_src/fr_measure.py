"""FR root-cause measure: rear radial profile (core kink), eyecup bright
pixel map, glint leaf edge contrast, cap texture variance regions."""
from PIL import Image
import statistics as st, sys, math
tag = sys.argv[1] if len(sys.argv) > 1 else 'fn-after'
b = f'screenshots/v88ew-{tag}-standalone-scope_8x'
im = Image.open(b + '-rear.png').convert('RGB')
W, H = im.size
print(b + '-rear.png', im.size)
# find lens centre: darkest-blue region centroid approx via blue excess
pts = [(x, y) for y in range(200, 950, 4) for x in range(350, 1150, 4)
       if im.getpixel((x, y))[2] - im.getpixel((x, y))[0] > 25]
cx = st.median([p[0] for p in pts]); cy = st.median([p[1] for p in pts])
print(f'lens centre approx ({cx:.0f},{cy:.0f}) n={len(pts)}')
def lum(p): return 0.299*p[0] + 0.587*p[1] + 0.114*p[2]
# radial profile: mean lum in annuli (all angles, then up/down halves)
for name, cond in [('all', lambda a: True), ('top', lambda a: math.sin(a) < -0.3),
                   ('bottom', lambda a: math.sin(a) > 0.3)]:
    prof = []
    for r0 in range(0, 360, 20):
        vals = []
        for ai in range(72):
            a = ai * math.pi / 36
            if not cond(a): continue
            for rr in (r0 + 5, r0 + 15):
                x, y = int(cx + rr*math.cos(a)), int(cy + rr*math.sin(a))
                if 0 <= x < W and 0 <= y < H: vals.append(lum(im.getpixel((x, y))))
        prof.append(f'{r0}:{st.median(vals):.1f}' if vals else f'{r0}:-')
    print(name, ' '.join(prof))
# bright pixels (>130) in eyecup arc zones: row/col histogram
for name, (x0, y0, x1, y1) in {'arc_top': (580, 300, 900, 360),
                               'arc_bottom': (520, 880, 900, 980)}.items():
    rows = {}
    for y in range(y0, y1):
        n = sum(1 for x in range(x0, x1) if lum(im.getpixel((x, y))) > 130)
        if n: rows[y] = n
    print(name, 'bright rows', rows)
# glint extreme: leaf edge contrast — column scan through glint zone
im2 = Image.open(b + '-extreme.png').convert('RGB')
zone = [(x, y, im2.getpixel((x, y))) for y in range(200, 380) for x in range(930, 1150)]
ls = sorted(lum(p) for _, _, p in zone)
print(f'glint zone lum p10={ls[len(ls)//10]:.1f} med={ls[len(ls)//2]:.1f} p90={ls[9*len(ls)//10]:.1f} max={ls[-1]:.1f}')
# cap texture variance: shared tex_metal albedo/normal/rough tile sd
for f in ('tex_metal.jpg', 'tex_metal_normal.jpg', 'tex_metal_rough.jpg'):
    t = Image.open('project/assets/models_v03/shared_tex/' + f).convert('RGB')
    w, h = t.size
    px = [t.getpixel((x, y)) for y in range(0, h, 2) for x in range(0, w, 2)]
    print(f, t.size, 'channel sd', [round(st.pstdev([p[i] for p in px]), 2) for i in range(3)],
          'mean', [round(st.mean([p[i] for p in px]), 1) for i in range(3)])
    # 8x8 tile sd of luminance — best/worst region for UV remap
    tiles = []
    for ty in range(8):
        for tx in range(8):
            vals = [lum(t.getpixel((x, y))) for y in range(ty*h//8, (ty+1)*h//8, 2)
                    for x in range(tx*w//8, (tx+1)*w//8, 2)]
            tiles.append((st.pstdev(vals), tx, ty, st.median(vals)))
    tiles.sort()
    print('  tile sd min', [f'{s:.1f}@({x},{y})med{m:.0f}' for s, x, y, m in tiles[:3]],
          'max', [f'{s:.1f}@({x},{y})med{m:.0f}' for s, x, y, m in tiles[-3:]])
