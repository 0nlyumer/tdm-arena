# CHAR GATE DH — tee slab/acne, kandha collar soup, tukra gap, slit, hair cap

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; DF/DI guns concurrent thay — heavy Godot runs
sequential rakhay (har run se pehle blender/godot process clear
honay ka intezar, DF export-pack aur DI before run bhi), gun
files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (dh/dh2/dh3/dh4) par dobara
`--import`, phir shots. Before/after farq sirf DH ka hai
(material/runtime bhi before ke baad lagay). Aik dafa hair UV
comment ne comma kha liya, CharacterLook parse error aaya —
pakra, fix kiya, run dobara chalaya (log mein darj hai).

## Sab se visible pehle

1. **Char8 tee safed slab + shadow acne:** acne asal harness
   light ka tha (game shadow bias 0.06/0.9 harness mein nahi
   tha) — harness ko game settings parity di, diagonal rib
   khatam. Slab ke liye asal geometry/material: panel dobara
   shape (waist taper, chest bulge, scoop, hem curve, low-freq
   cloth folds), nayi fold/weave texture `dh_tee8.png`
   (plain slab khatam), emission 0.25→0.12, flap inner kinara
   tee front ke peechay seat. Tee ab foldon wali parhi jati
   hai; phir bhi safed panel simt hai, top par chhotay skin
   triangles aur flap kinare jagged tukray barqarar (gap).
2. **Char1 kandha/collar soup + sleeve rings torn:** asal wajah
   mili — `Char1Detail_TeeWhite` **432-component confetti** tha
   (5-vert tukray) aur prim0 Arm-weighted soup sleeve zone mein
   bahar tha. DH: detail topology rebuild (yoke cone shell→neck,
   shoulder caps, sleeve cuff tubes saaf rings, Spine2/Shoulder/
   Arm weights), prim0 pura shell andar tuck (r≤0.72, y≤1.60)
   + weights spine bezier repaint, prim4 skin arm laplacian +
   axis outlier pull. DH3: halo ring asal `Char1Collar` node
   tha (y1.73 float) — seat neechay/chaura. DH4: neck gap
   (MhHead bottom y1.73, shell top 1.655) — neck geometry
   extend + Neck/Spine2 weights. Torn soup/rings khatam,
   kandha/collar saaf; caps balloon simt, neck base par torn
   skin triangles, baazu slab barqarar (gap).
3. **Char5 doosra kandha tukra + skin gap:** asal wajah weights
   — WrapL pura Arm/ForeArm tha, pauldron Spine2, idle mein
   alag float. SleeveR/WrapL inner-top geometry torso tak
   extend (kul ~82mm) + weights Spine2/Shoulder blend
   (b≤0.92), pauldron/band bara+seat, skin cap tukra shrink,
   upperarm top raise/widen, rivets/strap/tattoo seat.
   Pauldron-wrap gap chhota, skin continuous; doosray kandhay
   sleeve top notch/tukra chhota barqarar, neck collar flap
   ajeeb (gap).
4. **Char7 slit:** DH iris chhota+upar regression aaya (lid ke
   neechay chhupa, slit aur bura) — DH2 iris/pupil bara,
   centre neechay, eye aagay/neechay socket mein, white taller
   (ry 0.018), lids/brow khulay, beard kinara breakup. Aankh
   ab saaf gol khuli parhi jati hai, safedi nazar aati hai;
   socket saaya halka barqarar (gap).
5. **Hair helmet cap (Char1/5/7/8):** shell shrink (0.972) +
   mazboot low-edge scallop breakup + strand groove
   displacement poori satah, cards seat andar, cards threshold
   +0.02 (7: 0.485, 8: 0.445, 5: 0.525, 1: 0.645), shell
   specular 0.08/roughness 0.97, shell UV scale 1.6–1.8,
   Char1 shell alpha-scissor 0.32. Kinara tootta parha jata
   hai; Char7/5 shell ab bhi cap/helmet simt, Char8 baked cap
   dome alag masla (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 3mm
  (before final L 4mm), sway lpalm_max 14mm (before 11),
  clear_min 0.215 (before 0.222).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 4mm
  (before final L 4mm), sway lpalm_max 13mm (before 13),
  clear_min 0.224 (before 0.226).
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.603, char8 1.603, char9 1.597 (before 1.632/1.602/
  1.604/1.606/1.593 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (final DH logs; darmiyan
  parse-error run fix karke dobara chalaya).
- Evidence: before/after shots `screenshots/v88dh-*`
  (before 52 + after 52 + composites 4 = 108), wide composites
  `v88dh-char78-before-after.png` (6400 wide),
  `v88dh-char5-before-after.png` (6400),
  `v88dh-char1-height-before-after.png` (6400),
  `v88dh-char1-chest-before-after.png` (6400).
  Logs `logs/dh-*.log`, `logs/dh2-*.log`, `logs/dh3-*.log`,
  `logs/dh4-*.log`.

## Files touched (DH scope)

- `tools/free_chars/dh_glb_surgery.py`, `dh2_glb_surgery.py`,
  `dh3_glb_surgery.py`, `dh4_glb_surgery.py`,
  `dh_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dh_tee8.png` (nayi, fold/weave)
- `project/scripts/character_look.gd` (Char8 tee texture/
  emission, hair shell specular/roughness/UV scale, Char1
  shell alpha-scissor, cards threshold)
- Harness `dev_v88dh.gd/.tscn` (game shadow bias parity),
  screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 tee acne/fold behtar lekin panel ab bhi safed slab
   simt; top skin triangles, flap jagged tukray barqarar.
2. Char1 torn soup/rings khatam lekin caps balloon simt, neck
   base torn skin triangles, baazu slab barqarar.
3. Char5 gap chhota lekin sleeve top notch/tukra barqarar,
   neck collar flap, chehra identity close-up par door.
4. Char7 aankh khuli gol lekin socket saaya halka, daadhi
   kinara ab bhi sakht.
5. Hair kinara tootta lekin shell helmet/cap simt (khaas
   Char5/7; Char8 baked cap dome).
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
