# CHAR GATE EG — brim underside slab/jagged, board/flap/sleeve/neck, identity/fringe dome, cartoon crescent pupil, hair dome/scalp-band

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–EE unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns EF/EH blender/godot batches chal rahay
thay — har heavy run se pehle process/RAM check, lambay sequential
intezar (avail ~0.3–1.1GB), OOM nahi hua. Before shots fresh
`--import` ke baad; EG/EG2 har iteration par dobara `--import`
phir shots. Final evidence EG2 chars + EG lobby wali hai. (EG1 mein
Char8 diamond poke + Char1 flap baqi, EG2 balance — honest record.)

## Root-cause naapa (EG ki asal khoj)

- **Char1Collar x±0.155 y1.480–1.764** trap-cone SKIRT chest par
  thi — board/flap ki asal jad yahi, detail nahi.
- **Char1Body prim6 nmean y −0.357 WINDING INVERTED** (prim0
  +0.089), x±0.176 detail rx0.166 se chaura. Flip ke baad +0.354.
- Char1 head y1.810+ vs collar top1.764/skin1.733 = neck gap.
- Char8Brim x±0.078 z0.016–0.134 (118mm lamba slab), EE3
  laplacian se kinara jagged.
- Char7 white 24×21, iris 14×15, pupil 6×7 clear; uplid white
  top se 14mm, lolid 13mm door = crescent exposed; brow uplid
  wali y par pale patch.
- Char5 fringe miny left1.931 centre/right1.810 seedhi blunt,
  front shell vertical face.
- Har rebuild prim winding/normal verify: brim top +0.789 /
  underside −0.811, detail +0.11, collar ring +0.274, prim6
  −0.357→+0.354 print `logs/eg-surgery.log`.

## Sab se visible pehle

1. **Char8 brim underside slab/jagged:** brim **rebuild v8**
   chhota (z tip 0.134→0.118, EG2 tilt-up/shorten aur), tang
   (±0.078→±0.072), kinara thickness taper, cols 37→49 smooth,
   koi laplacian nahi, underside halka panel UV, cap tint
   0.64→0.68. **Natija: kinara smooth, slab band patla — underside
   ab bhi kaala band simt, chhota diamond poke baqi (gap).**
2. **Char1 board/flap/sleeve/neck:** collar **ring v8** sirf gardan
   (x±0.155→±0.109, ymin1.480→1.585, EG2 +0.014 upar); detail
   **v10** 7 rings asym folds, sleeve kandhay se jurra (EG2
   andar/upar); prim6 **winding flip** + andar clamp, prim0 EG2
   andar/top neechay; neck head neechay extend (EG+EG2); shirt
   tint 0.26→0.29. **Layered flap wazeh kam, gardan skin nazar —
   board/flap read halka baqi, sleeve tube float halka, kaala
   collar band/neck gap close-up par baqi (gap).**
3. **Char5 identity/fringe dome:** cheek/jaw/temple/chin taper
   halka aur, nose/socket; fringe slant peechay + teeth gehre
   varied + diagonal sweep zor (EG+EG2), cards clamp. **Fringe
   kinara halka tootta — identity reference se door, fringe ab
   bhi blunt/dome (gap).**
4. **Char7 cartoon crescent pupil clear:** lids eye edge par wapas
   (uplid −11−4mm, lolid +9+6mm), white almond tang (sy 0.80×0.82),
   pupil 1.12× clear barqarar, brow uplid se alag upar, white tint
   0.52→0.48. **Crescent wazeh chhota, pupil saaf dot, slit nahi —
   aankhen ab bhi cartoon simt, lower crescent baqi (gap).**
5. **Hair dome/scalp-band (1/5/7/8):** clump/crown/side-fall/
   scallop halka (amp 0.35–0.4), Char1 scalp andar + hairline
   teeth/upar (EG2), Char5 fin/slant, Char7 fin clamp, Char8 cap
   andar tuck/scallop. **Dome kinara tootta hai — shell ab bhi
   dome/helmet simt, Char1 forehead/scalp-band + brow slash wazeh
   (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (before R6/L4),
  sway lpalm_max 9mm, clear_min 0.190 (before 0.214 — sway
  sampling variance, grip barqarar).
- **Lobby grip Char5:** final R 6 / L 4mm (before R6/L4),
  sway lpalm_max 9mm, clear_min 0.217 (before 0.223).
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.606, char8 1.602, char9 1.595 (before 1.633/1.604/
  1.607/1.603/1.595 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/eg-qa.log`.
- Godot import (before + EG/EG2) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89eg-*`
  (before 46 chars + 3 lobby, after 46 chars + 3 lobby; lobby1/5
  grip logs alag), wide composites 6400:
  `v89eg-char78-before-after.png`,
  `v89eg-char5-before-after.png`,
  `v89eg-char1-height-before-after.png`,
  `v89eg-char18-before-after.png`.
  Logs `logs/eg-*.log`, `eg2-*.log`.

## Files touched (EG scope)

- `tools/free_chars/eg_measure.py`, `eg_glb_surgery.py`,
  `eg2_glb_surgery.py`, `eg_composites.py`, `eg_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1Shirt/Char7EyeWhite/
  Char8Cap tint; file mein DI–EE ke puranay unreleased changes
  pehle se hain)
- Harness `project/scripts/dev_v89eg.gd`,
  `project/scenes/dev_v89eg.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 brim chhota/smooth kinara; underside kaala band halka
   baqi, diamond poke baqi.
2. Char1 flap layers kam, gardan skin nazar; board/flap halka,
   sleeve float halka, kaala collar band/neck gap baqi.
3. Char5 fringe kinara halka tootta; identity reference se door,
   fringe blunt/dome baqi.
4. Char7 crescent chhota, pupil wazeh, slit nahi; aankhen
   cartoon simt baqi.
5. Hair dome kinara tootta; shell dome/helmet simt, Char1
   forehead/scalp-band + brow slash wazeh.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
