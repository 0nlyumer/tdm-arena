# CHAR GATE GY — Char7 hairline/slab/crescent, Char5 identity, Char1 slab/flap/sleeve/top patch, dome, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char7 hairline
cells 11→3 aur hair xmax 0.103→0.098, Char5 hair xmax
0.086→0.080 aankhen saaf, Char1 sleeve xmax 0.096→0.092 aur
top patch chhota, magar slab-cap, dome-helmet, chest flap aur
top skin patch baqi hain.** No commit, no release, no version
bump (v5.11.0/code61 + Content v15 barqarar, version.json nahi
chhua, kuch staged nahi — `git diff --cached` khali verify).
Updater/lobby stamp/cloud nahi chhuay. Heavy runs se pehle
process/RAM check: running guns GX (Blender viper/falcon/
longshot/hornet/crossbow) ka lamba intezar kiya, sab
sequential. Before shots fresh `--import` ke baad, final shots
GLB rebuild ke baad fresh `--import` ke baad. Koi blind tint
nahi — sirf measured geometry, GY+GY2+GY3 teen pass.

## Root cause naapa (logs/gy-measure.log, GV final state)

- **Hairline cells ka gehra root cause:** failing cells mein
  gz=-9/-0.14 tha — us x/y cell mein hair verts hi nahi thay
  (coverage holes), front-push se nahi bhartay. GY2 mein dense
  band (Char1 y2.00, Char5 y1.82, Char7 y1.90–1.92) ke front
  verts neeche kheench kar gap bhara.
- **Char7:** hairline cells11 (y1.855 forehead head z0.089–
  0.109 vs hair0.043–0.088; upper cells head z0.009–0.059 hair
  sparse/back), slab spread3mm std0.9, hair xmax0.103, cheek
  prim0 xmax0.0750, socket lower ring zmed0.099–0.127
  (crescent), fringe gap12–14mm.
  GY: forehead/top-front sink, cheek narrow+sink, shelf sink,
  fringe forward (z only), upper wedge, slab edge sine,
  sides narrow, dome down. GY2: dense band down-pull 11mm,
  sides narrow har y par, top sink aur.
  **Final: cells11→3, hair xmax0.103→0.098, cheek prim0
  0.0750→0.0739, slab spread3→4mm std0.9→1.3, fringe gap
  12–14→9–13mm (eye/brow/lash/wet nahi chhuay, aankhen saaf)
  — magar slab-cap kinare + cheek/socket crescent baqi.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GY mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 dome-helmet identity:** hair xmax0.086 vs face prim0
  0.0535, hairline cells20, front ymin1.805 (eye ymax1.773,
  brow1.786), shirt ymax1.689 chin1.686 (neck gap geometry
  mein nahi, visual lamba neck baqi).
  GY: helmet narrow, front wedge, edge sine, dome sides down,
  forehead sink, jaw narrow. GY2: dense band down-pull —
  **magar shot mein fringe aankhon par aa gaya**, GY3 mein
  front edge up 8mm restore kiya.
  **Final: hair xmax0.086→0.080, face prim0 0.0535→0.0526,
  front ymin1.805→1.807 aankhen saaf, hairline cells20→31
  (fringe uthane se forehead cells barhay — eye clearance
  jeeti, metric haara) — wide/flat face + dome-helmet
  identity reference se door.**
- **Char1 slab/flap/sleeve/top patch:** hairline cells74
  (coverage gap y1.96–1.99, cards zp50−0.074, dense y2.00),
  slab spread4mm std1.2, TeePanel pzmax=teezmax y1.60 (equal
  = outline), proud y1.65 centre0.032 vs tee0.026, sleeve
  xmax0.096 n|x|≥0.09=821.
  GY: gap wedge forward, dense band down, edge sine, panel
  sink+shrink, sleeve narrow. GY2: down-pull 24mm, panel
  aur sink. GY3: head top down (ymax2.029→2.023), scalp
  expand, panel bury z[0.001,0.016].
  **Final: cells74→55, slab spread4→8mm std1.2→2.3, sleeve
  xmax0.096→0.092, TeePanel z[0.019,0.034]→[0.001,0.016]
  bind mein buried — magar shot mein chest flap phir bhi
  visible hai, yani asal root cause TeePanel nahi, TeeWhite
  fold/skinning hai. Top skin patch chhota magar baqi, slab
  band + sleeve/arm tube baqi.**
- **Hair dome Char1/5/7:** dome sides/centre down teeno par;
  dome/helmet simt teeno par baqi.
- **Lobby:** grip Char1 final R6/L5mm (before R6/L5), clear
  before0.212 final0.147 — variance band baqi, grip stable.
  Char5 grip R6/L3mm (before R6/L3), clear before0.077
  final0.065. Harness/lobby code nahi chhua.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GY ne nahi chhuay
  (logs/gy-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.604, char7 1.607, char8 1.607, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/gy-qa.log`.
  Note: Char5 LOD2 GY2 down-pull guard se skip hua tha
  (xmax pehle hi 0.0816), GY3 edge-up wahan bhi laga.
- Winding/normal verify har rebuild prim: GY 48 + GY2 40 +
  GY3 24 = 112 VERIFY lines; shared accessor check eye/brow/
  lash/wet/cap/scalp/hair/tee samet (logs/gy-surgery.log,
  logs/gy2-surgery.log, logs/gy3-surgery.log).
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gy-*` (105), wide
  composites 6400×928: `v111gy-char78-before-final.png`,
  `v111gy-char5-before-final.png`,
  `v111gy-char1-before-final.png`,
  `v111gy-height-char9-before-final.png`,
  `v111gy-lobby-before-final.png`,
  `v111gy-rewear-before-final.png`,
  `v111gy-rewear78-before-final.png`.
  Logs `logs/gy-*.log`, `logs/gy2-*.log`, `logs/gy3-*.log`.

## Files touched (GY scope)

- `tools/free_chars/gy_measure.py`, `gy_glb_surgery.py`,
  `gy2_glb_surgery.py`, `gy3_glb_surgery.py`,
  `gy_composites.py`, `gy_qa.py`, `gy_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gy.gd`,
  `project/scenes/dev_v111gy.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GX ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 cells11→3, hair xmax0.098, aankhen saaf — magar
   hair slab-cap aur cheek/socket crescent baqi.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 hair xmax0.080, aankhen saaf — magar wide/flat
   face + lamba neck + dome-helmet identity door, hairline
   cells31.
4. Char1 sleeve xmax0.092, top patch chhota, panel buried
   — magar slab band, chest flap (TeeWhite fold/skinning
   root cause), sleeve/arm tube aur top skin patch baqi,
   hairline cells55.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min variance band baqi (Char1 0.147–0.212,
   Char5 0.065–0.077); grip dono stable.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
