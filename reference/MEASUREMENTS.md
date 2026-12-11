# Warehouse TDM — measured layout (v2.4.0 map rebuild, 11 Dec 2026)

Method: positions/sizes measured in pixels off the published top-down
minimap image (`pubg-warehouse-map-layout.jpg`, 740×804; arena spans
≈1205×750 px in the 2× crop used for measuring) and converted with the
arena as the anchor. No ripped model/geometry was used; everything is
rebuilt from these proportions with our own models. Gameplay frame is
kept at the existing 72 × 46 m (x = spawn-to-spawn, z = flank-to-flank)
because bot routes/lanes in `match.gd` are authored in that frame —
the reference arena ratio (length:width ≈ 1.61) vs ours (1.57) is close,
so proportional placement transfers with ≤3% stretch. Reference "north"
spawn = our +x; reference east = our +z. The layout is 180° rotationally
symmetric (NOT mirror): every north-half element has a twin at (−x,−z).

Scale anchors / sanity: a real 20 ft container is 6.06×2.44×2.60 m and a
character ≈1.8 m. In the minimap the long white containers measure
≈8 m at arena scale — the source game stylises object sizes, so yard
containers are built at the measured 6.6–8.0 m length, 2.6–2.8 m wide,
2.6 m high; indoor containers stay true 6.06×2.44×2.60 (route step
crates depend on it). Door width 2.4 m, crouch cover 1.1 m.

Uncertainty: minimap icons are simplified (white blocks may merge
crates+container), ±0.5–1.5 m per element; heights are NOT in the
top-down image — heights come from the flyover/gameplay shots and
standard sizes (±0.4 m). Elements marked † were nudged ≤2 m off the
measured spot in v2.4 to keep the old bot route corridors unblocked;
v2.6 rewrote the bot routes rotationally around the exact spots and
moved every † element onto its measured centre (route sweep 57/57),
so no † nudges remain. v2.7 grew the warehouse wall box to the
measured square and re-audited the minimap icons 1:1 against the
built centres/sizes/yaws (train icon now at (15.7,−4.3)).

## Boundary / ground
| Element | Measured | Built |
|---|---|---|
| Arena outline | elongated hexagon, straight spawn ends ≈46% of max width, widest points offset rotationally (E point north of centre, W point south) | v3.0.0 polygon (x,z): (39,±12.5) (27,16) (10,23) (−4,21) (−24,14.5) (−39,±12.5) (−27,−16) (−10,−23) (4,−21) (24,−14.5) — 78×46 m; low wall h2.6 + fence, tall invisible collision on same polygon |
| Ground | grey concrete centre, green/worn edges outside lanes | concrete polygon slab = boundary shape, grass/dirt apron outside, asphalt centre lane, flank lanes shortened to polygon |

## Centre warehouse
| Element | Measured | Built |
|---|---|---|
| Footprint | near-square ≈24% of arena length (≈17.3 m) | v2.7: walls 17.3×17.3 square, roof overhang 18.7×18.7, h4.6 (was 16×14 + overhang compensation) |
| Roof | dark, ridge along spawn axis, 2 diamond skylights on the diagonal, white corner blocks NW/SE, door canopies E/W | dark grey-brown roof (minor colour change per Omer), ridge beam, 2 rotated skylights at (2.6,2.6)/(−2.6,−2.6), corner blocks at (10.4,−7.2)/(−10.4,7.2) (moved out of the 17.3 wall box in v2.7), canopies over z=±8.65 doors |
| Entrances | 4 (guides + minimap gaps) | 4 × 2.4 m, centred on each face: x=±8.65 z=0 and z=±8.65 x=0 (v2.7; centre-lane/roof bot routes pass straight through) |
| Indoor containers | 2, flanking centre LMG (guides) | 6.06×2.44×2.60 at (0,±3.2), step crates x=±4 (unchanged, roof route) |

