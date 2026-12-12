# Child CI — Crossbow + melee + attachments detailing

Date: 2026-12-13. BZ/CB/CC/CG system + shared_tex se aakhri P2 batch
(PLAN-BW: crossbow 42, pan 48, machete 50, crowbar 40, sickle 38) +
attachments round (PLAN-BW Phase C.4). No commit/release/version.
Live Content13 barqarar (export-pack sirf /tmp check, phir delete).
CJ character concurrent tha — heavy runs (Blender/Godot) us ke process
dekh kar sequential chalaye, koi OOM nahi.

## Scope — attachments teen jagah hain, teeno detail hue

1. **Standalone GLB** `models_v07/attach_*.glb` (8): scope 2x/4x/8x,
   red dot, suppressor (muzzle), foregrip (grip), ext mag (mag),
   laser — naya builder `tools_src/build_attach_ci.py`, BZ shared_tex
   (`../models_v03/shared_tex/...` URI), node naam `attach_*` aur
   AABB/origin retain (optic swap fit).
2. **AJ overlay** `player.gd _aj_attachment_detail` (scopes holo/3x/6x,
   grips angled/thumb/half/light, mags quickdraw/ext-quickdraw,
   muzzle compensator/brake/flash/choke, stocks tactical/cheek-pad/
   bullet-loops, laser): knurl ticks, torx screws, ports, ribs,
   stitch/seam ticks — anchor/extents puranay, fit retain, sab parts
   `attach_aj_*` (LOD rules same).
3. **In-gun attach groups ke helpers** (`scope()` v40,
   `red_dot/suppressor/laser` v36): turret knurl, ring torx, lens
   depth, weld rings, clamp screws. Is round mein sirf crossbow
   rebuild hua; 13 firearms ke GLB nahi chhue (helpers aglay rebuild
   par un par bhi lagenge — fit extents exact rakhe hain).

## Shared texture — naye set

- Naye shared set: `tex_limb`, `tex_castiron`, `tex_blade`,
  `tex_crowbar_red` — har ek base/normal/rough, 12 files,
  **1,349,905 B**. Shared kul ab **6,410,723 B** (53 texture files).
  Blade machete/sickle dono par ek hi params (pehle base rang mukhtalif
  tha, shared conflict hota — normalize kiya).
- Purane shared rebuild par **byte-identical** — conflict error nahi,
  duplicate embedded kahin nahi (23 GLB mein embedded images = 0,
  sab relative URI, LOD/attach `../models_v03/shared_tex/...`).
- Naye 12 `.import` par `mipmaps/generate=true` flip + re-import.
- Pipeline wahi: builder → `bz_postprocess.sh` → `cb_shared_tex.py`
  → LOD regen → LOD externalize `--discard` → import → harness.

## Batch — kya kiya

**Crossbow P-Crossbow:** loft stock/cheek/grip/fore (slab prism
khatam), asal picatinny + rail numbers, rail/stock recess + decals
(P-CROSSBOW / TDM ARENA / serial), riser recess + torx, tapered split
limbs + limb pockets, eccentric cam groove/hub/axle/timing mark,
serving wrap rings, silencer ribs, carbon bolt rings/nock/brass
ferrule/broadhead, loft quiver + hood/brackets/torx, stirrup ribs,
scope detail (turret knurl, ring torx, lens depth, mag ring).
**Pan P-Pan:** cast-iron shared PBR, rim roll + steel wear ring,
seasoned floor rings, base recess, tapered handle + grooves, hanging
hole rim, domed rivets, helper handle.
**Machete:** blade shared PBR, grind bevel, fuller recess + lip dono
taraf, ricasso, loft guard, wood scale recess, domed rivets + brass
washers, lanyard tube, loft pommel, blade decal.
**Crowbar:** red shared PBR, hex shaft, paint chips, rubber grip
ribs + cap, tapered chisel + edge, curved claw arc segments, tapered
fork prongs.
**Sickle:** tapered 28-station arc blade, edge bevel, arc fuller,
22 fine teeth, turned loft handle + grooves, knurled brass ferrule +
domed pin, domed pommel cap.
**Standalone attachments:** scopes objective bell loft/lens
recess+depth/eyecup ribs/mag-ring knurl/turret knurl/windage+
parallax caps/ring torx; red dot hood recess/lens rings/knurled
turret/battery cap/clamp torx; suppressor weld rings/seams/rear
knurl/cap recess/decal; foregrip loft/finger ribs/recess/cap screw;
ext mag loft ribs/witness/decal 35; laser loft/recess/switch ribs/
lens ring/clamp.

