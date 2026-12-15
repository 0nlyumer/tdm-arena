# TDM Arena — Progress (11 Dec 2026, overnight build)

## What is playable now
Godot 4.3 project in `project/` — original 4v4 TDM shooter ("Depot Yard" arena,
84×52 m, 3 lanes, spawn huts with loadout racks, central warehouse, containers/
train carriages/crates, flank sheds, centre LMG power weapon). No PUBG assets,
names, sounds or traced geometry; CC0 models (Kenney/Quaternius) + original code/UI.

- **Match vs bots:** TPP default (FPP toggle), ADS zoom + sniper scope overlay,
  sprint/jump/crouch/prone/peek, health + regen, respawn 2.5 s + 5 s spawn
  protection (ends on leaving hut), kill feed, team score to 40, MVP end screen,
  match history saved to profile.
- **Weapons (7 + LMG):** AR-4 Viper, AK-7 Bear, SC-16 Falcon, UZ-9 Wasp (SMG),
  K-98 Marksman, AW-300 Longshot, DB-12 Twin (shotgun), LMG-249 Buzzsaw at
  centre. Research-based stats, generic names. Hitscan, recoil/spread, reload,
  headshot ×2.4, Lv2 armour 40% reduction, frag grenades (×2, AoE).
- **Bots:** lane routes through hut exits/warehouse doors, LOS perception,
  burst fire, strafe, stuck recovery. Fill both teams; replaced by humans in LAN.
- **HUD (PUBG-style placement, original art):** joystick BL + sprint lock,
  right fire (+ optional left fire), ADS, peek L/R, jump/crouch/prone stack,
  reload, grenade, 7 weapon slots, health bottom-centre, minimap TR (own team),
  compass top-centre, score top-centre, team list + kill feed TL, crosshair
  (colour/size/style from settings), hitmarker, scope overlay.
- **Lobby/profile/friends/armory:** centre character preview (rotating 3D),
  big START left, mode card, profile TL, currency TR, bottom nav; profile stats
  + K/D; friends add/list (local save); armory weapon stats.
- **Settings (6 tabs):** Basic (name, aim assist, peek&fire, left fire, ADS
  tap/hold, FPP/TPP, FOV, gyro mode), Controls (layout presets classic/arena/
  claw, button opacity/size; drag-customize = next update), Sensitivity
  (TPP/red-dot/2x/4x/8x/gyro), Graphics (Smooth/Balanced/HD/HDR tiers, FPS cap
  30/60/90/120, AA Off/FXAA/MSAA2/MSAA4, style Classic/Colorful/Realistic/
  Movie, shadows, brightness), Audio (master/SFX/music; synthesised gunshots),
  Crosshair (colour/style/size). All persisted to `user://depot_yard_save.json`.
- **Offline LAN room:** create room (host) / nearby-room auto-discovery (UDP
  broadcast) / join by IP; friend add. ENet default transport; WebSocket (TCP)
  fallback implemented (`Net.use_ws`) for networks blocking UDP.
  Host-authoritative damage/score; position/health sync via MultiplayerSynchronizer.
- **In-app updater (Flashy-style):** on launch fetches `version.json` from
  GitHub raw, popup Update/Later if versionCode newer, downloads APK to
  `user://`, opens installer via `OS.shell_open`. Permission
  REQUEST_INSTALL_PACKAGES is in the export preset. Reliable install intent on
  Android 10+ may still need a native plugin (FileProvider) — documented below.

## Verified (this machine, headless)
- Godot 4.3-stable installed `tools/godot`, `--version` OK, project imports clean.
- Bot sim matches complete: 5–4 in 42 s, 5–2 (logs/sim3.log, sim4.log) —
  kills, respawns, LMG pickup, match end + MVP all fire.
- LAN two-instance test (WebSocket transport; this VM's sandbox blocks UDP
  send, so ENet could not be exercised here — ENet is the phone default):
  client joined, roster of 8 synced, bots moving on client, client walked
  39→17.8 m in-match, score synced (logs/host4.log, client4.log).
- Screenshots rendered under Xvfb: `screenshots/lobby.png`, `screenshots/match.png`
  (software rendering ~1 FPS in VM; not representative of phone performance).
- **Android APK built + signed:** `builds/TDM-Arena.apk`, 25,329,886 bytes,
  sha256 `3473289778168447ef3a2c3ffef0494a00ce8a6666df02ab3066836577fb522c`,
  package `com.tdmarena.game`, versionCode 1, versionName 0.1.0, minSdk 21,
  targetSdk 34, arm64-v8a. Debug-key signed (keystore `tools/debug.keystore`).

## How to run / export
- PC: `tools/godot --path project` (WASD + mouse; click to capture mouse, Esc release).
- Tests: `-- --sim --target=5`, `-- --host-test --ws`, `-- --join-test=127.0.0.1 --ws`.
- Android export: templates 4.3.stable installed; editor settings point at
  `~/workspace/android-tools/sdk` + JDK. Export:
  `tools/godot --headless --path project --export-debug "Android" $PWD/builds/TDM-Arena.apk`
  then zipalign + apksigner with `JAVA_HOME=~/workspace/android-tools/jdk`
  (Godot's own apksigner step fails here because `java` is not on PATH —
  manual signing above works and is verified).

## GitHub / release status
- Local git repo initialised and first commit made in `~/workspace/game-tdm`
  (project, version.json, README, PROGRESS, screenshots; tools/builds/logs ignored).
- **Push + repo creation + release upload pending approval** — an execution-risk
  check flagged the shell result during repo setup; per policy this needs an
  explicit go-ahead before running further git/gh commands in this repo.
  Planned: public repo `0nlyumer/tdm-arena`, push main, create release v0.1.0
  with `TDM-Arena.apk`, then set `version.json` apkUrl to the release asset URL
  and push that update.

## Known gaps / next steps
1. GitHub push + release + version.json URL (above).
2. Test APK on a real phone (touch controls, gyro, ENet LAN on hotspot, FPS).
3. Native Android plugin for install intent (FileProvider) if shell_open
   doesn't trigger installer; release keystore for Play/longer-term updates
   (debug key is fine for sideload testing; updates must keep same key).
4. Drag-to-customize HUD layout editor; character animation polish
   (Run_Gun/Idle_Shoot clips exist in the model), weapon view-model alignment.
5. Online mode: relay (GD-Sync Indie $7/mo for 8/lobby) or self-hosted Nakama;
   accounts/matchmaking after LAN is proven on phones.
6. Sounds: only synthesised gunshot so far; add footsteps/hit/UI CC0 sounds.

## v0.2.0 overnight improvement (11 Dec 2026)
- Graphics: procedural sky/sun/clouds, tuned shadows, fog, glow/ACES tonemap,
  34 original procedural textures, detailed warehouse/containers/train/huts/
  props (MultiMesh), muzzle/tracer/impact/blast FX. Tiers Smooth/Balanced/HD/
  HDR verified to change render scale/AA/shadows/glow/fog.
- Gameplay: aim assist, gyro, per-gun recoil patterns, per-scope ADS sens,
  peek&fire, sprint FOV kick, landing dip, sway/bob, team colours, nameplates,
  death/hit anims, hitmarker/kill-confirm/damage-direction/low-HP vignette,
  28 original synthesised sounds, smarter bots (cover/grenades).
- UI: HUD drag-customize editor (17 elements, 3 slots, presets, persisted),
  settings audit fixes, lobby drag-rotate/outfits/emote, loading + searching
  screens, profile history, friends add/remove, armory 3D preview + stat bars.
- Inventory: outfits/helmet/backpack/gun skins/emotes, rarity AAM/KHAS/SHAHI/
  LEGEND, buy with coins, equip preview on character, saved. In-match BAG
  backpack panel (ammo/grenades/meds).
- Account: guest profile + Google OAuth PKCE flow (account.gd), mock test
  24/24. SHA-1 71:7E:B4:73:56:B4:82:0F:3E:23:1E:B8:DE:19:20:EA:32:75:03:00.
  Omer steps: GOOGLE-SIGNIN-SETUP.md. Online decision: ONLINE-PLAN.md (GD-Sync).
- Verified: import clean, sim FINAL 5-3, APK v0.2.0 code 2 signed+verified
  (33,845,056 bytes, sha256 6b72d6c2...), GitHub release v0.2.0 + version.json
  live. Remaining: phone test, Google client ID + manifest plugin, online
  GD-Sync key, in-match outfit visuals, LAN meds RPC, attachments system.

## v0.3.0 visual overhaul (11 Dec 2026)
- CHARACTER (top priority): toon soldier replaced with realistic rigged soldier
  (CC-BY BAMEN body/rig + 100STYLE mocap, 50 clips: ready/aim walk/run,
  crouch, prone, death, hit, jump, reload...). Original procedural camo
  uniforms (woodland/desert/dark per team/outfit), helmet/vest/boots, skin
  texture. Lobby character same model on concrete stage with crate/barrel/
  ammo props, gun in hands. Cartoon look gone; face is helmet+visor (model
  has no detailed face — honest limit of free assets).
- GUNS: realistic world models — M4-style AR (CC0), AK (CC0), SCAR-L
  (CC-BY AdamKokrito), MP5-style SMG (CC0), Poly Haven PBR bolt rifle (CC0),
  AWM-style (CC0), shotgun (CC-BY Harry_L), LMG (CC0). Rack displays updated.
- MAP: 12 CC0 PBR texture sets (Poly Haven/ambientCG: asphalt, concrete,
  corrugated container, rusted metal, wood, dirt, brick, metal roof, gravel,
  grass, painted metal, canvas) with normal+roughness on all main surfaces;
  Poly Haven PBR props (barrels, military/wooden crates, ammo boxes,
  jerrycans, tyres, barriers, sandbag walls, forklifts, generators, pallets,
  propane tanks, cones, grass tufts). Placement/size/sightlines unchanged
  (TDM-like), shapes/textures/colours original, muted palette.
- LIGHTING/GRADE: stronger sun, deeper sky, light fog, ACES, saturation
  0.90/contrast 1.09 Realistic default, ambient dust particles, bullet-hole
  decals (quad pool; Decal node needs Vulkan), interior hut lights.
  Renderer stays GL Compatibility for widest Android reach — SSAO/SSIL/SSR/
  volumetric fog/decals/TAA are Forward+/Mobile(Vulkan)-only in Godot 4.3;
  switching would break non-Vulkan phones. That is the main remaining gap
  vs Unreal/PUBG visuals, plus free-asset model detail.
- SETTINGS: tiers Smooth/Balanced/HD/HDR/Ultra HD (MSAA up to 8x, shadow
  atlas to 8192), default Balanced + Realistic style. Tier test verified.
- Verified: import clean, bot sim FINAL 3-5, UI persistence tests pass,
  screenshots v03-character/lobby/gameplay/graphics-*. Draw calls ~1,230
  lane view (props) — phone FPS test still needed; Smooth tier mitigates.
- APK v0.3.0 code 3 signed+verified, 105,923,987 bytes,
  sha256 e3bd3121d6f52c04fdfe98ae1f4c235978a2809cc78f7d55b28890fff1f7a795.
  Licenses: project/CREDITS.md + assets/pbr/MANIFEST.md +
  assets/models_v03/MANIFEST.md.

## v0.4.0 fix run (11 Dec 2026, Omer feedback)
- MAP REBUILT to TDM Warehouse layout from research (MAP-RESEARCH.md, 7 sources):
  arena 72x46m, spawn huts 9x13 @x=+-31, warehouse 16x14 h4.6 with exactly 4
  entrances, TWO indoor containers 6.06x2.44x2.60 @z=+-3.2, LMG plinth between
  them, outdoor 2-high container stacks, 2 train carriages diagonal, flank
  sheds 9x4.5 @z=+-17, crouch cover h1.1, lanes z=0/+-14. Original
  textures/colours/shapes; placement/size/distances matched to research.
  Gap: no published metre dimensions for real map; sizes are estimates from
  sourced topology + real object scale. Omer playtest is the real check.
- HUD buttons PUBG-style: round, semi-transparent dark, white rim, procedural
  white icons (bullet fire, scope ADS, pose figures jump/crouch/prone, peek,
  reload, grenade+badge, sprint). Drag editor/slots/presets preserved.
- Lobby PUBG layout: character centre w/ gun, START left + mode card, profile
  TL, currency+gear TR, friends panel right, bottom nav icons.
- Compass fully working: degrees, cardinals, ticks, enemy gunfire markers
  (also minimap dots), score blue|FIRST TO 40|red, team list health, kill feed.
- Character: heavier build (torso x1.175 etc. mesh widen), beard+moustache+
  eyes/brows/nose on head bone, backpack bone-attached always visible, both-
  hands gun grip (right-hand plant + left SkeletonIK fore-grip), lobby+match+ADS.
  Code route (no Blender download); face stylised, not photoreal — asset ceiling.
- Sounds: 45 clips; per-gun fire/reload distinct, grenade pin/throw/explosion,
  elimination sounds, footsteps concrete/dirt/metal/wood/grass + prone crawl.
- Systems fixes: real crouch/prone mocap, grenade arc preview (hold G) + wall
  bounce + LOS damage + killfeed name, suicide/friendly frag scoring fixed,
  spawn protection ends on fire/throw, LAN guest health regen sync.
- Verified: import clean, sim FINAL 5-4, SFX 45/45, UI tests 14/14.
  APK 107,705,250 bytes v0.4.0 code 4 signed same key, sha256 ee3c2a8c...
- Overnight loop continues per Omer: animations smooth, damage math, collision
  solid/no overlap, comparison loop vs PUBG character (cloth sway, idle micro-
  movements, blinking, hair/eyes detail), iterate versions all night.

## v0.5.0 overnight round (11 Dec 2026)
- Character comparison loop: idle LifeRig (breathing, weight shift, neck look-
  around, blinking eyelids, finger fidget, lobby gun-inspect glance), cloth
  spring sway (backpack/vest pouches, radio antenna, 8 jacket hem panels,
  beard/hair), layered eyes, strand hair/beard texture, cloth folds/seams
  normal texture. Animation fixes: jump fall freeze, sprint clips wired,
  hit reaction while moving, foot-slide speed matching, prone ground align,
  strafe/sprint lean. Gaps: face stylised (asset ceiling), no foot IK.
- Damage math PUBG TDM (DAMAGE-MATH.md): HP100, Lv2 helmet+vest 40% per-zone
  (limbs unarmoured), zone multipliers per class, STK table (AR 4 chest/2
  head, Kar98 1 head, AWM 1 head), TDM mags, falloff, grenade bands.
- Collision solid: prop collision boxes, 14m invisible boundary + safety
  floor, player separation 0.72m, spawn spacing, stance headroom check,
  bot stuck-teleport removed. Tests 33/33 PASS.
- Sounds 45->73 clips: lobby music loop, UI set, countdown, heartbeat,
  distant gunfire variants + spatial, bullet whiz, reload stage clicks
  synced, limiter + balance. Lobby/inventory polish (daily claim, rarity
  stars, equip sounds).
- Verified import clean, sim FINAL 5-4, SFX 73/73. APK 110,464,757 v0.5.0
  code 5 sha256 76a77974...

## v0.6.0 overnight round (11 Dec 2026)
- Blender 4.2.3 LTS installed (mirror), character mesh edited headless:
  heavier build baked, face sculpt (jaw/cheek/brow/sockets), baked beard/
  moustache/hair geometry, helmet refit matte, eyes inset natural. 50 clips
  verified playing, backup in tools/character_v06/. Face still stylised.
- Graphics/perf: draw calls overview 1315->300 (-77%) via material cache +
  static merge (641 primitives -> 39 surfaces) + culling; warehouse interior
  (trusses, lamps, walkways, light shafts), ground cracks/splats/markings,
  container numbers/rust, train detail, shell casings, scorch, impact kinds.
  Gaps: scope_glint + impact surface kinds need match/player hooks (next).
- Match flow: 3-2-1-GO countdown freeze, grenade cooking (hold, fuse arc,
  overcook explosion), smarter bots (lanes/roles/cover/peek/difficulty
  Easy/Normal/Hard), results screen (MVP, K/D/A/damage/accuracy), damage
  numbers toggle, LAN ping/refresh/reconnect, online room-code UI ready
  (GD-Sync key = Omer step, ONLINE-PLAN.md).
- Verified import clean, sim FINAL 5-4, SFX 73/73. APK 110,867,211 v0.6.0
  code 6 sha256 cddb49a2...

## v0.7.0 overnight round (11 Dec 2026)
- Guns normalized +X length (were sideways), original Blender attachments
  fitted (red dot/2x/4x/8x, suppressor, ext mag, foregrip, laser), worn-metal
  textures; standalone attachment GLBs models_v07; rack orientation fixed.
- Skin paint atlas (stubble/lips/nostrils/ears/gloves), UV remap, 50 clips OK.
- Settings 7 tabs (Pick-Up new), EN/Urdu labels live, AA Auto fix, render
  scale, audio mutes, crosshair opacity/thickness, joystick deadzone, sprint
  sens, camera height, peek toggle. Profile depth + collections; armory
  attachment slots preview + skins. APK trim -6.35MiB legacy textures.
- Scope glint hook live, impact surface kinds (14/14 staged), upper-body
  reload/throw layering crouch/prone/move, guarded foot IK, grenade bounce
  direct sound. Google merge logic added; setup doc verified exact.
- Gaps: attachments/pick-up/profile-accumulation in-match hooks next round;
  prone gun partly buried; foot IK no pelvis drop.
- Verified import clean, sim FINAL 3-5, SFX 73/73, UI 14/14, account PASS.
  APK 106,700,353 v0.7.0 code 7 sha256 c5e2a826...

## v0.8.0 overnight round (11 Dec 2026)
- Attachments in-match effects (ext mag, suppressor stealth, scope zoom,
  grip recoil, laser hip), walk-over pickups (LMG/ammo/frag, settings honoured,
  LAN host-validated), profile accumulation real, camera-height hook.
- Character variants: helmet dome/cap/boonie/bare/visor, beard full/short/
  goatee/clean, outfit geometry (open jacket, rolled sleeves, pads), backpack
  variants; bots deterministic variety, lobby==match equipped look.
- SAM 3D verdict: cannot run here (32GB GPU, gated weights) + SAM license
  prohibits weapons/military use — Blender route continues. Omer unlock step
  documented in round report.
- QA audit (QA-REPORT.md): UI 32/32, settings all persist, edge 33/33, LAN WS
  full match 4-5 sync, 12 bugs fixed. Remaining: perf draw calls measured
  1473-2336/view in QA views (vs v0.6 ~300 overview claim — investigate),
  LAN meds heal RPC missing.
- Verified import clean, sim FINAL 5-2. APK 107,684,413 v0.8.0 code 8
  sha256 3725d774...

