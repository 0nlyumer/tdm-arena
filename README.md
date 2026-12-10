# TDM Arena

Original 4v4 team-deathmatch mobile shooter built in **Godot 4.3**
(GL Compatibility renderer, so it runs on the widest range of Android phones).
One arena map — **Depot Yard** (72×46 m, 3 lanes, spawn huts with loadout
racks, central warehouse, container stacks, train carriages, flank sheds,
centre LMG power weapon) — TPP by default with an FPP toggle, smart bots,
offline LAN/hotspot rooms, lobby / profile / friends / armory / inventory,
full settings, and an in-app update check.

All art, code, names and sounds are original or CC0/CC-BY (attributions in
[`project/CREDITS.md`](project/CREDITS.md) and on the in-game **CREDITS**
screen). Not affiliated with PUBG / Krafton; no assets, names, sounds or map
geometry from any other game.

![Lobby](screenshots/v09-lobby-ultra.png)
![Match HUD](screenshots/v09-hud-match-ultra.png)
![Depot Yard from above](screenshots/v09-map-overview-ultra.png)

## Features

- **Match:** 4v4, first team to 40 kills (training mode: first to 10),
  3-2-1-GO countdown, respawn 2.5 s + 5 s spawn protection (ends on leaving
  the hut or firing), health regen, kill feed, team list, compass with
  gunfire markers, minimap (own team), MVP results screen with
  K/D/A/damage/accuracy, match history saved to profile.
- **Movement/combat:** sprint, jump, crouch, prone, peek L/R (optional
  peek-&-fire), ADS zoom with per-scope sensitivity, sniper scope overlay +
  glint, aim assist, gyro aim (off / scope / always), recoil patterns,
  spread by stance, headshot ×2.4, Lv2 helmet/vest armour, frag grenades
  (cook, arc preview, wall bounce), walk-over pickups (LMG / ammo / frags).
- **Weapons (7 + centre LMG):** AR-4 Viper, AK-7 Bear, SC-16 Falcon,
  UZ-9 Wasp (SMG), K-98 Marksman, AW-300 Longshot, DB-12 Twin (shotgun),
  LMG-249 Buzzsaw at map centre. Attachments with real in-match effects:
  red dot / 2x / 4x / 8x scopes, suppressor, extended mag, foregrip, laser.
- **Bots:** lane routes through hut exits and warehouse doors, line-of-sight
  perception, burst fire, strafing, cover use, grenades, roles, stuck
  recovery; Easy / Normal / Hard difficulty. Bots fill both teams and are
  replaced by humans in LAN rooms.
- **Lobby & profile:** rotating 3D character with equipped outfit / helmet /
  backpack / gun skin, daily coin claim, career stats (K/D, win %, accuracy,
  headshot %, collections), match history, friends list (local), armory with
  3D weapon preview + stat bars + attachment slots, inventory shop
  (outfits, helmets, backpacks, gun skins, emotes; rarity AAM / KHAS /
  SHAHI / LEGEND) bought with coins.
- **Settings (7 tabs):** Basic (name, language EN/Urdu, aim assist,
  peek-&-fire, left fire, ADS tap/hold, FPP/TPP, FOV, gyro), Controls
  (layout presets classic/arena/claw + drag-customize HUD editor, 17
  elements, 3 saved slots, button opacity/size), Sensitivity
  (TPP/red-dot/2x/4x/8x/gyro), Graphics (Smooth / Balanced / HD / HDR /
  Ultra HD tiers, FPS cap 30/60/90/120, AA, render scale, style
  Classic/Colorful/Realistic/Movie, shadows, brightness), Audio
  (master/SFX/music/UI + mutes), Crosshair (colour/style/size/opacity/
  thickness), Pick-Up (auto-pickup behaviour). Everything persists to
  `user://depot_yard_save.json`.
- **First launch:** a short HOW TO PLAY tutorial overlay (skip or GOT IT;
  shown once, reopenable from the lobby), plus a CREDITS screen with all
  CC-BY attributions.
- **Sound:** 73 original synthesised clips — per-gun fire/reload, footsteps
  by surface, grenade pin/throw/explosion, hit/kill feedback, UI, lobby
  music, match stingers. No sampled audio.
