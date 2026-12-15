# CHAR GATE GA — Char7 hairline patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched, v5.11.0/
code61 + Content v15 barqarar). Updater/lobby stamp/cloud nahi
chhuay. Heavy runs FU guns ke saath sequential rakhe: process/
RAM check har heavy batch se pehle (koi asal Blender/Godot heavy
run active nahi mila, sirf FU wait-loop). Fresh `--import` har
GLB rebuild ke baad shots se pehle (×2 pass). Before shots FZ
final state hain (v109fz-final → v110ga-before copy, 52). Koi
blind tint nahi — sirf measured geometry.

## Root-cause naapa (logs/ga-measure*.log, FZ final state)

- **Char7 hairline skin patches/cheek-socket crescent/slab-spike
  (sab se kamzor):** 8mm grid par head-frontmost cells kul8 —
  centre fringe notch (slab x−0.015..+0.015 ymin1.874–1.875,
  sparse n4–12, sides ymin1.856–1.864), top-front cells
  y1.895–1.903 x±0.028..0.052 head z0.056–0.065 magar hair
  sirf back, aur head ymax1.950 > hair1.939/scalp1.947 (dome
  skin). Cheek zmax0.139–0.145 vs eye zmax0.155 = crescent,
  spike hair xmax0.111 (n>0.105: 865), cards0.108 (23).
  GA: centre fringe kul down6+proud5 (ymin ~1.868, brow se
  oopar — eye dobara NAHI dhaka), top-front head sink kul5 +
  hair proud kul7, head-top sink kul5 + hair centre raise,
  cheek narrow kul2.5% + sink kul3.5, socket-lower sink kul2.5,
  spike pull kul7% + horn lower, slab sink+sine break, dome
  sides lower+expand. Eye/brow/upLid nahi chhuay.
  **Final: spike hair n>105 865→663, cards 23→4 (xmax0.106),
  head ymax1.950→1.945, scalp1.951 sab se oopar, aankhen saaf
  — magar hairline skin patches (8mm head cells 8→9, edge-row
  shift), cheek/socket crescent aur slab/spike kinare shot
  mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GA mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.069 y1.74, jaw0.067, neck y1.64 taper0.063 vs y1.58
  0.078, shirt top1.650, chin~1.68, gap30mm, hair sirf2mm
  head se oopar. GA: cheek/jaw narrow kul4.5%, mouth x×0.99
  (×2), centre proud/sides sink (curvature), upper-neck widen
  kul7% + neck widen, shirt up kul5 (top1.650→1.655),
  straps/necklace up, hair front proud, dome sides lower+
  expand, top centre raise. Brow band nahi chhua, koi tint
  nahi. **Final: face xmax y1.74 0.069→0.067, neck y1.64
  0.063→0.069, neck y1.58 0.078→0.083, chin-shirt gap
  30→~25mm — magar wide/flat face + lamba neck identity
  reference se door.**
- **Char1 slab band/panel rectangle/sleeve tube:** panel ab
  ULTA sunken rectangle tha — centre zp90 0.015–0.017 vs side
  |x|0.08–0.10 zp90 0.036–0.044, step |x|~0.07; flap
  y1.36–1.40 centre zmax0.057; slab zmax0.138–0.139; head
  cells y≥1.94 kul94 (8mm); sleeve xmax0.126; hair ymax2.076
  vs head2.050. GA: centre chest z→0.026 graded proud + side
  band sink z→0.026 (smooth curve), flap sink, sleeve end in
  kul5/shrink/up, slab sink+sine break, front hair proud,
  forehead sink, dome top lower + sides lower/expand.
  **Final: panel centre zp90 0.015→0.024, side zp90
  0.036–0.044→0.030–0.032 (step ~halved), sleeve xmax
  0.126→0.122, hair ymax2.076→2.072 — magar slab band, chest
  panel rectangle aur sleeve/arm tube shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par sides lower + x-expand,
  Char7/5 centre cover raise, Char1 top lower — dome/helmet
  simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GA ne nahi chhuay
  (logs/ga-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max22mm,
  clear_min0.221 (FZ 0.199 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max8mm,
  clear_min0.226 (FZ 0.225 — variance).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.602, char7 1.605, char8 1.604, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/ga-qa.log`.
- Winding/normal verify har rebuild prim: GA 75 + GA2 75
  = 150 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/ga*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v110ga-*` (160, jin mein 7
  final composites + 3 after1 composites), wide composites
  6400×928: `v110ga-char78-before-final.png`,
  `v110ga-char5-before-final.png`,
  `v110ga-char1-before-final.png`,
  `v110ga-height-char9-before-final.png`,
  `v110ga-lobby-before-final.png`,
  `v110ga-rewear-before-final.png`,
  `v110ga-rewear78-before-final.png`.
  Logs `logs/ga-*.log`, `logs/ga2-*.log`.

## Files touched (GA scope)

- `tools/free_chars/ga_measure.py`, `ga_glb_surgery.py`,
  `ga2_glb_surgery.py`, `ga_composites.py`, `ga_qa.py`,
  `ga_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v110ga.gd`,
  `project/scenes/dev_v110ga.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns/char8/char9/texture/character_look
  changes concurrent/pichhle rounds ke hain). Screenshots/
  reference/audits staged nahi, kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 spike/cards/dome behtar, aankhen saaf — magar
   hairline skin patches, socket/cheek crescent aur hair
   slab/spike kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap ~25mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel step halved — magar slab band, chest panel
   aur sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