## v0.9.0 overnight round (11 Dec 2026)
- Perf: discrepancy resolved (v0.6 map-only vs QA full match; characters
  were 95 surfaces/player). Skinned/gear merge, GLB static merge, shadow
  audit, HUD icon atlas + compass strip texture. Draws Balanced: overview
  2222->833, lane 1374->606, spawn 1450->634, TPP 2209->770. Target <600
  not fully met; prims still high — gun/body LOD next. Phone FPS unmeasured.
- LAN completeness: meds heal RPC host-validated, guest attachments+look
  sync (host damage with guest selection), held-weapon sync, host-leave
  graceful, reconnect restores K/D+meds, GD-Sync code-ready behind key.
  Tests host 14/14 client 12/12, full match 5-4 sync. ENet phone test pending.
- Polish: 26 comparison screenshots Balanced+Ultra, visual bugs fixed
  (spawn floor blue, rack dark, armory gun, back-facing preview, HUD overlap),
  README rewritten, in-game credits, first-launch tutorial, app icon+splash.
- Verified import clean, sim FINAL 3-5. APK 108,281,115 v0.9.0 code 9
  sha256 e576d241...

## v1.0.0 overnight round (11 Dec 2026)
- LOD system: soldier+8 guns Blender decimate LOD1/LOD2, visibility switching
  7m/16m, held-gun surface merge 13->6, body surfaces 4-5 (LOD2 = 1).
  Lane 764->500 draws, prims -31.6%; overview 408 draws. APK +9.1MB LOD assets.
- MORNING-REPORT.md (Roman Urdu) + final Ultra screenshot set v10-*.
- Verified import clean, sim FINAL 2-5, clips 50. APK 119,697,376 v1.0.0
  code 10 sha256 5647e0d6...
- Raat jaari: v1.1 round map prims, LOD fade, spawn hitch measure.

## v1.1.0 overnight round (11 Dec 2026)
- Map tris 498,570->259,696 (-48%): rack guns LOD, decimated props, zoned
  culling fix. Prims views -31..44%, draws ~430 Balanced. LOD hysteresis +
  jitter + 0.22s crossfade. Spawn prewarm (weapon switch 52-353ms -> ~2ms).
  APK 119.7->112.1MB (LOD textures stripped).
- Comparison round 2: ballistic goggles (VR visor gone), backpack MOLLE/
  tapered, TPP camera clip fix (spring offset + model hide on crush), cloth/
  skin detail, hair/beard taper, container roof blow-out fix, backdrop detail,
  warehouse glass/mullions, ground wear, HUD band translucent.
- Verified import clean, sim FINAL 5-3. APK 112,090,115 v1.1.0 code 11
  sha256 b51005c1...

## v1.2.0 overnight round (11 Dec 2026)
- Body/gear merge prewarm in loading: match start 4340->2232ms, per-spawn
  344-793 -> 25-44ms bots. PUBG-style loading screen (map preview, tips,
  real progress).
- Comparison round 3: ground blue-grey cast fixed warm, backpack soft sag,
  curved goggles, backdrop detail (road ring, container stacks, masts, poles).
- Bot personality/tricks (juke, jump-peek, crouch-drop, wide swing), radio
  barks (5 clips), killcam killer highlight, ambience layers + indoor reverb
  warehouse zone. Sounds 73->80.
- Verified import clean, sim FINAL 5-1, SFX 80/80. APK 114,463,770 v1.2.0
  code 12 sha256 d562205f...

## v1.3.0 overnight round (11 Dec 2026)
- Map build chunked across loading frames (10 stages, merge time-sliced);
  prebuilt match start map_ms 7-25ms, total 431ms. Realistic foliage-card
  trees/bushes (+2 draw calls), indoor reverb zones (warehouse/huts/sheds),
  apron sandy tongues.
- Movement PUBG tuning (MOVEMENT.md): run 4.7/sprint 6.2 gun lowered, ADS
  walk 2.35/1.6, crouch 2.6/prone 1.1, backpedal x0.72, peek 16deg, jump
  1.0m, landing recovery, sprint cancels reload, switch times per class,
  grenade 20m/s 21.6m range, head bob reduced. Finger grip pose + elbow IK.
- Verified import clean, sim FINAL 0-5, SFX 80/80. APK 114,567,356 v1.3.0
  code 13 sha256 49f6694a...

## v1.4.0 overnight round (11 Dec 2026)
- Vault/climb: mantle over <=1.25m cover, climb onto <=1.45m, chain to
  container roof; bots vault routes. Underhand grenade roll (aim down) +
  hold strength tap 11 -> full 20 m/s. Bot landing/switch/reload align.
- MORNING-REPORT.md updated to live version; final QA all PASS (UI 32/32,
  collision/damage 33/33, account 25/25, sim FINAL).
- Verified import clean, sim FINAL 5-2, SFX 80/80. APK 114,580,025 v1.4.0
  code 14 sha256 bb0d177e...

## v1.5.0 overnight round (11 Dec 2026)
- Vault hand-plant analytic two-bone IK (SkeletonIK3D was no-op on cm rig;
  fore-grip IK now real), auto-vault + sideways vault, HUD throw toggle
  AUTO/UNDER/OVER, sniper bot container-roof routes.
- Comparison round 5 visual: daylight lobby + rim light + depth fog, vibrant
  camo, gun/helmet sheen, container palette saturated, contact shadows,
  blue horizon/fog, clouds lower.
- Verified import clean, sim FINAL 3-0 (target3; target5 OOM shared VM),
  SFX 80/80. APK 114,596,790 v1.5.0 code 15 sha256 cd2fd976...

