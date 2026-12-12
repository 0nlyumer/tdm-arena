# Child CC — Guns core batch (falcon P-SCAR, pump P-1897, kite P-SKS, marksman P-98)

Date: 2026-12-13. BZ/CB system + shared_tex se aglay 4 core guns.
Codename mapping `guns-audit-bw/scores.csv` se verify: P-SCAR=falcon
(52), P-1897=pump (52), P-SKS=kite (51), P-98=marksman (50).
No commit/release/version. Live Content12 barqarar (export-pack sirf
/tmp check, phir delete). CA/CD/CE character concurrent thay — heavy
runs gap dekh kar sequential chalaye; chand dafa un ka naya run mere
build ke darmiyan shuru ho gaya, memory phir bhi theek rahi, koi OOM
nahi.

## Shared texture — naye set

- Naye shared set: `tex_tan`, `tex_tan_light`, `tex_tan_dark`,
  `tex_walnut` (har ek base/normal/rough, 12 files, **1,570,913 B**).
  Tan ab poly-stipple kind hai (pehle metal machining parhta tha),
  GunTanDark flat slab ki jagah textured. Shared kul ab **4,028,228 B**
  (32 texture files).
- Purane shared (metal/poly/wood/bakelite/magsteel/decal_cb) rebuild
  par **byte-identical** nikle — `cb_shared_tex.py` conflict error
  nahi aaya, duplicate embedded kahin nahi (12 GLB mein embedded
  images = 0, sab relative URI, LOD `../models_v03/shared_tex/...`).
- Naye 12 `.import` par `mipmaps/generate=true` flip kiya (CB rule).
- Pipeline wahi: builder/detail → `bz_postprocess.sh` →
  `cb_shared_tex.py` → LOD regen → LOD externalize `--discard` →
  import → harness. `picatinny()` ko material param mila (falcon rail
  tan-dark, baqi guns default metal — purane caller nahi badle).

## Batch guns — kya kiya

**Falcon P-SCAR:** loft boot stock (notch stations) + loft cheek
riser, hinge recess + domed pin, upper/lower recess dono taraf
(tan-dark inner), eject recess frame + bolt/extractor, asal
picatinny (tan-dark) + rail numbers, gol charging knob, loft grip
palm swell + recess panels, loft handguard + vent holes dono taraf,
loft foregrip attach, decals (P-SCAR FALCON upper par — pehle
selector ke peechay chhupta tha, crop mein pakra aur theek kiya /
5.56 NATO far / SAFE SEMI AUTO / serial).
**Pump P-1897:** loft wood stock (cheek panel outline khatam),
wrist recess, receiver recess dono taraf, eject recess frame +
shell rim, hammer domed pin, **corncob gol ribs** (loft sleeve +
11 cyl ribs + groove rings, box ribs khatam), tube-cap knurl ring,
decals (P-1897 PUMP / 12 GAUGE / serial), sling loop AABB ke andar
trim (pehle height +31mm ja rahi thi).
**Kite P-SKS:** loft one-piece wood stock, gol silver bolt carrier
loft + gol charging knob, receiver recess dono taraf, eject recess
frame, loft upper handguard + vent holes dono taraf, flush fixed
mag loft + recess + hinge, bayonet fuller dono taraf, decals
(P-SKS KITE / 7.62X39 / serial).
**Marksman P-98:** loft walnut stock + loft top handguard (cheek
prism/groove lines khatam), wrist/sling recess, receiver recess
dono taraf, eject recess frame + extractor, band grooves,
floorplate recess + latch, flattened gol bolt knob, decals
(P-98 MARKSMAN / 7.62X54R / serial).

## Numbers (measured)

| | falcon | pump | kite | marksman |
|---|---|---|---|---|
| Tris pehle → ab (attach samet) | 12,244 → **17,788** | 4,592 → **10,274** | 4,756 → **12,250** | 4,924 → **12,046** |
| LOD1 / LOD2 tris | 9,258 / 4,811 | 5,263 / 2,694 | 6,514 / 3,452 | 6,176 / 3,164 |
| GLB geometry (LOD0) | 751,816 | 437,828 | 503,724 | 504,676 |
| LOD0+1+2 pehle → ab | 3,410,128 → 1,567,316 | 1,646,852 → 895,728 | 1,899,460 → 1,081,456 | 1,412,168 → 1,041,864 |
| Bare AABB lambai | 0.889 **exact** | 1.025 **exact** | 1.023 **exact** | 1.113 **exact** |
| grip/fore frac | .303/.610 exact | .34/.662 exact | .31/.63 exact | .216/.452 exact |

