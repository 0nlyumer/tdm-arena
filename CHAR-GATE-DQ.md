# CHAR GATE DQ — slab/top edge, board arm/collar, identity/fringe/fin, heavy-lid/beard, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live APK v5.10.0 / Content v14;
DI–DP rounds unreleased, next content delta coordinator baad mein
bhejega. Heavy runs se pehle process-check har dafa; guns DN
blender batches chal rahay thay — lambay intezar ke baad apnay
runs sequential chalaye (aik waqt mein aik godot), OOM nahi hua.
Before shots fresh `--import` ke baad, DQ aur DQ2 har iteration
par dobara `--import` phir shots.

## Sab se visible pehle

1. **Char8 slab/top edge:** panel topology dobara — kamar tang,
   bust chaura, top halka tang (rectangle slab toota), gehra
   side wrap, diagonal drape folds aur gehre, top scoop gehra
   (center −56mm) + rolled top edge, asymmetric hem; nayi
   `dq_tee8.png` (gehra grey-blue drape, fold/seam/hem shading
   mazboot), tint 0.60, normal 0.38. Flap overlap seat.
   **Natija: panel ab drape/kapra parha jata hai, safed slab
   gaya, top kinara scoop/roll hai — halka sakht kinara aur
   kinaron par gap simt baqi (gap).**
2. **Char1 board arm/collar donut/neck junction:** collar
   **lathe profile rebuild** (skirt flare shirt mein ghulay,
   tang band gardan par, top roll, front dip, Spine2/Neck
   weights y-gradient); DQ mein turtleneck uncha tha, DQ2
   height compress + chaura — donut float gaya. Shirt/shell
   top skirt ke neechay tuck, shoulder cap slope. Arm prim4
   elliptical clamp tang (rx ~33mm) + twist profile + muscle
   bulge/elbow dip; DQ2 forearm prim5 bhi elliptical clamp.
   **Baazu patla, collar donut nahi — lekin board/plank read
   halka baqi, collar ruffle simt, neck junction close-up par
   ab bhi kamzor (gap, honest).**
3. **Char5 identity/fringe/fin:** fin ka root-cause rivets thay
   (y 1.401–1.415, pauldron clamp 1.398 se oopar) — rivets
   22mm neechay seat + shrink, pauldron/strap clamp 1.390,
   metal tint gehra (0.36,0.30,0.24). **Safed fin gaya.**
   Face morph aagay: cheek/jaw volume +, chin unchi/gol,
   forehead peechay, naak tip gol, hont bharay, aankh/iris
   baray, lid uncha, brow arch, gardan/trapezius moti + kandha
   uncha (gardan chhoti read); nayi `dq_face5.png` garam grade
   + freckle/blush, hair tint gehra copper. Fringe diagonal
   sweep do iterations (DQ+DQ2). **Chehra bhara/garam, fin
   khatam — lekin identity close-up par reference se door,
   fringe ab bhi blunt/seedhi simt, gardan lambi (gap).**
4. **Char7 heavy-lid/beard edge:** socket rim widen + depression
   fill aur gehra, brow ridge peechay/uncha, eye/iris do
   iterations baray (y ×1.18 phir ×1.14) + aagay, up-lid/lash
   uncha+peechay, lo-lid neechay, brow patla/uncha; lid skin
   tone halka, eye-white roshan. Beard cheek top kinara 20mm
   neechay feather + andar, bottom scallop, shell smooth.
   **Aankh pehle se khuli, daadhi kinara naram — heavy-lid/
   slit read halka baqi (gap).**
5. **Hair/cap dome (1/5/7/8):** clump displacement + asymmetric
   mass/crown, low-edge scallop/radial break, crown flatten,
   cards seat; Char8 cap seam groove + side droop + front
   cover (skin triangle chhota), DQ mein crown safed patch
   regression aaya, DQ2 cap crown raise/expand se theek.
   **Kinara tootta hai; shell/cap ab bhi dome/helmet simt
   (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (before R6/L3),
  sway lpalm_max 9mm, clear_min 0.214.
- **Lobby grip Char5:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 13mm, clear_min 0.230.
- **Height parity:** head tops char1 1.633, char5 1.604,
  char7 1.604, char8 1.605, char9 1.597 (before 1.634/1.604/
  1.603/1.604/1.599 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay, outfit base
  body se alag.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0).
- Godot import (before + DQ + DQ2) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dq-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89dq-char78-before-after.png`,
  `v89dq-char5-before-after.png`,
  `v89dq-char1-height-before-after.png`,
  `v89dq-char18-before-after.png`.
  Logs `logs/dq-*.log`, `dq2-*.log`.

## Files touched (DQ scope)

- `tools/free_chars/dq_glb_surgery.py`, `dq2_…`,
  `dq_texture.py`, `dq_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dq_tee8.png`, `dq_face5.png` (nayay)
- `project/scripts/character_look.gd` (Char8 tee, Char5 face/
  hair/metal, Char7 lid/eye-white)
- Harness `dev_v89dq.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay. (Worktree mein
  DI–DP/guns ke puranay unreleased changes pehle se mojood hain.)

## Honest gaps (gate kyun NOT met)

1. Char8 panel drape parha jata, slab gaya; top kinara halka
   sakht, cap skin triangle chhota baqi.
2. Char1 baazu board read halka; collar donut gaya lekin
   ruffle simt, neck junction close-up par kamzor.
3. Char5 fin khatam, chehra bhara/garam lekin identity
   reference se door, fringe blunt, gardan lambi.
4. Char7 aankh khuli lekin heavy-lid/slit halka, daadhi
   kinara ab bhi sakht simt.
5. Hair kinara tootta lekin shell/cap dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
