# TDM Arena Guns — Round GX (2026-12-15)

Work only. **No commit, no release, no `version.json` bump, no staging**
(staged = 0 verified at end; `version.json` still 5.11.0 / code 61 /
content 15). Updater, lobby and characters untouched. Own P-names and
own models only; no ripped assets. Live release stays APK v5.11.0 +
Content v15.

## Measured root cause first

GW had opened the eject port, but the bolt inside still read as a thin
light strip (viper/bear/kite) or barely at all. Geometry audit of the
builder constants (mm, 11 eject guns; `logs/gx-measure-before.log`):

- Open height after the two 3.5 mm lips: kite **6**, marksman 9,
  longshot 10, pump 12, ridge 13, falcon 14, wasp 15, bear/hornet/
  buzzsaw 17, viper 19 mm. On **7/11 guns the round bolt diameter
  exceeded the open height**, so the lips clipped it.
- Bolt outer face was flush with or proud of the lip outer face on
  **8/11 guns** — nothing was visually recessed.
- The solid receiver face sat only ~2–4 mm behind the lip: no tunnel,
  no depth wall, so the "port" had no machined-cutout read.
- A round cylinder along X naturally renders as one narrow specular
  strip — that strip *was* the GW bolt read (kite grey strip).

Ridge was the exception: its round bolt protrudes 14 mm and defines the
−Y AABB extent (−37.45 mm); it already read well, so GX kept it and its
extent exactly.

## What changed

Shared helpers (`tools_src/build_guns_v36.py`):

- `eject_open()`: lips 3.5 → **1.6 mm** on all four sides; four inner
  **depth walls** added from the lip perimeter back to the existing
  back plate (7 mm in). +48 tris per eject gun, funded per gun below.
  Port centre/extent in Y unchanged.
- New `bolt_flat()`: the round eject-bolt cylinder is replaced on
  10 guns by a **flat tapered-end carrier face** (8-point prism,
  28 tris) recessed behind the lip outer face, plus dark detail boxes
  (longitudinal groove, notch, wear strip on pump; 12 tris each).
  Detail 1 = 40, detail 2 = 52, detail 3 = 64 tris.
- Port heights raised where the frame/receiver allowed: viper 26→29,
  bear 24→25, wasp 22→25, falcon 21→24, marksman 16→19 (open
  9→15.8 mm), longshot 17→20 (open 10→16.8), buzzsaw 24→27,
  ridge 20→23, kite 13→17 (open 6→13.8, frame 18→20), pump 19→21.
  Hornet port stayed 24 mm.
- Exact tri funding per gun (barrel/nut/drum/comp/charging-stem/
  receiver-top segment reductions, ridge bolt verts 27→15 for its
  walls, pump bolt 112→64 paying its own walls). LOD0 delta 0 on
  every gun — see QA.

Materials:

- `GunMetalMatte` (same shared `tex_metal`, no new texture) for pistol
  slide rails/front/rear, barrel and muzzle. Name keeps "Metal" so
  `weapon_skins.gd` skin-role mapping is unchanged.
- `GunWalnutChecker`: walnut base colour with **only** the bakelite
  checker normal + roughness maps (no dotted base-colour map, no new
  shared file), UV scale 5.0 ≈ 6.25 mm checker period. `mat()` now
  allows `maps[0]=None` (base colour + normal/roughness).

Marksman: wrist + forend diamond-panel inners switched to
`GunWalnutChecker`. Discovered while building: in GW, border and inner
were the *same* `GunWalnutDark` object, so the carved strips applied
to both layers; with a distinct inner material the border became one
prism and marksman initially came out **−160 tris**. Those 160 were
spent, not padded: 12 diagonal checker-groove boxes (6/side, 144 tris)
+ barrel-front verts 17→21 (16). Final delta 0, parts 392.

Pistol: slide-rail loft stations 4 → 6 per side (splits the 110 mm
middle quad), profile/extents unchanged, +80 tris funded exactly
(barrel verts 30→20, muzzle 16→12, frame seg 14→12, grip seg 14→13).

Crossbow: guard path Catmull-Rom resampled 20 → **28 stations**, ring
15 → 12 (600 → 672 tris), funded exactly (cams 24→20 ×2, cam grooves
35→29 ×2, carbon bolt 13→15 spend-back).

### GX2 visual iteration (same round, after first harness)

First GX harness showed the flat carrier in `GunMetalMid` was too dark
to read (viper/bear bolt nearly invisible; hornet eject edge
0.0309 → 0.0107, dark 0.433 → 0.530), the first matte pistol material
(rough 0.64 / metal 0.45) washed the slide grey (slide dark_frac
0.608 → 0.162), and the marksman grooves were oversized X "laces"
over a taupe field. Fixes, tri-neutral, 11 guns rebuilt
(ridge/crossbow kept):

- Carrier face material → `GunBoltSilver` (worn silver, now recessed
  with groove/notch instead of proud).
- `GunMetalMatte` → rough 0.50 / metal 0.70.
- Checker base darkened (0.045,0.022,0.010) → (0.030,0.015,0.007);
  grooves 30×1.8 mm near-black → 18×1.2 mm `GunWalnutDark`.

## QA (final, `logs/gx-qa.log`, exit 0, fails 0)

- **LOD0 triangle delta 0 on all 13 guns** vs GW.
- Shared textures: **53 files, 5,999,830 B exact**.
- 44 GLBs: `extensionsRequired = none`, embedded images 0, bad/missing
  URI none, `COLOR_0` nongrey 0 on every GLB.
