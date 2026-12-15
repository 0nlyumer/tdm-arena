"""FT root-cause measure: rim line pixel identity, rear core vs annulus
contrast by sector, glint leaf vs lens contrast in extreme crop."""
from PIL import Image
import statistics as st, sys, math
tag = sys.argv[1] if len(sys.argv) > 1 else 'fr-after'
b = f'screenshots/v88ew-{tag}-standalone-scope_8x'
im = Image.open(b + '-rear.png').convert('RGB')
def lum(p): return 0.299*p[0] + 0.587*p[1] + 0.114*p[2]
# bright rim pixels: exact colours + positions (top/bottom arcs)
for name, (x0, y0, x1, y1) in {'arc_top': (580, 300, 900, 360),
                               'arc_bottom': (520, 880, 900, 990)}.items():
    pts = [(x, y, im.getpixel((x, y))) for y in range(y0, y1)
           for x in range(x0, x1) if lum(im.getpixel((x, y))) > 130]
    cols = {}
    for _, _, c in pts: cols[c] = cols.get(c, 0) + 1
    print(name, 'bright n=', len(pts),
          'x', (min(p[0] for p in pts), max(p[0] for p in pts)) if pts else None,
          'y', (min(p[1] for p in pts), max(p[1] for p in pts)) if pts else None,
          'top colours', sorted(cols.items(), key=lambda kv: -kv[1])[:4])
    # vertical profile at median bright x: lum by row through the line
    if pts:
        mx = int(st.median([p[0] for p in pts]))
        prof = [(y, round(lum(im.getpixel((mx, y))))) for y in range(y0, y1, 4)]
        print(' ', name, 'col x=', mx, prof)
# rear sectors: core disc (rho<.45r) vs annulus (.58-.85r), centre (666,600) r~220
cx, cy, R = 666, 600, 220
for name, cond in [('all', lambda a: True), ('top', lambda a: math.sin(a) < -0.3),
                   ('bottom', lambda a: math.sin(a) > 0.3),
                   ('left', lambda a: math.cos(a) < -0.3),
                   ('right', lambda a: math.cos(a) > 0.3)]:
    core, ann, edge_in, edge_out = [], [], [], []
    for ai in range(144):
        a = ai * math.pi / 72
        if not cond(a): continue
        for rr, acc in [(0.30*R, core), (0.45*R, edge_in), (0.58*R, edge_out),
                        (0.72*R, ann)]:
            x, y = int(cx + rr*math.cos(a)), int(cy + rr*math.sin(a))
            acc.append(lum(im.getpixel((x, y))))
    print(f'rear {name}: core.30r med={st.median(core):.1f} edge_in.45r={st.median(edge_in):.1f} '
          f'edge_out.58r={st.median(edge_out):.1f} ann.72r={st.median(ann):.1f} '
          f'edge_step={st.median(edge_out)-st.median(edge_in):+.1f}')
# glint extreme: leaf zone vs surrounding lens
im2 = Image.open(b + '-extreme.png').convert('RGB')
zone = [(x, y, im2.getpixel((x, y))) for y in range(200, 380) for x in range(930, 1150)]
ls = sorted(lum(p) for _, _, p in zone)
print(f'glint zone lum p10={ls[len(ls)//10]:.1f} med={ls[len(ls)//2]:.1f} '
      f'p90={ls[9*len(ls)//10]:.1f} max={ls[-1]:.1f}')
# leaf pixels: blue-ish mid lum in upper-left of lens; sample grid print
for y in range(220, 361, 20):
    row = []
    for x in range(950, 1141, 20):
        p = im2.getpixel((x, y)); row.append(f'{lum(p):.0f}')
    print(' glint row', y, ' '.join(row))