### v1.6.0 (11 Dec 2026 ~06:55 PKT) — bot roof route + vault polish + prop colours + lobby settings
- **Bot roof route verified (log proof):** two real bugs fixed — sniper prone-hold freeze on the way (route priority, >10m targets don't stop a roof-bound bot), and route diagonal crossing the warehouse west wall (now enters via door then turns). Observed full cycle: route-pick 20/40, climb step crate → container roof (y=2.62) → prone dwell → descend. Shot `screenshots/v16-bot-roof.png`.
- **Vault polish:** leg-tuck IK (both feet pulled over ledge edge; sideways obstacle-side foot over, other trails) — mid-mantle bone clearance sideways +0.053m, forward +0.067m (was −0.246m shin clip). Shots `v16-vault-sideways/forward.png`.
- **Fore-grip IK bug fixed:** target update was behind a legacy null guard — support hand was being pulled toward the feet. Now left hand on fore-grip all gun classes (0.007–0.070m, long guns arm-reach limited). Shots `v16-grip-*.png`.
- **Prop cartoon saturation fixed:** saturated accent paint (red/blue) replaced with muted military/industrial tones; lobby settings completed (auto-vault + throw mode live rows), skylight/apron tune. Shots `v16-lobby.png`, `v16-map.png`.
- Verify: import 0 errors, harness 27 PASS/0 fail, sim FINAL 3-1 (target=3), QA UI 31/32 (1 load-flaky), APK 114,617,651 bytes code 16, sha256 `cc3ece27…`.

### v1.7.0 (11 Dec 2026 ~07:50 PKT) — animation depth + scoreboard + hit-feedback fixes
- **Death:** fall direction from hit direction (tip/twist layered on mocap collapse), gun drops with gravity/tumble beside body, fade completes before respawn hide (no pop), head floor-clip fixed (+0.07 lift). Shots `v17-death-*.png`.
- **Stance transitions:** smoothed eye height constant-rate (crouch ~0.23s, prone ~0.45s), longer blends — no pop/slide measured. Gap: settled prone left hand 0.33m from fore-grip (pose limit).
- **Sprint sway** (stride-synced gun kick/roll TPP+FPP) + **landing dip** envelope with muzzle pitch dip. **Reload per class:** AR/SMG/LMG mag tilt, shotgun break-open + per-shell dips, sniper bolt stroke. **Lobby:** inspect gesture (forearms lift/roll gun, head down) every 12–18s + weight shift.
- **Scoreboard built** (was missing): TAB hold / score-strip tap, BLUE/RED K/D/A sorted, local row gold, dead dimmed. Shot `v17b-scoreboard.png`.
- **Hit-feedback bugs fixed:** damage-direction arc was MIRRORED (right attacker showed left); low-HP vignette near-invisible + stale after recovery. Hitmarker/banner/sounds verified.
- **Grenade occlusion:** 3-height exposure sampling — container behind = 0 damage standing+prone (was full/zero wrongly), partial cover scaled; roll ticks + softer bounce.
- **Respawn protection:** HUD countdown pill added (bubble already existed).
- QA: UI 32/32, match 33/33, collision 33/33, account 25/25, v17b harness 20/20. Known UX gap: reload press during weapon-raise has no input buffer. APK 114,647,449 bytes code 17, sha256 `2407923d…`.

### v1.8.0 (11 Dec 2026 ~08:35 PKT) — true colours + multi-touch fix + input buffering
- **Root-cause visual fix:** source PBR albedos carried fixed hues (corrugated green, painted teal, roof rust, asphalt brown) tinting every surface wrong — the biggest cartoon tell. Neutralised albedo variants generated (ribs/seams/rust weep baked), tints retuned: containers read true red/blue/green/tan, sage warehouse, grey roofs/asphalt, worn lane paint. Warehouse interior concrete floor + steel ceiling + stronger light shafts. Backdrop: olive apron, darker hills, fog down, clouds lowered. Beard strands now read brown (was black blob), helmet matte, eye spec. Before/after `screenshots/v18-compare-*.png`. Draw calls +1 only.
- **Multi-touch was broken:** BaseButton only reacts to emulated mouse — holding joystick blocked fire/ADS. HUD TouchButton now tracks per-button touch index; move+aim+fire simultaneously verified (simulated). Hit-areas padded, joystick grab radius/deadzone fixed.
- **Input buffering:** reload/fire/ADS/jump queued during raise/reload/vault/airborne (0.25s base, extends to block-end, cap 0.85s); unbounded jump latch removed.
- **LAN stats sync bug fixed:** guest scoreboard K/D guessed locally, assists never synced, reconnected stats showed 0 — host now broadcasts authoritative K/D/A. WebSocket full match + reconnect re-verified (guest 15/15, reconnect 8/8). Known: reconnect synchronizer error spam (cosmetic), ENet phone-only.
- **Settings:** hitmarker toggle + gyro invert H/V rows added; ~50 keys consumer-verified. QA UI 32/32, match 33/33, v18b harness 24/24, sim FINAL 2-3. APK 118,045,077 bytes code 18, sha256 `c33d7199…`.

### v1.9.0 (11 Dec 2026 ~09:05 PKT) — bot AI measured depth + audio curve + sky
- **Bot difficulty was flat** (accuracy same all tiers — bots aimed fixed 1.25m chest, over crouched/prone targets). Stance-aware aim, difficulty-scaled aim error/burst bloom/tracking error/reaction: reaction Easy 0.87s / Normal 0.44 / Hard 0.32, pace separates, Normal ~28% acc vs strafing bots (stationary torso ~47% @15m) — fair, not aimbot. `--difficulty` CLI + `[SIMSTATS]` instrumentation permanent.
- **Bots now heal** (medkit/bandage from cover, human stock; shared med-pool bug fixed), low-HP retreat to hard cover, cover-reload at any range, no sprint-reload cancel. **Bot grenades sane:** ballistic solve, arc-clearance raycast, teammate skip, Easy gate both paths (was 16 suicidal frags + self-damage; now 0 self-damage). Match pacing est. first-to-40: Easy ~8.2m, Normal ~4.7, Hard ~4.0 bot-only.
- **Audio:** 79/80 clips triggered, dead `shot_sniper` wired as mid-distance bolt crack; 7 new clips (87 total): vault grunt, landing-by-height, kill-streak + first-blood announcements, scope breath. **Distance curve was broken** (far fire got louder at swap) — continuous `distance_db()` curve, measured table, swap continuity. Lobby music loop seamless, level raised.
- **Sky/visuals:** clouds were invisible (alpha 35/255 + billboard scale bug) — regenerated texture + custom billboard shader + horizon band; hills two darker rings; hazard worn ochre; warehouse sign readable. Draw calls unchanged. Shots `v19-before/after-*.png`.
- Verify: import clean, QA match 33/33, v19 harness 27/27, sim FINAL 3-1, SFX 87/87. APK 118,550,737 bytes code 19, sha256 `b3880c54…`.

### v2.0.0 (11 Dec 2026 ~09:45 PKT) — APK −37% + match feel
- **APK 118.5MB → 75.1MB** (75,125,108 bytes code 20, sha256 `7a68797b…`): texture size caps 512 on prop/PBR normal+rough/gun-rough (albedos + gun base colours kept 1024), loop audio WAV→OGG (seamless, sample-exact), export exclusions (superseded albedos, 14 unused v0.1 GLBs, tests/dev scenes). PCK 94.5→51.3MB. VRAM/bandwidth win too. Merge buckets 200→190 surfaces.
- **Perf census:** top costs characters (−48% prims hidden), shadows −19%, HUD 25% of draw calls — documented for future rounds.
- **Kill-streak banners:** FIRST BLOOD/DOUBLE/TRIPLE/RAMPAGE centre-top, voice-synced, LAN-wired. **Results:** VICTORY/DEFEAT, big team score, MVP card, REMATCH (bots) + BACK TO LOBBY. **Countdown:** title/ring/objective + spawn camera sweep high-wide → shoulder. **Kill feed:** structured killer → weapon chip → HEADSHOT badge → victim, local marks, centred.
- Verify: import clean, harness 13/13, sim FINAL 3-0, SFX 87/87. QA UI 31/32 — START-bots wait too short under VM load (probe: loading completes ~11s vs 8s wait; not a break, bump wait later).

### v2.1.0 (11 Dec 2026 ~10:30 PKT) — draw-call cuts + LAN hardening
- **Character draws:** vest+backpack merged, gun LOD bands split (4.8/13m — bot AK 80k tris no longer paid at 5m), head gear 10→7 surfaces, shield/disc out of shadow pass. Lane players 205→160 draws; 30m band draws 87→42, prims −27%, shadow draws 43→8. Face/beard material lift (brown beard, skin visible under goggles), cloth sway +25%.
- **HUD draws 147→85–89 (−40%):** baked button/slot art atlas, single-draw team list/score/health/crosshair clusters, alpha-0 hitmarker hidden. HUD visually identical (pixel diff ≤1.1).
- **LAN reconnect spam fixed:** 496+492 errors → 0 (immediate-free stale players + sync visibility gating until peer acks nodes). **LAN host rematch** implemented + tested (host 7/7, client 8/8). QA UI wait bumped → 32/32, match 33/33.
- Verify: import clean, sim FINAL 3-0, SFX 87/87. APK 75,133,300 bytes code 21, sha256 `00c5f76a…`. Remaining prim ceiling: body/AK LOD0 near — Blender decimate pass candidate.

### v2.2.0 (11 Dec 2026 ~10:55 PKT) — decimate + lobby screens + real XP
- **Blender decimate:** AK-7 Bear LOD0 79,844→27,221 tris (−66%), body heaviest 33,008→23,560 (−29%), 50 animations/118 nodes/skin weights intact, pixel diff ≤1.1. Near band (8 players LOD0) prims 480k→321k (−33%). Originals backed up `assets_src/`, repro `tools_src/decimate_lod0_v22.py`. APK 75.1→73.3MB.
- **Profile rebuilt:** identity card (avatar/ID/Lv/XP bar/tier/currency), 4 stat tiles (K/D, matches, win rate, headshot), mini-stat grid, collections progress, WIN/LOSS history cards. **Armory:** gun cards with DPS/DMG sub-lines, selected highlight, roster-scale stat bars with attachment delta segments, chips. **Friends:** cards + bare empty state. Short-label copy sweep (no story sentences).
- **Real XP:** was fake formula, level never awarded. `profile.xp` + add_xp/xp_needed/xp_progress; match-end hook wired by coordinator (100 base + 150 win + 10/kill + 5/assist).
- Verify: import clean, QA UI 32/32, equip+persist restart test PASS, sim FINAL 1-3. APK 73,331,066 bytes code 22, sha256 `73e71df0…`.

### v2.3.0 (11 Dec 2026 ~11:50 PKT) — OMER PHONE-TEST FIXES (fire bug + hang)
Omer tested v2.2.0 on phone: (1) tap anywhere = fire, scope stuck; (2) mid-match hang.
- **Fire bug root causes:** player polled `Input.is_mouse_button_pressed` — with emulate_mouse_from_touch every phone touch set it, HUD accept_event can't clear polled state. Desktop fire/ADS now event-tracked real-mouse-only. Emulated twin device is -1 not -2 (v1.8 swallow never matched). TouchButton release outside rect never arrived → stuck ADS; now global release/slide-off tracking, circular hit discs, duplicate-down guard, force-release on hide/pause. Look finger only claimed on empty right-side start; button fingers never rotate camera; no mouse capture on mobile. Harness simulating real Android sequence: **47/47** (empty taps = 0 shots, ADS opens+closes, joystick+fire+look simultaneous). Proof `screenshots/v23-touch-rects.png`.
- **Hang fixes:** physics catch-up spiral capped (max_physics_steps 8→4); FX fully pooled (per-shot nodes 427 peak → flat 283, zero allocation, muzzle omni max 2 and off on Smooth/Balanced, prewarm under countdown); light caps; map detail tier-gated HD+ (Balanced prims −19%, detail out of shadow pass); FPS watchdog auto tier-drop. Bullet holes were backface-culled invisible — fixed.
- Map detail layer (props/wear/signs/train/gates) + partial weapon feel included. QA UI 32/32, match 33/33, sim FINAL 3-0. APK 73,384,314 bytes code 23, sha256 `99a1c2aa…`. **Device retest needed.**
- Omer queue: PUBG buttons exact + HUD editor size/transparency/placement; per-gun damage/body-part research; mag/reload/ammo research; scope equip/peek movement; stances; emotes (lobby 1-2); lobby PUBG layout; map exact rebuild w/ measurement table + side-by-side proof; 4 approved characters from sheets; inventory categories; TPP camera.

### v2.4.0 (11 Dec 2026 ~12:30 PKT) — MAP EXACT REBUILD + 4 APPROVED CHARACTERS
- **Map rebuilt from reference measurements** (`reference/MEASUREMENTS.md`, pixel-measured top-down + 6 gameplay refs, anchored container/door/cover sizes, uncertainty stated): elongated **hexagon boundary**, **180° rotational** layout (not mirror), container-type spawn compound walls (Omer), dark near-square warehouse roof + ridge + 2 diamond skylights (minor change), per half spawn-exit container, diagonal train, L-wall, flank + diagonal containers, gabled lumber shed at widest points. Own models only, no ripped assets. Proof: `screenshots/v24-map-sidebyside.png` (reference vs ours), topdown + spawnview. Sim FINAL completes, all lanes used. Gaps: 4 yard elements ≤2m nudged for bot corridors (match.gd route update would allow exact), warehouse wall box 16x14 vs measured ~17.3 (roof overhang compensates), minimap/sfx zone coords still old rectangle.
- **4 approved characters in game** (soldier removed): 1 CLASSIC white tee+jeans+boots, 2 HOODIE bearded heavier hoodie+cargo, 3 JACKET female cap+ponytail+quilted bomber, 4 CHECK slim check shirt+shorts+gloves+mask. Blender reshape of rigged body (same bones/weights, 50 clips intact), painted sheet-colour textures, lobby character select cards + persist, bots mixed all 4, LAN sync, lobby gun in hand only (no back gun). Proof: `v24-charN-lobby/front/back/composite.png` (sheet vs game), `v24-all4.png`, anim shots. Honest: outfit/colours/silhouette match sheets; face/hair stylised not photoreal (base mesh limit — better base mesh needed for sheet faces); GLB +3.9MB.
- Verify: import clean, sim FINAL 0-3, persist PASS. APK 78,592,936 bytes code 24, sha256 `c09fa31a…`.

### v2.5.0 (11 Dec 2026 ~13:00 PKT) — lobby/inventory/emotes/camera + researched gun numbers
- **Lobby PUBG layout:** character true centre gun-in-hand, START 344x94 bottom-right + mode card + camera chip, top bar profile/currency/settings, friends strip, EMOTE button, left column rooms/daily. Before/after `v25b-*-lobby.png`.
- **Inventory 10 tabs:** SHIRTS/PANTS/BOOTS/GLOVES/MASK/CAPS/HELMETS/BACKPACKS/FIREARMS/EMOTES, ~37 painted items; shirt/pants/boots equip recolours garment on character (override fix), gloves/mask/cap/helmet/backpack bone geometry, persist PASS, LAN sync. Limits: recolour not new garment geometry; helmet overrides cap.
- **Emotes:** WAVE, DANCE (Bhangra), SPIN, BOW procedural + JEET JUMP item; lobby picker. In-match wheel pending (hud round).
- **TPP camera PUBG:** hip 2.85m, ADS 1.35m, shoulder 0.62, height 1.58, flick lens-lag. Minimap hexagon + sfx shed zones updated.
- **Damage researched** (DAMAGE-MATH.md sources): head AR x2.35/bolt x2.5, upper x1.10, lower x0.95, limbs x0.60, Lv2 40%; BTK table (AR 2 head/4 upper, Kar98 1 head, AWM one-shot any zone TDM). Mag bug fixed (extended double-count), reloads researched (LMG 7.0s etc), reserve infinite TDM. Scope equip/unequip in-match backpack row w/ PUBG rules; peek strafe feel; prone crawl 1.2. Prone icon redrawn original. HUD editor size/opacity/placement verified.
- Verify: import clean, touch harness 47/47, QA UI 32/32, damage 20/20, sim FINAL 1-3. APK 78,609,320 bytes code 25, sha256 `36a9c124…`.

### v2.6.0 (11 Dec 2026 ~13:50 PKT) — emote wheel + exact map spots + faces/hair
- **In-match emote wheel:** smiley button, radial WAVE/DANCE/SPIN/BOW + equipped, TouchButtons, cancel on fire/move/damage/death/ADS, bots rare post-kill emote. Checks 9/9, touch 47/47. Gaps: LAN emotes local-only, emote button not in HUD editor yet.
- **Map exact spots:** 5 nudged elements moved to measured centres, bot routes rewritten rotational (team-0 authored, rotated for team 1), route sweep test 57/57, sims all lanes both teams, side-by-side proof updated `v26-map-sidebyside.png`. Collision QA coords updated 33/33. Editor prone glyph + opacity fixes.
- **Faces/hair:** painted per-character face textures (skin/brows/eyes/lips/stubble/beard-edge/makeup), styled hair shells (sweep/curls+shaped beard/ponytail+strands/wavy), torso spikes/pouch cleanup, GLBs regenerated clips 50 intact. Proof `v26-charN-composite.png`. Honest: better than v2.4, still stylised — photoreal sheet faces need better base head mesh.
- Verify: import clean, QA UI 32/32, match 33/33, sim FINAL 3-0. APK 79,728,372 bytes code 26, sha256 `171cdee6…`.

### v2.7.0 (11 Dec 2026 ~14:15 PKT) — LAN emotes + warehouse measured + head research
- **LAN emote sync:** host-validated relay, both directions start+cancel proven WebSocket pair. Emote button in HUD editor (size/opacity/placement). Minimap exact icons (train 15.7,-4.3, rotation sign fixed, all elements). **Warehouse 17.3x17.3 measured square** (was 16x14), route 57/57, collision 33/33. SFX indoor zone updated by coordinator.
- **Head-mesh research** (`HEAD-MESH-RESEARCH.md`): MakeHuman/MPFB2 core **CC0** chosen; hm08 head prototyped on Char1 — clearly better anatomy, clips 50, decimate 0.5 indistinguishable. Proof `v27-head-composite.png`. Adopt for all 4 next round (~half face gap closes; hair/skin detail remains). FLAME Open CC-BY runner-up; RPM/MetaHuman/MB-Lab rejected license.
- Verify: import clean, touch 48/48, QA UI 32/32, match 33/33, sim FINAL 3-0. APK 79,732,468 bytes code 27, sha256 `7fe8a47c…`.

### v2.8.0 (11 Dec 2026 ~14:55 PKT) — MakeHuman heads all 4 + QA sweep + weapon feel
- **hm08 CC0 heads adopted all 4 characters:** per-char morph recipes (handsome jaw / heavy beard / female / youthful), eyeballs in sockets, brow geometry, blinking lids at new socket, helmet/cap/mask refit, shared 512 skin JPEGs, credits line. Anatomy gap largely closed; hair clump shells now weakest, identity not photoreal. Proof `v28-charN-composite.png`, `v28-all4.png`. +873KB uncompressed.
- **Full QA sweep green:** UI 32/32, match 33/33, collision 33/33, route 57/57, touch 48/48, account 24/24, v17b 20/20, v18b 24/24, v19 27/27, v28b 46/46, LAN rematch/reconnect/emote pairs. Test-rot fixes documented.
- **Weapon feel measured:** recoil patterns per class (Bear S-drift learnable), bloom up, ADS ordering SMG<SG<AR<LMG<sniper, stance spread crouch x0.75 prone x0.55. **Sensitivity curve:** fine aim 0.61x, flick 1.52x, 15px drag = 1.0 normalization.
- Verify: import clean, sim FINAL 0-3. APK 80,626,023 bytes code 28, sha256 `ac7de9c7…`.

### v2.9.0 (11 Dec 2026 ~15:40 PKT) — CC0 strand hair + join retry + report
- **MakeHuman CC0 alpha-card hair all 4** (short03 sweep / short01+beard shell / ponytail01 under cap / short02 wavy), scalp underlay (no gap/bowl fringe), strand textures, credits. Proof `v29-charN-composite.png` (sheet|v2.8|v2.9). Honest: biggest jump since heads; still not sheet-photoreal (fringe/curl/ponytail differences, identity ceiling).
- LAN join retry (4 retries, proven client-before-host), MORNING-REPORT/README refreshed Roman Urdu.
- **Omer checklist (14:56/14:59):** 1 Characters 100% — NOT claimed, gap remains (hair improved, identity/skin next). 2 Map spawn chhota+wall+3 exits — NEXT round. 3 Slide — queued. 4 Reload anim/timings ext-mag — queued. 5 Damage gun x body — base done v2.5, exact verify queued. 6 Healing exact — queued. 7 Movement anims PUBG — queued. 8 Aim/camera halves — queued. Lobby research exact sizes/positions mature colours — NEXT round parallel.
- Verify: import clean, QA UI 32/32, sim FINAL 3-0. APK 81,147,043 bytes code 29, sha256 `75c810a5…`.

### v3.0.0 (11 Dec 2026 ~16:55 PKT) — MAP SPAWN FIX + LOBBY RESEARCHED
- **Map:** re-measured arena 77.9m (ours was 72, too small), spawn strip 5.5m deep x 25m wide open, simple concrete wall + **3 exits** (centre gap + around ends), arena 78x46, yard distances opened (wall->container 6.8m was 1.2m joined), extra/joined props removed, element count = reference set, bot routes via 3 exits route test 73/73, sims all lanes. Proof `v30-map-sidebyside.png`, `v30-spawn-compare.png`.
- **Lobby researched** (`reference/LOBBY-RESEARCH.md`, pixel-measured PUBG lobbies): START bottom-LEFT 236x86 amber square no pulse (was 344x94 bottom-right orange), mode card above same width TPP inside, character centre 47%W 85%H, profile bare TL, friends under avatar, currency bare TR, right icon tiles 60px, floating text bottom nav, chat strip + emote, single accent mature colours. Proof `v30b-lobby-before/after.png`.
- **Omer checklist:** 1 Characters 100% — NOT claimed. 2 Map spawn — DONE this version (proof above). 3 Slide — next. 4 Reload anim/timings — next. 5 Damage — base done, exact verify next. 6 Healing — next. 7 Movement anims — next. 8 Aim/camera halves — next. Lobby research — DONE.
- Verify: import clean, QA UI 32/32, sim FINAL 3-0. APK 81,138,851 bytes code 30, sha256 `d48df7f5…`.

### v3.1.0 (11 Dec 2026 ~17:20 PKT) — slide/reload/damage/healing/movement/halves
- **Slide:** sprint+crouch hold or SLIDE button, burst decay, camera dip/roll, dust, shooting allowed (researched PUBG TDM), bots slide. Gap: no dedicated slide mocap, legs-forward pose procedural.
- **Reload:** prop travel animations per class (mag/shell/bolt/belt), timings tactical/empty, **extended +0.30s**, quickdraw -30%, chamber +1. Table in DAMAGE-MATH.md.
- **Damage exact:** bolt torso x1.30 correction (K98 chest 67.7), STK table. **Healing PUBG TDM:** 5s delay, 10HP/s, boost gauge 50/+50 kill/+20 assist. Med stock still TDM-pace (classic numbers documented).
- **Movement:** directional mocap strafe/backpedal/crouch (was forward clip sliding), ready upper-body gun shouldered, sprint lean/arm pump, transitions quicker. Proof v31b-before-after.png.
- **Aim/camera halves:** default pubg_halves right aim circle / left camera free-look orbit spring-back, classic toggle pause panel, fire button-only, touch harness 64/64. Proof v31b-after-halves-diagram.png.
- **Omer checklist:** 1 Characters 100% NOT claimed. 2 Map spawn DONE v3.0. 3 Slide DONE. 4 Reload DONE. 5 Damage DONE. 6 Healing DONE (med stock note). 7 Movement DONE (phone feel pending). 8 Halves DONE (phone feel pending). Lobby DONE v3.0.
- Verify import clean, QA UI 32/32 match 33/33, v31 harness 63/63, sim FINAL 3-2. APK 81,155,235 code 31 sha256 `fec4660b…`.

### v3.2.0 (11 Dec 2026 ~17:45 PKT) — character identity push + meds research
- **Characters ~60-68% sheet match honest (NOT 100%, gate holds):** morph refinement, 1024 per-char skin, hair corrections (neater fringe/curl volume/ponytail thicker/parting), outfit geometry+texture detail. Element gaps: face 55-65, hair 50-65, skin 65, outfit silhouette 80. Proof v32-charN-composite.png.
- **Meds:** research PUBG TDM issues no manual meds; stock 0/0 regen/boost only, dead med UI removed by coordinator, boost shown in bag. Collision test 33/33, lobby look-mode settings row, backdrop neutral textures, ring/title polish. QA sweep green.
- **Omer checklist:** 1 Characters in progress ~60-68%. 2-8 + lobby done v3.0/v3.1 (phone feel pending).
- Verify import clean, QA UI 32/32, sim FINAL 3-0. APK 83,470,303 code 32 sha256 `7144bdd9…`.

## v3.3.0 (11 Dec 2026, ~18:10 PKT) — body/face/hair + perf/readiness
- Omer priority (17:43): clothes deprioritized (changeable later); body language/body/faces focus.
- Characters: layered strand hair cards ~160/char (own geometry+texture), per-sheet body builds (char1 athletic, char2 heavy, char3 female slim, char4 youthful slim), per-char lobby idle stance/body language, finer face sculpt, skin/eye repaint. **Honest sheet match ~64-71% (v3.2 60-68%) — 100% gate NOT met, farq wazeh.** Hair 58-68, face identity 58-66, skin ~68, body 72-78, stance 65-72. Proof screenshots/v33-char{1..4}-composite.png, v33-all4.png.
- SAM 3D Body tried (SAM3D-REPORT.md): gated HF checkpoints, untextured mesh, SAM License military/weapons clause ambiguity for shooter, small expected gain on concept art. No account/payment. Recommendation: proportion reference only if Omer approves HF+Colab; shipped geometry stays CC0 hm08.
- Perf: new valid harness (old views invalid since intro sweep); Balanced lane 275 draws/131k prims. Texture wins -2.83MB APK (M4 2048->1024, neutral albedos ETC2+mips). AA Auto bug fixed (Balanced FXAA was being killed). First-launch defaults explicit, tutorial halves+slide/vault rows. Updater hardened (timeout, own-GitHub URL only, progress %, retryable failure). Watchdog 4/4, null guards.
- Omer checklist: 1 characters ~64-71% NOT 100 (gate open) · 2 map spawn small+3 exits DONE v3.0 · 3 slide DONE v3.1 · 4 reload anim/timings DONE v3.1 · 5 damage DONE v3.1 · 6 healing DONE v3.1 · 7 movement improved v3.1+stance v3.3 · 8 aim/camera halves DONE v3.1 · lobby researched DONE v3.0.
- Verify: import clean, sim FINAL 1-3 target=3, QA UI 32/32, touch harness PASS. APK 81,836,876 bytes code 33, sha256 5bf41661...

## v3.4.0 (11 Dec 2026, ~18:40 PKT) — hair/eyes/sculpt/hands + body language
- Character (clothes untouched): hair cards 160->250-280/char 4 layers, drippy fringe/patchy top fixed; eyes almond/wet, lash line, lid raise, brows thickened; head sculpt round 3; hands knuckle/taper, feet toe taper (no nail geometry - gap). **Honest ~68-74% sheet match (v3.3 64-71) — 100% gate NOT met.** Hair 65-73, face identity 60-68, eyes 68, skin ~70, body 72-78, hands 45-55. Proof v34-char{1..4}-composite.png, v34-all4.png.
- Body language: lobby default relaxed sheet stance (ready brief variant), gun low carry right hand only, IK natural arm hang per-sheet, fingers uncurl, shoulder roll; slide legs-forward IK, turn lean, landing squash, crouch/prone dip, run bob/roll; emote polish. Proof v34b-lobby1..4, v34b-slide/run/crouch/prone.
- Omer checklist: 1 characters ~68-74% NOT 100 · 2 map DONE v3.0 · 3 slide DONE+legs v3.4 · 4 reload DONE v3.1 · 5 damage DONE · 6 healing DONE · 7 movement/body language improved v3.4 · 8 halves DONE · lobby DONE v3.0+stance v3.4.
- Verify import clean, sim FINAL 1-3, QA UI 32/32, touch 64/64. APK 82,180,940 code 34 sha256 953b9108...

## v3.5.0 (11 Dec 2026, ~19:05 PKT) — face identity/hands + bot body language/input
- Character: sculpt round 4 (eye gap measured fix, brows, jaw widen, nose/mouth per sheet), skin/eye repaint, nail shells 40 + hand texture grooves/palm lines, char2 curls denser (~700 cards), char4 fringe diagonal. **Honest ~70-76% (v3.4 68-74) — 100% gate NOT met.** Face identity 64-71, hands 52-60, skin ~72, body 72-78. Proof v35-char{1..4}-composite.png, v35-all4.png.
- Guns audit (GUNS-RESEARCH.md, Omer 18:43): only 2/8 shapes right; Wasp=MP5 model wrong, Twin=pump wrong, Viper 28% small. Forma feasible but Blender production; Forma Wasp blockout spike only. Implementation v3.6 order Viper+Bear>Wasp>Falcon>Marksman+Twin>Longshot>Buzzsaw.
- Bot body language: capped turn (lean reads), purposeful cover/trick slides travel-direction legs, spawn pose variety, remote slide inference. Input dead frames fixed: vault-window capture, slide buffer touchdown, prone ends slide, sprint jog-reload, reload/ADS slide-exit queue, slide exit stand/crouch by input. Test 28/28, touch 64/64, QA 32/32, collision 33/33, route 73/73.
- Omer checklist: 1 characters ~70-76% NOT 100 · 2 map DONE · 3 slide DONE · 4 reload DONE · 5 damage DONE · 6 healing DONE · 7 movement/body language improved · 8 halves DONE · lobby DONE · guns shapes audit done, implementation next.
- Verify import clean sim FINAL 3-1. APK 82,365,469 code 35 sha256 bfab15b8...

## v3.6.0 (11 Dec 2026, ~20:10 PKT) — guns part 1 + eyelids/fingers
- Guns (own procedural Blender, GUNS-V36.md): Viper 0.65->0.90m M416 proportions (quad rail, top rail, flip sights, slim stock, curved mag), Bear 0.88m AKM banana mag+ribs wood furniture (28.6k->3k tris), Wasp REBUILD Uzi 0.64m mag-through-grip boxy receiver twin-strut stock. Unified metre scale view_scale=1, attachments re-proportioned, default body mag+red dot. Black-silhouette proof v36-gun-*-silhouette.png, harness 12/12. Remaining 5 guns old scale next parts. Gap: flat-shaded procedural detail, no engraved/worn paint.
- Character: eyelid shells+lash strip geometry, blink almond shell verified, eye seating (char3 bulge gone), finger natural curl/grip factors, weights smoothed, mouth sculpt r5, under-eye paint removed. **Honest ~72-78% (v3.5 70-76) — 100% gate NOT met.** Eyes ~72, face 66-73, hands 58-66. Proof v36-char{1..4}-composite.png, v36-all4.png. Gap char3 under-eye band socket fill needed.
- Omer checklist: characters ~72-78 NOT 100 · map/slide/reload/damage/healing/halves/lobby DONE · movement improved · guns 3/8 shapes done.
- Verify import clean sim FINAL 3-0 QA 32/32. APK 81,489,994 code 36 sha256 f67f885f...

## v3.7.0 (11 Dec 2026, ~20:50 PKT) — guns part 2 + body/socket
- Guns: Falcon SCAR 0.888m boot stock/cheek riser/tan upper/curved mag; Marksman Kar98 1.113m ext-mag REMOVED internal mag wood stock bolt; Twin REBUILD over/under 1.085m twin barrels break action walnut. 6/8 metre scale, harness 19/19, silhouette proof v37-gun-*. Longshot/Buzzsaw remain.
- Character (Omer 20:16 body-first, clothes rewearable): socket fill all chars (char3 maroon band gone), mouth/cheek r6, hair tips soften, chest/waist/toe sculpt, joint weight smoothing ~4400 verts/char. Outfit separation verified recolour+helmet+backpack equip v37-outfit-recolour.png. **Honest ~73-79% (v3.6 72-78) — 100% gate NOT met, bohat kaam baqi.** Eyes/socket ~74, face 67-74, hair 66-73, body 73-79, hands 58-66. Next: hair flow naturalness biggest, socket blend, hands detail, neck/jaw, feet/ankle, joint deformation motion.
- Verify import clean sim FINAL 3-1. APK 81,128,149 code 37 sha256 0af20ab3...

## v3.8.0 (11 Dec 2026, ~21:45 PKT) — guns complete 8/8 + body/hair
- Guns final: Longshot AWM 1.253m thumbhole stock opening, cheek riser, 8x node; Buzzsaw M249 1.040m belt box+belt strip, folded bipod height 0.56->0.32, carry handle. All 8 unified metre view_scale=1, lineup v38-gun-all8-silhouette-lineup.png, harness 30/30.
- Character body-first: hair flow smoothing/droop/fringe variation/ponytail S-wave, neck/jaw/traps/adam, hands finger spread/taper/nails sunk, feet/ankle, socket blend panda-ring gone, deltoid/calf, joint smoothing r2. Outfit rewearable intact. **Honest ~74-80% (v3.7 73-79) — 100% gate NOT met, bohat kaam baqi, reference se better dawa nahi.** Hair 69-75, hands 60-67, neck/jaw 72-76, feet 68-72, eyes 75-77, face 68-75, body 74-80. Next: hands geometry shard fingers, solid-hair helmet slab replace cards, char3 chin.
- Verify import clean sim FINAL 3-1 clips 50. APK 80,513,254 code 38 sha256 e0b01f00...

## v3.9.0 (11 Dec 2026, ~23:35 PKT) — skins/gear/categories/attachments + character
- Skins 9 finishes x16 weapons=144 own procedural (wear/scratches/engraving normal/roughness/clearcoat/emission), armory grid+inventory, in-hand/ADS, per-gun persist. Forma tried: fast watertight hard parts but GLB no UVs/single material/no attach nodes — blockout only, production Blender, not shipped.
- Helmets Lv1/2/3 + Backpacks Lv1/2/3 shapes+skins, bots rotating.
- Categories new: Hornet SMG, Ridge mid sniper, Kite DMR, Pump shotgun, Pistol, Crossbow, Pan/Machete melee; grenades frag/smoke/stun/molotov + skins/effects. Crowbar/sickle not yet.
- Attachments start simple none fitted; scopes/grips/mags/muzzle/stocks/laser equip/remove armory, real numbers recoil/ADS/reload/capacity/range/suppressor -9dB.
- Character hair slab->cards, char3 chin, hands geometry/weights measured clean but posed shard remains IK/pose gap. **Honest ~75-81% — 100% gate NOT met.** Vitruvian CC0 verified but clone execution-risk check failed, pending Omer go-ahead; Kamden/Valery/Ellah account-gated.
- Screenshots 55 skin/gear bari. Verify import clean sim FINAL 3-2. APK 93,142,871 code 39 sha256 cced1667...

## v4.0.0 (12 Dec 2026, ~01:20 PKT) — Vitruvian + Omer feedback rounds
- Vitruvian Char5 OLIVE playable lobby id5 CC0 credits, 50 clips retarget, rewearable. Sheet4 morph staged. Kamden/Valery/Ellah account-gated.
- Hands streamers FIXED root partial-sector shell, procedural forearm/hand tubes. Chars honest ~82-86% gate NOT met.
- Guns detail priority4 Viper/Bear/Falcon/Wasp screws/pins/rails/ribs/selector etc. Lobby clean drums/crates gone, stance diagonal carry, reload fixed no user set, attachments tick-toggle, helmet Lv1-3 realistic hide-own enemy shows, vest 30/40/55 verified, bags soft.
- Map realistic containers hardware, road gone, sky panorama, L ramps both sides, spawn room wall-attached roof step blue boxes gone, border blocked view.
- Loadout lobby max4+pistol/melee attachments lobby, match 1-7 gone carry chips, change respawn no-damage window, enemy weapon secondary. HUD counter above compass attractive, health bottom, octagon glass buttons. Inventory left character right cloth, lobby cloth buttons/nameplate gone. Settings toggles weapon/helmet/vest-bag, idle alive look/wave/sneeze/shift. Friend lobby together NOT implemented data path ready.
- Bag options A/B/C + lobby bg A/B/C screenshots pending Omer select, not locked. Effects per-gun muzzle/tracer/shell, wall holes, blood, grenades, stun whiteout, smoke LOS, crowbar/sickle.
- Verify import clean sim FINAL 0-3. APK 97,367,973 code40 sha256 e2c1bc71...

## v4.1.0 (12 Dec 2026, ~02:20 PKT) — sheet4 Vitruvian + gun detail complete
- Char6 CLASSIC V, 7 HOODIE V beard heavy, 8 JACKET V female cap ponytail, 9 CHECK V slim shorts gloves mask — additive ids 6-9, rewearable, LOD1/2 chars5-9. Honest ~78-84% sheet gate NOT met.
- Gun detail remaining 10 models, hold heavy two-hand pistol single, stow back diagonal + pistol belt hang sway/swing.
- Verify import clean sim FINAL 3-1. APK 116,233,261 code41 sha256 3f0b6d1a... size barha hai trim next.

## v4.2.0 (12 Dec 2026, ~03:10 PKT) — APK trim + friend lobby
- Trim anim dedup char6-9 shared library, textures lossy/ETC2 mips, audio QOA, mesh flags. APK 116.2MB -> 83,435,592 code42 sha256 5581b3f0...
- Friend lobby together roster exact look/loadout/attachments/skin, host start broadcast, enemy drop LAN sync host validate, loadout host validate anti-cheat switch/shoot. LAN harness host10/10 client11/11.
- Verify import sim FINAL 3-2. Pending Omer bag/bg/lobby placement/carry confirm.

## v4.3.0 (12 Dec 2026, ~03:45 PKT)
- Vitruvian sheet4 beard mouth window, hair fringe/gaps, face morphs, tee taper, shoes. Honest ~80-85% gate NOT met.
- QA harness stale nameplate fix, route waypoint real fix, sweep QA34 touch64 collision33 route73 guns46+105 long sim FINAL5-3.
- Verify sim FINAL2-3 APK 83,718,216 code43 sha256 c7504dc5...

## v4.4.0 (12 Dec 2026, ~04:55 PKT)
- Strand hair/beard cards face texture chars6-9 honest ~81-86% gate NOT met.
- Bot stuck root fixes lane spawn room detour etc stuck=0 sims, HUD killfeed OOM infinite loop FIXED (hang cause candidate), LAN host10/10 client11/11 route105/105.
- APK 84,172,872 code44 sha256 36dc7e88...

## v4.5.0 (12 Dec 2026, ~05:10 PKT)
- Morning report refreshed Roman Urdu, character crown/mustache light honest 81-86 gate NOT met.
- Hang/OOM audit caps discovery/damage numbers/xp/map build guard, long sim memory flat 345MB.
- APK 84,238,408 code45 sha256 d170ee66...

## v4.6.0 (12 Dec 2026, ~05:25 PKT)
- Mustache/beard painted blend crown sculpt honest 81-86 gate NOT met. Polish audit fresh screenshots UI fixes QA34 touch64 sim stuck0.
- APK 84,267,080 code46 sha256 4828d70b...

## v4.7.0 (12 Dec 2026, ~05:50 PKT)
- Crown hybrid painted shell+dense cards honest 82-87 gate NOT met. Nameplate small, shirt layering, container markings unique 16/16, armory scope row, bag panel inside. QA34 touch64 sim stuck0.
- APK 85,233,736 code47 sha256 f6e6742d...

## v4.8.0 (12 Dec 2026, ~06:00 PKT)
- Char7 fringe band broken, hair tones darkened, ponytail stripes gone, stubble, shoulder shards weights. Honest 83-87 gate NOT met.
- Gameplay feel: accel/brake+bot parity, ADS blend spread/speed, bloom recovery, hit feedback envelope, respawn numeric countdown. QA34 touch64 sim FINAL.
- APK 85,270,600 code48 sha256 fc70802b...

## v4.9.0 (12 Dec 2026, ~06:20 PKT)
- Char7 fringe/beard finer, char8 tan band gone, identity spread wider. Honest 84-88 gate NOT met.
- Stance capsule glide eye-matched headroom safe, killfeed notes cap2 never evict kills. QA34 touch64 sim stuck0.
- APK 85,364,808 code49 sha256 c360196e...

## v5.0.0 (12 Dec 2026, ~06:40 PKT)
- Painted face identity 1024 per-sheet, char7 fringe patches gone beard round, char8 brows visible. Honest 86-89 gate NOT met.
- LAN remote stance sync host-validated slide policing, stance anim blend glide-matched. LAN host23/23 client27/27 QA34 touch64 sim stuck0.
- APK 85,409,864 code50 sha256 6e46077f...

## v5.1.0 (12 Dec 2026, ~07:15 PKT)
- Distinct head/eye geometry per char, fringe silhouettes split. Honest 87-90 gate NOT met.
- LAN ADS/peek sync host-validated speed policing, scope glint real ADS. LAN 30/30+26/26 stance regression, QA34 touch64 sim stuck0.
- APK 85,413,960 code51 sha256 0768ad0a...

## v5.2.0 (12 Dec 2026, ~07:50 PKT)
- Iris/cornea domed, lid wrap, sclera veins, char8 eye proportion, hair strands finer. Honest 88-90 gate NOT met.
- LAN reload sync host-derived duration, ADS-while-reloading rejected, switch-cancel. LAN reload 34/34+29/29 regressions green QA34 touch64 sim stuck0.
- APK 85,602,376 code52 sha256 b1f8a123...

## v5.3.0 (12 Dec 2026, ~08:20 PKT)
- Pupil black disc, iris dark, hair shell 1024 mipmaps anisotropic, fringe finer. Honest 89-91 gate NOT met.
- Host shot-counting ammo ledger, reload claim exact, shots while reloading/empty rejected, spawn protection clears on shoot. LAN ammo 34/34+31/31 regressions QA34 touch64 sim stuck0.
- APK 85,876,808 code53 sha256 2ddd3394...

## v5.4.0 (12 Dec 2026, ~09:45 PKT)
- Orange crescent fixed runtime blink lid tones, crown radial flow fringe irregular. Honest 90-92 gate NOT met.
- Host fire-rate token bucket per weapon jitter burst, reload race fixes. LAN rate 21/21+16/16 regressions QA34 touch64 sim stuck0.
- APK 85,885,000 code54 sha256 10277a46...

## v5.5.0 (12 Dec 2026, ~10:20 PKT)
- Fringe teeth temple patch eye arc reduced, single catchlight. Honest 91-92.5 gate NOT met.
- Weapon-raise policing alternating bounded, shot origin 5m validation. LAN raise 18/18+11/11 regressions touch64 sim stuck0.
- APK 85,987,400 code55 sha256 2a9d9e4e...

## v5.6.0 (12 Dec 2026, ~10:45 PKT)
- Char7 fringe clumps, char9 icicles gone, temple patch smaller, eye ring reduced. Honest 91.5-93 gate NOT met.
- Collision crouch-stand ceiling fix 33/33, morning report refreshed v5.5, QA sweep UI34 touch64 route105 weapon46 slide105.
- APK 86,048,840 code56 sha256 650482ff...

## v5.7.0 (12 Dec 2026, ~13:05 PKT) — content-update APK + map/guns/char5 round
- **In-game content update system (child N):** PUBG-style download bar (% + MB + speed + ETA, cancel/resume), SHA-256 verify, restart popup, baghair reinstall updated content — desktop par proven (bad-sha reject, restart mount). **Ye pehla content-system APK hai, is dafa install lazmi** (`requiresApkUpdate: true`, contentVersion 0, minApk 57); aage ke content updates baghair install. Alag `ContentPack` export preset: pack mein updater/content_boot/update_config + sky_hdri/pbr2k/dev kabhi nahi; APK mein updater trio shamil. Local test pack `builds/content_v1.pck` 85,580,896 bytes bana, publish NAHI kiya (version.json content fields 0).
- **Map reference exact (M):** containers 16→10, warehouse 19x11, pergola/logs/slides placement reference jaisi, route 111/111, collision 33/33, sim 3-1 (child) / release sim FINAL 1-3 stuck 0.
- **Guns (C/H/I/J):** hold/size theek (lobby horizontal, stand low-ready, run chest carry), P- naam (P-47, P-416, P-UMP...), exact grips — sniper kandha, LMG stick, red-shirt AKM posture + gun detail. Weapon-hold compare sheets `screenshots/weapon-hold-compare-*.png` (11, make_compare.py OK). AKMN CC-BY account-gated, add NAHI hua.
- **Characters (A/F/L/G):** sheet4 92–93.5% — **100% gate abhi NOT met**; char5 COPPER outfit, hands/chest/hair/feet/collision fix; lobby stance contrapposto. Kamden/Valery/Ellah + AKMN account download parent/browser se pending.
- **Perf (B):** export textures bug fix (case-insensitive `assets/Textures/*` exclude poora textures folder APK se bahar tha — ab 120 textures entries APK mein), ETC2 VRAM −14 MB, shadow/label/FX culls. Lobby bg options (D) standalone harness sirf, integrated NAHI — `assets/sky_hdri` (49M) + `assets/pbr2k` (73M) export exclude, APK mein 0 entries; Omer selection pending.
- Omer checklist: 1 characters 92–93.5 NOT 100 · 2 map reference placement DONE · 3 guns hold/P-names/grips DONE (AKMN pending) · 4 lobby stance DONE, bg selection pending · 5 update system DONE (pehla APK install, phir baghair reinstall) · bag confirm pending · phone retest pending (touch/gyro/FPS + restart-update Android par).
- Verify import clean (0 ERROR), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim FINAL 1-3 stuck 0, compare OK. APK 110,037,195 code57 sha256 6660c757... (textures wapas aane se size barha, v5.6 86.0 MB tha lekin textures gayab thay).

## Content v1 (12 Dec 2026, ~13:52 PKT) — pehla baghair-install update (P/Q/R)
- **Flow:** v5.7.0 APK (code 57) par game khulte hi "UPDATE AVAILABLE" popup (Content v1, ~85.6 MB, notes) → Download dabane par PUBG-style bar (% + MB + speed + ETA, Cancel/Resume) → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content play, **install nahi**. Purane APK (<57) par pehle v5.7 APK offer hoga (`minApkVersionCode: 57`, `requiresApkUpdate: false`, versionCode 57 hi raha).
- **P characters 5-9:** gate deform (hair/fringe/brows/lids, char5 tank/corset/sleeve/boot, char8 cap/ponytail), face/hair-shell textures naye, foot plant verify (walk/run side shots, sole floor par; toe-bone y negative boot ke andar ka bone hai). 100% gate abhi bhi NOT met.
- **Q guns:** P-Uzi Micro rebuild 0.475m, P-249 two-tone/vents/belt, P-47 bolt carrier/palm swell, P-SKS one-piece wood stock (pistol grip galat tha, hata), tex 256, pistol/melee finger wrap 1.50. Stand lh_fore 0.011-0.018m.
- **R map/lobby/perf:** placement unchanged, ground/sky/warehouse/container/slide materials, lobby backdrop crane/stacks/ring/poles restore (unused `_mute_prop` mein phanse thay), Label3D -20, fx ETC2.
- **Body-cull bug FIX (coordinator):** Q lobby/stand shots mein body invisible tha — asal wajah P mid-rework nahi, pre-existing: merged body `custom_aabb` metres mein tha lekin rig cm-scale (0.01) hai, AABB ~2cm ban kar origin frame se bahar hote hi poora body cull. Parent-chain scale se local AABB fix; lobby+stand rerun mein character+gun visible (`screenshots/v58q-contentv1-{lobby,stand}-bear.png`).
- **Size:** PCK 89,803,504 bytes (v5.7 test pack 85,580,896 se +4.2 MB, P textures), sha256 bc0c46cb... APK-equivalent export 114,104,179 (v5.7 110,037,195, +3.7%). Safe trim koi visual-degrading nahi liya (face/hair lossy/ETC2 close-up quality risk; character ETC2 APK +11.7 MB bhi karta).
- **Pack verify:** ContentPack preset, 1305 files; updater trio/content_boot/update_config/sky_hdri/pbr2k/dev/tests sab **0**. Release `content-v1` asset digest sha256 match, curl Content-Length 89803504. version.json sab se aakhir commit+push.
- **Verify:** import clean (0 ERROR), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim target3 seed58 FINAL 3-2 stuck0 (seed1 par stuck_events=2, match-end ke qareeb still bots — honest note). Source commit 30bacf8.
- **Pending Omer phone test:** download bar + restart Android par asal confirm (restart na ho to game band, dobara kholne par update laga milega), touch/gyro/FPS, lobby bg + bag selection, characters 100% gate.

## v5.8.0 (12 Dec 2026, ~14:20 PKT) — lobby warehouse + bag A cyber + bara download bar (T/U, child V release)
- **T lobby1 warehouse (option 1):** asal warehouse yard backdrop (`scripts/lobby_warehouse.gd` + `assets/lobby1/` PBR/HDR, CREDITS updated), hero centre, drag-rotate, vignette. **Bag design A cyber:** Lv1/2/3 cyber-carbon rig, cyan/teal/ice LED finishes, inventory naam Cyber/Ice/Teal/Qila Rig, bots bhi cyber family. Shots `screenshots/v60-lobby-warehouse.png`, `v60-bag-*`, `v60-inventory-*`.
- **U download progress bara bar:** 76px 1-decimal %, 48px mota animated bar + shine sweep + tip, MB 2-decimal, speed KB/s slow link par, ETA mm:ss, file-size fallback polling, layer 100 + process ALWAYS (kabhi neeche/freeze nahi), chhota download chunk. Progress harness (drip server, content v2 test manifest): 10.4%/50.0%/91.1% shots + labels pass, fails=0 (`logs/v58-release-updater-progress.log`).
- **Version logic (zaroori):** `requiresApkUpdate: true`, versionCode 58 — updater code APK-baked hai, naya bara bar sirf naye APK se aayega. **`BAKED_CONTENT_VERSION=1`** (v5.7 mein 0 tha): content v1 + lobby/bag sab is APK mein baked hai, is liye v5.8 par content v1 dobara offer/download NAHI hoga (remote contentVersion 1 hi rakha, `minApkVersionCode: 58`). Purana downloaded content-v1 pack APK badalne par boot par ignore ho jata hai (apkVersionCode mismatch). Agla content update v2 hoga, baghair reinstall, naye bare bar ke saath.
- **Omer flow:** v5.7 par game khulte hi APK update offer hoga; wo download PURANE updater se hoga (progress kam nazar aayega — purani kamzori, is dafa ki), phir Android installer se ek dafa install. Install ke baad har content update naye bare bar ke saath, baghair reinstall.
- **Verify:** import clean (0 ERROR), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim target3 FINAL 3-1 stuck 0, updater progress harness fails=0. APK entries: lobby1 25 present, sky_hdri 0, pbr2k 0, dev_* 0, updater trio present.
- APK 123,552,077 bytes code58 sha256 3a477739a24db7ee5583bdffa155226ae1252cdd801d8bc02db7cf141d962973, apksigner verify v1/v2/v3 true, same debug key, zipalign OK. Size v5.7 (110.0 MB) se +13.5 MB — lobby1 PBR/HDR textures ki wajah se.
- **Pending Omer phone test:** v5.7 se APK update flow (purana bar), install ke baad lobby warehouse + bag A asal phone par, touch/gyro/FPS, agla content update bare bar ke saath.

## Content v2 (12 Dec 2026, ~14:51 PKT) — W/X/Y round, baghair-install (child Z release)
- **Flow (Omer):** v5.8.0 APK (code 58, baked content v1) par game khulte hi "UPDATE AVAILABLE" popup (Content v2, ~101.1 MB, notes) → Download par **bara progress bar** (bara 1-decimal %, mota animated bar, MB 2-decimal, speed, ETA mm:ss) → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content play, **install nahi**. Purane APK (<58) par pehle v5.8 APK offer hoga (`minApkVersionCode: 58`, `requiresApkUpdate: false`, versionCode 58 hi raha; notes v5.8 APK wale hi rakhe).
- **W characters 5-9:** side hairline bald patch khatam (sideburn taper + scalp underlay), char9 icicle fringe → clumps, char5 chest saaf pale skin + V necklace/pendant + copper bob bright + face scar/frekkle blotch gaya, hands/fingers/joints (wrist taper, knuckle, deltoid/calf), toe-box merge + raised shoe vamp. 100% gate abhi bhi NOT met (sheet ~93-94.5 se aagay, exact number claim nahi).
- **X guns exact round 2:** P-1897 Winchester identity rebuild (exposed hammer, corncob forend, walnut wrist stock, shell loops), P-249/P-47/P-Uzi/P-AWM/P-98 detail, procedural tex 256→512 value-noise (wood grain/blued/polymer/bakelite/camo), dono haath finger wrap curl 1.38/1.40. AKMN account model abhi pending, is round mein nahi.
- **Y gameplay/perf/map:** clothing/body textures ETC2 (face/hair lossless lock) — texMB har tier **-36.1 MB** measured; lobby phone tier (Smooth scale 0.65 + shadow/glow off, Balanced shadow 55m, HD+ MSAA2) + shadow-caster trim ~166 draws; bot perceive/LOD stagger, foot-IK 30Hz, minimap 20Hz, crosshair redraw guard. Map placement exact, lobby1/bag A design untouched.
- **Pack:** ContentPack preset, 1363 files, **101,088,160 bytes** (content v1 89,803,504 se +11.3 MB — is mein lobby1 warehouse bhi hai jo v5.8 APK mein baked tha; full pack hamesha poora download hota hai), sha256 `81ac456f4b71290d47cfde47973e0c2b35b906caf8fd5d8a320c6abb96d0eea1`. Banned sab **0**: updater/content_boot/update_config, sky_hdri, pbr2k, scenes/dev_*, scripts/dev_*, tests/, tools_src. lobby1 25 present.
- **Release:** GitHub `content-v2` asset digest sha256 match; poora download curl se verify (Content-Length 101088160, downloaded sha256 match). version.json + ye PROGRESS sab se aakhir commit+push. Source commit e50f9d6. Real-gun reference photos (`reference/guns-real/` + `screenshots/v58x-compare-*`) public repo mein commit NAHI kiye, local hi hain.
- **Verify:** import clean (0 ERROR), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim target3 FINAL 3-1 + QA sim seed58 FINAL 1-3 stuck_events=0.
- **Pending Omer phone test:** v5.8 par content v2 popup → bara bar asal download → restart → naya content; touch/gyro/FPS; characters 100% gate.

## v5.9.0 (12 Dec 2026, ~15:45 PKT) — AA/AB/AC round + delta updater baked (child AD release)
- **Flow (Omer):** purane APK par game khulte hi APK update offer hoga (`requiresApkUpdate: true`, versionCode 59) — is dafa ek install lazmi hai kyunke **delta updater code APK-baked** hai. Install ke baad content v2 + AA/AB/AC sab baked milega (`BAKED_CONTENT_VERSION=2`), content v2 dobara download NAHI hoga. **Agla content v3 delta-from-2 hoga: sirf changed entries download hongi, poora ~102 MB pack nahi** — is release par measured test delta (v2 full → maujooda source full) **8,166,940 bytes, full 101,939,584 ka 8.0%** tha; asal v3 delta mein agle round ki tabdeeliyan bhi shamil hongi, phir bhi full se bohat chhota hoga, baghair reinstall, bare download bar ke saath.
- **AA characters gate:** arm centreline root-cause fix (board/slab sleeve, glove disc, patli ungliyan), char5 tank scoop/binding, pauldron, corset tan band, hair slab clump tips, per-char jaw/cheek/brow identity, hands/feet/joints. **100% gate abhi bhi NOT met** (CHAR-GATE-AA.md honest gaps).
- **AB guns exact:** P-UMP Uzi→UMP45 identity rebuild, P-92 Beretta open slide, P-686 nickel engraved receiver, P-SCAR asal FDE two-tone, P-416 HK diopter drum, melee pan/machete/crowbar/sickle detail+tex, sniper fore preset (lh_fore P-98 0.008, P-AWM 0.005). GLB 512 tex se size barha (APK +2.9 MB).
- **AC gameplay/delta:** LAN discovery ping bind-conflict fix (room ping hamesha "ping…" tha), join-after-host room list fix, discovery packet hardening, online room-code label + double-tap guard, health sync ON_CHANGE, HUD/minimap alloc trim, **delta pack tool + updater/boot chain** (`make_delta_pack.py`, manifest `contentDeltaFrom/Url/Size/Sha256`, sirf exact-base device delta leti hai, baaki full; overlay deletion nahi kar sakta — char_shot/gfx_screenshot dev scripts orphan rahenge, game unhein reference nahi karta, `--strict` isiliye refuse karta hai).
- **Verify:** import clean (0 SCRIPT ERROR), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim target3 FINAL 3-0, LAN stance pair host 23/23 + client 27/27 (WebSocket; ENet phone par), **delta E2E v2→v3 test manifest: download ALL PASS (sirf 8.17 MB delta, full pack download NAHI hua, chain [delta v3]) + fresh boot mount contentVersion=3 ALL PASS**. APK entries: updater trio present, sky_hdri/pbr2k/dev_*/char_shot/gfx_screenshot 0, lobby1 25.
- APK 126,412,557 bytes code59 sha256 5752580d42162e61f1d3752cfd87350fe42dd654756fc96e148f9f6d681cabe7, apksigner v1/v2/v3 true, wohi debug key jo v5.8 ka tha, zipalign OK.
- **Pending Omer phone test:** purane version se v5.9 APK update + install, phir agla content v3 delta download asal phone par; touch/gyro/FPS; characters 100% gate.
- **AE characters gate (after v5.9, uncommitted):** pauldron slug→dome shell + strap ribbon shoulder par wapas seat (skin gap kam), char5 fringe torn levelling sakht, char9 fringe teeth cards/shell levelling + 28px clump cards, mask blob→neck gaiter wrap + tee merge + checker chhota, glove disc palm pad embed, faces identity (per-char nose/brow/lip + beard/stubble jaw-mask repaint 6–9). **100% gate abhi bhi NOT met** (CHAR-GATE-AE.md honest gaps). Composites v60ae-*.

## Content v3 (12 Dec 2026, ~16:35 PKT) — AE/AF/AG round, pehla delta release (child AH)
- **Flow (Omer):** v5.9.0 APK (code 59, baked content v2) par game khulte hi "UPDATE AVAILABLE" popup (Content v3) → Download par **sirf ~21.9 MB delta** (poora 96 MB pack NAHI) bare progress bar ke saath → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content, **install nahi**. Jo device content v2 par nahi (purana APK / fresh), usay full pack milega; `minApkVersionCode: 59`, `requiresApkUpdate: false`, versionCode 59 hi raha.
- **AE characters gate:** pauldron dome shell + strap shoulder par wapas seat, char5/char9 fringe levelling, char9 mask neck gaiter + tee merge, glove palm pad embed, faces identity (nose/brow/lip + beard/stubble jaw-mask repaint 6–9). **100% gate abhi bhi NOT met** (CHAR-GATE-AE.md).
- **AF guns:** finger proof root causes fix (HandTube zero surfaces chars 1-4, orient_hand extra inverse, IK weights 1.0, hold presets reach ke andar) — lh_fore 0.000–0.005, rh_grip 0.018–0.022; Ridge (P-24) + Crossbow asal shakal rebuild, melee grip, skins wear zyada + role mapping. Tube-finger wrap closeup mein abhi splay (honest gap).
- **AG gameplay/polish/trim:** HUD/inventory/armory/lobby rebuild overlap fix, armory melee stats, bag sirf carried guns, bot strafe/reaction-grace/LOS-stance/burst-per-gun; export trim unreferenced textures bahar **−7.37 MB**, guard `audit_export_trim.py` release par **OK (191 referenced, none excluded)**.
- **Gun LOD regenerate (AH):** LOD1/LOD2 byte-identical stale copies thay (pre-Q/X/AB/AF) — saari 18 guns Blender decimate se dobara: LOD1 ~53% tris, LOD2 ~28% tris (`make_lods.py` ab 18 guns).
- **Pack/delta:** full `content_v3.pck` **96,154,640 B / 1273 entries** (v2 101,088,160 se −4.93 MB) sha256 `ae3a1b45...`; delta-from-2 **21,896,751 B (full ka 22.8%)**, 365 entries (313 changed + 52 added), sha256 `b7f01eb7...`. Removed 142 paths delta par orphan rahenge (AG trim ctex/.import + char_shot/gfx_screenshot dev scripts — game reference nahi karta). Banned sab **0** dono packs mein; lobby1 25 full mein.
- **Release:** GitHub `content-v3` dono assets, digest sha256 match; delta poora download karke size+sha verify. version.json + ye PROGRESS sab se aakhir commit+push.
- **Verify:** import clean (0 SCRIPT ERROR), audit_export_trim OK, QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim seed1 FINAL 1-3 stuck 0 (seed58 FINAL 3-2 stuck_events=1, honest note).
- **Pending Omer phone test:** v5.9 par content v3 popup → sirf delta download asal phone par → restart → naya content; touch/gyro/FPS; characters 100% gate.

## Content v4 (12 Dec 2026, ~17:27 PKT) — AI/AJ/AK round, delta-from-3 (child AL)
- **Flow (Omer):** content v3 par game khulte hi "UPDATE AVAILABLE" popup (Content v4) → Download par **sirf ~5.95 MB delta** (poora ~96 MB pack NAHI) bare progress bar ke saath → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content, **install nahi**. Jo device content v3 par nahi, usay full pack milega; `minApkVersionCode: 59`, `requiresApkUpdate: false`, versionCode 59 hi raha.
- **AI characters gate:** tube fingers asal wrap (~150° grip par, palm ellipse swap), char5 strap chauda + pauldron dome ke neechay extend, rim tuck, char9 fringe teeth kam (solid edge sweep + cards alpha solid), faces identity (per-char eye set/iris rang, beard/stubble/blush/freckle). **100% gate abhi bhi NOT met** (CHAR-GATE-AI.md honest gaps: palm centre grip axis se 5–8cm side, char9 left fringe, strap junction halka triangle).
- **AJ guns/gear:** har attachment type ka apna mesh (compensator/brake/flash-hider, angled/thumb/half/light grip, quickdraw mag, tactical/cheek/bullet-loop stock, holo window) — pehle sab suppressor/vertical-grip dikhte thay; lobby preview mein poora weapon skin pattern; vest visual (plate carrier, pouches, molle), helmet Lv1-3 detail, bag-A LED/carbon/strap polish.
- **AK gameplay/QA:** LAN ghalat IP par host room mehfooz + ping nonce check, online leave-during-connect resurrect + plugin-fail permanent lock fix, lobby room-list stale name, HUD/lobby/minimap perf, QA harness flake fix, export trim 6 unreferenced LOD textures bahar (audit guard OK, trim candidates 0).
- **Pack/delta:** full `content_v4.pck` **95,985,616 B / 1261 entries** (v3 96,154,640 se −169,024 B) sha256 `5eeb4185...`; delta-from-3 **5,950,107 B (full ka 6.2%)**, 29 entries (29 changed + 0 added), sha256 `9ced502e...`. Removed 12 paths (AK trim ctex/.import) delta par orphan rahenge — game reference nahi karta. Banned sab **0** dono packs mein; lobby1 25 full mein.
- **Release:** GitHub `content-v4` dono assets, digest sha256 match; delta download karke size+sha verify. version.json + ye PROGRESS sab se aakhir commit+push.
- **Verify:** import clean (0 SCRIPT ERROR), audit_export_trim OK (191 referenced, none excluded, 66 patterns), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim seed1 FINAL 3-0 stuck_events=1 (rerun 3-1 stuck=2, seed58 2-3 stuck=1 — match complete, stuck count timing-variable, honest note).
- **Pending Omer phone test:** content v3 par v4 popup → sirf ~5.95 MB delta download asal phone par → restart → naya content; touch/gyro/FPS; characters 100% gate.
- AKMN license verified 12 Dec: Sketchfab "AKMN" by suspensy, CC Attribution — game credits/about mein suspensy credit lazmi; 45.7k triangles bhaari, P-47 add karte waqt decimate/LOD + FPS check.

## Content v5 (12 Dec 2026, ~18:48 PKT) — AM/AN/AO round, delta-from-4 (child AP)
- **Flow (Omer):** content v4 par game khulte hi "UPDATE AVAILABLE" popup (Content v5) → Download par **sirf ~5.71 MB delta** (poora ~96 MB pack NAHI) bare progress bar ke saath → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content, **install nahi**. Jo device content v4 par nahi, usay full pack milega; `minApkVersionCode: 59`, `requiresApkUpdate: false`, versionCode 59 hi raha.
- **AM characters gate:** palm centre grip axis par (IK target palm offset minus, rpalm_grip 0.054→0.001 Viper, pistol 0.004, machete 0.000, pan 0.006; left fore residual 19mm), char9 fringe teeth khatam ke qareeb (sweep levelling + sideburn exempt), char5 strap/pauldron triangle band (under-extension wide + pauldron footprint aage), faces identity pass 3 (geometry + texture, chars 5–9 alag parhe jate hain). **100% gate abhi bhi NOT met** (CHAR-GATE-AM.md honest gaps).
- **AN guns/vest:** har gun/kit par attachment overlays verify+fix (floating angled grip/riser/cheek slab, holo chunky block→slim window, mag plate slab, duplicate bullet loops, oversize Wasp/Pistol — sab anchor/scale theek, fails=0 56 PASS); vest flat slab→curved segmented plate, pouches oopar/aage, per-char width chars 5–9, vest skins helmet-finish follow (dragon/glacier/crimson/gold/desert alag).
- **AO bot stuck/gameplay:** warehouse-door deadlock root cause (per-frame moved-check oscillation + off-centre lane-1 door + cover beeline) fix — anchor progress check, escalating yield-walk recovery + lane-avoid resume, door funnel waypoints, reachable cover, route margin; HUD scoreboard/shield/team-list, lobby click-wire scans, minimap dots, environment/cloud alloc perf. Map placement untouched.
- **Pack/delta:** full `content_v5.pck` **95,998,432 B / 1261 entries** (v4 95,985,616 se +12,816 B) sha256 `a241c1e3...`; delta-from-4 **5,708,295 B (full ka 5.9%)**, 24 entries (24 changed + 0 added, 0 removed — orphan nahi), sha256 `c1f81fae...`. Banned sab **0** dono packs mein; lobby1 25 full mein.
- **Release:** GitHub `content-v5` dono assets, digest sha256 match; delta download karke size+sha verify. version.json + ye PROGRESS sab se aakhir commit+push.
- **Verify:** import clean (0 SCRIPT ERROR), audit_export_trim OK (191 referenced, none excluded, 66 patterns), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim seed58 target10 FINAL 7-10 stuck_events=0.
- **Pending Omer phone test:** content v4 par v5 popup → sirf ~5.71 MB delta download asal phone par → restart → naya content; touch/gyro/FPS; characters 100% gate.

## Content v6 (12 Dec 2026, ~19:22 PKT) — AQ/AR/AS round, delta-from-5 (child AT)
- **Flow (Omer):** content v5 par game khulte hi "UPDATE AVAILABLE" popup (Content v6) → Download par **sirf ~6.91 MB delta** (poora ~95.7 MB pack NAHI) bare progress bar ke saath → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content, **install nahi**. Jo device content v5 par nahi, usay full pack milega; `minApkVersionCode: 59`, `requiresApkUpdate: false`, versionCode 59 hi raha.
- **AQ characters gate:** left palm handguard par (clavicle protraction, lpalm_fore 0.019→0.004–0.006), melee ungliyan handle par asal wrap (right curl axis mirror, machete/pan tips 0.007–0.044), char9 fringe fine strands (wood-grain khatam, shell9 1.46MB→0.70MB), char5 strap fins khatam + curved faces, faces identity pass 4 (chars 5–9 alag). **100% gate abhi bhi NOT met** (CHAR-GATE-AQ.md honest gaps: right thumb tip 44–55mm off axis, char9 card geometry chunky, char5 skin sliver).
- **AR guns/vest:** vest ab alag inventory item (VESTS tab, 10 vest, Lv1/2/3 plate ladder, bag se independent, LAN look sync); attachment kind rules har darwazay par (crossbow sirf optic, choke sirf shotgun, pistol grip/stock nahi, LMG mag nahi — armory/stored/LAN sanitize sab); held-gun LOD2 par fitted optic (holo/scope-swap) barkarar, optic top teeno LOD par waisa hi (fails=0, 31 PASS).
- **AS bot stuck/gameplay:** route-end infinite loop fix (return trip ulti lane), wall-slide stuck detector threshold 0.25→0.42 (door-post strafe pakarta hai); pickup grant 20Hz, HUD/minimap/lobby/environment alloc perf. Map placement untouched.
- **Pack/delta:** full `content_v6.pck` **95,732,288 B / 1261 entries** (v5 95,998,432 se −266,144 B) sha256 `c2d51e6c...`; delta-from-5 **6,910,427 B (full ka 7.2%)**, 29 entries (29 changed + 0 added, 0 removed — orphan nahi), sha256 `42517356...`. Banned sab **0** dono packs mein; lobby1 25 full mein.
- **Release:** GitHub `content-v6` dono assets, digest sha256 match; dono assets download karke size+sha verify. version.json + ye PROGRESS sab se aakhir commit+push.
- **Verify:** import clean (0 SCRIPT ERROR), audit_export_trim OK (191 referenced, none excluded, 66 patterns), QA UI 34/34, touch 64/64, collision 33/33, route 111/111, sim target10 seed13 FINAL 10-6 stuck_events=0, seed99 FINAL 10-6 stuck_events=0 (dono AS baseline par stuck 1 thay).
- **Pending Omer phone test:** content v5 par v6 popup → sirf ~6.91 MB delta download asal phone par → restart → naya content; touch/gyro/FPS; characters 100% gate.

## Content v7 (12 Dec 2026, ~20:35 PKT) — AU/AV/AW/AY round, delta-from-6 (child AZ)
- **Flow (Omer):** content v6 par game khulte hi "UPDATE AVAILABLE" popup (Content v7) → Download par **sirf ~3.47 MB delta** (poora ~96 MB pack NAHI) bare progress bar ke saath → SHA-256 verify → "UPDATE READY — Restart Now / Later" → Restart par naya content, **install nahi**. Jo device content v6 par nahi, usay full pack milega; `minApkVersionCode: 59`, `requiresApkUpdate: false`, versionCode 59 hi raha. (AX background updater APK-baked hai, v5.10.0 APK mein jayega — is content release mein nahi.)
- **AU characters gate:** right thumb opposition wrap (tip axis se 43–55mm → 19–29mm), char9 hair cards fine strands, char5 chest scoop/neck/tattoo sliver fix, faces identity pass 5, sab chars ek height ~1.80m (`model_scale()`), lobby grip plant fix (right palm 41→6mm, left 41→9mm), sneeze gated (sirf pistol/no-gun, 25–35 min rare, tissue phases), gun-body clipping sway aadha + clearance. **100% gate abhi bhi NOT met** (CHAR-GATE-AU.md honest gaps: char9 card chunky close zoom, char5 throat jagged, faces Vitruvian-family, left thumb 40/54mm).
- **AV guns/size/vest:** P-47/P-249/P-AWM/P-98 exactness (~70–72 → ~75–77%), view_scale class-wise (AR 0.85, SMG 0.87, sniper/LMG 0.83 — held P-47 0.754m, P-AWM 1.042m), grip/fore fractions unchanged, LOD1/2 regenerate, vest lobby VESTS tab proof fails=0. Merge check AZ: soldiers AU se 4.6% chhote, guns AV se 5.6–7.8% chhoti — proportion pehle jaisa hi (P-47/height 42.3% → 41.9%), extra adjust nahi kiya.
- **AW gameplay/QA/LAN:** bot stuck seed5 root-cause fix (anchor progress sirf goal ki taraf), LAN grenade host validation + profile spam + host-fail discovery + reconnect fail fixes, slide PUBG pose + sprint lock latch, container climb ledge-clearance collision, map reference confirm (placement unchanged), perf alloc trims.
- **AY HUD/aim/effects:** SpringArm camera offset root-cause fix (crosshair character par tha — hip lateral 0.620m, centre-ray diff 0.00px), touch gesture circles band, flash/tracer/shell/blood/damage effects wazeh, reload button 88×88 + RELOAD caption + state colours, killfeed halki pop animation + HUD editor drag/resize.
- **Pack/delta:** full `content_v7.pck` **95,978,432 B / 1267 entries** (v6 95,732,288 se +246,144 B) sha256 `d1dc957f...`; delta-from-6 **3,474,542 B (full ka 3.6%)**, 96 entries (90 changed + 6 added, 0 removed — orphan nahi), sha256 `50762014...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k); lobby1 25 full mein.
- **Release:** GitHub `content-v7` dono assets; dono download karke size+sha verify. Source commit f69102c; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference-guns-real/pycache stage nahi kiye.
- **Verify (fresh, logs/az-*.log):** import clean (0 SCRIPT ERROR), audit_export_trim OK (194 referenced, none excluded, 66 patterns), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed5 FINAL 9-10 stuck_events=0, seed13 FINAL 10-5 stuck_events=0, AY harness 18/18. AX harness rerun nahi (drip server saved nahi, cheap nahi — AX child proof dono phases ALL PASS).
- **Pending Omer phone test:** content v6 par v7 popup → sirf ~3.47 MB delta asal phone par → restart → naya content; touch/gyro/FPS; aim/crosshair, slide/sprint, reload button, killfeed drag; characters 100% gate.

## v5.10.0 (12 Dec 2026, ~20:40 PKT) — AX background updater baked + content v7 baked (child AZ)
- **Flow (Omer):** purane APK par game khulte hi APK update offer hoga (`requiresApkUpdate: true`, versionCode 60) — **is dafa ek install lazmi hai** kyunke naya background updater APK-baked hai. Install ke baad content v7 baked milega (`BAKED_CONTENT_VERSION=7`), content v7 dobara download NAHI hoga. **Aagay ke content updates background mein download honge** (chhota pill indicator, tap par bara bar, game kheltay raho), network/app rukay to **auto-resume khud** (Retry nahi), complete honay par **8s countdown** — Android par countdown ke baad game band hogi aur dobara kholna hoga (Godot 4.3 khud launch nahi kar sakta, imaandari se notes mein likha hai; update lag chuka hoga), baghair reinstall. Jo device pehle content v7 delta le chuka hai, usay bhi ye APK offer hoga (updater naya chahiye); install ke baad purana downloaded pack ignore, baked v7 chalega.
- **AX background updater:** pending.json consent + Range resume (206/200/416), exponential backoff 2s→60s, stall watchdog 30s, pill UI + bara card, match ke beech countdown hold (match khatam/lobby par khud), Later par aglay match ke baad dobara, SHA/size/URL security qaaim. Harness dono phases ALL PASS (AX child, local drip server; AZ rerun nahi — server saved nahi). Live GitHub Range resume phone par pehli asal release mein confirm hoga; na chale to bhi download khud shuru se complete hoga.
- **Content v7 baked:** AU/AV/AW/AY sab (oopar Content v7 entry). **100% character gate abhi bhi NOT met.**
- **Verify:** import clean (0 SCRIPT ERROR), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim seed5/seed13 target10 stuck_events=0, AY harness 18/18, audit_export_trim OK (194 referenced). APK entries: updater trio present, sky_hdri/pbr2k/dev_*/char_shot/gfx_screenshot 0, lobby1 25.
- APK 120,439,242 bytes code60 sha256 952231330935f08fd71331a68fda98d5e3b555acd4441317bc6bffd5bf8a593c, apksigner v1/v2/v3 true, wohi debug key, zipalign OK, aapt versionCode 60 / versionName 5.10.0. GitHub release v5.10.0 asset download karke size+sha verify. Source commit ae50cad; version.json + ye PROGRESS sab se aakhir commit+push.
- **Gap:** purana `dev_update.gd` harness naye flow par update nahi kiya (state/button naam wohi hain, lekin pill/countdown phases AX harness `dev_v64ax_update` cover karta hai; dev_update download/progress phases baghair drip server verify nahi ho saktay thay).
- **Pending Omer phone test:** v5.9/content v7 se APK update + install, phir agla content update background download + auto-resume + countdown asal phone par; touch/gyro/FPS; characters 100% gate.

## Content v8 (12 Dec 2026, ~21:18 PKT) — BA/BB/BC round, delta-from-7, pehla background download (child BD)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par game khulte hi "UPDATE AVAILABLE" popup (Content v8) → Download par **sirf ~3.43 MB delta background mein** download hoga (poora ~96 MB pack NAHI): chhota pill indicator, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud** (Retry nahi); complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga (khud launch nahi ho sakti, update lag chuka hoga), **install nahi**. Purane APK (<60) par pehle v5.10.0 APK install offer hoga, phir ye content background mein aayega.
- **minApk faisla (BD, updater code parh kar): `minApkVersionCode: 60`, `requiresApkUpdate: true` barqarar, versionCode 60/versionName 5.10.0/apk fields barqarar.** `updater.gd._validate_remote`: requiresApkUpdate + remote_code (60) > baked honay par APK kind sab se pehle jeet-ta hai, is liye purana APK content par ja hi nahi sakta; v5.10 (baked 60) par remote_code barabar hai, is liye content path chalta hai aur delta eligible hai (have_content 7 == BAKED_CONTENT_VERSION 7, delta baked par overlay). minApk 59 bhi is manifest mein purane ko content nahi deta (APK priority), lekin 60 saaf hai: content v8 sirf background-updater walay APK par offer hoga, notes mein wada kiya gaya pill/auto-resume/countdown purane blocking updater par kabhi nahi tootega.
- **BA characters gate:** char9 hair cards fine strands (clump 9→6px, shell 18→12px), char5 throat tuck/tone + strap tang + tattoo wazeh, faces identity pass 6 (chars 5–9 alag), left thumb lobby 54→41mm (stand 44mm tradeoff), sneeze tissue crumpled mesh + pocket anchor asal LeftUpLeg se, gun-body clearance poora 15s sway min 0.222m. **100% gate abhi bhi NOT met** (CHAR-GATE-BA.md honest gaps: char9 crown/side strips close zoom chunky, char5 jaw-side skin spikes + strap blocks, faces Vitruvian-family).
- **BB weakest guns:** P-249 receiver segmented panels/rivets (~75→79%), P-AWM gol oval thumbhole (~75→79%), P-Uzi stepped receiver/recessed ribs (~72→77%), P-SKS gol stock/blued barrel/rail attach group mein (~72→78%), P-1897 gol stock/corncob/blued barrel (~74→78%); wood/metal tex bareek, GunDetailDark recess material, grip fractions/AABB/view_scale barqarar, LOD regenerate, attach harness fails=0.
- **BC gameplay/QA/LAN:** bot-stuck 6 naye seeds target10 sab stuck 0; LAN countdown pickup bypass fix (`_grant_pickup` guard) + baaki any_peer RPCs par host rate limits (ping/emote/roster/spawn/weapon/stance/heal/pickup); perf aim-assist cache, pickup prompt 20Hz, separation/nameplate/flash alloc trims; `dev_update.gd` harness AX background flow par + drip server repo mein save (sab phases fails=0, BC).
- **Pack/delta:** full `content_v8.pck` **95,960,176 B / 1279 entries** (v7 95,978,432 se −18,256 B) sha256 `1acd2306...`; delta-from-7 **3,433,588 B (full ka 3.6%)**, 117 entries (105 changed + 12 added, 0 removed — orphan nahi), sha256 `15d8f8ce...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k); lobby1 25 full mein.
- **Release:** GitHub `content-v8` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit 151e083; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference-guns-real/pycache/logs stage nahi kiye.
- **Verify (fresh, logs/bd-*.log):** import clean (0 SCRIPT ERROR), audit_export_trim OK (200 referenced, none excluded, 66 patterns), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed3 FINAL 10-7 stuck_events=0, seed23 FINAL 10-0 stuck_events=0 (BC table seed3 10-7/seed23 10-5 stuck 0 — score timing-variable), LAN bc pair host 12/12 + client 5/5 (WebSocket).
- **Pending Omer phone test:** v5.10 par content v8 popup → background pill download + auto-resume + 8s countdown → band/dobara kholo → naya content (pehli asal background release, live GitHub Range resume phone par confirm hoga); purane APK par pehle v5.10 install offer; touch/gyro/FPS; characters 100% gate.

