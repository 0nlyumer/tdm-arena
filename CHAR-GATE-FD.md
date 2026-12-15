# CHAR GATE FD — Char7 lid dash/socket, Char8 brim flush, Char5 neck/brow, Char1 fringe/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61, git status mein untouched). Live APK v5.11.0/code61
+ Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Heavy runs guns ke saath sequential: har run se pehle
process/RAM check (avail ~1.0–1.7GB, guns godot/blender us waqt
nahi chal raha tha), OOM nahi hua. Har iteration fresh
`--import` ke baad shots. AM/AQ dobara nahi chalaye. FD mein
koi regression/overshoot nahi aaya, is liye FD2 ki zaroorat
nahi pari — final = FD state.

## Root-cause naapa (logs/fd-measure.log)

- **Char7 lid dash/socket/brow:** Brow y1.855–64, UpLid
  y1.853–59 z0.145 sab se proud, grey-brown (0.55/0.46/0.42)
  face (0.80/0.60/0.47) ke muqable — teeno (brow/UpLid/UpLash)
  ek hi band mein stacked thay, yehi slash + white lid dash
  tha; socket ring shadow oval. FD: brow +7mm upar alag band
  (y1.863–71), patla (y×0.75), tang, sink 4mm; UpLid sink
  7mm (z0.138) + patla + skin-tone material (0.70/0.54/0.43),
  LoLid sink 4mm + skin-tone (0.66/0.50/0.40), lash sink/
  patla; iris 13×16→16×18mm, pupil 3×5→5×6mm; socket ring
  +6mm / browband +5mm fill (core excluded). **Lid dash
  khatam, brow slash patla/alag, iris saaf khula — socket
  hollow oval baqi, sab se kamzor (honest gap).**
- **Char8 cap arc:** Brim centre z0.076 cap front z0.071 se
  5mm proud. FD: brim peeche 3mm/upar 1mm/tang x0.97
  (z0.073), cap front root +3mm fill (z0.073) — flush.
  **Arc slit wazeh patla/chhota, navy muted neela barqarar —
  slit phir bhi baqi, gap.**
- **Char5 identity:** Neck y1.66 width 98mm, jaw y1.75
  163mm, brow 50mm eye band par, chin-shirt lamba. FD: neck
  +10% widen (98→107mm), jaw +4% (163→170mm), temple +2.5%,
  chin +5mm uthao, brow 50→44mm/patla/+4mm upar, eye white
  chhota iris/pupil bara, fringe cards sink. **Jaw/neck
  bhara, brow halka — identity phir bhi reference se door
  (lamba face/neck asal masla).**
- **Char1 slab/panel/sleeve/neck:** Fringe slab, sleeve end
  x0.294, chest panel flat, collar neck gap. FD: fringe
  clump-wave (6+7mm sin) + sink 4mm + corner andar, sleeve
  end andar 10mm (xmax0.284)/neeche/aagay + tube patla
  (axis ki taraf 13%), chest centre sink + fold wave, collar
  sides +9mm/front +5mm + neck ki taraf pull. **Fringe clump
  toota, skin patch nahi — slab block, chest panel, sleeve
  tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fd-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** before R6/L3mm clear_min0.216 →
  final R6/L3mm, sway lpalm_max15mm, clear_min0.217
  (grip wrap barqarar, clipping nahi).
- **Lobby grip Char5:** before R6/L5mm clear_min0.220 →
  final R6/L3mm, sway lpalm_max8mm, clear_min0.228.
- **Height parity final:** char1 1.632, char5 1.604, char7
  1.609, char8 1.605, char9 1.598 (lineup head_top); soles
  ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fd-qa-final.log`.
- Winding/normal verify har rebuild prim: FD 129 VERIFY
  lines; POS/NRM shared accessor x1 sab checked prims par
  (Char5 Brow idx x2 L/R shared, position unique).
- Godot import (before/after/final) + chars + lobby1/5 har
  dafa exit 0, script error 0.
- Evidence: shots `screenshots/v92fd-*` (160), wide
  composites 6400×928:
  `v92fd-char78-before-final.png`,
  `v92fd-char5-before-final.png`,
  `v92fd-char1-before-final.png`,
  `v92fd-height-char9-before-final.png`,
  `v92fd-lobby-before-final.png`,
  `v92fd-rewear-before-final.png`,
  `v92fd-rewear78-before-final.png`.
  Logs `logs/fd-*.log`.

## Files touched (FD scope)

- `tools/free_chars/fd_measure.py`, `fd_measure_final.py`,
  `fd_glb_surgery.py`, `fd_composites.py`, `fd_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v92fd.gd`,
  `project/scenes/dev_v92fd.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Lid dash khatam, brow patla/
   alag, iris khula hai.
2. Char5 identity reference se door (lamba face/neck);
   jaw/neck bhare, fringe spikes halke baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
