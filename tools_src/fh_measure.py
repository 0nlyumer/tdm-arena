from PIL import Image
import statistics as st, sys
tag = sys.argv[1]
def stats(path, boxes):
    im = Image.open(path).convert('RGB'); print(path)
    for name, (x0, y0, x1, y1) in boxes.items():
        px = [im.getpixel((x, y)) for y in range(y0, y1, 2) for x in range(x0, x1, 2)]
        lum = [0.299*r + 0.587*g + 0.114*b for r, g, b in px]
        dark = [l for l in lum if l < 130]; ds = sorted(dark); ls = sorted(lum)
        bright = sum(1 for l in lum if l > 130) / len(lum)
        med = tuple(st.median([p[i] for p in px]) for i in range(3))
        print(f" {name}: medRGB={med} lum_med={st.median(lum):.1f} sd={st.pstdev(lum):.1f} "
              f"dark_med={st.median(dark):.1f} dark_sd={st.pstdev(dark):.1f} "
              f"dark_p95={ds[int(.95*len(ds))]:.1f} p95={ls[int(.95*len(ls))]:.1f} bright_frac={bright:.3f}")
b = f'screenshots/v88ew-{tag}-standalone-scope_8x'
stats(b+'-rear.png', {'rear_centre': (640,500,820,680), 'rear_top': (560,360,820,460),
    'rear_bottom': (560,780,820,900), 'rear_left': (450,500,560,700),
    'rear_right': (850,500,960,700), 'inner_ring_top': (600,330,850,380),
    'inner_ring_bottom': (500,900,850,960), 'eyecup_arc_bottom': (520,880,900,980),
    'eyecup_arc_top': (580,300,900,360)})
stats(b+'-extreme.png', {'glint_zone': (930,200,1150,380)})
stats(b+'-eyerear.png', {'ribs': (1050,200,1500,800), 'ribs_top': (1100,180,1400,380),
    'ribs_bottom': (1100,580,1400,800)})
stats(b+'-ringband.png', {'cap_left_arc': (660,50,730,700),
    'cap_right_arc': (1030,50,1080,650), 'band_side': (750,50,1020,700)})
