# CHAR GATE CQ — tee board/saaya, checker, kandha/hont/forehead, socket/brow, hem, hair

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CM/CR guns concurrent thay — heavy Godot/Blender
runs sequential rakhay (har run se pehle process clear honay ka
intezar, kai dafa lamba), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration par dobara `--import`, phir shots.
Before/after farq sirf CQ ka hai (material tints bhi before ke
baad lagay).

## Sab se visible pehle

1. **Char5 forehead pink band ROOT CAUSE mil gaya:** glTF UV
   v = image y fraction hai (ulta nahi). CO/CP lip paint image
   y 0.326 par thi = forehead/brow UV (v ~0.30); asal mouth
   v 0.661 hai, jahan CP ne "forehead inpaint" kiya tha. Ab
   forehead ellipse skin grain se mitaya, hont asal mouth
   y 0.661 par paint + geometry bulge/groove. Shot mein band
   khatam, hont parhay jatay hain; munh centre par safed
   shard ab bhi hai (gap).
2. **Char9 checker triangles:** flap UV anisotropic thi
   (u range 1.28 / v range 2.34, long-triangle diagonal).
   Ab flap/pocket/sleeve UV planar (x/y, square ~45mm, torso
   se match), checker contrast naram + weave. Shot mein
   squares asal square hain, triangles khatam. Tee scoop
   drape + charcoal lift, mask neechay/peechay; tee ab bhi
   kaala panel simt hai (gap).
3. **Char8 tee board + flap saaya:** tee silhouette neck
   scoop/hem curve/waist pinch, centre bulge, kinare wrap-back,
   fold ridges; flap inner kinara peechay curl + laplacian
   smooth, flap UV planar (quilt diamonds regular), zip
   peechay, tee tint/fold normal. Grey rectangle khatam,
   scoop tee parha jata hai; flap saaya ka dark patch seenay
   par ab bhi hai aur flap kinara ruffle simt hai (gap).
4. **Char5 kandha shard:** pauldron disc chapta plate
   (y scale 0.52) neechay/andar + rivets saath, sleeve top
   shard baithaya, shirt shoulder slope, upper-arm top
   neechay, tattoo tuck, sleeve/dark tint gehra. Pale shard
   panels kam; kandhon par safed kinare aur tattoo net ab
   bhi hain (gap — shell rebuild chahiye).
5. **Char7 socket saaya/brow:** brow wedge profile (inner
   2mm / mid 8mm) pehle arch band, iteration 2 mein seedhi
   uniform band; eye aagay phir googly par thoda wapas, lid
   oopar, fringe oopar/peechay, socket band aagay, face
   texture socket lift asal eye y 0.439 par, lid tint halka.
   Brow triangle khatam lekin ab patli lakeer hai; socket
   saaya ab bhi gehra, aankh ring/googly simt (gap).
6. **Char1 hem jagged:** hem band curve blend + jeans tuck +
   laplacian, sleeve shard andar, tee fold texture/tint.
   Pointed V kam; kinara ab bhi halka jagged (gap).
7. **Hair strand (Char5/Char1):** shell radial strand grooves
   + fringe scallop, shell/cards texture bareek streaks
   wazeh. Strand read behtar; shell kinara ab bhi sakht,
   helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 4mm
  (before 3mm), sway lpalm_max **14mm** (before 17),
  rpalm_max 10mm, clear_min 0.188 (before 0.223 — sway
  sampling variance, rig nahi chhua).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L
  **3mm** (before 4mm), sway lpalm_max **9mm** (before 16),
  clear_min 0.175 (before 0.228, variance note oopar).
- **Height parity:** head tops char1 1.633, char5 1.600,
  char7 1.607, char8 1.605, char9 1.593; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay (sirf tint/
  roughness/normal scale).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v79cq-*` (110),
  wide composites `v79cq-char5-before-after.png` (3584 wide),
  `v79cq-char789-before-after.png` (5376),
  `v79cq-char1-height-before-after.png` (3584).
  Logs `logs/cq-*.log`, `logs/cq2-*.log`.

## Files touched (CQ scope)

- `tools/free_chars/cq_glb_surgery.py`, `cq2_glb_surgery.py`,
  `gen_cq_textures.py`, `gen_cq2_textures.py`,
  `cq_materials.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- Textures: `vit_face5`, `vit_face7`, `vit_tee6`, `vit_tee9`,
  `vit_check9`, `vit_bomber8`, `vit_hair_shell5`,
  `vit_hair_cards5`, `ce_tee1`
- `project/scripts/character_look.gd` (Char8/9 tee, Char5
  sleeve/dark, Char7 lid/hair, Char1 shirt tint)
- Harness `dev_v79cq.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 flap saaya dark patch ab bhi; flap kinara ruffle,
   tee fold blotch halka barqarar.
2. Char9 checker squares theek lekin tee kaala panel simt;
   mask diamond top par halka dikhta hai.
3. Char5 kandha safed kinare + tattoo net ab bhi; munh
   centre safed shard; chehra identity close-up par door.
4. Char7 socket saaya gehra, brow patli lakeer, aankh
   ring/googly, daadhi kinara seedha, munh dhaka.
5. Char1 hem kinara halka jagged, tee/hair slab barqarar.
6. Hair strand read behtar lekin shell helmet simt, kinara
   sakht.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
