# CHAR GATE GU — Char7 fringe mass/patches/crescent/slab, Char5 identity, Char1 slab/panel/sleeve/top patch, dome, Char8 arc

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai: Char7 fringe mass right eye
par aur cheek crescent baqi, Char5 dome-helmet + wide/flat,
Char1 top skin patch + slab band aankhon par, chest panel
baqi.** No commit, no release, no version bump (v5.11.0/code61
+ Content v15 barqarar, version.json git-clean, kuch staged
nahi). Updater/lobby stamp/cloud nahi chhuay. Heavy runs se
pehle process/RAM check: GQ Godot running mila to intezar
kiya (do dafa), sab sequential. Before shots fresh `--import`
ke baad, final shots GLB rebuild ke baad fresh `--import` ke
baad. Koi blind tint nahi — sirf measured geometry,
GU+GU2+GU3 teen pass (+ Char5 LOD1 parity).

## Root cause naapa (logs/gu-measure.log, GT final state)

- **Char7 (sab se kamzor):** fringe-R cards ymin1.858 gap
  eye ymax1.849 se 9mm, fringe-L 11mm, hair/scalp 11–12mm;
  hairline 8mm cells5 (sab y1.887–1.919, head z0.033–0.063,
  hair z negative — top-front wedge ghayab), 4mm cells61;
  slab spread3mm std0.0009; cheek prim0 0.0753; side xmax
  y1.86 0.093; hair n|x|>0.10=6; socket ring zmed0.101–0.124.
  GU: cheek/temple/notch/shelf sink, top-front head sink +
  hair wedge forward (mazboot), sideblob narrow, fringe lift.
  GU2: low-z cards verts root cause — z>0.02 weight se fringe
  target 1.863 lift. GU3: top-front wedge/head sink aur.
  **Final: fringe-R cards gap9→12mm, fringe-L 11→12mm,
  hair/scalp gap12–13mm (eye/brow/upLid nahi chhuay, aankh
  bury nahi), slab spread3→2mm std0.0009→0.0007, cheek prim0
  0.0753→0.0750, side xmax y1.86 0.093→0.090, hair n|x|>0.10
  6 barqarar, hairline 8mm cells5→7 / 4mm 61→63 (sparse
  metric noisy, behtari nahi) — magar shot mein fringe mass
  right eye par, hairline skin patches, cheek/socket
  crescent aur slab kinare baqi, sab se kamzor.**
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93, margin6mm), final shot cap saaf, arc
  nahi. GU mein Char8 geometry nahi chhui. Navy muted cap
  + lamba face baqi.
- **Char5 wide/flat + lamba neck:** face prim0 0.0544,
  upper y1.82 0.059, neck y1.64 xmax0.146, flat centre zmax
  y1.74 0.162, chin-shirt gap −2mm, hairline cells23
  (y1.80–1.816 forehead).
  GU+GU2+GU3: cheek/jaw/upper narrow, centre proud/sides
  sink, neck widen, shirt/straps/necklace +1mm, hair front
  proud + dome centre down/sides expand, forehead sink.
  Char5 LOD1 GU pass guard se reh gaya tha — alag parity
  pass se barabar kiya.
  **Final: face prim0 0.0544→0.0541, upper y1.82
  0.059→0.057, neck y1.64 0.146→0.154, flat centre zmax
  y1.74 0.162→0.166, chin-shirt gap −2→−3mm (collar
  touch), hairline cells23→21 — magar wide/flat face +
  lamba neck + dome-helmet identity reference se door.**
- **Char1 slab/panel/sleeve/top patch:** slab spread3mm,
  panel zp90 centre0.031 kinare0.024–0.026, sleeve xmax0.102
  n|x|≥0.10=740, hairline cells89, dome |x|0 margin5mm.
  GU+GU2+GU3: forehead sink, head top lower, hair wedge
  forward (mazboot), centre dome raise, slab edge sine
  target, curved panel target gehra (centre0.033, sides
  −1.25x²), sleeve end in/shrink/up.
  **Final: panel zp90 centre0.031→0.033 kinare0.027,
  sleeve xmax0.102→0.101, n|x|≥0.10 740→694, slab spread
  3mm std0.0011→0.0010, hairline cells89 barqarar, head
  ymax2.032→2.030, dome |x|0 margin5→10mm (head2.030 hair
  2.040) — magar slab band, chest panel, sleeve/arm tube
  aur top skin patch shot mein baqi.**
- **Hair dome Char1/5/7:** teeno par head har |x| bin hair
  se neeche (Char7 |x|0 margin9mm, Char5 7mm, Char1 10mm)
  — dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative hain — GU ne nahi chhuay
  (logs/gu-measure-flipped.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, clear_min0.177
  (before0.214 — variance, grip geometry nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, clear_min0.223
  (before0.226 — variance band).
- **Height parity final (lineup head_top):** char1 1.634,
  char5 1.602, char7 1.605, char8 1.604, char9 1.598;
  soles ~0 (char1 −0.004). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/gu-qa.log`.
- Winding/normal verify har rebuild prim: GU 66 + LOD1
  parity 9 + GU2 45 + GU3 42 = 162 VERIFY lines; shared
  accessor check eye/brow/lash/wet/cap/scalp/hair/tee samet
  (logs/gu*-surgery.log, logs/gu-lod1-parity.log).
- Godot import (before+final) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v111gu-*` (105), wide
  composites 6400×928: `v111gu-char78-before-final.png`,
  `v111gu-char5-before-final.png`,
  `v111gu-char1-before-final.png`,
  `v111gu-height-char9-before-final.png`,
  `v111gu-lobby-before-final.png`,
  `v111gu-rewear-before-final.png`,
  `v111gu-rewear78-before-final.png`.
  Logs `logs/gu-*.log`, `logs/gu2-*.log`, `logs/gu3-*.log`.

## Files touched (GU scope)

- `tools/free_chars/gu_measure.py`, `gu_glb_surgery.py`,
  `gu2_glb_surgery.py`, `gu3_glb_surgery.py`,
  `gu_composites.py`, `gu_qa.py`, `gu_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111gu.gd`,
  `project/scenes/dev_v111gu.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby/character_look
  nahi chhuay (guns changes concurrent GQ ke hain).
  Screenshots/reference/audits staged nahi, kuch bhi staged
  nahi (git diff --cached khali verify).

## Honest gaps (gate kyun NOT met)

1. Char7 fringe gap metric par 12–13mm, slab spread2mm —
   magar shot mein fringe mass right eye par, hairline
   skin patches (cells5→7), socket/cheek crescent aur hair
   slab kinare baqi. Sab se kamzor, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 face/neck behtar, collar touch — magar wide/flat
   face + lamba neck + dome-helmet identity door.
4. Char1 panel curve gehra, sleeve xmax0.101, dome margin
   10mm — magar slab band, chest panel, sleeve/arm tube
   aur top skin patch baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Lobby clear_min Char1 0.177 / Char5 0.223 — variance
   band barqarar, Char1 is dafa neeche.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