- **Updater:** on launch the app fetches `version.json` from this repo; if a
  newer `versionCode` exists it offers Update/Later, downloads the APK and
  opens the installer.

## Controls

### Touch (phone)

| Action | Control |
| --- | --- |
| Move | Left joystick (push fully forward = sprint, sprint lock available) |
| Look / aim | Drag right side of screen (gyro optional) |
| Fire | Big bullet button right (optional left fire button) |
| ADS / scope | Scope button — tap-toggle or hold (Settings → Basic) |
| Peek | Peek L/R buttons |
| Jump / crouch / prone | Pose stack, right side |
| Reload / grenade | Buttons near fire (hold grenade to cook / show arc) |
| Weapons | 7 weapon slots; choose at the spawn rack |
| Backpack / pause | BAG button / pause button |

HUD layout is fully drag-customizable: Settings → Controls → CUSTOMIZE HUD.

### Keyboard + mouse (PC)

WASD move · mouse look (click to capture, Esc releases) · Shift sprint ·
Space jump · C/Ctrl crouch · Z prone · Q/E peek · R reload · G grenade
(hold = arc preview) · F interact/pickup · 1–7 weapon slots · Tab scoreboard.

## How to play

### Offline vs bots
Lobby → pick mode on the mode card (**TDM 4v4** first-to-40, or
**TRAINING** first-to-10) → **START**. Bots fill both teams.

### Offline LAN / hotspot room (friends nearby)
1. Everyone joins the same Wi-Fi or one phone's hotspot.
2. Host: lobby → **OFFLINE ROOM (LAN)** → create room.
3. Others: **OFFLINE ROOM (LAN)** — rooms on the network appear
   automatically (UDP discovery, with ping); tap to join, or join by IP.
4. Remaining slots are filled with bots. Damage/score are host-authoritative.

If a network blocks UDP, a WebSocket (TCP) fallback transport is implemented
(`Net.use_ws`).

### Online room (code)
The online room-code UI is in place (lobby → **ONLINE ROOM (CODE)**); it
activates once the relay service key is configured — see
[`ONLINE-PLAN.md`](ONLINE-PLAN.md). Until then, LAN/hotspot is the
multiplayer route. Guest profile works fully offline; Google sign-in setup
steps are in [`GOOGLE-SIGNIN-SETUP.md`](GOOGLE-SIGNIN-SETUP.md).

## Build instructions

Requirements: Godot **4.3-stable** (standard, not .NET). For Android export:
Godot 4.3 export templates, Android SDK, JDK 17.

```bash
# Run on PC
tools/godot --path project

# Headless checks
tools/godot --headless --path project --import          # import check
tools/godot --headless --path project -- --sim --target=5   # bot sim match
tools/godot --headless --path project -- --host-test --ws   # LAN host test
tools/godot --headless --path project -- --join-test=127.0.0.1 --ws

# Screenshots (needs a display or Xvfb)
xvfb-run -a tools/godot --path project \
  res://scenes/dev_v09_shots.tscn --resolution 1280x720

# Android APK (arm64-v8a, package com.tdmarena.game)
tools/godot --headless --path project --export-debug "Android" builds/TDM-Arena.apk
# then zipalign + apksigner (JAVA_HOME pointing at the JDK);
# updates must keep the same signing key.
```

Repo layout: `project/` — Godot project (open with Godot 4.3);
`version.json` — update manifest read by the app on launch;
`PROGRESS.md` — build status and verification logs;
`screenshots/` — captures (latest set: `v09-*.png`, Balanced + Ultra HD);
`tools/` — local Godot/Blender/keystore (not in git); `builds/` — APKs.

## Credits / licenses (summary)

- **Engine:** Godot 4.3 — MIT.
- **CC-BY (attribution required, also on the in-game CREDITS screen):**
  BAMEN "FREE [Military Soldier] RIGGED" (soldier body/rig, CC-BY 4.0);
  Ian Mason / Sebastian Starke / Taku Komura 100STYLE mocap clips (CC-BY 4.0);
  DanlyVostok "Military tactical suit" (CC-BY 4.0);
  bumstrum (DJMaesen) FPS arms, Firewarden M4A1, Rotuma MP5, erhanmatur AWM,
  tris09/ccransh Remington 870 (CC-BY 4.0);
  Harry_L shotgun (CC-BY); AdamKokrito SCAR-L (CC-BY 3.0).
