# TDM Arena child AW — gameplay/bot/perf QA, LAN audit (12 Dec 2026)

Scope: content v6 ke baad wider bot-stuck sweep, per-frame alloc
audit, LAN/online edge-bug audit. **No commit, no version bump.**
Map placement/geometry, HUD layout/buttons, balance numbers,
character/gun assets untouched. AU/AV parallel thay — un ki files
(dev_v64au_*, character_look, gun glb, hair textures) meri nahi.

## Bot-stuck sweep — 6 naye seeds, sab saaf

Pehle target10 covered: seed 1/48/58 (AO), 7/13/99/123 (AS).
AW naye seeds (logs/aw-sim-seed*-t10.log), fix se PEHLE baseline:

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 2 | 10-1 | 27s | 0 | 0 |
| 5 | 10-4 | 32s | **1** | 0 |
| 11 | 10-4 | 28s | 0 | 1 |
| 17 | 10-8 | 43s | 0 | 0 |
| 42 | 10-7 | 43s | 0 | 0 |
| 77 | 10-5 | 42s | 0 | 1 |

**Seed5 naya stuck mila:** Cobra (10,0,-2) warehouse east wall
par, wp (8,0,0) door funnel, hp12, vel 2.7, route_still 6 s+,
stuck_eps 0. Root cause: wall ke saath oscillation 0.7 m anchor
baar baar cross kar ke AO anchor timer reset kar deti thi —
displacement tha, waypoint ki taraf progress nahi. Fix
(player.gd anchor): route/retreat mein anchor reset sirf tab jab
goal (waypoint/cover) se faasla >=0.25 m kam ho; hil raha hai
magar goal ki taraf nahi to anchor aage barhta hai, timer chalta
rehta hai, 1.6 s par yield recovery. Combat (target hai) mein
strafe jaiz hai, wahan displacement-only purana rule. Threshold
fudge nahi, progress ki definition theek ki.
Fix ke baad: seed5 **10-7 stuck 0** (aw-sim-seed5-after.log),
seed13 spot **7-10 stuck 0**. Timing-variable hai, phone par
asal match feel abhi bhi pending hai.

## LAN bug 1 — grenade RPCs par host validation bilkul nahi thi

`net_grenade(origin, dir, fuse)` host par bina kisi check ke
grenade spawn karta tha: origin kahin bhi (map ke paar), dir
kitna bhi bara (vel = dir*17, railgun frag), fuse 0/negative
(instant burst kisi ke pairon par), aur host puppet ka
`grenades` count (pickup/respawn ledger maujood tha) kabhi spend
nahi hota tha — infinite grenades. `net_explode_in_hand` bhi
count/rate bina suicide-burst spam deta tha. Baaki RPCs
(shoot/stance/aim/reload/emote) pehle se host-validated thay;
grenade reh gaya tha.

Fix (match.gd): `_net_grenade_spend` shared gate — alive ya
death ke 1.2 s andar (dead-man's frag: wind-up mein pin out tha,
death stamp `_died_at_ms` kill path par), ledger count > 0 spend,
250 ms rate, countdown/match_over/frozen reject, spawn protection
khatam. `net_grenade` par legit bounds: finite vec/fuse, dir
length 0.2–1.25 (legit 0.29 underhand – 1.18 full overhand),
fuse 0.05–2.2 (legit 0.08–1.94), origin eye se ≤5 m
(NET_ORIGIN_MAX_DIST, shot wala hi bound/puppet-lag reasoning).
Reject `GRENADE_REJECT` log + `net_grenade_rejects` counter.
QA harness `_run_lan` mein client cheat probe (teleport origin +
0 fuse + 9x dir) aur host check rejects>=3 add kiya.

## LAN bug 2 — profile RPC spam amplification

`net_profile` har call par look rebuild + stats broadcast karta
tha, rate limit nahi. Legit send roster build par aik dafa hai.
1 s/peer limit (reconnect = naya peer id, rematch roster minutes
baad — legit loss nahi). Lobby side `net_lobby_profile`:
identical entry dobara aaye to poora roster broadcast nahi
(dedupe; asal tabdeeli waisi hi broadcast hoti hai — rate limit
is liye nahi lagaya ke guest ka sig-cache dropped update ko
dobara kabhi nahi bhejta).

## LAN bug 3 — host fail par room list jam

`host_game` pehle `stop_discovery()` karta hai; `create_server`
fail ho to offline screen par rehte hue discovery band rehti thi,
room list refresh dabane tak jam. Fail par `start_discovery()`
wapas.

## LAN bug 4 — reconnect create_client fail par hamesha atka

`_process` reconnect timer `join_game` ka return ignore karta
tha; create_client fail ho to `connection_failed` signal nahi
aata, `_reconnecting_active` hamesha true, na retry na
reconnect_failed. Fail ab `_maybe_reconnect()` queue mein jata
hai (3 tries wali hi hadd).

Online (online.gd): GD-Sync stub disabled hai (plugin/key nahi),
audit mein sirf stub-level notes mile (leave par double
room_left, joined ke baad _pending_code clear nahi) — plugin ke
baghair verify nahi ho sakta, is liye chhua nahi. ENet VM par
untestable hai; LAN proof WebSocket pair se hai.

## Perf — per-frame alloc / hot path cheap wins

1. **Grenades (match.gd):** `_update_grenades` khali list par bhi
   har substep (≤6/frame) `duplicate()` karta tha; zones wala
   2 duplicate/frame khali par bhi. Dono early-out.
2. **Respawn label (match.gd):** dead window mein string +
   relayout har frame; ab sirf tenth-of-second badle par.
