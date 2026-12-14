# CHAR GATE DP — slab/gap/triangles, board arm/collar, pauldron/face, socket, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live APK v5.10.0 / Content v14;
DI–DO rounds unreleased, next content delta coordinator baad mein
bhejega. Heavy runs se pehle process-check (blender/godot clear)
har dafa; before shots fresh `--import` ke baad, har iteration
(DP/DP2/DP3) par dobara `--import` phir shots. Guns DN ke modified
files mojood thay lekin process clear tha; guns nahi chhuay.

## Sab se visible pehle

1. **Char8 slab/gap/triangles finish:** panel topology dobara —
   chaura (half ~0.118 top), top kinara aagay (wrap top par kam)
   taake flap/zip se mile, top sides unchay + scoop center,
   gehre diagonal drape folds, bust two-lobe, asymmetric hem;
   nayi `dp_tee8.png` (gehra grey drape fold/seam/hem shading),
   tint 0.63, normal 0.30. Flap inner kinara andar+aagay panel
   par overlap, zip flap kinara par seat. Body chest top-sides
   aur tuck. **Natija: top skin triangles khatam, dark gap strip
   taqreeban band, panel drape/grey parha jata hai — lekin halka
   slab simt aur top kinara sakht baqi (gap).**
2. **Char1 board arm + collar ring + neck speck:** prim4 arm
   elliptical section aur gehra (side tang rx clamp 34mm, front
   bulge, muscle profile, DP2 screen-width tang), shoulder cap
   slope/smooth, shell tops tuck. Collar asal mein 6mm moti flat
   disc (radius 101mm) thi — **ribbed neck band topology rebuild**
   (torus tube, front dip, Spine2/Neck weights 0.60/0.40);
   DP2/DP3 band seat + shirt top collar tak raise (saucer
   detail-tee/prim6 flare tha, tuck/raise se gaya). Neck safed
   speck gaya. **Baazu patla lekin board/plank read halka baqi;
   collar ab flat ring nahi lekin band/donut simt baqi (gap).**
3. **Char5 pauldron fin + face identity step:** pauldron top
   edge roll-down + despike, strap clamp, rivets 0.52 shrink +
   neechay, skin patch tuck, metal tint gehra (0.44,0.37,0.29);
   DP2/DP3 fin hard clamp (y≤~1.398). Face geometry morph
   (BV F1/F3–F6/B3 simt): cheek/jaw volume +, chin chhoti/gol,
   face-height compress eye-line ki taraf, forehead kam, naak
   tip gol/chauri, hont bharay (mouth x1.09 + aagay), brow
   ghani/neechay (DP2 block fix), gardan/trapezius moti; nayi
   `dp_face5.png` (vit_face5 derived garam grade, blush/freckle/
   lip mazboot, pore noise), tint garam (0.88,0.78,0.70).
   **Chehra bhara/garam, reference simt qadam — lekin identity
   close-up par ab bhi door, fringe blunt, pauldron safed fin
   chhota baqi (gap, honest).**
4. **Char7 socket/heavy-lid geometry:** socket rim radial widen
   (opening chaura), depression fill, brow ridge flatten, eye
   assembly aagay, up-lid margin seat, lo-lid neechay, brow
   uncha/peechay; lid material skin tone (0.70,0.54,0.43 —
   safed patch source tha). DP mein lid patch/slit regression
   aaya, DP2 lid up/back seat se patch gaya; DP3 iris/pupil
   bara + lash patli. **Socket saaya halka, aankh pehle se
   khuli — heavy-lid/slit read halka baqi (gap).** Emission
   masking nahi chhua.
5. **Hair/cap dome (1/5/7/8):** clump displacement mazboot +
   asymmetric mass/crown, low-edge scallop/radial break gehra,
   crown flatten, cards tips alternating; Char5 side-part
   fringe sweep + DP3 scallop; Char8 cap seam groove + crown
   flatten + brim droop (DP crown safed patch regression DP2
   cap raise/cover se theek). **Kinara tootta hai; shell/cap
   ab bhi dome/helmet simt (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 21mm, clear_min 0.220.
- **Lobby grip Char5:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 9mm, clear_min 0.230.
- **Height parity:** head tops char1 1.633, char5 1.602,
  char7 1.607, char8 1.606, char9 1.597 (before 1.632/1.604/
  1.604/1.606/1.594 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay, outfit base
  body se alag.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0).
- Godot import (before + DP/DP2/DP3 har iteration) + chars +
  lobby1/5 runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89dp-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89dp-char78-before-after.png`,
  `v89dp-char5-before-after.png`,
  `v89dp-char1-height-before-after.png`,
  `v89dp-char18-before-after.png`.
  Logs `logs/dp-*.log`, `dp2-*.log`, `dp3-*.log`.

## Files touched (DP scope)

- `tools/free_chars/dp_glb_surgery.py`, `dp2_…`, `dp3_…`,
  `dp_texture.py`, `dp_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dp_tee8.png`, `dp_face5.png` (nayay)
- `project/scripts/character_look.gd` (Char8 tee, Char5 face/
  mouth/metal, Char7 lid material)
- Harness `dev_v89dp.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay. (Worktree mein
  DI–DO/guns ke puranay unreleased changes pehle se mojood hain.)

## Honest gaps (gate kyun NOT met)

1. Char8 triangles khatam, gap taqreeban band, lekin panel
   halka slab simt + top kinara sakht.
2. Char1 baazu patla lekin board read halka; collar band/
   donut simt, neck junction close-up par kamzor.
3. Char5 pauldron fin chhota baqi; chehra bhara/garam lekin
   identity reference se door, fringe blunt/helmet simt.
4. Char7 socket saaya/heavy-lid halka, daadhi kinara sakht.
5. Hair kinara tootta lekin shell/cap dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
