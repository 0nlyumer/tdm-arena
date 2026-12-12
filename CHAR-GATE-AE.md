# Character gate child AE (after v5.9, 12 Dec 2026, uncommitted)

100% gate abhi bhi **NOT met**. Nishana AA ke honest gaps thay:
char5 pauldron slug + strap/shoulder skin gap, fringe torn step,
char9 fringe teeth, mask blob, glove disc, faces identity.

## Root causes mili

- **Strap gap:** AA ne authored shoulder ribbon ko inboard (cx 0.088),
  z x0.70 squeeze aur front +55mm lift kar diya tha — vertical fin,
  pauldron tak bare skin gap. Authored ribbon asal mein shoulder
  follow karta hai (front 1.493, top 1.618, back 1.528).
- **Glove disc:** authored glove centre (y1.145, z-0.032) palm centre
  (y~1.09, z~-0.01) se 45mm oopar / 20mm peechay tha, 100% hand-bone
  weighted — idle pose mein haath ke saath black disc latakta tha.
- **Mask blob:** sheet mask asal mein neck gaiter hai jo gale mein
  neechay khincha hai, black tee ke oopar; AA ne usay throat par
  chhota oval bana diya tha.

## Kya badla

- **Pauldron:** flat cap diagonal slug se elliptical dome shell —
  inner edge strap outer edge ko overlap, crown shoulder point par,
  edges deltoid par wrap/tuck, rim lower band mein merge, leather
  grain texture + halka tint (flat dark tint slug parhata tha).
  Pehla dome pose mein pointed cone bana, iter2 mein flat crown.
- **Strap:** ribbon wapas shoulder line par, chauda (x1.14), top
  trapezius mein 34mm seat, front/back legs tank body mein extend
  (mid-air khatam), outer edge pauldron se milta hai.
- **Fringe torn (char5):** levelling band chauda + sakht (0.88),
  groove displacement fringe band par calm, scallop halka.
- **Char9 teeth:** cards levelling 0.92 / shell 0.75 wavy sweep line
  par, clump displacement low front band par band, hair cards
  texture 28px clumps + alpha gap taqreeban solid (AA 15px).
- **Mask/tee:** mask neck ke gird wrap (front tee top par, sides
  peechay sweep), tee panel chauda + top gaiter ke neechay merge,
  checker UV scale 4→7 (sheet checks chhotay).
- **Gloves:** char9 glove palm dorsal pad mein embed + shrink
  (disc chhota, ungliyan exposed); char5 glove palm centre par.
- **Faces identity:** per-char nose (5 chhoti, 6 strong bridge,
  7 broad, 8 chhoti upturned, 9 long slim), brow ridge/spacing,
  lip fullness geometry mein; face textures 6–9 repaint —
  rectangular beard/stubble block jaw mask mein reshape (sideburns
  oonchay, cheek line diagonal, rounded chin, mouth window),
  6 light stubble + mole, 7 full beard, 8 blush/makeup + beauty
  spot, 9 patchy stubble + freckle bridge, nose/lip/cheek paint.
- Textures: `project/tools_src/gen_char_gate_ae.py` (hair cards
  5–9, faces 6–9). Net PNG size kam.

## Saboot

- Harness `project/scenes/dev_v60ae_chars.tscn` (+ char5-shoulder,
  char9-mask closeups), 51 shots 1920×1080 chars 5–9, clip audit
  char5/6 (min toe/ankle/hips pehle jaisay), rewear char5/8.
  Parallel load se full run 2 dafa timeout par kata; chars subset
  runs se saaray shots mukammal, final logs saaf (0 SCRIPT ERROR).
- Composites: `screenshots/v60ae-char5-composite.png`,
  `v60ae-sheet4-composite.png`, `v60ae-hairline-composite.png`,
  `v60ae-before-after.png` (before = AA render).
- Deform sirf `character_look.gd` `_gate_vertex` + material tints;
  position-only, LOD0/1/2 aik jaisa, clips/weights untouched,
  outfit rewearable slots mehfooz.

## Honest gap (gate abhi NOT met)

- Char5 strap top ke neechay idle pose mein halka skin gap baqi
  (weight split spine/shoulder), pauldron rim neechay dark wedge,
  cheek/neck spike halka baqi, boots slab.
- Char9 fringe teeth kam lekin close zoom par baqi, glove ab chhota
  palm pad hai lekin side se disc read baqi, tee panel rectangle
  edge baqi.
- Faces identity behtar (beard/stubble shape, nose, marks) lekin
  Vitruvian-family hi hain; sheet identity 100% nahi.
- Aik render meri apni mid-line comment syntax ghalti se parse
  error par gaya, fix karke dobara render saaf.
- Phone par touch/gyro/FPS test baqi (parent/Omer).

**No commit** (parent instruction).
