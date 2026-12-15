# TDM Arena Guns — Round HR (2026-12-15)

Work only. **No commit, no release, no `version.json` bump, no staging**
(staged = 0 verified at end; `version.json` still 5.11.0 / code 61 /
content 15). Updater, lobby and characters untouched. Own P-names and
own models only; no ripped assets. Live release stays APK v5.11.0 +
Content v15.

## Measured root cause first

`logs/hr-measure-before.log` (HO shots + height/path simulation + GLB
parse):

1. **Checker dotted = pyramid tips.** Height-field sim: HO smooth-min
   k=0.62/depth 0.50 peak laplacian 0.030, flat_frac 0.039. Real
   checkering is flat-topped diamonds; cap 0.72 → peak laplacian 0,
   flat_frac 0.055. Field lum 49.3 vs stock 91.3, flat base linear
   (0.016,0.008,0.004) is the dark patch.
2. **Crossbow ring 10 is the worst facet, not the path.** HO path
   sagitta max 0.123 mm but ring chord sagitta Y 0.245 / XZ 0.171 mm,
   facet 36°. HO rejected ring12/30st on path sagitta at w20 only;
   sim: 34st/ring12/w35 path 0.115, 36st/ring12/w35 path 0.111,
   ring sagitta 0.170/0.119, facet 30°.
3. **Pistol grain subtle:** slide sd 4.3, edge 0.0000, lum 46.1,
   GunMetalMatte normal-only nstr 0.85 rough 0.52 (GLB factors
   verified). No base map (grey-wash root cause from HH stands).
4. **Falcon receiver solid quantified:** tan upper hw 28.00 mm flat
   across the whole port z-range (superellipse exp 0.5), floor outer
   28.1 — depth was hard-blocked 0.1 mm from the tan face, lip 31.0.
5. **Ridge bolt position is the AABB extent** (outer −37.45, lip
   −27.5, 9.95 proud; raw GLB AABB checked) — position cannot move
   without breaking AABB exact; only profile can change.
6. **Scope rear not measurable in this harness** (side shots only;
   rear lens/core/rim/glint live in attach GLBs + in-gun scope groups
   across ~10 guns). Measured-deferred, not touched — a scope change
   without a rear-view measurement and full consistency rebuild
   would be guessing.

## What changed (5 guns rebuilt: falcon/marksman/pistol/crossbow/ridge)

- **Checker flat-top:** bakelite height cap 0.72 (depth back to HO
  0.50 after HR1 depth 0.58 blew bright_frac 0.0009 → 0.0129).
  `GunWalnutChecker` base (0.019,0.0095,0.0045), rough 0.55,
  nstr 1.15 (HR2 rough 0.60/nstr 1.05 collapsed edge to 0.0027;
  HR3 corrected). Final ROI: field 49.3 → **51.5** (stock 91.3),
  bright(>90) 0.0009 → **0.0000**, dark 0.161 → 0.068,
  edge 0.0177 → **0.0094** (trade honestly: dots gone, checker
  softer), sd 9.9 → 8.8. Bakelite trio swapped exact-size
  (`tools_src/hr_tex.py`); **base byte-identical** (md5 match),
  normal/rough padded to exact old sizes. Every bakelite user picks
  up the flat-top normal by reference.
- **Pistol grain:** GunMetalMatte nstr 0.85 → 1.20, base lifted
  (0.036,0.038,0.042), rough back to HO 0.52 (HR1 rough 0.47 made
  the slide black: lum 42.8, dark 0.275). Final slide ROI:
  sd 4.3 → **5.0**, lum 46.1 → 48.8, dark 0.039 → 0.005,
  edge 0.0000, no diagonal.
- **Crossbow guard ring 10 → 12, stations 36 kept, curvature
  weight 20 → 35** (+144 tris funded: serving_wrap verts 12→10 ×9,
  silencer_rib 14→13 ×6, stirrup_rib 12→10 ×5, bolt_ferrule
  13→11). HR1 34 stations worsened steps 15→16/kinks 1 and was
  corrected. Final guard: steps **15**, max|d2| 2, mean|d2|
  0.45 → **0.36**, kinks 0; ring sagitta Y 0.245 → 0.170 mm.
- **Falcon receiver dip:** upper loft hw 28.0 → 26.2 over the port
  range (x 0.425–0.485, 10 mm ramps, symmetric), +160 tris funded
  (barrel 23→17, brake_slot 18→13 ×3, upper_screw 10→8 ×8,
  charging_stem 15→12). Floor outer 28.1 → 26.7, carrier face
  28.4 → 27.1: floor now **4.3 mm** behind the lip (was 2.9),
  carrier 3.9 (was 2.6). Port ROI lum 37.3 → 37.4, dark
  0.550 → 0.546, edge 0.0441 → 0.0443, tan_frac stays 0 in ROI.
- **Ridge bolt profile:** extractor groove + step stations
  (r 8.0 → 7.1 groove at x 0.452–0.458), outer −37.45 exact,
  +96 tris funded (barrel/barrel2/step/thread_cap/shroud_rib/
  receiver verts down, crown/cocking/safety_dot up, net 0).
  Receiver ROI edge 0.0509 → 0.0517.