- LOD triangle diffs vs GW are ±1 collapse only, on five LODs:
  falcon lod1 +1 (11,512), longshot lod2 +1 (5,555), kite lod1 +1
  (8,771), hornet lod1 −1 (9,237), crossbow lod1 +1 (9,557). All other
  LOD1/LOD2 counts match GW. (LOD is *not* claimed exact overall.)
- Fresh import (`logs/gx-import.log`): **0 SCRIPT ERROR**.
- Harness (`logs/gx-after.log`): **130 PASS, fails=0, 204 shots**.
  ARMORY/AABB/grip lines diff vs `logs/gw-after.log`: **none**.
- Export-pack check (`logs/gx-export.log`): PCK 154,362,144 B,
  53 `shared_tex` lines, 6 `tex_bakelite` lines; temporary PCK
  **deleted** after checking. Content version unchanged.

Concurrency note, honestly: heavy steps were gated on the character
rounds' Godot process (build waited 70 s before viper; import/harness
gated 80–300 s). One overlap did occur — a character lobby Godot run
started while GX LOD postprocess node work was already running; RAM
stayed sufficient and the pipe completed cleanly.

## Before/after metrics (`logs/gx-measure-before.log` → `-after.log`)

Receiver-band edge_frac rose on 9/11 eject guns (falcon/ridge flat):
viper 0.0353→0.0407, bear 0.0360→0.0423, wasp 0.0264→0.0300,
marksman 0.0272→0.0305, longshot 0.0505→0.0550, buzzsaw
0.0261→0.0328, kite 0.0336→0.0371, hornet 0.0151→0.0179,
pump 0.0294→0.0320; midgrey (carrier) appeared in every band
(e.g. hornet 0.004→0.050, wasp 0.011→0.086).

- Hornet eject ROI: lum 38.3→73.7, edge 0.0309→**0.0485**,
  dark 0.433→**0.145**, midgrey 0.023→0.372.
- Kite eject ROI includes sky (light 0.371 both) — not used as proof;
  visually the thin grey strip is now a recessed silver carrier with
  groove inside a taller port.
- Pistol slide: lum 64.2→71.3, dark 0.608→0.511, midgrey
  0.063→0.066, light 0.147→0.153. Barrel: midgrey 0.152→0.159 and
  light 0.149→0.162 — **slightly worse**; sheen reduced on the slide,
  not eliminated (see gaps).
- Marksman checker: edge 0.0231→**0.0315**, lum_sd 18.1→30.0,
  dark 0.867→0.811 — diamond checkering now reads; field is still
  lighter than the stock.
- Crossbow guard bottom steps ≥3 px: 17→**16** only. Corner edge
  BL 0.0936→0.0908, BR 0.1277→0.1454. Smoother, not smooth.

Visual check (wide compares below): flat silver carrier reads inside a
thinner-lipped, deeper port on viper/kite/marksman/hornet/bear; no
rainbow/COLOR_0 artefacts, no floating lips/walls or port edges above
receiver tops; pistol slide back to black with the diagonal still
visible; marksman grooves subtle, no laces.

## Screenshots

- `screenshots/v88ew-gx-compare-<gun>.png` — all 13 guns, 1920 wide,
  GW before (left) vs GX after (right), receiver close-up + armory.
- `screenshots/v88ew-gx-montage-recv.png` — 2560-wide receiver montage.
- Raw harness shots: `screenshots/v88ew-gx-after-*.png` (204).

Logs: `logs/gx-measure-before.log`, `logs/gx-measure-after.log`,
`logs/gx-build.log`, `logs/gx-build2.log` (marksman funding fix),
`logs/gx-build3.log` (GX2 rebuild), `logs/gx-pipe.log`,
`logs/gx-pipe2.log`, `logs/gx-qa.log`, `logs/gx-import.log`,
`logs/gx-after.log`, `logs/gx-export.log`.
Scripts: `tools_src/gx_measure.py`, `gx_build.sh`, `gx_pipe.sh`,
`gx_qa.py`, `gx_compare.py`.

## Strict rescore — unchanged

Defect fixes earn no automatic +1, and GX does not claim 100%
PUBG-like. Scores held exactly as GW: **P-416/viper 70, P-47/bear 69,
P-249/buzzsaw 68, P-SCAR/falcon 67, P-AWM/longshot 66, crossbow 63,
P-98/marksman 62**; wasp/ridge/kite/hornet/pistol/pump likewise held.

## Honest gaps

- The receiver is still fundamentally solid. GX adds thin lips, depth
  walls, a back plate and a recessed flat carrier — a depth illusion,
  **not** a true boolean machined receiver cutout.
- Ridge keeps its protruding round bolt (AABB extent preserved);
  it is the one eject gun without the flat carrier.
- The silver carrier can read slightly plate-like at close range on
  viper; groove/notch/recess mitigate, not erase.
- Pistol: top sheen stripe and the slide-rail diagonal triangulation
  line remain visible; barrel midgrey/light metrics got slightly
  worse. Matte material helped the slide, not the barrel.
- Marksman checkering is normal-map + groove geometry, not fully
  carved individual diamonds; checker field still lighter than stock.
- Crossbow guard faceting remains (steps 17→16); ring segment cut
  15→12 is part of that trade.
- Five LOD ±1 collapses listed above.
- Scope rear core/rim/glint/cap limits untouched this round.
- **Phone gate still pending**: FPS / touch / gyro on Omer's phone not
  verified; nothing here is claimed proven on device.
- Working tree contains concurrent character/other-round files; they
  are not GX and nothing was staged.
