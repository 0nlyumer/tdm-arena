# CHAR GATE FL — Char7 socket fill, Char8 ridge, Char5 brow/trap, Char1 brow/patch/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential rakhne ki
koshish: process/RAM check har run se pehle (avail ~1.0–1.4GB),
lobby5 ke waqt guns import concurrent chala phir bhi exit 0,
OOM nahi hua. Fresh `--import` ke baad shots. AM/AQ dobara
nahi chalaye. Before shots FK final state hain (v98fk-final →
v99fl-before copy).

## Root-cause naapa (logs/fl-measure.log)

- **Char7 hollow oval (sab se kamzor):** head annulus zmed
  0.140 (d12–22mm) → 0.120 (d32–45mm) socket depression ring,
  iris z0.151 clear, brow 45×15mm blob z0.145. FL: annulus
  fill +7mm graded (centre taper — eye bury NAHI), brow
  1.18x/0.82y (45×15→53×13mm) aagay2 (z0.147 < pupil
  z0.152), lids/lash aagay1.5, centre fringe point upar6,
  dome halka. **Annulus zmed 0.120→0.127, socket span 20mm,
  brow-uplid gap 1mm, iris 17mm clear — hollow oval phir
  bhi baqi, sab se kamzor (honest gap).**
- **Char8 cap arc slit:** ridge z0.078 @y1.92 vs valley
  0.068 @y1.905 / 0.063 @y1.94. FL: ridge −5mm (z0.074),
  valleys +3mm, brim aagay1 (z0.073). **Arc slit aur patla,
  navy muted barqarar — slit phir bhi baqi.**
- **Char5 identity/trap:** brow z0.096 < head z0.101 buried
  (sirf tip nazar), eye z0.069 recessed, trap 211mm, neck
  147mm, cheek 211mm. FL: brow aagay8/upar6 flatten
  (54×19→58×15mm, z0.104), eye/pupil aagay4 (iris z0.073),
  trap andar6 (211→201mm), neck +4% (147→153mm), cheek
  taper3 (211→206mm), compress2, hair patch cover.
  **Brow phir bhi grey slash jaisa, identity reference se
  door (lamba face/neck, trap diamond baqi).**
- **Char1 slab/panel/sleeve/patch:** brow z0.096 < eye
  z0.105 buried, forehead skin patch (scalp front y1.959,
  cards front y1.997 gap), sleeve xmax243, wing209. FL:
  brow aagay10/upar2 (z0.106, ab nazar aata hai), scalp/hair
  front neeche8/aagay3 patch cover, cards fringe upar4,
  sleeve end andar6 (243→237mm), wing neeche4 (209→204mm),
  collar/neck pull halka. **Slab block, chest panel, sleeve
  tube, neck gap baqi; forehead skin patch phir bhi nazar
  aata hai.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fl-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max12mm,
  clear_min0.182 (FK 0.224 tha — pose-timing variance,
  surgery se grip geometry nahi chhui; wrap barqarar,
  clipping nazar nahi).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max16mm,
  clear_min0.225.
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.603, char7 1.608, char8 1.604, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fl-qa.log`.
- Winding/normal verify har rebuild prim: FL 126 VERIFY
  lines; POS/NRM/IDX shared accessor check sab touched
  chars par (90 SHARED lines, sab x1, logs/fl-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v99fl-*` (104 + 7 composites),
  wide composites 6400×928:
  `v99fl-char78-before-final.png`,
  `v99fl-char5-before-final.png`,
  `v99fl-char1-before-final.png`,
  `v99fl-height-char9-before-final.png`,
  `v99fl-lobby-before-final.png`,
  `v99fl-rewear-before-final.png`,
  `v99fl-rewear78-before-final.png`.
  Logs `logs/fl-*.log`.

## Files touched (FL scope)

- `tools/free_chars/fl_measure.py`, `fl_measure_final.py`,
  `fl_glb_surgery.py`, `fl_composites.py`, `fl_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v99fl.gd`,
  `project/scenes/dev_v99fl.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Annulus fill ke baad bhi oval
   khatam nahi; iris clear hai, eye bury nahi hua.
2. Char5 identity reference se door (lamba face/neck, trap
   diamond 201mm baqi); brow grey slash jaisa, hair dome
   patch baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; forehead skin patch nazar aata hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
