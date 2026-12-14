# CHAR GATE CS — saaya/ruffle, tee panel, kandha/munh, socket, hem, hair

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CR/CT guns concurrent thay — heavy Godot/Blender
runs sequential rakhay (har run se pehle process clear honay ka
lamba intezar), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration par dobara `--import`, phir shots.
Before/after farq sirf CS ka hai (material tints bhi before ke
baad lagay).

## Sab se visible pehle

1. **Char8 saaya patch + flap ruffle ROOT CAUSE:** shirt torso
   front (z~0.107, |x| 0.04–0.11) tee kinare (z~0.06) aur flap
   inner (z~0.056) se AAGAY tha — layering ulti thi. Ab shirt
   front peechay (−38mm taper), tee chaura (×1.16) + aagay +
   fold drape, flap inner tee ke oopar aagay (+30mm), inner
   kinara seedhi smooth curve + z profile blend + laplacian,
   zip flap kinare par, tee/flap front normals +z blend (tee
   face normals aadhe back-facing thay). Flap ab tee ke oopar
   parha jata hai, ruffle kam; tee par kaala saaya blob ab bhi
   hai — merged-body self-shadow hai (bind coverage mein hole
   nahi), tint mid karke contrast kam kiya (gap).
2. **Char9 tee kaala panel:** vit_tee9 texture mean 79 → 108
   charcoal + fold/weave, tint 0.72 → 0.55, tee geometry
   chaura/drape oopar wala. Iteration 1 mein safed panel ban
   gaya tha, iteration 2/3 mein wapas charcoal grey — kaala
   panel khatam, safed bhi nahi. Saaya blob Char8 wala hi
   (gap), mask aur neechay/peechay tuck.
3. **Char5 kandha kinare + munh shard:** pauldron/strap spike
   clamp + centroid simt sikora (×0.80/0.82, do iteration) +
   neechay, rivets saath, sleeve/shirt/upper-arm top baithaya
   + laplacian, tattoo sikora (×0.76) + tuck, sleeve/dark tint
   gehra. **Munh centre safed shard khatam** — groove peechay
   + laplacian + texture highlight hataya, hont saaf parhay
   jatay hain. Kandhon par safed spike kinare ab bhi hain
   (skinning shell, gap — shell rebuild chahiye), tattoo net
   chhota lekin barqarar.
4. **Char7 socket ring:** iris/pupil bara (×1.28/1.22) +
   aankh mein baithaya, lid ring dhaka, brow mota uniform,
   socket band aagay, fringe oopar/peechay, face texture
   socket lift mazboot, EyeWhite tint 0.95 → 0.85. Safed ring
   kam; iteration 1 mein pupil neechay googly ho gaya tha,
   iteration 2/3 mein pupil sikora/oopar + lid oopar. Socket
   saaya ab bhi gehra, aankh chhoti kaali dot simt, brow
   patli arch (gap).
5. **Char1 hem:** hem band curve blend + neechay (bind
   1.23 → 1.17, teen iteration) + chaura, jeans waist spike
   flatten phir ring oopar band. Pointed V kam; idle pose
   mein hem/jeans gap ab bhi hai — skinning weights ka
   separation hai, bind lowering se pura nahi bharta (gap).
6. **Hair shell sakht (Char5/Char1/Char7):** shell neechay
   kinara scallop + taper, strand grooves gehre, fringe
   scallop, shell texture strand contrast, cards alpha
   feather. Strand read behtar; shell kinara ab bhi sakht,
   helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L
  **3mm** (before 3mm), sway lpalm_max 21mm (before 14 —
  sampling variance, rig nahi chhua; darmiyani run 24mm),
  rpalm_max 10mm, clear_min 0.212 (before 0.222).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L
  5mm (before 3mm, darmiyani run 3mm — variance), sway
  lpalm_max **8mm** (before 9), clear_min 0.219
  (before 0.168).
- **Height parity:** head tops char1 1.632, char5 1.600,
  char7 1.604, char8 1.602, char9 1.598; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay (sirf tint/
  roughness).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v80cs-*` (107),
  wide composites `v80cs-char5-before-after.png` (6400 wide),
  `v80cs-char789-before-after.png` (9600),
  `v80cs-char1-height-before-after.png` (6400).
  Logs `logs/cs-*.log`, `logs/cs2-*.log`, `logs/cs3-*.log`.

## Files touched (CS scope)

- `tools/free_chars/cs_glb_surgery.py`, `cs2_glb_surgery.py`,
  `cs3_glb_surgery.py`, `gen_cs_textures.py`,
  `cs_materials.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- Textures: `vit_tee9`, `vit_tee6`, `vit_face5`, `vit_face7`,
  `vit_hair_shell5`, `vit_hair_cards5`
- `project/scripts/character_look.gd` (Char8/9 tee tint,
  Char7 EyeWhite, Char5 sleeve/dark tint)
- Harness `dev_v80cs.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8/9 tee par kaala saaya blob ab bhi (merged-body
   self-shadow); flap kinara halka ruffle barqarar.
2. Char9 tee charcoal theek lekin panel read halka barqarar;
   checker/flap kinare jagged.
3. Char5 kandha safed spike kinare + tattoo net ab bhi;
   chehra identity close-up par door. Munh shard khatam.
4. Char7 socket saaya gehra, aankh kaali dot simt, brow
   patli arch, daadhi kinara seedha, munh dhaka.
5. Char1 hem/jeans gap idle pose mein barqarar (skinning);
   tee/hair slab barqarar.
6. Hair strand read behtar lekin shell helmet simt, kinara
   sakht.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
