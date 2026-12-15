# CHAR GATE FQ — Char7 brow wedge/dash root, Char5 floating lid/lash, Char1 patch/slab

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FN guns ke saath sequential: FN
Godot (fn-after) chaltay hue sirf halki GLB measurement/
surgery, import/shots FN khatam honay ke baad. Fresh
`--import` har GLB rebuild ke baad shots se pehle (×3 pass).
Before shots FP final state hain (v102fp-final →
v103fq-before copy, 52).

## Root-cause naapa (logs/fq-measure*.log, FP final state)

- **Char7 brow black wedge + white dash (sab se kamzor tha)
  — HAL:** GLB brow h11mm × runtime bfac **1.55 flat (taper
  nahi)** = runtime 17mm wedge y1.844–860; runtime z-stretch
  1.15 se front z0.173 = cornea (0.155) se 18mm, forehead
  plane (head zmax0.123) se ~50mm proud. White dash = UpLid
  runtime y1.854–860 (GLB 1.847–853 + 6.5mm lifts) ki top
  strip brow top par. Socket shelf: head ring zmed0.146
  (d12–28) + cheek y1.82 zmax0.154 eye white se proud.
  FQ balance runtime↔GLB: runtime bfac 1.55flat →
  **1.35−0.55|u| taper**, drop −9.5→−4.5, brow z-stretch
  ch7 1.15→1.0, uplid extra lift +3→−2; GLB brow thin
  y*0.8 + sink z5, uplid down2/sink3, shelf lower ring
  graded −4, cheek hollow +2. **Final: wedge khatam, safed
  dash khatam, aankhen saaf (iris/pupil gol, eye dobara
  nahi dhaka), brow tapered band hai.** Baqi: socket shelf/
  cheek crescent halka baqi, bald dome centre-top (hair
  shell geometry gap + scalp sparse zone n22), forehead
  centre chhota kaala shard (FQ2 scalp radial push ka
  triangle, FQ3 sink se chhota hua, khatam nahi).
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93), final shot cap saaf, arc nahi. FQ mein
  Char8 geometry nahi chhui. Navy muted cap + lamba face
  baqi.
- **Char5 brow absent + identity:** (1) Brow centreline
  sirf 2–4mm thick, z0.118 = cornea se 33mm proud tairti
  lakeer; thicken par ends y1.738 tak dive kar gaye (FQ2
  band clamp yc±4). (2) **Lid/Lash y1.835–849 aankh
  (1.761–778) se ~60mm oopar floating thay** (pupil wala
  hi leftover) — shot ki arc lakeeren wahi theen; FQ
  relocate aankh par, narrow x0.85. (3) Crown patch
  compress+dome se wapas aaya tha, FQ2 crown cover se
  khatam. (4) Neck column: shirt top1.552, chin~1.66;
  crown-pivot compress (chin −7, eye −3), neck widen,
  shirt/straps/necklace up. Brow rang gehra (copper skin
  mein ghulta tha). **Brow ab bhi taqreeban ghayab (halki
  lakeer), aankhen ubhri, lamba face/neck identity gap
  baqi — reference se door.**
- **Char1 patch/slab/panel/sleeve/neck:** hairline
  right-centre x+0.03..0.06 ymin1.985–87 vs left/centre
  1.939–65; scalp patch zone zmax0.107 < head0.109 (scalp
  sar ke peeche); cards front sirf left. FQ level-pull
  patch zone, scalp/hair radial push, M-spike tip level,
  cards alpha 0.56→0.40. Tee chest zmax0.070 vs body0.050:
  centre sink kul 18mm; sleeve end in/down kul; collar
  up10/widen. **Forehead patch, M fringe, slab, chest
  panel, sleeve tube, neck gap sab baqi (halki behtari).**
- **Hair dome Char1/5/7:** dome taper k0.92 + top down
  aur; dome/helmet + bald patch simt teeno par baqi.
  Char7Cards alpha 0.52→0.38 coverage fuller.
- **Flipped-eye-prims final: sab chars (1/5/7/8/9) ×
  LOD0/1/2 = []** (logs/fq-measure-final.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L3mm, sway lpalm_max15mm,
  clear_min0.206 (FP 0.218 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L3mm, sway lpalm_max16mm,
  clear_min0.220 (FP 0.224 — variance).
- **Height parity final (lineup head_top):** char1 1.632,
  char5 1.604, char7 1.606, char8 1.605, char9 1.593;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fq-qa.log`.
- Winding/normal verify har rebuild prim: FQ 117 + FQ2 45
  + FQ3 3 = 165 VERIFY lines; POS/NRM shared accessor x1
  sab touched prims par (idx shared sirf read-only),
  eye/brow/lash/wet/cap/scalp/hair/tee samet
  (logs/fq*-surgery.log). Char7 LOD2 FQ2 scalp guard skip
  (scalp pehle se proud tha).
- Godot import (×3 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v103fq-*` (111, jin mein 7
  composites), wide composites 6400×928:
  `v103fq-char78-before-final.png`,
  `v103fq-char5-before-final.png`,
  `v103fq-char1-before-final.png`,
  `v103fq-height-char9-before-final.png`,
  `v103fq-lobby-before-final.png`,
  `v103fq-rewear-before-final.png`,
  `v103fq-rewear78-before-final.png`.
  Logs `logs/fq-*.log`, `logs/fq2-*.log`, `logs/fq3-*.log`.

## Files touched (FQ scope)

- `tools/free_chars/fq_measure.py`, `fq_measure2.py`,
  `fq_glb_surgery.py`, `fq2_glb_surgery.py`,
  `fq3_glb_surgery.py`, `fq_composites.py`, `fq_qa.py`,
  `fq_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- `project/scripts/character_look.gd` sirf FQ lines: ch7
  brow bfac/drop/z-stretch, ch7 uplid lift, Char5Brow
  rang, Char7Cards/Char1MhCards alpha threshold (file ke
  baqi diff pehle unreleased rounds ke hain)
- Harness `project/scripts/dev_v103fq.gd`,
  `project/scenes/dev_v103fq.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns/char8/char9 files concurrent/pichhle rounds ke
  hain). Screenshots/reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 wedge + safed dash khatam, aankhen saaf — magar
   bald dome centre-top, forehead shard, socket shelf/
   cheek crescent baqi. Sab se zyada behtari, phir bhi door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 identity reference se door (lamba face/neck,
   ubhri aankhen); brow taqreeban ghayab; crown patch
   khatam, floating lid/lash khatam.
4. Char1 scalp slab fringe, forehead patch, chest panel,
   sleeve/arm tube + neck gap baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
