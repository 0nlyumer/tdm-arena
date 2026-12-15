# CHAR GATE HA — Char1 buried-eye fringe + top patch, Char7 slab-cap z, Char5 identity, dome, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char1 ki
aankhen fringe ke neeche dabi hui theen (edge y1.944 vs eye
ymax1.964), edge utha kar aankhen nazar aane lageen, top
skin patch band hua magar slab/dome/seam/sleeve tube baqi
hain.** No commit, no release, no version bump (v5.11.0/
code61 + Content v15 barqarar, version.json nahi chhua,
kuch staged nahi — `git diff --cached` khali verify).
Updater/lobby stamp/cloud nahi chhuay. Before shots fresh
`--import` ke baad, final shots GLB rebuild ke baad fresh
`--import` ke baad. Koi blind tint nahi — measured
geometry, HA+HA2 do pass. Running guns GX/HB Blender ka
lamba intezar kiya; aakhir mein RAM ~0.8–1.5Gi available
par apni runs sequential rakheen (guns chain concurrent
chalti rahi, usay nahi chhua).

## Root cause naapa (logs/ha-measure*.log)

- **Char1 buried eyes (slab asal wajah):** fringe edge
  y1.944, eye y[1.942,1.964], brow y[1.959,1.982], hair
  zmax0.194 vs eye zmax0.105 — fringe aankh/brow dono ko
  dhak raha tha. HA band-fill se cells59→52, phir HA2 edge
  raise ~1.972 + front z cap (hair zmax0.194→0.159):
  **aankhen final shot mein nazar aati hain (aadhi dhaki)**.
  Cells metric 52→79 barha kyunke forehead jaan boojh kar
  khula — imaandari se regression likha hai, visual behtar.
  Slab ymin spread 3→19mm (edge raise ghair-barabar).
- **Char1 top patch:** Scalp/Cards ymax2.015 < head2.023,
  top-view exposed 101 cells. Head top sink (ymax2.023→
  2.011) + scalp/cards raise (→2.025) + top centre shrink:
  exposed 101→81, **orange skin patch final shot mein band,
  kaala hole/slab kinara baqi**.
- **Char1 collar seam:** zmax0.040 vs tee0.032 (8mm proud)
  → cap **0.035**, bottom edge up; patli seam outline baqi.
- **Char1 sleeve/arm tube:** tee side panel |x|0.08–0.092
  narrow kiya; ForearmSkin tube (bind x0.35–0.607) baqi —
  grip risk ki wajah se forearm nahi chhua.
- **Char7 slab-cap/crescent:** hair zmax0.231/cards0.239 vs
  eye0.155 → front z cap: **hair0.190→0.176, cards0.193→0.178**
  (HA2), cheek prim0 0.0727→0.0720, shelf sink, fringe gap
  L7→10mm R11→14mm aankhen saaf, cells3→5, slab spread
  7→6mm. **Slab band + crescent baqi.**
- **Char5 identity:** hair zmax0.187 vs face0.169 → cap
  **0.168**, xmax0.076→0.073, face prim0 0.0519→0.0511,
  top-view exposed27→15 (HA) →18 (HA2 dome widen), cells
  30→28→30, front ymin1.802 aankhen saaf, hair ymax1.890→
  1.887. **Wide/flat face + dome-helmet identity door.**
- **Dome Char1/5/7:** sides/centre down teeno par; dome/
  helmet simt baqi. Char1 hair ymax2.035→2.033.
- **Char8 arc — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm). Geometry nahi chhui.
- **Lobby:** grip Char1 before R6/L5 final R6/L6, clear
  before0.213 final0.201. Char5 grip R6/L3 dono, clear
  before0.068 final0.065 — variance band baqi, grip stable.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative — HA ne nahi chhuay
  (logs/ha-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.601, char7 1.606, char8 1.605, char9 1.598;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/ha-qa.log`.
- Winding/normal verify har rebuild prim: HA 48 + HA2 30
  = 78 VERIFY lines; shared accessor check eye/brow/lash/
  wet/cap/scalp/hair/tee samet (logs/ha-surgery.log,
  logs/ha2-surgery.log).
- Godot import (before+after+final) + chars + lobby1/5
  har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v111ha-*` (150), wide
  composites 6400×928: `v111ha-char78-before-final.png`,
  `v111ha-char5-before-final.png`,
  `v111ha-char1-before-final.png`,
  `v111ha-height-char9-before-final.png`,
  `v111ha-lobby-before-final.png`,
  `v111ha-rewear-before-final.png`,
  `v111ha-rewear78-before-final.png`. Logs `logs/ha-*.log`,
  `logs/ha2-*.log`.

## Files touched (HA scope)

- `tools/free_chars/ha_measure.py`, `ha_glb_surgery.py`,
  `ha2_glb_surgery.py`, `ha_composites.py`, `ha_qa.py`,
  `ha_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1:
  head/hair/scalp/cards/collar/tee)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111ha.gd`,
  `project/scenes/dev_v111ha.tscn`, screenshots, logs,
  ye doc. Guns/map/HUD/version/release/updater/lobby/
  character_look nahi chhuay (guns changes concurrent
  GX/HB ke hain). Kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char1 aankhen nazar aati hain magar aadhi dhaki; slab
   band, top kaala hole, seam outline, sleeve/forearm
   tube baqi; hairline cells79 (forehead khulnay se).
2. Char7 hair zmax0.176, aankhen saaf — magar slab-cap
   band aur cheek/socket crescent baqi, cells5.
3. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
4. Char5 hair xmax0.073, aankhen saaf — magar wide/flat
   face + lamba neck + dome-helmet identity door, cells30.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min variance band baqi (Char1 0.201–0.216,
   Char5 0.065–0.082); grip dono stable.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
