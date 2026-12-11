# Weapon Skins / Gear / Categories / Attachments (2026-12-11 round)

## Skins — 9 finishes x 16 weapons = 144 (per-gun equip, persist)
Factory Finish (free), Registaan Camo (free), Jungle Camo 900, Baingani
Sitaaray 1800, Laal Carbon 2200, Kaala Sunehra 2600, Barf Neela 3500,
Shahi Sona 5000, Azdaha Aag 6000. Procedural textures (own design):
camo blotches, carbon weave, ice Voronoi, flame tongues, nebula stars,
gold lattice/chevrons + wear pass (scratches, chips, grime, engraving
height -> normal map, roughness map, clearcoat, emission on legend).
Armory grid select + FIREARMS inventory, in-hand + ADS applied before
merge, per-gun persist, legacy global skin migration.

Weapons: Viper/Bear/Falcon (AR), Wasp/Hornet (SMG), Marksman/Ridge/
Longshot (Sniper), Kite (DMR), Twin/Pump (Shotgun), Pistol, Crossbow,
Pan/Machete (Melee), Buzzsaw (LMG centre spawn). New models Blender
(build_guns_v40.py), own names, real-type proportions. New SFX:
pistol/DMR/ridge/crossbow/melee/pan + grenade smoke/stun/molotov.

## Helmets / Backpacks Lv1-3 (own design)
Helmet Lv1 steel pot, Lv2 ballistic+NVG mount+rails, Lv3 brow/cheek/jaw
plates; skins desert/jungle/black/crimson/black-gold/glacier/dragon/gold.
Bag Lv1 small canvas, Lv2 molle+side pouches+bedroll, Lv3 big assault+
mag pouches; skins desert/jungle/crimson/black-gold/glacier/dragon.
Bots wear level gear with rotating finishes.

## Grenades
Frag/smoke/stun/molotov models + skins (gold/dragon frag, glacier smoke,
violet stun, dragon molotov). Smoke cloud 14s, stun blind state+shake,
molotov fire zone 7s DoT. GRENADES inventory tab.

## Attachments (start simple — nothing fitted by default)
Scopes iron/red dot/holo/2x/3x/4x/6x/8x (zoom FOV per bucket), grips
vertical/angled/thumb/half/light, mags extended/quickdraw/ext-quickdraw,
muzzle compensator/brake/flash hider/suppressor/choke, stocks tactical/
cheek pad/bullet loops, laser. Real numbers: recoil, ADS time, reload,
capacity, range, suppressor -9dB + no dot, hip spread.

## Forma trial
Tried (npx forma-3d, deprecated -> sculta-3d): slotted handguard + rail +
suppressor boolean build eval 1.15s, watertight, clean geometry.
GLB export had NO UVs, single node/material — no named attach parts or
material roles, so skins/attachments/LOD pipeline cannot use it yet.
Verdict: fast for blockout, Blender stays production route. No Forma
geometry shipped. Shot: screenshots/forma-try-rail.png

## Gaps
Character-preview gun = legacy tint only (armory/in-hand full pattern).
Bots + remote players factory skin (no LAN skin/grenade sync). Smoke
does not block bot LOS; stun white-out overlay pending; crossbow hitscan
(no bolt travel); crowbar/sickle not built; attachment meshes reuse
existing nodes (no distinct mesh per type); LOD copies of new guns are
same-geometry; pan_hit sound not wired to hit path.
