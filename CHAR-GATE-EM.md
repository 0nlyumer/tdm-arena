# CHAR GATE EM — Char8 band/speckle, Char1 sleeve/collar/dome/W, Char5 curtain/slash, Char7 cartoon/brow/speckle

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 shipped — updater/lobby stamp/cloud files nahi
chhuay. Guns round (EN/Blender detail_guns) concurrent chala —
har heavy run se pehle process/RAM check (avail ~0.8–1.6GB),
sequential runs, OOM nahi hua. Before shots fresh `--import`
ke baad li gayen (49), EM/EM2/EM3 har iteration par fresh
import phir shots. Final evidence EM3 chars + EM3 lobby hai.
(EM1 Char5 fringe spikes + Char7 pupil ghayab, EM2/EM3 balance
— honest record.)

## Root-cause naapa (EM ki asal khoj, logs/em-measure.log)

- **Char8 band:** cap front wall z0.072–0.075 vertical
  y1.87–1.93, edge miny1.875, brow1.859 = 55mm dark band;
  brim z0.098 y1.922–1.934; head poke 34 verts z0.072;
  cards stray miny1.817 x±0.03–0.06 = forehead speckle.
- **Char1 sleeve float:** sleeve centre (0.24,1.41) vs arm
  axis y1.52@x0.25 / y1.46@x0.35 / y1.40@x0.45 — sleeve
  110mm arm axis se NEECHAY, r46–68mm vs arm r~26mm.
  Collar front top1.697 x±0.100, shirt tint 0.35 = kaala V.
  Scalp front z0.037@y1.95 / 0.051@y1.98 vs head
  0.107/0.109 = 55mm buried dome patch; hair side strands
  miny1.865 x±0.03–0.06 = W slash; centre cards z<0.
- **Char5 curtain:** fringe edge 1.89–1.90 lekin dips
  1.849/1.859 x−0.045/−0.015 aankh par; scalp z0.087@y1.86
  = head z0.087, hair z0.052 buried = skin triangle poke;
  cards sheet fringe se proud = slash card.
- **Char7 cartoon:** pupil z0.151 vs iris0.141 = 10mm proud
  dot; brow arc inner1.871 outer1.858 slope13mm, runtime
  bfac1.50 slope ~19mm banata tha = slash; hair z0.044@y1.86
  vs head0.136 buried 90mm, cards stray miny1.816 = speckle.
- Har rebuild prim winding/normal verify: brim v11 top
  +0.889 / underside −0.919, detail v13–v15 front +0.953z,
  collar v11/v12 front +0.26z print `logs/em*-surgery.log`.

## Sab se visible pehle

1. **Char8 band/speckle:** brim **rebuild v11** tip z0.098→
   0.092, tilt-up, tang; cap front edge slope (upar+peechay),
   forehead tuck, cards/hair stray sink, cap tint 0.86→0.92,
   runtime brim drop 5→3mm. **Natija: band wazeh patla/halka,
   forehead saaf — halki speckle dots temple par baqi (gap).**
2. **Char1 sleeve/collar:** detail **v13–v15** sleeve arm
   axis par (p0 0.10/1.60 → p1 0.315/1.405, r60→41mm,
   arm weights 0.92–1.0), collar **v11/v12** tang/scoop
   (top1.689), shirt tint 0.35→0.42. **Collar V halka/chhota
   — sleeve idle pose mein ab bhi arm se alag diagonal
   detached (gap, honest; bind axis vs idle bone rotation).**
3. **Char1 dome/W:** scalp head curve +6mm par push, hair
   W strands lift phir teeth scalp peechay sink, side cards
   lift. **Dome patch chhota/gahra — scalp arc band + W
   zigzag close-up par baqi (gap).**
4. **Char5 curtain/slash:** fringe dips lift (EM1 spikes,
   EM2 sheet wapas smooth, EM3 uniform +9mm), hair sheet
   aagay, cards sink, scalp sink undo+forward, jaw/temple
   taper halka. **Slash triangle gaya, skin patch chhota —
   curtain ab bhi aankhon par, identity reference se door
   (gap, honest).**
5. **Char7 cartoon/brow/speckle:** pupil sink/shrink phir
   EM2 wapas forward (chhota saaf dot), iris sink, white
   height kam, lids balance, brow arc baked flat + runtime
   bfac1.50→1.10, hairline head curve par push, stray cards
   lift, centre cards sink. **Pupil dot chhota, hairline
   speckle kam — cartoon slit-crescent, brow arc slash,
   centre triangle + bald dome baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** before R6/L3 → final R6/L4mm,
  sway lpalm_max14mm, clear_min0.217.
- **Lobby grip Char5:** before R6/L3 → final R6/L3mm,
  sway lpalm_max16mm, clear_min0.222.
- **Height parity:** head tops char1 1.633, char5 1.601,
  char7 1.604, char8 1.605, char9 1.595; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/em-qa.log`.
- Godot import (before/EM/EM2/EM3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89em-*`
  (before 49, after 49), wide composites 6400:
  `v89em-char78-before-after.png`,
  `v89em-char5-before-after.png`,
  `v89em-char1-height-before-after.png`,
  `v89em-char18-before-after.png`.
  Logs `logs/em-*.log`, `em2-*.log`, `em3-*.log`.

## Files touched (EM scope)

- `tools/free_chars/em_measure.py`, `em_glb_surgery.py`,
  `em2_glb_surgery.py`, `em3_glb_surgery.py`,
  `em_composites.py`, `em_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1Shirt/Char8Cap
  tint, Char7 brow bfac, Char8 brim runtime drop)
- Harness `project/scripts/dev_v89em.gd`,
  `project/scenes/dev_v89em.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 band patla/halka, forehead saaf; temple speckle
   dots baqi.
2. Char1 collar V halka; sleeve idle pose mein detached
   diagonal, scalp arc + W zigzag baqi.
3. Char5 slash triangle gaya; curtain aankhon par,
   identity reference se door.
4. Char7 pupil dot chhota; cartoon slit-crescent, brow
   slash, centre triangle, bald dome baqi.
5. Hair shell dome/helmet simt Char1/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
