# CHAR GATE EC — brim slab/dome, board/slab/neck, identity/fringe blunt, cartoon/iris ring, hair dome/scalp-band

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–EA unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns EB/ED blender/godot batches chal rahay
thay — har heavy run se pehle process/RAM check, lambay intezar
(avail ~0.5GB par rukay), OOM nahi hua. Before shots fresh
`--import` ke baad; EC/EC2/EC3 har iteration par dobara
`--import` phir shots. Final evidence EC3 chars + EC lobby wali
hai. (EC1 mein Char7 pupil buried + Char1 scalp-band barha +
Char5 card slash, EC2 balance, EC3 scalp shrink/card pull —
honest record.)

## Sab se visible pehle

1. **Char8 brim slab/dome:** cap **rebuild v6** chaura bulge
   (rx 0.096→0.098, profile sin^0.74→0.62, edge taper-in,
   seam groove 0.045→0.060, top 1.959), cap tint lift
   (0.50→0.57); brim **v6** gol tip, tez curve-down, patla,
   front tip brow se upar + EC2 tip lift. **Natija: cap dome
   gol/panelled, aankhen khuli — brim kaala slab read halka
   baqi (gap).**
2. **Char1 board/slab/neck:** root-cause naapa — body shirt
   prim6 x±0.197/z±0.146 detail rx0.178 se chaura tha, board
   asal wahi. Prim6/0 torso shrink (x −10%, z −12%) + waist/
   shoulder slope; detail **rebuild v8** tang torso
   (rx 0.178→0.172, waist 0.156) + gehre folds/valley, sleeve
   mota/lamba (end x ±0.352, r 0.058→0.045); collar
   **trap-cone v6** top 1.724→1.730; neck compress aur;
   Char1Shirt tint 0.36→0.29 + fold tex scale 2.2 + normal
   0.30→0.60. **Torso tang/waist wazeh, tee gehra grey —
   lekin board/white-slab read ab bhi wazeh, sleeve tube
   float halka, gardan close-up mein ab bhi lambi (gap).**
3. **Char5 identity/fringe blunt:** cheek/jaw/temple taper aur,
   chin/nose/socket/brow; fringe sweep zor dobara (diagonal
   1.962→1.852, teeth gehre 0.055, fin clamp x 0.117→0.108,
   cards alpha 0.50→0.58 slash cut). **Fringe teeth/diagonal
   halka wazeh — lekin identity reference se door, fringe ab
   bhi blunt/dome, diagonal card slash halka baqi (gap).**
4. **Char7 cartoon/iris ring:** root-cause naapa — pupil 8mm
   iris 12mm ka 67% tha (kaala dot), white 27×27 gol. Pupil
   →~5.7mm, iris →~13×15, white almond tang, lids/brow patli,
   iris tint brown wazeh (0.58→0.72), white calm, brow gehra.
   EC1 pupil buried → EC2 forward/open balance. **Pupil wazeh,
   slit nahi, iris ring kam — aankhen ab bhi cartoon simt,
   lower-lid line + brow pale patch baqi (gap).**
5. **Hair dome/scalp-band (1/5/7/8):** clump/crown gol/side
   fall/scallop halka (amp 0.6); Char1 scalp shrink andar +
   hairline diagonal teeth, scalp tint gehra; Char5 fin
   clamp; Char7 fin clamp x ±0.112 + cards alpha 0.47; Char8
   hair cap andar + low scallop. **Dome kinara tootta hai —
   shell ab bhi dome/helmet simt, Char1 forehead/scalp-band
   ab bhi wazeh (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (before R6/L3),
  sway lpalm_max 15mm, clear_min 0.213 (before 0.222).
- **Lobby grip Char5:** final R 6 / L 3mm (before R6/L5),
  sway lpalm_max 9mm, clear_min 0.225 (before 0.220).
- **Height parity:** head tops char1 1.634, char5 1.601,
  char7 1.605, char8 1.601, char9 1.598 (before 1.633/1.602/
  1.605/1.603/1.597 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/ec-qa.log`.
- Godot import (before + EC/EC2/EC3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89ec-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89ec-char78-before-after.png`,
  `v89ec-char5-before-after.png`,
  `v89ec-char1-height-before-after.png`,
  `v89ec-char18-before-after.png`.
  Logs `logs/ec-*.log`, `ec2-*.log`, `ec3-*.log`.

## Files touched (EC scope)

- `tools/free_chars/ec_glb_surgery.py`, `ec2_…`, `ec3_…`,
  `ec_composites.py`, `ec_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1Shirt/scalp tint,
  Char7 iris/white/brow tint, Char8Cap tint, Char5/Char7
  cards alpha; file mein DI–EA ke puranay unreleased changes
  pehle se hain)
- Harness `dev_v89ec.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 cap gol/panelled, brim curved; brim slab read halka baqi.
2. Char1 torso tang/waist wazeh; board/white-slab read wazeh,
   sleeve tube float halka, gardan ab bhi lambi close-up par.
3. Char5 fringe teeth halka; identity reference se door,
   fringe blunt/dome + card slash halka baqi.
4. Char7 pupil wazeh, slit nahi, iris ring kam; aankhen
   cartoon simt baqi.
5. Hair dome kinara tootta; shell dome/helmet simt, Char1
   forehead/scalp-band wazeh.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
