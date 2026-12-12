# Child CG — Guns remaining firearms (buzzsaw P-249, longshot P-AWM, twin P-686, pistol P-92)

Date: 2026-12-13. BZ/CB/CC system + shared_tex se aakhri 4 firearms.
Codename mapping `guns-audit-bw/scores.csv` se verify: P-249=buzzsaw
(56), P-AWM=longshot (53), P-686=twin (46), P-92=pistol (43).
No commit/release/version. Live Content12 barqarar (export-pack sirf
/tmp check, phir delete). CF QA concurrent tha — heavy runs (Blender/
Godot) us ke process dekh kar sequential chalaye, koi OOM nahi.

## Shared texture — naye set

- Naye shared set: `tex_green` (camo), `tex_nickel`, `tex_beltbox`
  (canvas stipple) — har ek base/normal/rough, 9 files,
  **1,032,590 B**. Shared kul ab **5,060,818 B** (41 texture files).
- `GunReceiverGrey` (buzzsaw plates) aur `GunSteelBright` (pistol
  barrel/eject bolt) ab shared `tex_metal` PBR par hain — flat slab
  khatam, naya texture pack mein nahi barha.
- Purane shared rebuild par **byte-identical** nikle —
  `cb_shared_tex.py` conflict error nahi aaya, duplicate embedded
  kahin nahi (12 GLB mein embedded images = 0, sab relative URI,
  LOD `../models_v03/shared_tex/...`).
- Naye 9 `.import` par `mipmaps/generate=true` flip + re-import (CB rule).
- Pipeline wahi: builder/detail → `bz_postprocess.sh` →
  `cb_shared_tex.py` → LOD regen → LOD externalize `--discard` →
  import → harness.

## Batch guns — kya kiya

**Buzzsaw P-249:** loft stock + loft cheek (wedge/panel slab khatam),
stock recess + stiffening ribs, loft feed cover, asal picatinny +
rail numbers, eject recess frame + bolt, gol charging knob, loft
grip + recess panels, loft belt box + ext belt box (canvas PBR,
TDM ARENA decal), loft heat shield + vent holes dono taraf, loft
carry handle (groove teeth khatam), loft foregrip attach, decals
(P-249 BUZZSAW feed cover / 5.56 NATO far / SAFE AUTO / serial).
**Longshot P-AWM:** loft thumbhole stock (butt/cheek/spine/bar/grip
pillar, hole barqarar), domed riser knobs, receiver recess dono
taraf, eject recess frame + bolt, asal picatinny + rail numbers,
flattened gol bolt knob, mag/ext-mag loft ribs, loft forend +
vent holes dono taraf + recess, gol monopod, muzzle knurl ring,
decals (P-AWM LONGSHOT / 300 WIN MAG far / TDM ARENA forend).
**Twin P-686:** loft walnut stock + wrist checkering recess, nickel
engraved recess plate dono taraf (medallion/scroll barqarar), domed
hinge pin, barrel chamber step rings, loft schnabel forend +
checkering recess, choke knurl rings attach, bullet-loop backing
panel, decals (P-686 TWIN stock / 12 GAUGE far / serial).
**Pistol P-92:** loft alloy frame/dustcover + frame recess dono
taraf, loft slide bridges, gehre serration grooves, barrel shared
PBR (white slab khatam) + muzzle knurl, loft grip + bakelite
checker recess panels + torx panel/frame screws, ext-mag loft,
decals (P-92 PISTOL / 9X19 far).

## Numbers (measured)

| | buzzsaw | longshot | twin | pistol |
|---|---|---|---|---|
| Tris pehle → ab (attach samet) | 11,668 → **19,834** | 6,068 → **16,560** | 6,440 → **10,542** | 4,488 → **7,920** |
| LOD1 / LOD2 tris | 10,246 / 5,286 | 8,637 / 4,498 | 5,334 / 2,697 | 4,286 / 2,307 |
| GLB geometry (LOD0) | 866,740 | 683,336 | 466,372 | 339,056 |
| LOD0+1+2 pehle → ab | 2,613,916 → 1,785,600 | 2,157,280 → 1,436,124 | 2,609,128 → 951,764 | 1,382,788 → 737,752 |
| Bare AABB lambai | 1.040 **exact** | 1.253 **exact** | 1.085 **exact** | 0.222 **exact** |
| grip/fore frac | .262/.540 exact | .220/.462 exact | .250/.534 exact | .200/.420 exact |

