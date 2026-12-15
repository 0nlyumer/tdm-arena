# CHAR GATE FI — Char7 lid plane/socket span, Char8 cap ridge, Char5 trap, Char1 wing/fringe

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential: FH Blender +
Godot fh-test khatam honay ka wait kiya, har run se pehle
process/RAM check (avail ~0.61–1.2GB), OOM nahi hua. Fresh
`--import` ke baad shots. AM/AQ dobara nahi chalaye. Before
shots FG final state hain (GLB unchanged thay, v94fg-final →
v96fi-before copy).

## Root-cause naapa (logs/fi-measure.log)

- **Char7 socket oval (sab se kamzor):** UpLid y1.852–1.858
  iris top (1.849) se oopar, LoLid shelf y1.828–1.833, lids
  z0.134–0.139 iris z0.152 se 13–18mm peeche, brow z0.135,
  socket span 30mm, lids 21–23mm chaure vs eye 27mm. FI:
  eye/iris NAHI chhua (bury nahi, FF overshoot sabak); UpLid
  neeche 5mm + chaura 26mm + aagay 6mm (z0.145), LoLid upar
  3mm + chaura 27mm + aagay 5mm (z0.139), brow neeche 3mm +
  aagay 6mm (z0.141, 40×10mm), temple fin andar, hair dome
  halka flatten. **Socket span 30→23mm, brow wazeh/qareeb,
  iris bara/clear barqarar — hollow oval phir bhi baqi,
  sab se kamzor (honest gap).**
- **Char8 cap arc slit:** Cap front ridge zmax 0.085 @y1.92,
  brim z0.067. FI: ridge smooth −3mm (z0.082), low band
  +2mm, brim aagay 2mm/upar 1mm (z0.069). **Arc slit aur
  patla, navy muted neela barqarar — slit phir bhi baqi.**
- **Char5 identity/trap:** Trap diamond 274mm @y1.59 vs neck
  127mm @y1.68. FI: diamond point andar 14mm + upar 6mm
  (274→246mm @y1.59, 243→218 @y1.56), neck +6% (127→135mm),
  head/neck compress 5mm aur (eye/brow/hair/scalp/cards
  saath), jaw +3%, hairline front neeche 8mm, brow neeche
  4mm/mota. **Trap naram, neck bhara — identity phir bhi
  reference se door (lamba face/neck, diamond baqi).**
- **Char1 slab/wing/sleeve/panel:** Tee xmax 0.265, wing
  xmax 0.222, fringe slab, collar neck gap. FI: wing neeche
  12mm/andar 10mm (wing xmax 222→217mm), sleeve end andar
  8mm (xmax 265→257mm), fringe sink 4mm + wave + corner
  taper, dome flatten, chest centre sink, collar upar +
  neck pull mazboot. **Skin patch nahi — slab block, chest
  panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fi-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max16mm,
  clear_min0.222 (FG 0.195 se behtar, sway variance; grip
  wrap barqarar, clipping nazar nahi).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max8mm,
  clear_min0.227.
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.602, char7 1.606, char8 1.605, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fi-qa.log`.
- Winding/normal verify har rebuild prim: FI 120 VERIFY
  lines; POS/NRM/IDX shared accessor check sab touched
  chars par (81 SHARED lines, sab x1, logs/fi-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v96fi-*` (104 + 7 composites),
  wide composites 6400×928:
  `v96fi-char78-before-final.png`,
  `v96fi-char5-before-final.png`,
  `v96fi-char1-before-final.png`,
  `v96fi-height-char9-before-final.png`,
  `v96fi-lobby-before-final.png`,
  `v96fi-rewear-before-final.png`,
  `v96fi-rewear78-before-final.png`.
  Logs `logs/fi-*.log`.

## Files touched (FI scope)

- `tools/free_chars/fi_measure.py`, `fi_measure_final.py`,
  `fi_glb_surgery.py`, `fi_composites.py`, `fi_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v96fi.gd`,
  `project/scenes/dev_v96fi.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent FH round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Socket span 23mm, brow wazeh,
   iris bara/clear hai; eye bury nahi hua, magar oval
   khatam nahi.
2. Char5 identity reference se door (lamba face/neck, trap
   diamond 246mm baqi); neck bhara, fringe halka baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
