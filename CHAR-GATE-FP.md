# CHAR GATE FP — Char7 brow-over-eye root, Char8 brim arc root, Char5 pupil/patch, Char1 hairline

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FN guns ke saath sequential rakhne
ki koshish: FN blender (buzzsaw/ridge/kite/crossbow) ke
dauraan intezar kiya, aik chars run FN kite ke saath overlap
hua (avail ~2GB, OOM nahi). Fresh `--import` har GLB rebuild
ke baad shots se pehle. Before shots FO final state hain
(v101fo-final → v102fp-before copy, 52).

## Root-cause naapa (logs/fp-measure*.log, FO final state)

- **Char7 hollow/black lid oval (sab se kamzor tha):** teen
  parat root. (1) Iris 17×18mm + Pupil 9×9 dark texture ne
  EyeWhite 26×22 ka sirf 4.5/2mm rim chhoda — white nazar
  hi nahi aata tha. FP iris/cornea 0.70x (~12×13), pupil
  0.62x (~5.6), white wider/flatter, lids almond, ring −4.
  (2) Socket pit 25mm gehra (centre zmed0.128, ring0.153)
  — FP2 pit wall eye plane 0.147 ki taraf graded fill.
  (3) **Asal black diamond BROW tha:** runtime brow deform
  `y=1.855+(y−1.855)*1.55−0.011`, GLB brow rounds ki
  thickening se 24mm tall → runtime band y1.822–859, aankh
  (1.829–849) poori dhaki, dark mat = kaala diamond, safed
  dash = brow top edge. FP3 brow patla y*0.45 + up6 →
  runtime band ~1.847–863. **Final: aankhen nazar aati hain
  (iris/pupil gol, white rim halka grey), brow kaala wedge
  aankh ke oopar hai — magar brow ab bhi bhari wedge hai,
  oopar safed dash baqi, socket shelf/cheek hollow simt
  baqi. Behtari wazeh, gate nahi.**
- **Char8 arc slit — ROOT MILA:** Char8Brim band y1.931–947
  zmax0.075 cap front surface (us y par z0.061–072) ko kaat
  kar **72 verts proud** tha — intersection arc wahi tha.
  FO mein texture/groove/boundary/weights rule-out thay,
  brim check hi nahi hua tha. FP brim proud hissa cap
  surface ke peeche sink (target capz(y)−4mm, measured
  profile). Tint nahi chhua. **Final shot mein arc slit
  khatam hai.** Navy muted barqarar.
- **Char5 brow slash/patch/identity:** (1) Brow arch peak
  y1.816 ends1.799, thick 1–5mm/bin, front nz0.164, z0.101
  forehead plane ke barabar = buried. FP centreline flatten
  + thicken2.4x + z-flatten, FP2/3 forward+15/up8/patla.
  (2) **Forehead dots floating pupils thay:** Char5PupilL/R
  compress rounds mein kabhi shamil nahi hue — pupil
  y1.801–808, eye y1.761–778. FP3 pupil eye centre
  (y1.770, z0.087) par — dots khatam, pupil aankh mein hai.
  (3) Patch hole crown TOP par tha (front nahi): FP2
  hair/scalp top centre up+forward cover — **star patch
  khatam.** (4) Neck column ~180mm: head compress +25 aur
  (FP+FP2), shirt/straps up25, necklace up23, jaw taper.
  **Brow ab bhi taqreeban nazar nahi aata (patli lakeer),
  lamba face/neck identity gap baqi — reference se door.**
- **Char1 patch/slab/panel/sleeve/neck:** hairline
  asymmetric (right-centre ymin1.981–86 vs left1.940–56,
  scalp centre2.008). FP right/centre down bell ne M-spike
  banaya, patch bara hua — FP2 hairline dy undo, dome taper
  barqarar. Tee chest z0.099 body0.079 se 20mm proud panel:
  centre sink8; sleeve end in8/down6; collar node up8/widen;
  cards upper taper + fringe back4. **Forehead skin patch,
  slab fringe, chest panel, sleeve tube, neck gap sab baqi
  (halki behtari, hal nahi).**
- **Hair dome Char1/5/7:** upper taper + top down aur
  (k0.93–0.95); dome/helmet simt teeno par baqi.
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fp-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max11mm,
  clear_min0.218 (FO 0.221 — pose variance; wrap barqarar).
- **Lobby grip Char5:** final R6/L2mm, sway lpalm_max13mm,
  clear_min0.224 (FO 0.212 — variance, grip geometry nahi
  chhui).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.604, char7 1.604, char8 1.603, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fp-qa.log`.
- Winding/normal verify har rebuild prim: FP 147 + FP2 90 +
  FP3 18 = 255 VERIFY lines; POS/NRM/IDX shared accessor
  check sab touched chars par (logs/fp*-surgery.log).
- Godot import (×3 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v102fp-*` (111, jin mein 7
  composites), wide composites 6400×928:
  `v102fp-char78-before-final.png`,
  `v102fp-char5-before-final.png`,
  `v102fp-char1-before-final.png`,
  `v102fp-height-char9-before-final.png`,
  `v102fp-lobby-before-final.png`,
  `v102fp-rewear-before-final.png`,
  `v102fp-rewear78-before-final.png`.
  Logs `logs/fp-*.log`, `logs/fp2-*.log`, `logs/fp3-*.log`.

## Files touched (FP scope)

- `tools/free_chars/fp_measure.py`, `fp_measure2.py`,
  `fp_glb_surgery.py`, `fp2_glb_surgery.py`,
  `fp3_glb_surgery.py`, `fp_composites.py`, `fp_qa.py`,
  `fp_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v102fp.gd`,
  `project/scenes/dev_v102fp.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent FN round ke hain). Screenshots/
  reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 aankhen ab nazar aati hain magar brow bhari kaala
   wedge + oopar safed dash + socket shelf baqi; eye white
   halka grey, chhota. Sab se zyada behtari, phir bhi door.
2. Char8 arc slit khatam (brim root confirm); navy muted
   cap + lamba face baqi.
3. Char5 identity reference se door (lamba face/neck);
   brow taqreeban ghayab; patch hole khatam, dots khatam.
4. Char1 scalp slab fringe, forehead patch, chest panel,
   sleeve/arm tube + neck gap baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