AABB height buzzsaw .321 exact, longshot .235→.234, twin .196
exact, pistol .215 exact. Width buzzsaw .126→.128, longshot
.124→.122, twin .061→.062, pistol .048 exact. Stand rh_grip
.050–.051 sab. 4 guns geometry kul pehle 8,763,112 → ab
4,911,240 B; naye shared set 1,032,590 B ek dafa — detailing
~1.9× tris phir bhi kul kam.

## Verification

Harness `project/scripts/dev_v74cg_guns.gd` + scene (CC pattern):
armory, far side, top, receiver/stock/mag close, far receiver
close, attach bare/full, shared-tex material check, LOD attach
node, stand grip — **before aur after2 same camera, after2
fails=0** (logs/cg-before.log, cg-after2.log; pehle after run mein
longshot lambai +2mm, twin width +11mm, buzzsaw width +3mm aur
chand recess slab pakray, trim karke dobara build + harness).
Before TEX check fail tha (purane flat green/nickel/beltbox/grey/
bright par albedo null) — ab ok=20/14/8/13, null=0. Import clean,
0 SCRIPT ERROR (logs/cg-import3.log). Sab 12 GLB
extensionsRequired=none, validate no errors (tangent-space
warning purani hai, Godot runtime generate karta hai).
Screenshots 40+40 + compare: `screenshots/v74cg-{before,
after2}-*.png`, `v74cg-compare-{buzzsaw,longshot,twin,pistol}.png`.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cg-content-check.pck` chalaya —
41/41 shared_tex `.import` + un ki `.godot/imported/*.ctex`
(naye green/nickel/beltbox samet) pack mein store hue, 4 gun GLB
bhi. PCK delete kar diya, Content12/version nahi chhua. Note:
purani + nayi orphan extracted `gun_*_tex_*.png` files bhi pack
mein jaati hain (CB/CC gap barqarar) — commit scope parent tay kare.

## Sakht rescore (BW rubric, close crop dekh kar)

| Category | buzzsaw 56→ | longshot 53→ | twin 46→ | pistol 43→ |
|---|---|---|---|---|
| Silhouette | 7 | 7 | 6→7 | 6 |
| Receiver | 6 | 5→6 | 4→6 | 4→6 |
| Screws/selector/charging | 6→7 | 5→6 | 4→6 | 4→7 |
| Rail slots | 5→8 | 5→8 | 4 | 3 |
| Mag ribs/curve | 5→6 | 4→6 | 3 | 4→5 |
| Stock/grip texture | 4→6 | 5→6 | 4→6 | 3→6 |
| Barrel/muzzle/sights | 6 | 6 | 5→6 | 4→6 |
| Surface/wear/engraving | 4→7 | 4→7 | 4→7 | 4→7 |
| Attachments fit | 6 | 6 | 5→6 | 5→6 |
| Held/lobby | 7 | 6 | 7 | 6 |
| **Total** | **56 → 66%** | **53 → 64%** | **46 → 58%** | **43 → 58%** |

Pilot (65/68) ke aas-paas sirf buzzsaw, baqi CB/CC band (58–64)
mein imaandari se. Is batch ke baad saaray 13 firearms BZ system
par hain; crossbow + melee (P2) baqi hain.

## Honest gaps

- Recess panel andar ab bhi flat plate hai (BZ/CB/CC gap barqarar);
  buzzsaw stock recess aur twin wrist/forend recess qareeb se
  rectangle plate parhte hain, longshot grip recess ka frame
  halka green outline lagta hai.
- Vent holes kaalay dots hain (buzzsaw shield, longshot forend);
  buzzsaw receiver plates ab bhi kuch flat hain, belt box decal
  strap/latch ke peechay aadha chhupta hai.
- Wood grain qareeb se regular horizontal stripes hai (twin);
  nickel plate ab bhi grey slab ke qareeb hai, medallion kaalay
  dots parhte hain.
- Pistol bakelite checker ke diamond bare aur bhooray hain (asal
  grip panel kaala hona chahiye tha); frame recess plate bara
  dark rectangle hai, decal font pixel-style hai.
- Attachments khud detail nahi hue — sirf fit verify. Phase C
  attachment round baqi. Phone touch/gyro/FPS test nahi hua.

## Agla qadam

P2 batch (crossbow + melee 4) yehi pipeline se; phir attachments
detail round (scope turret/red dot/suppressor/foregrip/laser).