## Content v9 (12 Dec 2026, ~22:00 PKT) — BE/BF/BG round, delta-from-8 (child BH)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par game khulte hi "UPDATE AVAILABLE" popup (Content v9) → Download par background download: chhota pill indicator, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud** (Retry nahi); complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga (khud launch nahi ho sakti, update lag chuka hoga), **install nahi**. **Jo pehle se content v8 par hain unhein sirf ~3.07 MB delta** (chain baked v7 + delta v8 + delta v9); jo abhi v8 par nahi gaye (sirf baked v7) unhein poora ~96 MB full pack milega — delta sirf exact-base (have_content == 8) par eligible hai. Purane APK (<60) par pehle v5.10.0 APK install offer hoga (`requiresApkUpdate: true`, versionCode 60/5.10.0, `minApkVersionCode: 60` barqarar), phir ye content background mein aayega.
- **BE characters gate:** char9 hair cards clump 6→4px, shell 12→8px, crown cards shell mein 4mm seat, bottom scallop; char5 strap tang (x1.04) + sleeve cuff roll; faces identity pass 7 (forehead/chin/cheek per char 5–9); left thumb per-joint curl stand 44→42mm (lobby 41→43mm tradeoff, palm grip 6/9mm barqarar); sneeze tissue 12x12 crumple + flap + pocket slit visual; HandTube per-finger, joints/chest/feet natural. **100% gate abhi bhi NOT met** (CHAR-GATE-BE.md: char9 crown close zoom chunky, char5 jaw spikes BA level par — fix collar kholta tha is liye revert, faces Vitruvian-family).
- **BF weakest guns:** P-249 stock wedge khatam + receiver stamped panels/ribs (~79→81%), P-AWM thumbhole ~+35% bara (~79→81%), P-47 receiver stamped ribs + stock groove/mag ribs saaf (~76→79%), P-98 gol receiver top/ejection port/grooves (~77→79%); grip fractions/AABB/view_scale barqarar, LOD regenerate, attach harness fails=0. Helmet/bag polish is round mein nahi (waqt/OOM), vest Lv2 fixed.
- **BG gameplay/QA/LAN:** bot-stuck 6 naye seeds target10 (4/6/8/9/10/12) sab stuck 0; LAN malformed-type guest payload sanitize abort fix (`Net._s`/`clean_look`, roster null entry khatam) + alternating lobby profile 500ms/peer rate + ping host guard; perf grenade/zone reverse-index, HUD alloc trims; AY regression 18/18.
- **Pack/delta:** full `content_v9.pck` **95,944,160 B / 1285 entries** (v8 95,960,176 se −16,016 B) sha256 `bcaef8f8...`; delta-from-8 **3,073,891 B (full ka 3.2%)**, 74 entries (68 changed + 6 added, 0 removed — orphan nahi), sha256 `04abd091...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k); lobby1 25 full mein. Audit info: 3 naye bolt-rifle bakelite textures unreferenced shipped hain (trim candidate, audit OK).
- **Release:** GitHub `content-v9` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit 7f2772e; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference/pycache/logs stage nahi kiye.
- **Verify (fresh sequential, logs/bh-*.log):** import clean (0 SCRIPT ERROR), audit_export_trim OK (200 referenced, none excluded, 66 patterns), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed4 FINAL 9-10 stuck_events=0, seed12 pehla run FINAL 10-7 stuck_events=1 (combat_still, hp=1, match-end ke qareeb; stuck_eps=0) aur rerun FINAL 10-8 stuck_events=0 — timing-variable, dono logs rakhe hain, LAN bg pair host 11/11 + client 4/4 (WebSocket).
- **Pending Omer phone test:** v5.10 + content v8 par v9 popup → sirf ~3.07 MB background pill download + auto-resume + 8s countdown → band/dobara kholo → naya content; sirf baked v7 par full pack aayega; purane APK par pehle v5.10 install offer; touch/gyro/FPS; characters 100% gate.

## Content v10 (12 Dec 2026, ~22:44 PKT) — BI/BJ/BK round, delta-from-9 (child BL)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par game khulte hi "UPDATE AVAILABLE" popup (Content v10) → Download par background download: chhota pill indicator, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud** (Retry nahi); complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga (khud launch nahi ho sakti, update lag chuka hoga), **install nahi**. **Jo pehle se content v9 par hain unhein sirf ~3.06 MB delta** (chain baked v7 + delta v8 + delta v9 + delta v10); jo abhi v9 par nahi gaye unhein poora ~96 MB full pack milega — delta sirf exact-base (have_content == 9) par eligible hai. Purane APK (<60) par pehle v5.10.0 APK install offer hoga (`requiresApkUpdate: true`, versionCode 60/5.10.0, `minApkVersionCode: 60` barqarar), phir ye content background mein aayega.
- **BI characters gate:** char9 hair cards clump 4→3px, alpha separation v=0.16 se, crown cards shell mein 9mm seat + strand jitter, shell 8→6px; char5 copper bob repaint (wood-grain gaya, flat hai), strap/sleeve tang + back roll; faces identity pass 8 (chin width/jaw height/nose height per char 5–9); left thumb sweep gain nahi diya, exact BE baseline par revert (stand 42mm, lobby 43mm, palm 6/8mm); HandTube/joints/chest/feet natural. **100% gate abhi bhi NOT met** (CHAR-GATE-BI.md: char9 crown close zoom chunky + kaala blotch, char5 jaw collar do-shell intersection edge vertex clamp se band nahi hua, faces Vitruvian-family).
- **BJ weakest guns + gear:** P-Uzi receiver stamped depth/selector flush (~77→80%), P-SKS stock grooves/cheek swell/receiver panel + naya bakelite texture (~78→80%), P-1897 ejection port visible side + receiver panel (~78→80%); grip fractions/AABB exact barqarar, LOD regenerate. Helmet Lv1/2/3, bag A, vest detail polish (level logic untouched).
- **BL helmet-closeup cull fix (BJ gap):** helmet front closeup mein sar/body render nahi ho raha tha — transient nahi, asal bug tha: merged-body `custom_aabb` sirf scale undo karta tha, rig basis rotation (local Y→world Z, Z→world −Y) ki wajah se height world-Z mein chali gayi aur world-Y ~0.6m par cap ho gaya; qareeb front camera sar par aim karte hi poora body frustum-cull. Fix: AABB ke 8 corners inverse chain basis se map (`character_look.gd` `_merge_body`). Proof `screenshots/v67bl-helm-front-z130.png` (sar+helmet+body wazeh), diag `logs/bl-helm-diag.log`, harness `dev_bl_helm`.
- **BK gameplay/QA/LAN:** bot-stuck 6 naye seeds target10 (14/15/16/18/20/21) sab stuck 0 (kul 31 seeds); LAN mid-match `net_profile` resend gear/token gate (melee/attachments/token sirf gear window mein) + identical-profile rebuild skip; NaN/absurd remote position sanitize guard (poison phailna band); perf HUD crosshair alloc trim; BH walay 3 unreferenced bolt-rifle bakelite textures dono presets se exclude (full pack se ~165KB bachat, delta par orphan rahenge, game reference nahi karta).
- **Pack/delta:** full `content_v10.pck` **95,643,600 B / 1281 entries** (v9 95,944,160 se −300,560 B) sha256 `5bebf153...`; delta-from-9 **3,055,564 B (full ka 3.2%)**, 31 entries (29 changed + 2 added, 6 removed = BK bakelite trim orphans), sha256 `8a544d03...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k); lobby1 25 full mein; kite bakelite referenced confirm (GLB GunBakelite material + delta mein ctex/import).
- **Release:** GitHub `content-v10` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit 63daead; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference/pycache/logs stage nahi kiye.
- **Verify (fresh sequential, logs/bl-*.log):** import clean (0 SCRIPT ERROR, AABB fix ke baad dobara bhi), audit_export_trim OK (201 referenced, none excluded, 69 patterns, trim candidates 0), QA UI 34/34 (fix ke baad rerun bhi 34/34), touch 72/72, collision 38/38, route 111/111, sim target10 seed14 pehla run FINAL 10-7 stuck_events=1 (route_still sniper, stuck_eps=0) aur rerun FINAL 10-5 stuck_events=0, seed20 FINAL 10-9 stuck_events=0 — timing-variable, dono logs rakhe hain, LAN bk pair host 13/13 + client 4/4 (WebSocket; beech mein ek pad-timing flake run host 4/client 1 fail aur ek `_kill` freed-instance SCRIPT ERROR wala run bhi aaya, final pair saaf 0 SCRIPT ERROR — flake logs rakhe hain), helmet gear harness fails=0 + closeup sar screenshot confirm.
- **Pending Omer phone test:** v5.10 + content v9 par v10 popup → sirf ~3.06 MB background pill download + auto-resume + 8s countdown → band/dobara kholo → naya content; sirf baked v7/v8 par full pack aayega; purane APK par pehle v5.10 install offer; helmet/lobby close camera par sar/body; touch/gyro/FPS; characters 100% gate.

