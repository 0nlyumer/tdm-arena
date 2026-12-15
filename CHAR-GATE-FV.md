# CHAR GATE FV — Char7 slivers/crescent, Char5 long neck, Char1 patch/M/panel

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FU guns ke saath sequential rakhe:
process/RAM check har heavy batch se pehle, FU heavy run
nazar nahi aaya. Fresh `--import` har GLB rebuild ke baad
shots se pehle (×2 pass). Before shots FS final state hain
(v104fs-final → v105fv-before copy, 52).

## Root-cause naapa (logs/fv-measure.log, FS final state)

- **Char7 skin slivers/cheek crescent (sab se kamzor):**
  hair layers top head centre se 17–19mm OOPAR hai (head
  1.934 vs cards 1.953) — slivers dome-height nahi,
  alpha-scissor holes + fringe gaps hain (coverage y1.87–90
  head-frontmost cells). Cheek plate xmax0.114 y1.78–82,
  cheek/shelf zmax0.143–145 ≈ cornea0.154 plane = crescent
  roshni. FV: fringe lower kul11 graded, hair top x-expand,
  slab sink, cheek narrow kul12% + sink kul9, shelf sink
  kul8, LoLid/LoLash/Wet sink; Cards alpha-scissor
  0.32→0.18. Eye/brow/upLid nahi chhuay. **Final: slivers
  chhotay magar centre-top baqi, aankhen saaf dobara nahi
  dhaki, cheek xmax0.114→0.101, crescent halka baqi,
  hair slab/spike kinare baqi.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93), final shot cap saaf, arc nahi. FV mein
  Char8 geometry nahi chhui. Navy muted cap + lamba face
  baqi.
- **Char5 lamba face/neck identity:** head ymin1.494 neck
  column, jaw/neck xmax0.090–097 y1.56–72 ≈ face width
  (eye level 0.084), chin ~1.68, shirt top1.586, gap94mm;
  mouth1.71, eye1.765, crown1.888. Coverage y1.81–87 head
  frontmost = fringe buried, Cards alpha-scissor 0.82.
  FV: neck narrow kul30%/jaw kul13%, face compress
  below-eye ×0.93, shirt up kul26 (top1.586→1.612),
  straps/necklace up, hair front proud, fringe V-tip
  level; Cards alpha 0.82→0.52. **Final: neck xmax
  0.097→0.065–070, chin-shirt gap kam, brow band barqarar,
  aankhen kam ubhri — magar wide/flat face + lamba neck
  identity reference se door.**
- **Char1 patch/M-fringe/slab/panel/sleeve/neck:** cards
  front sirf left strip x<−0.075, hairline ymin centre
  1.975 vs left-scalp2.008 = 33mm M zigzag + patch, head
  forehead z0.107 (y1.98). Tee panel centre z~0.045 flat
  rectangle, sleeve xmax0.170 tube, collar top1.719
  xmax0.095 vs neck ymin1.745 gap. FV: forehead sink kul16
  graded, hairline level→1.980+sides, left hair lower/
  proud, panel flatten z→0.026 (centre zp90 0.033→0.029
  y1.52), sleeve end shrink/in/up, collar up kul16
  (1.719→1.735) narrow (xmax0.095→0.083), neck down;
  Cards alpha 0.34→0.21. **Patch chhota hua, M fringe
  seedha band hua magar slab baqi, chest panel halka,
  sleeve/arm tube + neck gap baqi.**
- **Hair dome Char1/5/7:** teeno par coverage behtar
  (alpha-scissor kam + fringe level/lower + x-expand),
  dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/scalp/hair/
  tee/cap keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4
  MhCards (+LOD2 Char3Cap) negative hain — FV ne nahi
  chhuay (logs/fv-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max20mm,
  clear_min0.222 (FS 0.221 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L5mm, sway lpalm_max9mm,
  clear_min0.223 (FS 0.226 — variance).
- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.605, char7 1.605, char8 1.602, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fv-qa.log`.
- Winding/normal verify har rebuild prim: FV 132 + FV2 75
  = 207 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/fv*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v105fv-*` (160, jin mein 7
  final composites + 3 after1), wide composites 6400×928:
  `v105fv-char78-before-final.png`,
  `v105fv-char5-before-final.png`,
  `v105fv-char1-before-final.png`,
  `v105fv-height-char9-before-final.png`,
  `v105fv-lobby-before-final.png`,
  `v105fv-rewear-before-final.png`,
  `v105fv-rewear78-before-final.png`.
  Logs `logs/fv-*.log`, `logs/fv2-*.log`.

## Files touched (FV scope)

- `tools/free_chars/fv_measure.py`, `fv_glb_surgery.py`,
  `fv2_glb_surgery.py`, `fv_composites.py`, `fv_qa.py`,
  `fv_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- `project/scripts/character_look.gd` sirf FV lines:
  Char7Cards alpha 0.32→0.18, Char1MhCards alpha
  0.34→0.21, Char5Cards alpha 0.82→0.52 (file ke baqi
  diff pehle unreleased rounds ke hain)
- Harness `project/scripts/dev_v105fv.gd`,
  `project/scenes/dev_v105fv.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns/char8/char9 files concurrent/pichhle rounds ke
  hain). Screenshots/reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 slivers chhotay, aankhen saaf — magar centre-top
   skin slivers, socket/cheek crescent aur hair slab/spike
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 neck patla/chhota hua, brow band barqarar — magar
   wide/flat face + lamba neck identity reference se door.
4. Char1 patch chhota, M fringe seedha band hua; slab,
   chest panel, sleeve/arm tube + neck gap baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
