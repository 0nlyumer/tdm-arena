# v4.7 child B — remaining polish fixes (12 Dec 2026)

Fresh 1920x1080 screenshots (harness `project/scripts/dev_v47_shots.gd`
+ `scenes/dev_v47_shots.tscn`, save restored): `screenshots/v47-lobby.png`,
`v47-armory.png`, `v47-hud-match.png`, `v47-hud-bag.png`,
`v47-map-{inside,yard,containers}.png`.
Parallel character child files (free_chars, char GLBs/textures) untouched.
No commit/version.

## Fixes
1. **Teammate nameplate too big** (`player.gd`): was font 56 x pixel
   0.0038, two lines ("Raptor / HP 100", ~55px tall at spawn, wider
   than the soldier). Now PUBG-small single line "Raptor  100",
   font 42 x 0.0024 (~0.10 m glyph), outline 8, y 2.12 -> 2.04.
   Proof: v47-hud-match.png.
2. **Lobby shirt torn look** (`character_look.gd`): root cause was
   material, not geometry — shirt-colour recolour painted BOTH the
   outer garment and the inner tee panel one flat colour (texture
   dropped), erasing the layering; black zip/detail strips then read
   as tears in a flat red slab. Now inner tee (Char_TeeWhite/Black,
   Char8/9Shirt2) keeps its sheet colour as under-layer, outer
   garment keeps a light cloth-weave texture tinted by shirt colour,
   and garment cloth materials are double-sided (open shell interior
   no longer culled black). Proof: v47-lobby.png — red open jacket
   over white tee, layering reads. Remaining honest gap: small red
   geometry shards at the left shoulder/sleeve rim are GLB detail
   mesh (parallel character area), not material.
3. **Container DY repeat** (`map_builder.gd`): fleet hash used LOCAL
   pos (ZERO for rotated containers -> every yard box DY 2100) and
   abs() (indoor rotational pair both DY 2122). Now signed WORLD pos
   + size hash; all 16 map containers unique (harness prints fleet
   list, `logs/v47-shots.log`: 16 unique DY #### + DY FREIGHT train).
   Varied markings added: ISO type code (22G1/42G1/45R1/22U1) +
   MAX #### KG at the far end, both sides.
   Proof: v47-map-containers.png (DY 2653, DY 2784 + 22G1/MAX).
4. **Armory scope row scroll-cut** (`lobby.gd`): gun preview
   132 -> 104, attachment slot label 64 -> 56, attachment buttons
   side padding 16 -> 9 so all 7 scope options fit ONE line (8x
   Scope no longer wraps below the scroll viewport).
   Proof: v47-armory.png (scope row complete, Grip row visible).
5. **Bag panel** (`hud.gd`): v4.6 panel resize alone still left
   CLOSE cut at 1920 (20-line list overflowed 640px panel) and the
   8-option scope row overflowed the panel width in an HBox. Scope
   row is now HFlowContainer with compact buttons, list
   line_spacing -4. Proof: v47-hud-bag.png — full list, SCOPE row
   and CLOSE all inside the panel at 1920x1080.

## Verify
- QA UI: 34/34 PASS (`logs/v47-qa-ui.log`)
- Touch: 64/64 PASS (`logs/v47-touch.log`)
- Sim seed 47 target 3: FINAL 3-1, stuck_events=0 hold=0 still=0
  (`logs/v47-sim.log`)
- Pre-existing errors in shot log: array_len/surfaces (character
  mesh area) + vit_hair_shell loader (parallel child mid-work);
  not from these fixes.

Files changed (mine): `project/scripts/player.gd`,
`character_look.gd` (garment hunks only; hair hunks are parallel
child), `map_builder.gd`, `lobby.gd`, `hud.gd`, new harness
dev_v47_shots.gd/.tscn, screenshots v47-*, logs v47-*.
