# CHAR GATE ES — Char7 dome/slit, Char8 ring/brow, Char5 spikes, Char1 patch/sleeve

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json/version bump. Live APK v5.11.0/code61 +
Content v15 — updater/lobby stamp/cloud files nahi chhuay.
Guns round concurrent Godot/Blender chala — heavy runs sequential,
har run se pehle process/RAM check (avail 0.5–1.5GB), OOM nahi
hua. Har iteration fresh `--import` ke baad shots. Final evidence
ES2 (final) chars + lobby hai; ES (after) intermediate bhi rakha.

## Root-cause naapa (logs/es-measure.log)

- **Char7 bald dome:** hair shell front-centre **z0.056** vs head
  zmax **0.130** — shell/cards (z0.073)/scalp (z0.071) forehead
  skin ke andar buried thay, sirf hairline ka masla nahi tha.
  Hair top 1.932 < head top 1.951. EyeWhite 19×20mm, pupil
  3.4×6mm, brow runtime drop −18mm aankh top par tha.
- **Char9 winding (nayi pakar):** Cornea front_nz **−0.98**,
  PupilL **−1.00**, Wet **−0.83** — sab LODs ultay thay.
  Char1-file BrowR variants (Char1/2/3/4/Soldier) mirror-winding
  −0.15…−0.26; Char5 brow stored normals andar (−0.12).
  Baqi sab eye prims chars 1/5/7/8/9 × LOD0/1/2 verify theek.
- **Char5 spikes/scalp:** cards front-centre z0.044, fringe tips
  + do lambay strand cards aankhon par (y<1.84); brow centre
  1.833 eye centre 1.829 par tha; scalp crown parting se poke.
- **Char8 ring/slash:** EyeWhite 23×23mm, iris 11mm, runtime
  eye_s 1.04, brow arch 10.5mm + thick 0.95 slash banata tha.
- **Char1 patch/panel:** scalp front-centre miny 2.048 z0.031
  (patch ke peechay), hairline 1.961 brow (1.964–1.981) par;
  sleeve root arm-weighted tha, idle pose mein torso se alag
  tube + neck gap; torso rx0.150 panel alag dikhta tha.
- Har rebuild prim winding/normal verify: ES 201 + ES2 33
  VERIFY lines; flips Char9 cornea −0.98→+0.98, pupilL
  −1.00→+1.00, wet −0.83→+0.83, BrowR/Char5 brow positive.
  After-measure: flipped-eye-prims sab chars/LODs **[]**.

## Sab se visible pehle

1. **Char7:** hair/cards/scalp front band +38…45mm proud,
   cards edge neechay, temple out; eye stack ×1.14 chaura
   +4mm proud, lids alag, pupil ES2 ×0.72, brow drop
   −18→−10mm, bfac 1.45→1.18. **Dome wazeh kam, hairline
   neechay — slit-crescent + pupil dot + brow arc baqi
   (sab se kamzor, honest gap).**
2. **Char9/Char1/Char5 winding flips** (upar) — shading/
   normal durust, koi visual regression shots mein nahi.
3. **Char8:** lids ±2.5mm band, iris/pupil ×0.94, eye_s
   1.04→1.00, brow arch 10.5→6mm, thick 0.95→0.80.
   **Ring aur kam, brow patli — halka ring + sleepy slit
   + brow triangle baqi (gap).**
4. **Char5:** brow +9mm upar/patli/flip, lid/lash +2mm,
   fringe card tips 1.926–1.928 level (ES2 low strands bhi),
   crown scalp/hair cover, cards alpha 0.64→0.70.
   **Scalp patch khatam, brow aankh se alag — spikes
   (alpha strands) + identity door baqi (gap).**
5. **Char1:** scalp front proud+neechay, hairline +14mm,
   tee v23/v24 torso rx0.150→0.160, folds shaant, yoke
   upar + neck-weight zyada, sleeve org x0.198→0.184 root
   mota/shoulder-weighted. **Gap kam — bald patch, chest
   panel, sleeve tube, neck gap baqi (gap).**

## Verify / metrics

- **Lobby grip Char1:** before R6/L3 clear0.225 lpalm_max17
  → final R6/L4mm, sway lpalm_max14mm, clear_min0.214.
- **Lobby grip Char5:** before R6/L3 clear0.227 lpalm_max8
  → final R6/L4mm, sway lpalm_max14mm, clear_min0.225.
  (Sway lpalm/clear run-to-run badalta hai, concurrent guns
  tabdeeli bhi; final palm wrap barqarar, clipping nahi barha.)
- **Height parity final:** char1 1.633, char5 1.600,
  char7 1.606, char8 1.606, char9 1.595; soles ~0
  (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+after+final verify; material naam barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/Char5
  50, Char7/8/9 2 barqarar. QA `logs/es-qa-final.log`.
- Godot import (before/after/final) + chars + lobby1/5
  har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v90es-*` (160), wide
  composites 6400:
  `v90es-char78-before-after.png`,
  `v90es-char5-before-after.png`,
  `v90es-char1-before-after.png`,
  `v90es-height-char9-before-after.png`.
  Logs `logs/es-*.log`, `es2-surgery.log`.

## Files touched (ES scope)

- `tools/free_chars/es_measure.py`, `es_glb_surgery.py`,
  `es2_glb_surgery.py`, `es_composites.py`, `es_qa.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 brow drop/bfac,
  Char8 arch/thick/drop/eye_s, Char5 cards alpha)
- Harness `project/scripts/dev_v90es.gd`,
  `project/scenes/dev_v90es.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay
  (guns files concurrent round ke hain).

## Honest gaps (gate kyun NOT met)

1. Char7 slit-crescent, pupil dot, brow arc baqi — dome kam
   hua lekin socket/head shape asal masla hai, sab se kamzor.
2. Char5 fringe spikes alpha-strand texture se baqi,
   identity reference se door; scalp patch khatam.
3. Char1 bald patch, chest panel alag, sleeve tube +
   neck gap baqi.
4. Char8 halka ring, sleepy slit, brow triangle baqi.
5. Hair shell dome/helmet simt Char1/5/7 par baqi.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
