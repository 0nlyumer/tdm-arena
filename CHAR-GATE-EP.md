# CHAR GATE EP — Char7 triangle/pupil, Char8 eye/temple, Char5 teeth, Char1 sleeve blade

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Guns round concurrent Blender chala — har heavy run se pehle
process/RAM check (avail ~1.2–1.8GB), sequential runs, OOM
nahi hua. Before shots fresh `--import` ke baad, EP/EP2/EP3
har iteration fresh import phir shots. Final evidence EP3
chars + EP lobby hai.

## Root-cause naapa (logs/ep-measure.log)

- **Char7 centre triangle:** Scalp front centre strip
  y1.778–1.893 z0.024–0.106 — scalp sheet glabella par head
  se poke. Hair xmax 0.105 vs head xmax 0.124 = bald dome
  sides. Iris 15×16mm, pupil 6×7mm, lids eye se alag
  (UpLid 1.853+, LoLid 1.828−) = slit-crescent + kaala gola.
- **Char8:** runtime eye_s **1.30** cartoon ki asal wajah;
  PupilL winding ulta tha (normal −0.999z, teeno LOD).
  Temple low hair verts cap edge ke neeche baqi thay.
- **Char5:** fringe teeth Hair/Cards front spikes 1.90 line
  ke neeche; scalp top skin patch front-top centre par.
- **Char1 sleeve blade:** bridge rings spine/shoulder weight
  idle pose mein diagonal blade bante thay (face shot mein
  saaf). Scalp front z0.088 vs head 0.107@1.95 buried;
  EP scalp push ne arc band bara kiya, EP2 sink se wapas.
- Har rebuild prim winding/normal verify: detail v19/v20
  front +0.958–0.966z, pupil/iris +0.95–1.0z,
  logs/ep*-surgery.log, ep-pupil-winding.log.

## Sab se visible pehle

1. **Char7:** scalp front sink/lift, hair/cards/temple
   widen ×1.11 upper, front edge −10mm, iris ×0.72,
   pupil ×0.75 sink, EyeWhite ×0.92/0.85, UpLid −7mm,
   LoLid +5mm, brow z+7mm, UpLid tint gehra.
   **Centre triangle khatam, pupil chhota, pale arc kam —
   cartoon slit-crescent + bald dome baqi (gap).**
2. **Char8:** eye_s 1.30→1.14 runtime, iris ×0.85,
   pupil ×0.88, PupilL winding flip (−0.999→+0.999z),
   temple lift 1.898 line + sink. **Aankhen chhoti,
   temple nishan kam — ring cartoon baqi (gap).**
3. **Char5:** Hair/Cards/Scalp fringe 1.908→1.918 line
   compress + sink, top-front cover, iris ×0.80.
   **Teeth kam lekin spikes + scalp skin patch baqi,
   identity door (gap).**
4. **Char1:** detail v19→v20 axis rings → EP3 short bridge
   (wa 0.55→0.95, r0.068), scalp sink, W teeth sink.
   **Blade khatam lekin shoulder gap/sleeve tube alag
   nazar, scalp arc + W close-up baqi (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** EP before R6/L3 clear0.216 →
  final R6/L3mm, sway lpalm_max12mm, clear_min0.221.
- **Lobby grip Char5:** EP before R6/L4 clear0.186 →
  final R6/L2mm, sway lpalm_max13mm, clear_min0.229.
  (EO se farq concurrent guns viper tabdeeli lagti hai;
  EP before→after behtar, clipping nahi barha.)
- **Height parity:** head tops char1 1.632, char5 1.604,
  char7 1.604, char8 1.605, char9 1.597; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  verify (before+after); material naam barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50
  clips, Char7/8/9 2 clips barqarar. QA `logs/ep-qa.log`.
- Godot import (before/EP/EP2/EP3) + chars + lobby1/5
  runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v90ep-*`
  (104), wide composites 6400:
  `v90ep-char78-before-after.png`,
  `v90ep-char5-before-after.png`,
  `v90ep-char1-height-before-after.png`,
  `v90ep-char18-before-after.png`.
  Logs `logs/ep-*.log`, `ep2-*.log`, `ep3-*.log`.

## Files touched (EP scope)

- `tools/free_chars/ep_measure.py`, `ep_glb_surgery.py`,
  `ep_pupil_winding.py`, `ep2_glb_surgery.py`,
  `ep3_glb_surgery.py`, `ep_composites.py`, `ep_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char8 eye_s,
  Char7 UpLid tint)
- Harness `project/scripts/dev_v90ep.gd`,
  `project/scenes/dev_v90ep.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 triangle khatam; cartoon slit-crescent, brow
   arc, bald dome baqi.
2. Char8 aankhen chhoti; ring cartoon baqi.
3. Char5 teeth kam; spikes, scalp skin patch, identity
   reference se door.
4. Char1 blade khatam; shoulder gap, scalp arc + W
   zigzag baqi.
5. Hair shell dome/helmet simt Char1/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