- **CC0:** Poly Haven + ambientCG PBR textures/props, Quaternius guns and
  characters, Kenney props, 3DAssets.dev props.
- **Original/procedural:** all code, map, UI, camo/skin/map textures, weapon
  attachments, character variants, 73 sounds, app icon and splash
  (generators in `project/tools_src/`).

Full detail: [`project/CREDITS.md`](project/CREDITS.md),
`project/assets/models_v03/MANIFEST.md`, `project/assets/pbr/MANIFEST.md`.

## Version history

- **v0.1.0** — First playable build: Depot Yard arena, 4v4 vs bots, 7 weapons
  + centre LMG, TPP/FPP, ADS/scope, full HUD, lobby/profile/friends/armory,
  6-tab settings, offline LAN rooms with auto-discovery, in-app updater,
  signed Android APK.
- **v0.2.0** — Graphics pass (procedural sky/sun/clouds, fog, glow/ACES, 34
  procedural textures, detailed props, muzzle/tracer/impact FX); aim assist,
  gyro, per-gun recoil, damage-direction/low-HP feedback, 28 sounds; HUD
  drag-customize editor; inventory shop with rarities; guest + Google OAuth
  account flow; loading/searching screens.
- **v0.3.0** — Visual overhaul: realistic rigged soldier (50 mocap clips) with
  procedural camo uniforms, realistic gun models, 12 CC0 PBR texture sets +
  PBR props, stronger lighting/grade, ambient dust, bullet-hole decals;
  graphics tiers up to Ultra HD (MSAA 8x), Balanced + Realistic default.
- **v0.4.0** — Map rebuilt to researched TDM-warehouse layout (72×46 m, 4
  warehouse entrances, indoor containers, LMG plinth); PUBG-style round HUD
  buttons with original icons; lobby redesign; working compass + gunfire
  markers; heavier character build with beard/eyes/backpack and two-hand gun
  grip; 45 sounds; grenade arc preview/bounce; spawn-protection fixes.
- **v0.5.0** — Character life: breathing, weight shift, look-around, blinking,
  cloth spring sway, hair/beard detail; animation fixes (jump, sprint, hit
  reactions, foot-slide matching, lean); PUBG-TDM damage math (zone
  multipliers, armour, falloff); solid collision pass (33/33 tests); sounds
  45 → 73 with lobby music and UI set.
- **v0.6.0** — Blender character edit (heavier build baked, face sculpt,
  baked beard/hair, helmet refit); draw calls cut ~77% (material cache +
  static merge); warehouse interior detail, ground wear, container/train
  detail, shell casings; match countdown, grenade cooking, bot difficulty,
  results screen (MVP/K/D/A/damage/accuracy), LAN ping/reconnect, online
  room-code UI.
- **v0.7.0** — Guns re-oriented + original Blender attachments (scopes,
  suppressor, ext mag, foregrip, laser); skin paint atlas; settings grow to
  7 tabs (Pick-Up), EN/Urdu labels, crosshair opacity/thickness, joystick
  deadzone, camera height; armory attachment preview; scope glint and
  impact-surface hooks live; APK trimmed.
- **v0.8.0** — Attachments live in-match (ext mag, suppressor stealth, scope
  zoom, grip recoil, laser hip-fire); walk-over pickups with settings;
  profile career accumulation (assists/damage/accuracy); character variants
  (helmet/beard/outfit/backpack, lobby = match look); full QA audit
  (UI 32/32, edge 33/33, LAN full-match sync, 12 bugs fixed).
- **v0.9.0** — Final polish: original app icon (all densities + adaptive
  icon) and boot splash; in-game CREDITS screen with CC-BY attributions;
  first-launch HOW TO PLAY tutorial overlay; fresh Balanced + Ultra HD
  comparison screenshot set (`screenshots/v09-*.png`); this README.
