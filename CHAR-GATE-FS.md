# CHAR GATE FS — Char7 bald dome/shard, Char5 brow band, Char1 patch

**Gate NOT met. 100% ya near-100% ka dawa nahi — composite
reference se wazeh mukhtalif hai.** No commit, no release, no
version.json/version bump (version files untouched). Live APK
v5.11.0/code61 + Content v15 — updater/lobby stamp/cloud
nahi chhuay. Heavy runs FR/FT guns ke saath sequential:
guns Godot chaltay hue sirf halki GLB measurement/surgery,
import/shots un ke khatam honay ke baad (process/RAM check
har heavy batch se pehle). Fresh `--import` har GLB rebuild
ke baad shots se pehle (×2 pass). Before shots FQ final
state hain (v103fq-final → v104fs-before copy, 52).

## Root-cause naapa (logs/fs-measure*.log, FQ final state)

- **Char7 bald dome/shard/shelf (sab se kamzor tha):** head
  ymax1.951 > scalp1.943 > cards1.938 > hair shell1.920;
  centre x-bins mein head top hair layers se 3–8mm oopar =
  sar baalon ke andar se bahar nikla hua, sirf gap nahi.
  Shard = sparse scalp (zone n26) y1.87–90 z0.092–103,
  head plane wahan z0.064–119 — hair mass ke neechay akelay
  triangles. Socket shelf ring d14–28 zmed0.144–145, cheek
  y1.81–83 zmax0.147–151 ≈ cornea0.154 plane = crescent
  roshni. FS: head top centre down graded, hair/scalp/cards
  top up, scalp shard sink14, fringe slab sink6, shelf
  lower ring + cheek sink, LoLid sink; Cards alpha
  0.38→0.32. Eye/brow/uplid nahi chhuay. **Final: bald
  dome zyada tar dhaka (chhoti skin slivers baqi), forehead
  shard khatam, aankhen saaf dobara nahi dhaki, socket
  crescent halka baqi, hair slab/spike kinare baqi.**
  Note: fs3 guard ki wajah se Char7/Char1 pass3 do dafa
  laga (head top/shelf/panel kul dugna graded) — shot mein
  nuqsan nazar nahi aaya, lekin record mein hai.
- **Char8 arc slit — barqarar khatam:** brim zmax0.066 <
  cap0.072 (y1.93), final shot cap saaf, arc nahi. FS mein
  Char8 geometry nahi chhui. Navy muted cap + lamba face
  baqi.
- **Char5 brow absent + ubhri aankhen + lamba face/neck:**
  (1) Brow prim asal mein **1D centreline ribbon** tha —
  90 verts, per-bin thickness 0–6mm, UV v rows 0/0.5/1
  magar positions collapsed, z0.092–096 flat, forehead
  plane se 14–33mm proud, front_nz0.044. FS: z target
  forehead+~6, UV v se band ±3.75mm taper ends khola,
  normals front override (front_nz0.969). **Brow ab wazeh
  dark band hai.** (2) Eye zmax0.085 vs socket ring
  zmed0.050–059 = 26–35mm proud; eye stack sink kul15,
  xy0.94, lid/lash sink10, socket ring +4 — aankhen kam
  ubhri, ab bhi gol/chhoti. (3) Neck: shirt top1.570,
  chin ~1.66, mouth1.714, eye1.766, crown1.888; compress
  (chin −6), shirt/straps/necklace up — **lamba face/neck
  identity gap baqi, reference se door.**
- **Char1 patch/M-fringe/slab/panel/sleeve/neck:** head
  centre z0.106–109 (y1.95–98) vs hair left zmax0.086–096,
  cards front sirf left strip z0.098, scalp spike
  ymin1.946 centre = hair layers forehead plane ke peeche
  buried. FS: hair/scalp/cards front-left/centre proud
  graded, spike/M-tip level, head top centre down,
  Cards alpha 0.40→0.34. Tee panel verts z0.052–068
  y1.41–62 sink graded; sleeve end ring shrink + in;
  collar up12/narrow0.94 (top1.707→1.719). **Patch chhota
  hua, M fringe, slab, chest panel, sleeve/arm tube, neck
  gap sab baqi.**
- **Hair dome Char1/5/7:** Char7 dome cover behtar, Char1
  top coverage behtar magar patch baqi, Char5 fringe slab
  sink — dome/helmet simt teeno par baqi.
- **Flipped prims final:** eye/brow/lash/wet/scalp/hair/
  tee/cap keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4
  MhCards (+LOD2 Char3Cap) negative hain — FS ne nahi
  chhuay (logs/fs-measure-final2.log).

## Verify / metrics

- **Lobby grip Char1:** final R6/L4mm, sway lpalm_max25mm,
  clear_min0.221 (FQ 0.206 — pose variance, grip geometry
  nahi chhui).
- **Lobby grip Char5:** final R6/L5mm, sway lpalm_max8mm,
  clear_min0.226 (FQ 0.220 — variance).
- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.604, char7 1.607, char8 1.602, char9 1.594;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify; material count barqarar
  (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/fs-qa.log`.
- Winding/normal verify har rebuild prim: FS 105 + FS2 15
  + FS3 30 + FS3b 74 = 224 VERIFY lines; POS/NRM shared
  accessor x1 sab touched prims par (idx shared sirf
  read-only), eye/brow/lash/wet/cap/scalp/hair/tee samet
  (logs/fs*-surgery.log).
- Godot import (×2 pass) + chars + lobby1/5 har dafa
  exit 0, script error 0.
- Evidence: shots `screenshots/v104fs-*` (160, jin mein 7
  final composites + 3 after1), wide composites 6400×928:
  `v104fs-char78-before-final.png`,
  `v104fs-char5-before-final.png`,
  `v104fs-char1-before-final.png`,
  `v104fs-height-char9-before-final.png`,
  `v104fs-lobby-before-final.png`,
  `v104fs-rewear-before-final.png`,
  `v104fs-rewear78-before-final.png`.
  Logs `logs/fs-*.log`, `logs/fs2-*.log`, `logs/fs3*.log`.

## Files touched (FS scope)

- `tools/free_chars/fs_measure.py`, `fs_measure2.py`,
  `fs_glb_surgery.py`, `fs2_glb_surgery.py`,
  `fs3_glb_surgery.py`, `fs_composites.py`, `fs_qa.py`,
  `fs_measure_final.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- `project/scripts/character_look.gd` sirf FS lines:
  Char7Cards alpha 0.38→0.32, Char1MhCards alpha
  0.40→0.34 (file ke baqi diff pehle unreleased rounds
  ke hain)
- Harness `project/scripts/dev_v104fs.gd`,
  `project/scenes/dev_v104fs.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns/char8/char9 files concurrent/pichhle rounds ke
  hain). Screenshots/reference/audits staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char7 bald dome zyada tar dhaka, shard khatam, aankhen
   saaf — magar skin slivers, socket crescent aur hair
   slab/spike kinare baqi. Sab se zyada behtari, phir bhi
   door.
2. Char8 arc slit barqarar khatam; navy muted cap + lamba
   face baqi.
3. Char5 brow band ban gaya, aankhen kam ubhri — magar
   lamba face/neck identity reference se door.
4. Char1 patch chhota hua; M fringe, slab, chest panel,
   sleeve/arm tube + neck gap baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
