# TDM Arena child BS — gameplay/perf/QA, LAN stance desync (12 Dec 2026)

Scope: bot seeds sweep target10, BO gap wala stance rate-drop
desync fix, baaki guest-sync audit, perf, QA
UI34/touch72/collision38/route111 regression.
**No commit/push/release/version.** Live Content v11 (v5.10 APK),
phone test pending — kuch bhi phone-proven claim nahi. Map
placement exact, balance numbers, lobby1/bagA locked/untouched.
BQ/BR concurrent thay (character/gun files un ke, nahi chhuay).
Sab sims/QA sequential, timeout ke saath (VM OOM).

## Bug — stance rate-drop desync (BO gap, fix ho gaya)

Root cause: guest `_sync_stance` poll sirf sig-change par
`net_stance_request` bhejta tha aur sig foran sent mark kar deta
tha. Host 40 ms rate window (BC spam hadd) mein doosri request
drop kar de to correction reply bhi nahi jata tha (BO note:
amplification + local-revert risk) — guest dobara kabhi nahi
bhejta tha. Rapid toggle (prone→stand→crouch ya crouch double-tap
<40 ms) host puppet ko purani stance/capsule par hamesha ke liye
chhor deta tha, aglay stance change tak. Hit-test bhi ghalat
height par hota tha.

Fix (match.gd, guest-side retry — correction-revert nahi, kyunke
stance toggle hai aur revert user ka crouch kha jata):

1. Guest har request ka seq ack track karta hai
   (`_local_stance_acked_seq`); host echo, reject-correction ya
   ack `net_player_stance` se seq confirm hota hai.
2. Unacked request 250 ms baad wohi seq se dobara jati hai, max
   4 retries (`STANCE_RESEND` log). Host seq ledger overwrite hi
   karta hai, duplicate accept idempotent hai. Retry
   guest-throttled hai — amplification nahi, rate window (40 ms)
   se bohat oopar hai.
3. Host accept par agar sig pehle se broadcast hai
   (`_net_stance_sent` barabar) to `_sync_stance` echo nahi
   bhejega — sender ko direct 1:1 ack jata hai taake retry
   bekaar na chale.
4. Roster rebuild par purana retry band (acked = seq reset).

Regression (tests/lan_v09_test.gd stance pair): rapid toggle
0.05 s → 0.01 s (host rate window ke andar) + client ack check.
Asal run mein drop hua aur retry ne recover kiya:
`STANCE_RESEND seq=4 try=1 stance=crouch`, phir
`PASS rapid toggle stance acked by host acked=4 seq=4 retries=1`;
host puppet stand→crouch land hua. Host 23/23, client 28/28,
0 SCRIPT ERROR dono taraf (logs/bs-lanstance-*.log). LAN bk pair
regression host 16/16 + client 4/4, 0 SCRIPT ERROR.

## Baaki guest-sync audit (aim/reload/weapon)

- **Weapon:** rate-drop par host correction foran bhejta hai,
  guest host weapon par revert ho jata hai — converged, desync
  nahi (rapid switch <120 ms par guest switch kha jata hai, ye
  design hai, raise time is se zyada hai).
- **Aim:** guest poll 40 ms throttle mein sig sent mark nahi
  karta (coalesced resend khud hai); host drop par 150 ms
  throttled correction. Doosra drop correction window ke andar
  ho to correction nahi jati aur sig sent hai — nazari desync
  aglay aim change tak. Peek input-driven hai (agla change jald),
  ADS hold/toggle par bhi agla press bhejta hai. Stance jaisa
  ack-retry aim par nahi lagaya: peek continuous hai, retry
  churn karega; phone par ADS desync dikhe to wohi pattern
  lag sakta hai.
- **Reload:** drop par throttled correction; correction window
  mein doosra drop ho to start host par miss ho sakta hai, lekin
  end sig-change dobara jata hai aur ammo-ledger mismatch aglay
  reload par correction se self-heal ho jata hai. Bounded.
- 16 any_peer RPCs match.gd + 2 net.gd dobara dekhe: sab
  host-validated + rate/ledger gated qaaim. Naya exploitable
  edge nahi mila. Guest movement client-authoritative
  (teleport/speed policing sirf ADS/slide) architecture tabdeeli
  hai, is round mein nahi.

## Bot-stuck sweep — 6 naye seeds target10

Pehle covered 37 seeds (BO). BS naye gap-fill
(logs/bs-sim-seed*-t10.log, sequential):

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 29 | 7-10 | 42s | 0 | 0 |
| 30 | 10-7 | 38s | 0 | 0 |
| 32 | 10-9 | 48s | 0 | 1 (roof_dwell) |
| 33 | 10-4 | 40s | 0 | 0 |
| 34 | 5-10 | 48s | 0 | 1 (roof_dwell) |
| 35 | 10-9 | 49s | 0 | 2 (roof_dwell) |

Sab 6 stuck_events=0, match complete, 0 SCRIPT ERROR. Hold
events design ke hain (sniper roof prone dwell). Kul 43 seeds
target10. Honest note: seed30 ki pehli koshish BQ ke concurrent
character_look.gd edit ke transient parse error par hang hui
(kill karke rerun saaf); sim result rerun ka hai. Bot movement
code nahi chhua.

## Perf

HUD `_process` (hud.gd): minimap `get_meta` har frame →
`_minimap_ctrl` cache; joystick `has/get/set_meta("joy_active")`
har frame → `_joy_active` bool; `joy.length()` 3x/frame → aik
dafa (`joy_len`, zero-length guard ke saath — deadzone 0 par
division-by-zero nahi). Meta minimap set barqarar (koi aur
reader nahi tha, lekin hataya nahi).
Perf gaps jo chhoray: stance/aim/reload sig strings har frame
(host 8 players; BO wala faisla barqarar — int-pack LAN sync
logic chhuta hai, phone FPS pehle), hud settings dict lookups
(4/frame), FX pool tick, nameplate 4 Hz. Phone FPS/heat phone
test se.

## QA (logs/bs-*.log, sab sequential + timeout)

- Import clean, 0 SCRIPT ERROR (bs-import.log).
- QA UI **34/34**, touch **72/72**, collision **38/38**,
  route **111/111** — sab exit 0, 0 SCRIPT ERROR.
- Sim target10 oopar table, 6/6 stuck=0.
- LAN stance pair host **23/23** + client **28/28** (retry
  asal mein fire hua, oopar), LAN bk pair host **16/16** +
  client **4/4**, 0 SCRIPT ERROR sab taraf.

## Files changed (mine)

`project/scripts/match.gd` (stance ack/retry + host no-change
ack), `project/scripts/hud.gd` (perf cache),
`project/tests/lan_v09_test.gd` (rapid-toggle regression + ack
check), ye doc. BQ/BR ki files meri nahi. No commit.

## Gaps

- Phone test baqi: Content v11 background delta, touch/gyro/
  FPS/heat, LAN ENet par stance retry asal phone par,
  characters 100% gate.
- Aim doosra-drop correction-window desync nazari hai (oopar);
  reload start-drop self-heal bounded hai.
- Bot stuck timing-variable raha hai purane seeds par; kul 43
  seeds target10 ke baad bhi asal match feel phone par confirm
  hoga.
