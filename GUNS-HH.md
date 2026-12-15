# TDM Arena Guns — Round HH (2026-12-15)

Work only. **No commit, no release, no `version.json` bump, no staging**
(staged = 0 verified at end; `version.json` still 5.11.0 / code 61 /
content 15). Updater, lobby and characters untouched; ridge not
rebuilt. Own P-names and own models only; no ripped assets. Live
release stays APK v5.11.0 + Content v15.

## Measured root cause first

`logs/hh-measure-before.log` (HB shots):

1. **Hornet carrier blend was not a material problem — the carrier was
   never visible.** Hornet's big receiver recess panel (x 210–450 mm)
   overlapped the ejection port (397–463); its inner plate outer face
   (28.9 mm) sat **in front of the carrier face (28.5)**, so the port
   interior was a polymer plate: interior lum 47.7, sd 1.5,
   **edge_frac 0.0000**, receiver lum 49.5. Falcon had the same disease
   on the port's left edge (panel x 270–420, port 419–491). Also the
   cavity back plate sat 7 mm in, hidden inside the solid receiver on
   every gun, so the "cavity floor" was the receiver face itself.
2. **Marksman checker edge collapse was HB's roughness.** Grip checker
   ROI edge 0.0126 (GX) → **0.0019** (HB rough 0.64 killed diamond
   specular); field lum 57.5 vs stock 91.3 was already right.
3. **Pistol diagonal was texture, not geometry.** Slide exp 0.38→0.26,
   seg 10→8 and flat shading all left the diagonal in the exact same
   place. `tex_metal` procedural scratches `(x+2y)%1223` etc. are long
   straight diagonals in base **and** height/normal; on the pistol's
   big flat slide they read as a triangulation crease.
4. **Crossbow guard steps metric was counting slope.** Silhouette was
   already smooth (max |d2| 3 px, 1 kink); the real defect was
   uniform-u Catmull-Rom station spacing 1.9–13.3 mm — long segments
   on the front post banded in shading, dense corner stations wasted.
5. **Ridge bolt measured, not touched:** bolt body cy −29.45, r 8,
   outer 37.45 vs lip outer 27.5 → **9.95 mm proud of the lip**, and
   that protrusion is the AABB width extent. AABB-preserve rule keeps
   ridge untouched; gap stands.

## What changed

- **`eject_open()` cavity floor** (all 10 flat-bolt guns + ridge
  source-only): back plate offset 7.0 → **2.8 mm** — outer face
  0.3 mm behind the carrier face, 3.3 mm behind the lip. Dark cavity
  floor now actually visible around the carrier. Tri/AABB identical.
- **Hornet + falcon recess panels shrunk** clear of the port (hornet
  240→170 mm wide, falcon 150→110), tri-identical. Hornet carrier is
  visible for the first time: stepped dark steel in a black cavity.
  Hornet port interior lum 47.7 → **36.1**, sd 1.5 → **14.1**, edge
  0.0000 → **0.0107**, dark_frac 0 → **0.596**; eject ROI edge
  0.0055 → **0.0195**. Falcon eject dark_frac 0.115 → 0.151 (top
  cavity band now black; a tan frame band remains below the carrier).
- **`GunWalnutChecker`**: normal strength 0.85 → **1.1** (new `nstr`
  param in `mat()`), rough 0.64 → **0.56**, base slightly darker.
  Grip checker edge 0.0019 → **0.0410**, sd 8.0 → 12.8, field lum
  57.5 → 53.7 (stock 91.3). Diamond grid reads again; white diamond
  tips are still a touch crunchy at extreme close-up. First try
  (nstr 1.4 / rough 0.52) overshot to edge 0.0854 and was softened.
- **Pistol slide**: rail seg 10 → 8 + one station (funded exactly by
  barrel verts 20 → 24), flat shading on the rail, and
  **`GunMetalMatte` is now flat blued base (0.032, 0.034, 0.038),
  no maps** — the scratch diagonal is gone in the close-up. Slide-mid
  edge 0.0153 → **0.0101**, lum 55.3 → 60.6. Trade, honestly: slide
  grain is gone with the maps; serrations/geometry carry the read.
  Two dead ends measured and discarded: flat base + metal normal
  (diagonal survived in the normal map, lum washed to 94.6).
- **Crossbow guard**: arc-length resample, 30 stations at uniform
  **6.8 mm** spacing (was 1.9–13.3), extent/tris identical. Silhouette
  metrics did not improve (steps 17 → 17, kinks 1 → 3, mean |d2|
  0.46 → 0.55) — not claimed as a win; shading bands are more even
  but the guard still facets at extreme close-up.

