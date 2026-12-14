# CHAR GATE DE — soft shelf slab, slivers, streak slab, slit, hair helmet

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; DD guns concurrent thay — heavy Godot runs
sequential rakhay (har run se pehle process clear honay ka lamba
intezar), gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (de/de2/de3/de4) par dobara
`--import`, phir shots. Before/after farq sirf DE ka hai
(material/runtime bhi before ke baad lagay). Aik dafa runtime
restart ne lobby5-before run kaat diya — dobara chalaya.

## Sab se visible pehle

1. **Char1 soft shelf + slab:** asal wajah — prim0 front z
   y<1.45 par shell se ~100mm peechay tha (z~0.01 vs shell
   0.11), crossing zone scallop shelf banata tha. DE: prim0
   front blend-zone shell profile par uthaya, shell rings
   chest-dense redistribute, fold amplitude aadha, halka
   pec/valley. DE2: crumple facet patch aaya — Laplacian
   smooth zone mein + z halka peechay. DE3: prim0 zone shell
   ke peechay taake visible surface smooth shell ho. Shelf
   band naram/seedha hua lekin soft band + shell slab +
   baazu slab barqarar (gap).
2. **Char5 slivers dono kandhay:** skin cap prim1 upper-arm
   ke andar pura tuck, sleeve top rim + pauldron/band skirt
   drop/flare, tattoo card shrink/drop, wrap top + shirt
   shoulder + body shoulder top tuck (de2/de3), skin
   roughness 0.68→0.78, specular 0.10→0.06. Aik kandhay ka
   sliver gaya/chhota, doosray par chhota safed tukra ab bhi
   hai (gap — shell rebuild chahiye).
3. **Char8 streak + tee slab:** pehle texture shak tha —
   ce_tee3 vertical stripes hata kar de_tee_plain (stripe-free)
   lagaya, streak barqarar; phir saaray tee normals analytic
   + emission lift, streak barqarar. Asal wajah sabit hui:
   tee front panel mein vertical holes hain (front verts sirf
   285/3424, columns ke darmiyan gaps), peechay dark jacket
   dikhta hai. DE3 panel-flatten koshish holes band nahi kar
   saki aur slab barha — DE4 mein panel peechay+tang karke
   slab wapas liya. Streak holes + tee slab barqarar (gap —
   tee panel topology rebuild chahiye).
4. **Char7 slit:** EyeWhite/iris/pupil vertical khula
   (sy 1.16/1.18/1.12), centre halka neechay (1.836), eye
   aagay socket se bahar, lids naye kinaron par seat, runtime
   sy7 1.08→1.02. Aankh pehle se khuli parhi jati hai lekin
   ab bhi slit simt, socket saaya halka (gap).
5. **Hair helmet (Char1/5/7/8):** shell Laplacian smoothing
   (2 iter, top preserve — spike/groove naram), cards seat
   andar, cards threshold +0.02 (7: 0.45, 8: 0.41, 5: 0.49,
   1: 0.61). Kinara naram parha jata hai; shell ab bhi
   helmet simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 4mm
  (before final L 3mm), sway lpalm_max 16mm (before 21),
  clear_min 0.226 (before 0.224).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 3mm
  (before final L 4mm), sway lpalm_max 14mm (before 9 —
  sampling variance, rig nahi chhua), clear_min 0.195
  (before 0.175).
- **Height parity:** head tops char1 1.634, char5 1.602,
  char7 1.606, char8 1.603, char9 1.596; soles ~0; scale
  barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (sab DE logs).
- Evidence: before/after shots `screenshots/v86de-*` (108,
  composites samet), wide composites
  `v86de-char78-before-after.png` (6400 wide),
  `v86de-char5-before-after.png` (6400),
  `v86de-char1-height-before-after.png` (6400),
  `v86de-char1-chest-before-after.png` (6400).
  Logs `logs/de-*.log` … `logs/de4-*.log`.

## Files touched (DE scope)

- `tools/free_chars/de_glb_surgery.py`, `de2_glb_surgery.py`,
  `de3_glb_surgery.py`, `de_composites.py` (nayay; de4 tee
  slab-undo inline script, log mein darj)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/de_tee_plain.png` (nayi, stripe-free)
- `project/scripts/character_look.gd` (Char8 tee texture/
  emission, Char5 skin roughness/specular, Char7 sy7, hair
  cards threshold)
- Harness `dev_v86de.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char1 shelf soft band + shell slab + baazu slab barqarar.
2. Char5 aik kandhay par chhota safed sliver barqarar;
   pauldron/arm seam aur chehra identity close-up par door.
3. Char8 tee vertical streak holes + slab barqarar (panel
   topology rebuild chahiye); flap kinare jagged tukray.
4. Char7 aankh khuli lekin slit simt, socket saaya halka,
   daadhi kinara seedha.
5. Hair kinara naram lekin shell helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
