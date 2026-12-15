# CHAR GATE FW — Char7 slivers/crescent/spike, Char5 wide-flat/long neck, Char1 patch/slab/panel

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FU guns ke saath sequential rakhe:
process/RAM check har heavy batch se pehle, FU Blender
(marksman/crossbow) + Godot (fu-after) heavy runs ke doran
wait kiya. Fresh `--import` har GLB rebuild ke baad shots se
pehle (×2 pass). Before shots FV final state hain
(v105fv-final → v106fw-before copy, 52).

## Root-cause naapa (logs/fw-measure.log + fw-measure2.log, FV final state)

- **Char7 centre-top slivers/cheek crescent/slab-spike (sab se
  kamzor):** sliver cells y1.87–91 head-frontmost 5/80 (centre
  3/32) — alpha-scissor holes, dome height nahi (cards ymax
  1.956 vs head 1.950, centre-top hair 21mm oopar). Spike-side
  verts |x|>0.105 Hair 433/Cards 1696, temple xmax0.120,
  slab-front zmed0.112. Cheek xmax0.101, cheek/shelf zmax0.146
  ≈ cornea0.154 plane = crescent roshni. FW: centre-top
  hair/scalp proud kul9, slab sink3, spike pull-in kul6.5%,
  temple narrow (xmax0.120→0.109), cheek narrow kul7% + sink
  kul5, shelf sink kul4, LoLid/LoLash/Wet sink; Cards alpha
  0.18→0.11. Eye/brow/upLid nahi chhuay, fringe lower nahi
  kiya. **Final: slivers chhotay magar centre-top baqi, aankhen
  saaf dobara nahi dhaki, cheek xmax0.101→0.094, crescent halka
  baqi, hair slab/spike kinare baqi (spike xmax0.118→0.114).**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93), final shot cap saaf, arc nahi. FW mein
  Char8 geometry nahi chhui. Navy muted cap + lamba face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.089–091 y1.72–74 (eye level 0.084), front zmed flat, neck
  xmax0.070, chin~1.68, shirt top1.612, gap68mm; fringe buried
  (head-frontmost cells y1.81–90), hair asym x[−0.086,0.109].
  FW: cheek/jaw narrow kul10%, forehead3%, centre-front proud
  kul7/sides sink3 (curvature), eye-stack x×0.97, neck narrow
  kul14%, shirt up kul11 (top1.612→1.623), straps/necklace up,
  hair front proud kul9, right spike pull-in; Cards alpha
  0.52→0.38. Brow band y/z nahi chhua. **Final: face xmax
  y1.74 0.091→0.082, neck xmax0.070→0.060, chin-shirt gap
  68→57mm, brow band barqarar — magar wide/flat face + lamba
  neck identity reference se door.**
- **Char1 patch/slab/panel/sleeve tube/neck gap:** patch cells
  y1.97–2.04 head-frontmost 32/142, left-top head zmax0.104,
  slab-front zmed0.104–112 seedha band, tee panel centre zp90
  0.029–033, sleeve |x|0.14 yspan302mm tube, collar ymax1.735
  vs head ymin1.737 gap2mm, hair dome ymax2.068 vs head2.050.
  FW: left-top forehead sink kul9 graded, left hair lower
  kul11/proud kul7, slab sink kul5 + fringe edge break3, panel
  flatten z→0.022, sleeve end shrink/in/up (yspan302→246mm,
  zspan103→71mm), collar up kul9 (1.735→1.744) narrow
  (xmax0.083→0.079), neck down4; Cards alpha 0.21→0.14.
  **Patch chhota hua magar baqi, slab band baqi, chest panel
  halka, sleeve/arm tube baqi, neck gap band (collar overlap).**
- **Hair dome Char1/5/7:** teeno par coverage behtar
  (alpha-scissor kam + centre-top/left/front proud), dome/
  helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/scalp/hair/tee/
  cap keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — FW ne nahi chhuay
  (logs/fw-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max11mm,
  clear_min0.221 (FV 0.222 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L5mm, sway lpalm_max17mm,
  clear_min0.221 (FV 0.223 — variance).
- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.606, char7 1.603, char8 1.607, char9 1.598;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fw-qa.log`.
- Winding/normal verify har rebuild prim: FW 132 + FW2 75
  = 207 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/fw*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v106fw-*` (160, jin mein 7
  final composites + 3 after1), wide composites 6400×928:
  `v106fw-char78-before-final.png`,
  `v106fw-char5-before-final.png`,
  `v106fw-char1-before-final.png`,
  `v106fw-height-char9-before-final.png`,
  `v106fw-lobby-before-final.png`,
  `v106fw-rewear-before-final.png`,
  `v106fw-rewear78-before-final.png`.
  Logs `logs/fw-*.log`, `logs/fw2-*.log`.

## Files touched (FW scope)

- `tools/free_chars/fw_measure.py`, `fw_measure2.py`,
  `fw_glb_surgery.py`, `fw2_glb_surgery.py`,
  `fw_composites.py`, `fw_qa.py`, `fw_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- `project/scripts/character_look.gd` sirf FW lines:
  Char7Cards alpha 0.18→0.11, Char1MhCards alpha
  0.21→0.14, Char5Cards alpha 0.52→0.38 (file ke baqi
  diff pehle unreleased rounds ke hain)
- Harness `project/scripts/dev_v106fw.gd`,
  `project/scenes/dev_v106fw.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns/char8/char9 files concurrent/pichhle rounds ke
  hain). Screenshots/reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 slivers chhotay, aankhen saaf — magar centre-top
   skin slivers, socket/cheek crescent aur hair slab/spike
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck patla, gap kam, brow band barqarar —
   magar wide/flat face + lamba neck identity reference se door.
4. Char1 patch chhota, neck gap band; slab band, chest
   panel aur sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