3. HUD perf hunks pehle kiye thay, phir AY overlap rokne ke liye
   hud.gd poora revert kar diya (Omer feedback add 19:43) — HUD
   ab AY ka hai, AW ne hud.gd nahi chhua final state mein.
4. **SFX pending (sfx.gd):** khali queue par bhi har frame
   `duplicate()`; guard.
8. **FX pools (fx_effects.gd):** pool array literal har active
   frame; teeno pools seedhe tick.
9. **Environment decor (environment_setup.gd):** group array
   literal har 0.4 s poll; const.

HUD layout/buttons placement bilkul waisi hi; koi visual change
nahi, screenshot nahi liya.


## Omer feedback add (19:43) — points 8/9/12

### 8. Slide + sprint (player.gd, HUD AY ka)
- **Sprint lock latch:** joystick full push (touch_move.y < -0.97)
  par `_sprint_lock` lag jata hai; thumb relax (-0.7) par bhi
  poori sprint speed 6.2 m/s (analog magnitude speed nahi kaatti);
  aadha se neeche pull (-0.55 se oopar) ya release par unlock.
  Normal push analog walk/run (0.6 push = 2.82 m/s measured).
- **Slide pose PUBG:** smoothstep-eased weight (enter 6/s, exit
  4.5/s), hips -0.36 gehre, torso lean-back 0.74 rad + twist,
  dono legs AAGE IK (lead 0.95 extended, trail 0.42 bent aage —
  pehle trail peeche tuck tha).
- **Crouch at max speed = slide:** pehle se tha (press_crouch
  h_speed>=4.4), harness se verify.
- Touch harness naye 8 cases (72 total): normal push 2.82 no
  sprint, full push 6.20 sprint, relax lock 6.20, pull-back
  unlock, crouch@sprint slide count+1, pose w=1.00, exit stand.
  **72/72** (aw-touch5.log).

### 9. Container climb collision (player.gd vault arc)
Root cause: vault/climb scripted arc capsule disabled ke saath
lerp karta tha; feet roof (2.6) se neeche hotay thay jab xz
container wall cross kar chuka hota tha — body container ke
andar se guzarti thi. Fix: ledge-clearance floor — edge crossing
fraction (`_vault_edge_t`, probe overshoot + capsule ke liye
0.45 m pehle) se pehle feet top_y+0.04 par, phir landing settle;
climb aur vault-over dono. Collision suite naye 5 cases:
crate->indoor-container roof climb min_inside_y=2.62 (roof 2.6),
land roof par; west L ramp drive max_y=2.69, bar footprint andar
min_y=2.63. **38/38** (aw-collision2.log). Saath mein
`_bot_perceive` match_ref null guard (test mein crash mila).

### 12. Map reference confirm
Reference (1000282371_1_0mru.jpg) vs top-down
(screenshots/aw-map-topdown.png, side-by-side
aw-map-reference-compare.png): warehouse centre + skylight,
2 indoor containers (roof ke neeche), NW pergola + crates,
NW square block, west L cluster + ramp + angled block, west log
pile + diagonal carriage, diagonal container south, east
diagonal train, NE shed, east L cluster + ramp, SE single
container + ramp, SE pergola, south log pile, east open-top
square frame, dono spawn compounds, boundary shape — sab
placement/count reference jaisay. **Koi placement change nahi
kiya.** Honest farq (colours/design hamaray, Omer rule):
skylight panels neelay (ref dark grid), east spawn blocks ref
se baray flat-roof, bahar trees/poles extra (ref greybox mein
nahi), west canopy slabs baray. Ye sab pehle ke locked design
faislay hain, mismatch nahi. Aik asal farq: ref mein south log
pile boundary notch se bahar nikla hai, hamara fence ke andar
hai — child M locked placement hai, AW ne nahi badla; Omer
chahe to alag faisla.

## QA / sim (logs/aw-*.log)

- QA UI **34/34**, 0 SCRIPT ERROR (aw-qa-ui2.log; pehli import
  koshish AU mid-edit dev script se poison thi).
- Touch **72/72** (64 purane + 8 AW sprint/slide, aw-touch5.log).
- Route **111/111** (aw-route3.log), collision **38/38**
  (33 + 5 climb/ramp, aw-collision2.log).
- Sim target10: upar table; seed5 fix ke baad stuck 0, seed13
  stuck 0.
- LAN WebSocket grenade pair (v09 naya mode): host **12/12**,
  client **6/6** — cheat origin/fuse/dir teeno reject, legit
  throw accept ledger 2->1, spam ledger 1->0 baaki 4 reject
  (aw-lan-grenade-*.log). qa_audit wala lan pair connect nahi
  hua (AK wala hi harness timing masla, v09 pair proven route
  hai). ENet VM par untestable.
- Map topdown + compare: screenshots/aw-map-topdown.png,
  aw-map-reference-compare.png.

## Files changed (mine)

`project/scripts/match.gd`, `net.gd`, `player.gd` (slide/sprint/climb/bot-guard hunks), `sfx.gd`,
`fx_effects.gd`, `environment_setup.gd`,
`project/tests/qa_audit.gd` (grenade probe),
`lan_v09_test.gd` (grenade mode), `v23_touch_test.gd`,
`collision_damage_test.gd`, ye doc. player.gd/fx_effects.gd mein
AY ke hunks bhi hain (camera/effects), hud.gd poora AY ka hai.
No commit.
Phone test baqi: touch/gyro/FPS/heat, grenade feel LAN par,
bot return-trip feel — kuch bhi phone-proven claim nahi.
