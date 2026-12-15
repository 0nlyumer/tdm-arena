# CHAR GATE FO — Char7 ring-down/lids-open, Char8 cap flatten, Char5 brow reshape, Char1 centre hairline

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version.json 5.11.0/code61/content15,
git status mein untouched). Live APK v5.11.0/code61 + Content
v15 — updater/lobby stamp/cloud files nahi chhuay. Heavy runs
FN guns ke saath sequential rakhne ki koshish: FN
blender/godot (fn-test2/3/4) ke dauraan RAM avail 695MB tak
gira, ~25 min intezar kiya; import/chars/lobby avail
1.7–2.4GB window mein chalaye, sab exit 0, OOM nahi hua.
Fresh `--import` ke baad shots. Before shots FM final state
hain (v100fm-final → v101fo-before copy, 52).

## Root-cause naapa (logs/fo-measure.log, FM final state)

- **Char7 hollow oval (sab se kamzor):** asal wajah FM fill ke
  bar-aks nikli — cheek/brow **ring eye se proud** tha:
  annulus d22–32mm zmed 0.149 zmax **0.162** vs pupil z0.153,
  eyewhite/uplid/brow zmax 0.148–149, centre d<12 zmed 0.129.
  Visible white band sirf ~4mm (uplid ymax1.851 ≈ eye
  ymax1.850, lolid ymin1.832). Head width eye par 249mm.
  Brow outer tip z0.126 recessed (slash fragments).
  FO: ring graded −8mm (peak d30), cheek taper −7mm
  (249→235mm), lids open (uplid +4/sy0.75, lolid −3.5),
  lash/wet saath, brow outer forward+8/up+3, eye/pupil
  forward+2 (pupil 9×9mm z0.155), centre fringe down8,
  dome taper. **Ring zmed 0.149→0.143, zmax 0.162→0.157 —
  magar hollow oval + black lid oval phir bhi baqi, eye
  white nazar nahi aata, brow patli grey line hai. Sab se
  kamzor, honest gap.**
- **Char8 arc slit:** texture mein dark arc **nahi**
  (dt_cap8 lum min 54, front UV region min 68); cap front
  profile wavy groove tha (z0.069@y1.91–92 vs ridges
  0.075@1.90/0.073@1.93, normal ny band-band sign flip).
  FO groove +5, ridges −3/−2, brim +1 — profile ab
  0.072–0.075 flat. **Arc slit phir bhi bilkul waisa nazar
  aata hai** — groove wajah nahi thi. Boundary edges
  (front arc y1.898–900), hair/cards/scalp z (≤0.013, cap
  front 0.07 ke peeche), skin weights (cap/cards/scalp
  Head 1.0) sab rule-out. Agla shak: cap panel seam
  normals/UV derivative. Navy muted barqarar, tint nahi
  chhua (blind tint mana tha).
- **Char5 identity/brow slash:** brow local thickness sirf
  **1–3mm/bin**, diagonal slope inner y1.814 outer y1.803,
  z0.106 vs iris z0.079 (27mm proud) — scale-y se shell
  mota nahi hota tha. Trap172/neck131/jaw195/cheek194 vs
  forehead137mm; hair centre ymin1.838 vs sides1.790
  (patch hole). FO: brow centreline flatten + thickness
  2x + back4 (zmax0.102), eye forward4 (iris z0.083),
  neck compress8, trap163/neck115/cheek185mm, centre
  fringe down7, crown front forward5, dome taper.
  **Brow ab bhi grey rectangle slash, hair patch hole
  star-shape mein baqi, identity reference se door
  (lamba face/neck column baqi).**
- **Char1 slab/patch/sleeve:** hair centre ymin1.997 vs
  sides1.954, scalp centre2.022 (40mm+ skin oval); cards
  width 200–201mm har y par (helmet slab). FO: centre
  hairline down13 graded + forward3, dome taper upper
  width/top, brow thicken sy1.3 (brow ab wazeh kaalay
  arch — behtari), lids open ±3, tee sleeve end in6/down5
  (xmax0.232→0.226), wing down4, chest centre peeche3,
  collar upar3. **Forehead skin patch, slab fringe block,
  chest panel, sleeve/arm tube, neck gap sab baqi.**
- **Hair dome/helmet Char1/5/7:** upper width taper +
  top down5–6 teeno par; dome simt baqi.
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fo-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max20mm,
  clear_min0.221 (FM 0.194 — pose-timing variance; wrap
  barqarar, clipping nazar nahi).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max14mm,
  clear_min0.212 (FM 0.183 — variance, grip geometry nahi
  chhui).
- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.601, char7 1.607, char8 1.606, char9 1.593;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (shirt/pants/boots recolour);
  material count barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fo-qa.log`.
- Winding/normal verify har rebuild prim: FO 162 VERIFY
  lines; POS/NRM/IDX shared accessor check sab touched
  chars par (141 SHARED lines, logs/fo-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v101fo-*` (111, jin mein 7
  composites), wide composites 6400×928:
  `v101fo-char78-before-final.png`,
  `v101fo-char5-before-final.png`,
  `v101fo-char1-before-final.png`,
  `v101fo-height-char9-before-final.png`,
  `v101fo-lobby-before-final.png`,
  `v101fo-rewear-before-final.png`,
  `v101fo-rewear78-before-final.png`.
  Logs `logs/fo-*.log`.

## Files touched (FO scope)

- `tools/free_chars/fo_measure.py`, `fo_measure_final.py`,
  `fo_glb_surgery.py`, `fo_composites.py`, `fo_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- Harness `project/scripts/dev_v101fo.gd`,
  `project/scenes/dev_v101fo.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent FN round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 socket hollow oval + black lid oval baqi — sab se
   kamzor; eye white nazar nahi, brow patli grey line.
   Ring-down se zmed behtar, shape asal masla hai.
2. Char8 cap black arc slit baqi — groove/texture/boundary/
   weights rule-out, wajah abhi mili nahi; navy muted.
3. Char5 identity reference se door (lamba face/neck);
   brow grey slash shape, hair patch hole baqi.
4. Char1 scalp slab fringe block, chest panel alag,
   sleeve/arm tube + neck gap baqi; forehead skin patch
   nazar aata hai. Brow arch behtar hua.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
