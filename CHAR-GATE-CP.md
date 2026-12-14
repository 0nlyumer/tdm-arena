# CHAR GATE CP — cloth geometry (flap mid-row/kandha/hont/hem/fringe/aankh)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CM guns concurrent thay — heavy Godot/Blender runs
sequential rakhay (CM ka after run khatam honay tak intezar kiya),
gun files nahi chhuay.

**Import discipline:** before shots se pehle `--import` (fresh,
stale cache nahi), GLB surgery ke baad har iteration par dobara
`--import`, phir shots. Before/after farq sirf CP ka hai.

## Sab se visible pehle

1. **Char8/9 flap mid-row cloth geometry:** flap/tee/zip asal
   mein 2-cluster (bottom+top ring) long-triangle strip thi —
   darmiyan koi row nahi, is liye board + jagged inner kinara.
   Ab asal geometry: triangle subdivision (LOD0 N=7: flap
   202→3400 verts / 108→5292 tris, tee 208→3424, zip 216→3456;
   LOD1 N=5, LOD2 N=4), attributes barycentric (UV/weights
   preserved, joints dominant corner), phir cloth drape —
   chest belly curve, vertical folds, inner edge curl/wave,
   sag, tee waist pinch + kinare flap ke peechay chaura + top
   collar peechay tuck + hem belt peechay, smooth normals
   recompute. Char9 flap drape shot mein parha jata hai;
   Char8 tee ab bhi rectangle simt hai aur flap saaya ka dark
   patch seenay par hai (gap).
2. **Char5 kandha shard panels:** upper-arm 3-ring coarse tube
   (63 verts) + strap flat panel subdivision (N=3: 80→720 /
   80→1404 tris), deltoid round (inner sikora/neechay, mid
   bulge), strap kandhay par lipta curve + neechay/andar,
   shirt shoulder slope laplacian + neechay, pauldron smooth.
   Pale shard panels kam lekin kandhay par safed kinare aur
   pauldron spike ab bhi hain (gap — shell rebuild chahiye).
3. **Char5 hont scallop:** mouth prim laplacian smooth (5 iter)
   + naak-neechay teeth recess + chin recess + normals
   recompute; texture naak/hont band blur + hont naram paint.
   Scallop teeth shot se khatam; hont ab bhi patlay hain,
   forehead pink band texture inpaint ke bawajood barqarar
   (texture nahi — geometry/normal crease lagta hai, gap).
4. **Char1 hem shards:** hem spike clamp curve + bottom edge
   flatten + waist band chaura/neechay + laplacian + normals.
   Pointed V hem khatam, kinara ab bhi halka jagged (gap).
5. **Fringe patchy (Char5):** hair shell/cards texture tone
   tang (patchy highlight khatam), bareek strands, material
   roughness 0.55→0.80 + tint gehra (specular safed patch
   asal wajah thi), fringe kinara tuck. Shot mein safed
   streaks khatam; strand sheet se ab bhi door (gap).
6. **Char7 aankhen saaya:** brow mota/oopar phir neechay/aagay/
   chaura (line ab parhi jati hai), lid/lash oopar, iris/
   pupil bara + eye aagay, fringe front oopar/peechay (shadow
   source), brow ridge flatten, socket texture lift, lid
   material halka skin. Catchlight/pupil parha jata hai lekin
   socket saaya ab bhi gehra, brow triangular (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L **3mm**,
  sway lpalm_max **15mm** (before 21), rpalm_max 9mm,
  lthumb_axis_max 19mm, clear_min 0.216.
- **Lobby grip Char5 (regress nahi):** base R 6 / L 9mm, final
  R 6 / L **3mm**, sway lpalm_max 16mm (before 13),
  clear_min 0.225.
- **Height parity:** head tops char1 1.634, char5 1.603, char7
  1.604, char8 1.606, char9 1.595; soles ~0; scale barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify;
  material naam nahi badlay (sirf tint/roughness).
- Char1 + Char5/7/8/9 LOD0/1/2 **extensionsRequired none** sab
  par; Char1/Char5 50 clips barqarar.
- Godot import (before + har iteration) + chars + lobby1/5
  runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v78cp-*` (104),
  wide composites `v78cp-char5-before-after.png` (6400 wide),
  `v78cp-char789-before-after.png` (9600),
  `v78cp-char1-height-before-after.png` (6400).
  Logs `logs/cp-*.log`, `logs/cp2-surgery.log`,
  `logs/cp3-surgery.log`.

## Files touched (CP scope)

- `tools/free_chars/cp_glb_surgery.py`, `cp2_glb_surgery.py`,
  `cp3_glb_surgery.py`, `gen_cp_textures.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- Textures: `vit_face5`, `vit_face7`, `vit_hair_shell5`,
  `vit_hair_cards5`, `vit_tee6`, `vit_tee9`
- `project/scripts/character_look.gd` (Char5 hair roughness/
  tint, Char8 tee tint, Char7 lid tint)
- Harness `dev_v78cp.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 tee ab bhi board rectangle; flap saaya dark patch;
   Char9 checker triangles barqarar. Mid-row geometry aa gayi
   lekin panel shape/UV asal board wajah hai.
2. Char5 kandhay safed shard kinare + pauldron spike ab bhi;
   hont patlay, forehead pink band barqarar; chehra identity
   close-up par door.
3. Char7 socket saaya ab bhi gehra; brow triangular, daadhi
   kinara seedha, munh dhaka.
4. Char1 hem kinara halka jagged, tee/hair slab barqarar;
   sway lpalm_max 15mm (zero nahi).
5. Hair fringe patchy khatam lekin strand sheet se door;
   shell kinara ab bhi sakht.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
