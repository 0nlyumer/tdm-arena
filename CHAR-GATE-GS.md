# CHAR GATE GS — Char7 patches/crescent/slab-spike, Char5 wide-flat/long neck, Char1 slab/panel/sleeve/top patch, dome 1/5/7, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai: Char7 slab/crescent, Char5
wide/flat dome-helmet, Char1 top skin patch + slab baqi.**
No commit, no release, no version bump (v5.11.0/code61 +
Content v15 barqarar, version.json git-clean, kuch staged
nahi). Updater/lobby stamp/cloud nahi chhuay. Heavy batches
se pehle process/RAM check: GQ Blender/Godot running nahi
mila, avail ~1.05–1.45Gi; sab sequential, OOM nahi. Before
shots fresh `--import` ke baad, final shots GLB rebuild ke
baad fresh `--import` ke baad. Koi blind tint nahi — sirf
measured geometry, GS+GS2+GS3 teen pass.

## Root cause naapa (logs/gs-measure.log + gs-probe.log, GR final)

- **Char7 (sab se kamzor):** spike n|x|>0.105: 48, xmax0.111 —
  probe: spike verts y1.815–1.835, z −0.072..0.055 (purana
  ramp y1.83 se tha, neeche wala hissa miss hota tha); side
  head xmax0.107 y1.86–1.87 (shot mein orange blob); 8mm
  cells7 / 4mm55 (patch cells ke gird wide window mein hair
  zmax head se zyada — sparse-vert metric); slab spread6mm,
  fringe ymin1.854, brow y[1.856,1.865] eye ymax1.849; cheek
  xmax0.076 zmax0.141 vs eye zmax0.155 (crescent).
  GS+GS2: spike ramp y1.795 se pull x>0.095, sideblob narrow
  |x|>0.075 y1.845–1.935, cheek/temple/notch/shelf sink,
  top-front head sink + hair wedge forward, GS mein slab
  spread 6→8mm + fringe ymin1.852 (cards1.849=eye ymax) hua
  to GS2 fringe lift (z>0.08, y<1.862) se wapas uthaya.
  Eye/brow/upLid nahi chhuay.
  **Final: spike 48→0, hair xmax0.111→0.103, n|x|>0.10
  475→12, side head xmax y1.86 0.107→0.096, cheek prim0
  0.0764→0.0756, slab spread6→5mm (std0.0016→0.0013),
  fringe ymin1.854→1.856 (eye ymax1.849 se upar), 8mm
  cells7→5 / 4mm55→60 (sparse metric noisy, dono taraf note)
  — magar hairline skin patches, cheek/socket crescent aur
  slab kinare shot mein baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 < cap
  0.072 (y1.93, margin6mm), final shot cap saaf, arc nahi.
  GS mein Char8 geometry nahi chhui. Navy muted cap + lamba
  face baqi.
- **Char5 wide/flat + lamba neck:** face xmax0.056 y1.74
  (prim0 0.0557), upper face 0.061–0.066 y1.78–82,
  chin-shirt gap8mm, neck y1.64 xmax0.128, flat centre
  zmax y1.74 0.153.
  GS+GS2: cheek/jaw/upper-face narrow, mouth x×0.987 (×2),
  centre proud/sides sink curvature, chin lift, neck widen,
  shirt/straps/necklace up, hair front proud + fringe sine,
  dome centre down/sides lower+expand. GS2 mein chin-shirt
  gap −4mm overlap hua to GS3 shirt/straps/necklace 2.5mm
  neeche (sirf LOD0 prim0 guard pass; LOD1/2 shirt prim0
  ymax pehle hi kam tha, skip). Brow band nahi chhua.
  **Final: face xmax y1.74 0.056→0.055 (prim0 0.0557→0.0547),
  upper y1.82 0.066→0.061, neck y1.64 0.128→0.139,
  chin-shirt gap8→−1mm (collar touch), flat centre zmax
  y1.74 0.153→0.158 — magar wide/flat face + lamba neck
  identity reference se door.**
- **Char1 slab/panel/sleeve/top patch:** slab spread4mm;
  panel zp90 0.024–0.029; sleeve xmax0.105, n|x|≥0.10=766
  tube; hairline cells94 (head z~0.104 y1.94–1.96, hair
  sparse), top skin patch, dome |x|0 margin2mm.
  GS+GS2: forehead sink (band 1.95 se), head top lower,
  hair wedge forward, slab sine, curved panel target gehra
  (centre0.029, sides fall −0.90x²), flap sink, sleeve end
  in/shrink/up. GS mein dome |x|0 margin 2→0mm hua to GS2
  centre hair raise.
  **Final: panel zp90 0.024–0.030 (centre0.030, kinare
  0.024–0.025), sleeve xmax0.105→0.103, slab spread4mm
  barqarar (std0.0013→0.0012), hairline cells94→91, head
  ymax2.036→2.034 hair2.058→2.057, dome |x|0 margin1mm —
  magar slab band, chest panel, sleeve/arm tube aur top
  skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par head har |x| bin hair
  se neeche (Char7 |x|0 margin10mm, Char5 |x|0 12mm, Char1
  |x|0 sirf1mm) — dome/helmet simt teeno par baqi, Char1
  top margin sab se patla.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/hair/
  tee keys ke saath Char5/7/8/9 × LOD0/1/2 = []; Char1 file
  mein sirf pehle se mojood Char3/Char4 MhCards (+LOD2
  Char3Cap) negative hain — GS ne nahi chhuay
  (logs/gs-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max20mm,
  clear_min0.222 (before 0.215 — variance band; grip
  geometry nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max15mm,
  clear_min0.225 (before 0.225 barqarar).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.602, char7 1.607, char8 1.604, char9 1.597;
  soles ~0 (char1 −0.003). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/gs-qa.log`.
- Winding/normal verify har rebuild prim: GS 75 + GS2 75 +
  GS3 4 = 154 VERIFY lines; POS/NRM shared accessor x1 sab
  touched prims par (idx shared sirf read-only), eye/brow/
  lash/wet/cap/scalp/hair/tee samet (logs/gs*-surgery.log).
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gs-*` (111), wide
  composites 6400×928: `v111gs-char78-before-final.png`,
  `v111gs-char5-before-final.png`,
  `v111gs-char1-before-final.png`,
  `v111gs-height-char9-before-final.png`,
  `v111gs-lobby-before-final.png`,
  `v111gs-rewear-before-final.png`,
  `v111gs-rewear78-before-final.png`.
  Logs `logs/gs-*.log`, `logs/gs2-*.log`, `logs/gs3-*.log`.

## Files touched (GS scope)

- `tools/free_chars/gs_measure.py`, `gs_probe.py`,
  `gs_glb_surgery.py`, `gs2_glb_surgery.py`,
  `gs3_glb_surgery.py`, `gs_composites.py`, `gs_qa.py`,
  `gs_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gs.gd`,
  `project/scenes/dev_v111gs.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GQ ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 spike khatam (0), side blob kam, aankhen metric par
   saaf — magar hairline skin patches, socket/cheek crescent
   aur hair slab kinare baqi; final shot mein fringe right
   eye ke qareeb hai. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, collar touch — magar wide/flat
   face + lamba neck identity reference se door.
4. Char1 panel curve gehra, sleeve xmax0.103 — magar slab
   band, chest panel, sleeve/arm tube aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi, Char1
   top margin sirf1mm.
6. Lobby clear_min Char1 0.222 / Char5 0.225 — variance
   band barqarar.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
