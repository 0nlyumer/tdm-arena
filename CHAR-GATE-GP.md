# CHAR GATE GP — Char7 patches/crescent/slab-spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve/top patch, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai, khaas Char7 hairline patches/
cheek crescent, Char5 wide/flat face aur Char1 top skin patch.**
No commit, no release, no version.json/version bump (v5.11.0/
code61 + Content v15 barqarar, version.json git-clean verify).
Updater/lobby stamp/cloud nahi chhuay. Heavy runs GO guns ke
saath sequential rakhnay ki koshish: process/RAM check har heavy
batch se pehle, GO Blender/Godot slot ka lamba intezar kiya
(avail 532Mi tak gir gaya tha); aakhri lobby5 shot GO Blender
ke saath overlap hua jab avail 1,329Mi tha — exit 0, OOM nahi.
Fresh `--import` GLB rebuild ke baad shots se pehle (exit 0).
Before shots GN final state hain (v111gn-final → v111gp-before
copy, 52). Koi blind tint nahi — sirf measured geometry,
GP+GP2+GP3 teen pass (GP3 targeted, Char5 guard-skip).

## Root cause naapa (logs/gp-measure.log, GN final state)

- **Char7 (sab se kamzor):** spike hair n|x|>0.105: 86,
  xmax0.111; 8mm head-frontmost cells6 — saaray y≥1.887
  top-front, wahan hair z negative (wedge missing), 4mm
  cells49; slab ymin spread12mm (x+0.075 ymin1.867 n=21 vs
  left1.855), brow y[1.856,1.865] eye ymax1.849; cheek
  xmax0.078 zmax0.141 vs eye zmax0.155 (crescent), socket
  lower zmed0.105–0.126; dome margin |x|0.06 7mm.
  **Slab spread ka asal root cause GP mein mila:** gap-deform
  ka y-ramp 1.865 se shuru tha, edge verts (ymin1.866–1.867)
  ko taqreeban zero weight milta tha — is liye spread har
  round 12mm par atka tha. GP3 mein ramp 1.850 par laya to
  edge asal mein hila.
  GP+GP2+GP3: centre/temple/cheek/socket/top-front sink,
  notch/side-fringe proud (down NAHI — eye dobara nahi
  dhaka, fringe ymin1.855 barqarar), right gap x+0.045–0.09
  down+proud, top-front hair wedge forward+halka down,
  spike pull, slab sine break, dome head sides lower + hair
  sides raise/expand, centre lower. Eye/brow/upLid nahi
  chhuay.
  **Final: spike 86→58, 8mm cells 6→5 (GP2 par 2 tha, 4mm
  49→56 — sparse-vert metric noisy, dono taraf note),
  slab spread 12→8mm (std0.0033→0.0021, x+0.075 ymin
  1.867→1.864, x+0.060 1.864→1.860), cheek xmax
  0.078→0.077, dome head har |x| bin hair se neeche, head
  ymax1.932 < hair1.944 < scalp1.953, aankhen saaf — magar
  hairline skin patches, cheek/socket crescent aur
  slab/spike kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GP mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat + lamba neck:** face xmax0.058 y1.74
  (prim0 0.0577), upper face 0.065–0.068 y1.78–1.82,
  chin-shirt gap13mm, neck y1.64 xmax0.111, hair ymax1.895
  vs head1.885 xmax0.094 helmet, flat centre/side zmax
  y1.74 0.146/0.076.
  GP+GP2: cheek/jaw/upper-face narrow (band y1.84 tak),
  mouth x×0.987 (×2), centre proud/sides sink curvature,
  chin lift, neck widen, shirt up (top1.680→1.683),
  straps/necklace up, hair front proud + fringe sine break,
  dome sides lower+expand, top centre raise.
  Brow band nahi chhua, koi tint nahi.
  **Final: face xmax y1.74 0.058→0.057 (prim0
  0.0577→0.0567), neck y1.64 0.111→0.118, chin-shirt gap
  13→10mm, flat centre/side zmax y1.74 0.146/0.076→
  0.149/0.076 — magar wide/flat face + lamba neck identity
  reference se door.**
- **Char1 slab/panel/sleeve/top patch:** slab ymin spread
  6mm; panel zp90 HAR x-bin exactly 0.025 = pichhlay rounds
  ke flat-clamp ka artifact (panel ki asal wajah), side
  zp90 y1.36 0.030; sleeve xmax0.111, |x|≥0.11 n=325 tube;
  hair ymax2.061 vs head2.043, top skin patch shot mein
  wazeh, hairline cells96 (head z~0.10 y1.94–1.96, hair
  sparse).
  GP+GP2+GP3: flat clamp hata kar curved chest target
  (centre proud 0.0275, sides fall −0.55x², y-wave), flap/
  side-flap sink, sleeve end in/shrink/up, forehead sink,
  head top lower, hair top wedge forward+halka down, slab
  sine, dome top/sides lower + sides expand.
  **Final: panel zp90 ab curved 0.024–0.028 (centre0.028,
  kinare0.024–0.025), sleeve xmax 0.111→0.107 aur |x|≥0.11
  n 325→0, slab spread6→5mm (std0.0021→0.0015), hair
  ymax2.061→2.059 head2.043→2.039, hairline cells 96→93 —
  magar slab band, chest panel, sleeve/arm tube aur top
  skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par head har |x| bin hair
  se neeche (Char7 margin |x|0.06 12mm, Char5 |x|0.06
  26mm, Char1 |x|0 sirf3mm) — dome/helmet simt teeno par
  baqi, Char1 top margin sab se patla.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GP ne nahi chhuay
  (logs/gp-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max13mm,
  clear_min0.216 (GN 0.225 — variance band mein; grip
  geometry nahi chhui).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max17mm,
  clear_min0.223 (GN 0.223 barqarar).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.601, char7 1.606, char8 1.604, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gp-qa.log`.
- Winding/normal verify har rebuild prim: GP 75 + GP2 75 +
  GP3 48 = 198 VERIFY lines; POS/NRM shared accessor x1 sab
  touched prims par (idx shared sirf read-only), eye/brow/
  lash/wet/cap/scalp/hair/tee samet (logs/gp*-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v111gp-*` (111), wide
  composites 6400×928: `v111gp-char78-before-final.png`,
  `v111gp-char5-before-final.png`,
  `v111gp-char1-before-final.png`,
  `v111gp-height-char9-before-final.png`,
  `v111gp-lobby-before-final.png`,
  `v111gp-rewear-before-final.png`,
  `v111gp-rewear78-before-final.png`.
  Logs `logs/gp-*.log`, `logs/gp2-*.log`, `logs/gp3-*.log`.

## Files touched (GP scope)

- `tools/free_chars/gp_measure.py`, `gp_glb_surgery.py`,
  `gp2_glb_surgery.py`, `gp3_glb_surgery.py`,
  `gp_composites.py`, `gp_qa.py`, `gp_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gp.gd`,
  `project/scenes/dev_v111gp.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns + char8/9/character_look changes
  concurrent GO / pehle ke EM-GN rounds ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 spike/slab behtar (58, spread8mm), aankhen saaf —
   magar hairline skin patches, socket/cheek crescent aur
   hair slab/spike kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 10mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel curved, sleeve tube metric khatam — magar
   slab band, chest panel, sleeve/arm tube aur top skin
   patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min Char1 0.216 / Char5 0.223 — variance
   band barqarar.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
