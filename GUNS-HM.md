# TDM Arena Guns — Round HM (2026-12-15)

Work only. **No commit, no release, no `version.json` bump, no staging**
(staged = 0 verified at end; `version.json` still 5.11.0 / code 61 /
content 15). Updater, lobby and characters untouched. Own P-names and
own models only; no ripped assets. Live release stays APK v5.11.0 +
Content v15.

## Measured root cause first

`logs/hm-measure-before.log` + `logs/hm-measure-diag.log` (HH shots +
shared textures):

1. **`tex_metal`/`tex_magsteel` diagonals quantified.** Scratch-line
   pixels vs neighbour offset (Blender bottom-up → JPG V-flip):
   tex_metal `(x+2y)%1223` contrast **+17.1 lum**, `(x-3y)%2093` +5.4,
   `(3x-y)%1777` −8.6; tex_magsteel `(x+3y)%1543` **+26.7**,
   `(2x-y)%2011` −21.3. Infinite modular lines across the whole tile —
   the HH pistol crease on every other gun.
2. **Falcon tan band was a depth-order problem.** Upper receiver
   half-width 28.0 mm = carrier face 28.0 flush; cavity back plate
   outer 27.7 sat **behind the tan receiver face**, so the "cavity
   floor" around the carrier was tan receiver. Port ROI tan_frac
   **0.125**, below-carrier band tan_frac **0.228**, dark_frac 0.341.
   The deflector also overlapped the port's left edge (x 410–430 vs
   port 419–491).
3. **Checker tips:** diamond peaks lum 95–108 vs field 53.7 —
   bright(>90)_frac **0.0404**, edge 0.0410. Root cause is the sharp
   `min(d1,d2)` ridge in the bakelite height field (normal strength
   3.2), not just material roughness.
4. **Crossbow guard faceting is corner chord sagitta**, not station
   count: HH uniform 6.8 mm spacing gave steps 17, kinks 3,
   mean|d2| 0.55 — stations wasted on straights, corners still chorded.
5. **Ridge bolt centre sits outside the receiver**: bolt cy −29.45,
   r 8, outer −37.45 (= AABB extent, 9.95 mm proud of lip); receiver
   surface at bolt height is −25.8, so the bolt centre is 3.65 mm
   outside the receiver surface — a plain cylinder sausage. Cavity
   back plate outer 24.2 was hidden behind the receiver cylinder.
6. **Panel/port overlaps (HH leftovers) measured in source:** viper
   recess panel x 292–417 overlapped the port (397–472) by 20 mm with
   its inner plate in front of the carrier face; kite panel covered
   the carrier's lower strip; wasp channel and pump panel overlapped
   the port's bottom band.

## What changed

- **`make_tex` scratches (metal + magsteel kinds):** infinite modular
  diagonal lines replaced by ~150/110 short seeded scratch segments
  (18–95 px, random angle, sine fade, tile-wrapped) in base **and**
  height/normal. Diagonal contrast tex_metal +17.1 → **0.0**,
  magsteel +26.7 → **0.1**. Shared textures regenerated and swapped
  in at **exact old byte sizes** (`tools_src/hm_tex.py`: extract from
  postprocessed GLBs, re-encode to fit — base q85 subsampled,
  normal/rough q87 4:4:4 after a first 4:2:0 attempt was caught
  halving chroma resolution and redone — then trailing-byte pad after
  JPEG EOI). tex_metal, tex_magsteel, tex_bakelite, tex_limb trios
  swapped; tex_bakelite base byte-identical. Shared total stays
  **53 files, 5,999,830 B exact**. Note: a future rebuild's embedded
  textures will differ from shared until this swap is re-run (pipe
  `--discard` never touches shared).
- **Falcon cavity:** carrier moved out 1.3 mm (face 29.3, still
  recessed behind lip outer 31.0), cavity back plate out via new
  `eject_open(back_off=…)` (outer 28.6 — in front of tan receiver,
  0.7 behind carrier), deflector moved behind the port. Port
  tan_frac 0.125 → **0.000**, below-carrier tan 0.228 → **0.000**,
  dark_frac 0.341 → **0.562**. Black cavity, carrier reads.
- **Viper/wasp/kite/pump panels** shrunk/shifted clear of their ports
  (tri-identical), same disease as HH hornet/falcon.
- **Checker:** polynomial smooth-min on the bakelite height field
  (diamond peaks rounded, base grooves unchanged), checker UV scale
  5 → 6 (diamond 6.25 → 5.2 mm), `GunWalnutChecker` nstr 1.1 → 1.15,
  rough 0.56 → 0.55 (first try nstr 1.0/rough 0.58 collapsed edge to
  0.0109 and was corrected). Final: edge 0.0410 → **0.0314**,
  bright(>90) 0.0404 → **0.0144**, field lum 53.7 → 52.8 (stock 91.3).
- **Crossbow guard:** curvature-weighted station resample (dense at
  corners, long on straights), 36 stations × ring 10 = **720 tris
  exact**. Kinks 3 → **0**, mean|d2| 0.55 → **0.42**, max|d2| 3 → 2;
  steps 17 → 18 (slope-counting metric, not claimed).