## Numbers (measured)

| | crossbow | pan | machete | crowbar | sickle |
|---|---|---|---|---|---|
| Tris pehle → ab (attach samet) | 6,972 → **15,924** | 1,408 → **6,236** | 584 → **3,258** | 600 → **1,636** | 1,616 → **4,872** |
| LOD1 / LOD2 tris | 8,055 / 4,074 | 3,118 / 1,558 | 1,629 / 814 | 818 / 409 | 2,435 / 1,218 |
| LOD0+1+2 pehle → ab | 1,956,220 → 1,418,500 | 392,340 → 445,852 | 1,484,580 → 277,604 | 968,836 → 148,320 | 1,587,084 → 435,344 |
| Bare AABB lambai | 0.888 **exact** | 0.505 → 0.506 | 0.594 → 0.597 | 0.610 → 0.608 | 0.529 → 0.535 |
| grip/fore frac | .36/.66 exact | .06/.30 exact | .10/.35 exact | .20/.48 exact | .16/.34 exact |

AABB height crossbow bare .204→.207 (fitted .258→.259), pan
.054→.056, machete .090 exact, crowbar .125→.129, sickle
.347→.344. Width crossbow .728 exact, pan .304 exact, machete
.044→.046, crowbar .035→.036, sickle .038→.040. Stand rh_grip
crossbow .051→.050, melee .056–.063 pehle jaisa.

Standalone attachments (AABB pehle → ab, tris pehle → ab):
scope_2x .169×.074×.060 exact, 1,128→4,298; scope_4x
.212×.076×.065 exact, 1,128→4,298; scope_8x .260×.078×.071 exact,
1,128→4,298; red_dot .083×.080×.034→.038 width, 540→2,070;
suppressor .163×.046×.046→.164 lambai, 500→2,154; foregrip
.057×.107×.034→.035 width, 540→1,252; ext_mag
.100×.210×.030→.093×.213×.031, 1,080→812 (loft ribs geometry
halki); laser .070×.044×.026→.043×.027, 288→1,086.
Attach GLB kul 464,388 → 950,632 B (scope geometry bari hai);
5 weapons geometry 6,389,060 → 2,725,620 B; naye shared set
1,349,905 B ek dafa — kul net phir bhi ~1.8 MB kam.

## Verification

