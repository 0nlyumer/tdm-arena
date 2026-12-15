# CHAR GATE HC — Char1 slab spread/top hole/seam/sleeve/eyes, Char7 slab-cap/crescent, Char5 identity/dome, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char1 slab
spread 19→3mm aur collar seam band hua, magar aankhen ab bhi
aadhi dhaki, top kaala hole, slab band, forearm tube baqi
hain.** No commit, no release, no version bump (v5.11.0/
code61 + Content v15 barqarar, version.json nahi chhua, kuch
staged nahi — `git diff --cached` khali verify).
Updater/lobby stamp/cloud nahi chhuay. Before shots fresh
`--import` ke baad, final shots GLB rebuild ke baad fresh
`--import` ke baad. Koi blind tint nahi — measured geometry,
HC+HC2 do pass. Running guns HB Blender (hornet→pistol→
crossbow) concurrent chalta raha, usay nahi chhua; apni
runs sequential, RAM available ~1.2–1.7Gi par.

## Root cause naapa (logs/hc-measure*.log)

- **Char1 slab spread / aadhi aankhen:** side fringe ymin
  1.947–1.951 vs centre 1.965–1.966 (spread 19mm), eye
  y[1.942,1.964] zmax0.105, brow y[1.959,1.982]. HC edge
  raise front-clip kamzor (spread 19→14mm), HC2 mazboot
  raise target 1.964: **spread 3mm std1.0mm, hair zmax
  0.159→0.154, cells 79→74**. Aankhen final shot mein ab
  bhi aadhi dhaki (edge eye-top par, brow chhupa).
- **Char1 top hole:** top-view exposed 81 cells, rim
  centre-shrunk. Top expand x+9%/z+10%, rim down3mm, head
  periphery/back sink (ymax2.011→2.003, hair ymax2.030):
  **exposed 81→90 (HC) →87 (HC2) — metric regression
  imaandari se; kaala hole/slit final shot mein baqi.**
- **Char1 collar seam:** zmax0.035 vs tee0.032 → cap
  **0.031** (tee se neeche), seam outline patli baqi.
- **Char1 sleeve/forearm tube:** tee xmax0.092→**0.088**;
  ForearmSkin mid-forearm (|x|0.37–0.54, hand/wrist
  untouched) radial ×0.93: yspan0.242→0.225, zspan
  0.167→0.155. Tube visual baqi, grip stable (neeche).
- **Char7 slab-cap/crescent:** hair zmax0.176 vs eye0.155
  → front z cap **0.166** (cards/scalp bhi), edge level
  spread 6→5mm, fringe gap L10→12mm R14mm barqarar,
  cells5, side hair cheek par down, lower socket ring
  zmed 0.104→0.106/0.089→0.093 fill. **Slab band +
  crescent final shot mein baqi.**
- **Char5 identity/dome:** scalp ymax1.899 > hair1.887 →
  scalp top down (ymax1.888, hair1.885), fringe ymin
  1.802→**1.797** (brow ymax1.786, gap11mm), hair zmax
  0.168→**0.163**, face prim0 xmax0.0511→0.0497, nose
  centre back4mm, cells 30→**23**. Top-view exposed
  18→30 (HC) →26 (HC2) **regression imaandari se**.
  **Wide/flat face + dome-helmet identity door.**
- **Dome Char1/5/7:** teeno par top flatten/expand;
  dome/helmet simt baqi.
- **Char8 arc — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm). Geometry nahi chhui.
- **Lobby:** grip Char1 before R6/L5 final R6/L5, clear
  before0.216 final0.151 (variance band aur barha,
  imaandari se). Char5 grip R6/L3 dono, clear before
  0.066 final0.083 — grip stable.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative — HC ne nahi chhuay
  (logs/hc-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.600, char7 1.603, char8 1.603, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/hc-qa.log`.
- Winding/normal verify har rebuild prim: HC 54 + HC2 21
  = 75 VERIFY lines; shared accessor check eye/brow/lash/
  wet/cap/scalp/hair/tee samet, pos/nrm sab ×1
  (logs/hc-surgery.log, logs/hc2-surgery.log).
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111hc-*` (111), wide
  composites 6400×928: `v111hc-char78-before-final.png`,
  `v111hc-char5-before-final.png`,
  `v111hc-char1-before-final.png`,
  `v111hc-height-char9-before-final.png`,
  `v111hc-lobby-before-final.png`,
  `v111hc-rewear-before-final.png`,
  `v111hc-rewear78-before-final.png`. Logs `logs/hc-*.log`,
  `logs/hc2-*.log`.

## Files touched (HC scope)

- `tools/free_chars/hc_measure.py`, `hc_glb_surgery.py`,
  `hc2_glb_surgery.py`, `hc_composites.py`, `hc_qa.py`,
  `hc_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1:
  head/hair/scalp/cards/collar/tee/forearm)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111hc.gd`,
  `project/scenes/dev_v111hc.tscn`, screenshots, logs,
  ye doc. Guns/map/HUD/version/release/updater/lobby/
  character_look nahi chhuay (guns changes concurrent HB
  ke hain). Kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char1 slab spread 3mm, seam band — magar aankhen
   aadhi dhaki, slab band, top kaala hole (exposed87,
   81 se regression), sleeve/forearm tube baqi; cells74.
2. Char7 hair zmax0.166, aankhen saaf, gap L12/R14 —
   magar slab-cap band aur cheek/socket crescent baqi,
   cells5.
3. Char8 arc slit barqarar khatam; navy muted cap +
   lamba face baqi.
4. Char5 fringe1.797, cells23 — magar wide/flat face +
   lamba neck + dome-helmet identity door, top exposed
   26 (18 se regression).
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min variance band baqi (Char1
   0.151–0.216, Char5 0.066–0.083); grip dono stable.
7. Phone touch/gyro/FPS proven nahi — Omer device test
   baqi.
