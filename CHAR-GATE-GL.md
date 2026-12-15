# CHAR GATE GL — Char7 patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai, khaas Char7/Char5/Char1 top
skin patch.** No commit, no release, no version.json/version
bump (v5.11.0/code61 + Content v15 barqarar). Updater/lobby
stamp/cloud nahi chhuay. Heavy runs GK guns ke saath sequential:
process/RAM check har heavy batch se pehle, GK Blender slot ka
lamba intezar kiya (OOM risk; lobby5 pehli koshish wait-loop
mein sigterm hui, dobara slot-free par chali). Fresh `--import`
GLB rebuild ke baad shots se pehle (exit 0). Before shots GJ final
state hain (v111gj-final → v111gl-before copy, 52). Koi blind
tint nahi — sirf measured geometry, GL+GL2 do pass.

## Root cause naapa (logs/gl-measure.log, GJ final state)

- **Char7 (sab se kamzor):** 8mm head-frontmost cells8 — centre
  x−0.020 y1.855 head z0.133 vs hair0.129, x−0.044 y1.871,
  top-front x0.052 y1.895 + y1.903/1.927 wedge missing;
  4mm cells51, temple x±0.068–0.076; slab ymin spread13mm
  (x+0.060/0.075 ymin 1.866/1.868 vs left1.855), brow
  y[1.856,1.865] eye ymax1.849; spike hair n|x|>0.105: 163;
  cheek xmax0.080 zmax0.141 vs eye zmax0.155 (crescent),
  socket lower zmed0.107–0.128; dome head ymax |x|0.06
  1.932 > hair1.929 (head side poke), |x|0.04 barabar1.935.
  GL+GL2: temple head sink kul6, side-fringe proud kul8,
  centre notch proud kul4 (down NAHI — eye dobara nahi
  dhaka, fringe ymin1.855 barqarar), x+0.06 gap fringe down
  kul5+proud6, top-front head sink kul8 + hair wedge forward
  (weight back-verts z>−0.12), cheek narrow kul2.4% + sink,
  socket-lower sink, spike pull kul6%, slab sine break, dome
  head sides lower kul4 + hair sides raise/expand, centre
  lower. Eye/brow/upLid nahi chhuay.
  **Final: spike 163→112, 4mm cells 51→48 (8mm 8 barqarar,
  sparse-vert metric noisy), slab spread13→12mm, cheek xmax
  0.080→0.079, dome head har |x| bin hair se neeche, head
  ymax1.933 < hair1.948 < scalp1.957, aankhen saaf — magar
  hairline skin patches, cheek/socket crescent aur slab/spike
  kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GL mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat + lamba neck:** face xmax0.060 y1.74,
  chin-front1.691, shirt top1.674, gap18mm, neck y1.64 xmax
  0.095, hair ymax1.892 vs head1.885 xmax0.094 helmet, flat
  centre/side zmax y1.74 0.139/0.076.
  GL+GL2: cheek/jaw narrow kul5%, mouth x×0.985 (×2), centre
  proud/sides sink curvature, neck widen (uneck +4% ×2),
  shirt up kul3 (top1.674→1.677), straps/necklace up, hair
  front proud + fringe sine break (helmet seedha kinara),
  dome sides lower+expand, top centre raise.
  Brow band nahi chhua, koi tint nahi.
  **Final: face xmax y1.74 0.060→0.059, neck y1.64
  0.095→0.104, chin-shirt gap 18→15mm, flat centre/side
  zmax y1.74 0.139/0.076→0.143/0.076 — magar wide/flat face
  + lamba neck identity reference se door.**
- **Char1 slab/panel/sleeve:** slab ymin spread10mm; panel
  zp90 0.025 har x-bin magar flap y1.36 side zp90 0.038;
  sleeve xmax0.115, |x|≥0.115 n=10, |x|≥0.11 n=613 tube;
  hair ymax2.064 vs head2.050, top skin patch shot mein wazeh,
  hairline cells102.
  GL+GL2: slab sine+sink, flap sink z→0.024, side-flap sink
  z→0.028, sleeve end in kul5/shrink10%/up, forehead sink
  kul6, head top lower kul4, hair top wedge forward, dome
  top/sides lower + sides expand.
  **Final: panel zp90 har x-bin 0.025, flap centre zmax
  0.024, side zp90 y1.36 0.038→0.034, sleeve xmax
  0.115→0.114 aur |x|≥0.115 n 10→0, slab spread10→8mm,
  hair ymax2.064→2.063 head2.050→2.046, hairline cells
  102→99 — magar slab band, chest panel, sleeve/arm tube
  aur top skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** Char7 head sides lower + hair sides
  raise/expand/centre lower, Char5 sides lower+expand/centre
  raise, Char1 top lower + sides lower/expand — dome/helmet
  simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GL ne nahi chhuay
  (logs/gl-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max21mm,
  clear_min0.226 (GJ 0.190, GH 0.224 — GJ wala dip gun/pose
  variance tha, confirm ho gaya; grip geometry nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max14mm,
  clear_min0.227 (GJ 0.221 — variance band mein).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.603, char7 1.609 (AABB 1.603), char8 1.603,
  char9 1.595; soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gl-qa.log`.
- Winding/normal verify har rebuild prim: GL 75 + GL2 75
  = 150 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/gl*-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v111gl-*` (111), wide
  composites 6400×928: `v111gl-char78-before-final.png`,
  `v111gl-char5-before-final.png`,
  `v111gl-char1-before-final.png`,
  `v111gl-height-char9-before-final.png`,
  `v111gl-lobby-before-final.png`,
  `v111gl-rewear-before-final.png`,
  `v111gl-rewear78-before-final.png`.
  Logs `logs/gl-*.log`, `logs/gl2-*.log`.

## Files touched (GL scope)

- `tools/free_chars/gl_measure.py`, `gl_glb_surgery.py`,
  `gl2_glb_surgery.py`, `gl_composites.py`, `gl_qa.py`,
  `gl_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gl.gd`,
  `project/scenes/dev_v111gl.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GK round ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 spike/cells behtar, aankhen saaf — magar hairline
   skin patches, socket/cheek crescent aur hair slab/spike
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 15mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel/sleeve behtar — magar slab band, chest panel,
   sleeve/arm tube aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby1 clear_min0.226 — GJ dip variance confirm, band
   barqarar.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
