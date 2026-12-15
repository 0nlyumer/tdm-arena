# MAP REBUILD — GLB measured (15 Dec 2026)

Omer hukum: "jab bhi deliver karo to make sure ke map ka kaam
mukammal ho gaya ho" — map mukammal hue baghair koi delivery/release
nahi. This round: map only. **No commit, no release, no version bump,
no staging.** version.json stays live Content v15, marker stays
CONTENT v15 (cancelled-release audit: HEAD 7e0992c = v5.11.0/content
v15 release; the cancelled Content v16 child and HX character / HU
guns children left only uncommitted working-tree changes — 199
modified tracked files, staged empty; nothing was bumped or pushed).

Source of measurements: `map-measure-bu/MEASUREMENTS-GLB.md` +
`objects.csv`/`compare.csv` (BU child). The GLB itself is ripped
geometry: measurement only, never copied/rendered/committed as a game
asset. All geometry/shapes/colours/textures below are ours.
Alignment: warehouse origin anchor, `our_x = glb_z + 63.698`,
`our_z = 67.358 - glb_x`, true metres, no scale factor. East half
~4–5 m longer — asymmetry kept, not symmetrised.

Honesty note: node/AABB targets are mm-exact as stored; object-type
identification and sub-objects inside the warehouse/spawn meshes
(doors, skylights, indoor blocks) carry the BU report's ±0.1–0.5 m
interpretation uncertainty. No 0.01% claim where that applies.
Built values below are the authored constants in
`project/scripts/map_builder.gd` (verified by raycast/sphere in
`project/tests/map_glb_test.gd` 39/39 and route sweep 121/121).

## Arena / boundary

| Element | GLB target | Built | Delta |
|---|---|---|---|
| Fence extent | 97.88 × 73.79 m, x −46.22..+51.66, z −37.22..+36.56 | polygon corners §3 (x −50.1..+54.1 incl. spawn buildings, z −36.3..+35.6) | corners ±0.3 m interpretation |
| Boundary form | 73 fence segments h2.28–2.49 | solid wall 3.5 m + coping + inward lip + invisible tall collider on same polygon | height +1.0 m — Omer standing border rule (climb/exit/view blocked) overrides GLB fence |
| Spawn extent | buildings x −50.12..+54.08 | −50.12..+54.11 | ≤3 cm |
| Ground | flat plane y0 | concrete slab fan on polygon + grass apron, no road | — |

## Warehouse (centre, origin)

| Part | GLB target | Built | Delta |
|---|---|---|---|
| Floor slab | 25.10 × 22.20, top y0.38 | 25.10 × 22.20, top y0.38 + perimeter skirt ramps | 0 |
| Walls outer faces | 24.11 × 21.46 (x±12.06, z±10.73) | outer faces x±12.06, z±10.73 (0.35 thick, centre lines inset) | 0 |
| Eaves | y6.93 | y6.93 | 0 |
| Roof | gable, ridge x-axis y10.54, overhang x±12.72 z±12.02, slope ~17.9°, 4 bays × 6.27 | gable ridge y10.54 (+0.14 cap), overhang 25.44 × 24.04, slope 17.7°, bay seams at x −6.27/0/+6.27 | slope 0.2° |
| Skylights | holes both slopes ~3.5 × 2.0, rotational x ranges | glass panes + mullions at measured x ranges (z+ slope x −7.8/−1.8; z− slope x −1.8/+4.2), solid (no hole) | interpretation ±0.5 m; hole→glass flagged |
| Window band | all 4 walls y3.65..4.45 | all 4 walls y3.65..4.45 + mullions | 0 |
| Main doors | every face centred, 5.59 wide, top y3.22 | 4 × 5.59, top y3.22, lintel above | 0 |
| Side doors | end faces 4.02 wide, W z −9.49..−5.49, E z +5.47..+9.49, top y3.22 | W centre z−7.49, E centre z+7.48, 4.02 wide, top y3.22 | ≤2 cm |
| Aprons | outside every door, top y0.38; end 3.20×4.45, side-door 3.20×3.06, side 3.14×4.45 | same sizes, slope to ground | 0 |
| Indoor blocks | AABB 8.74 × 5.05, h2.93, centres (±1.62,∓2.76), ~19° tilt interpretation | 7.9 × 2.6 × 2.93 container blocks, centres (1.62,2.76)/(−1.62,−2.76), rotY −19° both (rotational twins), on floor y0.38 top y3.31 | AABB of built ≈ 8.74 × 5.05 by construction; tilt sign is interpretation |
| Corner crate stacks inside | 1.73 × 1.46, top y3.82, (−10.70,+9.00)/(+10.58,−9.00) | same footprint/centres, 2 layers top y3.82 | 0 |
| Columns | lines z=±4.50, bay joints x≈−12/−5.95/0/+5.98/+12 | z=±4.50, x −11.4/−5.95/0/+5.98/+11.4, solid | end columns 0.6 m inboard (wall clearance) |
| Trusses | x=−5.95/0/+5.98 full width | same x, bottom chord y6.55 solid + diagonals + king post | 0 |
| Centre | open floor (no LMG mesh) | LMG plinth 3.2 × 3.2 h0.35 kept (gameplay) | flagged addition |
| Step crates | none inside | 2-step crates at block ends (1.3 + 1.9) for block-roof climb | flagged addition |
| Outside corner stacks | 7 crates 2.57×1.47×1.34, top y4.18, (−13.50,+8.25)/(+13.35,−7.85), footprint ~5.2×2.7 | 7 crates same footprint/centres, layer h1.39 top y4.18 | crate h +5 cm/layer |
| End-face walls ×4 | 3.96 × 0.50 × 2.31 at (−13.82,−10.06)/(−13.72,−5.16)/(+14.12,+10.10)/(+14.16,+5.06) | same centres/size + coping | 0 |
| Side fins ×2 | 6.24 × 1.10 × 4.60 at (−5.20,−13.64)/(+5.79,+13.62) | same centres/size + cap | 0 |
| Removed | annex canopy, south fin, plank platforms, skylight strip — no GLB counterpart | removed | — |

