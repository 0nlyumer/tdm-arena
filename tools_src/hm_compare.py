#!/usr/bin/env python3
"""HM wide compares: before hh-after, after hm-after. 1920 wide."""
from PIL import Image, ImageDraw
S = "screenshots/"
GUNS = ["viper","bear","wasp","falcon","marksman","longshot","buzzsaw",
        "ridge","kite","hornet","pistol","pump","crossbow"]
def load(n, w=960):
    im = Image.open(S+n).convert("RGB")
    return im.resize((w, int(im.height*w/im.width)))
for g in GUNS:
    rows = [[(f"v88ew-hh-after-close-recv-{g}.png", f"BEFORE HH {g} recv"),
             (f"v88ew-hm-after-close-recv-{g}.png", f"AFTER HM {g} recv diag+tanband+checker+guard+ridge")],
            [(f"v88ew-hh-after-armory-{g}.png", f"BEFORE HH {g} armory"),
             (f"v88ew-hm-after-armory-{g}.png", f"AFTER HM {g} armory")]]
    cw, lh = 960, 30
    rh = [max(load(n).height for n,_ in r)+lh for r in rows]
    c = Image.new("RGB",(cw*2,sum(rh)),(24,24,28)); d=ImageDraw.Draw(c); y=0
    for r,row in enumerate(rows):
        for i,(n,lab) in enumerate(row):
            c.paste(load(n),(i*cw,y+lh)); d.text((i*cw+10,y+8),lab,fill=(255,255,0))
        y+=rh[r]
    c.save(S+f"v88ew-hm-compare-{g}.png"); print(g,c.size)
tiles=[]
for g in GUNS:
    tiles.append((g,load(f"v88ew-hm-after-close-recv-{g}.png",640)))
cols=4; rows=(len(tiles)+cols-1)//cols; th=tiles[0][1].height+24
c=Image.new("RGB",(640*cols,th*rows),(24,24,28)); d=ImageDraw.Draw(c)
for i,(g,im) in enumerate(tiles):
    x,y=(i%cols)*640,(i//cols)*th
    c.paste(im,(x,y+24)); d.text((x+10,y+6),g,fill=(255,255,0))
c.save(S+"v88ew-hm-montage-recv.png"); print("montage",c.size)
