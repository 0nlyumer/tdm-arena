# TDM Arena child AO — bot stuck investigation, HUD/lobby/map/perf QA (12 Dec 2026)

Scope: content v4 ke baad bot stuck seed-sim investigation + fix,
HUD/lobby/map/perf bugs, QA. **No commit, no version bump.** Parallel
char/gun files untouched (player.gd mein sirf bot sections; un ke
hand-align hunks alag hain).

## Stuck investigation — asal wajah mili

Baseline target3 sims zyadatar stuck 0 thay (seed1/2/3/48 = 0,
seed58 = 1 hold), is liye lamba sim chalaya: **seed58 target10
stuck_events=6** (`logs/ao-sim-seed58-t10-before.log`). Saaray
events warehouse doors par thay:

- Falcon + Jawan dono **(-10,1)** west door par, wp (-6,0),
  vel 2.9–4.0 ke saath net-still 6+ s, route baar baar 1/10 reset.
- Falcon east door andar **(9,2)** wp (11,-1): resume-route
  nearest-waypoint seedhi line wall ke paar bhejta tha.

Root causes (teenon mil kar deadlock loop banate thay):

1. **Per-frame moved-check oscillation ko movement ginata tha:**
   body separation pushes har frame hilatay thay, net zero, lekin
   `_bot_stuck_t` reset ho jata tha. Recovery kabhi time par nahi,
   aur jab hoti thi to sidestep + resume route dono stuck
   teammates ko **wohi lane/waypoint** wapas de deti thi.
2. **Lane-1 door crossing off-centre:** [-12,0.6]->[-6,0] segment
   west door (gap z -1.2..1.2, post inner |z|=1.11) ko z=0.875 par
   cross karta tha — combat drift ke baad bot post/wall edge par.
3. **Cover point beeline:** `bot_cover_point` sirf target-LOS check
   karta tha; container/wall ke paar wala point milne par bot side
   par push karta rehta tha (centre Baaz, pehle fix ke baad bacha
   hua 1 event). At-cover stuck par route reset bhi ghalat tha —
   combat branch route use nahi karta, cover_pos reset hokar wohi
   point re-pick hota tha.

## Fixes (bot)

1. **Anchor progress check (player.gd):** intent hai, at-cover/
   prone-hold nahi, phir bhi 1.6 s mein net 0.7 m nahi hila to
   asal stuck — chahe har frame kuch hil raha ho. Open-fight
   strafe/advance displacement foran cross karke anchor reset
   karta hai, false-positive nahi. Purana per-frame jump/vault
   check waisa hi hai, us ki 1.2 s recovery ab nayi recovery hai.
2. **Escalating recovery `_bot_stuck_recover`:** episode 1 =
   blocker se door + peeche **yield-walk** (0.55–0.95 s stagger,
   asal walk, separation nudge nahi; fire jaari rehta hai),
   strafe/peek side flip. Episode 2+ (12 s cluster) = resume
   route lekin **current lane avoid** (`bot_new_route(avoid_lane)`).
   At cover par sirf peek-side flip + hide khatam.
3. **Lane-1 door funnel (match.gd):** [-10.5,0],[-8,0] aur
   [8,0],[10.5,0] waypoints — door centre se guzro, resume-route
   andar walay bot ko bhi funnel point deta hai. Map
   placement/geometry untouched.
4. **Reachable cover (match.gd):** cover point bot ki seedhi line
   mein LOS-clear bhi ho (smoke ignore — walking nahi rokta);
   retreat nearest-cover bhi reachable prefer, fallback purana.
5. **Route margin:** route-test jitter sample ne pakra ke
   [-27,1.6]->[-22,2.0] jitter par log-pile corner clip karta tha
   (sphere z 2.54 vs pile z>=2.5). Waypoint z 2.0->1.8 (roof
   route bhi), route wapas **111/111**.
6. **QA detail (qa_audit.gd):** STUCK/HOLD line mein ab
   at_cover/cover/hide/peek/retreat/hold/yield timers, stuck_eps,
   ammo, floor — sample instant par tgt=none honay se asal wajah
   ab chhupti nahi.

## HUD / lobby / map / perf bugs

1. **HUD scoreboard (hud.gd):** khula scoreboard har 0.3 s poora
   tree (~50 label) dobara banata tha chahe kuch badla ho ya na.
   Ab sig (score + K/D/A/alive) badle tab hi rebuild; rematch par
   sig reset.
2. **HUD shield pill (hud.gd):** 1-decimal label har frame
   relayout tha (AK respawn-label wala hi bug). String guard,
   60->10 Hz.
3. **HUD team list (hud.gd):** hp float regen se har 0.25 s
   redraw hota tha; bar/HP int hi dikhta hai — hp ceil quantize.
4. **Lobby click-wire scans (lobby.gd):** `_refresh_friends` /
   `_refresh_inventory` (dono paths) `_wire_clicks(self)` se poora
   lobby tree scan karte thay — friends mein to rows banne se
   **pehle** (purani rows wire, nayi nahi). Saari rebuilt buttons
   no_click + apna sound rakhti hain, static _ready mein wired —
   teenon scans hataye. Room-list scoped wire (AK) waisa hi.
5. **Minimap shot dots (minimap.gd):** auto-fire har shot par naya
   dot (4 enemy x ~14 = 56 dots/draw). Qareebi taaza dot refresh,
   cap 24.
6. **Environment decor poll (environment_setup.gd):** har 0.4 s
   3 group arrays allocate + har node par visible set. Arrays
   cache (size badle to refresh — map detail baad mein banta hai),
   visible sirf change par, freed-node guard.
7. **Cloud drift (cloud_drift.gd):** `get_children()` har frame
   allocate tha; _ready mein cache.

Map placement/geometry bilkul untouched (route test se verify).

## QA / sim (logs/ao-*.log)

- Import clean, 0 SCRIPT ERROR (`ao-import.log`).
- QA UI **34/34**, QA match **34/34**, touch **64/64**,
  route **111/111** (pehli koshish 110/111 — upar margin fix),
  collision **33/33**.
- Sim seed58 target10: **stuck 6 -> 1 -> 0** (pehla fix round
  1 event centre cover-beeline, reachable-cover ke baad 0,
  FINAL 2-10 t=25s).
- Sim seed1 target10 **stuck 0** (10-5 t=50s), seed48 target10
  **stuck 0** (4-10 t=33s); target3 seed1 **stuck 0** (3-0),
  seed58 **stuck 0** (0-3). Timing-variable hai, lekin pehle
  wala seed58 doorway deadlock teeno target10 seeds mein gaya.
- Phone test baqi: doorway yield feel asal match mein, scoreboard
  khula rakh kar FPS, touch/gyro/FPS.

## Files changed (mine)

`project/scripts/player.gd` (bot sections sirf), `match.gd`,
`hud.gd`, `lobby.gd`, `minimap.gd`, `environment_setup.gd`,
`cloud_drift.gd`, `project/tests/qa_audit.gd`, ye doc. No commit.
