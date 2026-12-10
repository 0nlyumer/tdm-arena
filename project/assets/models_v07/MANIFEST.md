# models_v07 MANIFEST (v0.7.0 Blender round 2: guns + skin + props)

All geometry/textures in this folder are ORIGINAL, generated in code
(tools/character_v06/blender_guns_v07.py, gen_worn_metal.py,
gen_skin_paint.py). No third-party assets, no attribution required.
Base gun/prop/soldier models keep their v0.3 licenses (see
../models_v03/MANIFEST.md and ../../CREDITS.md).

## Standalone attachments (metre scale, mount origin, muzzle +X, up +Y)
| file | mount origin |
|---|---|
| attach_red_dot.glb | rail top centre |
| attach_scope_2x.glb / attach_scope_4x.glb / attach_scope_8x.glb | rail top centre |
| attach_suppressor.glb | barrel axis at muzzle, extends +X |
| attach_ext_mag.glb | magwell top centre, extends -Y |
| attach_foregrip.glb | handguard underside, extends -Y |
| attach_laser.glb | body centre, emitter +X |
| worn_metal_dark.jpg / worn_polymer.jpg / worn_magsteel.jpg | worn-metal/polymer textures (also embedded in the GLBs) |

The same attachments are fitted into each gun GLB in models_v03 as
separate named meshes (attach_red_dot, attach_scope_2x, ...), so the
armory preview and in-hand gun show them with no extra code; hide the
attach_* node to detach. Per-weapon fitted list: Weapons.attachments(id)
in scripts/weapons.gd. Longshot's 8x scope is part of its body mesh
(fitted_in_body), the standalone attach_scope_8x is for the future system.

## Gun normalization (models_v03/gun_*.glb, v0.7.0)
- Axis normalized to length +X (stock -X, muzzle +X), up +Y — the
  convention player.gd / lobby armory / character_preview already assumed
  (previously 7 of 8 guns were Z-length and rendered sideways/vertical).
- Floating SpareMagazine removed from every gun (skewed all AABBs).
- view_scale/grip_frac/fore_frac in weapons.gd re-measured from the
  fitted models; real lengths 0.80–1.32 m including suppressor.
- FOLLOW-UP (map_builder.gd, not touched this round): spawn-hut gun rack
  add_model target_size Vector3(0.22, 0.44, 1.35) assumed Z-length guns;
  change to Vector3(1.35, 0.44, 0.22) with rot_y ±PI/2 to lay the
  normalized guns along the rack wall.

## Skin paint (models_v03/skin_paint.png + soldier_realistic.glb UVs)
Original 1024 atlas painted in code: face (stubble gradient, lips,
nostril/under-nose shadow, eye-socket/brow shadow, cheek warmth, neck
shadow), nose (nostrils), ears (inner-ear rings), chest/neck flesh,
hands (tactical glove: knuckle pads, finger seams, palm grip, stitching).
UV loops for Soldier_Glass/Soldier_Flesh/Soldier_Skin + nose/ear parts
remapped into the atlas in Blender (blender_skin_v07.py); rig and all
50 clips untouched. Applied via character_look.gd materials.
Note: hands are gloves in this model, so "hands detail" is glove detail;
lips/stubble are partly under the baked beard/moustache geometry.

## Props rounded corners
GLB props placed by map/lobby bevelled in Blender (angle-limited,
2 segments, bbox verified unchanged): prop_wooden_crate (12 mm),
prop_military_crate (10 mm), prop_concrete_barrier (18 mm).
The large map crates, shipping containers and jersey barriers are
procedural BoxMesh in map_builder.gd, not GLB — rounding those needs a
map_builder change (bevelled box mesh / shader), documented here only.

## Backups
Pre-v0.7 gun/prop/soldier GLBs: tools/character_v06/backup_v06/.
