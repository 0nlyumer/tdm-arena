# CHAR GATE GZ — Char1 collar-flap root cause + slab level, Char7 slab/crescent, Char5 identity, dome, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char1 chest
flap ka asal root cause mil gaya aur ledge taqreeban khatam
(patli seam outline baqi), slab spread 8→3mm, Char7 hair
xmax 0.098→0.093, Char5 hair xmax 0.080→0.076 aankhen saaf,
magar slab-cap, dome-helmet, top skin patch aur identity
gaps baqi hain.** No commit, no release, no version bump
(v5.11.0/code61 + Content v15 barqarar, version.json nahi
chhua, kuch staged nahi — `git diff --cached` khali verify).
Updater/lobby stamp/cloud nahi chhuay. Heavy runs sequential;
running guns GX (Godot + Blender falcon/hornet) ka lamba
intezar kiya final shots se pehle. Before shots fresh
`--import` ke baad, final shots GLB rebuild ke baad fresh
`--import` ke baad (GZ3 collar ke baad dobara import+shots).
Koi blind tint nahi — sirf measured geometry, GZ+GZ2+GZ3
teen pass.

## Root cause naapa (logs/gz-probe*.log, gz-measure.log, flap tests)

- **Char1 flap — asal root cause Char1Collar hai, TeePanel
  nahi:** pehle shak skinning par tha (TeePanel weights 100%
  Spine2 vs TeeWhite chest 44% Neck/44% Spine2, bind z-gap
  p50 15.1mm) — NN weight transfer + shrink/sink kiya magar
  flap shot mein barqarar raha. Node-hide tests pehle
  PerfMergedBody merge ki wajah se invalid thay (source hide
  karne se merged mesh nahi chhupta; visible list mein sirf
  PerfMergedBody/ForearmTube/HandMesh thay). Raw spawn
  color-code shot (`v111gz-flap7-flap-hide-colorcode.png`,
  Body laal/TeeWhite hara/Collar neela) mein flap **neela =
  Char1Collar** nikla. TeePanel game mein hidden hai
  (character_look Char1-prefix visibility rule), is liye
  panel bury/weights kabhi flap ki wajah thay hi nahi.
  Collar front zmax0.082 y1.635 vs tee front z0.032 —
  50mm proud ledge. GZ3: collar front z cap ~0.036, bottom
  edge +10mm, front x shrink.
  **Final: flap ledge taqreeban khatam, chest par sirf
  patli seam outline baqi (composite panel 4).**
- **Char1 slab/cells/dome:** slab spread8mm std2.3 (GY sine
  regression) → edge level 1.945±1.5mm: **spread8→3mm
  std2.3→1.1**. Hair ymax2.055 (head2.023, 32mm shell)
  → **2.035**. Hairline cells55→66 (band down-pull se naye
  holes y1.948–1.988, gz=-9) → GZ2 centre compress+forward
  + forehead sink: **cells59** — shuruaat se ab bhi zyada,
  imaandari se regression baqi. Top skin patch baqi.
- **Char7 slab-cap/crescent:** hair xmax0.098 ka vert
  side-skirt y1.75 par tha (GZ window se bahar) → GZ2 skirt
  narrow: **xmax0.098→0.093**, cheek prim0 0.0739→0.0727,
  slab spread4→7mm std1.3→2.0 (edge sine break, jaan
  boojh kar), fringe gap L10→7mm R11mm (aankhen saaf,
  eye/brow/lash/wet nahi chhuay), cells3 barqarar.
  **Slab-cap kinara + cheek/socket crescent baqi.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf.
  GZ mein Char8 geometry nahi chhui.
- **Char5 identity/cells:** hair xmax0.080 ka vert skirt
  y1.723 par tha → **xmax0.080→0.076**, face prim0
  0.0526→0.0519, forward-push (edge y nahi giraya) cells
  31→30, front ymin1.803 aankhen saaf. **Wide/flat face +
  dome-helmet identity reference se door, cells30 baqi.**
- **Hair dome Char1/5/7:** teeno par sides/centre down;
  dome/helmet simt baqi.
- **Lobby:** grip Char1 before R6/L5 final R6/L5, clear
  before0.208 final0.211. Char5 grip R6/L3 dono, clear
  before0.082 final0.067 — variance band baqi, grip stable.
  Harness/lobby code nahi chhua (flap mode sirf dev harness
  mein izafa).
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GZ ne nahi chhuay
  (logs/gz-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.603, char7 1.605, char8 1.602, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/gz-qa.log`.
- Winding/normal verify har rebuild prim: GZ 45 + GZ2 30 +
  GZ3 3 = 78 VERIFY lines; shared accessor check eye/brow/
  lash/wet/cap/scalp/hair/tee samet (logs/gz-surgery.log,
  logs/gz2-surgery.log, logs/gz3-surgery.log).
- Godot import (before+final+final2) + chars + lobby1/5
  har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v111gz-*` (137), wide
  composites 6400×928: `v111gz-char78-before-final.png`,
  `v111gz-char5-before-final.png`,
  `v111gz-char1-before-final.png`,
  `v111gz-height-char9-before-final.png`,
  `v111gz-lobby-before-final.png`,
  `v111gz-rewear-before-final.png`,
  `v111gz-rewear78-before-final.png`,
  flap root-cause `v111gz-flap7-flap-hide-colorcode.png`
  + `v111gz-flap-hide-test6.png`.
  Logs `logs/gz-*.log`, `logs/gz2-*.log`, `logs/gz3-*.log`.

## Files touched (GZ scope)

- `tools/free_chars/gz_measure.py`, `gz_probe.py`,
  `gz_glb_surgery.py`, `gz2_glb_surgery.py`,
  `gz3_glb_surgery.py`, `gz_composites.py`, `gz_qa.py`,
  `gz_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1:
  panel weights, hair/head, collar)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gz.gd` (flap mode samet),
  `project/scenes/dev_v111gz.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GX ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char1 flap ledge khatam, seam outline baqi; slab band,
   sleeve/arm tube, top skin patch baqi, hairline cells59
   (shuruaat 55 se zyada).
2. Char7 hair xmax0.093, aankhen saaf — magar hair slab-cap
   aur cheek/socket crescent baqi, cells3.
3. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
4. Char5 hair xmax0.076, aankhen saaf — magar wide/flat
   face + lamba neck + dome-helmet identity door, cells30.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min variance band baqi (Char1 0.208–0.216,
   Char5 0.065–0.082); grip dono stable.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
