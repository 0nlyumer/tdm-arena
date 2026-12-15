# CHAR GATE HE — hair shell REBUILD Char1/5/7, Char8 arc verify

**Gate NOT met. 100% ya near-100% ka dawa nahi — box slab,
top slit aur dome-helmet geometry khatam hui, magar naya hair
smooth cap/curtain parh raha hai: Char1 aankhon par dark mask
band, Char5 seedhi curtains + bara forehead + safed texture
slits, Char7 kaala cap + centre notch baqi hain.**
No commit, no release, no version bump (v5.11.0/code61 +
Content v15 barqarar, version.json nahi chhua, kuch staged
nahi — `git diff --cached` khali verify). Updater/lobby
stamp/cloud nahi chhuay. Before shots fresh `--import` ke
baad, final shots rebuild ke baad fresh `--import` ke baad
(HE + HE2 dono pass). Koi blind tint nahi — measured
topology/geometry. Guns HB/HC process running mila (godot
import/shots, phir blender detail_guns); heavy runs sequential,
RAM available ~0.5–1.7Gi check karke chalaye.

## Root cause naapa (logs/he-measure.log) — rebuild vs deform

Deform band-aid ki asal wajah topology thi, is liye measured
**hair shell rebuild** chuna, deform nahi:

- **Char1:** Hair edge p95 62mm/max169mm, Scalp p95 72mm,
  Cards p95 79mm/max192mm — bare box facets; fringe plane
  z0.136 vs brow0.110, hairline cells84, top-exposed86–89.
- **Char5:** Scalp edge p95 111mm, Cards p50 35mm/p95 137mm,
  Hair 50 degenerate tris; plane z0.121 vs brow0.089,
  top-exposed15, cells14, hair xmax0.073 vs face0.0478.
- **Char7:** Hair prim 17,722v/6,068 tri mein **5,254
  degenerate** (edge p50 0.0mm) — topology tooti hui; Scalp
  p95 104mm; slab plane z~0.150–0.155, cells5, top-exposed3.
- **Char8 arc barqarar khatam:** brim zmax0.066 < cap0.072
  (y1.93, margin6mm). Geometry nahi chhui.

## Rebuild (HE + HE2 corrective)

Char1/5/7 × LOD0/1/2 (9 files) Hair+Scalp+Cards prims
replace: fitted parametric shell (128×28 LOD0) + inner scalp
+ 320 strand-card ribbons, grooved/clumped, shaped fringe/
sideburn/bob tips, front edge forehead par baitha aur crown
simt slope (vertical plane nahi). Node naam/material/skin/
clips barqarar (`replace_prim` sirf naye accessors append
karta hai); eye/brow/lash/wet/cap/tee nahi chhuay, aankh
bury nahi ki. HE pehle pass mein fringe zyada ooncha/peeche
tha (bara forehead, cap read) — HE2 mein fringe neeche/
aagay, Char1 sideburn oopar, groove/clump gehra, strand UV
dense kiya.

- **Char1:** plane z0.136→**0.101** (cards0.117), hair ymax
  2.030→2.015, **cells 84→0, top-exposed 86→0** — kaala slit
  aur box slab final shot mein khatam. Magar aankhon ke gird
  dark mask/shadow band aur smooth cap read baqi; sleeve/
  forearm tube baqi.
- **Char5:** plane z0.121→**0.077** (cards0.089), hair xmax
  0.073→0.073 (cards0.078), **cells 14→1, top-exposed
  15→4**. Dome-helmet khatam, magar seedhi bob curtains,
  bara forehead, safed texture slits, wide/flat face +
  identity ab bhi door.
- **Char7:** plane z~0.155→**0.111** (cards0.123), slab band
  aur cheek/socket crescent final shot mein khatam, cells5
  barqarar. **Top-exposed 3→7 vertex-metric regression**
  (imaandari se — continuous shell tris ke bawajood vertex-
  cell metric sparse hai; visual top hole nahi dikha).
  Kaala smooth cap + centre fringe notch baqi.
- **Lobby:** grip Char1 before R6/L5 final **R6/L5**, clear
  before0.198 final0.191. Char5 grip before R6/L3 final
  **R6/L3**, clear before0.057 final0.081 — variance band
  baqi. Lobby composite Char5 ka hai; Char1 lobby shots
  `v111he-*-lobby1-*` alag hain, grip logs alag.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative — HE ne nahi chhuay
  (logs/he-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.605, char7 1.605, char8 1.603, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/he-qa.log`.
- Winding/normal verify har rebuild prim: HE 27 + HE2 27
  VERIFY lines, 54 WIND lines sab outward_frac=1.000
  (HE2 Char5 hair 0.999), degen0; shared accessor check
  eye/brow/lash/wet/cap/scalp/hair/tee samet.
- Godot import (before+HE final+HE2 final) + chars +
  lobby1/5 har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v111he-*` (111), wide
  composites 6400×928: `v111he-char78-before-final.png`,
  `v111he-char5-before-final.png`,
  `v111he-char1-before-final.png`,
  `v111he-height-char9-before-final.png`,
  `v111he-lobby-before-final.png`,
  `v111he-rewear-before-final.png`,
  `v111he-rewear78-before-final.png`. Logs `logs/he-*.log`,
  `logs/he2-*.log`.

## Files touched (HE scope)

- `tools/free_chars/he_measure.py`, `he_glb_surgery.py`,
  `he_composites.py`, `he_qa.py`, `he_measure_final.py`,
  `he_flipped.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1
  hair/scalp/cards rebuild)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111he.gd`,
  `project/scenes/dev_v111he.tscn`, screenshots, logs,
  ye doc. Guns/map/HUD/version/release/updater/lobby/
  character_look nahi chhuay. Kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char1 slit/box/cells khatam (0/0, plane0.101) — magar
   smooth cap + aankhon par dark mask band, sleeve/
   forearm tube baqi.
2. Char5 dome khatam (cells1, exposed4, plane0.077) —
   magar straight curtains, bara forehead, safed slits,
   wide/flat identity door.
3. Char7 slab/crescent khatam (plane0.111, cells5) —
   magar kaala cap + centre notch, top-exposed metric
   3→7 regression.
4. Char8 arc slit barqarar khatam; navy muted cap +
   lamba face baqi.
5. Hair ab bhi strand-real nahi — shell+ribbons par
   texture/groove read kamzor hai; asal agli fix strand
   density/flow + fringe shape hai, sirf shell nahi.
6. Lobby clear_min/grip variance band baqi (Char1 clear
   0.191–0.198, Char5 clear 0.057–0.081).
7. Phone touch/gyro/FPS proven nahi — Omer device test
   baqi.
