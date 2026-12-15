# CHAR GATE FK — Char7 iris disc, Char8 ridge, Char5 trap/cheek, Char1 fringe/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential: guns
Blender/Godot chalte hue process/RAM check par intizaar kiya,
import/chars/lobby avail ~1.4–1.9GB par chale, OOM nahi hua.
Fresh `--import` ke baad shots. AM/AQ dobara nahi chalaye.
Before shots FJ final state hain (GLB FJ surgery ke baad
unchanged thay, v97fj-final → v98fk-before copy).

## Root-cause naapa (logs/fk-measure.log)

- **Char7 hollow oval (sab se kamzor):** socket span 21mm,
  brow-uplid gap 2mm, iris 22mm disc z0.151 pupil z0.152
  poori aankh par haavi, brow 43×13mm z0.144. FK: iris/cornea
  scale 0.80 (22→17/18mm, z NAHI chhua — bury nahi, iris
  clear barqarar), pupil 0.78 (7→6mm), eyewhite 0.94/0.92,
  uplid neeche1/aagay1, lolid upar1/aagay1, brow 45×15mm
  neeche1/aagay1.5 (z0.145 < iris z0.151), head outer
  socket-ring +2mm, cheek −1.5mm, temple andar, dome halka.
  **Socket span 21→20mm, brow-uplid gap 2→1mm, iris disc
  chhota/clear — hollow oval phir bhi baqi, sab se kamzor
  (honest gap).**
- **Char8 cap arc slit:** ridge z0.081 @y1.92, brim z0.070,
  dz −10mm. FK: ridge −3mm (z0.078), low band +2mm, brim
  aagay2/upar1 (z0.072, dz −6mm). **Arc slit aur patla,
  navy muted barqarar — slit phir bhi baqi.**
- **Char5 identity/trap:** trap diamond 226mm @y1.59 vs neck
  140mm @y1.68, cheek 219mm @y1.77, brow 47×15mm. FK: point
  andar8/upar3 (226→211mm), neck +5% (140→147mm), cheek
  taper 4mm (219→211mm), compress 3mm aur, brow 54×19mm
  neeche2/aagay2, hairline front neeche5, dome. **Trap/cheek
  naram, brow wazeh — identity phir bhi reference se door
  (lamba face/neck, diamond baqi).**
- **Char1 slab/wing/sleeve/panel:** sleeve xmax251, wing
  xmax214, fringe slab band, collar neck gap. FK: wing
  neeche6/andar5 (214→209mm), sleeve end andar8 taper
  (251→243mm), fringe wave/sink/corner up, dome flatten,
  chest centre sink, collar upar + neck pull. **Slab block,
  chest panel, sleeve tube, neck gap baqi; forehead par
  chhota skin patch nazar aata hai.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fk-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max23mm,
  clear_min0.224 (grip wrap barqarar, clipping nazar nahi).
- **Lobby grip Char5:** final R6/L5mm, sway lpalm_max8mm,
  clear_min0.216.
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.605, char7 1.604, char8 1.602, char9 1.593;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fk-qa.log`.
- Winding/normal verify har rebuild prim: FK 150 VERIFY
  lines; POS/NRM/IDX shared accessor check sab touched
  chars par (99 SHARED lines, sab x1, logs/fk-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v98fk-*` (104 + 7 composites),
  wide composites 6400×928:
  `v98fk-char78-before-final.png`,
  `v98fk-char5-before-final.png`,
  `v98fk-char1-before-final.png`,
  `v98fk-height-char9-before-final.png`,
  `v98fk-lobby-before-final.png`,
  `v98fk-rewear-before-final.png`,
  `v98fk-rewear78-before-final.png`.
  Logs `logs/fk-*.log`.

## Files touched (FK scope)

- `tools/free_chars/fk_measure.py`, `fk_measure_final.py`,
  `fk_glb_surgery.py`, `fk_composites.py`, `fk_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v98fk.gd`,
  `project/scenes/dev_v98fk.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Socket span 20mm, brow-uplid
   gap 1mm, iris 17mm clear hai; eye bury nahi hua, magar
   oval khatam nahi.
2. Char5 identity reference se door (lamba face/neck, trap
   diamond 211mm baqi); neck bhara, fringe halka baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; forehead skin patch nazar aata hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
