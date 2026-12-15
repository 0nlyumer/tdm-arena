# CHAR GATE GT — Char7 patches/crescent/slab/fringe-R, Char5 wide-flat/long neck, Char1 slab/panel/sleeve/top patch, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai: Char7 fringe mass right eye
par, cheek crescent; Char5 dome-helmet + wide/flat; Char1 top
skin patch + slab band aankhon par, chest panel baqi.**
No commit, no release, no version bump (v5.11.0/code61 +
Content v15 barqarar, version.json git-clean, kuch staged
nahi). Updater/lobby stamp/cloud nahi chhuay. Heavy runs se
pehle process/RAM check: GQ gltf-transform/Godot/Blender
running mila to intezar kiya, sab sequential; aik import
guns import se briefly overlap hua (dono exit0), final import
fresh dobara chalaya. Before shots fresh `--import` ke baad,
final shots GLB rebuild ke baad fresh `--import` ke baad.
Koi blind tint nahi — sirf measured geometry, GT+GT2+GT3
teen pass.

## Root cause naapa (logs/gt-measure.log, GS final state)

- **Char7 (sab se kamzor):** hairline 8mm cells5 / 4mm60,
  slab spread5mm std0.0013, cheek prim0 0.0756, side head
  xmax y1.86–87 0.096, socket ring zmed0.102–0.124.
  **Naya probe: fringe-R cards ymin1.855 gap eye ymax1.849
  se sirf6mm, fringe-L gap10mm — asymmetric; sab se neeche
  cards verts z~0.08 (eye zmax0.155 se peechay).**
  GT: cheek/temple/notch/shelf sink, top-front head sink +
  hair wedge forward, sideblob narrow, slab edge sine
  target, fringe-R lift. GT2: fringe target lift (z>0.08
  weight se cards nahi hilay — root cause z~0.08 verts),
  top-front sink/wedge aur. GT3: z>0.04 weight se cards
  lift.
  **Final: fringe-R cards ymin1.855→1.858 gap6→9mm,
  fringe-L cards gap8→11mm, hair/scalp gap11–12mm (eye/
  brow/upLid nahi chhuay, aankh bury nahi), slab spread
  5→3mm std0.0013→0.0009, cheek prim0 0.0756→0.0753,
  side xmax y1.86 0.096→0.093, hair n|x|>0.10 12→6,
  hairline 8mm cells5 barqarar (thin-margin2→0) / 4mm
  60→61 (sparse metric noisy) — magar shot mein fringe
  mass right eye par, hairline patches, cheek/socket
  crescent aur slab kinare baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc
  nahi. GT mein Char8 geometry nahi chhui. Navy muted cap
  + lamba face baqi.
- **Char5 wide/flat + lamba neck:** face prim0 0.0547,
  upper y1.82 0.061, neck y1.64 xmax0.139, flat centre
  zmax y1.74 0.158, chin-shirt gap −1mm.
  GT+GT2: cheek/jaw/upper narrow, centre proud/sides sink,
  neck widen, shirt/straps/necklace +1mm, hair front proud
  + dome centre down/sides expand.
  **Final: face prim0 0.0547→0.0544, upper y1.82
  0.061→0.059, neck y1.64 0.139→0.146, flat centre zmax
  y1.74 0.158→0.162, chin-shirt gap −1→−2mm (collar
  touch), hairline cells24→23 — magar wide/flat face +
  lamba neck + dome-helmet identity reference se door.**
- **Char1 slab/panel/sleeve/top patch:** slab spread4mm,
  panel zp90 0.024–0.030, sleeve xmax0.103 n|x|≥0.10=766,
  hairline cells91, dome |x|0 margin1mm.
  GT+GT2: forehead sink, head top lower, hair wedge
  forward, centre dome raise, slab edge sine target,
  curved panel target gehra (centre0.0315, sides −1.10x²),
  sleeve end in/shrink/up.
  **Final: panel zp90 centre0.030→0.031 kinare0.024–0.026,
  sleeve xmax0.103→0.102, n|x|≥0.10 766→740, slab spread
  4→3mm std0.0012→0.0011, hairline cells91→89, head ymax
  2.034→2.032, dome |x|0 margin1→5mm (head2.032 hair
  2.037) — magar slab band, chest panel, sleeve/arm tube
  aur top skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par head har |x| bin hair
  se neeche (Char7 |x|0 margin9mm, Char5 10mm, Char1
  5mm) — dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative hain — GT ne nahi chhuay
  (logs/gt-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, clear_min0.213
  (before0.220 — variance band; grip geometry nahi chhui).
- **Lobby grip Char5:** final R6/L5mm, clear_min0.217
  (before0.222 — variance band).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.601, char7 1.604, char8 1.602, char9 1.596;
  soles ~0 (char1 −0.003). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/gt-qa.log`.
- Winding/normal verify har rebuild prim: GT 75 + GT2 45
  + GT3 9 = 129 VERIFY lines; POS/NRM shared accessor x1
  sab touched prims par (idx shared sirf read-only), eye/
  brow/lash/wet/cap/scalp/hair/tee samet
  (logs/gt*-surgery.log).
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gt-*` (105), wide
  composites 6400×928: `v111gt-char78-before-final.png`,
  `v111gt-char5-before-final.png`,
  `v111gt-char1-before-final.png`,
  `v111gt-height-char9-before-final.png`,
  `v111gt-lobby-before-final.png`,
  `v111gt-rewear-before-final.png`,
  `v111gt-rewear78-before-final.png`.
  Logs `logs/gt-*.log`, `logs/gt2-*.log`, `logs/gt3-*.log`.

## Files touched (GT scope)

- `tools/free_chars/gt_measure.py`, `gt_glb_surgery.py`,
  `gt2_glb_surgery.py`, `gt3_glb_surgery.py`,
  `gt_composites.py`, `gt_qa.py`, `gt_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gt.gd`,
  `project/scenes/dev_v111gt.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GQ ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 fringe gap metric par 9–12mm, slab spread3mm —
   magar shot mein fringe mass right eye par, hairline
   skin patches, socket/cheek crescent aur hair slab
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, collar touch — magar wide/flat
   face + lamba neck + dome-helmet identity door.
4. Char1 panel curve gehra, sleeve xmax0.102, dome margin
   5mm — magar slab band, chest panel, sleeve/arm tube
   aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min Char1 0.213 / Char5 0.217 — variance
   band barqarar.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
