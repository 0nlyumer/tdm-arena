# CHAR GATE EK — Char8 underside band, Char1 board/sleeve/collar, Char5 fringe restore, Char7 cartoon/speckle, hair dome/scalp/brow

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–EI unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns EJ blender/godot batches chal rahay thay
— har heavy run se pehle process/RAM check, lambay sequential
intezar (avail ~0.1–0.9GB), OOM nahi hua. Before shots EI-final
state ki hain (GLB/character_look mtime EI after shots se pehle,
state identical; guns heavy + avail kam honay par fresh before
dobara nahi liye — honest record). EK/EK2/EK3 har iteration par
fresh `--import` phir shots. Final evidence EK3 chars + EK lobby
wali hai. (EK1 Char5 fringe curtain + Char7 pupil ghayab + Char1
sleeve cone, EK2/EK3 balance — honest record.)

## Root-cause naapa (EK ki asal khoj)

- **Char5 fringe buried:** hair front zmax 0.024 / cards 0.034 /
  scalp 0.036 vs forehead z 0.118@y1.80, 0.080@y1.86 — fringe
  sar ke ANDAR 40–90mm, is liye EI ke y-edits nazar hi nahi aaye
  aur forehead bald/dome tha.
- **Char7 hairline recessed:** hair z 0.073 / cards 0.078 /
  scalp 0.038 vs forehead 0.141@y1.83; cards centre miny 1.734
  stray = hairline speckle. White 23×17mm, pupil 8×10 z0.150
  (iris 0.141 se 9mm proud) cartoon.
- **Char1 flap:** prim0 top cluster y1.68+ (n=2155) detail top
  1.663 se upar; chest rectangle detail fold valley (prim6
  z0.079 valley z~0.08 se poke) + fold panel read. Detail
  rx0.160/rz0.094 board. Hair front miny1.955 z0.117 vs
  forehead 0.124@y1.92, scalp z0.038 = bald/scalp-band.
- **Char8 band:** brim z0.107 y1.895–1.931, head poke verts 50
  + cards 77 baqi; runtime brim side-drop 13mm band gehra karta
  tha; cap tint 0.72 × texture ~0.35 kaala.
- Har rebuild prim winding/normal verify: brim v10 top +0.874 /
  underside −0.903, detail v12 +0.112, collar v10 +0.395 print
  `logs/ek-surgery.log`.

## Sab se visible pehle

1. **Char8 underside band:** brim **rebuild v10** tip chhota
   (z0.107→0.098), root uncha/tilt-up, tang; cap edge upar;
   forehead/hair/cards tuck aur; cap tint 0.72→0.86; runtime
   brim side-drop 13→5mm. **Natija: underside band wazeh patla/
   halka, diamond gaya — halka band + forehead speckle dots
   baqi (gap).**
2. **Char1 board/sleeve/collar:** detail **v12** gol torso
   (rz up), waist taper, folds; collar **v10** neechay (top
   1.72); prim0/6 top clamp + front z cap; EK3 detail ellipse
   smooth (rectangle panel gaya), sleeve arm taraf ghumaya;
   shirt tint 0.29→0.35. **Flap rectangle gaya, board halka —
   sleeve chhota/float detached, kaala collar V band close-up
   par baqi (gap).**
3. **Char5 fringe restore/identity:** hair/cards/scalp front
   forehead curve par push (zmax 0.024→0.105), fringe edge
   diagonal, cheek/jaw/chin taper halka, brow moti. EK2/EK3
   edge uthaya/cards sink. **Bald/dome gaya, fringe wapas —
   lekin curtain aankhon par, slash card + chhota skin patch,
   identity reference se door (gap, honest).**
4. **Char7 cartoon/speckle pupil clear:** white tang
   (0.88×0.92), iris bara, pupil chhota/sink phir EK2/EK3
   forward wapas (clear dot barqarar), lids qareeb, brow moti
   (runtime bfac 1.05→1.50) + aagay, hairline front push,
   stray cards uthaye, white tint 0.55→0.60. **Crescent halka
   chhota, pupil saaf dot, slit nahi — aankhen ab bhi cartoon
   slit-crescent, brow arc slash, hairline speckle/dome baqi
   (gap).**
5. **Hair dome/scalp-band/brow (1/5/7/8):** front push 1/5/7,
   scalp fill, Char8 tuck, brow thicken/upar 1/5/7/8, clump
   halka amp 0.18. **Char5 dome dhaka, brow slash halka kam —
   Char1/7 bald dome + scalp-band, Char1 cards W slash baqi;
   shell dome/helmet simt (gap).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (EI R6/L3), sway
  lpalm_max 19mm (EI 9 — pose sampling variance), clear_min
  0.226 (EI 0.215).
- **Lobby grip Char5:** final R 6 / L 4mm (EI R6/L4), sway
  lpalm_max 13mm (EI 8 — variance), clear_min 0.218 (EI 0.223).
- **Height parity:** head tops char1 1.633, char5 1.605,
  char7 1.608, char8 1.602, char9 1.596 (EI 1.632/1.602/
  1.606/1.603/1.594 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/ek-qa.log`.
- Godot import (EK/EK2/EK3) + chars + lobby1/5 runs exit 0,
  script error 0.
- Evidence: before/after shots `screenshots/v89ek-*`
  (before 49, after 49; lobby1/5 grip logs alag), wide
  composites 6400: `v89ek-char78-before-after.png`,
  `v89ek-char5-before-after.png`,
  `v89ek-char1-height-before-after.png`,
  `v89ek-char18-before-after.png`.
  Logs `logs/ek-*.log`, `ek2-*.log`, `ek3-*.log`.

## Files touched (EK scope)

- `tools/free_chars/ek_measure.py`, `ek_glb_surgery.py`,
  `ek2_glb_surgery.py`, `ek3_glb_surgery.py`,
  `ek_composites.py`, `ek_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1Shirt/Char7EyeWhite/
  Char8Cap tint, Char7 brow bfac, Char8 brim runtime drop; file
  mein DI–EI ke puranay unreleased changes pehle se hain)
- Harness `project/scripts/dev_v89ek.gd`,
  `project/scenes/dev_v89ek.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 band patla/halka, diamond gaya; halka band +
   forehead speckle baqi.
2. Char1 flap rectangle gaya, board halka; sleeve float/
   detached, kaala collar V band baqi.
3. Char5 bald gaya, fringe wapas; curtain aankhon par, slash
   card, identity reference se door.
4. Char7 crescent chhota, pupil wazeh, slit nahi; cartoon
   slit-crescent, brow slash, speckle baqi.
5. Hair dome: Char5 dhaka; Char1/7 bald dome/scalp-band,
   Char1 cards W slash, shell helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
