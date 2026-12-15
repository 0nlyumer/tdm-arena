# CHAR GATE FM — Char7 annulus/pupil, Char8 cap smooth, Char5 neck/brow, Char1 scalp/fringe

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential rakhne ki
koshish: guns godot (fh-after/fn-test) ke dauraan RAM avail
375MB tak gira, intezar kiya; import/chars/lobby ke waqt guns
fn-test2 concurrent phir bhi sab exit 0, OOM nahi hua. Fresh
`--import` ke baad shots. AM/AQ dobara nahi chalaye. Before
shots FL final state hain (v99fl-final → v100fm-before copy).

## Root-cause naapa (logs/fm-measure.log)

- **Char7 hollow oval (sab se kamzor):** annulus d32–45mm
  zmed 0.127 vs inner ring 0.141–143 (14–16mm step), pupil
  sirf 6×7mm, iris halka 0.30/0.18/0.10, brow patla slash.
  FM: outer annulus fill +6mm graded + inner +3mm (centre
  taper — eye bury NAHI), brow 1.05x/1.25y neeche3 (h13→16mm,
  brow-uplid gap −4mm overlap), pupil 1.35x (6×7→8×9mm,
  z0.153 frontmost), eyewhite aagay2, lids peeche1.5 (white
  reveal), iris 0.17/0.10/0.06 + brow 0.10/0.07/0.05 gehra,
  fringe centre upar3, dome halka. **Annulus zmed
  0.127→0.134, socket span 20mm, iris/pupil clear — hollow
  oval phir bhi baqi, sab se kamzor (honest gap).** LOD2 brow
  zmax FL state mein 0.148 tha, guard iris-mat par rakha.
- **Char8 arc slit:** cap profile wavy (z0.072@1.90,
  0.066@1.91, 0.074@1.92–30, 0.066@1.94). FM wider smoothing
  ridge −4mm, valleys +4/+3mm, brim aagay1 (z0.074). Profile
  ab 0.067–0.075 band. **Arc slit phir bhi nazar aata hai,
  navy muted barqarar.**
- **Char5 identity/trap:** eye iris z0.073 vs head z0.101–108
  (28mm recessed), brow mat 0.34/0.20/0.12 halka (grey slash
  ki wajah), trap 201–205mm, neck 153mm, cheek 206mm vs
  forehead 135mm. FM: eye aagay6 (iris z0.079), brow mat
  0.16/0.11/0.08 gehra + 1.06x/1.15y, trap andar10
  (201→181mm), neck andar6 (153→131mm), cheek andar6
  (206→194mm), compress3, hair patch cover neeche5.
  **Brow gehra hua magar slash shape baqi, identity reference
  se door (lamba face/neck, trap diamond baqi), hair patch
  hole phir bhi nazar aata hai.**
- **Char1 patch/slab/sleeve:** scalp mat grey 0.8/0.8/0.8
  (patch sheen ki wajah), cards front ymin 1.997 vs scalp
  1.959 (38mm gap, skin band), sleeve xmax237. FM: scalp mat
  0.20/0.15/0.11 hair-rang, cards fringe neeche9, scalp/hair
  front neeche5/aagay2, brow neeche2/aagay2 (z0.108), sleeve
  end andar5 (237→232mm), wing neeche3, chest centre peeche2,
  collar upar2. **Forehead skin patch chhota magar baqi; slab
  fringe block, chest panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fm-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max16mm,
  clear_min0.194 (FL 0.182 tha — pose-timing variance; wrap
  barqarar, clipping nazar nahi).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max13mm,
  clear_min0.183 (FL 0.225 tha — variance, grip geometry
  nahi chhui).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.600, char7 1.607, char8 1.601, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fm-qa.log`.
- Winding/normal verify har rebuild prim: FM 138 VERIFY
  lines; POS/NRM/IDX shared accessor check sab touched
  chars par (99 SHARED lines, logs/fm-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v100fm-*` (111, jin mein 7
  composites), wide composites 6400×928:
  `v100fm-char78-before-final.png`,
  `v100fm-char5-before-final.png`,
  `v100fm-char1-before-final.png`,
  `v100fm-height-char9-before-final.png`,
  `v100fm-lobby-before-final.png`,
  `v100fm-rewear-before-final.png`,
  `v100fm-rewear78-before-final.png`.
  Logs `logs/fm-*.log`.

## Files touched (FM scope)

- `tools/free_chars/fm_measure.py`, `fm_measure_final.py`,
  `fm_glb_surgery.py`, `fm_composites.py`, `fm_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v100fm.gd`,
  `project/scenes/dev_v100fm.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Pupil/brow behtar, iris clear,
   eye bury nahi hua, magar oval khatam nahi.
2. Char5 identity reference se door (lamba face/neck, trap
   181mm baqi); brow gehra magar slash shape, hair patch
   hole baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; forehead skin patch nazar aata hai.
4. Char8 cap black arc slit baqi; navy muted neela hai,
   grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
