# CHAR GATE DL — panel/flap, arm/shard/neck, notch/bib, socket, dome

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live APK v5.10.0 / Content v14;
DI/DJ/DK/DM unreleased, delta coordinator baad mein bhejega.

**Continuation note:** pehla DL child restart-drain par error ho
gaya tha. Partial-state audit (evidence): `dl_glb_surgery.py` +
`dl2_glb_surgery.py` + `dl_composites.py` mojood, CHAR-GATE-DL.md
nahi tha; Char1/5/7/8 GLB (LOD0/1/2) modified, Char9 nahi;
before shots (fresh import ke baad) + DL/DL2 after chars shots +
DL lobby shots mojood, DL2 lobby/composites/doc baqi thay. GLBs
parse theek, extensionsRequired none — koi half-broken file nahi
mili, restore ki zaroorat nahi pari. DM guns ka Godot export
chal raha tha, us ke clear honay ke baad hi heavy runs kiye.
Continuation mein DL3/DL4/DL5 iterations lagay (neechay), har
iteration fresh `--import` ke baad shots.

## Sab se visible pehle

1. **Char8 panel slab + mid-flap jagged spikes:** DL panel drape
   topology dobara (bust two-lobe, side wrap, asymmetric folds,
   wavy hem), nayi `dl_tee8.png`. Teeth DL/DL2 flap clamp se nahi
   gayi — DL3 flap strip smooth parametric rebuild (828v/1620t,
   front+back+edge, weights nearest-old) ke baad bhi teeth rahi,
   root-cause asal mein **Char8Shirt opening edge** thi; DL4 shirt
   front inner band smooth edge (|x|≥~0.107) clamp + laplacian —
   **teeth khatam**. DL5 flap strip andar/aagay seat gap cover
   ke liye. Panel ab bhi safed slab simt, flap/shirt darmiyan
   dark gap strip + top skin triangles halke barqarar (gap).
2. **Char1 arm slab + white shard/line + neck torn:** DL prim4
   long-tri (>100mm edge, line shard root-cause) topology se
   hataye, elliptical section + taper; DL2 board tang; DL3 front
   bulge curvature + collar donut flatten + prim6 neck-top tuck;
   DL4 arm perp taper 20%. Baazu patla/round-tar lekin ab bhi
   slab simt, collar ring halka, neck par chhota safed speck
   barqarar (gap).
3. **Char5 sleeve notch + light neck bib:** DL/DL2 sleeve/wrap
   inner-top extend/raise + bib collapse shirt andar; DL3
   WrapL/SleeveR/Pauldron outlier despike; DL4 WrapL fin
   fold-down. Bib taqreeban khatam (halka patch), fin gaya;
   kandha notch + pauldron safed spikes halke barqarar (gap).
4. **Char7 socket shadow:** DL up-lid shelf/lo-lid seat, socket
   fill, brow flatten, emission kam (masking nahi); DL3 up-lid
   raise + iris 0.86 + eye-white aagay. Aankh khuli, safedi
   nazar aati hai; socket saaya + heavy-lid read halka barqarar,
   brow upar safed line (gap).
5. **Hair helmet/cap dome (1/5/7/8):** DL clump displacement +
   groove + scallop, cards top volume, Char8 cap flatten/widen/
   seam, DL2 cap raise (safed patch fix). Kinara tootta hai;
   shell/cap ab bhi dome/helmet simt (gap, honest).

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (DJ baseline R6/L3),
  sway lpalm_max 22mm, clear_min 0.221.
- **Lobby grip Char5:** final R 6 / L 3mm (DJ baseline R6/L3),
  sway lpalm_max 16mm, clear_min 0.218.
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.608, char8 1.604, char9 1.594 (DJ 1.632/1.601/1.606/
  1.603/1.594 — pose sampling variance, scale nahi chhua);
  soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after 10); material naam nahi badlay, outfit base
  body se alag.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar.
- Godot import (before + DL/DL2/DL3/DL4/DL5 har iteration) +
  chars + lobby1/5 runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v90dl-*`
  (before 52 + after 52), wide composites 6400:
  `v89dl-char78-before-after.png`, `v89dl-char5-before-after.png`,
  `v89dl-char1-height-before-after.png`,
  `v89dl-char18-before-after.png` (v90dl naam walay bhi refresh).
  Logs `logs/dl-*.log`, `dl2-*.log`, `dl3-*.log`, `dl4-*.log`,
  `dl5-*.log`.

## Files touched (DL scope)

- `tools/free_chars/dl_glb_surgery.py`, `dl2_…`, `dl3_…`,
  `dl4_…`, `dl5_…`, `dl_composites.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/assets/textures/dl_tee8.png` (nayi)
- `project/scripts/character_look.gd` (DL material/runtime)
- Harness `dev_v90dl.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 teeth khatam lekin panel slab simt; dark gap strip +
   top skin triangles halke barqarar.
2. Char1 baazu patla lekin slab simt; collar ring + neck safed
   speck halka barqarar.
3. Char5 bib/fin taqreeban khatam lekin kandha notch + pauldron
   spikes halke barqarar.
4. Char7 aankh khuli lekin socket saaya/heavy-lid halka, daadhi
   kinara sakht.
5. Hair kinara tootta lekin shell/cap dome/helmet simt.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
