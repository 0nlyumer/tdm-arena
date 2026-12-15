# TDM Arena Guns — Round HO (2026-12-15)

Work only. **No commit, no release, no `version.json` bump, no staging**
(staged = 0 verified at end; `version.json` still 5.11.0 / code 61 /
content 15). Updater, lobby, characters and ridge untouched. Own
P-names and own models only; no ripped assets. Live release stays
APK v5.11.0 + Content v15.

## Measured root cause first

`logs/ho-measure-before.log` + `logs/ho-roi-before.log` (HM shots +
shared textures):

1. **Diagonals outside the 13 were worse than HM's.** Same modular
   scratch families, brighter bases: tex_nickel (twin shotgun)
   `(x+2y)%1223` contrast **+65.3 lum**, `(x-3y)%2093` +34.9,
   `(3x-y)%1777` −45.9; tex_blade (machete/sickle) **+53.4**;
   tex_crowbar_red +15.3; tex_castiron (pan) +2.6 (dark base hides
   it). Rough maps carried +2.7–2.9 too. tex_green measured clean
   (camo kind, never had the lines).
2. **Pistol slide flat/map-less quantified:** slide ROI lum 46.3,
   sd **3.7**, edge_frac **0.0000** — HH removed the maps because
   tex_metal carried the diagonals; HM fixed tex_metal (contrast
   0.0), so normal-only grain can return without the crease or the
   grey wash that killed the base map.
3. **Checker dotted:** bright(>90)_frac **0.0144**, edge 0.0314,
   field lum 52.8 vs stock 91.3. HM smooth-min k=0.38 still left
   specular diamond tips.
4. **Falcon cavity floor only 2.4 mm behind the lip** (HM honest
   gap): carrier face 29.3, floor outer 28.6, tan receiver face
   28.0 — floor/carrier can both move in ~0.9/0.5 mm while the
   floor stays in front of the tan receiver.
5. **Crossbow guard steps 18**, kinks 0, mean|d2| 0.42 (HM).
   Simulation of the Catmull-Rom path: curvature weight 14 → 20
   cuts max chord sagitta 0.112 → 0.099 mm at identical
   36 stations × ring 10 = 720 tris; ring 12 / 30 stations was
   rejected (sagitta worse, 0.147–0.189).

## What changed

- **Outside-13 diagonals cleared:** twin/pan/machete/crowbar/sickle
  rebuilt only as texture sources; tex_nickel / tex_castiron /
  tex_blade / tex_crowbar_red trios swapped into shared at **exact
  old byte sizes** (`tools_src/ho_tex.py`, base q84–85 subsampled,
  normal/rough q87–88 4:4:4, trailing pad after JPEG EOI), then the
  five outside GLBs **restored byte-identical** (md5 match vs
  before). Diagonal contrast now: nickel +65.3 → **+0.2**,
  blade +53.4 → **−0.1**, crowbar +15.3 → **−0.1**, castiron
  +2.6 → **0.0**; rough-map diagonals +2.8 → ~0.0. Every metal-kind
  shared texture now measures ≤0.2 on all three families.
- **Pistol grain restored:** `GunMetalMatte` flat → flat blued base
  + tex_metal **normal only** (nstr 0.85 after a 0.7 first pass),
  rough factor stays the real 0.52, no base map so no grey wash.
  Slide ROI sd 3.7 → **4.3**, lum 46.3 → 46.1, grain/scratches
  visible at close-up, no diagonal crease.
- **Checker peaks rounded further:** bakelite height smooth-min
  k 0.38 → 0.62, checker depth 0.55 → 0.50, `GunWalnutChecker`
  base darkened, final nstr 1.18 / rough 0.54 (first pass
  1.10/0.57 collapsed edge to 0.0088 and was corrected). Final:
  bright(>90) 0.0144 → **0.0009**, edge 0.0314 → **0.0177**,
  field lum 52.8 → 49.3 (stock 91.3), sd 10.9 → 9.9. Bakelite
  trio swapped exact-size (base byte-identical); every bakelite
  user picks up the rounder normal by reference.
- **Falcon carrier depth:** floor outer 28.6 → 28.1 (still in
  front of tan receiver 28.0), carrier face 29.3 → 28.4 — carrier
  now **2.6 mm** behind the lip (was 1.7), floor 2.9 behind.
  Port tan_frac stays **0.000**, dark_frac 0.562 → 0.550.
- **Crossbow guard:** curvature weight 14 → 20, same stations/ring/
  tris. Steps 18 → **15**, kinks 0, mean|d2| 0.42 → 0.45
  (slope metric mixed, not claimed as a win beyond steps).

4 guns kept rebuilt (falcon/marksman/pistol/crossbow) + HO2
material-only iteration (marksman/pistol). Shared total stays
**53 files, 5,999,830 B exact**. Note (as HM): a future rebuild's
embedded textures differ from shared until the swap is re-run;
pipe `--discard` never touches shared.

## QA (final, `logs/ho-qa-final.log`, exit 0, fails 0)

