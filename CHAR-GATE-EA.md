# CHAR GATE EA — cap dome/brim slab, board/slab/tube/neck, identity/fringe bowl, iris ring/cartoon, hair dome/flat-top

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version.json change. Live APK v5.10.0 / Content v14;
DI–DZ unreleased, DU updater done, next release APK+content
coordinator ke paas batch ke baad hai — updater/lobby stamp/cloud
files nahi chhuay. Guns DY blender/godot batches chal rahay thay —
har heavy run se pehle process/RAM check, lambay intezar; EA3
import/chars halke attachment-blender ke saath available ~2.1GB par
chalay, OOM nahi hua. Before shots fresh `--import` ke baad;
EA/EA2/EA3 har iteration par dobara `--import` phir shots. Final
evidence EA3 chars + EA lobby wali hai. (EA1 mein Char7 pupil buried
+ Char1 hair front slab aankhon par aaya, EA2 balance, EA3 fringe
sweep pull + hairline — honest record.)

## Sab se visible pehle

1. **Char8 dome/brim slab:** cap **rebuild v5** gol crown (plateau
   sin^0.52→0.74, y-curve 1.55→1.28, top 1.960 scalp 1.953 se upar,
   seam groove 0.070→0.045), cap tint lift (0.44→0.50); brim **v5**
   chaura 120→156mm, lamba z max 0.115→0.145, curve-down, patla,
   front centre brow se upar. **Natija: cap box/dome kam, brim asal
   cap jaisa chaura/lamba, aankhen khuli — brim kaala slab read
   halka baqi (gap).**
2. **Char1 board/slab/tube/neck:** detail **rebuild v7** tang torso
   (rx 0.190→0.178) + waist taper + pec curve + fold, sleeve lamba
   arm par (end x ±0.31→±0.34, y 1.45→1.40) Arm weight 0.72–0.98;
   body shirt slab waist/belly taper + chest curve + shoulder slope;
   collar **trap-cone v5** top 1.701→1.724 front/side dip; neck
   compress aur + tang; Char1Shirt tint 0.48→0.36 + fold normal
   0.18→0.30. **Tee grey, torso tang — lekin board/white-slab read
   wazeh baqi, sleeve tube float halka, gardan close-up mein ab bhi
   lambi (gap, honest).**
3. **Char5 identity/fringe bowl:** fringe sweep zor — diagonal edge
   (1.950→1.858) + gehre asymmetric teeth + part lift; EA3 mein
   root-cause naapa (edge y1.94 seedhi, clamp sirf below tha) sweep
   pull lagaya, fringe ab diagonal parha jata hai; cheek/jaw/temple
   taper aur, chin/nose/socket/brow/lip. **Fringe bowl kam, diagonal
   wazeh — lekin identity reference se door, fringe ab bhi kuch
   blunt (gap).**
4. **Char7 iris ring/cartoon:** root-cause naapa — iris z0.146,
   pupil z0.150, head zmax 0.137 (disc 9–13mm proud = ring).
   Iris/pupil/cornea sink, iris 12×16→~11×14, pupil 8×9→~7×8,
   white almond tang, lids sink+open, brow patli/sink, iris/white
   tint calm + emission 0.03→0.02. EA1 pupil buried → EA2 forward
   balance. **Pupil wazeh, slit nahi, iris ring halka kam — aankhen
   ab bhi cartoon simt, lower-lid line baqi (gap).**
5. **Hair dome/flat-top (1/5/7/8):** clump displacement, crown gol
   curve (flat-top nahi), side fall, low-edge scallop; Char1 cards
   clamp x ±0.129→~±0.11, z clamp, scalp cover top 2.041→2.061
   (orange spot gaya) + scalp tint gehra, EA2 front raise (aankhen
   saaf), EA3 shell hairline neechay; Char7 fin clamp x ±0.118;
   Char8 hair cap andar. **Scalp spot gaya, board tang — shell ab
   bhi dome/helmet simt, Char1 forehead/scalp-band wazeh (gap,
   honest).**

## Verify / metrics

- **Lobby grip Char1:** final R 6 / L 4mm (before R6/L4),
  sway lpalm_max 14mm, clear_min 0.217.
- **Lobby grip Char5:** final R 6 / L 2mm (before R6/L4),
  sway lpalm_max 9mm, clear_min 0.170 (before 0.221 — sway
  sampling variance, grip barqarar).
- **Height parity:** head tops char1 1.632, char5 1.604,
  char7 1.605, char8 1.602, char9 1.596 (before 1.632/1.602/
  1.608/1.606/1.593 — pose sampling variance, scale nahi
  chhua); soles ~0.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify
  (before+after); outfit base body se alag, material naam
  barqarar.
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; Char1/Char5 50 clips,
  Char7/8/9 2 clips barqarar (LOD files par clips baseline
  ki tarah 0). QA `logs/ea-qa.log`.
- Godot import (before + EA/EA2/EA3) + chars + lobby1/5 runs
  exit 0, script error 0.
- Evidence: before/after shots `screenshots/v89ea-*`
  (before 46 chars + 6 lobby, after 46 chars + 6 lobby), wide
  composites 6400: `v89ea-char78-before-after.png`,
  `v89ea-char5-before-after.png`,
  `v89ea-char1-height-before-after.png`,
  `v89ea-char18-before-after.png`.
  Logs `logs/ea-*.log`, `ea2-*.log`, `ea3-*.log`.

## Files touched (EA scope)

- `tools/free_chars/ea_glb_surgery.py`, `ea2_…`, `ea3_…`,
  `ea_composites.py`, `ea_qa.py` (nayay)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8}.glb`,
  `models_v10/vitruvian_char{5,7,8}_lod{1,2}.glb`
- `project/scripts/character_look.gd` (Char1Shirt/scalp tint,
  Char7 iris/white tint + emission, Char8Cap tint, Char1/Char5
  cards alpha; file mein DI–DZ ke puranay unreleased changes
  pehle se hain)
- Harness `dev_v89ea.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release/updater/lobby nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char8 cap gol, brim chaura/lamba; brim slab read halka baqi.
2. Char1 tee grey/tang, collar uncha; board/white-slab read
   wazeh, sleeve tube float halka, gardan ab bhi lambi close-up par.
3. Char5 fringe diagonal wazeh; identity reference se door,
   fringe kuch blunt baqi.
4. Char7 pupil wazeh, slit nahi, iris ring kam; aankhen cartoon
   simt baqi.
5. Hair scalp spot gaya, board tang; shell dome/helmet simt,
   Char1 forehead/scalp-band wazeh.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
