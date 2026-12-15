# CHAR GATE FY — Char7 right-of-centre slivers/crescent/spike, Char5 wide-flat/long neck, Char1 glint/slab/panel

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FU guns ke saath sequential rakhe:
process/RAM check har heavy batch se pehle (koi asal
Blender/Godot heavy run active nahi mila). Fresh `--import`
har GLB rebuild ke baad shots se pehle (×2 pass). Before shots
FX final state hain (v107fx-final → v108fy-before copy, 52).

## Root-cause naapa (logs/fy-measure.log + fy-measure2.log, FX final state)

- **Char7 centre-top slivers/cheek crescent/slab-spike (sab se
  kamzor):** distinct-letter coverage se sliver head-cells sirf
  2 — y1.87 x~+0.03 aur y1.89 x~+0.05 (centre nahi,
  right-of-centre), fringe ymin~1.856 brow1.862/eye-top1.850
  ke paas — fringe aur neeche karna eye dhak deta, is liye
  nahi kiya. Cheek zmax0.142–146 vs cornea0.154 = crescent,
  spike hair xmax0.116/cards0.114 (n>0.105: 1305/1099),
  slab-front zmax0.139. FY: gap-zone hair/cards/scalp proud
  kul9 x[0.015,0.075] y1.855–1.92 + forehead sink kul3.5,
  cheek narrow kul3.5% + sink kul3.5, shelf sink2, spike
  pull-in kul7% + horn lower, temple narrow2%, slab sine
  break, dome lower2+expand. Eye/brow/upLid nahi chhuay.
  **Final: 1 head-cell y1.89 baqi, aankhen saaf dobara nahi
  dhaki, cheek xmax0.089→~0.087, crescent halka baqi,
  spike xmax hair0.116→0.113/cards0.114→0.111 — slab/spike
  kinare baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93), final shot cap saaf, arc nahi. FY mein
  Char8 geometry nahi chhui. Navy muted cap + lamba face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.077 y1.74, neck xmax0.069 y1.58, chin~1.68, shirt
  top1.635, gap45mm, centre-top hair gap sirf2mm
  x[−0.015,0.015] (head-cells y1.88). FY: cheek/jaw narrow
  kul5%, mouth x×0.98, centre-front proud2/sides sink2
  (curvature), neck WIDEN kul7%, shirt up kul7
  (top1.635→1.642), straps/necklace up, hair centre-top
  up4+proud, dome sides lower2+expand; Cards alpha
  0.28→0.24. Brow band y/z nahi chhua.
  **Final: face xmax y1.74 0.077→0.073, neck xmax y1.58
  0.069→0.073, chin-shirt gap 45→38mm, brow band barqarar —
  magar wide/flat face + lamba neck identity reference se door.**
- **Char1 top glint/slab band/panel/sleeve tube:** glint
  head-cells y2.00–2.01 centre 11, scalp ymax2.045 <
  head2.050, cards ymax2.033, hair centre-left top gap
  1–6mm, slab-front zmax0.138, tee panel centre zp90
  0.021–0.024, sleeve xmax0.137. FY: scalp/cards/hair top
  up kul11 graded centre + proud kul7, forehead sink2,
  slab sink kul3.5 + fringe edge sine break kul7, panel
  z→0.010, sleeve end in/shrink/up, dome sides
  lower2+expand. **Top glint final shot mein nazar nahi
  aata (scalp ymax2.045→2.054 > head2.050), slab band
  baqi, chest panel halka magar baqi, sleeve/arm tube baqi.**
- **Hair dome Char1/5/7:** teeno par sides lower + x-expand +
  coverage behtar (gap-zone proud, centre-top up),
  dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/scalp/hair/tee/
  cap keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — FY ne nahi chhuay
  (logs/fy-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max17mm,
  clear_min0.192 (FX 0.215 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max14mm,
  clear_min0.221 (FX 0.223 — variance).
- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.601, char7 1.604, char8 1.603, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fy-qa.log`.
- Winding/normal verify har rebuild prim: FY 81 + FY2 63
  = 144 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/fy*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v108fy-*` (160, jin mein 7
  final composites + 3 after1 faces), wide composites
  6400×928: `v108fy-char78-before-final.png`,
  `v108fy-char5-before-final.png`,
  `v108fy-char1-before-final.png`,
  `v108fy-height-char9-before-final.png`,
  `v108fy-lobby-before-final.png`,
  `v108fy-rewear-before-final.png`,
  `v108fy-rewear78-before-final.png`.
  Logs `logs/fy-*.log`, `logs/fy2-*.log`.

## Files touched (FY scope)

- `tools/free_chars/fy_measure.py`, `fy_measure2.py`,
  `fy_glb_surgery.py`, `fy2_glb_surgery.py`,
  `fy_composites.py`, `fy_qa.py`, `fy_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- `project/scripts/character_look.gd` sirf FY line:
  Char5Cards alpha 0.28→0.24 (file ke baqi diff pehle
  unreleased rounds ke hain)
- Harness `project/scripts/dev_v108fy.gd`,
  `project/scenes/dev_v108fy.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns/char8/char9 files concurrent/pichhle rounds ke
  hain). Screenshots/reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 slivers 2→1 head-cell, aankhen saaf — magar
   hairline skin slivers, socket/cheek crescent aur hair
   slab/spike kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 38mm, brow band barqarar —
   magar wide/flat face + lamba neck identity reference se door.
4. Char1 top glint khatam; slab band, chest panel aur
   sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
