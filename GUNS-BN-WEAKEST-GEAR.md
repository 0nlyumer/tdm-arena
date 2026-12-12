# Child BN — weakest guns cheek/selector + helmet/bag/vest polish (2026-12-12)

Scope: BJ honest gaps (kite/pump cheek sharp panel outline, wasp
selector zyada flush, pump ejection port halka) + ab sab se kamzor
P-47 (~79%) aur P-98 (~79%). **No commit/push/release/version.**
Live Content10 barqarar. AKMN parent pending, koi attempt nahi.
Vest level logic untouched (Lv2 faisla pending). Lobby1/bagA
design/map locked, untouched (bag sirf detail). BM/BO concurrent
thay — sab heavy runs sequential; /tmp 100% full mila tha (purane
verify downloads), saaf karke runs hue.

## Weakest guns

### P-47 bear ~79 → ~81%
- Dust-cover stiffening ribs, receiver rivet row, selector detent
  arc visible side, mag-release paddle.
- Handguard vent slots, grip checkering lines, soft stepped cheek
  swell (do gol layer).

### P-98 marksman ~79 → ~81%
- Ejection port far side par tha — visible side par bolt + frame
  ke saath (pump BJ wala hi bug).
- Receiver stamped recess panel + frame dono taraf, soft stepped
  cheek swell, handguard groove, floorplate screws.

### BJ gaps fix
- **P-Uzi wasp ~80 → ~81%:** selector plate proud, detent marks
  plate se bahar steel-bright (pehle plate ke andar buried thay),
  thumb lever. Safed squares wala purana read nahi.
- **P-SKS kite / P-1897 pump ~80 → ~81%:** cheek swell ek sharp
  panel se do stepped gol layer — outline ab naram parhta hai.
- **Pump ejection port:** steel-bright frame + port mein brass
  shell rim, dark receiver mein wazeh alag.

## Helmet / bag / vest polish
- **Helmet Lv1:** rolled brim edge torus, front stamp screws.
  **Lv2:** band stitch segments, rail screw dots. **Lv3:** brow
  edge strip, chin-guard vent slots.
- **Bag A (design locked):** lid zip pull tabs (LED rang), side
  compression buckles + glow slot.
- **Vest (level logic untouched):** plate top piping segments,
  pouch drain grommets.

## Grip fractions / AABB exact
Fractions bilkul nahi badle: bear .303/.596, marksman .216/.452,
wasp .317/.610, kite .310/.630, pump .340/.662. Bare AABB lambai
identical: 0.887 / 1.113 / 0.468 / 1.023 / 1.025. Stand rh_grip
.049–.051, lh_fore .052–.055 (before jaisa).

## LOD / attach
5 guns LOD regenerate (`make_lods.py` sirf in paanch par): LOD1
52.0–55.8%, LOD2 27.0–30.8% tris, attach/optic node dono LOD par
harness-verified. Attach harness: bare visible=[] (paanchon),
full par sab slots visible. fails=0 teeno modes (guns/attach/gear).

## Verification
Harness `project/scripts/dev_v68bn_guns.gd` +
`project/scenes/dev_v68bn_guns.tscn`
(`--tag=after --mode=guns|attach|gear`). Import after GLB: clean,
0 SCRIPT ERROR (logs/bn-import.log). Screenshots 38 after +
6 compare: `screenshots/v68bn-after-{armory,stand,attach}-*.png`,
`v68bn-after-{helm1..3,bag1..3,vest1..3}-*.png`,
`v68bn-compare-{bear,marksman,wasp,kite,pump,gear}.png`.
Before shots BM/BO OOM ki wajah se naye nahi liye — compare mein
before = BF/BJ after armory/gear shots (exact pre-BN GLB/gear
state, label mein likha hai). Visual check khud: paanchon compare
+ gear (cheek softer, selector lever parha jata hai, marksman
port visible, bag zip tabs nazar aate hain; gear shots mein body/
outfit tabdeeli BM ki hai, BN ki nahi).

## Honest gaps
- 100% procedural se nahi hoga. Cheek stepped layer se outline
  naram hua lekin qareeb se ab bhi panel edge parhta hai; wasp
  detent marks chhote hain (lever wazeh hai); bear receiver ab
  bhi zyada tar flat hai.
- BN before screenshots nahi liye gaye (VM OOM, BM/BO concurrent,
  /tmp full) — BF/BJ after shots hi before reference hain.
- Sirf gun builders (v36/v37/v40), 5 gun GLB+LOD,
  character_look gear sections (bag/vest/helmet), harness +
  compare script chhue. character_look mein BM ke hisay bhi hain.
  Phone touch/gyro/FPS test nahi hua.