AABB height falcon .325→.322, pump .147→.152, kite .184→.185,
marksman .196 exact. Width falcon .116→.117, pump .057→.061,
kite .085→.086, marksman .099 exact. Stand rh_grip .050–.051 sab.
4 guns geometry kul pehle 8,368,608 → ab 4,586,364 B; naye shared
set 1,570,913 B ek dafa — detailing ~2.4× tris phir bhi kul kam.

## Verification

Harness `project/scripts/dev_v72cc_guns.gd` + scene (CB pattern):
armory, far side, top, receiver/stock/mag close, far receiver
close, attach bare/full, shared-tex material check, LOD attach
node, stand grip — **before aur after2 same camera, after2
fails=0** (logs/cc-before.log, cc-after2.log; pehle after run mein
kite/marksman lambai +2mm aur pump height +31mm pakri, trim karke
dobara build + harness). Before TEX check fail tha (purane flat
GunMetalMid/MagSteel par albedo null) — ab ok=14/6/14/9, null=0.
Import clean, 0 SCRIPT ERROR (logs/cc-import3.log; darmiyan wale
import mein CD ke character_look parse errors thay, un ke fix ke
baad saaf). Sab 12 GLB extensionsRequired=none, validate no errors
(tangent-space warning purani hai, Godot runtime generate karta
hai). Screenshots 40+40 + compare: `screenshots/v72cc-{before,
after2}-*.png`, `v72cc-compare-{falcon,pump,kite,marksman}.png`.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cc-content-check.pck` chalaya —
32/32 shared_tex `.import` + un ki `.godot/imported/*.ctex`
(naye tan/walnut samet) pack mein store hue, 4 gun GLB + 8 LOD bhi.
PCK delete kar diya, Content12/version nahi chhua. Note: purani
orphan extracted `gun_*_tex_*.png` files bhi pack mein jaati hain
(CB gap barqarar) — commit scope parent tay kare.

## Sakht rescore (BW rubric, close crop dekh kar)

| Category | falcon 52→ | pump 52→ | kite 51→ | marksman 50→ |
|---|---|---|---|---|
| Silhouette | 7 | 7 | 7 | 7 |
| Receiver | 5→6 | 6→7 | 5→6 | 5→6 |
| Screws/selector/charging | 5→6 | 5→6 | 5→6 | 5→6 |
| Rail slots | 6→8 | 3 | 3→4 | 3 |
| Mag ribs/curve | 5→6 | 4→6 | 4→6 | 4→5 |
| Stock/grip texture | 4→6 | 4→6 | 4→6 | 4→6 |
| Barrel/muzzle/sights | 5→6 | 5→6 | 5→6 | 5→6 |
| Surface/wear/engraving | 4→7 | 4→7 | 4→7 | 4→7 |
| Attachments fit | 6 | 6 | 6 | 6 |
| Held/lobby | 5→6 | 8 | 8 | 7 |
| **Total** | **52 → 64%** | **52 → 62%** | **51 → 62%** | **50 → 59%** |

Pilot (65/68) se neeche imaandari se, CB batch (60–64) ke barabar
band mein.

## Honest gaps

- Recess panel andar ab bhi flat plate hai (BZ/CB gap barqarar);
  falcon upper recess ka tan-dark inner qareeb se bara dark
  rectangle parhta hai.
- Wrist recess frame bakelite checker ki wajah se dashed/stitched
  rectangle lagta hai (pump/kite/marksman crops mein wazeh) — inner
  wood karne se halka hua, frame ab bhi ajnabi hai.
- Wood grain qareeb se regular horizontal stripes hai; falcon cheek
  riser dark loaf hai, mag bohat kaala, vent holes kaalay dots.
- Marksman bolt ball bohat kaala gola hai; kite fixed mag ab bhi
  kuch slab hai; eject bolt silver rectangle hi hai (frame ke andar).
- Decal font pixel-style hai; attachments khud detail nahi hue —
  sirf fit verify. Phase C attachment round baqi.
- Phone touch/gyro/FPS test nahi hua. Baqi guns nahi chhue
  (buzzsaw/longshot/twin/pistol/crossbow/melee baqi hain).

## Agla qadam

P1 baqi (buzzsaw P-249 / longshot P-AWM / twin P-686 / pistol P-92)
yehi pipeline se; longshot par green set, twin par nickel set shared
mein add hoga, mipmaps flip yaad rakhna.
