# CHAR GATE EY — Char7 socket/brow, Char8 cap arc, Char5 face, Char1 slab/chest

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Heavy runs sequential, har run se pehle process/RAM check
(avail 0.76–1.8GB), OOM nahi hua. Har iteration fresh `--import`
ke baad shots. EY3 socket push ne Char7 aankh band kar di thi —
EY4 ne inverse + eye aagay karke khola, final EY4 state hai.

## Root-cause naapa (logs/ey-measure*.log)

- **Char7 slit-crescent:** head socket hollow ring (head z0.122
  vs eye0.138), LoLid 28.9mm chaura z0.144 proud crescent,
  UpLid grey band z0.150, aur face texture mein pale eye blobs
  painted (UV u0.42–0.58 v0.41–0.47, blob mean 0.772/0.568/
  0.446 vs skin base 0.60/0.41/0.30). Socket ring fill (iris
  core excluded), lids tang/sink, eye/iris halka bara/aagay,
  blob blend ×2 (mean →0.644/0.450/0.337). **Crescent halka
  kam, iris saaf khula — socket hollow + brow dash baqi, sab
  se kamzor (honest gap).**
- **Char7 brow arc:** inner cy1.840 outer1.850 slope 10mm
  slash + runtime thick×1.55. Inner uthaya, outer neeche,
  mota/tang, phir EY2 aagay/uthaya. **Arc slash kam, brow ab
  chhota dash hai — gap.**
- **Char8 cap arc:** front z step y1.905 z0.066 → y1.915
  z0.057 (9mm ridge), texture edge seam u=1 front par cross
  (x−0.048..−0.038, edge col lum0.204 vs centre0.366).
  Ridge smooth ×3, slit band seam simt, texture edges
  seamless (edge lum →0.340). **Navy band halka grey barqarar,
  black arc slit halka baqi — gap.**
- **Char5 identity/face:** nose z0.132 forehead0.087 se 45mm
  aagay, jaw halfw y1.72 0.059 tang, eye white 24mm ring.
  Nose sink ×2, jaw/cheek widen ×2, eye white tang, brow
  mota/neeche. **Jaw bhara, nose kam — identity phir bhi
  reference se door (lamba face/neck asal masla, gap).**
- **Char1 slab/chest/sleeve/neck:** scalp/hair front
  z0.127–0.129 head0.108 se ~20mm proud straight fringe; tee
  front z0.103 body torso z0.02–0.05 se 55mm+ proud panel;
  sleeve tube x0.320/117mm; collar front top y1.778.
  Fringe peeche/uthao, tee front sink ×0.80, collar upar,
  sleeve andar/patla/neeche. After mein skin patch wapas aaya
  — EY2 centre band aagay + hair alpha-scissor 0.20→0.14 se
  patch khatam. **Slab/panel halke kam, patch nahi — slab
  fringe block, chest panel, sleeve tube, neck gap baqi.**
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/ey-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** before R6/L4mm clear0.218 → final
  R6/L3mm, sway lpalm_max21mm, clear_min0.189 (is run mein
  clear kam — haath/grip wrap barqarar, clipping nahi;
  concurrent guns/pose variance mumkin, char surgery ne haath
  nahi chhua).
- **Lobby grip Char5:** before R6/L5mm clear0.223 → final
  R6/L4mm, sway lpalm_max9mm, clear_min0.228.
- **Height parity final:** char1 1.632, char5 1.601, char7
  1.604, char8 1.601, char9 1.597; soles ~0 (char1 −0.002).
  Scale nahi chhua. (Run-to-run idle AABB ±4mm hilta hai.)
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+after+final (15) verify; material naam/count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/ey-qa-final.log`.
- Winding/normal verify har rebuild prim: EY 135 + EY2 54 +
  EY3 9 + EY4 42 = 240 VERIFY lines (head/eye/brow/lash/wet/
  cap/scalp/hair/cards/tee sab shamil); POS/NRM accessor
  shared nahi (x1 sab), kuch IDX x2 lekin deform indices
  nahi likhta.
- Godot import (before/after/final×3) + chars + lobby1/5 har
  dafa exit 0, script error 0.
- Evidence: shots `screenshots/v91ey-*` (156), wide
  composites 6400:
  `v91ey-char78-before-final.png`,
  `v91ey-char5-before-final.png`,
  `v91ey-char1-before-final.png`,
  `v91ey-height-char9-before-final.png`,
  `v91ey-lobby-before-final.png`,
  `v91ey-rewear-before-final.png`.
  Logs `logs/ey-*.log`, `ey2/ey3/ey4-surgery.log`.

## Files touched (EY scope)

- `tools/free_chars/ey_measure.py`, `ey_measure2.py`,
  `ey_glb_surgery.py`, `ey2_glb_surgery.py`,
  `ey3_glb_surgery.py`, `ey4_glb_surgery.py`,
  `ey_textures.py`, `ey_composites.py`, `ey_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/vit_face7.png` (blob blend),
  `dt_cap8.png` (seamless edges)
- `project/scripts/character_look.gd` (Char1 hair
  alpha-scissor 0.20→0.14 — baqi diff concurrent rounds ka)
- Harness `project/scripts/dev_v91ey.gd`,
  `project/scenes/dev_v91ey.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket crescent + brow dash baqi — socket/head
   shape asal masla hai, sab se kamzor. Iris khula hai.
2. Char5 identity reference se door (lamba face/neck);
   jaw/nose halke behtar, fringe spikes halke baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin patch/oval nahi hai.
4. Char8 cap arc slit halka baqi; navy band halka grey hai.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby Char1 clear_min is run 0.189 (before 0.218) —
   grip wrap theek, wajah concurrent guns/pose variance
   mumkin, confirm nahi.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
