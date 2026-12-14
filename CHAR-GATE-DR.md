# CHAR GATE DR — hard edge, board arm/collar, identity/fringe/neck, slit, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–DQ rounds unreleased, next content delta coordinator baad mein
bhejega. Heavy runs sequential, har dafa process-check; guns DN
blender/godot batches chal rahay thay — un ke khatam honay ka
intezar karke apnay runs chalaye, OOM nahi hua. Before shots
fresh `--import` ke baad; DR/DR2/DR3/DR4 har iteration par
dobara `--import` phir shots. (Pehli DR after-pass mein nayi
textures import nahi hui theen — safed face/panel regression
aaya; import theek karke dobara shots liye, final evidence
DR4 wali hai.)

## Sab se visible pehle

1. **Char8 hard edge soften:** panel topology dobara — top scoop
   gehra (center −68mm), top corners giray/round, side/bottom
   corners round, mota rolled top+side edge (layer 14mm), gehre
   diagonal drape folds; nayi `dr_tee8.png` (naram grey-blue
   drape, vertical stripe contrast khatam, top/side soft AO),
   tint 0.57, normal 0.30. Flap overlap aur zyada.
   **Natija: safed sakht kinara/stripes gaye, panel naram grey
   drape parha jata hai — cap ab bhi box/dome, brim ke neechay
   fringe ajeeb, skin triangle chhota baqi (gap).**
2. **Char1 board arm/collar ruffle/neck junction:** arm prim4/5
   gol section (rx/rz ratio board se ~1.35, tang), twist,
   muscle bulge/elbow dip; collar **smooth lathe rebuild**
   (rib ruffle khatam, chaura skirt kandhon mein, front dip,
   Spine2/Neck weights), DR4 collar compress+chaura;
   trapezius mound, detail-tee sleeve cap slope/seat, neck
   moti. **Ruffle gaya, baazu patla — lekin board/plank read,
   turtleneck simt, detail wings chhotay aur lambi gardan
   close-up par baqi (gap, honest).**
3. **Char5 identity/fringe/neck:** face morph aagay (cheek/jaw
   volume +, chin gol, forehead peechay, naak gol), gardan
   moti (+24% junction), trapezius/kandha uncha, tank/strap
   top raise, necklace seat; nayi `dr_face5.png` (lip paint
   naram, garam grade). Fringe pointed diagonal do iterations
   (shell+cards), side seat. **Chehra bhara, gardan pehle se
   moti/chhoti read — lekin identity reference se door, fringe
   ab bhi blunt/seedhi, side slab, munh stitch simt (gap).**
4. **Char7 slit finish:** socket rim widen + depression fill,
   eye/iris baray, up-lid/lash uncha, lo-lid neechay, brow
   seat; DR2/DR3 mein aankh band/safed regression aaya, DR4
   iris/pupil aagay + eye-white peechay karke iris wapas
   wazeh; eye-white roshan (0.90), lid tone halka. Beard cheek
   kinara feather + bottom scallop. **Iris ab dikhta hai,
   aankh pehle se khuli — heavy-lid/angry slit aur patli brow
   dash baqi (gap).**
5. **Hair/cap dome (1/5/7/8):** clump displacement, asymmetric
   crown, low-edge pointed scallop, crown flatten, cards seat;
   Char8 cap corners round + seam groove + brim droop, DR4
   cap/brim upar seat. **Kinara tootta hai; shell/cap ab bhi
   dome/helmet/box simt (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 13mm, clear_min 0.219.
- **Lobby grip Char5:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 14mm, clear_min 0.221.
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.604, char8 1.603, char9 1.594 (before 1.634/1.604/
  1.604/1.602/1.598 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay, outfit base
  body se alag.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0).
- Godot import (before + DR2/DR3/DR4) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dr-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89dr-char78-before-after.png`,
  `v89dr-char5-before-after.png`,
  `v89dr-char1-height-before-after.png`,
  `v89dr-char18-before-after.png`.
  Logs `logs/dr-*.log`, `dr2-*.log`, `dr3-*.log`, `dr4-*.log`.

## Files touched (DR scope)

- `tools/free_chars/dr_glb_surgery.py`, `dr2_…`, `dr3_…`,
  `dr4_…`, `dr_texture.py`, `dr_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dr_tee8.png`, `dr_face5.png` (nayay,
  `.import` samet)
- `project/scripts/character_look.gd` (Char8 tee, Char5 face,
  Char7 lid/eye-white; brow/eye runtime values final mein
  baseline par wapas)
- Harness `dev_v89dr.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay. (Worktree mein
  DI–DQ/guns ke puranay unreleased changes pehle se mojood hain.)

## Honest gaps (gate kyun NOT met)

1. Char8 panel naram drape, sakht kinara gaya; cap box/dome,
   brim fringe ajeeb, skin triangle chhota baqi.
2. Char1 ruffle gaya, baazu patla lekin board read, turtleneck
   simt, detail wings, lambi gardan close-up par kamzor.
3. Char5 chehra bhara/gardan moti lekin identity reference se
   door, fringe blunt, side slab, munh stitch simt.
4. Char7 iris wazeh, aankh khuli lekin heavy-lid/angry slit
   aur patli brow dash baqi.
5. Hair kinara tootta lekin shell/cap dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
