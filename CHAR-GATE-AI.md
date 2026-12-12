# Character gate child AI (after AE/AF, 12 Dec 2026, uncommitted)

100% gate abhi bhi **NOT met**. Nishana: tube fingers wrap (AF gap),
char5 strap gap + pauldron rim wedge (AE gap), char9 fringe teeth,
faces identity. Composites ke saath.

## Root causes mili

- **Tube fingers splay:** LifeRig curl sum 1.20 rad × grip 0.8 ×
  factor ~1.4 = sirf ~82° total — ungliyan handle ke gird band hi
  nahi hoti theen. Palm tube ellipse bhi ulta tha (u=palm normal
  par 1.15, v=finger spread par 0.55) — palm vertical sheet.
- **Strap gap:** strap weights Spine2/Shoulder, pauldron
  Shoulder/Arm; bind mein dono x0.144 par sirf touch karte thay,
  idle pose weight split se alag ho jate thay.
- **Pauldron rim wedge:** rim authored dome se neechay (y1.494 vs
  1.538) latakta tha + dome front edge ki underside dark triangle.
- **Char9 teeth:** card quads ke darmiyan gaps se forehead skin
  dikhti thi — scalp/shell edge card tips se OOPAR tha aur fringe
  raise usay aur uthata tha; card texture alpha gap + scissor
  threshold bhi teeth kaat-ta tha.

## Kya badla (sirf character_look.gd + textures)

- **Fingers wrap:** curl [0.85, 0.85, 0.45] (right ×1.22 — clip
  right fingers extended, left pehle se curled), right index
  [0.48, 0.55, 0.32] (melee handle bhi wrap, trigger loose),
  thumb zyada band. Grip par total ~150°, hanging ~30°.
  Palm ellipse swap (0.55, 1.15), tube fingers patli (8.6mm).
- **Strap:** chauda x1.28, outer-top corner 24mm bahar + 10mm
  oopar pauldron dome ke NEECHAY extend — pose separation covered.
- **Pauldron/rim:** dome inboard (px 0.190), chauda, neechay/flat
  deltoid par; rim footprint ke andar tuck (0.80/0.78) sirf lower
  band; dome front edge +20mm utha (underside wedge kam).
- **Char9 teeth:** shell/scalp fringe raise band, solid edge
  sweep line ke peechay neechay pull + forehead se proud — card
  gaps ab dark hair parhte hain. Cards texture alpha fully solid,
  36px clumps; Char9Cards scissor threshold 0.10.
- **Faces identity:** per-char eye set/size/depth (6 narrow/deep,
  7 small/deep/low, 8 large/wide/high, 9 slim), mouth width,
  jaw identity sakht, iris rang alag (5 green, 6 brown, 7 dark
  brown, 8 hazel-green, 9 blue-grey), face paint doosra pass
  (6 stubble+mole, 7 beard dense, 8 blush+lip+beauty spot,
  9 freckle bridge). Textures `gen_char_gate_ai.py`, net size kam.

## Saboot

- Harness `project/scenes/dev_v60ai_chars.tscn` (AE + facefront,
  char9-fringe, char5-shoulderfront), chars 5–9 shots 1920×1080
  subset runs mein mukammal (parallel load se 2 run timeout par
  katay, shots phir bhi milay), clip audit char5/6 min toe/ankle/
  hips pehle jaisay, rewear char5/8, final logs 0 SCRIPT ERROR.
- Hands: AF harness char4 viper/pan/machete/pistol stand —
  rh_grip 0.018–0.022, lh_fore viper 0.002 (pehle jaisa),
  ungliyan ab grip/handle ke gird band hoti hain.
- Composites: `screenshots/v60ai-char5-composite.png`,
  `v60ai-sheet4-composite.png`, `v60ai-faces-composite.png`,
  `v60ai-hairline-composite.png`, `v60ai-before-after.png`
  (before = AE/AF render, labelled). Builder
  `tools_src/make_compare_ai.py`.
- Deform position-only, LOD0/1/2 aik jaisa, clips/weights
  untouched, outfit rewearable slots mehfooz. Parallel child AJ
  ke pack/cosmetics hunks chhue nahi; aik render unki mid-edit
  parse error par gaya, dobara saaf.

## Honest gap (gate abhi NOT met)

- Palm centre grip axis se 5–8cm side par hai (wrist IK target
  hai, palm nahi) — ungliyan band hoti hain lekin handle ke
  bilkul gird nahi; ye player.gd palm-offset ka kaam hai
  (coordinator), character_look se bahar.
- Char9 fringe teeth kam (centre solid) lekin left side close
  zoom par baqi; strap/pauldron junction par halka skin triangle
  baqi, rim wedge chhota lekin side se baqi, cheek/neck spike,
  boots slab.
- Faces identity behtar (eye set, iris, beard/blush/freckle,
  jaw) lekin Vitruvian-family hi hain; sheet identity 100% nahi.
- Phone par touch/gyro/FPS test baqi (parent/Omer).

**No commit** (parent instruction).
