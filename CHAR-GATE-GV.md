# CHAR GATE GV — Char7 fringe mass root-cause, Char5 dome width, Char1 TeePanel/slab/sleeve/top patch, dome, Char8 arc, lobby clear variance

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char7 fringe
mass khatam aur dono aankhen saaf nazar aati hain, Char1 aankhen
khuli, magar hair slab-cap, cheek crescent, Char5 dome-helmet +
wide/flat, Char1 top skin patch + chest flap outline + sleeve/arm
tube baqi hain.** No commit, no release, no version bump
(v5.11.0/code61 + Content v15 barqarar, version.json nahi chhua,
kuch staged nahi — `git diff --cached` khali verify).
Updater/lobby stamp/cloud nahi chhuay. Heavy runs se pehle
process/RAM check: running guns GQ/GW (Blender/Godot/gltf-transform)
ka intezar kai dafa kiya, sab sequential. Before shots fresh
`--import` ke baad, final shots GLB rebuild ke baad fresh
`--import` ke baad. Koi blind tint nahi — sirf measured geometry,
GV+GV2 do pass.

## Root cause naapa (logs/gv-measure.log, GU final state)

- **Char7 (sab se kamzor tha):** fringe ymin gap pehle hi
  12–13mm tha — asal root cause lambay front cards thay:
  Cards zmax0.441 n_z>0.18=481, Hair zmax0.377 n=167,
  Scalp zmax0.390. Camera ke saamne latki mass right eye
  dhakti thi. Temple side xmax y1.86=0.090, cheek prim0
  0.0750, slab spread2mm, hairline 8mm cells7.
  GV: z soft-cap 0.16+excess×0.12, fringe edge sine target
  1.866, side narrow, temple narrow, cheek/shelf/top-front
  sink, dome centre/sides down. GV2: hairline wedge forward.
  **Final: Cards zmax0.441→0.204 n_z>0.25 313→0, Hair
  0.377→0.196, Scalp 0.390→0.198, fringe gap L/R 12–14mm
  (eye/brow/lash/wet nahi chhuay, aankh bury nahi), temple
  xmax y1.86 0.090→0.086, slab spread3mm std0.0009 —
  shot mein fringe mass khatam, dono aankhen saaf; magar
  hairline cells7→11 (fringe lift se forehead expose,
  GV2 wedge se bhi 11), slab-cap kinare + cheek/socket
  crescent baqi.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc
  nahi. GV mein Char8 geometry nahi chhui. Navy muted cap
  + lamba face baqi.
- **Char5 dome-helmet identity:** hair xmax0.094 vs head
  xmax0.054, hair y1.80 xmax0.085 zmax0.179, front ymin
  1.803 (eye ymax1.773, brow1.786), face prim0 0.0541,
  hairline cells21.
  GV+GV2: hair sides narrow, fringe edge target 1.812,
  front proud, dome sides down, jaw narrow, forehead sink,
  centre proud.
  **Final: hair xmax0.094→0.086, y1.80 xmax0.085→0.078,
  front ymin1.803→1.805, face prim0 0.0541→0.0535,
  hairline cells21→20 — magar wide/flat face + lamba neck
  + dome-helmet identity reference se door.**
- **Char1 slab/panel/sleeve/top patch:** asal chest flap
  `TeePanel` node tha z[0.142,0.216] jabke TeeWhite zp90
  0.033 — pehle sirf TeeWhite chhua gaya. Cards p90 z0.222
  n_z>0.18=1535, Scalp zmax0.421, hairline cells89,
  sleeve xmax0.101 n|x|≥0.10=694, slab spread3mm.
  GV+GV2: TeePanel z curved target 0.034−1.2x² phir −4mm
  flush, cards/hair/scalp z soft-cap, fringe edge target
  1.951, top wedge forward, forehead/top sink, sleeve
  narrow, tee panel curve.
  **Final: TeePanel z[0.142,0.216]→[0.019,0.034], Cards
  n_z>0.18 1535→0 zmax0.245→0.166, Scalp zmax0.421→0.187,
  sleeve xmax0.101→0.096 n|x|≥0.10 694→0, hairline
  cells89→74, head ymax2.030→2.029 — shot mein aankhen
  khuli, top patch chhota; magar slab band, chest flap
  outline, sleeve/arm tube aur top skin patch baqi.**
- **Hair dome Char1/5/7:** dome centre/sides down teeno
  par; dome/helmet simt teeno par baqi (Char7 slab-cap,
  Char5 helmet, Char1 slab).
- **Lobby clear variance investigate (measured):** harness
  sweep timer-based tha; `character_preview._process` real
  delta `_pose_t` mein jodta hai, AnimationPlayer idle phase
  aur `_roll_phase` bhi real-time thay — sample phase frame
  load se drift hota tha (GU clear 0.177/0.214, grip geometry
  untouched). GV harness (sirf dev harness, lobby code nahi
  chhua): auto-process freeze, `_process(0)` exact `_pose_t`
  par, anim seek(1.0)+pause, `_roll_phase=0`, `_relaxed_w=1`.
  Before lobby1 do run: clear_min0.214 / 0.218 (pehle
  ghair-deterministic 0.196/0.220), grip R6/L5 dono.
  Final lobby1 clear0.185 grip R6/L5 — variance kam hua,
  khatam nahi (LifeRig/blink frame-count baqi).
  Char5 clear naye harness par before0.059/final0.059
  consistent, grip R6/L3 — GU 0.223 se muqabla nahi
  (seek/roll freeze se metric badal gaya), grip stable.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative hain — GV ne nahi chhuay
  (logs/gv-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L5mm, clear_min0.185
  (before deterministic 0.214/0.218 — variance band).
- **Lobby grip Char5:** final R6/L3mm, clear_min0.059
  (before 0.059, naye deterministic harness par).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.599, char7 1.604, char8 1.603, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/gv-qa.log`.
- Winding/normal verify har rebuild prim: GV 48 + GV2 39
  = 87 VERIFY lines; shared accessor check eye/brow/lash/
  wet/cap/scalp/hair/tee samet (logs/gv-surgery.log,
  logs/gv2-surgery.log).
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gv-*` (105), wide
  composites 6400×928: `v111gv-char78-before-final.png`,
  `v111gv-char5-before-final.png`,
  `v111gv-char1-before-final.png`,
  `v111gv-height-char9-before-final.png`,
  `v111gv-lobby-before-final.png`,
  `v111gv-rewear-before-final.png`,
  `v111gv-rewear78-before-final.png`.
  Logs `logs/gv-*.log`, `logs/gv2-*.log`.

## Files touched (GV scope)

- `tools/free_chars/gv_measure.py`, `gv_glb_surgery.py`,
  `gv2_glb_surgery.py`, `gv_composites.py`, `gv_qa.py`,
  `gv_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gv.gd`,
  `project/scenes/dev_v111gv.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GQ/GW ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 fringe mass khatam, aankhen saaf — magar hair
   slab-cap, hairline cells11, cheek/socket crescent baqi.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 hair narrow — magar wide/flat face + lamba neck
   + dome-helmet identity door.
4. Char1 TeePanel flush, sleeve xmax0.096, aankhen khuli
   — magar slab band, chest flap outline, sleeve/arm tube
   aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min Char1 variance kam (0.185–0.218 band),
   khatam nahi; Char5 naye harness par 0.059 consistent.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