Harness `project/scripts/dev_v75ci_guns.gd` + scene (CG pattern):
armory, far side, top, close crops, far close, attach bare/full,
crossbow fitted scope+quiver, standalone 8 GLB (AABB/node/tex),
AJ overlay 10 combos (viper/falcon/longshot/pump/twin/crossbow —
holo, scope3/6 swap, brake/comp/flash/choke/suppressor,
angled/thumb/half/light/vertical, quickdraw/ext-quickdraw/extended,
tactical/cheek-pad/bullet-loops, laser), shared-tex check, LOD
attach node, stand grip — **before aur after same camera, after
fails=0** (logs/ci-before.log, ci-after2.log; pehle after run mein
falcon light combo asal mein vertical grip tha — theek karke dobara
chalaya, light grip visible=7). Before TEX check fail tha (unique
embedded limb/castiron/blade/crowbar par albedo null) — ab
ok=14/2/6/3/5, null=0; standalone tex ok=3–4, null=0. AJ visible
counts before→after: holo combo 26→36, scope3/brake/thumb 12→18,
scope6/flash/half 10→15, cheekpad 5→9, pump/twin choke-loops
6→8 (duplicate-naam nodes Godot `@` rename kar deta hai, count
asal parts se kam hai — shots mein detail wazeh hai). Import clean,
0 SCRIPT ERROR (logs/ci-import2.log; darmiyan wale import mein mere
AJ insertion ki 6 tooti lines parse error de rahi theen, fix karke
verify kiya). Sab 23 GLB extensionsRequired=none, embedded=0.
Screenshots 78+78 + compare: `screenshots/v75ci-{before,after}-*.png`,
`v75ci-compare-{crossbow,pan,machete,crowbar,sickle,attachments,aj}.png`.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ci-content-check.pck` chalaya —
53/53 shared_tex `.import` (naye limb/castiron/blade/crowbar samet)
+ touched weapon/attach/LOD GLB pack mein store hue. PCK delete kar
diya, Content13/version nahi chhua.

## Sakht rescore (BW rubric, close crop dekh kar)

| Category | crossbow 42→ | pan 48→ | machete 50→ | crowbar 40→ | sickle 38→ |
|---|---|---|---|---|---|
| Silhouette | 5→6 | 7 | 7 | 5→6 | 5→6 |
| Receiver/blade | 3→5 | 4→5 | 5 | 3→5 | 3→5 |
| Screws/selector | 3→6 | 4→6 | 5→6 | 3→4 | 3→5 |
| Rail/blade equiv | 4→8 | 3→4 | 4→5 | 3→4 | 4 |
| Mag/handle equiv | 3→5 | 3→4 | 4→5 | 3→4 | 3→4 |
| Stock/grip texture | 3→6 | 4→5 | 4→6 | 3→5 | 3→6 |
| Barrel/edge/sights | 4→5 | 4→5 | 5→6 | 4→6 | 4→5 |
| Surface/wear/engraving | 4→7 | 4→6 | 4→5 | 4→6 | 4→5 |
| Attachments fit | 5→6 | 5 | 5 | 5 | 5 |
| Held/lobby | 8 | 10 | 7 | 7 | 4 |
| **Total** | **42 → 61%** | **48 → 57%** | **50 → 61%** | **40 → 56%** | **38 → 54%** |

Attachments (standalone + AJ overlay) ka BW score pehle tha hi nahi;
close crop par imaandari se ~60–64 band (scope/red-dot sab se aagay,
ext-mag/laser peechay) — firearms ke CB/CC/CG band (58–66) ke
barabar, pilot (65/68) se oopar ka dawa nahi. Is round ke baad
saaray 18 weapons + attachments BZ system par hain.

## Honest gaps

- Crossbow side se limbs ab bhi kaalay slab hain, rail recess bara
  dark rectangle parhta hai, quiver hood grey slab hai, stirrup
  side view mein float lagta hai (pehle bhi tha), scope decal
  turret ke peechay aadha chhupta hai.
- Pan side view ab bhi flat kaala disc hai (detail top/floor par
  hai); machete/sickle blade bohat kaala hai, fuller slab/kaali arc
  parhta hai; crowbar paint chips kaalay band lagte hain, grip grey
  hai; sickle teeth ab bhi chhotay dots hain.
- Scope eyecup grey hai (rubber kaala hona chahiye tha), windage cap
  bara kaala disc hai, decal "ARENA" clip hota hai; red-dot width
  +4mm, ext-mag AABB −7mm lambai/+3mm height (standalone icon hai,
  swap fit scope par exact hai).
- AJ overlay parts ab bhi BoxMesh/CylinderMesh hain — knurl/ribs/
  screws se pehchan behtar hai lekin bevel/PBR nahi; longshot
  bullet-loops count nahi barha (fitted loops branch, stitch ticks
  duplicate-naam rename mein ginay nahi gaye).
- In-gun attach helpers detail hue lekin 13 firearms rebuild nahi
  hue — un ke fitted scope/red-dot/suppressor/laser aglay rebuild
  tak puranay hain. Phone touch/gyro/FPS test nahi hua.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (CB/CC/CG gap barqarar) — commit scope parent tay kare. CJ ke
  character files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

Guns detailing round mukammal (18 weapons + attachments). Agla
round ho to: 13 firearms rebuild sirf attach helpers ke liye
(scope/red-dot/suppressor/laser fitted detail), ya recess-panel
asal stamped geometry — dono parent/Omer gate par.