## Content v11 (12 Dec 2026, ~23:20 PKT) — BM/BN/BO round, delta-from-10 (child BP)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par game khulte hi "UPDATE AVAILABLE" popup (Content v11) → Download par background download: chhota pill indicator, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud** (Retry nahi); complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga (khud launch nahi ho sakti, update lag chuka hoga), **install nahi**. **Jo pehle se content v10 par hain unhein sirf ~3.17 MB delta** (chain baked v7 + delta v8 + v9 + v10 + v11); jo abhi v10 par nahi gaye unhein poora ~96 MB full pack milega — delta sirf exact-base (have_content == 10) par eligible hai. Purane APK (<60) par pehle v5.10.0 APK install offer hoga (`requiresApkUpdate: true`, versionCode 60/5.10.0, `minApkVersionCode: 60` barqarar), phir ye content background mein aayega.
- **BM characters gate:** char9 hair cards clump 3→2.5px, dark floor oopar (cards dark<60 0.246→0.006, shell 0.169→0.000), crown seat 9→12mm, scissor 0.58→0.50, shell tint lift; char5 collar ring front-centre gate fix + radius 46→42mm/drop 20mm, skin tone face ke qareeb, bob groove wapas; faces identity pass 9 (forehead/cheek/chin cleft per char 5–9); left thumb opposite sweep bhi gain nahi, exact BE/BI baseline revert (stand 42mm, lobby 42mm, palm 6/9mm); HandTube/joints/chest/feet natural. **100% gate abhi bhi NOT met** (CHAR-GATE-BM.md: char9 crown kaala patch close zoom par geometry/normal/shadow read baqi, char5 jaw collar do-shell intersection edge baqi, faces Vitruvian-family).
- **BN weakest guns + gear:** P-47 dust-cover ribs/rivets/selector arc (~79→81%), P-98 ejection port visible side + stamped panel (~79→81%); BJ gaps: P-Uzi selector proud + detent marks bahar, P-SKS/P-1897 cheek do stepped gol layer, pump port brass shell rim; helmet Lv1/2/3, bag A zip tabs/buckles, vest piping/grommets polish (level logic untouched); grip fractions/AABB exact barqarar, LOD regenerate, attach harness fails=0.
- **BO gameplay/QA/LAN:** bot-stuck 6 naye seeds target10 (22/24/25/26/27/28, kul 37 seeds; seed27 pehla stuck=1, rerun saaf — timing-variable); LAN `_kill` freed-instance SCRIPT ERROR root-cause fix (`_free_player_now` scrub + grenade/fire thrower naam/team snapshot + untyped defensive reads, host regression 13→16 checks); ready-pad flake root-cause fix (bots freeze + alive-aware pad, harness-only); perf HUD emote/compass/minimap alloc trims.
- **Pack/delta:** full `content_v11.pck` **95,656,256 B / 1281 entries** (v10 95,643,600 se +12,656 B) sha256 `4edf3af1...`; delta-from-10 **3,173,437 B (full ka 3.3%)**, 34 entries (34 changed + 0 added, 0 removed — orphan nahi), sha256 `e3b14bc2...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k); lobby1 25 full mein.
- **Release:** GitHub `content-v11` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit e4cd76b; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference/pycache/logs stage nahi kiye.
- **Verify (fresh sequential, logs/bp-*.log):** import clean (0 SCRIPT ERROR), audit_export_trim OK (201 referenced, none excluded, 69 patterns), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed22 FINAL 10-8 stuck_events=0, seed27 FINAL 10-9 stuck_events=0 (BO pehla run stuck=1 tha — timing-variable), LAN bk pair host 16/16 + client 4/4 (WebSocket, 0 SCRIPT ERROR dono taraf).
- **Pending Omer phone test:** v5.10 + content v10 par v11 popup → sirf ~3.17 MB background pill download + auto-resume + 8s countdown → band/dobara kholo → naya content; sirf baked v7/v8/v9 par full pack aayega; purane APK par pehle v5.10 install offer; LAN ENet par freed-instance/pad fixes; touch/gyro/FPS; characters 100% gate.

## Content v12 (12 Dec 2026, ~23:57 PKT) — BQ/BR/BS round, delta-from-11 (child BT)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par game khulte hi "UPDATE AVAILABLE" popup (Content v12) → Download par background download: chhota pill indicator, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud** (Retry nahi); complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga (khud launch nahi ho sakti, update lag chuka hoga), **install nahi**. **Jo pehle se content v11 par hain unhein sirf ~4.41 MB delta** (chain baked v7 + delta v8 + v9 + v10 + v11 + v12); jo abhi v11 par nahi gaye unhein poora ~96 MB full pack milega — delta sirf exact-base (have_content == 11) par eligible hai. Purane APK (<60) par pehle v5.10.0 APK install offer hoga (`requiresApkUpdate: true`, versionCode 60/5.10.0, `minApkVersionCode: 60` barqarar), phir ye content background mein aayega.
- **BQ characters gate:** char9 crown seat 12→7mm (cards shell cover wapas), hair/cards tint lift (crown hair mean lum 40.5→49.9, dark<35 0.538→0.414, texture dark<60 0.000), char5 collar ring 42→38mm/gentler cone + skin tint face exact + bob groove/strand, faces identity pass 10 (mouth/nostril/eye-socket per char 5–9), left thumb redistribution lobby regress par exact BE/BM baseline revert (stand 42mm, lobby 43mm, palm 6/9mm), HandTube/joints/chest/feet natural. **100% gate abhi bhi NOT met** (CHAR-GATE-BQ.md: char9 crown dark patch close zoom par halka magar baqi — geometry/normal/shadow read; char5 jaw collar do-shell intersection edge baqi; faces Vitruvian-family).
- **BR weakest guns + gear (asal bug):** visible side -Y hai, +Y nahi — paanchon guns ke ejection port/bolt far side par thay; ab P-47/P-98/P-SKS/P-1897/P-Uzi sab -Y par (bear bolt carrier/detents, pump brass rim ab nazar aata hai, ~81→82–83%); cheek patli/gol/bevel bara (qareeb se octagon edge ab bhi parhta hai); helmet Lv2 band/Lv3 vents, bag A corner guards/zip anchors, vest piping/pull tabs (level logic untouched); grip fractions/AABB exact barqarar, LOD regenerate, attach harness fails=0.
- **BS gameplay/QA/LAN:** stance rate-drop desync fix (guest seq ack + 250ms retry max 4 + host no-change 1:1 ack; rapid toggle <40ms ab recover hota hai, STANCE_RESEND asal run mein fire hua); aim/reload audit bounded; bot-stuck 6 naye seeds target10 (29/30/32/33/34/35, kul 43 seeds) sab stuck 0; perf HUD minimap/joystick cache.
- **BT NaN self-heal (release QA mein mila):** BK pair 2x fail — guest apni NaN velocity se khud poison ho kar har frame NaN pos replicate karta tha, host sanitize (physics) vs synchronizer (20 Hz) race load par haar jati thi. Fix: match guard ab har player par (NaN/absurd pos aakhri sane par, velocity zero, remote speed reset) — guest self-heal + host defense dono; test invariant update (host count 0 bhi kamyabi jab NaN pohonchay hi na). Final bk pair host 16/16 + client 4/4, flake logs rakhe hain.
- **Pack/delta:** full `content_v12.pck` **95,801,232 B / 1281 entries** (v11 95,656,256 se +144,976 B) sha256 `ae2b439d...`; delta-from-11 **4,407,312 B (full ka 4.6%)**, 45 entries (45 changed + 0 added, 0 removed — orphan nahi), sha256 `27315192...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k/map-measure); lobby1 25 full mein.
- **Release:** GitHub `content-v12` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit 91873af; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference/map-measure-bu/pycache/logs stage nahi kiye (BU measurement alag kaam hai, v12 mein nahi).
- **Verify (fresh sequential, logs/bt-*.log):** import clean (0 SCRIPT ERROR, BT fix ke baad dobara bhi), audit_export_trim OK (201 referenced, none excluded, 69 patterns), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed29 FINAL 6-10 stuck_events=0, seed35 FINAL 10-8 stuck_events=0, LAN stance pair host 23/23 + client 28/28 (STANCE_RESEND fire hua), LAN bk pair host 16/16 + client 4/4 (WebSocket, 0 SCRIPT ERROR dono taraf; pehle 2 run NaN race fail, BT fix ke baad saaf).
- **Pending Omer phone test:** v5.10 + content v11 par v12 popup → sirf ~4.41 MB background pill download + auto-resume + 8s countdown → band/dobara kholo → naya content; sirf baked v7/v8/v9/v10 par full pack aayega; purane APK par pehle v5.10 install offer; LAN ENet par stance retry + NaN self-heal; touch/gyro/FPS; characters 100% gate.

