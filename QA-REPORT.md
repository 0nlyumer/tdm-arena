# TDM Arena v0.8.0 — Full QA Audit + Bug Hunt (11 Dec 2026)

Method: new headless harness `project/tests/qa_audit.gd/.tscn`
(`--qa=ui|match|perf|sim|lan-host|lan-client|shots`, exit code = failures,
save file backed up/restored byte-for-byte), Xvfb screenshots at 1280×720,
static consumer audit of every setting, existing test suites.
Note: a parallel v0.8.0 feature agent was editing match/player/hud/weapons/
character files during this audit (pickups, attachments, profile
accumulation); initially-dead Pick-Up settings were wired by that work and
re-verified working in the final state below. One sim run was OOM-killed by
concurrent Godot instances and re-run clean.

## Coverage results

### 1. Screen flows — PASS (32/32 UI checks)
Lobby → mode card (bots/training/LAN) → START → loading → match; bottom nav
(lobby/armory/inventory/friends/profile/settings), back buttons, offline
rooms, login, HUD editor open/close, pause → resume/customize/back-to-lobby,
backpack, results → back-to-lobby. Every visible button on all 8 screens
enumerated: **no dead buttons** (23 lobby, 20 settings, 19 armory, 16
inventory, 7 offline, 3 friends, 3 login, 2 profile). Friends add/dup/empty/
remove, inventory 6 category tabs, armory all 8 weapons + attachment cycle.
Screenshots: `screenshots/qa-*.png` (lobby, profile, settings + 7 tabs,
friends, armory, inventory, offline, login, hud, pause, bag, results).

### 2. Settings — PASS
All 15 checkboxes, 13 option buttons, 21 sliders toggled programmatically;
every change landed in `GS.settings` and **persisted after reload from disk**
(0 mismatches). Graphics tiers verified live (Smooth 0.70/MSAA0, Balanced
0.85/0, HD 1.0/MSAA2, HDR 1.0/MSAA4, Ultra 1.0/MSAA8; render-scale/AA
overrides correctly take precedence over tier). Audio: master 0 → −60 dB,
music mute hits the bus. Pick-Up settings (auto_pickup, style, range,
auto-equip, auto-equip-attachments) verified in-match — see §3.

### 3. Match edge cases — PASS (33/33 checks)
- Suicide (overcooked frag): dies, enemy team +1, respawn 2.5 s full HP,
  stance/ADS reset. Teamkill: **impossible by design** — bullets and frags
  do zero friendly damage (verified); only suicide scoring exists.
- LMG contested (enemy 0.4 m vs teammate 1.8 m, both in radius): nearest
  wins (after fix F3). No pickup during countdown. `auto_pickup=off`
  blocks walk-over; `pickup_range` 2 m blocks / 4 m allows a 3.5 m grab.
- Respawn during countdown: respawns frozen, unfreezes at GO. Damage
  during countdown blocked.
- Prone under low cover: stand blocked; crawl out → stand OK.
- ADS+sprint: sprint cancels ADS, ADS resumes on stop (hold mode).
- Reload interrupt by weapon switch: cancelled, ammo not refilled; full
  reload completes to mag.
- Grenade overcook: explodes in hand, suicide scoring (above).
- Score 39–39 → winning kill → match ends 40–39, results shown, profile
  counted exactly once, no damage after match over, exit-to-lobby clean.
- Meds: bandage not consumed at full HP, +25 heal works.

### 4. Bot sims (3 seeds, target 5) — PASS
Seed 11: **5–2** (31 s), seed 42: **5–4** (29 s), seed 777: **2–5** (22 s).
Still-≥6 s events: 5/1/3 — almost all marksman bots in intentional prone
sniper hold (relocate after 3 shots) or cover-peek; one buzzsaw bot held
the warehouse door 6 s (cover). **Zero boundary rescues, zero teleports**
(big position jumps were all respawns). LMG picked up in 2/3 sims.

### 5. LAN two-instance full match (WebSocket, target 5) — PASS
Host + client both completed **4–5** in ~30 s, roster 8/8 both sides,
score in sync at every sample, client ping 14–17 ms, client walk synced.

