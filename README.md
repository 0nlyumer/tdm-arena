# TDM Arena

Original 4v4 team-deathmatch mobile shooter built in **Godot 4.3**
(GL Compatibility renderer, so it runs on the widest range of Android
phones). Current release: **v3.2.0** (versionCode 28, APK ~77 MB).

One arena map — **Depot Yard**, an elongated hexagon rebuilt from
measured reference proportions (180° rotational layout, container-wall
spawn compounds, central 17.3×17.3 m warehouse with two indoor
containers and the centre LMG plinth between them, diagonal train,
L-wall, flank containers, gabled lumber shed) — TPP by default with an
FPP toggle, four selectable characters, smart bots, offline
LAN/hotspot rooms, lobby / profile / friends / armory / inventory /
emotes, full settings, and an in-app update check.

All art, code, names and sounds are original or CC0/CC-BY
(attributions in [`project/CREDITS.md`](project/CREDITS.md) and on the
in-game **CREDITS** screen). Map proportions and character outfits
were measured from reference images; models and textures are our own
or free-licensed. Not affiliated with PUBG / Krafton; no assets,
names or sounds from any other game.

![Characters](screenshots/v28-all4.png)
![Lobby](screenshots/v25b-after-lobby.png)
![Depot Yard, reference vs ours](screenshots/v26-map-sidebyside.png)

## Features

- **Match:** 4v4, first team to 40 kills (training mode: first to 10),
  3-2-1-GO countdown with spawn camera sweep, respawn 2.5 s + 5 s
  spawn protection (ends on leaving the compound or firing), health
  regen + meds, kill feed with weapon chips and headshot badges,
  kill-streak banners (FIRST BLOOD / DOUBLE / TRIPLE / RAMPAGE), team
  list, scoreboard, compass with gunfire markers, hexagon minimap
  (own team), floating damage numbers (toggle), MVP results screen
  with K/D/A/damage/accuracy, REMATCH, match history + real XP/levels
  saved to profile.
- **Characters (4):** CLASSIC (white tee/jeans), HOODIE (bearded,
  cargo), JACKET (female, cap + ponytail, quilted bomber), CHECK
  (check shirt/shorts/gloves/mask). Lobby select cards, choice
  persisted, bots mix all four, LAN-synced. MakeHuman CC0 heads with
  per-character morphs, eyeballs, brow geometry, blinking; 50 mocap
  animation clips; breathing/weight-shift/look-around life layer,
  cloth spring sway, two-hand gun grip with fore-grip IK, vault
  hand-plant + leg-tuck IK.
- **Movement/combat:** sprint (gun lowered), jump, crouch, prone
  crawl, peek L/R (optional peek-&-fire), vault ≤1.25 m / climb
  ≤1.45 m, ADS zoom with per-scope sensitivity and an aim sensitivity
  curve (fine aim 0.61×, flick 1.52×), sniper scope overlay + glint,
  aim assist, gyro aim (off / scope / always), per-class recoil
  patterns, stance spread (crouch ×0.75, prone ×0.55), researched
  damage math (head AR ×2.35 / bolt ×2.5, upper ×1.10, lower ×0.95,
  limbs ×0.60, Lv2 helmet/vest 40%), frag grenades (cook, arc
  preview, underhand roll, wall bounce, occlusion-scaled damage),
  walk-over pickups (LMG / ammo / frags), in-match scope
  equip/unequip from the backpack.
- **Weapons (7 + centre LMG):** AR-4 Viper, AK-7 Bear, SC-16 Falcon,
  UZ-9 Wasp (SMG), K-98 Marksman, AW-300 Longshot, DB-12 Twin
  (shotgun), LMG-249 Buzzsaw at map centre. Researched magazine/
  reload numbers, infinite TDM reserve. Attachments with real
  in-match effects: red dot / 2x / 4x / 8x scopes, suppressor,
  extended mag, foregrip, laser.
- **Bots:** rotational lane routes, line-of-sight perception,
  stance-aware aim, measured difficulty (reaction Easy 0.87 s /
  Normal 0.44 / Hard 0.32), burst fire, strafing, cover use, healing,
  sane grenades, roles, vault/climb routes (sniper prone on the
  container roof), personality tricks, radio barks, rare post-kill
  emotes. Bots fill both teams and are replaced by humans in LAN.
- **Lobby & profile:** PUBG-style layout — character centre with gun
  in hand, big START + mode card, profile/currency/settings top bar,
  friends strip, daily coin claim, EMOTE button; profile identity
  card with XP bar, stat tiles, collections, WIN/LOSS history;
  friends list (local); armory with 3D preview, stat bars and
  attachment deltas.
- **Inventory (10 tabs):** SHIRTS / PANTS / BOOTS / GLOVES / MASK /
  CAPS / HELMETS / BACKPACKS / FIREARMS / EMOTES, ~37 items, rarity
  AAM / KHAS / SHAHI / LEGEND, bought with coins; garment recolours
  plus bone-attached gear geometry, persisted and LAN-synced.
  Emotes WAVE / DANCE / SPIN / BOW (+ JEET JUMP item) in the lobby
  and via an in-match radial wheel; LAN emotes sync host-validated.
