# CHAR GATE EO — Char8 speckle, Char1 sleeve axis/dome/W, Char5 curtain, Char7 cartoon/brow

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 shipped — updater/lobby stamp/cloud files nahi
chhuay. Guns round concurrent Blender chala — har heavy run se
pehle process/RAM check (avail ~1.2–2.1GB), sequential runs,
OOM nahi hua. Before shots fresh `--import` ke baad (49),
EO/EO2/EO3 har iteration fresh import phir shots. Final
evidence EO3 chars + EO lobby hai. (EO1 Char5 curtain na hila
+ Char7 pupil ghayab, EO2 pupil kaalay golay + shoulder handle,
EO3 balance — honest record.)

## Root-cause naapa (EO ki asal khoj, logs/eo-measure.log)

- **Char8 speckle:** hair temple low verts y1.869–1.880
  x±0.049–0.071, cap edge x±0.06 par 1.870 — hair cap edge ke
  bilkul neeche poke = speckle row. Cards/scalp proud nahi.
- **Char1 sleeve detached:** bind LeftArm (0.225,1.684) →
  ForeArm (0.396,1.469); EM sleeve end (0.315,1.405) arm axis
  se **106mm off-orbit** — har pose mein alag diagonal.
  Scalp front z0.040@y1.92 vs head 0.127 = 87mm buried,
  hair teeth dips y1.866/1.878 = W zigzag + dome arc.
- **Char5 curtain:** asal sheet **Scalp** prim hai (frontminy
  1.78, Char5Hair mat), Hair/Cards edge 1.90+ tha — EO/EO2
  Hair lift/compress se curtain na hila. Scalp top sink se
  head patch (ymax1.955) khul gaya, patch bara hua.
- **Char7 cartoon:** head socket bulge z0.143@eye, iris
  0.138/pupil 0.147 — pupil sirf 4mm proud dot, sink par
  poora ghayab. Brow runtime z0.129 vs head front 0.136 =
  buried, sirf arc sliver; brow-eye gap 34mm. Centre
  triangle geometry/texture/vertex-colour mein nahi mila.
- Har rebuild prim winding/normal verify: detail v16–v18
  front +0.953–0.964z, pupil +0.991z, logs/eo*-surgery.log.

## Sab se visible pehle

1. **Char8 speckle:** hair/cards temple low verts cap ke
   neeche lift (1.898 line), scalp temple sink; brow thick
   runtime 0.76→0.95. **Natija: temple speckle saaf, brow
   moti — halka dark nishan right temple par baqi (gap).**
2. **Char1 sleeve:** detail **v16–v18** sleeve rings arm
   bone axis par + manual shoulder bridge centres, torso
   top chaura. **Sleeve ab arm par hai, diagonal detached
   khatam — shoulder bridge strap gap idle pose mein baqi
   (gap, honest).**
3. **Char1 dome/W:** scalp/hair front head curve +4/8mm
   push, W teeth full lift 1.952 + sink. **Dome patch
   chhota — scalp arc band + W zigzag close-up par baqi
   (gap).**
4. **Char5 curtain:** Hair/Cards/Scalp fringe edge line
   1.910 par compress, scalp top wapas raise. **Curtain
   utha, aankhen/forehead nazar — fringe teeth spikes +
   scalp top skin patch baqi, identity door (gap).**
5. **Char7 cartoon/brow:** eye white khula (y×1.35), socket
   bulge sink, pupil shrink/sink balance, lids alag, brow
   runtime drop −0.018/bfac1.45/z+8mm, cards stray sink,
   hair dome front cover. **Pupil dot wapas lekin kaala
   gola numayan — cartoon slit-crescent, brow pale arc,
   centre triangle, bald dome baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** before R6/L3 clear0.219 → final
  R6/L4mm, sway lpalm_max17mm, clear_min0.224.
- **Lobby grip Char5:** before R6/L3 clear0.219 → final
  R6/L5mm, sway lpalm_max16mm, clear_min0.220.
- **Height parity:** head tops char1 1.632, char5 1.602,
  char7 1.604, char8 1.603, char9 1.593; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/eo-qa.log`.
- Godot import (before/EO/EO2/EO3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89eo-*`
  (before 49, after 49), wide composites 6400:
  `v89eo-char78-before-after.png`,
  `v89eo-char5-before-after.png`,
  `v89eo-char1-height-before-after.png`,
  `v89eo-char18-before-after.png`.
  Logs `logs/eo-*.log`, `eo2-*.log`, `eo3-*.log`.

## Files touched (EO scope)

- `tools/free_chars/eo_measure.py`, `eo_glb_surgery.py`,
  `eo2_glb_surgery.py`, `eo3_glb_surgery.py`,
  `eo_composites.py`, `eo_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 brow
  drop/bfac/z, Char8 brow thick)
- Harness `project/scripts/dev_v89eo.gd`,
  `project/scenes/dev_v89eo.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char8 temple speckle saaf; halka dark nishan baqi,
   aankhen ab bhi bari/cartoon.
2. Char1 sleeve arm par; shoulder strap gap, scalp arc +
   W zigzag baqi.
3. Char5 curtain utha; fringe teeth spikes, scalp skin
   patch, identity reference se door.
4. Char7 pupil kaala gola; cartoon slit-crescent, brow
   pale arc, centre triangle, bald dome baqi.
5. Hair shell dome/helmet simt Char1/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
