# CHAR GATE DX — cap dome/flecks, wing/board/neck, identity/fringe/fin, googly, hair dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–DV unreleased, UPDATE DU done, next release APK+content
coordinator ke paas DW ke baad held hai — updater/lobby stamp/cloud
files nahi chhuay. Guns DW blender/godot batches chal rahay thay —
har heavy run se pehle process/RAM check, sequential (aik waqt mein
aik), lambay intezar, OOM nahi hua. Before shots fresh `--import`
ke baad; DX/DX2/DX3 har iteration par dobara `--import` phir shots.
Final evidence DX3 wali hai. (DX1 mein Char7 slit/buried regression
+ Char1 bald-dome aaya, DX2 balance, DX3 chhoti safai — honest
record.)

## Sab se visible pehle

1. **Char8 dome/flecks:** cap **rebuild v3** — top 1.960→1.950,
   plateau chaura (sin^0.62), seam grooves 0.050, front panel flat;
   brim v3 chhota/tang/uncha (z max 0.168→~0.132, aankhen khuli),
   DX2 mein aur upar+chhota; hair flecks hard clamp cap ellipse ke
   andar (y>1.80 sab andar, top ≤1.932). **Natija: flecks taqreeban
   gaye, crown flat/panelled, brim aankhen nahi dhakta — cap ab bhi
   dome simt, brim kaala slab read, button halka spot baqi (gap).**
2. **Char1 wing/board/neck:** root-cause naapa — jaw ~1.80, collar
   top 1.586 = 214mm exposed neck. Detail **rebuild v4/v5** yoke
   tang (rx 0.212→0.198) + uncha trap slope, sleeve steep-down arm
   axis par patla (r 0.039–0.050) Arm weight 0.68–0.98; collar
   **trap-cone v3** top 1.680 front dip ke saath (column nahi);
   shirt top/trap raise (1.675 tak), chest curve + waist taper
   (board kam); neck compress mild (jaw anchor). **Gardan wazeh
   chhoti, sleeve wing kam — lekin board/white-slab read baqi,
   sleeve ab bhi arm se alag tube simt, gardan close-up mein ab
   bhi lambi (gap, honest).**
3. **Char5 identity/fringe/fin:** fin hard cap (side top
   1.932−slope, x lim 0.096–0.112), fringe tez diagonal sweep
   (edge 1.972→1.854) + gehre pointed teeth (34mm), cheek/jaw/
   temple taper aur, chin adult, nose bridge, socket depth, brow
   patli. **Fin bohat chhota, fringe diagonal/teeth parha jata hai,
   chehra tang — lekin identity reference se door, fringe ab bhi
   kuch blunt, laal dome baqi (gap).**
4. **Char7 googly naturalize:** white 31×28→~29×25 almond, iris
   ~11×13 round-ish, lids kinaron par, brow flat/patli/taper,
   eye-white/iris tint calm + emission 0.06→0.03. DX1 slit
   regression → DX2 khula → DX3 iris centre. **Iris/pupil wazeh,
   slit nahi, brow arch kam, googly DV se kam — lekin aankhen ab
   bhi googly/cartoon simt (gap).**
5. **Hair dome (1/5/7/8):** clump displacement mazboot, crown
   plateau hard (0.62), low-edge scallop, cards seat; Char1 cards
   top clamp phir DX2/DX3 lift/side-drop (bald dome regression
   theek), Char8 hair cap andar. **Kinara tootta hai; shell ab bhi
   dome/helmet simt, Char1 hair flat-disc simt (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (before R6/L3),
  sway lpalm_max 17mm, clear_min 0.226.
- **Lobby grip Char5:** final R 6 / L 4mm (before R6/L3),
  sway lpalm_max 14mm, clear_min 0.226.
- **Height parity:** head tops char1 1.633, char5 1.605,
  char7 1.604, char8 1.607, char9 1.596 (before 1.633/1.600/
  1.605/1.604/1.593 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/dx-qa.log`.
- Godot import (before + DX/DX2/DX3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dx-*`
  (before 46 chars + lobby5 3 [lobby1 shots prefix overwrite se
  gaye, grip log maujood], after 46 chars + 6 lobby), wide
  composites 6400: `v89dx-char78-before-after.png`,
  `v89dx-char5-before-after.png`,
  `v89dx-char1-height-before-after.png`,
  `v89dx-char18-before-after.png`.
  Logs `logs/dx-*.log`, `dx2-*.log`, `dx3-*.log`.

## Files touched (DX scope)

- `tools/free_chars/dx_glb_surgery.py`, `dx2_…`, `dx_composites.py`,
  `dx_qa.py` (nayay; DX3 chhoti inline surgery, log `dx3-surgery.log`)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 eye-white/iris tint,
  emission; file mein DI–DV ke puranay unreleased changes pehle se
  hain)
- Harness `dev_v89dx.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 flecks taqreeban gaye, crown flat, brim uncha; cap dome
   simt, brim slab read, button spot baqi.
2. Char1 gardan chhoti, wing kam; board/white-slab read, sleeve
   tube float halka, gardan ab bhi lambi close-up par.
3. Char5 fin chhota, fringe diagonal; identity reference se door,
   fringe kuch blunt, laal dome baqi.
4. Char7 iris wazeh, slit nahi, googly kam; aankhen ab bhi
   googly/cartoon simt.
5. Hair kinara tootta lekin shell dome/helmet simt; Char1 hair
   flat-disc simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
