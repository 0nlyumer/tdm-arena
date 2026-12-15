# CHAR GATE EU — Char7 pupil dot, Char8 ring/cap, Char5 strand, Char1 patch

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Guns round concurrent Blender chala — heavy runs sequential,
har run se pehle process/RAM check (avail 1.1–2.4GB), OOM nahi
hua. Har iteration fresh `--import` ke baad shots. Final
evidence EU final2 chars + lobby hai; after/final intermediate
bhi rakhay. Aik import run mein apni comment-ghalti se parse
error aaya, theek karke fresh import script error 0 verify kiya.

## Root-cause naapa (logs/eu-measure.log)

- **Char7 pupil dot:** pupil prim sirf 3.2mm tha — kaala disc
  asal mein **iris disc 14.2mm z0.146** tha, texture
  `vit_iris7.png` **79% dark** (baqi chars 35–50%) + material
  tint 0.38. Iris texture regen (dark 34%, pupil r0.17, brown
  streaks), tint 0.70, iris/pupil sink+chhota, white tang,
  lids crescent cover. **Kaala dot khatam, brown iris + chhota
  pupil nazar — lekin iris orange target-ring, slit-crescent
  aur brow arc baqi (sab se kamzor, honest gap).**
- **Char7 lash winding (nayi pakar):** deform ne smooth normals
  winding se likhay to LOD0 lash ulti nikli (UpLash −0.85,
  LoLash −0.29); indices accessor **L/R cross-shared** thay
  (UpLashL=LoLashR) — flip aik ka doosray ko ulta karta tha.
  EU3 har lash prim ko apna indices accessor. **Final:
  flipped-eye-prims sab chars (1/5/7/8/9) × LOD0/1/2 = []**
  (logs/eu-measure-final.log).
- **Char8 ring/cap arc:** white 20mm, lid pale 0.95/0.98,
  cap front z step 0.034→0.075 (y1.88→1.90) arc shadow.
  White tang, iris bara, pupil chhota, lid rang skin-jaisa,
  cap fold smooth ×2. **Ring kam, aankhen khuli — cap arc
  halka baqi.**
- **Char5 strand/fringe:** cards front low verts (x−0.045
  ymin1.772, x−0.015 ymin1.702, z −0.016..0.011) har mask se
  bahar; lock tris centroid z−0.03..0.066. Teen wide-mask
  iterations (cards/shell/scalp), alpha 0.76→0.82, pupil
  chhota. **Fringe spikes chhotay — baayein lamba strand
  phir bhi baqi, identity door (gap).**
- **Char1 bald patch:** scalp centre 3–6 verts/bin sparse,
  hair alpha holes se skin oval. Scalp prim **dense cap shell
  rebuild** (528 verts, Head-skinned, winding flip verify),
  radial proud + patch-zone proud, scalp hair texture, hair
  alpha 0.16→0.10; tee v26 collar upar (neck gap), sleeve
  root 0.066→0.058 andar. **Patch chhota — skin oval + scalp
  slab, chest panel, sleeve tube, neck gap baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** before R6/L4mm clear0.197 → final2
  R6/L3mm, sway lpalm_max14mm, clear_min0.217 (palm wrap
  barqarar, clipping nahi barha).
- **Lobby grip Char5:** before R6/L4mm clear0.219 → final2
  R6/L3mm, sway lpalm_max16mm, clear_min0.225.
- **Height parity final2:** char1 1.632, char5 1.601,
  char7 1.605, char8 1.602, char9 1.594; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+after+final+final2 verify; material naam barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/eu-qa-final.log`.
- Winding/normal verify har rebuild prim: EU 141 + EU2/EU3
  lash/scalp + EU4 + EU5 VERIFY lines (eye/brow/lash/wet/
  cap/scalp/tee sab shamil).
- Godot import (before/after/final/final2) + chars + lobby1/5
  har dafa exit 0, script error 0 (final state).
- Evidence: shots `screenshots/v90eu-*` (206), wide
  composites 6400:
  `v90eu-char78-before-after.png`,
  `v90eu-char5-before-after.png`,
  `v90eu-char1-before-after.png`,
  `v90eu-height-char9-before-after.png`.
  Logs `logs/eu-*.log`, `eu2-winding.log`, `eu3-lash.log`,
  `eu4-surgery.log`, `eu5-surgery.log`.

## Files touched (EU scope)

- `tools/free_chars/eu_measure.py`, `eu_glb_surgery.py`,
  `eu2_winding.py`, `eu3_lash.py`, `eu4_glb_surgery.py`,
  `eu5_glb_surgery.py`, `eu_composites.py`, `eu_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/vit_iris7.png` (regen)
- `project/scripts/character_look.gd` (Char7 iris tint/brow,
  Char8 lid rang, Char5 cards alpha, Char1 hair alpha +
  scalp texture)
- Harness `project/scripts/dev_v90eu.gd`,
  `project/scenes/dev_v90eu.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 slit-crescent, brow arc, orange target iris baqi —
   socket/head shape asal masla hai, sab se kamzor.
2. Char5 baayein lamba strand + fringe spikes baqi,
   identity reference se door.
3. Char1 bald patch skin oval + scalp slab, chest panel
   alag, sleeve tube + neck gap baqi.
4. Char8 cap arc halka baqi; ring kam hua.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
