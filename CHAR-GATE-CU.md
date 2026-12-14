# CHAR GATE CU — tee saaya blob, kandha spike skinning, socket dot, hem gap skinning, hair helmet

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CT/CV guns concurrent thay — heavy Godot/Blender
runs sequential rakhay (har run se pehle process clear honay ka
lamba intezar, kai dafa 15 minute wait ke baad bhi CT chain chal
raha tha to run us ke baad shuru hua), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration par dobara `--import`, phir shots.
Before/after farq sirf CU ka hai (material/runtime tints bhi
before ke baad lagay). Ek iteration mein material comment ne
parse error kiya tha — pakra, theek kiya, dobara import+shots.

## Sab se visible pehle

1. **Char7 socket kaali dot ROOT CAUSE:** runtime `_gate_vertex`
   Char7 eye ko 0.72 shrink + 7.5mm neechay/peechay dhakel raha
   tha, brow arch factor `thick-0.75|u|` kinare daba kar arch
   bana raha tha. Ab eye_s 0.94, dy/dz taqreeban neutral, brow
   factor Char7 constant, socket band aagay, brow mota/neechay,
   iris garam brown + EyeWhite lift, lid seat. Kaali dot khatam,
   aankh parhi jati hai; safed crescent neechay ab bhi hai aur
   brow patli seedhi lakeer hai (gap).
2. **Char1 hem idle gap ROOT CAUSE:** shirt front panel bottom
   bind y~1.31, jeans top 1.216 — bind mein hi 94mm gap tha,
   laplacian hem pull wapas kheench raha tha. Ab shirt Hips
   weight gradient (y1.24 par 0.95, 1.40 par 0.75), jeans waist
   Spine share 0.45, front/side panel seedha neechay stretch
   (teen iteration), waistband bridge. V point waistband ko
   chhoota hai; side gap aur pointed V ab bhi hain (gap —
   shell rebuild chahiye).
3. **Char5 kandha spike skinning:** pauldron/strap/tattoo
   LeftArm weight par arm ke saath bhaag rahay thay — ab
   LeftShoulder/Spine2 dominant; upper-arm cap Shoulder/Spine2
   bridge + cap baithaya (teen iteration), pauldron oopar/mota/
   chaura, strap seat oopar (tank par tabs parhay jatay hain),
   shirt shoulder Shoulder share, sleeve shell chaura.
   Safed spike kinare, tattoo net aur sleeve hole ab bhi hain
   (gap — shell rebuild chahiye).
4. **Char8 tee saaya blob:** flap tee ke qareeb (7–12mm), tee
   front flatten phir bulge wapas, tint mid, fold normal halka,
   per-vertex shading. Blob kaala se halka grey hua lekin
   rectangular saaya patch ab bhi wazeh hai — merged-body
   self-shadow hai, geometry/material se pura nahi gaya (gap).
5. **Hair helmet (Char5/7/1):** strand grooves gehre, neechay
   kinara scallop + taper, fringe oopar, cards threshold
   Char5 0.42 → 0.30, roughness oopar. Strand read behtar;
   shell kinara ab bhi sakht, helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 6mm
  (before 4mm), sway lpalm_max **13mm** (before 21), rpalm_max
  10mm, clear_min 0.187 (before 0.221 — sway sampling variance,
  rig nahi chhua).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 4mm
  (before 4mm), sway lpalm_max **8mm** (before 14), clear_min
  0.229 (before 0.223).
- **Height parity:** head tops char1 1.633, char5 1.605,
  char7 1.605, char8 1.603, char9 1.593; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay (sirf tint/
  roughness/shading).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (final runs).
- Evidence: before/after shots `screenshots/v81cu-*` (110),
  wide composites `v81cu-char5-before-after.png` (6400 wide),
  `v81cu-char78-before-after.png` (6400),
  `v81cu-char1-height-before-after.png` (6400).
  Logs `logs/cu-*.log`, `logs/cu2-*.log`, `logs/cu3-*.log`,
  `logs/cu4-*.log`.

## Files touched (CU scope)

- `tools/free_chars/cu_glb_surgery.py`, `cu2_glb_surgery.py`,
  `cu3_glb_surgery.py`, `cu4_glb_surgery.py`, `cu_materials.py`,
  `cu2_materials.py`, `cu_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 eye/brow runtime,
  EyeWhite/iris, Char8 tee tint/normal/shading, hair roughness/
  cards threshold)
- Harness `dev_v81cu.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 tee par saaya blob halka lekin rectangular patch
   barqarar (merged-body self-shadow).
2. Char5 kandha safed spike kinare + tattoo net + sleeve hole
   ab bhi; chehra identity close-up par door.
3. Char7 safed crescent neechay, brow patli lakeer, socket
   saaya halka barqarar, daadhi kinara seedha.
4. Char1 hem side gap + pointed V barqarar (shell rebuild
   chahiye); tee/hair slab barqarar.
5. Hair strand read behtar lekin shell helmet simt, kinara
   sakht.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
