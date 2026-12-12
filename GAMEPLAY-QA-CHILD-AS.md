# TDM Arena child AS — gameplay/map/lobby/HUD/bot/perf bugs, QA sim target10 (12 Dec 2026)

Scope: content v5 ke baad gameplay, map, lobby, HUD, bot, perf bugs +
QA. **No commit, no version bump.** Parallel AQ (chars) / AR (guns)
files untouched — player.gd mein sirf bot sections (AQ hand hunk
alag hai). Map placement/geometry bilkul untouched.

## Baseline sim target10 (fix se pehle, logs/as-sim-*-before.log)

- seed7 FINAL 10-7 stuck 0 · seed123 FINAL 7-10 stuck 0
- **seed13 stuck 1:** Raptor (-10,1) warehouse west door post par
  combat strafe, vel 1.2, tgt 13.8 m, 6 s+ still (combat_still).
- **seed99 stuck 1:** Shaheen (-31,12) route 14/15, wp (-32,12),
  vel 0.0, 6 s+ still (route_still), stuck_eps 0.

## Bot bug 1 — route-end infinite loop (seed99)

Route khatam honay par bot enemy spawn exit par hota hai, lekin
`bot_new_route(self)` fresh spawn-frame route deta tha (pehla
waypoint apnay spawn par). player.gd pass-by (next waypoint closer
to advance) bot ko wapas aakhri waypoint par le aata tha, accept,
naya route, wohi loop — bot enemy spawn wall par khara rehta tha.
Stuck detector bhi khamosh tha kyunke accept-frame par move_dir
zero hota hai aur chhoti harkat anchor reset kar deti thi.

Fix: route-end call `bot_new_route(self, true)`; match.gd resume
par bot apni lane ke aakhri point se 4.5 m ke andar ho to wohi
lane **ulti (return trip)** milti hai — doosri lane ulti karne se
pehla waypoint map ke paar hota. Bark bhi "Falling back …!"
avoid_lane se return trip aagay hai (wapas ka rasta yehi hai).
Respawn/rematch/new-bot full route waisa hi hai.

## Bot bug 2 — wall-slide stuck detector miss (seed13)

Door post par combat strafe: asal vel 1.2, intended ~3.4, ratio
0.35. Per-frame progress threshold 0.25 tha, is liye ye
"movement" gin kar `_bot_stuck_t` reset ho jata tha; AO anchor bhi
nahi pakarta tha kyunke wall ke saath oscillation 0.7 m cross kar
jati thi. Threshold **0.42** kiya — ground accel rate 20/s hai,
strafe-flip transient <0.2 s, recovery 1.2 s par hai, is liye
normal strafe/advance false-positive nahi deta. Recovery wohi AO
yield-walk + strafe flip hai.

## Perf / HUD / lobby / map bugs

1. **Pickup grant scan (match.gd):** har frame 5 pickup × 8 player
   `distance_to` + settings lookups + `duplicate()`. Ab 20 Hz
   (walk-over grant zyada se zyada 50 ms late); bob/rotation aur
   manual prompt per-frame hi hain.
2. **Team-list string (match.gd):** har 0.5 s string banti thi jo
   hud `set_team_list` istemal hi nahi karta (players se khud
   refresh, apna 0.25 s timer bhi). String + dohra refresh hataye;
   LAN host state sync waisa hi.
3. **Damage numbers (match.gd):** `duplicate()` har frame, khali
   list par bhi (default off). Early-out + reverse iterate.
4. **Barks (match.gd):** har 0.25 s poll har bot par naya dict;
   prev dict mutate.
5. **Bot grenade check (player.gd):** grouped/teammate scan
   (8 `distance_to`) har physics frame har bot par, jabke throw
   chance per-second hai. 12 Hz poll, chance interval se scale —
   rate waisa.
6. **Bot array literals (player.gd):** `_bot_is_sniper()` aur burst
   weapon lists har call allocate karte thay (physics frame mein
   bot ke ~5 jagah). Direct comparisons.
7. **HUD emote kill poll (hud.gd):** har frame 8 player + dict
   write. 5 Hz — chance per-kill aik hi dafa evaluate hota hai
   (seen update ho jata hai), emote zyada se zyada 0.2 s late.
   Active emote advance per-frame hi hai.
8. **HUD team list (hud.gd):** har 0.25 s 4 naye dict + lightened
   colour + deep-compare. Rows mutate, dirty field se.
9. **Minimap icons (minimap.gd):** 17 yard icons har 20 Hz redraw
   par PackedVector2Array + corner literal allocate karte thay.
   Const ICONS table + size-keyed poly cache (boundary wala hi
   pattern), placement exact waisa. Door gaps bhi const.
10. **Environment poll (environment_setup.gd):** `_settings()`
    har frame (watchdog) `get_node_or_null("/root/GS")` lookup
    karta tha — node cache. AO decor cache ke bawajood size check
    ke liye har 0.4 s poll 3 group arrays allocate hotay thay —
    ab `get_node_count_in_group` pehle, array sirf change par.
    Dust `amount_ratio` array literal + bina-change set bhi gaya.
11. **Lobby swatches (lobby.gd):** lobby screen har show par
    9 button + 27 stylebox dobara bante thay; selected na badla
    ho to row waisi hi rehti hai.
12. **Lobby friend label (lobby.gd):** roster change par label
    bina text-change relayout hota tha; string guard.

Map placement/geometry untouched (route test se verify neeche).

## QA / sim (logs/as-*.log)

- Import clean, 0 SCRIPT ERROR (`as-import2.log`; pehli koshish
  parallel AQ ke mid-edit parse error se poison hui, rerun saaf).
- QA UI **34/34**, QA match **34/34**, touch **64/64**,
  route **111/111**, collision **33/33**.
- Sim target10 fix ke baad: seed13 **10-8 stuck 0** (pehle 10-7
  stuck 1), seed99 **8-10 stuck 0** (pehle 10-7 stuck 1),
  seed7 10-8 stuck 0, seed123 10-7 stuck 0. Chaaron seeds par
  stuck_events=0; seed13 par 1 hold_event (by-design hold).
  Timing-variable hai, lekin dono baseline stuck wale seeds saaf.

## Files changed (mine)

`project/scripts/match.gd`, `player.gd` (bot sections sirf),
`hud.gd`, `lobby.gd`, `minimap.gd`, `environment_setup.gd`,
ye doc. No commit.
Phone test baqi: return-trip bot feel asal match mein, door-post
yield, pickup 50 ms grant, touch/gyro/FPS.