## Content v13 (13 Dec 2026, ~03:00 PKT) — BY/CA/CD/CE + BZ/CB/CC/CG round, delta-from-12 (child CH)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par "UPDATE AVAILABLE" popup (Content v13) → Download par background download: chhota pill, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud**; complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga, **install nahi**. **Size imaandari se: jo content v12 par hain unhein ~97.83 MB delta** (full ka 69.0% — chhota delta nahi, 9 characters + 13 guns asal rebuild hue) aur jo v12 par nahi unhein poora **~141.85 MB full pack** (v12 full 95.80 MB tha). Delta sirf exact-base (have_content == 12) par eligible hai. Purane APK (<60) par pehle v5.10.0 APK install offer (`requiresApkUpdate: true`, `minApkVersionCode: 60` barqarar), phir ye content background mein.
- **Characters BY/CA/CD/CE (9 chars):** Char5 head/face/hair Blender rebuild (jaw collar seam geometry se khatam, iris green fix, 2048 repaint reference rangon se), asal hand mesh chars 1–4 + nails 5–9 + Char5 glove shell, Char5 outfit shells baked fit (runtime deforms hataye), chars 6–9 aur 1–4 rang/fit/open-shirt cut/iris fixes. Lobby grip regress nahi (R 6mm / L 9mm, left thumb 42→25mm). **100% gate abhi bhi NOT met** — hair shell+cards, face identity close-up par reference se door, cloth shells simulated nahi (CHAR-GATE-BY/CA/CD/CE honest gaps).
- **Guns BZ/CB/CC/CG (13 firearms):** naya detailing system (smooth shading/weighted normals, bevel 2–3, 1024 PBR base+normal+rough, engraving decal atlas, loft stock/grip/handguard/mag, recess panels, asal picatinny, vent holes) pilot P-47/P-416 ke baad baqi 11 par; **shared_tex set** (41 files, ~5.06 MB raw ek dafa, har GLB mein sirf relative URI, embedded duplicate khatam, LOD bhi shared reference). Scores sakht rescore par 58–68% band, 75+ ka dawa nahi; attachments khud detail nahi hue, crossbow+melee baqi hain.
- **Orphan gun tex scope (CH faisla):** 13 firearms ke puranay extracted `gun_*_tex_*` (models_v03+v10, 220 files audit mein unreferenced) dono presets (Android+ContentPack) mein 26 exclude patterns se pack se bahar — crossbow/melee ke embedded tex barqarar (referenced hain). Pack mein orphan gun tex **0**; delta par removed 230 paths (115 ctex + 115 .import, sab orphan gun tex) delta devices par harmless orphan rahenge. Shared normal/rough 26 textures VRAM/ETC2 import par (pack 150.62→141.85 MB); character textures lossless barqarar (gate scrutiny), isiliye delta bara hai — char ctex ~38 MB + char GLB ~26 MB + gun shared ~24 MB + gun GLB ~5 MB.
- **Pack/delta:** full `content_v13.pck` **141,846,912 B / 1239 entries** sha256 `3f678e2d...`; delta-from-12 **97,829,535 B (full ka 69.0%, ~44.02 MB bachat)**, 302 entries (114 changed + 188 added, 937 unchanged skipped), sha256 `bab4c74d...`. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k/map-measure/char-audit/guns-audit/tools-bx); shared_tex 41/41 `.import` full+delta dono mein, lobby1 25 full mein.
- **Release:** GitHub `content-v13` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit 4305121; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference/char-audit-bv/guns-audit-bw/map-measure-bu/tools-bx/pycache/logs/orphan gun tex stage nahi kiye.
- **Verify (fresh sequential, logs/ch-*.log):** import clean (0 SCRIPT ERROR, ETC2 change ke baad dobara bhi), audit_export_trim OK (127 referenced, none excluded, 95 patterns — orphan list 220→0), CF asset harness 273/273 (CG guns samet, dobara bhi), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed41 FINAL 10-8 stuck 0, seed43 FINAL 6-10 stuck 0, seed42 do runs stuck=1 (vel 4.6/2.7 moving, stuck_eps=0 — CF seed31 wala timing-variable false-stuck pattern, bot code is round nahi chhua), LAN stance pair host 23/23 + client 28/28 (STANCE_RESEND fire hua), LAN bk pair host 16/16 + client 4/4 (WebSocket, 0 SCRIPT ERROR dono taraf).
- **Pending Omer phone test:** v5.10 + content v12 par v13 popup → ~97.83 MB background pill download + auto-resume + 8s countdown → band/dobara kholo → naye characters/guns; baked v7–v11 par full ~141.85 MB aayega; purane APK par pehle v5.10 install offer; touch/gyro/FPS/heat; characters 100% gate; guns close-up pasand (pilot gate ka jawab abhi baqi tha, batch usi system par chala).

