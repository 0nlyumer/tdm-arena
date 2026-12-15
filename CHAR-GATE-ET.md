# CHAR GATE ET — Char7 slit/pupil/brow, Char8 ring/slit, Char5 spikes, Char1 patch/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Guns round concurrent Blender chala — heavy runs sequential,
har run se pehle process/RAM check (avail 1.0–1.6GB), OOM nahi
hua. Har iteration fresh `--import` ke baad shots. Final
evidence ET2 (final) chars + lobby hai; ET (after) intermediate
bhi rakha.

## Root-cause naapa (logs/et-measure.log)

- **Char7 slit-crescent/pupil dot:** eyeball zmax **0.148** vs
  head eye-band z **0.124–0.129** — aankh ~20mm proud googly,
  crescent socket shadow tha. Pupil 3.1×4.3mm, iris 12.7mm
  halka grey. Brow GLB z0.094–0.139, runtime front z~0.156
  floating arc. **Lash winding LOD0 ulta** (UpLash −0.86,
  LoLash −0.29 stored normals; R winding theek, normals ultay).
- **Char8 ring/sleepy slit:** UpLid y1.824–1.835 + LoLid
  y1.825–1.836 — dono lids eye centre cover karte thay.
  Lid material 0.95/0.98 pale ring. Lash LOD0 −0.84/−0.41.
- **Char5 spikes:** Cards nahi — **Char5Hair shell geometry**
  spike zone (x±0.02) mein y1.784 tak verts, do lambay strand
  shell se aankh/naak tak. Brow z0.077 forehead z0.087 ke
  peechay buried tha.
- **Char1 bald patch:** scalp centre sparse (patch zone hair
  shell sirf 9 verts), scalp centre z0.053–0.063 vs head
  z0.109 — alpha holes se skin. Sleeve root radius 0.088 arm
  se dugna, collar hole rx0.060 low. Char4BrowR stored
  normals −0.23 (winding theek +0.177).
- **Wet winding (nayi pakar):** Char7/8 Wet deform smooth
  normals −0.63/−0.79 — winding ulta, stored authored thay.
  Har rebuild prim winding/normal verify: ET 153 + Char1 12 +
  ET2 52 + ET2-rest 11 VERIFY lines. Flips: Char7/8 lash L,
  Char7/8 Wet L/R. **Final measure: flipped-eye-prims sab
  chars (1/5/7/8/9) × LOD0/1/2 = []** (logs/et-measure-final.log).

## Sab se visible pehle

1. **Char8:** lids ±4.5mm kholay, iris/pupil bara, white
   tang, lid rang skin-jaisa, brow arch 6→1.5mm, thick
   0.80→0.62. **Aankhen khuli, iris nazar, sleepy slit +
   ring wazeh kam, brow flat — halka ring + cap arc baqi.**
2. **Char5:** shell spike strands fringe 1.932 tak (ET cards
   mask miss, ET2 shell asal), cards alpha 0.70→0.76, brow
   +12mm proud. **Daayein lamba spike khatam, baayein strand
   + fringe spikes baqi, identity door (gap).**
3. **Char7:** eye stack net −7mm sink (ET −14 zyada tha,
   ET2 +7 wapas), white tang, iris bara/gehra, pupil
   3.2mm, brow mota (bfac 1.30) + drop −7mm + proud kam,
   widow-peak uthaya. **Googly safedi kam — slit-crescent,
   pupil dot, brow arc baqi (sab se kamzor, honest gap).**
4. **Char1:** scalp centre proud/down/spread, slab wapas
   (z0.156→0.131), shell patch spread, hair alpha
   0.30→0.16; tee v25 sleeve radius 0.088→0.066, org andar,
   collar upar/tang, torso rz/pec zyada. **Patch chhota,
   sleeve patli — bald patch, chest panel, sleeve tube,
   neck gap baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** before R6/L3mm clear0.222 → final
  R6/L3mm, sway lpalm_max17mm, clear_min0.185 (sway run-to-run
  + concurrent guns tabdeeli; palm wrap barqarar, clipping
  nahi barha).
- **Lobby grip Char5:** before R6/L4mm clear0.228 → final
  R6/L4mm, sway lpalm_max8mm, clear_min0.229.
- **Height parity final:** char1 1.632, char5 1.604,
  char7 1.603, char8 1.603, char9 1.596; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+after+final (15) verify; material naam barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/et-qa-final.log`.
- Godot import (before/after/final) + chars + lobby1/5
  har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v90et-*` (150), wide
  composites 6400:
  `v90et-char78-before-after.png`,
  `v90et-char5-before-after.png`,
  `v90et-char1-before-after.png`,
  `v90et-height-char9-before-after.png`.
  Logs `logs/et-*.log`, `et2-surgery*.log`.

## Files touched (ET scope)

- `tools/free_chars/et_measure.py`, `et_glb_surgery.py`,
  `et2_glb_surgery.py`, `et_composites.py`, `et_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 brow/iris/white,
  Char8 arch/thick/drop/lid rang, Char5 cards alpha,
  Char1 hair alpha)
- Harness `project/scripts/dev_v90et.gd`,
  `project/scenes/dev_v90et.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 slit-crescent, pupil dot, brow arc baqi — socket/
   head shape asal masla hai, sab se kamzor.
2. Char5 baayein strand + fringe spikes baqi, identity
   reference se door.
3. Char1 bald patch, chest panel alag, sleeve tube +
   neck gap baqi.
4. Char8 halka ring + cap arc baqi; sleepy slit kam hua.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