## Per half (north/+x listed; twin at 180°)
| Element | Measured centre (x,z), size | Built centre, size, height |
|---|---|---|
| Spawn compound | ~~x 29–36 container-type compound~~ SUPERSEDED v3.0.0 (see below): strip ~5.5 m deep × ~25 m wide, simple front wall, 3 exits | open strip wall \|x\|=33.5 to back \|x\|=39, z ±12.5, wall z −11..11 h2.7 centre gap 3 m + end passages z=±11.8; spawns x=±36.6 z=−6..6 |
| Spawn-exit container | (25.3,−1.8), 8.1×2.8, long axis across lane | (25.3,−1.8) exact since v2.6, 8.1×2.8×2.6 axis z, pale cream; step crates beside |
| Train carriage | (15.7,−4.3), ≈10.8×2.8, diagonal ≈14° off flank axis, dark roof/light ends | (15.7,−4.3) exact since v2.6, 10.8×2.6, body h2.9 on bed, rot ≈14° from z axis; step crates at side; minimap icon moved to the same spot v2.7 |
| L-wall (container L) | bar (19,7.5) + leg toward centre at z≈5, overall ≈6×6 | bar (19.5,7.5) 6.4×2.6×2.6 axis z; leg (16.5,4.8) 5.4×2.6×2.6 axis x |
| Flank container | (13.9,12), 6.6×2.1 axis z | (13.9,12) exact since v2.6, 6.6×2.6×2.6 axis z |
| Diagonal container | (5.6,−12), 5.4×2.1, ≈35° | (5.6,−12) exact since v2.6, 5.4×2.4×2.6, rot 35° |
| Flank lumber shed | (7.3,19), ≈6.7×5.4, rotated ≈30°, dark tiled roof, open front (gameplay shot: gabled timber shed) | (6.5,19.5), 7×5, h3.4 gable, rot −28°, open front facing centre, crates inside |
| Spawn-side small block | (26.4,12.6), 3.3×2.4 | (26,11), 3.2×2.4×2.6 container block |
| Boundary small stack | (14.5,−17.2) small diagonal | crates+barrel at (14.5,−17.2) exact since v2.6 |
| Crouch cover / crates / barrels | scattered white specks along lanes & warehouse corners | concrete barriers h1.1 at (20,2.5),(11,5.5) + twins; crate/barrel clusters at container/train/shed ends, clear of lanes |
| Lanes | centre + 2 flanks inside the cover line | z=0, z=±14 (rotational routes since v2.6); spawn→warehouse door ≈17.9 m (17.3 box), spawn→centre 33.5 m |

## Sources
- `pubg-warehouse-map-layout.jpg` + `pubg-warehouse-flyover.jpg`
  (already in reference/, GuruGamer guide images).
- `warehouse-gameplay-*.jpg` (6 shots) downloaded 2026-12-11 from the
  GuruGamer Warehouse guide
  https://GuruGamer.com/mobile-games/pubg-mobile-tdm-tips-and-tricks-a-quick-guide-for-the-warehouse-map-in-pubg-mobile-9279
  — reference only, no assets extracted.
- Text guides listed in `../MAP-RESEARCH.md` (symmetry, 4 entrances,
  2 indoor containers, train sniping, lumber houses, centre LMG).

## v3.0.0 spawn re-measure (Omer 11 Dec 14:56: spawn bohat bara/lamba)
Re-measured off the same top-down image with the warehouse as scale
anchor: warehouse roof 140 px = 17.3 m -> 8.09 px/m. Arena outline
y 78..708 px = 630 px = **77.9 m long** (was built 72 m — the map
WAS chhota), max width x 175..525 px = 43.3 m (built 46, kept).
Spawn strip: back edge y~78 (top) / y~708 (bottom), front wall line
y~122 / y~660 -> depth 44..48 px = **5.4..5.9 m**, width
x 250..460 px = **~25.6 m**. Front wall is ONE straight thin line
~22..23 m long (x 280..465 top), shorter than the strip width, with
small blocks on the spawn side (segment buttresses, bottom crop) and
a centre gap where the player marker stands; the other two exits are
the passages around the wall ends — **3 exits** total (Omer).
Distances from the wall line: spawn-exit container centre
(x 295..375, y 172..195 px) = **7.5 m** in front of the wall
(edge ~6.1 m); train centre ~16.5 m; L-wall bar ~13.5 m;
warehouse face ~24.9 m; centre 33.3 m. The old build had the hut
front wall 1.2 m from the spawn-exit container (joined) because the
9 m deep roofed compound ate the yard of a too-short arena.

Built v3.0.0: arena 78x46 m, boundary ends x=+-39 z=+-12.5;
spawn strip 5.5 m deep (wall |x|=33.5 to back |x|=39) x 25 m wide,
open air, no roof/compound/racks; simple front wall z -11..11,
h2.7, centre gap 3 m at z=0, side exits around the ends at
z=+-11.8 (~2.7 m clear to the boundary slope); spawns |x|=36.6,
z=-6,-2,2,6. Yard element centres/sizes unchanged (measured spots),
so wall->container edge gap is now 6.8 m, wall->train ~15 m,
wall->L-wall ~14 m, spawn->warehouse door 27.9 m, spawn->centre
36.6 m. Extra non-reference clutter removed (yard GLB props,
crouch covers/sandbags/tyres/cones on push lines, warehouse-wall
sandbags/barrels/pallets, shed-mouth cover/barrels, floodlights,
spool, gas cylinders, floating signs) — element count now matches
the reference set and the ground between elements is open.
Bot routes: lane 0/1/2 use the z=-11.5 / centre / z=+11.5 exits
(rotational twins), detouring around the spawn-side block by the
one side exit per end. Minimap boundary/strips/wall updated.
Uncertainty: wall length/gap widths ±0.5 m (thin line at this
resolution); exit interpretation (centre gap + around the ends)
matches Omer's 3 exits and the wall being shorter than the strip.
