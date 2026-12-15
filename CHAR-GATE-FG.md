# CHAR GATE FG — Char7 brow/lid plane, Char8 arc slit, Char5 trap diamond, Char1 wing/fringe

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump (version.json ab bhi
5.11.0/code61/content15, git status mein untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud files
nahi chhuay. Heavy runs guns ke saath sequential: clear slot
ka wait, har run se pehle process/RAM check (avail ~0.65–1.7GB),
OOM nahi hua; aik chars run guns Godot ke saath overlap hua
(dono exit 0, koi crash nahi). Fresh `--import` ke baad shots.
AM/AQ dobara nahi chalaye. Before shots FF final state hain
(GLB unchanged thay, v93ff-final → v94fg-before copy).

## Root-cause naapa (logs/fg-measure.log)

- **Char7 socket oval (sab se kamzor):** Brow sirf 4mm uncha,
  33mm chaura, zmax 0.127 jabke iris z 0.152 — eye plane se
  25mm peeche, is liye tiny dash; brow–uplid gap 11mm. Lids
  2–3mm strips z 0.129–0.133 peeche = shelf/hollow. FG: head
  fill NAHI (FF overshoot bury wala sabak), eye/iris nahi
  chhua; brow y×2.2 (4→9mm), chaura 37mm, neeche 6mm, aagay
  8mm (zmax 0.135, gap 11→3mm); lids/lash chaure + aagay
  5–6mm. **Brow mota/wazeh, iris bara/clear barqarar — socket
  hollow oval phir bhi baqi, sab se kamzor (honest gap).**
- **Char8 cap arc:** Brim zmax 0.069, cap front 0.083, arc
  slit baqi. FG: brim upar 1.5mm, peeche 1.5mm, tang ×0.995;
  cap low band +3mm. **Arc slit aur patla/chhota, navy muted
  neela barqarar — slit phir bhi baqi, gap.**
- **Char5 identity/trap:** Trap diamond xmax 0.149 @y1.59
  (width 298mm) vs neck width 121mm @y1.68, chin y1.731,
  shirt y1.527. FG: diamond point andar 12mm + upar 4mm
  (width 298→274mm @y1.59, 267→243 @y1.56), neck +5%
  (121→127mm), head/neck compress 4mm aur (eye/brow/hair/
  scalp/cards saath), jaw +2%, hair front neeche 5mm, brow
  bara. **Trap naram, neck bhara — identity phir bhi reference
  se door (lamba face/neck, diamond baqi).**
- **Char1 slab/wing/sleeve/panel:** Tee xmax 0.270, wing zone
  ymax 1.786, fringe slab, collar neck gap. FG: wing neeche
  10mm/andar 8mm, sleeve end andar 5mm (xmax 270→265mm),
  fringe wave + sink 3mm + corner taper, chest pec/centre,
  collar sides +4mm + neck pull. **Skin patch nahi — slab
  block, chest panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fg-measure-final.log).
- Surgery pehla run Char7/8 sab LOD + Char5 LOD0/1 kar ke
  Char5 LOD2 guard par ruka (LOD2 xmax 137mm < 145 guard);
  guard theek kar ke sirf baqi (Char5 LOD2 + Char1 sab LOD)
  resume script se — hoay huay dobara nahi chalaye.

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max14mm,
  clear_min0.195 (FF 0.225 se kam — pose/sway variance,
  grip wrap barqarar, clipping nazar nahi).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max8mm,
  clear_min0.227.
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.605, char7 1.604, char8 1.606, char9 1.599;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour); material
  count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fg-qa.log`.
- Winding/normal verify har rebuild prim: FG 76 + resume 29
  VERIFY lines; POS/NRM shared accessor check sab touched
  chars par (SHARED lines logs/fg-surgery.log +
  fg-resume-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v94fg-*` (104 + 7 composites),
  wide composites 6400×928:
  `v94fg-char78-before-final.png`,
  `v94fg-char5-before-final.png`,
  `v94fg-char1-before-final.png`,
  `v94fg-height-char9-before-final.png`,
  `v94fg-lobby-before-final.png`,
  `v94fg-rewear-before-final.png`,
  `v94fg-rewear78-before-final.png`.
  Logs `logs/fg-*.log`.

## Files touched (FG scope)

- `tools/free_chars/fg_measure.py`, `fg_measure_final.py`,
  `fg_glb_surgery.py`, `fg_resume_surgery.py`,
  `fg_composites.py`, `fg_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v94fg.gd`,
  `project/scenes/dev_v94fg.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval baqi — socket/head shape asal
   masla hai, sab se kamzor. Brow mota (9mm), iris bara/clear
   hai; eye bury nahi hua, magar oval khatam nahi.
2. Char5 identity reference se door (lamba face/neck, trap
   diamond 274mm baqi); neck bhara, fringe halka baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit patla magar baqi; navy muted
   neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
