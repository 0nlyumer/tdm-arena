# CHAR GATE HD — Char1 top hole/eyes/slab, Char5 identity/dome/top, Char7 slab band/crescent, Char8 arc verify

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char1 ki
aankhen/brow ab khulay hain aur Char5 top-exposed 26→15
hua, magar Char1 top kaala slit + box slab, Char5 wide/flat
identity + dome, Char7 slab band + crescent baqi hain.**
No commit, no release, no version bump (v5.11.0/code61 +
Content v15 barqarar, version.json nahi chhua, kuch staged
nahi — `git diff --cached` khali verify). Updater/lobby
stamp/cloud nahi chhuay. Before shots fresh `--import` ke
baad, final shots GLB rebuild ke baad fresh `--import` ke
baad. Koi blind tint nahi — measured geometry, HD+HD2 do
pass. Guns HB process is dafa running nahi mila (ps khali);
apni runs sequential, RAM available ~1.2–1.7Gi par.

## Root cause naapa (logs/hd-measure.log)

- **Char1 eyes/slab:** fringe ymin1.963 = eye ymax1.964,
  brow ymax1.982 dhaka; hair front plane z0.154 vs brow
  z0.110 (44mm slab), forehead skin z0.026 (y1.97). HD edge
  raise 1.984 + plane cap: **plane zmax0.154→0.136, edge
  brow se oopar, final shot mein brow/aankhen khulay**.
  HD2 temple edge (z0.02–0.06 ymin1.963 miss hua tha):
  slab spread pass1 12mm→**7mm** (HC 3mm se regression,
  imaandari se — edge oopar uthne se temple farq barha).
  Hairline cells 74→**84** (forehead expose honay ka metric
  asar, regression imaandari se).
- **Char1 top hole:** exposed 87; lid (cards top) z front
  0.038/back −0.099, head-top footprint us se bara, head
  ymax2.003 > hair periphery1.94–1.97, kai cells hair-absent.
  Lid expand z/x (front wall excluded) + periphery raise +
  head-top sink (ymax2.003→1.993→**1.985**): pass1 exposed
  92 regression, HD2 ke baad **86** — HC regression taqreeban
  wapas, magar **kaala slit final shot mein ab bhi baqi**
  (pehle se chhota). Vertex-cell metric sparse lid par sakht
  hai; visual slit asal gap hai.
- **Char5 identity/dome/top:** hair plane z0.163 vs brow
  0.089 (74mm), head ymax1.885 = hair1.885, face xmax0.0497,
  top-exposed26. Plane cap **z0.163→0.121**, top compress
  (hair1.885→1.883 lid-raise samet, head1.885→**1.865**),
  lid expand, hair narrow, face side narrow **xmax
  0.0497→0.0478**, fringe1.797/brow1.786 gap11mm barqarar:
  **top-exposed 26→15, hairline cells 30→14** (pass1 28
  regression HD2 se theek). **Wide/flat face + lamba neck +
  dome-helmet identity ab bhi door.**
- **Char7 slab band/crescent:** band z0.166 vs brow0.157/
  eye0.155, edge1.860 < brow ymax1.865, side xmax0.093 vs
  cheek0.084. Plane cap + back-slope taper **zmax
  0.166→~0.150**, edge **1.865–1.866**, slab spread
  5→**2mm**, fringe gap L13–16/R13–17mm, cells5 barqarar,
  side walls andar, lower socket +2mm. **Slab band patla
  magar baqi, cheek/socket crescent final shot mein baqi.**
- **Char8 arc — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm). Geometry nahi chhui.
- **Lobby:** grip Char1 before R6/L6 final **R6/L5**, clear
  before0.217 final0.214. Char5 grip before R6/L15 final
  **R6/L3**, clear before0.073 final0.082 — variance band
  baqi, final HC values par wapas. Lobby shots char5 ke
  hain (lobby5 ne lobby1 shots overwrite kiye; grip logs
  dono ke alag hain — imaandari se note).
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative — HD ne nahi chhuay
  (logs/hd-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.606, char7 1.604, char8 1.605, char9 1.598;
  soles ~0 (char1 −0.002). Scale nahi chhua; before se
  farq pose variance band mein.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/hd-qa.log`.
- Winding/normal verify har rebuild prim: HD 42 + HD2 27
  = 69 VERIFY lines; shared accessor check eye/brow/lash/
  wet/cap/scalp/hair/tee samet, pos/nrm sab ×1 (idx shared
  sirf indices). Aankh bury nahi ki — eye prims nahi chhuay.
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111hd-*` (105), wide
  composites 6400×928: `v111hd-char78-before-final.png`,
  `v111hd-char5-before-final.png`,
  `v111hd-char1-before-final.png`,
  `v111hd-height-char9-before-final.png`,
  `v111hd-lobby-before-final.png`,
  `v111hd-rewear-before-final.png`,
  `v111hd-rewear78-before-final.png`. Logs `logs/hd-*.log`,
  `logs/hd2-*.log`.

## Files touched (HD scope)

- `tools/free_chars/hd_measure.py`, `hd_glb_surgery.py`,
  `hd2_glb_surgery.py`, `hd_composites.py`, `hd_qa.py`,
  `hd_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1:
  head-top/hair/scalp/cards)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111hd.gd`,
  `project/scenes/dev_v111hd.tscn`, screenshots, logs,
  ye doc. Guns/map/HUD/version/release/updater/lobby/
  character_look nahi chhuay. Kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char1 aankhen/brow khulay, plane0.136 — magar top kaala
   slit baqi (exposed86), box slab baqi, slab spread7mm
   (HC 3mm se regression), hairline cells84, sleeve/
   forearm tube baqi.
2. Char7 plane~0.150, spread2mm, gap L13/R13+ — magar
   slab band aur cheek/socket crescent baqi, cells5.
3. Char8 arc slit barqarar khatam; navy muted cap +
   lamba face baqi.
4. Char5 plane0.121, exposed15, cells14, face0.0478 —
   magar wide/flat face + lamba neck + dome-helmet
   identity door.
5. Hair shell dome/box simt Char1/5/7 par baqi — asal fix
   hair shell rebuild hai, deform se band-aid hi hoga.
6. Lobby clear_min/grip variance band baqi (Char1 clear
   0.214–0.217, Char5 grip L3–L15); final HC par wapas.
7. Phone touch/gyro/FPS proven nahi — Omer device test
   baqi.
