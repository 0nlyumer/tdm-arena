# CHAR GATE DJ — slab/top, caps/neck/baazu, notch/flap, socket, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; DI guns concurrent thay, phir DK round bhi darmiyan
shuru ho gaya — heavy runs se pehle blender/godot clear honay ka
intezar kiya, lekin naye gun rounds ki wajah se kuch runs overlap
ho gaye (before lobby5, dj2/dj3 import/chars). Gun files nahi chhuay.

**Import discipline:** before shots se pehle fresh `--import`,
surgery ke baad har iteration (dj/dj2/dj3) par dobara `--import`,
phir shots. Before/after farq sirf DJ ka hai (material/runtime
bhi before ke baad lagay).

## Sab se visible pehle

1. **Char8 slab top triangles + flap jagged:** tee panel dobara
   (chaura top flap inner 0.081 ke neechay, uncha kinara, gehra
   side wrap, waist taper, cloth fold; LOD0 2418v/4832t), nayi
   fold/crease texture `dj_tee8.png`, tint neechay, emission
   0.12→0.06, normal halka. Top skin triangles khatam. Flap
   inner kinara laplacian + bahar clamp + tee peechay seat
   (dj/dj2/dj3) — spikes chhotay lekin mid-flap jagged tukray
   barqarar (gap). Panel ab bhi safed slab simt.
2. **Char1 caps balloon + neck torn + baazu slab:** detail
   rebuild (yoke + flat deltoid caps radii kam + patlay cuff),
   collar seat, prim0 gehra tuck (r≤0.66, y≤1.585), prim4 arm
   taper/elliptical (radius cap + dj2 20% aur), stray shard
   tuck, neck laplacian/shrink. Caps balloon kam, neck torn
   triangles chhotay; baazu ab bhi slab simt, neck par halka
   safed tukra + stray line shard barqarar (gap).
3. **Char5 sleeve notch + neck flap:** SleeveR/WrapL inner-top
   extend/raise (dj+dj2 kul ~64mm in, ~46mm up) + top-edge
   laplacian + weights Spine2 blend (b≤0.94), upperarm top
   raise, head-bottom flare shrink/seat, body chest-top shirt
   andar seat. Neck flap/bib bohat chhota, necklace saaf parha
   jata hai; sleeve top notch chhota barqarar, neck bib halka
   barqarar (gap).
4. **Char7 socket saaya:** eye aagay/uncha (white z 0.079,
   ry 0.0185), iris/pupil aagay, lids/brow khulay, head socket
   depression fill, lid tint halka, EyeWhite emission lift
   (dj2 mein crescent dekh kar 0.35→0.18). Aankh gol khuli,
   safedi saaf; socket saaya halka barqarar (gap).
5. **Hair helmet cap dome (1/5/7/8):** shell shrink + mazboot
   strand groove + low-edge scallop, cards top volume/low seat,
   cards threshold +0.02 (7: 0.505, 8: 0.465, 5: 0.545,
   1: 0.665), shell UV scale 2.0–2.3, specular 0.05/roughness
   0.99. Char8 cap dome flatten + panel seam groove — dj mein
   cap top safed patch regression aaya, dj2 cap raise se fix.
   Kinara tootta parha jata hai; shell/cap ab bhi dome/helmet
   simt (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L 7mm, final R 6 / L 3mm
  (before final L 4mm), sway lpalm_max 11mm (before 18),
  clear_min 0.197 (before 0.225 — pose sampling variance).
- **Lobby grip Char5:** base R 6 / L 9mm, final R 6 / L 3mm
  (before final L 5mm), sway lpalm_max 9mm (before 13),
  clear_min 0.168 (before 0.185 — pose sampling variance).
- **Height parity:** head tops char1 1.632, char5 1.601,
  char7 1.606, char8 1.603, char9 1.594 (before 1.632/1.601/
  1.605/1.603/1.597 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips
  barqarar.
- Godot import (before + har iteration + final) + chars +
  lobby1/5 runs exit 0, script error 0 (sab DJ logs).
- Evidence: before/after shots `screenshots/v89dj-*`
  (before 52 + after 52 + composites 4 = 108), wide composites
  `v89dj-char78-before-after.png` (6400 wide),
  `v89dj-char5-before-after.png` (6400),
  `v89dj-char1-height-before-after.png` (6400),
  `v89dj-char18-before-after.png` (6400).
  Logs `logs/dj-*.log`, `logs/dj2-*.log`, `logs/dj3-*.log`.

## Files touched (DJ scope)

- `tools/free_chars/dj_glb_surgery.py`, `dj2_glb_surgery.py`,
  `dj3_glb_surgery.py`, `dj_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dj_tee8.png` (nayi, fold/crease)
- `project/scripts/character_look.gd` (Char8 tee texture/tint/
  emission/normal, Char7 lid/EyeWhite emission, hair shell
  specular/roughness/UV scale, Char8Cap calm, cards threshold)
- Harness `dev_v89dj.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 top triangles khatam lekin panel ab bhi safed slab
   simt; mid-flap jagged spikes barqarar.
2. Char1 caps balloon kam lekin baazu slab barqarar, neck
   safed tukra + stray line shard halka barqarar.
3. Char5 neck flap chhota lekin sleeve top notch + neck bib
   halka barqarar, chehra identity close-up par door.
4. Char7 aankh khuli gol lekin socket saaya halka, daadhi
   kinara ab bhi sakht.
5. Hair kinara tootta lekin shell/cap dome/helmet simt
   (khaas Char8 cap, Char5/7 shell).
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
