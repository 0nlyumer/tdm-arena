# CHAR GATE EI — Char8 underside band/diamond, Char1 board/flap/sleeve/neck band, Char5 identity/fringe dome, Char7 cartoon crescent pupil, hair dome/scalp-band/brow slash

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–EG unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns EH godot batches chal rahay thay — har
heavy run se pehle process/RAM check, sequential intezar
(avail ~0.9–1.7GB), OOM nahi hua. Before shots fresh `--import`
ke baad; EI/EI2/EI3 har iteration par dobara `--import` phir
shots. Final evidence EI3 chars + EI lobby wali hai. (EI1 mein
Char5 fringe zyada utha/bald + Char7 pupil dot ghayab, EI2
balance, EI3 fringe wapas koshish — honest record, fringe phir
bhi wapas nahi aaya.)

## Root-cause naapa (EI ki asal khoj)

- **Char8 diamond:** Head forehead verts |x|<0.035,
  y1.855–1.932, z0.028–0.081 brim (y1.880–1.923) se poke.
  Underside band texture nahi — `dt_cap8.png` uniform ~0.35,
  band underside shading hai.
- **Char1 flap:** TEEN shirt layers overlap — Detail
  y1.350–1.656, Body prim0 x±0.119 y1.085–1.717, prim6
  x±0.172 y0.996–1.729; kinare alag y par = horizontal flap
  bands. Collar x±0.109 y1.599–1.797 kaala cone.
- **Char1 brow slash:** cards z max 0.129, aankhen z0.105 se
  aage; brow y1.955–1.972 z0.098–0.114 proud; scalp z0.064.
- **Char7 cartoon:** white 22×14mm slit-height, iris 13×13,
  pupil 7×8 z0.151 (iris 0.143 se 8mm proud), brow 7mm line.
- **Char5 fringe:** hair miny left1.879–1.959 centre1.793
  right1.803–1.826 seedhi blunt; scalp z0.070 hair z0.017 se
  aage = scalp-band.
- Har rebuild prim winding/normal verify: brim v9 top +0.839 /
  underside −0.863, detail v11 +0.121, collar v9 +0.275,
  prim6 +0.339, prim0 +0.091 print `logs/ei-surgery.log`.

## Sab se visible pehle

1. **Char8 underside band/diamond:** brim **rebuild v9** root
   uncha, tip chhota (z0.112), side curve halka, underside UV
   halka panel; forehead/hair/cards brim zone se tuck; EI2 tip
   tilt-up aur; cap tint 0.68→0.72. **Natija: diamond poke
   gaya — underside band patla/utha lekin ab bhi kaala (gap).**
2. **Char1 board/flap/sleeve/neck band:** detail **v11** 11
   rings smooth, folds halke, hem groove khatam, sleeve
   kandhay se jurra; prim0+prim6 detail profile ke **andar**
   clamp (flap jad); collar **v9** tang/neechay/UV mid, EI2/EI3
   top aur neechay; hem down + sleeve join EI2; neck extend.
   **Flap layers wazeh kam, sleeve jurra — board read halka
   baqi, sleeve float halka, kaala collar band close-up par
   baqi (gap).**
3. **Char5 identity/fringe dome:** cheek/jaw/temple/chin taper
   halka, nose/socket; fringe teeth gehre + strand z; scalp
   andar shrink. **EI1 mein fringe zyada utha, EI2/EI3 wapas
   koshish ke bawajood forehead bald/dome — identity reference
   se door, fringe ab blunt se bald simt (gap, honest —
   regression record).**
4. **Char7 cartoon crescent pupil clear:** white uncha
   (sy1.28, 14→17mm), iris bara, pupil sink phir EI2 forward
   wapas (z0.150, clear dot barqarar), lids naye edge par,
   brow moti/neechay phir balance, white tint 0.48→0.55.
   **Crescent halka chhota, pupil saaf dot, slit nahi —
   aankhen ab bhi cartoon simt, hairline speckle naya (gap).**
5. **Hair dome/scalp-band/brow slash (1/5/7/8):** scalp shrink
   andar (1/5/7/8), Char1 cards aankh se peechay + brow sink/
   patla, clump/crown/side-fall/scallop halka (amp 0.30),
   Char7 temple clamp + cards peechay EI3. **Brow slash wazeh
   kam, scalp-band halka — shell ab bhi dome/helmet simt,
   Char1 forehead bald/band + Char7 hairline speckle (gap).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 9mm, clear_min 0.215 (before 0.223).
- **Lobby grip Char5:** final R 6 / L 4mm (before R6/L2 — pose
  sampling variance), sway lpalm_max 8mm, clear_min 0.223
  (before 0.219).
- **Height parity:** head tops char1 1.632, char5 1.602,
  char7 1.606, char8 1.603, char9 1.594 (before 1.634/1.602/
  1.606/1.606/1.599 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/ei-qa.log`.
- Godot import (before + EI/EI2/EI3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89ei-*`
  (before 46 chars + 3 lobby, after 46 chars + 3 lobby; lobby1/5
  grip logs alag), wide composites 6400:
  `v89ei-char78-before-after.png`,
  `v89ei-char5-before-after.png`,
  `v89ei-char1-height-before-after.png`,
  `v89ei-char18-before-after.png`.
  Logs `logs/ei-*.log`, `ei2-*.log`, `ei3-*.log`.

## Files touched (EI scope)

- `tools/free_chars/ei_measure.py`, `ei_glb_surgery.py`,
  `ei2_glb_surgery.py`, `ei3_glb_surgery.py`,
  `ei_composites.py`, `ei_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7EyeWhite/Char8Cap
  tint; file mein DI–EG ke puranay unreleased changes pehle
  se hain)
- Harness `project/scripts/dev_v89ei.gd`,
  `project/scenes/dev_v89ei.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 diamond gaya, brim chhota/utha; underside kaala
   band halka baqi.
2. Char1 flap layers kam, sleeve jurra; board halka, sleeve
   float halka, kaala collar band/neck close-up par baqi.
3. Char5 identity reference se door; fringe EI1 ke baad
   bald/dome — blunt se badtar simt, wapas lana baqi.
4. Char7 crescent chhota, pupil wazeh, slit nahi; aankhen
   cartoon simt, hairline speckle baqi.
5. Hair dome kinara tootta; shell dome/helmet simt, Char1
   forehead/scalp-band halka baqi, brow slash kam.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
