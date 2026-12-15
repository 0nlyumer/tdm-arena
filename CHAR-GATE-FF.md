# CHAR GATE FF — Char7 socket/iris, Char8 arc slit, Char5 neck, Char1 fringe/wing (+FF2 Char7 corrective)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential: clear slot
ka wait, har run se pehle process/RAM check (avail ~1.0–1.7GB),
OOM nahi hua. Har iteration fresh `--import` ke baad shots.
AM/AQ dobara nahi chalaye. Before shots FE final state hain
(GLB unchanged thay, v92fe-final → v93ff-before copy).

## Root-cause naapa (logs/ff-measure.log)

- **Char7 socket oval (sab se kamzor):** Lids sirf 17–20mm,
  eye 24×22mm, iris 19mm — oval head socket ring shading hai
  (eye band zmax 0.142, below-eye 0.147). FF: broader ring
  fill +6mm, under +5, browband +4, temple +3; iris 19→21mm,
  eye-white chaura, lids/lash tang+sink, brow level. **FF
  overshoot: fill ne eye bury kar diya, iris slit + brow tiny
  dash (after shots). FF2 corrective: ring −4mm wapas, eye/
  pupil aagay +3mm, lids aagay, brow bara. Final: iris wazeh
  bara/clear, brow level — socket hollow oval phir bhi baqi,
  sab se kamzor (honest gap).**
- **Char8 cap arc:** Brim zmax 0.071, cap front 0.077, arc
  slit baqi. FF: brim upar 2mm cap mein bury, peeche 2.5mm,
  tang x0.99; cap root band +5mm + low band +3mm fill. **Arc
  slit aur patla/chhota, navy muted neela barqarar — slit
  phir bhi baqi, gap.**
- **Char5 identity:** Chin y1.730, shirt y1.527 (~200mm),
  neck width y1.66 par 114mm, trap slab 276mm pointed. FF:
  head/neck compress 6mm aur (y>1.70 taper, eye/brow/hair/
  scalp/cards saath), neck +6%, trapezius +6% + slab point
  naram, jaw +3%, cheek +2%, chin +3mm, fringe cards neeche
  4mm + sink 4mm, iris bara. **Neck bhara, iris clear —
  identity phir bhi reference se door (lamba face/neck).**
- **Char1 slab/wing/sleeve/panel:** Tee xmax 0.276, fringe
  slab, shoulder wing flap, chest panel flat, collar neck
  gap. FF: fringe wave gehra + sink 4mm + corner taper, wing
  neeche 14mm/andar 6mm, sleeve end andar 6mm + tube patla,
  chest pec curve + centre sink, collar sides +5mm/front
  +3mm + neck pull. **Skin patch nahi — slab block, chest
  panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/ff-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max14mm,
  clear_min0.225 (grip wrap barqarar, clipping nahi).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max13mm,
  clear_min0.225.
- **Height parity final:** char1 1.633, char5 1.601, char7
  1.603, char8 1.604, char9 1.593 (lineup head_top); soles
  ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/ff-qa-final.log`.
- Winding/normal verify har rebuild prim: FF 129 + FF2 60
  VERIFY lines; POS/NRM shared accessor x1 sab checked prims.
- Godot import (after/final) + chars (after/final) +
  lobby1/5 har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v93ff-*` (160), wide
  composites 6400×928:
  `v93ff-char78-before-final.png`,
  `v93ff-char5-before-final.png`,
  `v93ff-char1-before-final.png`,
  `v93ff-height-char9-before-final.png`,
  `v93ff-lobby-before-final.png`,
  `v93ff-rewear-before-final.png`,
  `v93ff-rewear78-before-final.png`
  (+ before-after composites FF overshoot ke saboot).
  Logs `logs/ff-*.log`, `logs/ff2-surgery.log`.

## Files touched (FF scope)

- `tools/free_chars/ff_measure.py`, `ff_measure_final.py`,
  `ff_glb_surgery.py`, `ff2_glb_surgery.py`,
  `ff_composites.py`, `ff_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v93ff.gd`,
  `project/scenes/dev_v93ff.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Iris bara/clear, brow level hai;
   FF overshoot FF2 se theek hua, final FE se behtar magar
   oval khatam nahi.
2. Char5 identity reference se door (lamba face/neck);
   neck/trapezius bhare, fringe halka baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