## Spawn buildings

| Part | GLB target | Built | Delta |
|---|---|---|---|
| West | centre (−44.38,−4.89), 28.48 × 11.48 × 6.29, rotY 90.7° | centre (−44.38,−4.89), 28.48 wide × 11.48 deep × 6.29, axis-aligned | rot 0.7° not applied (shell square to arena) |
| East | centre (+48.37,+1.74), same size, rotY −90.6° | centre (+48.37,+1.74), same size | rot 0.6° not applied |
| Body/porch | main body depth ~8.9, canopy front to front line, floor y≈3.05 inside (2-storey) | main body 8.9 deep + canopy porch 2.56, upper floor slab y3.05 at back + stairs + railing | interior layout ours (GLB exits/interior unresolved) |
| Exits | unresolved in GLB mesh | 3 exits per building, 3.2 wide top y3.4 (Omer standing rule) | flagged |
| Spawns/protection | — | 4 spawn points inside hall per team; protection bounds = building shell AABB 11.48 × 28.48 | — |

## Grouped objects (centre x,z / size L×W×H / rotY°)

Built = target exactly for every row below unless a delta is noted.
rotY is Godot rotation.y for the long axis.

| Object | Centre | Size | rotY | Delta |
|---|---|---|---|---|
| Train W | (−22.86,+6.76) | 13.86×3.43×3.94 | 102.7 | body top built y3.37, roof ~3.67 (target body 3.11, roof 3.58, AABB 3.94) |
| Train E | (+25.34,−8.03) | 13.86×3.43×3.94 | 103.9 | same |
| Long container L-bar W | (−27.98,−10.05) | 10.24×2.60×3.20 | 90 | 0 |
| Long container flank W | (−17.61,−19.18) | 10.24×2.60×3.20 | 90 | 0 |
| Long container flank E | (+19.90,+18.14) | 10.24×2.60×3.20 | 90 | 0 |
| Long container L-bar E | (+28.49,+7.53) | 10.24×2.60×3.20 | 90 | axis same (−90 ≡ 90) |
| Short container L-leg W | (−24.27,−6.25) | 5.17×2.60×3.20 | 0 | 0 |
| Short container L-leg E | (+24.64,+3.85) | 5.17×2.60×3.20 | 0 | 0 |
| Spawn-exit container W | (−32.63,+6.18) | 8.78×3.00×2.71 | 90 | 0 |
| Spawn-exit container E | (+36.57,−7.13) | 8.78×3.00×2.71 | 90 | 0 |
| Diagonal container W (0267) | (−11.78,−25.73) | 8.78×3.00×2.71 | −30.2 | 0; roof crates top y3.78 |
| Diagonal container E (0267) | (+14.51,+25.10) | 8.78×3.00×2.71 | −37.1 | 0; roof crates top y3.78 |
| Diagonal container S (0616) | (−5.73,+18.92) | 6.14×2.49×2.54 | 22.9 | 0 |
| Diagonal container N (0616) | (+8.09,−19.27) | 6.14×2.49×2.54 | 22.9 | 0 |
| Pergola NW | (−9.30,−30.24) | 8.33×6.53×5.67 | 61.0 | posts to y4.70, slat roof to y5.66 |
| Pergola SE | (+11.57,+29.31) | 8.33×6.53×5.67 | 54.2 | same |
| Ramp W L | centre (−31.42,−6.14) | run 4.28, rise 3.20, w2.0, slope 36.85° | axis x | centre Δ7 cm (top edge on container face) |
| Ramp W flank | centre (−21.05,−21.02) | same | axis x | centre Δ12 cm |
| Ramp E flank | centre (+23.34,+20.45) | same | axis x | centre Δ20 cm |
| Ramp E L | centre (+31.93,+3.83) | same | axis x | centre Δ6 cm |
| Ramp vertical W | (−26.57,−12.89) | panel 2.0 wide, y0.36..5.70 | — | built y0.36..5.70 against L-bar face |
| Barrel/crate piles ×2 | (−18.82,+20.35)/(+23.72,−18.62) | 4 units 1.27×1.21×1.15, pile ~2.6×2.6 | ~20 | 2 crates + 2 barrels per pile (type interpretation) |
| Single box | (−19.57,+26.00) | 2.56×1.45×1.45, y0.93..2.39 | 67.0 | on support stack (GLB support unresolved) |
| Crate boxes ×2 | (−27.70,−4.22)/(+28.38,+1.50) | 2.11×2.06×1.72 | 0 | 0 |
| Flank fins ×2 | (−1.34,+26.74)/(+3.05,−28.80) | 3.96×0.50×2.31 | axis x | BU table rotY ~90 vs "axis x" note conflict; built axis x (parallel to boundary straight), flagged |
| Sign/billboard | (+26.98,+10.59) | 3.21×0.60, panel y3.05..5.79 | 0 | posts + panel, top y5.79 |
| Block/shed E | (+37.22,+16.02) | 3.35×2.23×3.73 | 0 | + roof slab/coping |
| Removed (no GLB counterpart) | square block NW, shed NE, open frame SE, log piles as built, spawn wall + 3-exit strip, blue spawn boxes, road | removed | — | spawn exits now in building front walls |

