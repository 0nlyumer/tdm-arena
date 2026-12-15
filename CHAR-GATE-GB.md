# CHAR GATE GB — Char7 patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched, v5.11.0/
code61 + Content v15 barqarar). Updater/lobby stamp/cloud nahi
chhuay. Heavy runs FU guns ke saath sequential rakhe: process/
RAM check har heavy batch se pehle (koi asal Blender/Godot heavy
run active nahi mila). Fresh `--import` har GLB rebuild ke baad
shots se pehle (×2 pass). Before shots GA final state hain
(v110ga-final → v111gb-before copy, 52). Koi blind tint nahi —
sirf measured geometry.

## Root-cause naapa (logs/gb-measure*.log, GA final state)

- **Char7 hairline skin patches/cheek-socket crescent/slab-spike
  (sab se kamzor):** 8mm head-frontmost cells kul9 — edge row
  y1.855 (fringe ke neeche forehead), top-front y1.895–1.903
  head z0.052–0.062 magar hair sirf back, slab centre ymin
  1.868–1.869 vs sides 1.856–1.864, x+0.060 ymin1.883 gap,
  hair ymax1.942 < head1.945, cheek xmax0.084 zmax0.142–0.145
  vs eye zmax0.155 (crescent), spike hair n>0.105: 663,
  cards 4. GB: centre fringe kul down5+proud5 (ymin ~1.864,
  brow se oopar — eye dobara NAHI dhaka), side-fringe down kul
  3.5+proud, top-front head sink kul6 + hair proud kul8,
  head-top sink kul4 + hair centre raise, cheek narrow kul2%
  + sink kul3.5, socket-lower sink kul2.5, spike pull kul8%
  + horn lower, slab sink+sine break, dome sides lower+expand.
  Eye/brow/upLid nahi chhuay.
  **Final: spike hair n>105 663→470, cards 4→0 (xmax0.104),
  head ymax1.945→1.940 < hair1.946 < scalp1.955, slab centre
  ymin1.864, aankhen saaf — magar hairline skin patches
  (8mm head cells 9→11, edge-row shift), cheek/socket crescent
  aur slab/spike kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GB mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.067 y1.74, chin-front1.691, shirt top1.655, gap36mm,
  neck y1.62 band EMPTY, hair ymax1.888 vs head1.885. GB:
  cheek/jaw narrow kul4%, mouth x×0.99 (×2), centre proud/
  sides sink (curvature), neck widen, shirt up kul6
  (top1.655→1.661), straps/necklace up, hair front proud,
  dome sides lower+expand, top centre raise. Brow band nahi
  chhua, koi tint nahi. **Final: face xmax y1.74 0.067→0.065,
  neck y1.64 0.069→0.075, chin-shirt gap 36→~30mm — magar
  wide/flat face + lamba neck identity reference se door.**
- **Char1 slab band/panel rectangle/sleeve tube:** panel
  W-shape — centre zp90 0.024, dip |x|0.06–0.08 zp90 0.017,
  side zp90 0.030–0.032; flap y1.36 centre zmax0.048; slab
  centre ymin1.965 vs left1.944, zmax0.140; sleeve xmax0.122;
  hair ymax2.072 vs head2.050. GB: dip fill z→0.025 + side
  sink z→0.025 (smooth curve), flap sink, sleeve end in kul5/
  shrink/up, slab centre down+sine+sink, front hair proud,
  forehead sink, dome top lower + sides lower/expand.
  **Final: panel zp90 har x-bin 0.024–0.027 (step taqreeban
  khatam), flap zmax0.048→0.041, sleeve xmax0.122→0.120,
  hair ymax2.072→2.069 — magar slab band, chest panel aur
  sleeve/arm tube shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par sides lower + x-expand,
  Char7/5 centre cover raise, Char1 top lower — dome/helmet
  simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GB ne nahi chhuay
  (logs/gb-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max15mm,
  clear_min0.222 (GA 0.221 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max16mm,
  clear_min0.227 (GA 0.226 — variance).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.602, char7 1.603, char8 1.605, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gb-qa.log`.
- Winding/normal verify har rebuild prim: GB 75 + GB2 75
  = 150 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/gb*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gb-*` (160, jin mein 7
  final composites + 3 after1 composites), wide composites
  6400×928: `v111gb-char78-before-final.png`,
  `v111gb-char5-before-final.png`,
  `v111gb-char1-before-final.png`,
  `v111gb-height-char9-before-final.png`,
  `v111gb-lobby-before-final.png`,
  `v111gb-rewear-before-final.png`,
  `v111gb-rewear78-before-final.png`.
  Logs `logs/gb-*.log`, `logs/gb2-*.log`.

## Files touched (GB scope)

- `tools/free_chars/gb_measure.py`, `gb_measure2.py`,
  `gb_glb_surgery.py`, `gb2_glb_surgery.py`,
  `gb_composites.py`, `gb_qa.py`, `gb_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gb.gd`,
  `project/scenes/dev_v111gb.tscn`, screenshots, logs, ye doc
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
3. Char5 face/neck behtar, gap ~30mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel step taqreeban khatam — magar slab band, chest
   panel aur sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
