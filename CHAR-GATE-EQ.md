# CHAR GATE EQ — Char7 slit/dome, Char8 ring, Char5 spikes, Char1 yoke

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Guns round (EN) concurrent Godot chala — heavy runs sequential,
har run se pehle process/RAM check (avail 0.4–1.4GB), OOM nahi
hua. Before shots fresh `--import` ke baad; EQ/EQ3 har iteration
fresh import phir shots. Final evidence EQ3 chars + lobby hai.

## Root-cause naapa (logs/eq-measure.log, eq-measure2.log)

- **Char8 ring cartoon:** EyeWhite sphere **30.8×30.8mm**,
  iris 12mm, pupil 6.3mm, lids 31mm wide, runtime eye_s 1.14 —
  safed ring asal mein dev eyeball tha. PupilL winding verify:
  lod0 +0.999z, lod1 +0.985z, lod2 +0.901z (EP flip barqarar).
- **Char5 ring/spikes:** EyeWhite 33.9×36.1mm, pupil 7.5mm,
  brow 59.5mm. Fringe geometry y≥1.916 thi — spikes cards
  alpha-strand texture se hain, geometry levelling se poori
  tarah nahi jatay. Scalp patch: head top hair parting se poke.
- **Char7 slit-crescent:** EyeWhite 17.8×16.8mm socket mein
  buried (z0.121–0.137, head zmax 0.130), pupil z0.139 iris
  plane ke peechay. **Nayi root cause EQ2 verify se mili:
  Char7 EyeWhite winding ulta tha (front nz −0.548)** — front
  face backface-culled, sirf crescent dikhta tha. Char5/7/8
  Cornea + Wet bhi ultay thay (−0.30…−1.00).
- **Char1 shoulder gap:** detail tee open-top tube thi
  (top 1.665, side drop se 1.62), shoulder yoke hi nahi tha,
  sleeve org x0.225 torso rx0.130 se alag — floating tubes.
  Scalp EP sink (−45mm z) se bald patch, hair W edge.
- Har rebuild prim winding/normal verify: EQ 201 VERIFY lines,
  EQ2 flips front nz −0.548→+0.548 (Char7 EyeWhite),
  cornea −1.00→+1.00; pupil/iris +0.98z, detail yoke front
  nz 0.54. Logs eq-surgery/eq2-winding/eq3-surgery.

## Sab se visible pehle

1. **Char8:** eyeball ×0.72 (30.8→22mm), iris/pupil ×0.90/0.88,
   lids ×0.84 band, brow ×0.86, eye_s 1.14→1.04, cornea/wet
   winding flip. **Ring cartoon wazeh kam, aankhen chhoti/
   natural simt — halka ring + brow slash baqi (gap).**
2. **Char7:** EyeWhite winding flip, eye stack z+7–9.5mm proud,
   EyeWhite ×1.10/1.22 khula, lids alag, pupil EQ3 ×0.72,
   hairline centre −16mm, upper hair ×1.045, temple ×1.055,
   iris/lid tint gehra. **Aankh khuli lekin slit-crescent +
   bald dome + brow arc baqi (gap, honest — sab se kamzor).**
3. **Char5:** eyeball ×0.70 (34→24mm), pupil ×0.78, lid/brow
   tang, crown cover out, cards fringe sink+level (EQ3 wide
   band). **Ring kam, scalp patch chhota — spikes (alpha
   strands) + patch + identity door baqi (gap).**
4. **Char1:** detail tee v21/v22 — torso top 1.685/rx0.150,
   **shoulder yoke annulus neck ring tak**, sleeve org
   x0.225→0.198 rings fat overlap, scalp/cards front proud,
   hair W level, denim waistband W compress. **Gap kam,
   sleeve torso ke qareeb — chest panel (body shirt prim)
   ab bhi alag, sleeve tube + W close-up baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** EQ before R6/L3 clear0.217 →
  final R6/L3mm, sway lpalm_max15mm, clear_min0.221.
- **Lobby grip Char5:** EQ before R6/L4 clear0.222 →
  final R6/L5mm, sway lpalm_max13mm, clear_min0.223.
  (Sway lpalm run-to-run badalta hai, concurrent guns viper
  tabdeeli bhi; final palm wrap barqarar, clipping nahi barha.)
- **Height parity final:** char1 1.632, char5 1.604,
  char7 1.604, char8 1.604, char9 1.598; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+after verify; material naam barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/eq-qa.log`.
- Godot import (before/EQ/EQ3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v90eq-*` (108),
  wide composites 6400:
  `v90eq-char78-before-after.png`,
  `v90eq-char5-before-after.png`,
  `v90eq-char1-height-before-after.png`,
  `v90eq-char18-before-after.png`.
  Logs `logs/eq-*.log`, `eq2-*.log`, `eq3-*.log`.

## Files touched (EQ scope)

- `tools/free_chars/eq_measure.py`, `eq_measure2.py`,
  `eq_glb_surgery.py`, `eq2_winding.py`, `eq3_glb_surgery.py`,
  `eq_composites.py`, `eq_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char8 eye_s,
  Char7 iris/lid tint)
- Harness `project/scripts/dev_v90eq.gd`,
  `project/scenes/dev_v90eq.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 slit-crescent, bald dome, brow arc baqi — winding
   fix ke bawajood socket/lid geometry asal masla hai.
2. Char8 ring wazeh kam; halka ring + brow slash baqi.
3. Char5 spikes alpha-strand texture se baqi, scalp patch
   chhota lekin hai, identity reference se door.
4. Char1 yoke band hua lekin chest panel alag, sleeve tube
   + hair W close-up baqi.
5. Hair shell dome/helmet simt Char1/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