### 6. Performance profile (Xvfb software render — draw/node counts valid,
FPS not representative of a phone)
| view | draw calls | primitives | nodes |
|---|---|---|---|
| spawn hut | 2,336 | 864k | 2,561 |
| lane mid | 1,473 | 601k | 2,668 |
| warehouse in | 1,529 | 575k | 2,706 |
| overview | 2,319 | 708k | 2,684 |
| flank lane | 1,708 | 662k | 2,693 |
Texture memory 93 MB, buffer 36 MB. Match subtree census: 1,261
MeshInstance3D, 532 Node3D, 251 CollisionShape3D, 243 StaticBody3D,
56 Label3D, 40 CPUParticles3D. Physics process sampled 3–66 ms/frame
under software rendering (render-bound, not a clean physics measure).

## Bugs found and FIXED (this audit)
- **F1 (High, UI)** Offline-room screen: LAN + online-code sections were
  taller than the panel — CREATE ONLINE ROOM / JOIN BY CODE rendered at
  y≈683–731, **below the 720 px screen, unreachable**. Body now scrolls.
  (`lobby.gd`)
- **F2 (High, UI)** Inventory: 6th category tab (BEARD, added this round)
  pushed tabs and the EQUIP/UNEQUIP row off the right edge (x to 1332).
  Tab width 148→124, font 17→15. (`lobby.gd`)
- **F3 (Med, gameplay)** Contested pickup went to first player in roster
  order (team 0 bias), not the nearest. Now nearest candidate wins;
  also LMG no longer re-grabbed at full belt (wasted respawn). (`match.gd`)
- **F4 (Med)** `_end_match` had no re-entry guard — simultaneous final
  kills re-showed results/re-RPC'd. Guarded. (`match.gd`)
- **F5 (Med)** `show_results` freed `_end_label` with the rows (later
  `show_end` dereferenced a freed label) and queue_free-only clearing
  duplicated rows on same-frame re-show. Both fixed. (`hud.gd`)
- **F6 (Med, gameplay)** Could fire the gun while a frag was cooking in
  hand; switching weapons left the cook running. Shooting blocked while
  cooking; switch cancels cook. (`player.gd`)
- **F7 (Med, gameplay)** Dying during grenade throw wind-up ate the frag
  (consumed, never spawned). Pin is out — it now drops/spawns anyway.
  (`player.gd`)
- **F8 (Low, UI)** Empty player name left lobby header/nameplate blank;
  unbounded name length overflowed. `max_length=16`, display falls back
  to "Player". (`lobby.gd`)
- **F9 (Low, UI)** Profile Win % showed 800% on inconsistent saves
  (wins > matches); win/headshot/accuracy % now clamped to 100.
  (`lobby.gd`)
- **F10 (Low)** Updater: double-tapping Update spawned parallel APK
  downloads. Buttons lock + "Downloading…" state. (`updater.gd`)
- **F11 (Low)** Sim overview camera `look_at` before `add_child` errored
  and left the camera unrotated. (`match.gd`)
- **F12 (Low, copy)** Stale "next update" labels for attachments/pick-up
  settings that now work in-match. (`lobby.gd`, `hud.gd`)

## Remaining / bigger (not fixed here)
- **R1 (High, perf)** Draw calls 1.5k–2.3k and 0.58–0.86M primitives per
  view are far above the v0.6.0 claim (~300 overview) — character/gun
  attachment parts and props have re-inflated it. Real-phone FPS is the
  risk; needs device profiling, then culling/LOD/part-merging. Smooth
  tier (0.70 scale) mitigates fill rate, not draw calls.
- **R2 (Med, LAN)** Backpack meds heal locally only; in LAN the host's
  health sync overwrites them (no heal RPC yet — known hook in hud.gd).
- **R3 (Design confirm)** No friendly fire at all (teamkill impossible);
  pause does not pause bots (labelled "online style" in UI). Confirm both
  are intended for Omer.
- **R4 (Release steps)** Updater still reports local v0.7.0/code 7 — bump
  with the v0.8.0 release. Online room-code (GD-Sync key) and Google
  sign-in still await Omer's setup; UI states this honestly.
- **R5 (Low)** Sniper bots can sit prone ≥6 s at spawn-side spots before
  relocating (by design, but reads as "stuck" to a player watching).

## Final verification
- `--import` clean (exit 0).
- `collision_damage_test`: **33/33 PASS**. `account_test`: 25 PASS, 0 FAIL.
- QA harness: UI 32/32, match 33/33, LAN host+client 4/4 each.
- Main sim: `[SIM] FINAL score=3-5` (target 5).
- Logs: `logs/qa-*.log`. No commit/push/PROGRESS edit made.