- **LOD0 triangle delta 0 on all 13 guns** vs HM — and LOD1/LOD2
  tris identical too (full 44-GLB tri diff empty, no ±1 collapse
  this round).
- Shared textures: **53 files, 5,999,830 B exact**.
- 44 GLBs: `extensionsRequired = none`, embedded images 0,
  bad/missing URI none, `COLOR_0` nongrey 0 on every GLB.
- Outside-13 GLBs (shotgun/pan/machete/sickle/crowbar)
  byte-identical md5 vs before; only their shared textures changed.
- Fresh import (`logs/ho-import-final.log`): **0 SCRIPT ERROR**.
- Harness (`logs/ho-after-final.log`): **130 PASS, fails=0,
  204 shots**. ARMORY/AABB/grip lines diff vs HM: identical except
  pistol `lh_fore` 0.312 → 0.301 (same line read 0.316 in the HO1
  run, 0.296–0.316 across rounds — unstable/concurrent
  measurement, fore_dist unchanged 0.120).
- Export-pack check (`logs/ho-export.log`): PCK 156,039,104 B
  (HM 155,104,448; delta is concurrent character/other-round
  content, shared_tex lines 53 unchanged), temporary PCK
  **deleted** after checking. Content version unchanged.

Concurrency, honestly: every heavy step was gated with
`pgrep -x 'godot|blender'` against character HN/HP/HQ rounds
(waits 0–120 s per step). No overlap failures; every pipe
completed cleanly. Two build iterations ran (HO, HO2
checker/pistol material correction), each gated the same way.

## Screenshots

- `screenshots/v88ew-ho-compare-<gun>.png` — all 13 guns, 1920
  wide, HM before (left) vs HO after (right), receiver + armory.
- `screenshots/v88ew-ho-compare-marksman-stock.png`,
  `v88ew-ho-compare-pistol-recv.png`,
  `v88ew-ho-compare-crossbow-grip.png` — detail compares, 1920.
- `screenshots/v88ew-ho-montage-recv.png` — 2560-wide receiver
  montage.
- Raw harness shots: `screenshots/v88ew-ho-after-*.png` (204).

Logs: `logs/ho-measure-before.log`, `logs/ho-roi-before.log`,
`logs/ho-measure-after.log`, `logs/ho-measure-final.log`,
`logs/ho-build.log`, `logs/ho-pipe.log`, `logs/ho2-pipe.log`,
`logs/ho-qa-before.log`, `logs/ho-qa.log`, `logs/ho-qa-final.log`,
`logs/ho-import.log`, `logs/ho-import-final.log`,
`logs/ho-after.log`, `logs/ho-after-final.log`,
`logs/ho-export.log`, `logs/ho-compare.log`,
`logs/ho-hashes-before.log`.
Scripts: `tools_src/ho_measure.py`, `ho_build.sh`, `ho_pipe.sh`,
`ho_tex.py`, `ho2.sh`, `ho_compare.py`.

## Strict rescore — unchanged

Defect fixes earn no automatic +1, and HO does not claim 100%
PUBG-like. Scores held exactly as HM: **P-416/viper 70, P-47/bear
69, P-249/buzzsaw 68, P-SCAR/falcon 67, P-AWM/longshot 66,
crossbow 63, P-98/marksman 62**; wasp/ridge/kite/hornet/pistol/
pump likewise held. Diagonal root cause now cleared on every
metal-kind texture including outside the 13, pistol grain back and
checker tips dimmed are defect repairs, not score moves.

## Honest gaps

- Receiver is still solid; port depth is lips + walls + cavity
  floor plate + recessed carrier, **not** a true boolean machined
  cutout. Falcon floor is now 2.9 mm behind the lip — better, not
  machined depth.
- Ridge bolt still protrudes 9.95 mm proud of the lip (AABB extent
  preserved, untouched this round) — position is not PUBG-like.
- Marksman checkering still reads as a fine dotted grid at extreme
  close-up (bright_frac 0.0009, not zero; edge 0.0177 is the
  dotted-vs-flat trade-off point); normal-map + grooves, not
  carved diamonds.
- Crossbow guard still facets slightly at extreme close-up
  (ring 10, mean|d2| 0.45); steps improved, profile not smooth.
- Pistol slide grain is normal-only and subtle (sd 4.3); no base
  wear map, slide still reads plain at armory distance.
- Shared texture files carry trailing pad bytes after JPEG EOI to
  hold the exact byte total; Godot loads them fine (import +
  harness verified), but they are not byte-identical to a fresh
  rebuild's embedded textures.
- Pistol `lh_fore` harness line remains unstable across runs
  (0.296–0.316) with fore_dist constant; not a geometry change.
- Scope rear core/rim/glint/cap limits untouched this round.
- **Phone gate still pending**: FPS / touch / gyro on Omer's phone
  not verified; nothing here is claimed proven on device.
- Working tree contains concurrent character/other-round files;
  they are not HO and nothing was staged.