## QA (final, `logs/hh-qa.log`, exit 0, fails 0)

- **LOD0 triangle delta 0 on all 13 guns** vs HB (12 rebuilt, ridge
  untouched; pistol rail/barrel funding exact at 10,880).
- Shared textures: **53 files, 5,999,830 B exact** (no new texture).
- 44 GLBs: `extensionsRequired = none`, embedded images 0, bad/missing
  URI none, `COLOR_0` nongrey 0 on every GLB.
- LOD diffs vs HB: three ±1 collapses only — crossbow lod1
  9,557 → 9,556, kite lod1 8,770 → 8,771, viper lod2 7,009 → 7,008.
  (LOD is *not* claimed exact overall.)
- Fresh import (`logs/hh-import.log`): **0 SCRIPT ERROR**.
- Harness (`logs/hh-after.log`): **130 PASS, fails=0, 204 shots**.
  ARMORY/AABB lines diff vs `logs/hb-after.log`: identical; only
  pistol `lh_fore` 0.316 → 0.314 (fore_dist unchanged 0.120).
- Export-pack check (`logs/hh-export.log`): PCK 154,680,448 B,
  53 `shared_tex` lines, 6 `tex_bakelite` lines; temporary PCK
  **deleted** after checking. Content version unchanged.

Concurrency, honestly: heavy steps were gated with
`pgrep -x 'godot|blender'` against the character rounds (HG/HI/HJ;
waits 10–150 s per step). Two overlaps still occurred (a character
Godot started during HH2 falcon build and during crossbow LOD
postprocess) — RAM stayed sufficient (≥428 MB available at the
tightest observed point) and every pipe completed cleanly. Five
build/pipe/harness iterations ran this round (HH–HH5, pistol-heavy);
each was gated the same way.

## Screenshots

- `screenshots/v88ew-hh-compare-<gun>.png` — all 13 guns, 1920 wide,
  HB before (left) vs HH after (right), receiver close-up + armory.
- `screenshots/v88ew-hh-montage-recv.png` — 2560-wide receiver montage.
- Raw harness shots: `screenshots/v88ew-hh-after-*.png` (204).

Logs: `logs/hh-measure-before.log`, `logs/hh-measure-after.log`,
`logs/hh-build.log`, `logs/hh-build2.log` … `hh-build5.log`,
`logs/hh-pipe.log`, `hh-pipe2.log` … `hh-pipe5.log`, `logs/hh-qa.log`,
`logs/hh-import.log`, `logs/hh-after.log`, `logs/hh-export.log`,
`logs/hh-compare.log`.
Scripts: `tools_src/hh_measure.py`, `hh_build.sh`, `hh_pipe.sh`,
`hh_qa.py`, `hh_compare.py`.

## Strict rescore — unchanged

Defect fixes earn no automatic +1, and HH does not claim 100%
PUBG-like. Scores held exactly as HB/GX: **P-416/viper 70, P-47/bear
69, P-249/buzzsaw 68, P-SCAR/falcon 67, P-AWM/longshot 66, crossbow
63, P-98/marksman 62**; wasp/ridge/kite/hornet/pistol/pump likewise
held. Hornet's carrier finally being visible and the pistol diagonal
root cause being found are defect repairs, not score moves.

## Honest gaps

- Receiver is still solid; port depth is lips + walls + cavity floor
  plate + recessed carrier, **not** a true boolean machined cutout.
  The cavity floor is only 3.3 mm behind the lip.
- Falcon cavity still shows a tan frame/receiver band below/right of
  the carrier; viper/wasp/kite/pump recess panels still overlap a
  strip of their ports (dark inner plates, so it reads as cavity —
  measured, left alone).
- Ridge keeps its protruding round bolt (9.95 mm proud of lip, AABB
  extent preserved) — measured this round, still not PUBG-like.
- Pistol slide is now flat-shaded and map-less: diagonal gone, but
  slide grain is gone too and the top chamfer band is a flat facet.
  The scratch diagonals remain in `tex_metal` on every other gun
  (shared-texture size must stay exact; regenerating the texture is
  a future round's call).
- Marksman checkering: diamond edge back (0.0410) but tips crunchy;
  still normal-map + grooves, not carved diamonds.
- Crossbow guard: uniform stations, silhouette metrics flat-to-worse
  (steps 17, kinks 3); faceting remains at extreme close-up.
- Three LOD ±1 collapses and the pistol `lh_fore` diff listed above.
- Scope rear core/rim/glint/cap limits untouched this round.
- **Phone gate still pending**: FPS / touch / gyro on Omer's phone
  not verified; nothing here is claimed proven on device.
- Working tree contains concurrent character/other-round files; they
  are not HH and nothing was staged.
