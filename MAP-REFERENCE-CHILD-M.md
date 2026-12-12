# MAP REFERENCE REBUILD — Child M (12 Dec 2026)

Omer reference picture: `~/workspace/user/files/1000282371_1_0mru.jpg`
(grey 3D model, top-down oblique). Rule applied: **placement / shape /
size / rotation exactly as pictured; colours/textures our existing
realistic ones** (Omer wazahat). Spawn small wall + 3 exits and the
solid border wall kept (standing rules). No commit, no version bump.

Screenshots: `screenshots/v58map-side-by-side.png` (reference | ours,
same angle), `v58map-before-after.png`, `v58map-final-{topdown,
overview,spawn,warehouse,slides,pergola-logs}.png`,
`v58map-before-topdown.png`. Harness:
`project/scenes/dev_v58_mapref.tscn` (`-- --prefix=...`).

## Element table — reference vs old map vs now

| Element | Reference picture | Old map (bhara rush) | Now (built) |
|---|---|---|---|
| Boundary | Elongated irregular hexagon, low fence + posts | Hexagon 78×46, solid 3.5 m wall + lip | Same hexagon + solid wall (Omer border rule, not lowered) |
| Ground | One clean light slab, ~80% open | Dark green-brown (slab fan winding was DOWN: culled + dark, grass apron showed), lane bands, splats, cracks, puddles, tyre marks | Winding fixed, light open concrete slab, faint joints only; all wear clutter removed |
| Centre warehouse | RECTANGLE ~19×11, flat roof, skylight strip 2×5 at west third (N-S), north annex lower roof w/ 2 square skylights, south fin/platform, west plank bars | SQUARE 17.3×17.3 (299 m²), ridge, 2 diamond skylights, 4 roof vents + 2 AC, corner blocks, canopies | 19×11 (209 m²), flat roof, 2×5 skylight strip x=-4.5, north annex canopy w/ 2 dark skylights, south fin + east platform, west plank platforms; 4 doors (x=±9.5, z=±5.5) |
| Warehouse interior | (not pictured) | Shelving, corner pallet stacks, barrels, cones, concrete blocks, hazard plinth | Clean: 2 indoor containers + LMG + step crates + pillars/trusses/lamps only |
| West spawn | 2 open mono-pitch canopies, gap at centre | Open strip + closed spawn room (v4.1) | 2 canopies per end (posts clear of exits/spawns), small wall + 3 exits kept; east end cropped in picture → rotational twin built |
| West yard | Square flat block NW; L (bar+leg) centre-west w/ slide west; angled block NE of L w/ ramp; log pile SW; diagonal train; pergola NW; fence crate pair N; diagonal container S; single fence crate S | Spawn-exit container across lane, L at (19.5,7.5)-twin, flank container, diagonal, small block, train, huge lumber shed at widest point, crate towers + barrels at every element | Every pictured element at pictured spot/size/rotation (see coordinates in `_stage_yards`); no crate towers/barrels |
| East yard | Diagonal train NE; small gabled shed + box; L (bar+leg south) w/ ramp; single container w/ east ramp; pergola SE; log pile at south notch; open-top square frame; diagonal container N; fence wall+steps N; angled fin S | Mirror of old west set | As pictured, each element placed individually (not auto-twinned) |
| Containers count | ~8 yard blocks + 2 trains | 12 yard + 2 indoor + 2 corner = 16 | 8 yard + 2 indoor = 10, trains 2 |
| Ramps/slides | Wedge ramps at L west, angled block west, east L corner, single container east | 2 ramps per L (4 total) | 4 ramps at pictured ends (west L, angled block, east L leg east face, single east face) |
| Crates | Very few singles/pairs | 2-high towers at ~12 spots + stacks | Singles/pairs only where pictured (~9) |
| Outside surround | Empty (black) | Roads, outside container stacks (10), 40 trees, 80 bushes, floodlights, power poles | Roads + outside stacks removed, trees 22, bushes 28; skyline/hills/crane kept (in-game backdrop) |
| Open ground | ~80% | ~75% footprint-open but visually filled (dark ground, clutter, outside stacks) | ~79% footprint-open excl. canopy roofs (posts only on ground); visually open light slab |

## Removed / moved / added

- REMOVED: spawn-exit containers ×2, flank containers ×2, old L
  positions, warehouse corner blocks ×2, flank lumber sheds ×2,
  spawn rooms ×2, crate towers, yard barrels, warehouse shelving/
  corner stacks/cones/blocks, roof vents/AC/ridge/diamond skylights,
  ground bands/splats/cracks/puddles/tyre marks/grass tongues,
  detail oil/crossings/chevrons/scars, outside roads + container
  stacks, half the trees/bushes/grass tufts.
- MOVED/RESHAPED: warehouse 17.3² → 19×11; trains to pictured
  diagonals (W (-14.5,7.5) rot +18°, E (16,-7.5) rot -28°);
  diagonals to (3,-12.5)/(-4.5,12.5) rot 32°.
- ADDED: pergolas NW (-10.5,-17.5, 28°) + SE (13.5,16.5, -22°),
  log piles W (-24.5,6) 4 logs + S (7,19) 5 logs, square block NW
  (-26,-10.5), open frame SE (29.5,8.5), small shed NE (25,-6.8),
  spawn canopies ×4, skylight strip, north annex canopy, south fin,
  west plank platforms, fence crates/fins.

## Fairness note

Pictured layout is near-180°-rotational but not exact (west log pile
↔ east shed, square block NW ↔ open frame SE, west L vs east L
mirrored differently). Omer design-exact priority: built as pictured.
Bot routes are authored rotationally and swept both directions, so
neither team has a blocked lane; cover value is roughly equal
(each half: 1 train, 1 L, 1 diagonal, 1 pergola, 1 log/shed mass).

## Verification

- Route test `tests/v26_route_test.tscn`: **111/111 PASS** (all lanes,
  both teams, jitter samples, spawn→first waypoint, cover points,
  reference element centres occupied, spawn wall 3 exits, warehouse
  rectangle walls/open yard).
- Collision test `tests/collision_damage_test.tscn`: **33/33 PASS**
  (test coordinates updated to new wall/log-pile spots).
- Sim `--sim --target=3`: completed 3-1 in ~18 s, all lanes sampled
  both teams, kills on centre+flanks. (Sim has no stuck counter;
  stuck evidence = route sweep 111/111 + sim completing with lane
  movement. Honest gap: no dedicated stuck metric.)
- Minimap icons + sfx indoor zones updated to new layout.
- Map build ~1.0-1.5 s in harness (was ~4.7 s in the before run,
  parallel contention differs; fewer meshes regardless).

## Honest gaps

- East spawn is cropped in the picture; canopies there are the
  rotational twin of the pictured west end, not pictured fact.
- Border wall stays solid 3.5 m (Omer rule) vs pictured low fence.
- Warehouse keeps 4 doors + indoor containers/LMG (gameplay frame);
  pictured doors only partly visible.
- Backdrop skyline/trees/crane outside remain (reduced), pictured
  surround is empty.
- Positions are measured off an oblique 739×415 picture: ±1-1.5 m
  per element; shapes/rotations/counts are exact as pictured.
