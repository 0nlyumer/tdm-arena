# CHAR GATE EX — Char7 ring/slit/brow, Char8 cap arc, Char5 strand, Char1 oval/slab

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Heavy runs sequential, har run se pehle process/RAM check
(avail 0.9–1.4GB), OOM nahi hua. Har iteration fresh `--import`
ke baad shots. Final evidence EX final chars + lobby hai;
after intermediate bhi rakhay. EX surgery Char5 LOD2 guard par
ruki thi (strand verts decimated) — EX2 ne baqi kaam + Wet flip
kiya, phir EX3 iteration.

## Root-cause naapa (logs/ex-measure*.log)

- **Char7 orange target-ring:** iris 13.1mm = eye-white 16.9mm ka
  77%, iris z0.141 lids se aagay (LoLid zmax0.136 peeche — crescent
  cover hi nahi karta tha), texture orange-ish 9% (baqi chars
  0–1%). White tang 22.3mm, iris 12.7mm + sink, lids/lash/wet
  aagay, texture desat dark brown (orange 9%→0%, mean
  0.278/0.178/0.096 → 0.172/0.124/0.090), tint neutral-warm.
  **Orange ring khatam, brown iris — lekin slit-crescent socket
  aur brow arc baqi (sab se kamzor, honest gap).**
- **Char7 Wet winding (nayi pakar):** deform smooth normals ne
  LOD0 Wet front_nz −0.726 dikhaya (stored +0.624, winding ulti;
  LOD1/2 theek). EX2 flip −0.726→+0.726. **Final:
  flipped-eye-prims sab chars (1/5/7/8/9) × LOD0/1/2 = []**
  (logs/ex-measure-final.log).
- **Char7 brow arc:** peak x±0.035 y1.867, inner y1.85 — do
  flatten/mota iterations, cy 1.860→1.848. **Arc slash halka
  baqi.**
- **Char8 cap arc:** texture bottom band dark (row9 0.223 vs
  row8 0.314) front-low cap v0.77–1.0 par map + ridge z-bump
  y1.93. Bottom band mirror-fill + v>0.5 row-mean equalize +
  ridge smooth ×2. **Navy band halka grey — arc seam/shadow
  halka baqi.**
- **Char5 left long strand:** Hair/Cards front verts ymin1.70
  (x−0.03..0.045, z>0) EU mask ke y>1.74 lower bound se kabhi
  move hi nahi hue thay. Lower bound hata kar front strand
  (|x|<0.058, side locks bache) fringe tak lift. **Strand
  forehead/eye se khatam — identity phir bhi reference se door
  (face shape asal masla, gap).**
- **Char1 skin oval/scalp slab:** head crown ellip-r1.044 >
  scalp1.027 (poke-through), scalp front z0.145 head0.110 se
  35mm proud. Crown radial expand ×2, front band peeche, hair
  shell front peeche/uthao, hair alpha-scissor 0.10→0.20, tee
  collar front upar ×2, sleeve end lamba/patla ×2. **Oval
  taqreeban khatam (halki sliver) — scalp slab fringe block,
  chest panel, sleeve tube, neck gap baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** before R6/L4mm clear0.224 → final
  R6/L3mm, sway lpalm_max20mm, clear_min0.223 (palm wrap
  barqarar, clipping nahi barha).
- **Lobby grip Char5:** before R6/L4mm clear0.220 → final
  R6/L3mm, sway lpalm_max8mm, clear_min0.229.
- **Height parity final:** char1 1.632, char5 1.600, char7
  1.609, char8 1.602, char9 1.597; soles ~0 (char1 −0.002).
  Scale nahi chhua. (Run-to-run idle AABB ±4mm hilta hai.)
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+after+final (15) verify; material naam/count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/ex-qa-final.log`.
- Winding/normal verify har rebuild prim: EX 69 + EX2 11 +
  EX3 66 VERIFY lines (eye/brow/lash/wet/cap/scalp/hair/tee
  sab shamil); POS/NRM accessor shared nahi check kiya, IDX
  shared hai lekin deform indices nahi likhta.
- Godot import (before/after/final) + chars + lobby1/5 har
  dafa exit 0, script error 0.
- Evidence: shots `screenshots/v91ex-*` (158), wide
  composites 6400:
  `v91ex-char78-before-final.png`,
  `v91ex-char5-before-final.png`,
  `v91ex-char1-before-final.png`,
  `v91ex-height-char9-before-final.png`,
  `v91ex-lobby-before-final.png`
  (+ before-after intermediate composites).
  Logs `logs/ex-*.log`, `ex2-surgery.log`, `ex3-*.log`.

## Files touched (EX scope)

- `tools/free_chars/ex_measure.py`, `ex_measure2.py`,
  `ex_glb_surgery.py`, `ex2_glb_surgery.py`,
  `ex3_glb_surgery.py`, `ex_textures.py`, `ex_composites.py`,
  `ex_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/vit_iris7.png` (desat),
  `dt_cap8.png` (band/gradient)
- `project/scripts/character_look.gd` (Char7 iris tint,
  Char1 hair alpha-scissor — baqi diff concurrent rounds ka)
- Harness `project/scripts/dev_v91ex.gd`,
  `project/scenes/dev_v91ex.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 slit-crescent socket + brow arc baqi — socket/head
   shape asal masla hai, sab se kamzor. Orange ring gaya.
2. Char5 identity reference se door (face shape); strand gaya,
   fringe spikes halke baqi.
3. Char1 scalp slab fringe block, chest panel alag, sleeve
   tube + neck gap baqi; skin oval taqreeban khatam.
4. Char8 cap arc seam/shadow halka baqi; navy band halka hua.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