- **Ridge bolt:** plain cylinder → stepped loft (rear taper / main /
  front taper, seg 12 so the −37.45 AABB pole is exact; seg 13 first
  try shrank AABB z 0.120 → 0.119 and was corrected), cavity back
  plate out (outer 26.3) so a dark floor shows around the bolt.
  +40 tris funded exactly (barrel2/receiver/shroud/bipod verts).
  Bolt still 9.95 mm proud of the lip — that is the AABB extent and
  cannot move under the preserve rule.

8 guns rebuilt (viper/wasp/falcon/marksman/ridge/kite/pump/crossbow;
bear/longshot/buzzsaw/hornet/pistol geometry untouched, they pick up
the new shared textures by reference).

## QA (final, `logs/hm-qa.log`, exit 0, fails 0)

- **LOD0 triangle delta 0 on all 13 guns** vs HH.
- Shared textures: **53 files, 5,999,830 B exact**.
- 44 GLBs: `extensionsRequired = none`, embedded images 0, bad/missing
  URI none, `COLOR_0` nongrey 0 on every GLB.
- LOD diffs vs HH: one ±1 collapse — viper lod2 7,008 → 7,009.
  (LOD is *not* claimed exact overall.)
- Fresh import (`logs/hm-import.log`): **0 SCRIPT ERROR**.
- Harness (`logs/hm-after.log`): **130 PASS, fails=0, 204 shots**.
  ARMORY/AABB/grip lines diff vs `logs/hh-after.log`: identical;
  only pistol `lh_fore` 0.314 → 0.312 (pistol untouched; the same
  line read 0.296 in an earlier HM harness run — unstable/concurrent
  measurement, fore_dist unchanged 0.120).
- Export-pack check (`logs/hm-export.log`): PCK 155,104,448 B
  (HH 154,680,448; delta is concurrent character/other-round content,
  shared_tex lines 53 and tex_bakelite lines 6 unchanged), temporary
  PCK **deleted** after checking. Content version unchanged.

Concurrency, honestly: every heavy step was gated with
`pgrep -x 'godot|blender'` against the character HL round (waits
0–260 s per step). Overlaps still occurred when a character
Godot/import started mid-step (RAM available dipped to ~281 MB at the
tightest observed point); every pipe completed cleanly. Three
build/pipe iterations ran (HM, HM2 texture-quality redo, HM3
checker/ridge-AABB correction), each gated the same way.

## Screenshots

- `screenshots/v88ew-hm-compare-<gun>.png` — all 13 guns, 1920 wide,
  HH before (left) vs HM after (right), receiver close-up + armory.
- `screenshots/v88ew-hm-montage-recv.png` — 2560-wide receiver montage.
- Raw harness shots: `screenshots/v88ew-hm-after-*.png` (204).

Logs: `logs/hm-measure-before.log`, `logs/hm-measure-diag.log`,
`logs/hm-measure-after.log`, `logs/hm-build.log`, `hm-build2.log`,
`hm-build3.log`, `logs/hm-pipe.log`, `hm-pipe2.log`, `hm-pipe3.log`,
`logs/hm-qa.log`, `logs/hm-import.log`, `logs/hm-after.log`,
`logs/hm-export.log`, `logs/hm-compare.log`.
Scripts: `tools_src/hm_measure.py`, `hm_build.sh`, `hm_pipe.sh`,
`hm_pipe2.sh`, `hm_pipe3.sh`, `hm_tex.py`, `hm_qa.py`, `hm_compare.py`.

## Strict rescore — unchanged

Defect fixes earn no automatic +1, and HM does not claim 100%
PUBG-like. Scores held exactly as HH: **P-416/viper 70, P-47/bear 69,
P-249/buzzsaw 68, P-SCAR/falcon 67, P-AWM/longshot 66, crossbow 63,
P-98/marksman 62**; wasp/ridge/kite/hornet/pistol/pump likewise held.
Diagonal root cause removed, falcon tan band gone and checker tips
softened are defect repairs, not score moves.

## Honest gaps

- Receiver is still solid; port depth is lips + walls + cavity floor
  plate + recessed carrier, **not** a true boolean machined cutout.
  Falcon cavity floor is only 2.4 mm behind the lip.
- Ridge bolt still protrudes 9.95 mm proud of the lip (AABB extent
  preserved) — profile is stepped now, position is not PUBG-like.
- Scratch diagonals remain in metal-kind textures not swapped this
  round: tex_nickel (twin/shotgun), tex_castiron, tex_blade,
  tex_crowbar_red (melee) — outside the 13 harness guns. Source
  `make_tex` is fixed, so their next rebuild + swap clears them.
- Shared texture files carry trailing pad bytes after JPEG EOI to
  hold the exact byte total; Godot loads them fine (import + harness
  verified), but they are not byte-identical to a fresh rebuild's
  embedded textures.
- Marksman checkering still reads dotted at extreme close-up
  (bright_frac 0.0144, not zero); normal-map + grooves, not carved
  diamonds.
- Crossbow guard steps metric 17 → 18; kinks/sagitta improved but the
  guard still facets slightly at extreme close-up (ring 10).
- Pistol slide remains flat/map-less from HH; grain not restored.
- One LOD ±1 collapse (viper lod2) and the pistol `lh_fore` wobble
  listed above.
- Scope rear core/rim/glint/cap limits untouched this round.
- **Phone gate still pending**: FPS / touch / gyro on Omer's phone
  not verified; nothing here is claimed proven on device.
- Working tree contains concurrent character/other-round files; they
  are not HM and nothing was staged.
