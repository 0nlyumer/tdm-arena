# CHAR GATE DG — panel topology rebuild, shell, kandha, slit, hair

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; DF guns concurrent thay — heavy Godot runs se pehle
blender process clear honay ka intezar kiya (aik before-chars run
DF blender batch ke saath overlap ho gaya, baqi sequential),
gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (dg/dg2/dg3) par dobara `--import`,
phir shots. Before/after farq sirf DG ka hai (material/runtime
bhi before ke baad lagay).

## Sab se visible pehle

1. **Char8 tee panel topology rebuild:** purana panel holes wala
   tha (front coverage y1.15–1.50 par 87–97%, 1096 tris edge
   >50mm). DG: naya grid panel (LOD0 29×37 front + back layer +
   edge strips, 2146v/4288t), chest curve (centre bulge, kinare
   flap ke neechay), scoop top, hem curve, bezier spine weights,
   smooth normals. Coverage ab **100%** (y1.15–1.50, top scoop
   intentional). Vertical streak holes khatam. DG2 width taper
   zyada, DG3 fold displacement khatam. Tee ab bhi safed panel
   slab simt parha jata hai (flap opening hi tang hai) aur
   harness shots mein diagonal shadow-acne rib dikhti hai
   (harness light par game wala shadow bias nahi — geometry/
   texture nahi, fold hata kar bhi barqarar rahi). Flap inner
   kinara smooth/seat, zip profile seedha.
2. **Char1 soft band + slab:** shell prim6 topology rebuild
   (12 rings, waist/chest/yoke taper y1.655 tak, pec/valley,
   neckline scoop, bezier weights; LOD0 780v/1408t), stripe
   texture ce_tee1 → de_tee_plain, normal_scale 0.30→0.18.
   Soft band + vertical stripes khatam, torso saaf smooth.
   Asal wajah mili: prim0 **707-component soup** hai — DG/DG2
   tuck ke baad DG3 sleeve zone ke ilawa saaray prim0 verts
   shell ellipse andar radial tuck (r≤0.82). Torso cape gaya
   lekin kandha/collar soup aur sleeve rings ab bhi torn
   parhay jatay hain (gap — prim0 shoulder topology rebuild
   chahiye). Baazu slab barqarar.
3. **Char5 doosra kandha safed tukra:** asal wajah weights —
   pauldron Arm 0.61 tha, idle pose mein torso se alag float
   karta tha. Shoulder assembly (pauldron/band/upperarm/tattoo/
   strap/rivets) weights repaint Spine2/Shoulder/Arm w(|x|),
   DG2 anchor aur zyada (Spine2 0.72→0.44), geometry seat
   neechay/andar, cap/upperarm/body-shoulder tuck. DG mein
   sleeve/wrap weight repaint regression aaya (neelay cylinder
   alag float) — DG2 backup se asal weights restore, sirf top
   zone Spine2 blend. DG3 rivets/strap/tattoo geometry seat
   (pehle sirf weights thay, rivets float kartay thay).
   Pauldron ab kandhay par baitha hai, rivets usi par hain;
   doosray kandhay (sleeve top) par chhota safed tukra aur
   pauldron–wrap darmiyan skin gap ab bhi hai (gap).
4. **Char7 slit:** eye topology rebuild — EyeWhite ellipsoid
   (UV sphere), iris/pupil/cornea saaf disc topology
   (fragmented tris khatam), lids/lash/brow khulay seat,
   DG2 white aagay + iris chhota taake safedi dikhe. Aankh
   saaf gol oval parhi jati hai, safedi nazar aati hai; ab
   bhi slit simt (lid opening/head pitch), socket saaya
   halka (gap).
5. **Hair helmet (Char1/5/7/8):** shell Laplacian smoothing +
   low-edge breakup (angle-alternating tips), cards seat,
   cards threshold +0.015 (7: 0.465, 8: 0.425, 5: 0.505,
   1: 0.625), Char8 hair roughness 0.92→0.96. Kinara tootta
   parha jata hai; Char8 shell ab bhi cap/helmet simt,
   Char5/7 shell helmet simt (gap).

## Verify / metrics

- **Char8 tee coverage:** before 87–97% → after **100%**
  (y1.15–1.50 raster, 1mm cells).
- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 4mm
  (before final L 3mm), sway lpalm_max 14mm (before 19),
  clear_min 0.227 (before 0.219).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 5mm
  (before final L 4mm), sway lpalm_max 8mm (before 8),
  clear_min 0.222 (before 0.226).
- **Height parity:** head tops char1 1.633, char5 1.604,
  char7 1.609, char8 1.607, char9 1.597 (before 1.633/
  1.606/1.604/1.603/1.598 — pose sampling variance, scale
  nahi chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (sab DG logs).
- Evidence: before/after shots `screenshots/v87dg-*`
  (before 52 + after 52 + after2 iteration 46, composites
  samet kul 154), wide composites
  `v87dg-char78-before-after.png` (6400 wide),
  `v87dg-char5-before-after.png` (6400),
  `v87dg-char1-height-before-after.png` (6400),
  `v87dg-char1-chest-before-after.png` (6400).
  Logs `logs/dg-*.log`, `logs/dg2-*.log`, `logs/dg3-*.log`.

## Files touched (DG scope)

- `tools/free_chars/dg_glb_surgery.py`, `dg2_glb_surgery.py`,
  `dg3_glb_surgery.py`, `dg_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1 shirt texture/
  normal, Char8 tee emission, Char7 eye tint/roughness,
  Char8 hair roughness, hair cards threshold)
- Harness `dev_v87dg.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 tee holes/streak khatam lekin panel ab bhi safed
   slab simt; flap kinare jagged tukray, top scoop par skin
   triangles.
2. Char1 torso band/stripes khatam lekin kandha/collar soup
   torn, sleeve rings, baazu slab barqarar (prim0 shoulder
   topology rebuild chahiye).
3. Char5 pauldron baitha lekin doosray kandhay safed tukra
   chhota barqarar, pauldron–wrap skin gap, chehra identity
   close-up par door.
4. Char7 aankh saaf gol lekin slit simt, socket saaya
   halka, daadhi kinara seedha.
5. Hair kinara tootta lekin shell helmet/cap simt (khaas
   Char8).
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