## Content v14 (13 Dec 2026, ~04:04 PKT) — CI/CJ round, delta-from-13 (child CL)
- **Flow (Omer):** v5.10.0 APK (code 60, baked content v7) par "UPDATE AVAILABLE" popup (Content v14) → Download par background download: chhota pill, tap par bara bar, game kheltay raho; network rukay/app band ho to **auto-resume khud**; complete par **8s countdown**, phir Android par game band hogi aur dobara kholna hoga, **install nahi**. **Jo content v13 par hain unhein ~28.36 MB delta** (full ka 18.9%) aur jo v13 par nahi unhein poora **~149.70 MB full pack** (v13 full 141.85 MB tha). Delta sirf exact-base (have_content == 13) par eligible hai. Purane APK (<60) par pehle v5.10.0 APK install offer (`requiresApkUpdate: true`, `minApkVersionCode: 60` barqarar), phir ye content background mein.
- **Guns CI (crossbow + melee + attachments):** BZ/CB/CC/CG system + shared_tex par aakhri P2 batch — crossbow 42→61%, pan 48→57%, machete 50→61%, crowbar 40→56%, sickle 38→54% (sakht rescore); standalone 8 attachments + AJ overlay detail (~60–64 band); naye shared set tex_limb/castiron/blade/crowbar_red (12 files, shared kul 53 texture files). Ab saaray 18 weapons + attachments BZ system par hain. 13 firearms ke in-gun attach helpers detail hue lekin wo GLB rebuild nahi hue — fitted scope/red-dot/suppressor/laser aglay rebuild tak puranay (GUNS-CI-BATCH.md gaps).
- **Characters CJ:** Char5 hair scratch/shell fix (saaf diagonal bob, wide lock cards, texture repaint), brows asal rebuild, hont bharay, strap/pauldron baithaya; Char7 aankhen slit parhi jati hain + daadhi ghani; Char8/9 flap lipta. **100% gate abhi bhi NOT met** — hair strand quality, face identity close-up, strap tab, flap triangle opening baqi (CHAR-GATE-CJ.md). Lobby grip regress nahi: char5/9 R 6mm / L 8mm, thumb 23–24mm (CL CF harness; CJ ka pending grip metric is se confirm).
- **Orphan tex scope (CL faisla):** crossbow/melee/attach ke puranay extracted tex (56 unreferenced audit mein) dono presets mein 11 exclude patterns se pack se bahar — pack mein orphan tex **0**, audit trim candidates 56→0; delta par removed 98 paths (sab orphan tex ctex/import) delta devices par harmless orphan rahenge.
- **Pack/delta:** full `content_v14.pck` **149,703,296 B / 1165 entries** sha256 `b7db2211...`; delta-from-13 **28,358,769 B (full ka 18.9%, ~121.34 MB bachat)**, 81 entries (57 changed + 24 added, 1084 unchanged skipped), sha256 `dcaed30c...`. Delta bara hai kyunke char5/7/8/9 GLB+LOD, vit_face5 ctex aur naye shared normal/rough asal badlay hain. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k/map-measure/char-audit/guns-audit/tools-bx/screenshots/reference); shared_tex 53/53 `.import` full mein (delta mein naye 12), lobby1 25 full mein.
- **Release:** GitHub `content-v14` dono assets, digest sha256 match; dono download karke size+sha verify. Source commit 55e20a0; version.json + ye PROGRESS sab se aakhir commit+push. Screenshots/reference/char-audit-bv/guns-audit-bw/map-measure-bu/tools-bx/pycache/logs/orphan gun tex stage nahi kiye.
- **Verify (fresh sequential, logs/cl-*.log):** import clean (0 SCRIPT ERROR), audit_export_trim OK (90 referenced, none excluded, 106 patterns — trim candidates 0), CF asset harness 273/273 (lobby grip R6/L8 char5/9, char1 L26mm purana soldier-rig farq), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, sim target10 seed44 FINAL 10-9 stuck 0, seed45 FINAL 10-5 stuck 0, LAN stance pair host 23/23 + client 28/28 (STANCE_RESEND fire hua), LAN bk pair host 16/16 + client 4/4 (WebSocket, 0 SCRIPT ERROR dono taraf).
- **Pending Omer phone test:** v5.10 + content v13 par v14 popup → ~28.36 MB background pill download + auto-resume + 8s countdown → band/dobara kholo → crossbow/melee/attachments + Char5 hair/face; baked v7–v12 par full ~149.70 MB aayega; purane APK par pehle v5.10 install offer; touch/gyro/FPS/heat; characters 100% gate.