## Gameplay integration

- Arena/boundary/ground/backdrop resized to true extent; backdrop
  pushed out (buildings 125–175 m, tower/crane moved); shadow
  distances per tier 48/56/76/92/104 m, fog density eased for the
  longer sightlines. Camera far unchanged (300/600 already covers).
- Spawns inside exact spawn buildings, 3 exits each, protection =
  shell bounds, respawn sweep unchanged (pick-spawn clear check).
  Asymmetry preserved (east building 3.99 m farther, z offset).
- Bot routes rebuilt per lane on the measured geometry (authored
  west→east, team 1 runs the same swept path reversed), cover
  points rebuilt, indoor-block roof sniper route via step crates,
  warehouse interior channel between tilted blocks. Route sweep
  121/121, sim target=3 seed44 FINAL 0-3 stuck 0, target=10 seed45
  FINAL 10-8 stuck 0.
- Collision solid: walls/doors lintels, containers, trains,
  pergola posts/beams, crates, ramps (36.85° < floor_max 50°),
  columns, truss chords, fence + tall invisible boundary. Slide/
  vault/climb verified in collision suite 38/38 (climb crate→block
  roof, ramp drive to container roof, prone/sprint wall solidity,
  boundary ground + roof).
- Minimap boundary/icons/doors/spawn buildings/extent updated;
  compass/HUD unchanged (world-space), SFX indoor zones and
  footstep ground zones resized, match boundary-rescue bounds
  x −52..+56, |z| 38. LAN spawn/look sync untouched.
- HUD/lobby/updater/characters/guns untouched. version.json
  untouched (Content v15 live).

## QA (fresh, sequential; logs/mapglb-*.log)

- Import: 0 SCRIPT ERROR.
- Map measurement/collision: 39/39 (`tests/map_glb_test.gd`).
- Route sweep: 121/121 (`tests/v26_route_test.gd`, updated counts).
- Collision/damage: 38/38. QA UI: 34/34. Touch: 72/72.
  CF asset: 273/273.
- Sim target=3 seed44: FINAL 0-3, stuck_events=0.
  Sim target=10 seed45: FINAL 10-8, stuck_events=0.
- LAN bk pair --ws: host 16/16 + client 4/4.
- audit_export_trim: FAIL — 4 attach_scope_2x textures match export
  excludes. Pre-existing in the unreleased HX/HU guns batch
  (attach_*.glb modified in working tree); map round touched no
  guns/presets. Must be fixed in the release round, not here.
- Screenshots 1920×1080: screenshots/mapglb-{topdown,overview,
  spawn-west,spawn-east,warehouse-outside,warehouse-inside,
  centre-roof,flank-north,flank-south,train-yard}.png
  (draw calls 69–91, ~102k primitives overview).
- Performance/FPS: phone-only judgement; desktop draw calls in
  line with previous map. Bigger arena = longer sightlines, tier
  shadow/fog adjusted; Omer phone test decides.

## Remaining gaps / flags

- Character 100% gate NOT met (unchanged, never claimed).
- Skylights are glass panes, not open holes (roof unreachable in
  normal play; sniping through roof not a route).
- Spawn building interior/exits and indoor-block tilt sign are
  interpretation inside exact measured shells.
- Border wall 3.5 m vs GLB fence 2.28–2.49 m: Omer standing rule.
- audit_export_trim guns-batch failure blocks release until fixed
  in the release round.
- Next step after Omer map approval: release round (fix trim,
  version bump, delta, publish) — not done here.
