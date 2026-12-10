# TDM Game — Plan (Omer, 10 Dec 2026 raat)

## Omer ka concept
- PUBG jaisi game, sirf 1 TDM map area.
- OFFLINE mode: qareebi device (same game) ke saath wireless connect — PUBG room jaisa match, dost ko friend add karna.
- ONLINE mode: added friends + random players ke saath TDM.
- Style/controls/settings/graphics/lobby/interface PUBG jaisi feel — lekin map/character/assets mein itni tabdeeli ke PUBG rights ka masla na bane.

## Recent saved reels analysis (10 Dec 2026 raat check)
Game ke liye useable:
1. **awesome-gamedev-agent-skills** (Scale by Sarthak reel, 30 Nov) — GitHub repo, 79 game-dev skills AI agents ke liye, 12 engines (Godot/Unity/Unreal...), fps-shooter + godot-multiplayer skills included. Apache-2.0, ~14k stars. Install: `npx skills add gamedev-skills/awesome-gamedev-agent-skills`. Reel: instagram.com/reel/DgYX3W1yJmc
2. **Meta SAM 3D** (Priyanshu Pandey reel, 9 Dec) — photo se 3D model (ai.meta.com/sam3d), GLB export. Blender ka alternate asset-banane ke liye. SAM License: commercial use allowed, restrictions (military/weapons use mana). Reel: instagram.com/reel/DguQ0E1Ty9d
Baqi recent reels (Antigravity video skill, SVG tool, Claude documentary, free-token, Alippo, travel, scarf) game ke kaam ki nahi.

## Web resources (verified 10 Dec 2026)
- **Shooter Asset Library** (GitHub Touhid-HZ): 3,309 free CC0 .glb models — weapons 132, characters 65, buildings 901, props 440 (Kenney + Quaternius). Commercial use, no attribution.
- **Godot 4** multiplayer: ENet host/join built-in, LAN + online dono; MultiplayerSpawner/Synchronizer; headless test possible.
- Godot Asset Library: True First Person Multiplayer template, EasyMultiplayer LAN plugin (UDP broadcast discovery), Kenney/Quaternius CC0 packs.

## Rights (IP) boundary — lazmi
- PUBG ka exact map, character model, lobby/interface copy karna = copyright/trademark masla, game store se utar sakti hai.
- Safe raasta: TDM layout se *inspired* apna original map (warehouse/containers style, apni geometry), apne character models (CC0/SAM 3D se banaye), apni lobby/UI lekin PUBG jaisi *feel* (buttons ki jagah, controls layout — ye functional hai, theek hai). Naam/logo PUBG se bilkul alag.

## Architecture tajweez
- Engine: **Godot 4** (free, halka, Android export, main yahan headless test kar sakta hun). Unity bhi mumkin lekin yahan build mushkil.
- Offline nearby: aik phone hotspot banaye / same Wi-Fi, doosra UDP broadcast se room dhoonde, ENet LAN match — internet bilkul nahi chahiye. Friend add = local list (naam + device id save).
- Online: pehle phase mein dost ke saath internet par direct connect (room code + relay server chahiye hoga — chhota VPS ya free relay). Random matchmaking baad ka phase (server cost + players chahiye).
- Map: 1 TDM arena — do spawn sides, beech warehouse + containers + crates, CC0 models se.
- Controls: PUBG-style touch layout (left joystick, right fire/aim/jump/crouch/prone buttons, sensitivity settings) — apni UI art ke saath.

## Phases
1. Prototype: Godot project, TDM map (CC0 assets), FPS/TPP controller, shooting, health, respawn, score — PC par test.
2. Offline LAN: host/join, room discovery, friend add (local).
3. Android APK: touch controls, lobby screen, settings.
4. Online: relay/room code, phir random matchmaking.
