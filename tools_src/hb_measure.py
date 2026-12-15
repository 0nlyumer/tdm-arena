#!/usr/bin/env python3
"""HB measure: carrier plate root cause + falcon cover + rough-tex audit + ROI.
Usage: hb_measure.py <tag>  (gx-after before, hb-after after)"""
import sys, statistics as st, struct, json
from PIL import Image
tag = sys.argv[1] if len(sys.argv) > 1 else "gx-after"

# gun: port sx,sz, eject cy, carrier sx, hh, carrier cy_outer (mm, GX constants)
GEO = {
 "viper":    (75,29,-27.0, 56,11.1,-28.0),
 "bear":     (70,25,-26.0, 52, 9.4,-27.0),
 "wasp":     (58,25,-28.5, 42, 9.4,-30.0),
 "falcon":   (72,24,-29.0, 44, 8.9,-30.0),
 "marksman": (62,19,-24.0, 40, 6.8,-25.0),
 "longshot": (75,20,-29.0, 46, 7.2,-30.0),
 "buzzsaw":  (70,27,-36.0, 42,10.2,-37.0),
 "kite":     (62,17,-23.5, 42, 5.9,-24.5),
 "hornet":   (66,24,-29.5, 38, 8.9,-30.5),
 "pump":     (72,21,-26.0, 48, 7.7,-27.0),
}
print("== carrier fill/recess (GX constants, mm): plate read kyun?")
for g,(sx,sz,cy,csx,hh,co) in GEO.items():
    open_h, open_l = sz-3.2, sx-3.2
    print(f"{g:9s} open {open_l:.1f}x{open_h:.1f} carrier {csx}x{2*hh:.1f} "
          f"fill_h={2*hh/open_h:.2f} fill_l={csx/open_l:.2f} "
          f"recess_behind_lip={(cy-2.0)-co:+.1f}mm cavity_topbot={(open_h-2*hh)/2:.1f}mm")
print("falcon eject_cover box 78x26 th3 cy=-29.5 outer=-31.0 vs carrier face -30.0"
      " -> cover 1.0mm carrier ke SAAMNE, port pura dhaka (carrier invisible)")

print("== GLB material rough audit: roughF None=1.0, effective=texel G (~0.37 metal)")
for name in ["gun_pistol_world","gun_m4a1_world","gun_bolt_rifle_ph"]:
    d=open(f"project/assets/models_v03/{name}.glb","rb").read()
    ln=struct.unpack("<I",d[12:16])[0]; g=json.loads(d[20:20+ln])
    for m in g["materials"]:
        if m["name"] in ("GunMetalMatte","GunBoltSilver","GunWalnutChecker","GunMetalDark"):
            pr=m.get("pbrMetallicRoughness",{})
            print(f" {name} {m['name']} roughF={pr.get('roughnessFactor')} "
                  f"metalF={pr.get('metallicFactor')} mrTex={'metallicRoughnessTexture' in pr} "
                  f"baseTex={'baseColorTexture' in pr} baseF={pr.get('baseColorFactor')}")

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

for g in GEO:
    roi(f"{g}_recvband", f"close-recv-{g}", (600,300,1400,700))
roi("viper_eject", "close-recv-viper", (950,250,1350,450))
roi("falcon_eject", "close-recv-falcon", (1000,230,1400,430))
roi("hornet_eject", "close-recv-hornet", (850,380,1150,520))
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
