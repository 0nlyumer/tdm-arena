# CHAR GATE DT — cap/brim rebuild, board/collar/wings, identity/fringe/mouth, slit/brow, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–DR rounds unreleased, next content delta coordinator baad mein
bhejega. Guns DS blender/godot batches chal rahay thay — lambay
intezar ke baad apnay runs sequential chalaye (aik waqt mein aik
heavy godot; beech mein update-DU ka chhota godot saath chala, RAM
check karke), OOM nahi hua. Before shots fresh `--import` ke baad;
DT/DT2/DT3/DT4 har iteration par dobara `--import` phir shots.
Final evidence DT4 wali hai.

## Sab se visible pehle

1. **Char8 cap box/dome/brim fringe/skin triangle:** cap **poora
   rebuild** — panelled ellipsoid crown (rx94/rz104mm, top 1.972,
   purana 206mm chaura/148mm uncha box tha), seam grooves, band
   roll, button; brim **rebuild** curved droop/tapered/thickness,
   DT2 mein upar+chhota (aankhen dhak raha tha); nayi `dt_cap8.png`
   panel twill/seam/stitch, tint 0.44; fringe pointed band, hair
   cap ke andar tuck. **Natija: box gaya, asal cap parha jata hai,
   brim ke neechay kaala fringe mass aur skin triangle gaye —
   cap ab bhi kuch dome simt, side hair spikes chhotay baqi (gap).**
2. **Char1 board/plank/turtleneck/wings/neck:** detail **rebuild**
   yoke shell + sleeve-cap tubes (purana flat disc + shoulder
   spikes thay), collar **crew-neck rebuild** (turtleneck column
   khatam), arm ellipse projection mazboot + taper, runtime
   forearm tube patla/gol (0.043→0.036, section 1.05/0.96),
   shirt top raise + trapezius, neck moti. **Baazu patla/gol,
   turtleneck gaya — lekin sleeve caps ab bhi chhotay wings/pad
   simt, board read halka, aur gardan close-up/full mein ab bhi
   lambi (gap, honest).**
3. **Char5 identity/fringe pointed/side slab/mouth stitch:**
   mouth stitch ka root-cause teeth geometry tha — mouth prim
   andar seat (x0.82/y0.62/z−20mm), nayi `dt_face5.png` natural
   hont (do laal oval khatam, cupid bow/corner taper); cheek/jaw
   chipmunk kam, chin gol, temple/forehead naram; fringe cards
   diagonal edge clamp + pointed teeth, side slab taper.
   **Mouth stitch gaya, hont natural — lekin identity reference
   se door, fringe ab bhi blunt/seedhi read, side fin/slab baqi
   (gap).**
4. **Char7 heavy-lid/slit/brow dash:** root-cause naapa — eye-white
   66mm tall goggle, iris z0.132 lekin brow/lid z0.08 buried,
   brow hair-texture UV se safed dash. Eye resize/reseat asal
   head surface (z0.135) par, lids eye kinaron par, brow ghani
   own material `Char7Brow`, socket band peechay; DT2/DT3 mein
   iris buried regression aaya, DT4 pupil/brow calm.
   **Slit aur safed brow dash gaye, iris/pupil wazeh — lekin
   aankhen ab googly/cartoon simt, brow arch zyada (gap).**
5. **Hair/cap dome (1/5/7/8):** clump radial displacement,
   asymmetric crown flatten, low-edge scallop, cards seat;
   Char8 cap panel seams. **Kinara tootta hai; shell ab bhi
   dome/helmet simt (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (before R6/L4),
  sway lpalm_max 13mm, clear_min 0.217.
- **Lobby grip Char5:** final R 6 / L 2mm (before R6/L3),
  sway lpalm_max 8mm, clear_min 0.215.
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.605, char8 1.603, char9 1.595 (before 1.632/1.601/
  1.605/1.602/1.599 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar (sirf Char7Brow naya own material).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0).
- Godot import (before + DT/DT2/DT3/DT4) + chars + lobby1/5
  runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dt-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89dt-char78-before-after.png`,
  `v89dt-char5-before-after.png`,
  `v89dt-char1-height-before-after.png`,
  `v89dt-char18-before-after.png`.
  Logs `logs/dt-*.log`, `dt2-*.log`, `dt3-*.log`, `dt4-*.log`.

## Files touched (DT scope)

- `tools/free_chars/dt_glb_surgery.py`, `dt2_…`, `dt3_…`,
  `dt4_…`, `dt_texture.py`, `dt_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dt_face5.png`, `dt_cap8.png` (nayay,
  `.import` samet)
- `project/scripts/character_look.gd` (Char5 face/mouth tex,
  Char8 cap tex/tint, Char7Brow mat, Char1 forearm tube;
  file mein DI–DR ke puranay unreleased changes pehle se hain)
- Harness `dev_v89dt.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 cap asal cap parha jata, box/fringe/skin triangle
   gaye; crown dome simt, side hair spikes chhotay baqi.
2. Char1 baazu patla/gol, turtleneck gaya; sleeve wings/pad
   simt, board halka, gardan lambi close-up par kamzor.
3. Char5 mouth stitch gaya; identity reference se door,
   fringe blunt, side fin/slab baqi.
4. Char7 slit/brow dash gaye, iris wazeh; aankhen googly/
   cartoon, brow arch zyada.
5. Hair kinara tootta lekin shell dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
