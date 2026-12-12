# Child BR — weakest guns cheek/bear receiver + helmet/bag/vest (2026-12-12)

Scope: BN honest gaps (cheek panel edge qareeb se parhta tha, bear
receiver zyada tar flat) + helmet/bag/vest polish. **No
commit/push/release/version.** Live Content11 barqarar. AKMN parent
pending, koi attempt nahi. Vest level logic untouched (Lv2 faisla
pending). Lobby1/bagA design/map locked, untouched (bag sirf
detail). BQ/BS concurrent thay — sab heavy runs sequential, memory
dekh kar; ek build loop mein `--` miss honay se ghair-scope guns
rebuild ho gayi theen, un ke GLB git se restore kar diye (scope
sirf 5 guns).

## Asal bug mila: visible side -Y hai, +Y nahi
BN crop zoom par confirm hua: armory/lobby camera -Y side dekhta
hai (bear selector, marksman bolt knob -Y par nazar aate thay),
lekin paanchon guns ke ejection port/bolt +Y (far side) par thay —
BJ/BN ke "visible side" comments ghalat thay. BR mein sab asal
visible side par:
- **P-47 bear ~81 → ~83%:** eject port + silver bolt carrier +
  carrier rail + charging handle + selector detent marks -Y par;
  receiver recess panel + frame dono taraf (flat slab toota);
  dust-cover ribs grey→dark (slot read khatam).
- **P-98 marksman ~81 → ~82%:** eject port/bolt/frame -Y par.
- **P-SKS kite ~81 → ~82%:** eject port/bolt + charging -Y par.
- **P-1897 pump ~81 → ~83%:** eject port/bolt/frame/brass shell
  rim -Y par (ab wazeh nazar aata hai); shell loops bhi -Y par.
- **P-Uzi wasp ~81 → ~82%:** eject port/bolt face/lip -Y par.

## Cheek (bear/marksman/kite/pump)
Do stepped layer ab patli (0.0025→0.0016), profile zyada gol
(10-11 points), bevel bara (0.0012→0.0022), inner layer chhota.
Stock groove lines cheek ke upar se hata kar wrist par kar di
(wohi lines outline ko scratch jaisa parhati theen). Crop zoom
par outline pehle se halka hai, lekin qareeb se ab bhi octagon
edge parhta hai — honest gap, 100% procedural se nahi hoga.

## Helmet / bag / vest polish
- **Helmet Lv2:** band lower edge strip (7 segment, curve follow).
  **Lv3:** jaw-guard side vent slots + brow screws.
- **Bag A (design locked):** bottom corner guards, zip anchors,
  lid seam line.
- **Vest (level logic untouched):** plate bottom piping segments,
  pouch pull tabs.

## Grip fractions / AABB exact
Fractions bilkul nahi badle: bear .303/.596, marksman .216/.452,
wasp .317/.610, kite .310/.630, pump .340/.662. Bare AABB lambai
BN jaisi identical: 0.887 / 1.113 / 0.468 / 1.023 / 1.025. Stand
rh_grip .050–.051, lh_fore .052–.056.

## LOD / attach
5 guns LOD regenerate (`make_lods.py` sirf in paanch par): LOD1
52.0–55.8%, LOD2 27.0–30.8% tris, attach/optic node dono LOD par
harness-verified. Attach harness: bare visible=[] (paanchon),
full par sab slots visible. fails=0 teeno modes (guns/attach/gear).

## Verification
Harness `project/scripts/dev_v69br_guns.gd` +
`project/scenes/dev_v69br_guns.tscn`
(`--tag=after --mode=guns|attach|gear`). Import after GLB: clean,
0 SCRIPT ERROR (logs/br-import.log, br-after-*.log). Screenshots
38 after + 6 compare: `screenshots/v69br-after-{armory,stand,
attach}-*.png`, `v69br-after-{helm1..3,bag1..3,vest1..3}-*.png`,
`v69br-compare-{bear,marksman,wasp,kite,pump,gear}.png`. Before =
BN after shots (exact pre-BR state, label mein likha hai; BQ/BS
OOM ki wajah se naye before nahi liye). Visual check khud: bear/
pump crop zoom (bolt carrier, detents, pump port + brass rim ab
visible; cheek outline halka) + compare bear/pump/gear.

## Honest gaps
- 100% procedural se nahi hoga. Cheek qareeb se ab bhi panel/
  octagon edge parhta hai; bear receiver behtar hai lekin stamped
  depth ab bhi halki hai; gear polish is scale par mushkil se
  parhta hai.
- BR before screenshots nahi liye gaye (VM OOM, BQ/BS concurrent)
  — BN after shots hi before reference hain.
- Sirf gun builders (v36/v37/v40), 5 gun GLB+LOD,
  character_look gear sections (bag/vest/helmet), harness +
  compare script chhue. character_look mein BQ ke hisay bhi hain
  (BR ke 4 gear blocks verify kiye, maujood hain).
  Phone touch/gyro/FPS test nahi hua.
