# CHAR GATE FX — Char7 slivers/crescent/spike, Char5 wide-flat/long neck, Char1 patch/slab/panel

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FU guns ke saath sequential rakhe:
process/RAM check har heavy batch se pehle (koi asal
Blender/Godot heavy run active nahi mila; aik self-matching
wait-loop pehchana aur roka). Fresh `--import` har GLB
rebuild ke baad shots se pehle (×2 pass). Before shots FW
final state hain (v106fw-final → v107fx-before copy, 52).

## Root-cause naapa (logs/fx-measure.log + fx-measure2.log, FW final state)

- **Char7 centre-top slivers/cheek crescent/slab-spike (sab se
  kamzor):** sliver cells y1.87–88 head-frontmost ~11, centre
  hairline ymin1.865–877 vs brow1.856–865 / eye-top1.849
  (fringe ooncha, maattha khula), cheek xmax0.094 zmax
  0.142–146 ≈ cornea0.155 plane = crescent roshni, spike
  |x|>0.105 Hair1382/Cards1468 xmax0.116/0.114, slab-front
  zmax0.139. FX: centre fringe lower kul9 graded |x|<0.04
  (eye-top se oopar rakha), centre-top hair/scalp proud kul9,
  forehead centre-top sink3, cheek narrow kul5% + sink kul5,
  shelf sink kul5, LoLid/LoLash/Wet sink, spike pull-in kul7%
  + top lower, temple narrow4%, dome lower3+expand; Cards
  alpha 0.11→0.06. Eye/brow/upLid nahi chhuay.
  **Final: slivers chhotay magar centre-top baqi, aankhen
  saaf dobara nahi dhaki, cheek xmax0.094→0.089, crescent
  halka baqi, hair slab/spike kinare baqi.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93), final shot cap saaf, arc nahi. FX mein
  Char8 geometry nahi chhui. Navy muted cap + lamba face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.081–082 y1.72–74, neck xmax0.053–060 (face se ~22mm
  patla — pichla narrow ulta asar kar raha tha), chin~1.68,
  shirt top1.623, gap57mm, hair dome ymax1.890 vs head1.885.
  FX: cheek/jaw narrow kul7%, mouth x×0.95, centre-front
  proud2/sides sink2 (curvature), neck WIDEN kul13%, shirt
  up kul12 (top1.623→1.635), straps/necklace up, hair front
  proud kul5, right spike pull-in, dome lower3+expand; Cards
  alpha 0.38→0.28. Brow band y/z nahi chhua.
  **Final: face xmax y1.74 0.082→0.077, neck xmax y1.58
  0.060→0.069, chin-shirt gap 57→45mm, brow band barqarar —
  magar wide/flat face + lamba neck identity reference se door.**
- **Char1 patch/slab/panel/sleeve tube:** cards centre-top
  x[−0.02,0.05) y1.98–2.06 mein ZERO (sirf sides thay),
  scalp ymax2.033 vs head2.050, scalp albedo 0.62/0.52/0.44
  halka = patch roshni, slab-front zmax0.138 seedha band,
  tee panel centre zp90 0.026–037, sleeve xmax0.146 tube,
  hair dome ymax2.064 vs head2.050. FX: cards/hair/scalp
  top x×0.84 centre-fill + top up12 graded/expand (scalp
  ymax2.033→2.045), scalp tone 0.62/0.52/0.44→0.45/0.36/0.28
  (pehle 0.34 zyada kaala hua, darmiyana rakha), forehead
  sink3, slab sink kul5 + fringe edge sine break kul9, panel
  z→0.016, sleeve end in/shrink/up, dome lower3+expand;
  Cards alpha 0.14→0.09. **Patch bohat chhota hua (sirf
  top par halki skin jhalak baqi), slab band baqi, chest
  panel halka magar baqi, sleeve/arm tube baqi.**
- **Hair dome Char1/5/7:** teeno par top lower + x-expand +
  coverage behtar (alpha-scissor kam, centre-fill/fringe
  neeche), dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/scalp/hair/tee/
  cap keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — FX ne nahi chhuay
  (logs/fx-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max19mm,
  clear_min0.215 (FW 0.221 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L5mm, sway lpalm_max13mm,
  clear_min0.223 (FW 0.221 — variance).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.602, char7 1.608, char8 1.605, char9 1.593;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fx-qa.log`.
- Winding/normal verify har rebuild prim: FX 81 + FX2 63
  = 144 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/fx*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v107fx-*` (157, jin mein 7
  final composites + 3 after1 faces), wide composites
  6400×928: `v107fx-char78-before-final.png`,
  `v107fx-char5-before-final.png`,
  `v107fx-char1-before-final.png`,
  `v107fx-height-char9-before-final.png`,
  `v107fx-lobby-before-final.png`,
  `v107fx-rewear-before-final.png`,
  `v107fx-rewear78-before-final.png`.
  Logs `logs/fx-*.log`, `logs/fx2-*.log`.

## Files touched (FX scope)

- `tools/free_chars/fx_measure.py`, `fx_measure2.py`,
  `fx_glb_surgery.py`, `fx2_glb_surgery.py`,
  `fx_composites.py`, `fx_qa.py`, `fx_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- `project/scripts/character_look.gd` sirf FX lines:
  Char7Cards alpha 0.11→0.06, Char1MhCards alpha
  0.14→0.09, Char5Cards alpha 0.38→0.28, Char1MhScalp
  tone 0.62/0.52/0.44→0.45/0.36/0.28 (file ke baqi diff
  pehle unreleased rounds ke hain)
- Harness `project/scripts/dev_v107fx.gd`,
  `project/scenes/dev_v107fx.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns/char8/char9 files concurrent/pichhle rounds ke
  hain). Screenshots/reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 slivers chhotay, aankhen saaf — magar centre-top
   skin slivers, socket/cheek crescent aur hair slab/spike
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 45mm, brow band barqarar —
   magar wide/flat face + lamba neck identity reference se door.
4. Char1 patch bohat chhota; slab band, chest panel aur
   sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
