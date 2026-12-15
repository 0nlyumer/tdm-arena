# CHAR GATE EZ — Char7 eye/brow, Char8 brim/navy, Char5 jaw/neck, Char1 fringe/tee

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Heavy runs sequential guns ke baad, har run se pehle process/RAM
check (guns godot ke dauran avail 141MB tak gaya, ruke rahe;
apne runs avail 0.94–1.6GB), OOM nahi hua. Har iteration fresh
`--import` ke baad shots. EZ pehli koshish mein Char7 aankh band
ho gayi thi (brow aagay/neeche eye par) aur Char8 cap royal blue
zyada ho gaya tha — EZ2 ne dono theek kiye, final EZ2 state hai.

## Root-cause naapa (logs/ez-measure.log)

- **Char7 socket/brow:** EyeWhite 24×22mm z0.143, head eyeX
  zmax0.133 se 10mm proud almond; UpLid z0.149 sab se proud;
  Brow y1.845–857 z0.084–129 lid/eye ke peeche daba hua, is
  liye sirf dash dikhta tha. EZ: eye stack shrink/sink, lids
  sink, socket ring halka fill (core excluded), brow aagay/
  chora/mota. EZ mein brow eye par aa gaya, aankh band black
  slit — EZ2 brow upar/peeche/patla, eye stack aagay + white
  halka bara. **Final iris saaf khula, crescent halka kam;
  socket hollow + brow black slash/dash baqi, sab se kamzor
  (honest gap).**
- **Char8 cap arc/navy:** black arc asal mein Brim hai
  (y1.921–945, z0.027–092, x±62mm) jo cap front z0.063 se
  alag khara tha, neeche shadow slit. Brim tang/neeche/front
  tilt-down, cap front root fill, phir EZ2 brim peeche/upar.
  Texture mean 0.357/0.361/0.380 grey-blue tha — navy gehra
  kiya, EZ royal blue zyada (0.241/0.272/0.400), EZ2 muted
  navy 0.277/0.308/0.378. **Navy ab wazeh neela/muted hai,
  black arc slit chhota magar baqi — gap.**
- **Char5 identity:** head prim y1.494 tak (lambi neck), jaw
  tang. Jaw/cheek + neck widen, lower face halka uthao, nose
  halka sink, brow chora. **Jaw/neck halka bhara — identity
  phir bhi reference se door (lamba face/neck asal masla).**
- **Char1 slab/panel/sleeve/neck:** tee z0.100 panel, sleeve
  x0.311, fringe seedha slab (scalp z0.123/hair0.121).
  Fringe wave-clump + uthao/peeche, tee chest sink, sleeve
  andar/neeche, collar upar. **Fringe halka toota, skin patch
  nahi — slab block, chest panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/ez-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** before R6/L4mm clear0.219 → final
  R6/L4mm, sway lpalm_max17mm, clear_min0.223 (EY final
  0.189 variance is run mein wapas normal — grip wrap
  barqarar, clipping nahi).
- **Lobby grip Char5:** before R6/L4mm clear0.221 → final
  R6/L2mm, sway lpalm_max8mm, clear_min0.228.
- **Height parity final:** char1 1.632, char5 1.602, char7
  1.604, char8 1.604, char9 1.594 (lineup head_top); soles
  ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material naam/count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/ez-qa-final.log`.
- Winding/normal verify har rebuild prim: EZ 120 + EZ2 63 =
  183 VERIFY lines; POS/NRM/IDX shared accessor x1 sab
  checked prims par.
- Godot import (before/after/final) + chars + lobby1/5 har
  dafa exit 0, script error 0.
- Evidence: shots `screenshots/v91ez-*` (153), wide
  composites 6400:
  `v91ez-char78-before-final.png`,
  `v91ez-char5-before-final.png`,
  `v91ez-char1-before-final.png`,
  `v91ez-height-char9-before-final.png`,
  `v91ez-lobby-before-final.png`,
  `v91ez-rewear-before-final.png`,
  `v91ez-rewear78-before-final.png`.
  Logs `logs/ez-*.log`, `ez2-*.log`.

## Files touched (EZ scope)

- `tools/free_chars/ez_measure.py`, `ez_measure_final.py`,
  `ez_glb_surgery.py`, `ez2_glb_surgery.py`, `ez_textures.py`,
  `ez2_textures.py`, `ez_composites.py`, `ez_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dt_cap8.png` (muted navy)
- Harness `project/scripts/dev_v91ez.gd`,
  `project/scenes/dev_v91ez.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket crescent + brow black slash/dash baqi —
   socket/head shape asal masla hai, sab se kamzor. Iris
   khula hai.
2. Char5 identity reference se door (lamba face/neck);
   jaw/neck halke behtar, fringe spikes halke baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap black arc slit chhota magar baqi; navy ab
   muted neela hai, grey nahi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
