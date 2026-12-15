# CHAR GATE FB — Char7 brow/socket, Char8 brim arc, Char5 neck/jaw, Char1 fringe/tee

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61, git status mein untouched). Live APK v5.11.0/code61
+ Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Heavy runs guns ke saath sequential: har run se pehle
process/RAM check, guns godot/blender ke dauran avail 184MB–
640MB tak gaya to ruke rahe; apne runs avail ~0.89–2.0GB,
OOM nahi hua. Har iteration fresh `--import` ke baad shots.
AM/AQ dobara nahi chalaye. FB mein koi regression/overshoot
nahi aaya, is liye FB2 ki zaroorat nahi pari — final = FB state.

## Root-cause naapa (logs/fb-measure.log)

- **Char7 brow/socket:** Brow 44×11mm, inner z0.133 proud /
  outer z0.104 sunk — z-gradient hi black slash/dash tha;
  UpLash z0.140 sab se proud. FB: brow 37×9mm (x0.84, y0.80),
  z-gradient flat (inner −6mm, outer +7mm), halka upar; lash
  sink/patla (z0.136); socket lower-ring +5mm fill (core
  excluded); eye stack halka bara/aagay (white 23×22mm,
  iris saaf khula). **Brow slash patla/chhota — socket hollow
  oval + white lid dash baqi, sab se kamzor (honest gap).**
- **Char8 cap arc:** Brim z0.081 cap front z0.067 se 14mm
  proud, arc slit baqi tha. FB: brim peeche 5mm/upar 2mm/
  tang x0.96 (z0.076), cap front root +4mm fill (z0.071).
  **Arc slit wazeh patla/chhota, navy muted neela barqarar —
  slit phir bhi baqi, gap.**
- **Char5 identity:** Neck y1.66 width 90mm, jaw y1.74
  155mm, shirt top 1.527 se chin tak lamba neck. FB: neck
  +13% widen (90→98mm), jaw/cheek +5.5% (155→163mm), chin
  +6mm uthao, brow halka chora. **Jaw/neck bhara — identity
  phir bhi reference se door (lamba face/neck asal masla).**
- **Char1 slab/panel/sleeve/neck:** Fringe front ymin1.963
  smooth slab oval, sleeve end x0.305 arm se alag, chest
  panel flat. FB: fringe edge +9mm wave-clump uthao + sink
  5mm (ymin1.973), sleeve end andar 11mm/neeche 9mm/aagay
  7mm (xmax0.294), chest fold wave, collar sides +7mm.
  **Fringe edge toota, skin patch nahi — slab block, chest
  panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fb-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** before R6/L3mm clear_min0.174
  (sway variance) → final R6/L4mm, sway lpalm_max11mm,
  clear_min0.219 (grip wrap barqarar, clipping nahi).
- **Lobby grip Char5:** before R6/L3mm clear_min0.228 →
  final R6/L5mm, sway lpalm_max8mm, clear_min0.225.
- **Height parity final:** char1 1.632, char5 1.605, char7
  1.604, char8 1.602, char9 1.598 (lineup head_top); soles
  ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fb-qa-final.log`.
- Winding/normal verify har rebuild prim: FB 96 VERIFY
  lines; POS/NRM/IDX shared accessor x1 sab checked prims par.
- Godot import (before/after/final) + chars + lobby1/5 har
  dafa exit 0, script error 0.
- Evidence: shots `screenshots/v92fb-*` (153), wide
  composites 6400×928:
  `v92fb-char78-before-final.png`,
  `v92fb-char5-before-final.png`,
  `v92fb-char1-before-final.png`,
  `v92fb-height-char9-before-final.png`,
  `v92fb-lobby-before-final.png`,
  `v92fb-rewear-before-final.png`,
  `v92fb-rewear78-before-final.png`.
  Logs `logs/fb-*.log`.

## Files touched (FB scope)

- `tools/free_chars/fb_measure.py`, `fb_measure_final.py`,
  `fb_glb_surgery.py`, `fb_composites.py`, `fb_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v92fb.gd`,
  `project/scenes/dev_v92fb.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval + brow slash/dash baqi —
   socket/head shape asal masla hai, sab se kamzor. Iris
   khula hai, brow pehle se patla hai.
2. Char5 identity reference se door (lamba face/neck);
   jaw/neck bhare, fringe spikes halke baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
