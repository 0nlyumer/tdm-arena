# CHAR GATE FE — Char7 socket oval, Char8 arc slit, Char5 neck compress, Char1 fringe/wing

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61, git status mein untouched). Live APK v5.11.0/code61
+ Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Heavy runs guns ke saath sequential: har run se pehle
process/RAM check (avail ~0.85–1.8GB), OOM nahi hua. Har
iteration fresh `--import` ke baad shots. AM/AQ dobara nahi
chalaye. FE mein koi regression/overshoot nahi aaya, is liye
FE2 ki zaroorat nahi pari — final = FE state.

## Root-cause naapa (logs/fe-measure.log)

- **Char7 socket oval (sab se kamzor):** Eye band head zmax
  0.138, cheek 0.142, browband 0.132 — profile qareeb flat,
  oval asal mein lid-ring outline + socket depression shading
  hai; iris 16×18mm dot jaisa lagta tha. FE: inner-ring fill
  +5mm (core exclude chhota), under-eye +4mm, browband +3mm;
  lids/lash tang (x0.88) + sink 2–4mm; iris 16→19mm, pupil
  5→6.5mm, eye-white x1.06; brow level (outer +3mm, slash
  kam). **Oval chhota/halka, iris wazeh bara — socket hollow
  oval phir bhi baqi, sab se kamzor (honest gap).**
- **Char8 cap arc:** Brim/cap z flush (0.073/0.073) magar arc
  slit baqi tha — brim root edge cap par dark line. FE: brim
  upar 2.5mm cap mein bury, peeche 2mm, tang x0.98; cap root
  band +4mm fill. **Arc slit aur patla/chhota, navy muted
  neela barqarar — slit phir bhi baqi, gap.**
- **Char5 identity:** Neck 107mm magar chin (y1.729) se shirt
  (y1.527) ~200mm lamba. FE: head/neck compress 7mm
  (y>1.70 taper, eye/brow/hair/scalp/cards saath), neck +7%,
  trapezius +10%, jaw +3%, cheek +2%, chin +4mm, fringe
  cards neeche 5mm + sink 6mm, iris bara. **Neck bhara,
  face halka chhota — identity phir bhi reference se door
  (lamba face/neck asal masla).**
- **Char1 slab/wing/sleeve/panel:** Fringe slab band,
  shoulder wing flap, sleeve xmax0.284, chest panel flat,
  collar neck gap. FE: fringe wave gehra (4+9mm sin) + sink
  3mm + side corner upar 8mm taper, wing neeche 18mm/andar
  8mm, sleeve end andar 8mm (xmax~0.276) + tube patla 10%,
  chest pec curve + centre sink, collar sides +6mm/front
  +4mm + neck pull. **Fringe clump aur toota, skin patch
  nahi — slab block, chest panel, sleeve tube, neck gap
  baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fe-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** before R6/L3mm clear_min0.217 →
  final R6/L3mm, sway lpalm_max20mm, clear_min0.219
  (grip wrap barqarar, clipping nahi).
- **Lobby grip Char5:** before R6/L3mm clear_min0.229 →
  final R6/L3mm, sway lpalm_max15mm, clear_min0.219.
- **Height parity final:** char1 1.634, char5 1.602, char7
  1.607, char8 1.607, char9 1.598 (lineup head_top); soles
  ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fe-qa-final.log`.
- Winding/normal verify har rebuild prim: FE 129 VERIFY
  lines; POS/NRM shared accessor x1 sab checked prims par.
- Godot import (before/after/final) + chars + lobby1/5 har
  dafa exit 0, script error 0.
- Evidence: shots `screenshots/v92fe-*` (160), wide
  composites 6400×928:
  `v92fe-char78-before-final.png`,
  `v92fe-char5-before-final.png`,
  `v92fe-char1-before-final.png`,
  `v92fe-height-char9-before-final.png`,
  `v92fe-lobby-before-final.png`,
  `v92fe-rewear-before-final.png`,
  `v92fe-rewear78-before-final.png`.
  Logs `logs/fe-*.log`.

## Files touched (FE scope)

- `tools/free_chars/fe_measure.py`, `fe_measure_final.py`,
  `fe_glb_surgery.py`, `fe_composites.py`, `fe_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v92fe.gd`,
  `project/scenes/dev_v92fe.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Oval halka, iris bara, brow
   level hai.
2. Char5 identity reference se door (lamba face/neck);
   neck/trapezius bhare, fringe halka baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
