# TDM Arena Guns — Round HB (2026-12-15)

Work only. **No commit, no release, no `version.json` bump, no staging**
(staged = 0 verified at end; `version.json` still 5.11.0 / code 61 /
content 15). Updater, lobby and characters untouched; ridge not
rebuilt. Own P-names and own models only; no ripped assets. Live
release stays APK v5.11.0 + Content v15.

## Measured root cause first

Three measured defects (`logs/hb-measure-before.log`):

1. **Falcon carrier was completely covered.** The `eject_cover` box
   (78×26 mm, 3 mm thick, centre y −29.5, outer face −31.0) sat
   **1.0 mm in front of the GX flat carrier face (−30.0)** and covered
   the whole port. GW's round bolt (outer −32) poked through it; GX's
   recessed flat carrier disappeared behind it, so the falcon port
   read as an empty dark slab. GX noted only "falcon edge flat".
2. **Carrier plate read on all 10 flat-bolt guns.** Carrier filled
   **86% of open port height** on every gun, dark cavity above/below
   only **1.0–1.8 mm**, face only **~1 mm recessed** behind the lip,
   flat untextured silver albedo 0.145 — a uniform "battery icon"
   plate, not a bolt carrier inside a cavity.
3. **Roughness texture silently overrode every material roughness
   factor.** GLB audit: textured materials export
   `roughnessFactor = None` (= 1.0), so effective roughness is the
   texture texel G — `tex_metal` rough_base ≈ **0.37** regardless of
   the `mat()` argument. GX's pistol matte change (rough 0.64→0.50)
   therefore never took effect; only its metallic change did. Same
   for marksman `GunWalnutChecker` (factor 0.62 ignored, bakelite
   rough tex ≈ 0.50 ruled) — the light/taupe checker field.

## What changed

- **Falcon**: the same cover box (same tri count) is now a 5 mm hinge
  rail strip above the port (z 58.5); the stepped dark carrier is
  visible inside the open port. Falcon eject ROI edge 0.0771 →
  **0.0882**.
- **`bolt_flat()`** (shared, tri-identical: prism 28 + 12/detail):
  carrier height 0.78× (fill ≈ **67%**), seated slightly low so the
  dark cavity above is ~5 mm on viper-class ports, face recessed
  **+2 mm** (≈3 mm behind lip, near receiver plane), stepped
  machined profile (rear step, front taper), wider groove. Extractor
  boxes moved inward with the carrier on viper/bear/wasp/marksman/
  buzzsaw (wasp extractor was proud of the lip).
- **`GunBoltSilver`** (same name, skin role unchanged): flat silver →
  shared `tex_metal` base+normal grain, **no rough map** so the factor
  is real (rough 0.46, metal 0.26 final; see HB2 below). No new
  texture file.
- **`GunMetalMatte`** (pistol slide/barrel): rough map removed, factor
  rough 0.52 / metal 0.78 final. Slide sheen stripe gone in the wide
  compare; slide ROI dark_frac 0.511 → 0.366, edge 0.0308 → 0.0163,
  barrel midgrey 0.159 → 0.113, light 0.162 → 0.127 (GX barrel had
  got slightly worse; HB reverses that). Slide-rail profile exponent
  0.50 → 0.38 (flatter side, same tris/AABB); the diagonal is fainter
  but still visible at extreme close-up.
- **`GunWalnutChecker`**: rough map removed, factor rough 0.64, base
  darkened slightly. Checker field no longer taupe-light (lum
  28.0 → 22.1, dark 0.811 → 0.843) but checker edge also fell
  0.0315 → 0.0206 — darker field, softer diamond read. Honest trade.
- **Crossbow guard**: Catmull-Rom stations 28 → 30 (+48 tris) funded
  exactly (cams 20→18 ×2, cam grooves 29→26 ×2, carbon bolt 15→14,
  ferrule 14→13). Bottom-step metric got **worse**: 16 → 17 steps;
  corner edge BL 0.0908 → 0.0936, BR flat 0.1454. Not claimed as a
  win.

### HB2 visual iteration (same round, after first harness)

First HB harness: carrier at metal 0.55 read near-black/invisible on
black receivers (hornet eject midgrey 0.372 → 0.000, edge
0.0485 → 0.0055), pistol slide washed grey (dark_frac 0.511 → 0.087),
checker contrast died at rough 0.80 (edge 0.0194). Tri-neutral fixes,
11 guns rebuilt (crossbow kept): carrier metal 0.55 → 0.26, matte
metal 0.62 → 0.78 / rough 0.60 → 0.52, checker rough 0.80 → 0.64.
Final carrier is dark worn steel inside a real cavity — closer to a
blued carrier than GX's silver plate, but on hornet it is close to
receiver grey (eject ROI edge still 0.0055); that is a remaining gap,
not hidden.

