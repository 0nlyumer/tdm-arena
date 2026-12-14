# CHAR GATE CY — hem shell rebuild, spike weight repaint, soft patch, slit aankh, hair helmet

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CW/CZ guns concurrent thay — heavy Godot/Blender
runs sequential rakhay (har run se pehle process clear honay ka
intezar, kai dafa lamba), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (cy/cy2/cy3) par dobara `--import`,
phir shots. Before/after farq sirf CY ka hai (material/runtime bhi
before ke baad lagay).

## Sab se visible pehle

1. **Char1 hem shell REBUILD + weight repaint:** naya elliptical
   abdomen/hem tube prim Char1Body mein append (Char1Shirt
   material, rewearable), bezier Hips→Spine→Spine1→Spine2 weights,
   top chest tak taper, waistband ring jeans par baithaya aur
   shell ke peechay chhupaya, purana V panel shell ke peechay
   dhakela. Idle mein torso ab musalsal hai, side gap band,
   tairta waistband ring khatam; purana pointed V shell ke oopar
   ab bhi parha jata hai aur shell slab simt hai (gap).
2. **Char5 spike kinare:** ROOT runtime `_gate_arm_c` cy ~1.51
   tha jabke Char5 bind cap centre ~1.41 — runtime scale cap ko
   17–37mm oopar utha kar pauldron/sleeve se alag karta tha.
   Centreline cy −0.10 (UpperArm/Tattoo), pauldron/strap/rivet/
   tattoo/upper-arm/sleeve-band/sleeve-top/wrap-top weights aik
   hi shoulder gradient par repaint, deltoid cap shell prims
   append (Char5Skin, gradient weights) phir seat/sikora.
   Kandha gap kam; safed spike kinare dono kandhon par chhotay
   lekin ab bhi wazeh hain (gap).
3. **Char8 soft patch self-shadow:** tee flap ke peechay + tang
   (x 0.84 phir 0.86, z peechay), flap/zip aagay, tee/flap/zip
   weights aik hi bezier gradient (zip ka Hips→Spine2 jump shear
   khatam), tee top neechay, emission lift. Patch halka soft
   band raha; tee slab aur flap jagged kinare barqarar (gap —
   merged-body self-shadow geometry/material se pura nahi gaya).
4. **Char7 slit aankh:** eyeball/iris/pupil bara, UpLid oopar,
   LoLid neechay, runtime eye_s 0.94→0.98, eye_dy oopar, brow
   drop kam. Pehli iteration mein iris shards aaye — eye scale
   wapas + eye peechay/neechay seat se shards khatam. Aankh
   saaf parhi jati hai lekin ab bhi slit simt, socket saaya
   halka barqarar (gap).
5. **Hair helmet (Char1/5/7/8):** strand grooves gehre, neechay
   kinara scallop + taper zyada. Strand tips parhay jatay hain;
   shell kinara ab bhi sakht, helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 4mm
  (before final L 3mm), sway lpalm_max 23mm (before 18 —
  sampling variance, rig nahi chhua), rpalm_max 11mm,
  clear_min 0.223 (before 0.206).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 5mm
  (before final L 4mm), sway lpalm_max 8mm (before 9),
  clear_min 0.216 (before 0.173).
- **Height parity:** head tops char1 1.633, char5 1.604,
  char7 1.605, char8 1.604, char9 1.593; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay (naye shell/cap
  prims puranay Char1Shirt/Char5Skin naam par hain).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (final runs).
- Evidence: before/after shots `screenshots/v83cy-*` (104 +
  3 composites), wide composites
  `v83cy-char78-before-after.png` (6400 wide),
  `v83cy-char5-before-after.png` (6400),
  `v83cy-char1-height-before-after.png` (6400).
  Logs `logs/cy-*.log`, `logs/cy2-*.log`, `logs/cy3-*.log`.

## Files touched (CY scope)

- `tools/free_chars/cy_glb_surgery.py`, `cy2_glb_surgery.py`,
  `cy3_glb_surgery.py`, `cy_materials.py`, `cy2_materials.py`,
  `cy_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char5 UpperArm/Tattoo
  centreline, Char7 eye_s/eye_dy/brow drop, Char8 tee emission)
- Harness `dev_v83cy.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char1 torso musalsal, side gap band; purana pointed V shell
   ke oopar barqarar, shell slab simt, baazu slab.
2. Char5 kandha safed spike kinare chhotay lekin barqarar;
   pauldron/arm seam aur chehra identity close-up par door.
3. Char8 tee soft saaya band + slab barqarar (merged-body
   self-shadow); flap kinare jagged tukray.
4. Char7 aankh saaf lekin slit simt, socket saaya halka,
   daadhi kinara seedha.
5. Hair strand tips behtar lekin shell helmet simt, kinara
   sakht.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
