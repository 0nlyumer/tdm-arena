# CHAR GATE CX — crescent/brow, hem V shell, spike/tattoo/sleeve, rectangular saaya, hair helmet

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CW guns concurrent thay — heavy Godot/Blender runs
sequential rakhay (har run se pehle process clear honay ka intezar;
CW ne beech mein apna import/guns run shuru kiya to agla run us ke
baad gaya), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration par dobara `--import`, phir shots.
Before/after farq sirf CX ka hai (material/runtime bhi before ke
baad lagay). Ek iteration mein material comment ne parse error
kiya tha — pakra, theek kiya, dobara import+shots.

## Sab se visible pehle

1. **Char7 safed crescent + patli brow:** brow geometry 9mm →
   centre ~19mm tapered (kinare patlay), EyeWhite neechay kinara
   oopar (1.821 → 1.832 band), iris/pupil bara (safed ring patla),
   LoLid oopar+aagay crescent dhakta hai, UpLid halka neechay,
   EyeWhite tint garam gehra. Brow ab moti wazeh hai, safed
   crescent bohat kam; aankh ab bhi slit simt, socket saaya halka
   barqarar (gap).
2. **Char5 spike/tattoo net/sleeve hole:** pauldron 25mm flat disc
   → dome mota/chaura, rivets dome par andar (pehle kinare se
   bahar thay), upper-arm cap pauldron tak oopar phir clamp,
   tattoo sikora + arm par wrap + alpha threshold 0.32 (net
   khatam, motif halka), sleeve/wrap radius chaura + gradient
   weights (uniform weights se arm sleeve ke andar bend ho kar
   bahar nikalta tha — hole ki asal wajah), SleeveBand
   Arm/Shoulder weights. Sleeve/wrap hole band, tattoo net
   khatam; kandhon par safed spike kinare chhotay lekin ab bhi
   hain (gap — shell rebuild chahiye).
3. **Char8 rectangular saaya:** ROOT hissa per-vertex shading
   tha (bara triangle = rectangle) — hataya, per-pixel default;
   flap inner kinara bahar, flap/zip tee ke qareeb, tee centre
   bulge, tint lift, fold normal halka, emission lift. Saaya
   kaala rectangle se halka grey soft patch hua; patch ab bhi
   wazeh hai — merged-body self-shadow (gap).
4. **Char1 side gap + pointed V shell:** hem shell level rebuild
   (bind tails 0.94 / centre 1.19 → flat hem band ~1.13, do
   iteration; laplacian hem wapas kheench raha tha to doosri
   dafa deform-only), side panel neechay/chaura, hem + waistband
   weights match (Hips 0.72 / Spine 0.28). Bind hem flat hai
   lekin idle pose mein pointed V + side gap ab bhi wazeh hain —
   pose skinning shell ko kheenchti hai, geometry se pura nahi
   gaya (gap — asal shell rebuild/weight repaint chahiye).
5. **Hair helmet (Char5/7/8/1):** strand grooves gehre, neechay
   kinara scallop + taper, cards threshold Char7 0.34 / Char8
   0.30 / Char5 0.38, hair roughness 0.94. Strand tips parhay
   jatay hain; shell kinara ab bhi sakht, helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 4mm
  (before final L 3mm), sway lpalm_max 23mm (before 23),
  rpalm_max 11mm, clear_min 0.222 (before 0.227 — sampling
  variance, rig nahi chhua).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 4mm
  (before final L 3mm), sway lpalm_max 16mm (before 8 —
  variance), clear_min 0.219 (before 0.215).
- **Height parity:** head tops char1 1.633, char5 1.602,
  char7 1.606, char8 1.605, char9 1.595; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay (sirf tint/
  roughness/threshold/emission).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (final runs).
- Evidence: before/after shots `screenshots/v82cx-*` (104 +
  3 composites), wide composites
  `v82cx-char78-before-after.png` (6400 wide),
  `v82cx-char5-before-after.png` (6400),
  `v82cx-char1-height-before-after.png` (6400).
  Logs `logs/cx-*.log`, `logs/cx2-*.log`.

## Files touched (CX scope)

- `tools/free_chars/cx_glb_surgery.py`, `cx2_glb_surgery.py`,
  `cx_materials.py`, `cx2_materials.py`, `cx_composites.py`
  (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 EyeWhite tint,
  Char8 tee tint/normal/per-vertex hataya/emission, Char5
  tattoo + hair cards threshold, Char7/8 cards threshold,
  hair roughness)
- Harness `dev_v82cx.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char1 hem pointed V + side gap idle pose mein barqarar
   (pose skinning; shell rebuild/weight repaint chahiye).
2. Char5 kandha safed spike kinare chhotay lekin barqarar;
   chehra identity close-up par door. Tattoo net + sleeve/wrap
   hole band.
3. Char8 tee saaya soft grey patch barqarar (merged-body
   self-shadow); flap kinare jagged tukray.
4. Char7 brow moti, crescent kam; aankh slit simt, socket
   saaya halka, daadhi kinara seedha.
5. Hair strand tips behtar lekin shell helmet simt, kinara
   sakht.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
