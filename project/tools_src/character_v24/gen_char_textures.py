"""v2.4 character clothing textures (original, PIL-painted from sheet colours)."""
import random, math
from PIL import Image, ImageDraw, ImageFilter
OUT="/home/hatch/workspace/game-tdm/project/assets/textures/"
S=512
def base(col, noise=10, weave=6, seed=1):
    random.seed(seed)
    im=Image.new("RGB",(S,S),col); px=im.load()
    for y in range(S):
        for x in range(S):
            n=random.randint(-noise,noise)+ (weave if (x+y)%2==0 else -weave//2)
            px[x,y]=tuple(max(0,min(255,c+n)) for c in col)
    return im
def save(im,name): im.save(OUT+name,quality=90); print(name)
# denim: blue, diagonal twill, faded streaks
im=base((52,82,128),8,4,2); d=ImageDraw.Draw(im,'RGBA')
for i in range(-S,S,3): d.line([(i,0),(i+S//2,S)],fill=(255,255,255,14),width=1)
for i in range(60):
    x=random.randint(0,S); d.line([(x,0),(x+random.randint(-20,20),S)],fill=(190,205,230,16),width=random.randint(2,7))
save(im.filter(ImageFilter.GaussianBlur(0.6)),"char_denim.jpg")
# check shirt: black/white buffalo check (tile = 2x2 checks)
im=Image.new("RGB",(S,S),(238,238,236)); d=ImageDraw.Draw(im,'RGBA')
c=S//2
d.rectangle([0,0,c,S],fill=(18,18,20,215)); d.rectangle([0,0,S,c],fill=(18,18,20,150))
random.seed(3)
for i in range(4000):
    x,y=random.randint(0,S-1),random.randint(0,S-1); v=random.randint(-14,14)
    p=im.getpixel((x,y)); im.putpixel((x,y),tuple(max(0,min(255,q+v)) for q in p))
save(im,"char_check.jpg")
# quilted olive bomber: diamond stitch
im=base((86,96,62),7,3,4); d=ImageDraw.Draw(im,'RGBA')
step=128
for i in range(-S,2*S,step):
    d.line([(i,0),(i+S,S)],fill=(40,46,28,200),width=5)
    d.line([(i,0),(i-S,S)],fill=(40,46,28,200),width=5)
    d.line([(i+4,0),(i+S+4,S)],fill=(150,160,115,90),width=2)
    d.line([(i+4,0),(i-S+4,S)],fill=(150,160,115,90),width=2)
save(im.filter(ImageFilter.GaussianBlur(0.8)),"char_quilt.jpg")
save(base((26,26,28),9,5,5),"char_hoodie.jpg")          # black fleece
save(base((92,100,66),9,4,6),"char_cargo_olive.jpg")    # olive cargo
save(base((38,48,74),8,4,7),"char_navy.jpg")            # navy pants
save(base((168,152,112),9,4,8),"char_khaki.jpg")        # khaki shorts
save(base((242,242,238),6,3,9),"char_tee_white.jpg")
save(base((22,22,24),7,3,10),"char_tee_black.jpg")
im=base((104,70,44),12,2,11); d=ImageDraw.Draw(im,'RGBA')
for i in range(90):
    x,y=random.randint(0,S),random.randint(0,S)
    d.line([(x,y),(x+random.randint(-40,40),y+random.randint(-8,8))],fill=(60,38,22,60),width=1)
save(im,"char_leather_brown.jpg")
save(base((232,232,230),8,3,12),"char_sneaker_white.jpg")
save(base((44,46,50),9,3,13),"char_sneaker_dark.jpg")
