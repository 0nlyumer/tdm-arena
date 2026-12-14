# CHAR GATE DV — cap dome/spikes, wings/board/neck, identity/fringe/fin, googly/brow, hair dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–DT rounds unreleased, next release DU updater proof par held hai —
updater/lobby cloud/stamp files nahi chhuay. Guns DS/DW blender/godot
batches chal rahay thay — lambay intezar ke baad apnay heavy runs
sequential chalaye (aik waqt mein aik, har dafa process/RAM check),
OOM nahi hua. Before shots fresh `--import` ke baad; DV/DV2/DV3 har
iteration par dobara `--import` phir shots. Final evidence DV3 wali
hai. (DV1 mein Char7 slit regression aaya, DV2 mein googly wapas,
DV3 balance — teeno iterations honest record mein hain.)

## Sab se visible pehle

1. **Char8 crown dome/hair spikes:** cap **rebuild v2** — flatter
   crown plateau (top 1.978→1.960), steeper sides, front panel
   flatten, seam grooves gehre (0.020→0.038), band roll mota;
   brim curve zyada (side/front droop) phir DV2 mein upar seat;
   hair/cards cap ke andar tuck (side verts |x|>85mm: 141→10,
   sirf low sideburn). **Natija: hair spikes taqreeban gaye (chhotay
   flecks baqi), crown pehle se flat/panelled — cap ab bhi dome
   simt (gap).**
2. **Char1 wings/board/neck:** detail **rebuild v2/v3** yoke uncha/
   chaura + sleeve tubes arm axis par, Arm weights zyada (idle mein
   sleeve arm ke saath), collar crew v2 chaura base/front dip,
   shirt top raise + trapezius, neck moti (+24%) aur collar mein
   neechay close (gap khatam), arm ellipse patla (rx32/rz35mm),
   runtime forearm tube 0.036→0.0305 gol section. **Neck gap gaya,
   baazu patla — lekin sleeve ab bhi wing/tube simt float, board
   read baqi, gardan close-up mein lambi (gap, honest).**
3. **Char5 identity/fringe/side fin:** fin/cat-ear slab sakht clamp
   (hair x-max 0.154→0.115, top 1.972→1.959), fringe diagonal
   pointed edge clamp + teeth, cheek/jaw taper zyada, chin adult,
   nose bridge, brow patli/naram. **Fin bohat chhota, chehra
   pehle se tang — lekin identity reference se door, fringe ab bhi
   blunt/seedhi read, chhota fin baqi (gap).**
4. **Char7 googly/brow arch:** root-cause naapa — eye-white 35×38mm
   (ooncha>chaura), iris 16×20, brow 32mm moti arch. Almond white,
   iris/pupil chhotay, lids iris kinaron par, brow flat/patli/
   taper, eye-white/iris tint calm. DV1 slit regression → DV2
   khula → DV3 balance. **Iris/pupil wazeh, slit nahi, brow arch
   DT se kam — lekin aankhen ab bhi googly/cartoon simt (gap).**
5. **Hair dome (1/5/7/8):** clump radial displacement mazboot,
   crown flatten hard, low-edge scallop, cards seat; Char8 hair
   cap andar. **Kinara tootta hai; shell ab bhi dome/helmet simt,
   khaas Char5 laal dome (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 15mm, clear_min 0.219.
- **Lobby grip Char5:** final R 6 / L 4mm (before R6/L4),
  sway lpalm_max 8mm, clear_min 0.191.
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.604, char8 1.607, char9 1.595 (before 1.633/1.605/
  1.607/1.604/1.597 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/dv-qa.log`.
- Godot import (before + DV/DV2/DV3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dv-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89dv-char78-before-after.png`,
  `v89dv-char5-before-after.png`,
  `v89dv-char1-height-before-after.png`,
  `v89dv-char18-before-after.png`.
  Logs `logs/dv-*.log`, `dv2-*.log`, `dv3-*.log`.

## Files touched (DV scope)

- `tools/free_chars/dv_glb_surgery.py`, `dv2_…`, `dv3_…`,
  `dv_composites.py`, `dv_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1 forearm tube,
  Char7 eye-white/iris tint; file mein DI–DT ke puranay
  unreleased changes pehle se hain)
- Harness `dev_v89dv.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 spikes taqreeban gaye, crown flat; cap dome simt,
   chhotay hair flecks baqi.
2. Char1 neck gap gaya, baazu patla; sleeve wing/tube float,
   board read, gardan lambi close-up par kamzor.
3. Char5 fin chhota, chehra tang; identity reference se door,
   fringe blunt/seedhi, chhota fin baqi.
4. Char7 iris wazeh, slit nahi, brow arch kam; aankhen ab bhi
   googly/cartoon simt.
5. Hair kinara tootta lekin shell dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
