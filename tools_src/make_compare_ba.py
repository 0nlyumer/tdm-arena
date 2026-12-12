#!/usr/bin/env python3
"""Child BA composites from AU (before) + BA (after) screenshots."""
from PIL import Image, ImageDraw
S="screenshots/"
def load(n,w=640):
    im=Image.open(S+n).convert("RGB"); h=int(im.height*w/im.width)
    return im.resize((w,h))
def grid(rows,out,label_h=28):
    cols=max(len(r) for r in rows)
    cw=max(load(n).width for r in rows for n,_ in r)
    rh=[max(load(n).height for n,_ in r)+label_h for r in rows]
    canvas=Image.new("RGB",(cw*cols,sum(rh)),(24,24,28))
    d=ImageDraw.Draw(canvas); y=0
    for r,row in enumerate(rows):
        x=0
        for n,lab in row:
            im=load(n); canvas.paste(im,(x,y+label_h))
            d.text((x+8,y+7),lab,fill=(255,255,255)); x+=cw
        y+=rh[r]
    canvas.save(S+out); print(out,canvas.size)
grid([[("v64au-char9-fringe.png","AU char9 fringe"),("v65ba-char9-fringe.png","BA char9 fringe")],
      [("v64au-char5-neckfront.png","AU char5 neck/tattoo"),("v65ba-char5-neckfront.png","BA char5 neck/tattoo")],
      [("v64au-lobbygrip-left.png","AU lobby left grip"),("v65ba-lobbygrip-left.png","BA lobby left grip")]],
     "v65ba-before-after.png")
grid([[("v65ba-char%d-facefront.png"%c,"BA char%d face"%c) for c in range(5,10)]],
     "v65ba-faces-composite.png")
grid([[("v65ba-sneeze-%d.png"%i,"sneeze %d"%i) for i in range(3)],
      [("v65ba-sneeze-%d.png"%i,"sneeze %d"%i) for i in range(3,6)]],
     "v65ba-sneeze-sequence.png")
grid([[("v65ba-char5-full.png","BA char5"),("v65ba-char9-full.png","BA char9"),
       ("v65ba-height-lineup.png","BA height lineup 1-9")]],
     "v65ba-sheet-composite.png")
