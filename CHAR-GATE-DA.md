# CHAR GATE DA — pointed V, spike kinare, saaya band, slit, hair helmet

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CZ/DB guns concurrent thay — heavy Godot/Blender
runs sequential rakhay (har run se pehle process clear honay ka
intezar, kai dafa lamba; aik dafa runtime restart ne import run
kaat diya, dobara fresh import se chalaya), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (da/da2/da3/da4) par dobara
`--import`, phir shots. Before/after farq sirf DA ka hai
(material/runtime bhi before ke baad lagay).

## Sab se visible pehle

1. **Char1 pointed V + shell slab:** asal wajah mili — CY3 ka
   V-panel deform shell prim par bhi laga tha aur purana shirt
   front (z 0.087–0.095) shell front (z 0.082) se bahar tha.
   DA: sirf purana prim0 front 60mm shell ke peechay + V point
   oopar kheench kar khatam, shell asymmetric torso profile
   (hem flare / waist taper / chest front merge, cloth folds,
   hem scallop), bezier weights dobara. Pointed V gaya, hem
   seedha; chest ke neechay shelf band aur shell slab simt
   barqarar (gap).
2. **Char5 spike kinare:** cap/pauldron/strap/band/tattoo weights
   near-uniform repaint (x-gradient shear spike banata tha),
   upper-arm gradient naram, pauldron skirt neechay, cap shell
   bara phir sikora+tuck, UpperArm top ring neechay/andar.
   Safed spike slivers chhotay lekin dono kandhon par ab bhi
   wazeh hain (gap — shell rebuild chahiye).
3. **Char8 saaya band + tee slab:** asal wajah — flap tee se
   28mm aagay tairta tha (flap z 0.094, tee front 0.063).
   Flap/zip peechay tee par, tee chaura + centre bulge + side
   wrap, flap inner teeth seedhay, weights aik bezier. Pehli
   iteration mein fold streaks aaye — fold wapas liya, streaks
   khatam. Kaala band halka soft band raha, tee slab barqarar
   (gap — merged-body self-shadow).
4. **Char7 slit aankh:** EyeWhite vertical khula, iris/pupil
   nisbat chhota, runtime Eye sy alag (uniform scale slit
   rakhta tha), lids seat. Do regression pakray aur theek
   kiye: neechay safed crescent (LoLid/pupil seat) aur brow
   par safed dash (UpLid brow ki unchai par gaya tha, wapas
   neechay). Aankh saaf parhi jati hai lekin ab bhi slit simt,
   socket saaya halka (gap).
5. **Hair helmet (Char1/5/7/8):** radial+tangential strand
   groove, low kinara scallop+taper zyada, cards shell mein
   seat, cards threshold oopar (7: 0.40, 8: 0.36, 5: 0.44,
   1: 0.56), shell roughness oopar. Strand tips patlay parhay
   jatay hain; shell kinara ab bhi sakht, helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 4mm
  (before final L 3mm), sway lpalm_max 25mm (before 7 —
  sampling variance, rig nahi chhua), clear_min 0.224
  (before 0.222).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 4mm
  (before final L 4mm), sway lpalm_max 9mm (before 9),
  clear_min 0.218 (before 0.219).
- **Height parity:** head tops char1 1.633, char5 1.602,
  char7 1.607, char8 1.606, char9 1.592; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10, Char1 shell laal rewear mein parha jata
  hai); material naam nahi badlay.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (final runs).
- Evidence: before/after shots `screenshots/v84da-*` (98 +
  3 composites), wide composites
  `v84da-char78-before-after.png` (6400 wide),
  `v84da-char5-before-after.png` (6400),
  `v84da-char1-height-before-after.png` (6400).
  Logs `logs/da-*.log`, `logs/da2-*.log`, `logs/da3-*.log`,
  `logs/da4-*.log`.

## Files touched (DA scope)

- `tools/free_chars/da_glb_surgery.py`, `da2_glb_surgery.py`,
  `da3_glb_surgery.py`, `da4_glb_surgery.py`, `da_materials.py`,
  `da2_materials.py`, `da_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char7 eye_s/eye_dy/
  eye_dz/sy7/pupil seat, Char8 tee emission/roughness, hair
  cards threshold + shell roughness)
- Harness `dev_v84da.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char1 pointed V gaya; chest shelf band + shell slab + baazu
   slab barqarar.
2. Char5 kandha safed spike slivers chhotay lekin barqarar;
   pauldron/arm seam aur chehra identity close-up par door.
3. Char8 tee soft saaya band + slab barqarar; flap kinare
   jagged tukray.
4. Char7 aankh saaf lekin slit simt, socket saaya halka,
   daadhi kinara seedha.
5. Hair strand tips patlay lekin shell helmet simt, kinara
   sakht.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