- **Settings (7 tabs):** Basic (name, language EN/Urdu, aim assist,
  peek-&-fire, left fire, ADS tap/hold, FPP/TPP, FOV, gyro + invert,
  hitmarker, damage numbers), Controls (layout presets
  classic/arena/claw + drag-customize HUD editor with size/opacity/
  placement, 3 saved slots, joystick deadzone, auto-vault, throw
  mode), Sensitivity (TPP/red-dot/2x/4x/8x/gyro, sprint sens),
  Graphics (Smooth / Balanced / HD / HDR / Ultra HD tiers, FPS cap
  30/60/90/120, AA, render scale, style Classic/Colorful/Realistic/
  Movie, shadows, brightness; FPS watchdog auto-drops a tier instead
  of hanging), Audio (master/SFX/music/UI + mutes), Crosshair
  (colour/style/size/opacity/thickness), Pick-Up (auto-pickup
  behaviour). Everything persists to `user://depot_yard_save.json`.
- **Touch:** per-button multi-touch tracking — joystick + fire + aim
  simultaneously; buttons release wherever the finger lifts; empty
  taps never fire (harness-verified 48/48 against the real Android
  touch sequence).
- **First launch:** a short HOW TO PLAY tutorial overlay (skip or
  GOT IT; shown once, reopenable from the lobby), plus a CREDITS
  screen with all CC-BY attributions.
- **Sound:** 87 original synthesised clips — per-gun fire/reload,
  footsteps by surface, grenade pin/throw/explosion, hit/kill
  feedback, announcements, UI, lobby music, ambience + indoor reverb
  zones. No sampled audio.
- **Updater:** on launch the app fetches `version.json` from this
  repo; if a newer `versionCode` exists it offers Update/Later,
  downloads the APK and opens the installer.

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
| Emote | Smiley button → radial wheel |
| Weapons | 7 weapon slots; choose at the spawn rack |
| Backpack / pause | BAG button / pause button |

HUD layout is fully drag-customizable (size, opacity, placement):
Settings → Controls → CUSTOMIZE HUD.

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
4. Remaining slots are filled with bots. Damage/score are
   host-authoritative; look, attachments, meds and emotes sync;
   reconnect restores K/D + meds; host rematch supported.

If a network blocks UDP, a WebSocket (TCP) fallback transport is
implemented (`Net.use_ws`).

### Online room (code)
The online room-code UI is in place (lobby → **ONLINE ROOM (CODE)**);
it activates once the relay service key is configured — see
[`ONLINE-PLAN.md`](ONLINE-PLAN.md). Until then, LAN/hotspot is the
multiplayer route. Guest profile works fully offline; Google sign-in
setup steps are in [`GOOGLE-SIGNIN-SETUP.md`](GOOGLE-SIGNIN-SETUP.md).

## Build instructions

Requirements: Godot **4.3-stable** (standard, not .NET). For Android
export: Godot 4.3 export templates, Android SDK, JDK 17.

```bash
# Run on PC
tools/godot --path project

# Headless checks
tools/godot --headless --path project --import          # import check
tools/godot --headless --path project -- --sim --target=3   # bot sim match
tools/godot --headless --path project -- --host-test --ws   # LAN host test
tools/godot --headless --path project -- --join-test=127.0.0.1 --ws

# Android APK (arm64-v8a, package com.tdmarena.game)
tools/godot --headless --path project --export-debug "Android" builds/TDM-Arena.apk
# then zipalign + apksigner (JAVA_HOME pointing at the JDK);
# updates must keep the same signing key.
```

Repo layout: `project/` — Godot project (open with Godot 4.3);
`version.json` — update manifest read by the app on launch;
`PROGRESS.md` — build status and verification logs;
`MORNING-REPORT.md` — plain-language status report (Roman Urdu);
`screenshots/` — captures by version (`v28-*.png` latest);
`reference/` — map measurement notes; `tools/` — local
Godot/Blender/keystore (not in git); `builds/` — APKs.

## Credits / licenses (summary)

- **Engine:** Godot 4.3 — MIT.
- **CC0:** MakeHuman Community hm08 head mesh + morph targets + skin
  texture (v3.2.0 character heads); Poly Haven + ambientCG PBR
  textures/props; Quaternius guns and characters; Kenney props.
- **CC-BY (attribution required, also on the in-game CREDITS
  screen):** BAMEN "FREE [Military Soldier] RIGGED" (body/rig the
  four characters are reshaped from, CC-BY 4.0); Ian Mason /
  Sebastian Starke / Taku Komura 100STYLE mocap clips (CC-BY 4.0);
  DanlyVostok "Military tactical suit" (CC-BY 4.0); bumstrum
  (DJMaesen) FPS arms, Firewarden M4A1, Rotuma MP5, erhanmatur AWM,
  tris09/ccransh Remington 870 (CC-BY 4.0); Harry_L shotgun (CC-BY);
  AdamKokrito SCAR-L (CC-BY 3.0).
