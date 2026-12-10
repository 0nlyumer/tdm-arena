# TDM Warehouse layout research (v0.4.0 map rebuild, 11 Dec 2026)

Goal (Omer): gameplay distances/heights/sizes match the PUBG Mobile TDM
Warehouse map players are habituated to; shapes/textures/colours original.
No ripped assets or geometry files — original construction from the
published descriptions below plus standard real-world object sizes.

## Sources
1. GuruGamer, "PUBG Mobile TDM Tips And Tricks: A Quick Guide For The
   Warehouse Map" (2020-03-11) —
   https://GuruGamer.com/mobile-games/pubg-mobile-tdm-tips-and-tricks-a-quick-guide-for-the-warehouse-map-in-pubg-mobile-9279
   Mostly symmetrical; teams spawn/respawn inside a building at each end
   with weapons/ammo around the spawn and brief invincibility; outside are
   storage containers and train carriages, crates/barrels to cover behind
   or climb on; M249 LMG in the middle; wooden houses on left and right
   sides are a main enemy approach; train tops are sniping spots; rifles
   on one side of the hut, SMGs on the other, attachments on the table.
   (Article's top-down map image could not be fetched as text — layout
   proportions below are therefore estimates, see "Honest gaps".)
2. GuruGamer, "Guide For PUBG Mobile's Team Deathmatch Mode" —
   http://gurugamer.com/mobile-games/guide-for-pubg-mobiles-team-deathmatch-mode-4843
   Smallest map; spawn building each side; invincibility ends on leaving
   the hut; train carriages + containers outside; M249 centre; lumber
   houses left/right; train near spawn used for sniping; four rifles one
   side of hut, SMGs other side, central table with attachments.
3. GuruGamer, "Top 5 Tips And Hidden Places To Win 1Vs1 BGMI Warehouse"
   (2024-01-24) — https://gurugamer.com/mobile-games/win-1vs1-bgmi-warehouse-18308
   Key interior facts: TWO containers inside the warehouse are the power
   positions; do not attack between the two middle containers; from the
   indoor containers you can spot enemies through the FOUR entrances of
   the warehouse; side door of the warehouse; wooden boxes outside;
   a slope in front of your base is a firing position when pushing.
4. Namu Wiki, PUBG Mobile / Team Deathmatch (storage = Warehouse) —
   https://en.namu.wiki/w/%EB%B0%B0%ED%8B%80%EA%B7%B8%EB%9D%BC%EC%9A%B4%EB%93%9C%20%EB%AA%A8%EB%B0%94%EC%9D%BC/%ED%8C%80%20%EB%8D%B0%EC%8A%A4%EB%A7%A4%EC%B9%98
   Small/cramped, vertically symmetrical, containers and boxes scattered,
   level-3 armour on top of both (outside) containers, supply weapon
   (M249/AWM) drops in the central warehouse, covers placed for grenades,
   flanking past the enemy spawn is a known route.
5. Digit, "Quick look at upcoming Team Death Match mode" —
   https://www.digit.in/news/gaming/pubg-mobile-quick-look-at-the-upcoming-team-death-match-mode-48402.html/amp/
   Building in the middle, cover = concrete blocks + shipping containers,
   M249 in the middle, 4v4 first to 40.
6. Smartprix hands-on — https://www.smartprix.com/bytes/pubg-mobile-team-death-match-mode-hands-on-and-initial-experience/?amp
   Storage house in the middle surrounded by wooden logs, containers,
   crates and walls.
7. Standard 20 ft shipping container dimensions 6.058 × 2.438 × 2.591 m
   (search result summary of ISO container infographic; also 3DAssets.dev
   6 m container 6.05 × 2.44 × 2.59 m —
   https://3dassets.dev/assets/fps-survival-forest-outpost-shipping-container-9486906f).
   Used for every container: 6.06 long × 2.44 wide × 2.60 high.

## What the sources do NOT give
No source publishes metre dimensions for the arena, warehouse, huts or
cover spacing, and the top-down image in source 1 was not readable via
text fetch. Overall size is therefore estimated from: (a) "smallest /
cramped" map, fights mostly 5–20 m, 2x scope sufficient (sources 1, and
critfeed arena guide summary); (b) known object sizes (container
6.06×2.44×2.60, door ~2.1–2.4 m wide in game, crouch cover ~1.1 m);
(c) the described topology (spawn building → containers/train → central
warehouse with 4 entrances + 2 indoor containers → mirrored other half,
wooden houses on both flanks). Distances below are the implemented
estimates, chosen so spawn-to-centre, cover-to-cover and lane spacing
match that topology at PUBG scale. They are NOT verified against the
real map's internal coordinates.

## Implemented dimension table (v0.4.0, metres, x = spawn-to-spawn)
| Element | Size (x × z × h) | Centre / position | Notes |
|---|---|---|---|
| Arena (walled) | 72 × 46, wall h 3.2 | centre 0,0 | was 84×52 — too spread |
| Spawn hut (×2) | 9 × 13, h 3.2 | x=±31, z=0 | inner wall x=±26.5 |
| Hut exits | front 2.2 centre + 1.8 at z=±4.5; side doors 1.8 | — | racks on outer wall, table centre |
| Spawn points | — | x=±33.5, z=-4.5..4.5 | 4 per team |
| Central warehouse | 16 × 14, h 4.6 | 0,0 | was 20×18 |
| Warehouse entrances | 4 only, each 2.4 wide | x=±8 z=0; z=±7 x=0 | was 6 doors |
| Indoor containers (×2) | 6.06 × 2.44 × 2.60 | x=0, z=±3.2 | gap between = 3.96 m |
| LMG / power weapon | plinth 3.2×3.2 h 0.35 | 0,0 between containers | was 4.4×4.4 h 1.2 block |
| Container-end step crates | 1.3 cube | x=±4.0, z=±3.2 | climb onto indoor containers |
| Outdoor container stacks (×4) | 6.06 × 2.44, 2 high = 5.20 | x=±14.5, z=±10 | crate steps at x=±10.8 |
| Train carriages (×2) | 12 × 2.6, body h 2.9 on 0.35 bed | (20,-14.5), (-20,14.5) | diagonal/rotational, near-spawn sniping |
| Flank wooden sheds (×2) | 9 × 4.5, h 2.8, open front | x=0, z=±17 | lumber houses left/right |
| Crouch cover (concrete/sandbag) | h 1.1, len 2.6–4.0 | ring x=±11..±18, z=±5..±7.5 | peek/crouch height |
| Crates | 1.1–1.5 cubes, stacks to ~2.8 | cover chain spawn→centre | climbable steps |
| Barrels | Ø0.9 h 1.1 | pairs by warehouse/containers | |
| Lanes | centre z=0, flanks z=±14 | — | bot routes updated to match |
| Spawn exit → warehouse door | 18.5 m | x 26.5 → 8 | cover at ~6 m intervals |
| Spawn → centre (LMG) | 33.5 m | — | sprint ≈ 5 s at 6.6 m/s |

Symmetry: mirrored on both axes (fair spawns); carriages placed
rotationally (180°) as on the real map's train spots.

## Honest gaps
- No published metre measurements exist in the sources found; arena/
  warehouse/hut sizes and exact cover coordinates are estimates from
  topology + object scale, not verified internal map data.
- The "slope in front of base" (source 3) is not modelled as a ramp
  (bot pathing risk); a low platform was skipped deliberately.
- Exact real-map container count/positions outside, train count, and
  whether flank houses sit exactly at mid-map could not be verified
  from text sources.
- Interior shelving is dressing; sources mention crates/barrels inside,
  not shelf units.
