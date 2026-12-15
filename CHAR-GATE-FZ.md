# CHAR GATE FZ — Char7 last sliver/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched, v5.11.0/
code61 + Content v15 barqarar). Updater/lobby stamp/cloud nahi
chhuay. Heavy runs FU guns ke saath sequential rakhe: process/
RAM check har heavy batch se pehle (koi asal Blender/Godot heavy
run active nahi mila). Fresh `--import` har GLB rebuild ke baad
shots se pehle (×2 pass). Before shots FY final state hain
(v108fy-final → v109fz-before copy, 52). Koi blind tint nahi —
sirf measured geometry.

## Root-cause naapa (logs/fz-measure*.log, FY final state)

- **Char7 last sliver/cheek crescent/slab-spike (sab se kamzor):**
  1 head-cell y1.89 x+0.05 — asal wajah ye nikli ke us cell mein
  front hair vertex hi nahi tha (hair verts sirf back z−0.080;
  qareebi cards z0.145 magar x-bin khali), is liye sirf proud se
  coverage nahi banti thi. Fringe ymin1.856 brow/eye-top ke paas
  — fringe neeche NAHI kiya (eye dhak deta). Cheekfront zmax
  0.145–146 vs cornea0.154 = crescent, spike hair xmax0.113
  (n>0.105: 1123), cards0.111 (515), slab-front zmax0.141.
  FZ: gap-zone proud kul9 + forehead sink kul4, pass2 mein
  qareebi hair/cards/scalp verts x→0.055 taraf kheenche,
  cheek narrow kul3.5% + sink kul3.5, shelf sink1.5, spike
  pull-in kul8% + horn lower, temple narrow1.5%, slab sink
  kul3.5 + sine break, dome sides lower2+expand. Eye/brow/
  upLid nahi chhuay. **Final: head-cells y≥1.86 = 0 (aakhri
  sliver cell khatam), aankhen saaf dobara nahi dhaki, spike
  hair xmax0.113→0.111 (n>105 1123→865), cards0.111→0.108
  (515→23), cheek xmax~0.087→~0.085 — magar hairline skin
  patches, cheek/socket crescent aur slab/spike kinare shot
  mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  FZ mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat face + lamba neck identity:** face xmax
  0.073 y1.74, jaw0.068, neck xmax0.073 y1.58 magar upper-neck
  taper0.058 y1.64, chin~1.68, shirt top1.642, gap38mm.
  FZ: cheek/jaw narrow kul5.5%, mouth x×0.98, centre-front
  proud kul4/sides sink2.5 (curvature), neck widen kul5% +
  upper-neck widen6% graded, shirt up kul8 (top1.642→1.650),
  straps/necklace up, hair centre proud, dome sides lower+
  expand. Brow band y/z nahi chhua, koi tint nahi.
  **Final: face xmax y1.74 0.073→0.069, neck xmax y1.58
  0.073→0.078, chin-shirt gap 38→30mm, brow band barqarar —
  magar wide/flat face + lamba neck identity reference se door.**
- **Char1 slab band/panel/sleeve tube:** head-cells y≥1.97
  kul20 (holes), slab-front zmax0.138 ymin1.947, panel front
  zp90 0.026–0.033/zmax0.045 (step vs zp50 0.015; max verts
  |x|0.085–0.114 chest curvature par), sleeve xmax0.132,
  dome hair ymax2.081 vs head2.050. FZ: front hair proud kul6,
  forehead sink2, slab sink kul4 + sine break kul7, panel
  x0.11 tak z→0.014, sleeve end in kul8/shrink/up, dome top
  lower kul5 centre + sides lower2+expand. **Final: panel
  zp90 0.019–0.024, sleeve xmax0.132→0.126, top glint nahi —
  magar slab band, chest panel rectangle aur sleeve/arm tube
  shot mein baqi; slab zmax proud ki wajah se 0.142 (tradeoff).**
- **Hair dome Char1/5/7:** teeno par sides lower + x-expand,
  Char1 top centre lower — dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — FZ ne nahi chhuay
  (logs/fz-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max18mm,
  clear_min0.199 (FY 0.192 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L2mm, sway lpalm_max13mm,
  clear_min0.225 (FY 0.221 — variance).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.604, char7 1.605, char8 1.605, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fz-qa.log`.
- Winding/normal verify har rebuild prim: FZ 81 + FZ2 63
  = 144 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/fz*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v109fz-*` (160, jin mein 7
  final composites + 3 after1 faces), wide composites
  6400×928: `v109fz-char78-before-final.png`,
  `v109fz-char5-before-final.png`,
  `v109fz-char1-before-final.png`,
  `v109fz-height-char9-before-final.png`,
  `v109fz-lobby-before-final.png`,
  `v109fz-rewear-before-final.png`,
  `v109fz-rewear78-before-final.png`.
  Logs `logs/fz-*.log`, `logs/fz2-*.log`.

## Files touched (FZ scope)

- `tools/free_chars/fz_measure.py`, `fz_measure2.py`,
  `fz_measure3.py`, `fz_glb_surgery.py`, `fz2_glb_surgery.py`,
  `fz_composites.py`, `fz_qa.py`, `fz_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v109fz.gd`,
  `project/scenes/dev_v109fz.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns/char8/char9 files concurrent/pichhle
  rounds ke hain). Screenshots/reference/audits staged nahi,
  kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 aakhri head-cell khatam, aankhen saaf — magar
   hairline skin patches, socket/cheek crescent aur hair
   slab/spike kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 30mm, brow band barqarar —
   magar wide/flat face + lamba neck identity reference se door.
4. Char1 slab band, chest panel aur sleeve/arm tube baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
