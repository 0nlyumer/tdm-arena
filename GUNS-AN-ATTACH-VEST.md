# Child AN — guns attachments baqi guns verify, vest boxy chars5-9, vest skins detail (2026-12-12)

Scope AJ ke honest gaps se: attachment overlays sirf Viper/Pump par shot-verified
thay, holo/angled closeup chunky, vest plate boxy, chars 5-9 par vest verify
nahi tha, vest skin helmet finish follow nahi karta tha. **No commit, version
change nahi** (HEAD `d12a896` waisa hi).

## Before mein jo asal mila (50 shots, 1920x1080)

Harness naya: `project/scripts/dev_v62an_guns.gd` +
`project/scenes/dev_v62an_guns.tscn` (`--tag=before|after --mode=guns|vest
--only=...`). Guns: 14 firearms x 2 kits (KitA holo/angled/ext_quickdraw/
compensator/tactical/laser, KitB scope3-6/thumb/quickdraw/brake/cheek;
shotguns red_dot/half/choke/bullet_loops) + Viper closeup = 29. Vest: char1 +
chars5-9 front/side, char5 threeq/back, 5 skin variants = 21.

- Before guns fails=2 (twin/pump kitB overlays sirf 5), AABB containment sab
  pass lekin visual par asal bugs thay:
  - Angled grip handguard se alag floating boot (Viper/Bear/Wasp/Marksman/
    Twin/Buzzsaw/Crossbow) — fallback anchor 68% length / 42% height fixed tha.
  - Holo solid chunky block, glass nahi parhta tha, Wasp/Pistol par oversize.
  - Stock riser/cheek pad hawa mein (Marksman/Twin/Pump/Crossbow/Buzzsaw) —
    stock Y total AABB height ka 70% tha jo scope/mag mila kar banta hai;
    Pistol par riser slide-lambi slab, pad grip ke peeche dev.
  - Mag tape/plate slab: Bear curved mag par plate poori AABB width ki
    horizontal slab, Buzzsaw ammo box par slab, Wasp/Pistol oversize.
  - Muzzle Wasp/Pistol par oversize; Crossbow par limb tip par ajnabi.
  - Fitted node na ho to overlay ghayab: Marksman mag, Twin/Pump/Crossbow
    laser, Crossbow quiver detail nahi.
  - Bullet loops duplicate: fitted shells + overlay shells do rows (Twin kitB).
  - Scope6 magring dev kala ring (radius scope AABB height se).
- Before vest: flat strike-face slab, pouches gun ke peeche neeche chhupe,
  shoulder pads floating slabs, side par vest mushkil se parhta tha, skin
  variants (dragon/glacier/crimson/gold/desert) mein vest hamesha kala carbon
  — sirf bag LED rang badalta tha.

## Kya badla

### `project/scripts/player.gd` — `_aj_attachment_detail()` rewrite (AN)
- Size scale gun lambai se (`clamp(len/0.95, 0.68, 1.05)`) — Wasp/Pistol
  muzzle/holo/grip chhote.
- Grip anchor: fitted foregrip ho to wahi, warna `fore_frac`/`grip_y_frac`
  (weapons data ke measured fractions). Har grip ke oopar mount block jo
  handguard se jodta hai — float khatam. Angled slim wedge + front lip +
  2 ribs; thumb/half/light bhi slim.
- Holo slim window housing: base, lower housing, do side walls, top bar,
  chamfer, front+rear glass, chhote knob/battery cap, side plate. Rail =
  fitted optic AABB bottom (cap 83% height, Pistol float fix).
- Stock top Y `grip_y_frac + 0.17` se; riser/cheek lambai gun length se cap;
  cheek straps stock ko lapet-te hain (stilts khatam); QD sirf lambay stock
  par; Pistol brace chhota.
- Bullet loops: fitted shells hon to sirf elastic band + divider ticks,
  doosri row nahi.
- Mag: plate/tape width cap 0.074; curved mag par plate tip par -0.52 rad
  curve follow; LMG ammo box par tape band + pull handle (slab nahi);
  Marksman ko receiver ke neeche chhota mag+tape+plate; Crossbow quiver
  tape band.
- Laser: fitted lens, warna fore-end ke neeche emitter body + lens
  (Twin/Pump/Crossbow/Wasp).
