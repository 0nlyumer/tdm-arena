# Side-by-side: left PUBG reference (internal only), right hamara character.
# Re-run jab child H ke after shots aa jayen: after > before auto-prefer.
from PIL import Image, ImageDraw, ImageFont
import os, glob
ROOT="/home/hatch/workspace/game-tdm"
REF=f"{ROOT}/reference/weapon-hold"; SHOT=f"{ROOT}/screenshots"
def font(sz):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if os.path.exists(p): return ImageFont.truetype(p,sz)
    return ImageFont.load_default()
def ours(wid):
    for tag in ("v58j","after","before"):
        f=f"{SHOT}/v57hold-{tag}-lobby-{wid}.png"
        if os.path.exists(f): return f,tag
    return None,None
SETS=[
 ("ar","AR — across chest, dono haath","ar-lobby-m416-across-chest.jpg","bear","v57-after-lobby-p47.png"),
 ("smg","SMG — right haath raised, muzzle up","smg-lobby-uzi-raised.jpg","wasp",None),
 ("sniper","SNIPER — kandhay par, barrel peeche","sniper-lobby-kar98-shoulder.jpg","marksman",None),
 ("lmg","LMG — low carry, muzzle down-forward","lmg-lobby-m249.jpg","buzzsaw",None),
 ("pistol","PISTOL — right haath raised, muzzle up","pistol-lobby.jpg","pistol",None),
 ("melee","MELEE PAN — right haath aloft","melee-pan-aloft.jpg","pan",None),
 ("shotgun","SHOTGUN — across waist, pump fore-end","shotgun-lobby-2.jpg","twin",None),
 ("dmr","DMR — vertical raise / across chest","dmr-lobby-mini14.jpg","kite",None),
 ("crossbow","CROSSBOW — across body, limbs horizontal","crossbow-lobby-2.jpg","crossbow",None),
 ("run","RUN — sprint low-ready","tdm-run-yt-thumb.jpg",None,"v57-after-run-p47.png"),
]
PW,PH,LH=960,760,64
for key,title,ref,wid,fallback in SETS:
    of,tag=(ours(wid) if wid else (None,None))
    if tag=="before" and fallback: of,tag=None,None  # C-after character-visible > H-before gun-only
    if not of and fallback and os.path.exists(f"{SHOT}/{fallback}"):
        of,tag=f"{SHOT}/{fallback}","child-C after"
    if not of:
        print("SKIP (hamara shot abhi nahi)",key); continue
    canvas=Image.new("RGB",(PW*2,PH+LH),(18,18,22)); d=ImageDraw.Draw(canvas)
    for i,(path,label) in enumerate([(f"{REF}/{ref}","REFERENCE (PUBG, internal only)"),
                                     (of,f"HAMARA — {os.path.basename(of)}")]):
        im=Image.open(path).convert("RGB")
        # centre-crop to panel aspect
        ta=PW/PH; a=im.width/im.height
        if a>ta:
            w=int(im.height*ta); x=(im.width-w)//2; im=im.crop((x,0,x+w,im.height))
        else:
            h=int(im.width/ta); y=(im.height-h)//2; im=im.crop((0,y,im.width,y+h))
        canvas.paste(im.resize((PW,PH)),(i*PW,LH))
        d.rectangle([i*PW,0,(i+1)*PW,LH],fill=(30,30,38) if i==0 else (70,50,10))
        d.text((i*PW+18,10),label,font=font(30),fill=(255,220,90))
        d.text((i*PW+18,40),title,font=font(24),fill=(255,255,255))
    out=f"{SHOT}/weapon-hold-compare-{key}.png"; canvas.save(out)
    print("OK",out,tag)
# Lobby options comparison: D options (jo tayyar hon) + reference strip
d_opts=sorted(glob.glob(f"{SHOT}/v57-lobbybg*-char.png")) or sorted(glob.glob(f"{SHOT}/v57-lobbybg*.png"))
refs=[f"{ROOT}/reference/lobby-hires/lobby-futuristic.jpg",
      f"{ROOT}/reference/lobby-hires/lobby-cosmic.jpg",
      f"{ROOT}/reference/lobby-hires/lobby-new-interface.jpg"]
panels=[(r,"REFERENCE "+os.path.basename(r)) for r in refs if os.path.exists(r)]
panels+=[(o,"HAMARA D: "+os.path.basename(o)) for o in d_opts]
if panels:
    pw=640; ph=480; lh=56; cols=3; rows=(len(panels)+cols-1)//cols
    canvas=Image.new("RGB",(cols*pw,rows*(ph+lh)),(18,18,22)); d=ImageDraw.Draw(canvas)
    for i,(path,label) in enumerate(panels):
        x,y=(i%cols)*pw,(i//cols)*(ph+lh)
        im=Image.open(path).convert("RGB"); ta=pw/ph; a=im.width/im.height
        if a>ta:
            w=int(im.height*ta); xx=(im.width-w)//2; im=im.crop((xx,0,xx+w,im.height))
        else:
            h=int(im.width/ta); yy=(im.height-h)//2; im=im.crop((0,yy,im.width,yy+h))
        canvas.paste(im.resize((pw,ph)),(x,y+lh))
        d.rectangle([x,y,x+pw,y+lh],fill=(70,50,10) if "HAMARA" in label else (30,30,38))
        d.text((x+14,y+14),label,font=font(26),fill=(255,220,90))
    out=f"{SHOT}/weapon-hold-compare-lobby-options.png"; canvas.save(out)
    print("OK",out,[os.path.basename(p) for p,_ in panels])
