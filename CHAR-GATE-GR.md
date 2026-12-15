# CHAR GATE GR — Char7 patches/crescent/slab-spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve/top patch, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai, khaas Char7 hairline patches/
cheek crescent, Char5 wide/flat face aur Char1 top skin patch.**
No commit, no release, no version.json/version bump (v5.11.0/
code61 + Content v15 barqarar, version.json git-clean verify,
kuch staged nahi). Updater/lobby stamp/cloud nahi chhuay.
Heavy runs GQ guns ke saath sequential rakhnay ki koshish:
process/RAM check har heavy batch se pehle, GQ Blender batches
ka lamba intezar (avail 756Mi tak gira); fresh `--import`
avail ~1.4Gi par GQ crossbow ke aakhri hisse ke saath overlap
hua (GP precedent 1,329Mi), chars/lobby GQ-free slot mein —
sab exit 0, OOM nahi. Before shots GP final fresh-import state
ki copy hain (v111gp-final → v111gr-before, 55) aur GR measure
GP final log se exact match tha, is liye before state wahi hai;
final shots GLB rebuild ke baad fresh `--import` ke baad liye.
Koi blind tint nahi — sirf measured geometry, GR+GR2 do pass.

## Root cause naapa (logs/gr-measure.log + gr-probe.log, GP final)

- **Char7 (sab se kamzor):** spike n|x|>0.105: 58, xmax0.111;
  8mm cells5 (y1.871–1.911, un cells mein hair z negative —
  wedge/coverage missing), 4mm cells56; slab spread8mm
  (x+0.075 ymin1.864 vs left1.855), brow y[1.856,1.865] eye
  ymax1.849; cheek xmax0.077 zmax0.141 vs eye zmax0.155
  (crescent), socket lower zmed0.103–0.125.
  GR+GR2: right slab edge down (y-ramp 1.845 se, GP3
  edge-weight lesson), top-front head sink + hair wedge
  forward (+16mm weight), spike pull x>0.098 mazboot,
  cheek/socket shelf sink, slab sine halka (fringe centre
  down NAHI — eye nahi dhaka). Eye/brow/upLid nahi chhuay.
  **Final: spike 58→48, slab spread 8→6mm (std0.0021→0.0016,
  x+0.075 ymin1.864→1.859), cheek xmax0.077→0.076, fringe
  ymin1.855→1.854 (eye ymax1.849 se upar, aankhen saaf),
  8mm cells5→7 / 4mm56→55 (sparse-vert metric noisy, dono
  taraf note) — magar hairline skin patches, cheek/socket
  crescent aur slab/spike kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GR mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat + lamba neck:** face xmax0.057 y1.74
  (prim0 0.0567), upper face 0.063–0.067 y1.78–82,
  chin-shirt gap10mm, neck y1.64 xmax0.118, flat centre
  zmax y1.74 0.149.
  GR+GR2: cheek/jaw/upper-face narrow, mouth x×0.987 (×2),
  centre proud/sides sink curvature, chin lift, neck widen,
  shirt/straps/necklace up, hair front proud + fringe sine,
  dome sides lower+expand. Brow band nahi chhua, koi tint nahi.
  **Final: face xmax y1.74 0.057→0.056 (prim0 0.0567→0.0557),
  neck y1.64 0.118→0.128, chin-shirt gap10→8mm, flat centre
  zmax y1.74 0.149→0.153 — magar wide/flat face + lamba neck
  identity reference se door.**
- **Char1 slab/panel/sleeve/top patch:** slab spread5mm;
  panel zp90 curved0.024–0.028; sleeve xmax0.107,
  n|x|≥0.10=766 tube; hairline cells93 (head z~0.10
  y1.94–1.96, hair sparse), top skin patch, dome |x|0
  margin3mm.
  GR+GR2: forehead sink (band 1.955 se), head top lower,
  hair wedge forward, slab sine, curved panel target gehra
  (centre0.0285, sides fall −0.75x²), flap sink, sleeve end
  in/shrink/up, dome sides lower+expand.
  **Final: panel zp90 0.024–0.029 (centre0.029, kinare
  0.024–0.025), sleeve xmax0.107→0.105, slab spread5→4mm
  (std0.0015→0.0013), hairline cells93→94 (noisy), head
  ymax2.039→2.036 hair2.059→2.058 — magar slab band, chest
  panel, sleeve/arm tube aur top skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par head har |x| bin hair se
  neeche (Char7 margin |x|0.06 15mm, Char5 |x|0.06 26mm,
  Char1 |x|0 sirf2mm) — dome/helmet simt teeno par baqi,
  Char1 top margin sab se patla.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GR ne nahi chhuay
  (logs/gr-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max20mm,
  clear_min0.222 (GP 0.216 — variance band mein; grip
  geometry nahi chhui).
- **Lobby grip Char5:** final R6/L4mm, sway lpalm_max13mm,
  clear_min0.222 (GP 0.223 barqarar).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.606, char7 1.605, char8 1.605, char9 1.595;
  soles ~0 (char1 −0.003). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gr-qa.log`.
- Winding/normal verify har rebuild prim: GR 75 + GR2 75 =
  150 VERIFY lines; POS/NRM shared accessor x1 sab touched
  prims par (idx shared sirf read-only), eye/brow/lash/wet/
  cap/scalp/hair/tee samet (logs/gr*-surgery.log).
- Godot import + chars + lobby1/5 har dafa exit 0, script
  error 0.
- Evidence: shots `screenshots/v111gr-*` (114), wide
  composites 6400×928: `v111gr-char78-before-final.png`,
  `v111gr-char5-before-final.png`,
  `v111gr-char1-before-final.png`,
  `v111gr-height-char9-before-final.png`,
  `v111gr-lobby-before-final.png`,
  `v111gr-rewear-before-final.png`,
  `v111gr-rewear78-before-final.png`.
  Logs `logs/gr-*.log`, `logs/gr2-*.log`.

## Files touched (GR scope)

- `tools/free_chars/gr_measure.py`, `gr_measure_final.py`,
  `gr_glb_surgery.py`, `gr2_glb_surgery.py`,
  `gr_composites.py`, `gr_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gr.gd`,
  `project/scenes/dev_v111gr.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GQ ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 spike/slab behtar (48, spread6mm), aankhen saaf —
   magar hairline skin patches, socket/cheek crescent aur
   hair slab/spike kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, gap8mm — magar wide/flat face +
   lamba neck identity reference se door.
4. Char1 panel curve gehra, sleeve xmax0.105 — magar slab
   band, chest panel, sleeve/arm tube aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi, Char1
   top margin sirf2mm.
6. Lobby clear_min Char1 0.222 / Char5 0.222 — variance
   band barqarar.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