- Muzzle scale s se; choke knurled ring + slots fitted choke tip par.
- Scope magring radius cap 0.027, tube centre par, tick ke saath.
- Naam `attach_aj_*` aur `Gun*` materials barqarar (LOD merge/skin roles).

### `project/scripts/character_look.gd` — `_vest_carrier()` rewrite (AN)
- Flat strike-face slab khatam: curved segmented plate — centre panel,
  do wrap side panels (torso gird ghumay), tapered upper chest, lower
  abdomen panel, seam LED piping, top edge LED teen segments mein.
- Per-char plate width: char5 0.310, char6 0.302, char7 0.330, char8
  0.286, char9 0.296, baqi 0.335.
- Pouches oopar/aage: mag tip + baseplate line flap se bahar, pull tab,
  stitch lines, LED tick — gun ke neeche bhi parhe jate hain.
- Detail: admin patch + velcro strips, molle rows stitch dividers ke saath,
  comms pouch + antenna + cable loop, side plate + cummerbund molle +
  side pouch LED, shoulder strap teen segments + buckle (slab nahi),
  waist belt + buckle, drag handle, chem light.
- **Vest skins:** plate/pouch/accent finish ab `helmet_finish` follow karta
  hai (`_gear_mat(hfin, ...)`); factory helmet par carbon vest; bag-family
  LED piping barqarar. Dragon/glacier/crimson/gold/desert vest ab saaf
  alag dikhta hai. `look_signature()` mein helmet_finish pehle se tha,
  cache key change nahi chahiye tha.

## Verification

- After guns: **fails=0, 56 PASS**, 29 shots (`logs/an-after-guns.log`).
  Overlay AABB har gun/kit mein gun AABB ke andar (grown margin).
  Shotgun kitB threshold harness mein kind-aware kiya (5) — before fails
  chhupaye nahi, oopar likhe hain; after twin/pump kitB overlays band/
  choke-ring/mount se barh gaye.
- After vest: **fails=0**, 21 shots (`logs/an-after-vest.log`), chars5-9
  front/side + 5 skins sab shot-verified.
- Headless import exit 0, SCRIPT ERROR 0 (`logs/an-import.log`).
- Screenshots: before 50 + after 50 (`screenshots/v62an-{before,after}-*.png`),
  compares 5: `v62an-compare-guns1/2/3.png`, `v62an-compare-vest-chars.png`,
  `v62an-compare-vest-skins.png` (builder `tools_src/make_compare_an.py`).
- Visual check khud kiya: Bear/Wasp/Marksman/Pistol/Twin/Crossbow/Buzzsaw
  kitA, Marksman/Twin kitB, Viper closeup, chars5-9 vest front, char5/8
  side, char5 threeq, 5 skin fronts. Floating grip/riser/slab/duplicate
  shells khatam; holo window parhta hai; vest curved + skins alag.

## Honest gaps

- Char7 (chaura torso) par pouches lobby pose mein gun/shirt ke peeche
  aadhe chhupe rehte hain; plate dome + belt parhta hai lekin pouch row
  char5/6/8/9 jitni saaf nahi.
- Crossbow par compensator/laser armory-allowed hain, ab anchored/scaled
  hain lekin asal crossbow par ye attachments ajnabi hi rehte hain —
  option hataya nahi (armory sab guns ko sab slots deta hai).
- Marksman angled grip + laser fore-end wood ke saath chipke parhte hain,
  alag saaf nahi — floating nahi hain.
- Vest sirf backpack equipped honay par aata hai (purana rule); alag vest
  inventory item nahi banaya — "vest skins" ko helmet-finish-driven plate
  skin samjha gaya hai. Agar alag vest item chahiye to wo bara feature hai.
- Held-gun LOD merge / armory / match spawn par alag se shot nahi liya;
  standalone + lobby preview (vest shots) verify hai. Overlay naam/material
  convention purani hai is liye merge route waisa hi chalna chahiye.
- Phone touch/gyro/FPS test nahi hua — Omer ke phone test par hi pata chalega.
- Parallel children (AM/AO) ke hunks inhi files mein hain; AN ne sirf
  `_aj_attachment_detail()` aur `_vest_carrier()` regions badle.