## QA (final, `logs/hb-qa.log`, exit 0, fails 0)

- **LOD0 triangle delta 0 on all 13 guns** vs GX (12 rebuilt, ridge
  untouched).
- Shared textures: **53 files, 5,999,830 B exact**.
- 44 GLBs: `extensionsRequired = none`, embedded images 0, bad/missing
  URI none, `COLOR_0` nongrey 0 on every GLB.
- LOD diffs vs GX: two ±1 collapses only — kite lod1 8,771 → 8,770,
  hornet lod1 9,237 → 9,238. (LOD is *not* claimed exact overall.)
- Fresh import (`logs/hb-import.log`): **0 SCRIPT ERROR**.
- Harness (`logs/hb-after.log`): **130 PASS, fails=0, 204 shots**.
  ARMORY/AABB/grip lines diff vs `logs/gx-after.log`: only crossbow
  LOD1 AABB z 0.728 → 0.730 and pistol `lh_fore` 0.303 → 0.316
  (fore_dist unchanged 0.120); all LOD0 AABB/grip lines identical.
- Export-pack check (`logs/hb-export.log`): PCK 154,436,448 B,
  53 `shared_tex` lines, 6 `tex_bakelite` lines; temporary PCK
  **deleted** after checking. Content version unchanged.

Concurrency, honestly: heavy steps were gated on the character
rounds' Godot/Blender processes (waits of 50–250 s). The GX-era gate
`pgrep -f "tools/godot"` also matched another agent's waiter command
line containing that string, deadlocking the bear gate; the gate was
fixed to `pgrep -x 'godot|blender'` and the build restarted from bear
(viper already done, tris exact). Two overlaps still occurred (a
character import started during crossbow build; character Godot ran
during LOD postprocess) — RAM stayed sufficient (≥374 MB available)
and both pipes completed cleanly. One harness run was interrupted by
a runtime restart at 11 shots and was rerun in full.

## Screenshots

- `screenshots/v88ew-hb-compare-<gun>.png` — all 13 guns, 1920 wide,
  GX before (left) vs HB after (right), receiver close-up + armory.
- `screenshots/v88ew-hb-montage-recv.png` — 2560-wide receiver montage.
- Raw harness shots: `screenshots/v88ew-hb-after-*.png` (204).

Logs: `logs/hb-measure-before.log`, `logs/hb-measure-after.log`,
`logs/hb-build.log`, `logs/hb-build2.log`, `logs/hb-build3.log`
(HB2 rebuild), `logs/hb-pipe.log`, `logs/hb-pipe2.log`,
`logs/hb-qa.log`, `logs/hb-import.log`, `logs/hb-after.log`,
`logs/hb-export.log`.
Scripts: `tools_src/hb_measure.py`, `hb_build.sh`, `hb_pipe.sh`,
`hb_qa.py`, `hb_compare.py`.

## Strict rescore — unchanged

Defect fixes earn no automatic +1, and HB does not claim 100%
PUBG-like. Scores held exactly as GX: **P-416/viper 70, P-47/bear 69,
P-249/buzzsaw 68, P-SCAR/falcon 67, P-AWM/longshot 66, crossbow 63,
P-98/marksman 62**; wasp/ridge/kite/hornet/pistol/pump likewise held.
Falcon's carrier is visible again and the pistol sheen root cause is
fixed, but the carrier is now dark enough on black/grey receivers
that no score moves.

## Honest gaps

- Receiver is still solid; port depth is lips + walls + back plate +
  recessed carrier, **not** a true boolean machined cutout.
- Carrier now errs dark: on hornet/viper-class black receivers it can
  merge with the receiver (hornet eject edge 0.0055 vs GX 0.0485 —
  GX's number was the silver plate, HB's is a dark carrier in a dark
  cavity; neither is the PUBG worn-steel read yet).
- Ridge keeps its protruding round bolt (AABB extent preserved).
- Pistol slide diagonal triangulation still faintly visible at
  extreme close-up; sheen stripe gone.
- Marksman checkering: field darker and closer to stock, diamond
  edge softer (0.0206); still normal-map + grooves, not carved
  diamonds.
- Crossbow guard bottom steps 16 → 17 (worse); faceting remains.
- Two LOD ±1 collapses and the crossbow LOD1 AABB/pistol lh_fore
  diffs listed above.
- Scope rear core/rim/glint/cap limits untouched this round.
- **Phone gate still pending**: FPS / touch / gyro on Omer's phone
  not verified; nothing here is claimed proven on device.
- Working tree contains concurrent character/other-round files; they
  are not HB and nothing was staged.
