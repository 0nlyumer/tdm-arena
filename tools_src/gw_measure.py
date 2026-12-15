#!/usr/bin/env python3
"""GW ROI: eject occlusion (bolt plate ke peeche), pistol slide,
marksman checker, crossbow guard. Usage: gw_measure.py <tag>"""
import sys, statistics as st
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "gq-after"
def roi(name, shot, box):
    im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    x1,y1,x2,y2 = box; px = im.load(); vals=[]; eh=ev=n=dark=light=mid=0
    for y in range(y1,y2):
        for x in range(x1,x2):
            v=px[x,y]; vals.append(v); n+=1
            dark+=v<40; light+=v>180; mid+=95<v<180
            if x+1<x2 and abs(px[x+1,y]-v)>18: ev+=1
            if y+1<y2 and abs(px[x,y+1]-v)>18: eh+=1
    print(f"{name} lum_mean={st.mean(vals):.1f} lum_sd={st.pstdev(vals):.1f} "
          f"edge_frac={(eh+ev)/n:.4f} dark_frac={dark/n:.3f} "
          f"midgrey_frac={mid/n:.3f} light_frac={light/n:.3f}")
for g in ("viper","bear","wasp","falcon","marksman","longshot","buzzsaw",
          "ridge","kite","hornet","pump"):
    roi(f"{g}_recvband", f"close-recv-{g}", (600,300,1400,700))
roi("hornet_eject", "close-recv-hornet", (850,380,1150,520))
roi("wasp_eject", "close-recv-wasp", (950,220,1350,420))
roi("pistol_slide", "close-recv-pistol", (300,150,1800,420))
roi("pistol_barrel", "close-recv-pistol", (400,180,1750,300))
roi("marksman_checker", "close-fitted-marksman", (700,650,1250,900))
roi("marksman_scopebase", "close-fitted-marksman", (500,300,1100,560))
roi("crossbow_guard_cornerBL", "close-grip-crossbow", (1085,435,1145,495))
roi("crossbow_guard_cornerBR", "close-grip-crossbow", (1330,435,1395,495))
px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
prof=[]
for x in range(1100,1380,4):
    ys=[y for y in range(380,620) if px[x,y]<70]
    prof.append(max(ys) if ys else 0)
steps=sum(1 for a,b in zip(prof,prof[1:]) if abs(b-a)>=3)
print("crossbow_guard_bottom_steps>=3px", steps, "range", min(prof), max(prof))
