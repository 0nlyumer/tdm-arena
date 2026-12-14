# CHAR GATE DO — panel/gap/triangles, arm/neck, notch/spikes, socket, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live APK v5.10.0 / Content v14;
DI/DJ/DK/DL/DM/DN unreleased, delta coordinator baad mein bhejega.
Heavy runs se pehle process-check (blender/godot clear) har dafa;
before shots fresh `--import` ke baad, har iteration (DO/DO2/DO3)
par dobara `--import` phir shots.

## Sab se visible pehle

1. **Char8 white slab + dark gap strip + top skin triangles:**
   panel topology dobara — chaura (half ~0.102, flap ke neechay
   overlap), gehra side wrap (kinara z peechay), bust two-lobe +
   diagonal drape folds gehre, top sides unchay, asymmetric hem;
   nayi `do_tee8.png` (grey drape fold/seam/hem shading, DO2 mein
   fold contrast naram — pehli zebra zyada thi), tint 0.68,
   emission 0.03→0.015, normal 0.35. Flap inner kinara panel par
   overlap seat (andar+aagay). Skin triangles root-cause Char8Body
   chest verts thay — DO2/DO3 chest tuck (z peechay). Panel ab
   fold/drape parha jata hai, gap strip patli; top skin triangles
   chhotay lekin halke barqarar, panel ab bhi halka slab simt (gap).
2. **Char1 arm slab + neck white speck:** prim4 arm cylindricalize
   (perp frame: side tang, front gehra elliptical bulge, muscle
   bulge profile, DO2 anisotropic radius), prim6/prim0/detail-tee
   top tuck aur gehra, collar tang+neechay (DO mein saucer
   regression aaya, DO2/DO3 seat theek kiya — collar ring ab bhi
   flat disc simt). Baazu patla/round-tar lekin board read halka
   barqarar; neck safed speck chhota barqarar (gap).
3. **Char5 shoulder notch + pauldron spikes:** SleeveR/WrapL
   inner-top seat (floating pointy top kandhay par, round),
   upperarm top fill, pauldron outlier despike + rivets shrink.
   DO2 mein SleeveR long-tri drop se sleeve topology tooti thi —
   DO3 ring-grid (8×25 / LOD 8×19, 8×15) tris dobara bana kar
   restore, shot verify. Notch chhota; pauldron oopar safed fin/
   shard halka barqarar (gap).
4. **Char7 socket shadow (geometry only):** socket depression fill
   aur gehra, brow ridge flatten, brow uncha/peechay, lo-lid
   neechay. DO mein up-lid neechay karne se brow ke neechay safed
   patch regression aaya — DO2 up-lid/lash wapas uncha+peechay
   tuck, patch gaya. Aankh khuli; socket saaya + heavy-lid/slit
   read halka barqarar (gap). Emission masking nahi chhua.
5. **Hair/cap dome (1/5/7/8):** clump displacement mazboot +
   asymmetric mass, low-edge scallop/radial break, crown flatten,
   cards top volume/low seat; Char8 cap panel seam groove gehra +
   crown flatten. Kinara tootta hai; shell/cap ab bhi dome/helmet
   simt (gap, honest).

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (DL baseline R6/L3),
  sway lpalm_max 19mm, clear_min 0.219.
- **Lobby grip Char5:** final R 6 / L 5mm (DL R6/L3 — pose
  sampling variance), sway lpalm_max 13mm, clear_min 0.221.
- **Height parity:** head tops char1 1.632, char5 1.602,
  char7 1.601, char8 1.602, char9 1.592 (before 1.633/1.599/
  1.602/1.602/1.591 — pose sampling variance, scale nahi chhua);
  soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay, outfit base
  body se alag.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar.
- Godot import (before + DO/DO2/DO3 har iteration) + chars +
  lobby1/5 runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89do-*`
  (before 46 + after 46 + lobby 6), wide composites 6400:
  `v89do-char78-before-after.png`, `v89do-char5-before-after.png`,
  `v89do-char1-height-before-after.png`,
  `v89do-char18-before-after.png`.
  Logs `logs/do-*.log`, `do2-*.log`, `do3-*.log`.

## Files touched (DO scope)

- `tools/free_chars/do_glb_surgery.py`, `do2_…`, `do3_…`,
  `do_texture.py`, `do_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/do_tee8.png` (nayi)
- `project/scripts/character_look.gd` (Char8 tee texture/tint/
  emission/normal)
- Harness `dev_v89do.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 panel drape parha jata lekin halka slab simt; dark gap
   strip patli + top skin triangles chhotay barqarar.
2. Char1 baazu round-tar lekin board read + collar flat ring +
   neck safed speck halka barqarar.
3. Char5 notch chhota lekin pauldron safed fin/shard halka
   barqarar; chehra identity close-up par reference se door.
4. Char7 socket saaya/heavy-lid halka, daadhi kinara sakht.
5. Hair kinara tootta lekin shell/cap dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