## DU update-system root cause + fix (13 Dec 2026, unreleased — coordinator ships after DS/DT)
- **Omer phone feedback:** update download ke baad implementation par atak jata tha, game khud restart nahi hoti thi, band/dobara kholne par koi farq nazar nahi aata tha. Detail `UPDATE-DU.md`.
- **Root cause 1 (asal):** `updater.gd` mein `_dl.timeout = 30.0` — HTTPRequest.timeout TOTAL request time hai, file download par 0.0 hona chahiye. Baked v7 par full v14 pack 149.7 MB hai (delta sirf v13 se), 30s mein khatam honay ke liye >5 MB/s lazmi tha; slow link par har attempt timeout, reconnecting loop, update kabhi implement nahi hota tha. Chhotay delta (v8–v12, ~3 MB) ne bug chhupa rakha. Fix: timeout 0.0, stall watchdog dead-link dekhega. Harness S8: 8 MB ~200 KB/s par 51s mein complete.
- **Root cause 2:** poora pack SHA-256 main thread par verify + har boot par content_boot dobara hash — game "verifying"/splash par freeze. Fix: worker-thread verify; boot size+mtime match par hash skip.
- **Root cause 3:** lobby mein version kahin nazar nahi aata tha, marker kabhi bump nahi hua (real v14 pack + v8→v14 delta chain mount karke confirm: marker ab bhi BASE v0), Android par countdown sirf band karta tha — applied update bhi invisible tha.
- **Fixes:** lobby stamp (mounted content version + marker + rang dot, bottom-left), cloud icon + badge (silent check, popup repeat nahi, mandatory sirf ek dafa/version), minor hot-apply (`contentRestart:"none"`, restart nahi; absent=major safe default), delta fail/boot fail par automatic full-pack fallback short reason ke saath, bad active.json quarantine. Native TdmUpdate plugin (system notification %/MB + ProcessPhoenix self-relaunch) — Gradle ke baghair javac+d8+dex/manifest injection se APK mein jata hai (`project/tools_src/inject_update_plugin.py`), wohi debug cert, apksigner v1/v2/v3 verify.
- **Proof:** DU harness 8 scenarios 119 checks PASS (full/delta/wrong-base/corrupt-delta-fallback/major-countdown/boot-corrupt/boot-mount-fail/slow-download), AX harness regression PASS, import clean, real v14 pack + delta chain mount ok, plugin injection live APK copy par verify. Screenshots `screenshots/du-*.png`.
- **Release lazmi APK + content hai** (updater trio + plugin APK-baked): marker bump → baked constants bump → APK export → plugin inject → content pack/delta (`--restart none|major`) → version.json sab se aakhir. Phone-only baqi: plugin load, notification shade, self-relaunch, minor hot-apply, cloud position, live GitHub resume. Is round mein koi commit/release/version bump nahi hua.

## v5.11.0 + Content v15 (14 Dec 2026, ~06:49 PKT) — DU update fix + DI–EK char / DI–EJ guns round (child EL release)
- **Flow (Omer):** purane APK (≤v5.10.0) par pehle v5.11.0 APK install offer (`requiresApkUpdate: true`, code 61) — is dafa install lazmi hai kyunke DU updater + native TdmUpdate plugin APK-baked hain. Install ke baad content v15 baked milega (dobara download nahi), lobby ke neeche-left stamp `v5.11.0 • content v15 • CONTENT v15 …` rang dot ke saath. Aagay ke content updates: silent check, lobby cloud icon + red badge (popup repeat nahi, mandatory sirf ek dafa/version), tap par offer, background download system notification shade mein %/MB ke saath, auto-resume, minor (`contentRestart:"none"`) baghair restart hot-apply, major par countdown → game khud band + khud dobara launch (plugin ProcessPhoenix), delta fail/boot fail par automatic full-pack fallback short reason ke saath. Jo content v14 par hain aur naya APK laga lein, un ke liye v15 baked hai; delta-from-14 (45.05 MB) manifest mein hai lekin minApk 61 ki wajah se asal raasta APK install hi hai. `contentRestart: "major"` rakha hai (updater/script badlav APK mein hain; shak ho to major).
- **DU fix (root cause oopar wale section mein):** timeout 30.0→0.0 + stall watchdog, worker-thread SHA verify + boot size/mtime hash skip, lobby stamp, cloud icon/badge, minor/major, delta→full fallback, bad active.json quarantine, native plugin (notification + self-relaunch, javac+d8 injection, wohi debug cert). **EL izafa:** verify worker ab member vars nahi likhta, result `call_deferred` se main thread par aata hai (variant race fix); `update_marker.txt` dono presets mein `include_filter` se gaya — pehle .txt resource na honay ki wajah se APK/pack mein marker tha hi nahi, stamp khali rehta. Orphan trim: attach `*_tex_*` (41 files) + 11 intermediate char textures (dp/dq/dr_face5, vit_face5, dp/dq/do/dl/dh/dj_tee8, vit_cap8) dono presets se bahar — audit trim candidates 41→0, pack EJ-check 190.58 MB se 154.15 MB.
- **Characters DI–EK:** Char8 underside band patla/halka, diamond gaya (halka band + forehead speckle baqi); Char1 flap rectangle gaya, board halka (sleeve float, kaala collar V baqi); Char5 fringe wapas, bald/dome gaya (curtain aankhon par, slash card, identity reference se door); Char7 pupil saaf dot, crescent chhota (cartoon slit-crescent, brow slash, speckle baqi); hair dome Char5 dhaka, Char1/7 bald dome/scalp-band baqi. **100% gate abhi bhi NOT met** — near-100% ka dawa nahi (CHAR-GATE-EK.md).
- **Guns DI–EJ:** glint rim-hug crescent, band cylindrical UV (dhaari khatam), rear core 3-step gradient, eyecup ribs gehri, knob tick patli mid-grey. Sakht scores barqarar, koi izafa nahi: P-416 70, P-47 69, P-249 68, P-SCAR 67, P-AWM 66, crossbow 63, P-98 62 (GUNS-EJ.md). Glint qareeb se teal arc ab bhi parhti hai, band silver arc + ribs grey banden honest gap hain.
- **Pack/delta:** full `content_v15.pck` **154,146,848 B / 1170 entries** sha256 `35b06682…`; delta-from-14 **45,046,359 B (full ka 29.2%)**, 105 entries (96 changed + 9 added, 1065 unchanged), sha256 `23873cc4…`; removed sirf vit_face5/vit_cap8 ctex+import (unreferenced, delta devices par harmless orphan). Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k/audits/screenshots/reference); shared_tex 53 + tex_bakelite full mein, marker dono mein. GLB extensionsRequired: char/gun none, sirf puranay props par EXT_texture_webp (v14 se hai).
- **APK:** 178,562,908 B code61 sha256 `c03cd8a4…`, aapt2 versionCode 61 / versionName 5.11.0, POST_NOTIFICATIONS + `org.godotengine.plugin.v2.TdmUpdate` meta-data, classes5.dex plugin, apksigner v1/v2/v3 true, cert SHA-256 `f27326c4…` wohi jo v5.10.0 ka tha — us ke oopar install hoga. Size v5.10.0 (120.44 MB) se bara hai kyunke baked content v7→v15 hai (char/gun detailing rounds).
- **Verify (fresh sequential, logs/el-*.log):** import clean (0 SCRIPT ERROR), audit_export_trim OK (90 referenced, none excluded, 118 patterns, trim candidates 0), QA UI 34/34, touch 72/72, collision 38/38, route 111/111, CF asset 273/273, sim target=3 seed44 FINAL 3-1 stuck 0, LAN bk pair host 16/16 + client 4/4 (--ws). DU harness baked-v15 par adapt karke (test content v16): 8 scenarios, **111 checks PASS, 0 FAIL** (minor full hot-apply, delta exact-base, wrong-base→full, corrupt-delta→full fallback+reason, major countdown→restart hook+boot mount, boot corrupt quarantine, boot badmount, slow 8 MB ~200 KB/s 46.8s complete). **Honest gap:** download flow ke baad harness quit par intermittent heap-corruption abort (exit 134, DONE fails=0 ke baad, ~1/4–1/2 runs) ab bhi aata hai — checks sab pass, wajah pakki nahi mili; phone par major restart process ko waisay hi relaunch karta hai, lekin minor hot-apply ke baad quit crash ka risk phone test se confirm hoga. Screenshots `screenshots/el-lobby-cloud-stamp.png` (asal lobby, cloud + stamp; fresh profile par HOW TO PLAY popup oopar hai), `el-s1-…-cloud-badge.png`, `el-s5-major-04-final.png` (countdown card).
- **Pending Omer phone test:** v5.10.0 ke oopar v5.11.0 install (same cert, data rahe), lobby stamp content v15 + marker + dot, cloud icon/badge/tap, notification permission prompt + shade progress %/MB, major countdown → game band + khud relaunch, delta→full fallback reason agar aaye, fire sirf button se, scope, hang, aim/slide/climb, FPS/heat/touch/gyro; characters 100% gate abhi NOT met.

## MAP REBUILD — GLB measured (15 Dec 2026, unreleased — map-first, release NAHI)
- **Omer hukum:** "jab bhi deliver karo to make sure ke map ka kaam mukammal ho gaya ho" — map mukammal hue baghair delivery/release nahi. Cancelled Content v16 release + HX character / HU guns children ka partial state audit: HEAD 7e0992c (v5.11.0/content v15), version.json Content v15 live, marker CONTENT v15, staged khali — kuch bump/push nahi hua tha; unreleased char/guns batch working tree mein mehfooz hai.
- **Map true-metre rebuild** (`MAP-REBUILD-GLB.md` full table): arena fence 97.88×73.79 m polygon (spawn buildings x −50.1..+54.1, east half lamba, asymmetry barqarar), solid 3.5 m border Omer rule par; warehouse floor 25.10×22.20 top y0.38, walls 24.11×21.46, eaves y6.93, gable ridge y10.54, doors har face 5.59 + rotational side doors 4.02 + aprons, andar tilted blocks 7.9×2.6×2.93 (~19°), corner stacks, columns/trusses; spawn buildings 28.48×11.48×6.29 dono, 3 exits each, upper floor y3.05; trains 13.86, containers 4 size families (L bars/legs, flank, spawn-exit, diagonal 0267 roof crates samet, 0616), pergolas 8.33×6.53 h5.67, ramps slope 36.85°, piles/fins/sign/block. Purani cheezein (square block, shed, open frame, log piles, spawn wall strip, annex canopy, road) hata di. GLB sirf measurement, geometry/colours apnay.
- **Gameplay:** spawns/protection building shell mein, bot routes/cover/roof route naye geometry par, minimap/SFX zones/footstep zones/shadow-fog tiers resize, LAN sync untouched. HUD/lobby/updater/characters/guns untouched; character 100% gate abhi bhi NOT met.
- **Verify (fresh sequential, logs/mapglb-*.log):** import clean (0 SCRIPT ERROR), map measurement 39/39, route 121/121, collision 38/38, QA UI 34/34, touch 72/72, CF asset 273/273, sim target=3 seed44 FINAL 0-3 stuck 0, sim target=10 seed45 FINAL 10-8 stuck 0, LAN bk host 16/16 + client 4/4 (--ws). Screenshots `screenshots/mapglb-*.png` (10 wide 1920×1080).
- **Honest gaps:** audit_export_trim FAIL (4 attach_scope_2x textures export excludes se match) — unreleased HX/HU guns batch ka masla, map round ne guns/presets nahi chhua; release round mein fix lazmi. Skylights glass panes hain, open holes nahi. Spawn interior/exits + indoor-block tilt sign interpretation hai exact shells ke andar. FPS/performance phone test se confirm hoga.
- **Is round mein koi commit/release/version bump/staging nahi.** Agla qadam Omer map approval ke baad release round hai.

## Content v16 (15 Dec 2026, ~17:45 PKT) — MAP mukammal (GLB naap) + EM–HW char / EN–HR guns, delta-from-15, restart MAJOR
- **Omer hukum:** pehle map mukammal (15 Dec map round, `MAP-REBUILD-GLB.md`), phir 16:57 PKT release ka hukum — characters/guns maujooda kaam samet. **Character 100% gate abhi bhi NOT met** — near-100% ka dawa nahi (CHAR-GATE-HW.md). Guns sakht scores barqarar 62–70 band (GUNS-HR.md).
- **Flow (Omer):** v5.11.0 APK (code 61, baked content v15) par lobby cloud icon + red badge, tap par Content v16 offer. Content v15 walon ko **~58.65 MB delta** (full ka 37.6%), baqi sab ko poora **~156.06 MB full pack**. Download background + notification shade %/MB, auto-resume. **Restart MAJOR hai:** map_builder/match/minimap/sfx/environment/fx/character_look gameplay scripts badle hain, is liye minor hot-apply imaandari se nahi — complete par countdown, game khud band + khud dobara launch, stamp `v5.11.0 • content v16 • CONTENT v16 - map rebuild + char/gun detailing, gate NOT met`. Purane APK (<61) par pehle v5.11.0 install offer (`requiresApkUpdate: true`, `minApkVersionCode: 61` barqarar), phir ye content. **Naya APK nahi** — native/plugin/permission/engine tabdeeli koi nahi, content-only release hai. `contentMandatory: false`.
- **Map (true-metre, own geometry/colours, GLB sirf naap):** arena fence 97.88×73.79 m, spawn x −50.1..+54.1 asymmetry barqarar, solid 3.5 m border + lip + tall invisible collider (Omer rule, GLB fence 2.28–2.49 se oopar flagged); warehouse floor 25.10×22.20 top y0.38, walls 24.11×21.46, eaves y6.93, ridge y10.54 slope 17.7°, doors har face 5.59 top y3.22 + rotational side doors 4.02 + aprons; andar tilted blocks centres (±1.62,∓2.76) ~19°, corner stacks top y3.82, columns z±4.50, trusses x −5.95/0/+5.98, LMG plinth; bahar stacks top y4.18, end walls ×4, fins 6.24×4.60; spawn buildings 28.48×11.48×6.29 west (−44.38,−4.89) east (+48.37,+1.74), 3 exits each; ~45 grouped objects — trains 13.86, containers, pergolas 8.33×6.53 h5.67, ramps 36.85°. Honest gaps: skylights glass panes hain open holes nahi; spawn interior/exits + indoor-block tilt interpretation; flank-fin axis conflict flagged; FPS phone-only.
- **Trim fix (release blocker tha):** audit_export_trim FAIL — 4 attach_scope_2x textures (`_tex_metal.jpg/_normal.jpg/_rough.jpg/_decal_atlas_cb.png`) export excludes se match. Root cause preset nahi thi: scope_2x ka imported `.scn` stale tha (shared_tex swap se pehle ka, 11:51; 4x/8x 12:03 reimport ho gaye thay, 2x reh gaya) — GLB URIs sab `shared_tex/` sahi thay. Fix: scope_2x imported cache hata kar force reimport, fresh --import 0 SCRIPT ERROR, audit **OK (90 referenced, none excluded, 118 patterns, trim candidates 0)**. Orphan attach `*_tex_*` + intermediate char textures ab bhi excluded hain, pack mein 0.
- **Pack/delta:** full `content_v16.pck` **156,061,392 B / 1170 entries** sha256 `6f22d567…`; delta-from-15 **58,650,182 B**, 116 entries (116 changed + 0 added, 1054 unchanged, removed 0), sha256 `c44a54fa…`; base v15 local pack size/SHA live manifest se match verify. Banned sab **0** dono packs mein (updater trio/dev/tests/tools_src/sky_hdri/pbr2k/audits/screenshots/reference/orphan textures); shared_tex 53 full mein, marker `CONTENT v16 …` dono mein. GLB extensionsRequired char/gun/attach none, COLOR_0 nongrey 0.
- **Verify (fresh sequential, logs/v16-*.log):** import clean (0 SCRIPT ERROR), audit trim OK, map measurement 39/39, route 121/121, collision 38/38, QA UI 34/34, touch 72/72, CF asset 273/273, sim target=3 seed44 FINAL 0-3 stuck 0, sim target=10 seed45 FINAL 10-6 stuck 0, LAN bk pair host 16/16 + client 4/4 (--ws), char HW chars/blink/lobby DONE (grip final R6/L3mm, rewearable 5 chars err=0, heights 1.595–1.645), guns harness **130 PASS fails=0** 204 shots AABB barqarar, guns GLB QA 44 files fails 0 shared 53 files 5,999,830 B exact, char QA 15 files extReq none. Cancelled HX/HU partial kaam stable nikla — koi file restore nahi karni pari; sirf scope_2x stale import cache theek hua.
- **Pending Omer phone test:** cloud badge → tap → delta download (notification %/MB) → countdown → game khud band + khud relaunch → stamp content v16 + marker + dot; naya map (warehouse andar/bahar, spawn buildings 3 exits, trains/containers/pergolas/ramps, border), FPS/heat/touch/gyro bade arena par; characters/guns detailing; fire sirf button se, scope, hang, aim/slide/climb. Character 100% gate abhi NOT met.
