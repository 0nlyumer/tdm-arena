# CHAR GATE GH — GC audit + Char7 patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai, khaas Char7.** No commit, no
release, no version.json/version bump (v5.11.0/code61 + Content
v15 barqarar). Updater/lobby stamp/cloud nahi chhuay. Heavy runs
guns (GG/GI) ke saath sequential: process/RAM check har heavy
batch se pehle, slot ka intezar kiya. Fresh `--import` har GLB
rebuild ke baad shots se pehle (×2 pass). Before shots GC final
state hain (v111gc-final → v111gh-before copy, 52). Koi blind
tint nahi — sirf measured geometry.

## GC partial-state audit (evidence only)

- `CHAR-GATE-GC.md` mojood tha (18:28 UTC) aur claims logs se
  verify hue: gc tools (measure/surgery×2/composites/qa/
  measure_final), logs gc-*/gc2-*, screenshots v111gc-* kul160,
  7 final composites 6400×928, VERIFY 75+75, QA 15 files
  extReq none, flipped Char5/7/8/9 [] + sirf pre-existing
  Char3/4, heights/grip logs mojood.
- GLB mtimes: Char1/5/7 LOD0/1/2 sab 16:51:41 UTC (GC2 pass);
  Char8 GLB 11:58 UTC — GC ne Char8 geometry nahi chhui, durust.
- `character_look.gd` diff mojood magar mtime 16:16 UTC, GC
  tools (16:46+) se pehle — pichhle rounds ka hai, GC ka nahi.
- Aik discrepancy: GC doc ke baad final lobby1 dobara chala
  (18:37–38 UTC) — grip R6/L4, clear_min0.225 (doc R6/L3,
  0.218); pose variance, geometry farq nahi.
- **Natija: GC verifiable complete tha, sirf final report
  missing thi. Redo nahi kiya; GH GC final state se aage hai.**

## Root-cause naapa (logs/gh-measure*.log, GC final state)

- **Char7 hairline skin patches/cheek-socket crescent/slab-spike
  (sab se kamzor):** 8mm head-frontmost cells kul8 — edge row
  y1.855 x−0.020 head z0.133 vs hair0.128, x+0.068 0.127 vs
  0.123, x−0.044 y1.871, top-front x0.052 y1.895 + y1.903 row
  + y1.927; slab ymin spread17mm (x+0.060 ymin1.872 gap,
  centre1.862), brow y[1.856,1.865] eye ymax1.849; spike hair
  n>0.105: 322, cards 0; cheek xmax0.082 zmax0.142 vs eye
  zmax0.155 (crescent), socket ring zmed0.111–0.131, hair
  ymax1.949 > head1.938. GH: temple head sink kul3.5 +
  side-fringe proud kul3.5/down kul4, centre notch down
  kul2.5+proud kul2.5 (brow se oopar — eye dobara NAHI dhaka),
  x+0.06 gap fringe down kul3.5, top-front head sink kul4 +
  hair proud kul6, cheek narrow kul2% + sink kul3, socket-lower
  sink kul2, spike pull kul6.5%, slab sine break, dome sides
  lower+expand. Eye/brow/upLid nahi chhuay.
  **Final: spike hair n>105 322→217, head cells 8→7, slab
  ymin spread 17→13mm, head ymax1.936 < hair1.952 < scalp
  1.961, aankhen saaf — magar hairline skin patches,
  cheek/socket crescent aur slab/spike kinare shot mein baqi,
  sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GH mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.063 y1.74, chin-front1.691, shirt top1.666, gap25mm,
  neck y1.62 band EMPTY, y1.64 xmax0.080, hair ymax1.889 vs
  head1.885 xmax0.094 helmet. GH: cheek/jaw narrow kul4%,
  mouth x×0.99 (×2), centre proud/sides sink (curvature),
  neck widen, shirt up kul3.5 (top1.666→1.670), straps/
  necklace up, hair front proud, dome sides lower+expand,
  top centre raise. Brow band nahi chhua, koi tint nahi.
  **Final: face xmax y1.74 0.063→0.062, neck y1.64
  0.080→0.086, chin-shirt gap 25→22mm — magar wide/flat face
  + lamba neck identity reference se door.**
- **Char1 slab band/panel rectangle/sleeve tube:** slab ymin
  spread14mm (centre1.956 vs left1.942–1.943); panel zp90
  0.025–0.026 (step khatam) magar flap y1.36 centre zmax0.029
  side zp90 0.052, y1.40 side0.041; sleeve xmax0.118,
  |x|≥0.115 n=441 tube; hair ymax2.067 vs head2.050. GH:
  slab centre down+sine+sink, flap/lower sink z→0.026,
  sleeve end in kul3.5/shrink/up, forehead sink, front hair
  proud, dome top lower + sides lower/expand.
  **Final: panel zp90 har x-bin 0.025–0.026, flap zmax
  0.029→0.027, sleeve xmax0.118→0.116, slab spread14→12mm,
  hair ymax2.067→2.066 — magar slab band, chest panel aur
  sleeve/arm tube shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par sides lower + x-expand,
  Char7/5 centre cover raise, Char1 top lower — dome/helmet
  simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GH ne nahi chhuay
  (logs/gh-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max11mm,
  clear_min0.224 (GC rerun 0.225 — pose variance, grip
  geometry nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max8mm,
  clear_min0.224 (GC 0.226 — variance).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.601, char7 1.603, char8 1.608, char9 1.597;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gh-qa.log`.
- Winding/normal verify har rebuild prim: GH 75 + GH2 75
  = 150 VERIFY lines (LOD guard-skip files alag pass se
  apply, logs mein shaamil); POS/NRM shared accessor x1 sab
  touched prims par (idx shared sirf read-only), eye/brow/
  lash/wet/cap/scalp/hair/tee samet (logs/gh*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gh-*` (160, jin mein 7
  final composites + 3 after1 composites), wide composites
  6400×928: `v111gh-char78-before-final.png`,
  `v111gh-char5-before-final.png`,
  `v111gh-char1-before-final.png`,
  `v111gh-height-char9-before-final.png`,
  `v111gh-lobby-before-final.png`,
  `v111gh-rewear-before-final.png`,
  `v111gh-rewear78-before-final.png`.
  Logs `logs/gh-*.log`, `logs/gh2-*.log`.

## Files touched (GH scope)

- `tools/free_chars/gh_measure.py`, `gh_glb_surgery.py`,
  `gh2_glb_surgery.py`, `gh_composites.py`, `gh_qa.py`,
  `gh_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gh.gd`,
  `project/scenes/dev_v111gh.tscn`, screenshots, logs, ye doc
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
3. Char5 face/neck behtar, gap 22mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel step khatam — magar slab band, chest panel
   aur sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
