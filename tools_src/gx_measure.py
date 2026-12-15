#!/usr/bin/env python3
"""GX measure: eject geometry audit (code constants) + ROI.
Root-cause sawal: bolt kyun patli grey strip parhta hai?
Usage: gx_measure.py <tag>   (tag=gw-after before, gx-after after)"""
import sys, statistics as st
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "gw-after"

# (port sx,sz,cy, bolt r, bolt cy, bolt verts, receiver half-w mm)
# GW constants builder code se; GX mein bolt flat prism (r=None)
GEO = {
 "viper":    (75,26,-27.0, 8.5,-20.0, 8, 26.0),
 "bear":     (70,24,-26.0, 8.5,-19.5,20, 24.0),
 "wasp":     (58,22,-28.5, 7.5,-22.5,23, 27.0),
 "falcon":   (72,21,-29.0, 9.5,-22.5,27, 28.0),
 "marksman": (62,16,-24.0, 8.5,-17.5,22, 23.0),
 "longshot": (75,17,-29.0, 9.0,-22.5,25, 28.5),
 "buzzsaw":  (70,24,-36.0, 8.0,-30.0,20, 35.0),
 "ridge":    (82,20,-25.5, 8.0,-29.45,27, 23.5),
 "kite":     (62,13,-23.5, 6.5,-18.5,17, 22.0),
 "hornet":   (66,24,-29.5, 8.0,-23.5,23, 28.5),
 "pump":     (72,19,-26.0, 7.5,-20.0,29, 24.5),
}
print("== eject geometry (GW constants, mm): lips 3.5+3.5 kha jati hain")
for g,(sx,sz,cy,r,bcy,v,rw) in GEO.items():
    open_h = sz - 7.0
    bolt_outer = bcy - r
    lip_outer = cy - 2.0
    print(f"{g:9s} port {sx}x{sz} open_h={open_h:.0f} bolt_dia={2*r:.0f} "
          f"bolt_outer={bolt_outer:.1f} lip_outer={lip_outer:.1f} "
          f"recv_face={-rw:.1f} bolt_proud_recv={-rw-bolt_outer:+.1f} "
          f"bolt_cyl_tris={4*v-4}")

def roi(name, shot, box):
    try:
        im = Image.open(f"screenshots/v88ew-{tag}-{shot}.png").convert("L")
    except FileNotFoundError:
        print(name, "MISSING", shot); return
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
roi("kite_eject", "close-recv-kite", (900,250,1300,450))
roi("viper_eject", "close-recv-viper", (950,250,1350,450))
roi("pistol_slide", "close-recv-pistol", (300,150,1800,420))
roi("pistol_barrel", "close-recv-pistol", (400,180,1750,300))
roi("marksman_checker", "close-fitted-marksman", (700,650,1250,900))
roi("crossbow_guard_cornerBL", "close-grip-crossbow", (1085,435,1145,495))
roi("crossbow_guard_cornerBR", "close-grip-crossbow", (1330,435,1395,495))
try:
    px = Image.open(f"screenshots/v88ew-{tag}-close-grip-crossbow.png").convert("L").load()
    prof=[]
    for x in range(1100,1380,4):
        ys=[y for y in range(380,620) if px[x,y]<70]
        prof.append(max(ys) if ys else 0)
    steps=sum(1 for a,b in zip(prof,prof[1:]) if abs(b-a)>=3)
    print("crossbow_guard_bottom_steps>=3px", steps, "range", min(prof), max(prof))
except FileNotFoundError:
    print("crossbow guard shot MISSING")
