# CHAR GATE GJ — Char7 patches/crescent/spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai, khaas Char7/Char5/Char1 top
skin patch.** No commit, no release, no version.json/version
bump (v5.11.0/code61 + Content v15 barqarar). Updater/lobby
stamp/cloud nahi chhuay. Heavy runs GI guns ke saath sequential:
process/RAM check har heavy batch se pehle, GI Blender/Godot/
export slot ka lamba intezar kiya (OOM risk). Fresh `--import`
GLB rebuild ke baad shots se pehle. Before shots GH final state
hain (v111gh-final → v111gj-before copy, 52). Koi blind tint
nahi — sirf measured geometry.

## Root cause naapa (logs/gj-measure.log, GH final state)

- **Char7 (sab se kamzor):** 8mm head-frontmost cells7 — centre
  x−0.020 y1.855 head z0.133 vs hair0.128, x−0.044 y1.871,
  top-front x0.052 y1.895 + y1.903 row + y1.927 jahan hair z
  −0.089…−0.116 (wedge missing, sirf proud se nahi bharta);
  4mm cells51, temple x±0.068–0.072 head z0.125 vs hair
  0.077–0.108; slab ymin spread13mm (x+0.060/0.075 ymin
  1.867/1.868 vs left1.855), brow y[1.856,1.865] eye ymax1.849;
  spike hair n|x|>0.105: 217; cheek xmax0.082 zmax0.142 vs eye
  zmax0.155 (crescent), socket ring zmed0.110–0.131.
  GJ+GJ2: temple head sink, side-fringe forward kul10mm,
  centre notch proud kul5mm (down sirf0.5 — eye dobara NAHI
  dhaka, fringe ymin1.855 barqarar), x+0.06 gap fringe down
  kul6, top-front head sink kul9 + hair wedge forward (GJ2
  mein weight back-verts z>−0.12 tak barhaya — GJ pass ka
  `clip01(z/0.04)` wedge verts ko exclude karta tha, yehi
  root cause tha), cheek narrow kul2.4% + sink, socket-lower
  sink, spike pull kul6%, slab sine break, dome sides raise+
  expand (hair ymax sides head se neeche tha), centre lower.
  Eye/brow/upLid nahi chhuay.
  **Final: spike 217→163, 4mm cells 51→48 (8mm 7→8, sparse-
  vert metric noisy), slab spread13mm barqarar, head ymax
  1.935 < hair1.950 < scalp1.959, aankhen saaf — magar
  hairline skin patches, cheek/socket crescent aur slab/spike
  kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GJ mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat + lamba neck:** face xmax0.062 y1.74,
  chin-front1.691, shirt top1.670, gap22mm, neck y1.64 xmax
  0.086, hair ymax1.890 vs head1.885 xmax0.094 helmet.
  GJ+GJ2: cheek/jaw narrow kul5%, mouth x×0.985 (×2), centre
  proud/sides sink curvature, neck widen (uneck +4% ×2),
  shirt up kul4 (top1.670→1.674), straps/necklace up, hair
  front proud, dome sides lower+expand, top centre raise.
  Brow band nahi chhua, koi tint nahi. (Char5 LOD2 GJ guard
  se skip hua tha — GJ2 pass mein shaamil, documented.)
  **Final: face xmax y1.74 0.062→0.060, neck y1.64
  0.086→0.095, chin-shirt gap 22→18mm, flat centre/side
  zmax y1.74 0.135/0.076→0.139/0.076 — magar wide/flat face
  + lamba neck identity reference se door.**
- **Char1 slab/panel/sleeve:** slab ymin spread12mm; panel
  zp90 0.025–0.026 magar flap y1.36 centre zmax0.027 side
  zp90 0.053; sleeve xmax0.116, |x|≥0.115 n=384 tube; hair
  ymax2.066 vs head2.050, top skin patch shot mein wazeh.
  GJ+GJ2: slab centre down+sine+sink, flap sink z→0.024,
  side-flap sink z→0.028, sleeve end in kul4/shrink/up,
  forehead sink kul6.5, hair top wedge forward (GJ2 weight
  back-verts tak), dome top lower + sides lower/expand.
  **Final: panel zp90 har x-bin 0.025, flap centre zmax
  0.027→0.025, side zp90 y1.36 0.053→0.038, sleeve xmax
  0.116→0.115 aur |x|≥0.115 n 384→10, slab spread12→10mm,
  hair ymax2.066→2.064 — magar slab band, chest panel,
  sleeve/arm tube aur top skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** Char7 sides raise+expand/centre
  lower, Char5 sides lower+expand/centre raise, Char1 top
  lower + sides lower/expand — dome/helmet simt teeno par
  baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GJ ne nahi chhuay
  (logs/gj-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max15mm,
  clear_min0.190 (GH 0.224 — GI concurrent gun/pose variance
  mumkin, grip geometry nahi chhui; flag kar raha hoon).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max9mm,
  clear_min0.221 (GH 0.224 — variance).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.604, char7 1.603, char8 1.603, char9 1.597;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gj-qa.log`.
- Winding/normal verify har rebuild prim: GJ 66 + GJ2 75
  = 141 VERIFY lines (LOD guard-skip file GJ2 se apply);
  POS/NRM shared accessor x1 sab touched prims par (idx
  shared sirf read-only), eye/brow/lash/wet/cap/scalp/hair/
  tee samet (logs/gj*-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v111gj-*` (111), wide
  composites 6400×928: `v111gj-char78-before-final.png`,
  `v111gj-char5-before-final.png`,
  `v111gj-char1-before-final.png`,
  `v111gj-height-char9-before-final.png`,
  `v111gj-lobby-before-final.png`,
  `v111gj-rewear-before-final.png`,
  `v111gj-rewear78-before-final.png`.
  Logs `logs/gj-*.log`, `logs/gj2-*.log`.

## Files touched (GJ scope)

- `tools/free_chars/gj_measure.py`, `gj_glb_surgery.py`,
  `gj2_glb_surgery.py`, `gj_composites.py`, `gj_qa.py`,
  `gj_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gj.gd`,
  `project/scenes/dev_v111gj.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns/char8/char9/character_look changes
  concurrent/pichhle rounds ke hain). Screenshots/reference/
  audits staged nahi, kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 spike/cells behtar, aankhen saaf — magar hairline
   skin patches, socket/cheek crescent aur hair slab/spike
   kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap 18mm — magar wide/flat face
   + lamba neck identity reference se door.
4. Char1 panel/sleeve behtar — magar slab band, chest panel,
   sleeve/arm tube aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby1 clear_min0.190 (GH0.224) — GI gun/pose variance
   confirm karna baqi.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