- **Original/procedural:** all code, map, UI, character outfits/faces/
  hair, camo/skin/map textures, weapon attachments, 87 sounds, app
  icon and splash (generators in `project/tools_src/`).

Full detail: [`project/CREDITS.md`](project/CREDITS.md),
`project/assets/models_v03/MANIFEST.md`, `project/assets/pbr/MANIFEST.md`.

## Version history

- **v0.1.0** — First playable build: Depot Yard arena, 4v4 vs bots, 7
  weapons + centre LMG, TPP/FPP, ADS/scope, full HUD, lobby/profile/
  friends/armory, 6-tab settings, offline LAN rooms with
  auto-discovery, in-app updater, signed Android APK.
- **v0.2.0** — Graphics pass (sky/sun/clouds, fog, glow/ACES,
  procedural textures, detailed props, FX); aim assist, gyro, recoil,
  feedback HUD, 28 sounds; HUD drag-customize editor; inventory shop
  with rarities; guest + Google OAuth account flow.
- **v0.3.0** — Visual overhaul: realistic rigged soldier (50 mocap
  clips), camo uniforms, realistic gun models, 12 CC0 PBR texture
  sets + props, stronger lighting/grade; tiers up to Ultra HD.
- **v0.4.0** — Map rebuilt to researched warehouse layout; PUBG-style
  round HUD buttons; lobby redesign; working compass + gunfire
  markers; heavier character, beard/eyes/backpack, two-hand grip;
  45 sounds; grenade arc preview/bounce.
- **v0.5.0** — Character life (breathing, blinking, cloth sway);
  animation fixes; PUBG-TDM damage math; solid collision (33/33);
  sounds 45 → 73.
- **v0.6.0** — Blender character edit; draw calls cut ~77%; warehouse
  interior; countdown, grenade cooking, bot difficulty, results
  screen, LAN ping/reconnect, online room-code UI.
- **v0.7.0** — Guns re-oriented + original attachments; skin paint;
  settings grow to 7 tabs (Pick-Up), EN/Urdu labels; scope glint and
  impact-surface hooks; APK trimmed.
- **v0.8.0** — Attachments live in-match; walk-over pickups; profile
  career accumulation; character variants (lobby = match look); full
  QA audit (UI 32/32, edge 33/33, LAN full-match sync).
- **v0.9.0** — Draw-call cuts (overview 2222 → 833); LAN completeness
  (meds/look/attachment sync, reconnect, host-leave); app icon +
  splash; CREDITS screen; first-launch tutorial.
- **v1.0.0–v1.3.0** — LOD system (lane draws 764 → 500), map tris
  halved, loading prewarm + chunked map build (match start ~431 ms),
  foliage trees, indoor reverb zones, PUBG movement tuning.
- **v1.4.0–v1.6.0** — Vault/climb with hand-plant and leg-tuck IK,
  underhand grenade, bot container-roof sniper routes, fore-grip IK
  fix, prop colour correction.
- **v1.7.0–v1.9.0** — Death/stance/sprint/reload animation depth,
  scoreboard, hit-feedback fixes, true-colour albedo fix, per-button
  multi-touch, input buffering, measured bot difficulty, audio
  distance curve, sky/cloud fix; sounds → 87.
- **v2.0.0–v2.2.0** — APK 118.5 → 73.3 MB (texture caps, OGG loops,
  export exclusions), kill-streak banners, results/countdown polish,
  character + HUD draw cuts, LAN reconnect-spam fix + host rematch,
  AK/body decimate, profile/armory/friends rebuild, real XP.
- **v2.3.0** — Phone-test fixes: tap-anywhere-fire and stuck scope
  (emulated-mouse polling + touch release tracking), mid-match hang
  (physics step cap, pooled FX, FPS watchdog, tier-gated map detail).
- **v2.4.0** — Map rebuilt from measured references (hexagon,
  rotational, container spawn walls; side-by-side proof) and the
  four approved characters replace the soldier, lobby select cards.
- **v2.5.0** — PUBG lobby layout, inventory 10 categories, lobby
  emotes, TPP camera tuning, researched damage/magazine/reload,
  in-match scope equip, peek/prone feel.
- **v2.6.0** — In-match emote wheel, map elements on exact measured
  spots with rotational bot routes (57/57), painted faces + styled
  hair per character.
- **v2.7.0** — LAN emote sync, emote button in HUD editor, exact
  minimap, warehouse measured 17.3×17.3 m, head-mesh research
  (MakeHuman CC0 chosen).
- **v3.2.0** — MakeHuman CC0 heads on all four characters
  (per-character morphs, eyeballs, brow geometry), full QA sweep
  green, measured weapon feel (recoil/bloom/ADS ordering/stance
  spread) and aim sensitivity curve.