Three build iterations ran (HR, HR2, HR3), each gated with
`pgrep -x 'godot|blender'` against the character HQ round
(waits 0–190 s per step). No overlap failures.

## QA (final, `logs/hr-qa-final.log`, exit 0, fails 0)

- **LOD0 triangle delta 0 on all 13 guns** vs HO. LOD1/LOD2
  identical except **falcon LOD1 11512 → 11511** (−1 decimation
  collapse, reported honestly; LOD2 exact).
- Shared textures: **53 files, 5,999,830 B exact**.
- 44 GLBs: `extensionsRequired = none`, embedded images 0,
  bad/missing URI none, `COLOR_0` nongrey 0 on every GLB.
- Fresh import (`logs/hr3-import.log`): **0 SCRIPT ERROR**.
- Harness (`logs/hr-after.log`): **130 PASS, fails=0, 204 shots**.
  ARMORY/AABB/grip lines diff vs HO: identical except pistol
  `lh_fore` 0.301 → 0.304 (0.299–0.310 across HR runs — known
  unstable line, fore_dist unchanged 0.120).
- Export-pack check (`logs/hr-export.log`): PCK 156,036,880 B
  (HO 156,039,104; delta is concurrent character/other-round
  content, shared_tex lines 53 unchanged), temporary PCK
  **deleted** after checking. Content version unchanged.

## Screenshots

- `screenshots/v88ew-hr-compare-<gun>.png` — all 13 guns, 1920
  wide, HO before (left) vs HR after (right), receiver + armory.
- `screenshots/v88ew-hr-compare-marksman-stock.png`,
  `v88ew-hr-compare-pistol-recv.png`,
  `v88ew-hr-compare-crossbow-grip.png`,
  `v88ew-hr-compare-falcon-recv.png`,
  `v88ew-hr-compare-ridge-recv.png` — detail compares, 1920.
- `screenshots/v88ew-hr-montage-recv.png` — 2560-wide receiver
  montage.
- Raw harness shots: `screenshots/v88ew-hr-after-*.png` (204).

Logs: `logs/hr-measure-before.log`, `logs/hr-measure-after.log`,
`logs/hr-measure-final.log`, `logs/hr-build.log`, `logs/hr-pipe.log`,
`logs/hr2.log`, `logs/hr3.log`, `logs/hr-qa-before.log`,
`logs/hr-qa.log`, `logs/hr-qa-final.log`, `logs/hr-import.log`,
`logs/hr2-import.log`, `logs/hr3-import.log`, `logs/hr-after.log`,
`logs/hr-export.log`, `logs/hr-compare.log`,
`logs/hr-hashes-before.log`.
Scripts: `tools_src/hr_measure.py`, `hr_build.sh`, `hr_pipe.sh`,
`hr_tex.py`, `hr2.sh`, `hr3.sh`, `hr_harness.sh`, `hr_compare.py`.

## Strict rescore — unchanged

Defect fixes earn no automatic +1, and HR does not claim 100%
PUBG-like. Scores held exactly as HO: **P-416/viper 70, P-47/bear
69, P-249/buzzsaw 68, P-SCAR/falcon 67, P-AWM/longshot 66,
crossbow 63, P-98/marksman 62**; wasp/ridge/kite/hornet/pistol/
pump likewise held.

## Honest gaps

- Receiver is still not a true boolean machined cutout: falcon now
  has a machined-look dip + lips + walls + floor plate + recessed
  carrier at 4.3 mm depth — better, not a real port through a
  hollow receiver. Other guns' ports unchanged this round.
- Ridge bolt still protrudes 9.95 mm proud of the lip (AABB extent
  preserved) — groove breaks the sausage read, position is still
  not PUBG-like.
- Marksman checkering: bright dots eliminated (0.0000) and field
  lifted, but edge_frac halved (0.0094) — the dotted-vs-flat trade
  moved, not vanished; normal-map + grooves, not carved diamonds,
  field 51.5 still well under stock 91.3.
- Crossbow guard ring 12 / mean|d2| 0.36 improved; still facets
  slightly at extreme close-up, steps unchanged at 15.
- Pistol slide grain stronger (sd 5.0) but still normal-only, no
  base wear map; reads plain at armory distance.
- Falcon LOD1 −1 tri vs HO (decimation collapse).
- Scope rear core/rim/glint/cap untouched — not measurable in the
  current side-view harness; needs a rear-view shot + consistency
  rebuild across scope guns before any change.
- Shared texture files carry trailing pad bytes after JPEG EOI to
  hold the exact byte total (as HO); a future rebuild's embedded
  textures differ from shared until the swap is re-run.
- Pistol `lh_fore` harness line remains unstable (0.299–0.310)
  with fore_dist constant; not a geometry change.
- **Phone gate still pending**: FPS / touch / gyro on Omer's phone
  not verified; nothing here is claimed proven on device.
- Working tree contains concurrent character/other-round files;
  they are not HR and nothing was staged.
