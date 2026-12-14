# CHAR GATE DZ — cap dome/brim slab/button, board/slab/tube/neck, identity/fringe/red dome/fin, googly, hair dome/flat-disc

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–DX unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns DY blender/godot batches chal rahay thay —
har heavy run se pehle process/RAM check, lambay intezar, OOM nahi
hua. Before shots fresh `--import` ke baad; DZ/DZ2/DZ3/DZ4 har
iteration par dobara `--import` phir shots. Final evidence DZ4
chars + DZ3 lobby wali hai. (DZ1 mein Char7 iris buried + Char1
bald scalp + Char8 cream spot barha, DZ2/DZ3 balance, DZ4 hair
crown curve — honest record.)

## Sab se visible pehle

1. **Char8 dome/brim slab/button:** cap **rebuild v4** — top
   1.950→1.944 phir DZ2 lift (cream spot root-cause naapa: button
   nahi, **scalp tha** — head top 1.953 > cap top, cap top ab
   ~1.962 plateau ke saath), plateau chaura (sin^0.52), seam
   grooves 0.070 + stitch groove, button disc khatam; brim v4
   chhota/tang/uncha (z max 0.132→~0.116, width 0.132→0.120,
   side droop tez, patla). **Natija: cream spot gaya, brim
   aankhen nahi dhakta, crown flat/panelled — cap ab bhi dome
   simt, brim kaala slab read halka baqi (gap).**
2. **Char1 board/slab/tube/neck:** detail **rebuild v6** chest
   pec curve + fold grooves + waist taper + hem groove, sleeve
   patla/chhota/steep arm axis par (Arm weight 0.70–0.98);
   collar **trap-cone v4** top 1.695 front/side dip; shirt top/
   trap raise; neck compress aur + tang; TeeWhite tint calm.
   **Sleeve wing kam, collar uncha — lekin board/white-slab read
   wazeh baqi, sleeve tube float halka, gardan close-up mein ab
   bhi lambi (gap, honest).**
3. **Char5 identity/fringe/red dome/fin:** fin hard clamp
   (hair/cards x 0.132→~0.102, front-right slab peechay+upar),
   fringe diagonal edge clamp + teeth, cheek/jaw/temple taper,
   chin/nose/socket/brow; red dome material desat (hair/cards
   tint g/b boost — laal ab brown-auburn). **Fin gaya, laal dome
   gaya, fringe halka diagonal — lekin identity reference se
   door, fringe ab bhi blunt/bowl read (gap).**
4. **Char7 googly naturalize:** root-cause naapa — eye assembly
   face se ~14mm proud (googly disc), brow 20mm moti eye top
   chhooti thi. Eye sink net ~5mm, white almond ~27×22, iris/
   pupil baray, lids khulay (DZ1 buried → DZ2/DZ3 wapas), brow
   patli (~14mm)/unchi, eye-white tint calm. **Googly disc gaya,
   pupil wazeh, slit nahi — lekin iris ring halka, aankhen ab
   bhi cartoon simt, lower-lid line baqi (gap).**
5. **Hair dome/flat-disc (1/5/7/8):** clump displacement, crown
   plateau, side fall, low-edge scallop; Char1 cards tang
   (x ±0.136→~±0.11), hairline neechay, crown parabola curve,
   alpha thresholds balance (DZ1 bald → DZ4 cover); Char8 hair
   cap andar. **Kinara tootta hai, scalp spot gaya — shell ab
   bhi dome/helmet simt, Char1 hair board/flat-top simt (gap,
   honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (before R6/L3),
  sway lpalm_max 13mm, clear_min 0.223.
- **Lobby grip Char5:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 9mm, clear_min 0.222.
- **Height parity:** head tops char1 1.632, char5 1.606,
  char7 1.604, char8 1.604, char9 1.595 (before 1.633/1.601/
  1.607/1.606/1.595 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/dz-qa.log`.
- Godot import (before + DZ/DZ2/DZ3/DZ4) + chars + lobby1/5
  runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dz-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89dz-char78-before-after.png`,
  `v89dz-char5-before-after.png`,
  `v89dz-char1-height-before-after.png`,
  `v89dz-char18-before-after.png`.
  Logs `logs/dz-*.log`, `dz2-*.log`, `dz3-*.log`, `dz4-*.log`.

## Files touched (DZ scope)

- `tools/free_chars/dz_glb_surgery.py`, `dz2_…`, `dz3_…`,
  `dz4_…`, `dz_composites.py`, `dz_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char5 hair desat,
  Char7 eye-white tint, TeeWhite tint, Char1 hair alpha;
  file mein DI–DX ke puranay unreleased changes pehle se hain)
- Harness `dev_v89dz.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 spot gaya, brim chhota/uncha; cap dome simt, brim
   slab read halka baqi.
2. Char1 wing kam, collar uncha; board/white-slab read wazeh,
   sleeve tube float halka, gardan ab bhi lambi close-up par.
3. Char5 fin + laal dome gaye; identity reference se door,
   fringe blunt/bowl read baqi.
4. Char7 googly disc gaya, pupil wazeh, slit nahi; iris ring
   halka, aankhen cartoon simt baqi.
5. Hair kinara tootta lekin shell dome/helmet simt; Char1
   hair board/flat-top simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
