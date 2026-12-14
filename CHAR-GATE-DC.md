# CHAR GATE DC — chest shelf, spike slivers, tee band, slit, hair helmet

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; DB/DD guns concurrent thay — heavy Godot/Blender
runs sequential rakhay (har run se pehle process clear honay ka
lamba intezar, DD blender batch par kai dafa), gun files nahi
chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (dc/dc2/dc3/dc4/dc5/dc6/dc7/dc8/
dc9/dc10) par dobara `--import`, phir shots. Before/after farq
sirf DC ka hai (material/runtime bhi before ke baad lagay).
Aik dafa material comment ne parse error diya — pakra, theek
kiya, dobara fresh import se chalaya.

## Sab se visible pehle

1. **Char1 chest shelf + slab:** asal wajah mili — shell top
   ring y1.52 front z0.126 par khatam hota tha, purana prim0
   upper chest z0.157–0.166 (30–40mm aagay) shelf step banata
   tha. DC: prim0 front profile soft-clamp shell line par
   (do dafa, dc+dc2), shell rings y1.605 tak redistribute
   (top taper, waist taper zyada, hem flare), pec/valley
   pehle lagaya phir scallop kinara ban-nay par khatam (dc3),
   shirt normal_scale 0.68→0.45. Shelf band halka soft band
   raha, shell slab simt barqarar (gap).
2. **Char5 spike slivers:** cap/pauldron/strap/rivet/tattoo/
   upper-arm/sleeve-top/wrap-top weights aik hi w(ax) par
   repaint (pehle rigid vs soft alag thay — pose mein relative
   shear spike banata tha), cap shell do dafa tuck, skirt drop,
   pauldron/band inner-top seat, tattoo/upper-arm top seat
   (teen dafa), skin roughness/specular kam. Safed slivers
   chhotay lekin dono kandhon par ab bhi wazeh hain (gap —
   shell rebuild chahiye).
3. **Char8 band + tee slab:** tee front normals kharab thay
   (nz mean 0.20), tee flap se 13mm peechay aur 7mm side gap
   tha. Tee chaura/bulge, analytic normals, flap inner kinara
   seedha+seat, zip seat, weights aik bezier, emission/
   roughness, cull disabled, normal_scale 0, texture
   vit_tee6→ce_tee3 (gehri fold lines streak banati theen).
   Darmiyan mein vertical streak regression aaya — shirt-push
   aur tee-forward koshishon ke baad tee chauraai/bulge asal
   ke qareeb wapas (dc10). Kaala band khatam, tee saaf parha
   jata hai; halki streak lines aur tee slab barqarar (gap).
4. **Char7 slit:** asal wajah — iris EyeWhite se uncha tha
   (29 vs 25mm) aur centre oopar (1.843 vs eye 1.838), LoLid
   top pupil kaat-ta tha. Iris/pupil centre eye par, iris
   vertical sikora, lids seat, runtime Eye sy 1.02→1.08,
   pupil runtime drop khatam, eye roughness kam. Aankh gol
   parhi jati hai lekin ab bhi slit simt, socket saaya halka
   (gap).
5. **Hair helmet (Char1/5/7/8):** shell low kinara andar taper
   + broken strand tips (kuch neechay kuch oopar), low-edge
   groove zyada, cards tips lambay+seat, cards threshold
   +0.03 (7: 0.43, 8: 0.39, 5: 0.47, 1: 0.59). Kinara tootta
   parha jata hai; shell ab bhi helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 3mm
  (before final L 3mm), sway lpalm_max 14mm (before 17),
  clear_min 0.222 (before 0.221).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 4mm
  (before final L 4mm), sway lpalm_max 17mm (before 16 —
  sampling variance, rig nahi chhua), clear_min 0.221
  (before 0.225).
- **Height parity:** head tops char1 1.634, char5 1.601,
  char7 1.607, char8 1.607, char9 1.595; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (final runs).
- Evidence: before/after shots `screenshots/v85dc-*` (98 +
  4 composites), wide composites
  `v85dc-char78-before-after.png` (6400 wide),
  `v85dc-char5-before-after.png` (6400),
  `v85dc-char1-height-before-after.png` (6400),
  `v85dc-char1-chest-before-after.png` (6400).
  Logs `logs/dc-*.log` … `logs/dc11-*.log`.

## Files touched (DC scope)

- `tools/free_chars/dc_glb_surgery.py`, `dc2`–`dc8`,
  `dc10_glb_surgery.py`, `dc_materials.py`, `dc5_materials.py`,
  `dc7_materials.py`, `dc9_materials.py`, `dc_composites.py`
  (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 eye sy/pupil,
  Char8 tee emission/roughness/cull/normal/texture, Char1
  shirt normal, Char5 skin, Char7 eye roughness, hair cards
  threshold)
- Harness `dev_v85dc.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char1 shelf soft band + shell slab + baazu slab barqarar.
2. Char5 kandha safed spike slivers chhotay lekin barqarar;
   pauldron/arm seam aur chehra identity close-up par door.
3. Char8 band khatam lekin tee halki streak lines + slab
   barqarar; flap kinare jagged tukray.
4. Char7 aankh gol lekin slit simt, socket saaya halka,
   daadhi kinara seedha.
5. Hair kinara tootta lekin shell helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
