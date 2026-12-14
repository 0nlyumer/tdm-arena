# CHAR GATE EE — brim slab, board/slab/neck/sleeve, identity/fringe/slash, cartoon pupil, hair dome/scalp-band

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–EC unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns ED/EF blender/godot batches chal rahay
thay — har heavy run se pehle process/RAM check, lambay sequential
intezar (avail ~0.3–1.1GB), OOM nahi hua. Before shots fresh
`--import` ke baad; EE/EE2/EE3 har iteration par dobara `--import`
phir shots. Final evidence EE3 chars + EE lobby wali hai. (EE1 mein
Char7 pupil buried + Char1 prim6 triangles poke + Char8 brim torn,
EE2 balance, EE3 lids kholay/brim smooth/prim6 andar — honest record.)

## Root-cause naapa (EE ki asal khoj)

Rebuild prims ki **winding inverted** thi, normals andar:
Char8Cap normal-y mean −0.40, Char1Collar y<0 sab, Char8Brim top
y≈−0.02, Char1Detail y mean −0.12. Kaala brim slab aur board/
white-slab read ki bari wajah yahi thi, tint nahi. EE mein cap/
brim/detail/collar rebuilds winding flip — cap +0.40, collar
+0.40, brim top +0.73, detail +0.11 verify.

## Sab se visible pehle

1. **Char8 brim slab:** cap/brim **rebuild v7** winding flip,
   seam groove 0.060→0.075, stitch 0.032, brim gol tip tang,
   tez side curve, stitch grooves, halka panel UV (v 0.10–0.52),
   EE2 tip tilt-up/shorten + cap tint 0.57→0.64, EE3 brim
   smooth. **Natija: cap halka/panelled, aankhen khuli, brim
   slab read halka kam — underside ab bhi kaala slab simt,
   kinara halka jagged (gap).**
2. **Char1 board/slab/neck/sleeve:** detail **rebuild v9**
   winding flip, torso tang (rx 0.172→0.166, waist 0.148),
   gehre folds/valley, sleeve tang/arm simt (end x ±0.332→
   EE2 bahar/neechay); collar **trap-cone v7** winding flip
   top 1.730→1.740 (+EE2 0.018); body prim6/0 shrink zor
   (EE2/EE3 prim6 detail ke andar x≤0.132/z≤0.072 clamp);
   neck compress aur; Char1Shirt tint 0.29→0.26. **White-slab
   gaya, tee gehra grey/layered — lekin board/flap read ab bhi
   wazeh, sleeve tube float baqi, gardan close-up mein lambi/
   gap wazeh (gap).**
3. **Char5 identity/fringe/slash:** cheek/jaw/temple/chin taper
   aur, nose/socket; fringe diagonal/teeth zor (Hair par
   idempotent edge EE2), cards front clamp (z max 0.103→0.076)
   + cards alpha 0.58→0.64. **Diagonal card slash gaya,
   fringe teeth halka — identity reference se door, fringe ab
   bhi blunt/dome (gap).**
4. **Char7 cartoon pupil clear:** root-cause naapa — iris
   z0.146/pupil z0.150 white zmax 0.139 se 7–11mm proud,
   white 25×24 gol, lids eye se ~15mm door. Iris/pupil sink
   phir EE2/EE3 forward balance, white almond tang, lids eye
   edge par phir kholay, brow patli/sink, iris tint gehra
   brown (0.72→0.60), white calm (0.58→0.52). **Pupil wazeh
   chhota dot, slit nahi, iris ring kam — aankhen ab bhi
   cartoon crescent simt, lower-lid line + brow pale patch
   baqi (gap).**
5. **Hair dome/scalp-band (1/5/7/8):** clump/crown gol/side
   fall/scallop halka (amp 0.5); Char1 scalp shrink andar +
   hairline diagonal teeth + side flap clamp x≤0.100, cards
   alpha 0.52→0.56; Char5 fin/card clamp; Char7 fin clamp +
   cards alpha 0.47→0.52; Char8 hair cap andar + scallop.
   **Dome kinara tootta hai — shell ab bhi dome/helmet simt,
   Char1 forehead/scalp-band ab bhi wazeh (gap, honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 3mm (before R6/L4),
  sway lpalm_max 22mm, clear_min 0.222 (before 0.221).
- **Lobby grip Char5:** final R 6 / L 4mm (before R6/L4),
  sway lpalm_max 14mm, clear_min 0.227 (before 0.225).
- **Height parity:** head tops char1 1.633, char5 1.603,
  char7 1.603, char8 1.603, char9 1.593 (before 1.632/1.604/
  1.604/1.604/1.595 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/ee-qa.log`.
- Godot import (before + EE/EE2/EE3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89ee-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89ee-char78-before-after.png`,
  `v89ee-char5-before-after.png`,
  `v89ee-char1-height-before-after.png`,
  `v89ee-char18-before-after.png`.
  Logs `logs/ee-*.log`, `ee2-*.log`, `ee3-*.log`.

## Files touched (EE scope)

- `tools/free_chars/ee_glb_surgery.py`, `ee2_…`, `ee3_…`,
  `ee_composites.py`, `ee_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1Shirt tint,
  Char7 iris/white tint, Char8Cap tint, Char1/Char5/Char7
  cards alpha; file mein DI–EC ke puranay unreleased changes
  pehle se hain)
- Harness `dev_v89ee.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 cap halka/panelled, brim curved; brim underside slab
   read halka baqi, kinara jagged halka.
2. Char1 white-slab gaya, tee gehra/layered; board/flap read
   wazeh, sleeve tube float, gardan lambi/gap close-up par.
3. Char5 slash gaya, fringe teeth halka; identity reference
   se door, fringe blunt/dome baqi.
4. Char7 pupil wazeh, slit nahi, iris ring kam; aankhen
   cartoon crescent simt baqi.
5. Hair dome kinara tootta; shell dome/helmet simt, Char1
   forehead/scalp-band wazeh.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
