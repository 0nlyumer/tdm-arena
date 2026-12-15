# CHAR GATE GN — Char7 patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve/top patch, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai, khaas Char7 hairline patches/
cheek crescent aur Char1 top skin patch.** No commit, no
release, no version.json/version bump (v5.11.0/code61 +
Content v15 barqarar). Updater/lobby stamp/cloud nahi chhuay.
Heavy runs GM guns ke saath sequential: process/RAM check har
heavy batch se pehle, GM Blender/Godot slot ka lamba intezar
kiya (OOM risk, avail 352Mi tak gir gaya tha). Fresh
`--import` GLB rebuild ke baad shots se pehle (exit 0). Before
shots GL final state hain (v111gl-final → v111gn-before copy,
52). Koi blind tint nahi — sirf measured geometry, GN+GN2 do
pass.

## Root cause naapa (logs/gn-measure.log, GL final state)

- **Char7 (sab se kamzor):** spike hair n|x|>0.105: 112,
  xmax0.111; 8mm head-frontmost cells8 (centre x−0.020
  y1.855 head z0.133 vs hair0.130, top-front y1.887+ wedge
  missing cells), 4mm cells48; slab ymin spread12mm
  (x+0.075 ymin1.867 vs left1.855), brow y[1.856,1.865] eye
  ymax1.849; cheek xmax0.079 zmax0.141 vs eye zmax0.155
  (crescent), socket lower zmed0.106–0.127; dome margin
  |x|0.06 sirf 2mm (head1.928 hair1.930).
  GN+GN2: centre forehead sink kul4, temple sink kul5,
  notch/side-fringe proud kul5/6 (down NAHI — eye dobara
  nahi dhaka, fringe ymin1.855 barqarar), x+0.05–0.085 gap
  down kul5+proud6, top-front head sink kul6 + hair wedge
  forward kul28mm-weight, cheek narrow kul2% + sink kul3,
  socket shelf sink, spike pull kul7.5%, slab sine break,
  dome head sides lower + hair sides raise/expand, centre
  lower. Eye/brow/upLid nahi chhuay.
  **Final: spike 112→86, 8mm cells 8→6 (4mm 48→49,
  sparse-vert metric noisy), slab spread12mm barqarar
  (std0.0034→0.0033), cheek xmax 0.079→0.078, dome head
  har |x| bin hair se neeche (margin |x|0.06 2→7mm), head
  ymax1.933 < hair1.947 < scalp1.955, aankhen saaf — magar
  hairline skin patches, cheek/socket crescent aur
  slab/spike kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GN mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat + lamba neck:** face xmax0.059 y1.74
  (prim0 0.0587), chin-shirt gap15mm, neck y1.64 xmax0.104,
  hair ymax1.894 vs head1.885 xmax0.094 helmet, flat
  centre/side zmax y1.74 0.143/0.076.
  GN+GN2: cheek/jaw narrow kul4%, mouth x×0.987 (×2),
  centre proud/sides sink curvature, chin lift, neck widen
  (uneck +2.5% ×2), shirt up kul3 (top1.677→1.680),
  straps/necklace up, hair front proud + fringe sine break,
  dome sides lower+expand, top centre raise.
  Brow band nahi chhua, koi tint nahi. (Char5 LOD1 pehle
  pass mein guard par skip hua tha — guard theek karke
  alag se chalaya, VERIFY kul75.)
  **Final: face xmax y1.74 0.059→0.058 (prim0
  0.0587→0.0577), neck y1.64 0.104→0.111, chin-shirt gap
  15→13mm, flat centre/side zmax y1.74 0.143/0.076→
  0.146/0.076 — magar wide/flat face + lamba neck identity
  reference se door.**
- **Char1 slab/panel/sleeve/top patch:** slab ymin spread
  8mm; panel zp90 0.025 har x-bin, side-flap y1.36 zp90
  0.034; sleeve xmax0.114, |x|≥0.11 n=595 tube; hair
  ymax2.063 vs head2.046, top skin patch shot mein wazeh,
  hairline cells99.
  GN+GN2: slab sine+sink, flap sink z→0.024, side-flap sink
  z→0.026, sleeve end in kul5/shrink16%/up, forehead sink
  kul5, head top lower kul3, hair top wedge forward, dome
  top/sides lower + sides expand.
  **Final: panel zp90 har x-bin 0.025, side zp90 y1.36
  0.034→0.030, sleeve xmax 0.114→0.111 aur |x|≥0.11 n
  595→325, slab spread8→6mm, hair ymax2.063→2.061 head
  2.046→2.043, hairline cells 99→96 — magar slab band,
  chest panel, sleeve/arm tube aur top skin patch shot
  mein baqi.**
- **Hair dome Char1/5/7:** Char7 head sides lower + hair
  sides raise/expand/centre lower, Char5 sides
  lower+expand/centre raise, Char1 top lower + sides
  lower/expand — dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GN ne nahi chhuay
  (logs/gn-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max20mm,
  clear_min0.225 (GL 0.226 — variance band mein; grip
  geometry nahi chhui).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max16mm,
  clear_min0.223 (GL 0.227 — variance band mein).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.604, char7 1.607 (AABB 1.603), char8 1.605,
  char9 1.598; soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gn-qa.log`.
- Winding/normal verify har rebuild prim: GN 75 + GN2 75
  = 150 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/gn*-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v111gn-*` (111), wide
  composites 6400×928: `v111gn-char78-before-final.png`,
  `v111gn-char5-before-final.png`,
  `v111gn-char1-before-final.png`,
  `v111gn-height-char9-before-final.png`,
  `v111gn-lobby-before-final.png`,
  `v111gn-rewear-before-final.png`,
  `v111gn-rewear78-before-final.png`.
  Logs `logs/gn-*.log`, `logs/gn2-*.log`.

## Files touched (GN scope)

- `tools/free_chars/gn_measure.py`, `gn_glb_surgery.py`,
  `gn2_glb_surgery.py`, `gn_composites.py`, `gn_qa.py`,
  `gn_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gn.gd`,
  `project/scenes/dev_v111gn.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GM round ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 spike/cells behtar, aankhen saaf — magar hairline
   skin patches, socket/cheek crescent aur hair slab/spike
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 13mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel/sleeve behtar — magar slab band, chest panel,
   sleeve/arm tube aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min Char1 0.225 / Char5 0.223 — variance
   band barqarar.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
