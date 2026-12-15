# CHAR GATE GC — Char7 patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched, v5.11.0/
code61 + Content v15 barqarar). Updater/lobby stamp/cloud nahi
chhuay. Heavy runs FU guns ke saath sequential rakhe: process/
RAM check har heavy batch se pehle, FU Blender/Godot active
mila to slot ka intezar kiya (3s check loop). Fresh `--import`
har GLB rebuild ke baad shots se pehle (×2 pass). Before shots
GB final state hain (v111gb-final → v111gc-before copy, 52).
Koi blind tint nahi — sirf measured geometry.

## Root-cause naapa (logs/gc-measure*.log, GB final state)

- **Char7 hairline skin patches/cheek-socket crescent/slab-spike
  (sab se kamzor):** 8mm head-frontmost cells kul11 — edge row
  y1.855 temple x−0.076 head z0.131 vs hair0.110, x+0.068
  0.131 vs 0.097 (temple skin blob), centre x−0.02/−0.004,
  top-front x0.052 y1.895 head z0.059 hair sirf back, y1.903
  row; slab ymin spread 25mm (x+0.060 ymin1.880 gap, centre
  1.864, sides 1.855–1.863), brow y[1.856,1.865] eye ymax
  1.849; spike hair n>0.105: 470, cards 0; cheek xmax0.083
  zmax0.142 vs eye zmax0.155 (crescent), socket lower zmed
  0.124–0.131, hair ymax1.946 > head1.940. GC: temple head
  sink kul5 + side-fringe proud kul5/down kul4, centre notch
  down kul3.5+proud kul3.5 (brow se oopar — eye dobara NAHI
  dhaka), x+0.06 gap fringe down kul5, top-front head sink
  kul4 + hair proud kul6, cheek narrow kul2% + sink kul3,
  socket-lower sink kul2, spike pull kul7%, slab sine break,
  dome sides lower+expand. Eye/brow/upLid nahi chhuay.
  **Final: spike hair n>105 470→322, head cells 11→8, slab
  ymin spread 25→17mm, centre ymin1.862, head ymax1.938 <
  hair1.949 < scalp1.958, aankhen saaf — magar hairline skin
  patches, cheek/socket crescent aur slab/spike kinare shot
  mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GC mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.065 y1.74, chin-front1.691, shirt top1.661, gap30mm,
  neck y1.62 band EMPTY, y1.64 xmax0.075, hair ymax1.888 vs
  head1.885 xmax0.094 helmet. GC: cheek/jaw narrow kul4%,
  mouth x×0.99 (×2), centre proud/sides sink (curvature),
  neck widen, shirt up kul5 (top1.661→1.666), straps/necklace
  up, hair front proud, dome sides lower+expand, top centre
  raise. Brow band nahi chhua, koi tint nahi. **Final: face
  xmax y1.74 0.065→0.063, neck y1.64 0.075→0.080, chin-shirt
  gap 30→25mm — magar wide/flat face + lamba neck identity
  reference se door.**
- **Char1 slab band/panel rectangle/sleeve tube:** slab centre
  ymin1.961 vs left1.942–1.944 spread19mm; panel zp90
  0.024–0.027 (step khatam) magar flap y1.36 centre zmax0.041
  side zp90 0.050, y1.40 side0.040; sleeve xmax0.120,
  |x|≥0.115 n=510 tube; hair ymax2.069 vs head2.050. GC:
  slab centre down+sine+sink, flap/lower sink z→0.026,
  sleeve end in kul4.5/shrink/up, forehead sink, front hair
  proud, dome top lower + sides lower/expand.
  **Final: panel zp90 har x-bin 0.025–0.026, flap zmax
  0.041→0.029, sleeve xmax0.120→0.118, slab spread19→14mm,
  hair ymax2.069→2.067 — magar slab band, chest panel aur
  sleeve/arm tube shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par sides lower + x-expand,
  Char7/5 centre cover raise, Char1 top lower — dome/helmet
  simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GC ne nahi chhuay
  (logs/gc-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max7mm,
  clear_min0.218 (GB 0.222 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max9mm,
  clear_min0.226 (GB 0.227 — variance).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.605, char7 1.607, char8 1.604, char9 1.598;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gc-qa.log`.
- Winding/normal verify har rebuild prim: GC 75 + GC2 75
  = 150 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/gc*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gc-*` (160, jin mein 7
  final composites + 3 after1 composites), wide composites
  6400×928: `v111gc-char78-before-final.png`,
  `v111gc-char5-before-final.png`,
  `v111gc-char1-before-final.png`,
  `v111gc-height-char9-before-final.png`,
  `v111gc-lobby-before-final.png`,
  `v111gc-rewear-before-final.png`,
  `v111gc-rewear78-before-final.png`.
  Logs `logs/gc-*.log`, `logs/gc2-*.log`.

## Files touched (GC scope)

- `tools/free_chars/gc_measure.py`, `gc_glb_surgery.py`,
  `gc2_glb_surgery.py`, `gc_composites.py`, `gc_qa.py`,
  `gc_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gc.gd`,
  `project/scenes/dev_v111gc.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns/char8/char9/texture/character_look
  changes concurrent/pichhle rounds ke hain). Screenshots/
  reference/audits staged nahi, kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 spike/cells/slab behtar, aankhen saaf — magar
   hairline skin patches, socket/cheek crescent aur hair
   slab/spike kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 25mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel step khatam — magar slab band, chest panel
   aur sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
