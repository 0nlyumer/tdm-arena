# Child BJ — weakest guns + helmet/bag/vest polish (2026-12-12)

Scope: BF gap lazmi — helmet/bag/vest polish — plus ab sab se kamzor
guns P-Uzi (~77%), P-SKS (~78%), P-1897 (~78%). **No
commit/push/release/version.** AKMN parent pending, koi attempt nahi.
Vest Lv2 faisla pending — level logic untouched, sirf detail polish.
Lobby1/bagA design/map locked, untouched (bag sirf detail). BI/BK
concurrent thay, sab runs sequential (VM OOM ehtiyat).

## Weakest guns

### P-Uzi wasp ~77 → ~80%
- Receiver stamped depth: rib channel shadows, 5 vertical stiffening
  bridges ribs ke darmiyan, panel seams, cover edge highlight, lower
  step patri — flat black slab read kam.
- Selector marks flush + chhote (safed squares khatam); fore-panel
  horizontal grooves (grid read); buttpad ribs, stock hinge pin, rear
  buffer disc; mag front spine (mag group mein).

### P-SKS kite ~78 → ~80%
- Stock groove lines + cheek swell dono taraf, fore-stock groove,
  handguard grain grooves; wrist slimmer + zyada bevel (patch outline
  blend).
- Receiver stamped panel: recess + frame patriyan, visible-side
  ejection port + bolt; mag ribs; bayonet edge highlight + handle
  rings. Rail ab bhi sirf scope attach group mein (BB usool).

### P-1897 pump ~78 → ~80%
- Ejection port galat side par tha — visible side par laya, bolt +
  frame ke saath. Receiver stamped recess panel + frame.
- Stock grooves + cheek swell; mag-tube bands, muzzle ring, shell
  carrier receiver ke neeche.

## Helmet / bag / vest polish (BF gap)
- **Helmet Lv1:** dome seam segments, liner band, strap buckles.
  **Lv2:** top velcro panel (dome par baitha, pehla floating version
  reject), rail end caps, ear-cover rim, NVG screws, rear pouch flap
  + strap, chin pad. **Lv3:** visor frame rim, jaw vent frames, top
  panel, rear pouch flap, lamp switch.
- **Bag A (design locked):** back-panel carbon frame, molle end caps,
  lid zipper teeth, bottom skid ribs, shoulder-strap LED piping.
  (Seam LED diagonal sticks read hue, hata diye.)
- **Vest (level logic untouched):** plate rim segments, admin patch
  stitch, pouch flap stitch + mag baseplate ribs, cummerbund buckle,
  belt keepers, shoulder-pad stitch lines (webbing tone — safed bars
  wala pehla version reject).

## Grip fractions / AABB exact
Fractions bilkul nahi badle: wasp .317/.610, kite .310/.630, pump
.340/.662. Bare AABB lambai identical: 0.468 / 1.023 / 1.025
(wasp rear buffer pehle +13mm kar raha tha, theek karke exact).
Stand rh_grip .049–.051, lh_fore .051–.055 (before jaisa).

## LOD / attach
3 guns LOD regenerate (`make_lods.py` sirf in teeno par): LOD1
52.1–56.1%, LOD2 27.1–31.1% tris, attach/optic node dono LOD par
harness-verified. Attach harness: bare visible=[] (teeno), full par
sab slots visible. fails=0 teeno modes (guns/attach/gear).

## Verification
Harness `project/scripts/dev_v67bj_guns.gd` +
`project/scenes/dev_v67bj_guns.tscn`
(`--tag=before|after --mode=guns|attach|gear`). Import after GLB:
clean, 0 SCRIPT ERROR (logs/bj-import*.log; pehli gear koshish BI ke
transient parse error par ruki, dobara saaf chali). Screenshots 58:
`screenshots/v67bj-{before,after}-{armory,stand,attach}-*.png`,
`v67bj-{before,after}-{helm1..3,bag1..3,vest1..3}-*.png`,
`v67bj-compare-{wasp,kite,pump,gear}.png`. Visual check khud:
teeno after armory, helm2/bag3/vest2 after (floating top panel, seam
LED sticks, safed stitch bars — teeno fix karke gear rerun).

## Honest gaps
- 100% procedural se nahi hoga. Kite/pump cheek swell ka outline ab
  bhi sharp panel jaisa parhta hai; wasp selector plate ab zyada hi
  flush hai (marks mushkil se dikhte hain); pump ejection port dark
  receiver mein halka hi alag hota hai.
- Helm closeup shots mein character ka sar render nahi hua (before
  aur after dono mein — BI concurrent char work ka transient lagta
  hai, BJ gear se nahi; vest/bag shots mein sar maujood hai). Parent
  BI ke baad helm closeup dobara confirm kare.
- Kite par naya bakelite texture file aaya hai
  (`gun_kite_world_tex_bakelite.png` + .import, groove material ki
  wajah se) — pack/audit parent release par confirm kare.
- Sirf gun builders (v36/v40), 3 gun GLB+LOD, character_look gear
  sections (bag/vest/helmet), harness + compare script chhue.
  character_look mein BI ke hisay bhi hain. Phone touch/gyro/FPS test
  nahi hua.
