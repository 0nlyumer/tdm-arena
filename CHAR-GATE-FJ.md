# CHAR GATE FJ — Char7 socket ring fill, Char8 ridge, Char5 trap, Char1 wing/fringe

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential: har run se
pehle process/RAM check (avail ~0.77–1.35GB), OOM nahi hua.
Fresh `--import` ke baad shots. AM/AQ dobara nahi chalaye.
Before shots FI final state hain (GLB FI surgery ke baad
unchanged thay, v96fi-final → v97fj-before copy).

## Root-cause naapa (logs/fj-measure.log)

- **Char7 hollow oval (sab se kamzor):** socket span 23mm,
  brow 40×10mm y1.857–868 z0.141, uplid y1.847–854 z0.145,
  lolid y1.831–837 z0.139, iris 22mm z0.151, pupil z0.152.
  Head eyeX zmax 0.144 @y1.84 vs centre 0.129 (cheek ring).
  FJ: head socket-ring fill +3mm (eye centre se 16–40mm ring,
  z>0.09; eye/iris NAHI chhua, bury nahi), cheek bulge −2mm,
  brow 43×13mm neeche 2/aagay 3 (z0.144), uplid neeche
  2/aagay 3 (z0.148, iris z0.151 se peeche — clear barqarar),
  lolid upar 1/aagay 2, lash saath, temple andar, dome halka.
  **Socket span 23→21mm, brow-uplid gap 4→2mm, brow wazeh/
  qareeb, iris bara/clear — hollow oval phir bhi baqi, sab
  se kamzor (honest gap).**
- **Char8 cap arc slit:** ridge z0.082 @y1.92, brim z0.069.
  FJ: ridge −2mm (z0.081), low band +1.5mm, brim aagay
  1/upar 1 (z0.070). **Arc slit aur patla, navy muted
  barqarar — slit phir bhi baqi.**
- **Char5 identity/trap:** trap diamond 246mm @y1.59 vs neck
  135mm @y1.68. FJ: point andar 10/upar 4 (246→226mm),
  neck +4% (135→140mm), compress 4mm aur, brow 47×15mm
  neeche 3/mota, hairline front neeche 6. **Trap naram,
  neck bhara — identity phir bhi reference se door (lamba
  face/neck, diamond baqi).**
- **Char1 slab/wing/sleeve/panel:** wing xmax 217, sleeve
  xmax 257, fringe slab, collar neck gap. FJ: wing neeche
  8/andar 7 (217→214mm), sleeve end andar 6 (257→251mm),
  fringe sink/wave/corner taper, dome flatten, chest centre
  sink, collar upar + neck pull. **Skin patch nahi — slab
  block, chest panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fj-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max14mm,
  clear_min0.221 (grip wrap barqarar, clipping nazar nahi).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max16mm,
  clear_min0.223.
- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.601, char7 1.606, char8 1.602, char9 1.598;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fj-qa.log`.
- Winding/normal verify har rebuild prim: FJ 126 VERIFY
  lines; POS/NRM/IDX shared accessor check sab touched
  chars par (87 SHARED lines, sab x1, logs/fj-surgery.log).
  Surgery LOD guards par 2 dafa ruki, skip-if-done guards
  laga kar resume hua — koi file dobara deform nahi hui.
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v97fj-*` (104 + 7 composites),
  wide composites 6400×928:
  `v97fj-char78-before-final.png`,
  `v97fj-char5-before-final.png`,
  `v97fj-char1-before-final.png`,
  `v97fj-height-char9-before-final.png`,
  `v97fj-lobby-before-final.png`,
  `v97fj-rewear-before-final.png`,
  `v97fj-rewear78-before-final.png`.
  Logs `logs/fj-*.log`.

## Files touched (FJ scope)

- `tools/free_chars/fj_measure.py`, `fj_measure_final.py`,
  `fj_glb_surgery.py`, `fj_composites.py`, `fj_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v97fj.gd`,
  `project/scenes/dev_v97fj.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Socket span 21mm, brow wazeh,
   iris bara/clear hai; eye bury nahi hua, magar oval
   khatam nahi.
2. Char5 identity reference se door (lamba face/neck, trap
   diamond 226mm baqi); neck bhara, fringe halka baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
