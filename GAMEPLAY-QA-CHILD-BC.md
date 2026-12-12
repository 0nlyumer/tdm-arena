# TDM Arena child BC — gameplay/perf/QA, LAN edges, updater harness (12 Dec 2026)

Scope: bot-stuck naye seeds target10, LAN/online remaining edges,
perf hot-path cheap wins, `dev_update.gd` harness AX background flow
par (AZ gap). **No commit/push/release/version.json.** Map placement,
balance numbers, lobby1/bagA, character/gun assets untouched. AW
honest map diffs (skylight neela vs dark grid, east spawn blocks
baray, bahir trees/poles, south log pile notch) Omer faislay hain —
nahi badlay. BA/BB parallel thay (character_look/guns un ke).
Phone test pending — kuch bhi phone-proven claim nahi.

## Bot-stuck sweep — 6 naye seeds target10, sab saaf

Pehle covered: 1/2/5/7/11/13/17/42/48/58/77/99/123.
BC naye (logs/bc-sim-seed*-t10.log):

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 3 | 10-7 | 46s | 0 | 1 |
| 19 | 7-10 | 51s | 0 | 0 |
| 23 | 10-5 | 34s | 0 | 0 |
| 31 | 9-10 | 56s | 0 | 0 |
| 64 | 10-5 | 40s | 0 | 1 |
| 2026 | 10-8 | 54s | 0 | 0 |

Koi naya stuck nahi mila, is liye bot movement code nahi chhua
(AW anchor-progress fix qaaim hai). Imaandari note: pehli sweep
BA ke mid-edit `character_look.gd` parse error se poison hui thi
(seed23 0-0 timeout, 57k SCRIPT ERROR spam) — woh runs phenk kar
saaf halat mein dobara chalaye, oopar wali table saaf runs ki hai
(0 SCRIPT ERROR). Seed 23+ BC ke LAN/perf edits ke baad chale,
3/19 pehle — dono taraf stuck 0.

## LAN bug 1 — countdown mein pickup bypass (asal bug)

`_grant_pickup` par countdown/match_over check nahi tha. Local
scan gated tha, lekin guest RPC `net_pickup_request` /
`net_drop_pickup_request` seedha grant tak jata tha — guest
countdown mein centre LMG ke paas khara ho kar GO se pehle utha
sakta tha. Fix: guard `_grant_pickup` ke andar (sab raastay band).
Proof v09 bc mode: countdown staging mein grant false + pickup
available raha, GO ke baad wohi grant true (buzz_ammo=100).

## LAN bug 2 — baaki any_peer RPCs par rate limit nahi thi

AW ne grenade + profile band kiye thay; ye reh gaye thay, sab par
host hadd lagi (`_net_rate_ok`, counter `net_rate_drops` QA ke liye;
window legit istemal se bohat oopar):

- `net_ping` — bina hadd pong amplification. 500 ms (legit 2 s).
  `net_pong` ping_ms clamp 0..9999.
- `net_emote_request` off-branch — spam off har dafa sab ko
  broadcast. Ab cancel sirf jab emote asal mein active ho, 350 ms.
- `net_roster_ready` — aik call = 8 players x 3 RPC wapas. 2 s.
- `net_spawn_ready` — legit join par ~8 aik saath, is liye burst
  hadd 16/2 s/peer.
- `net_weapon_request` — switch spam broadcast + raise gate dobara
  arm. 120 ms; drop par asal weapon correction guest ko jata hai
  taake halat host se alag na rahe.
- `net_stance_request` — toggle spam broadcast. 40 ms (aim 25 ms
  precedent; legit change-only hai).
- `net_heal_request` — `_apply_heal` cooldown sirf kamyabi par;
  full-HP/no-med spam har RPC par reply + print deta tha. 250 ms;
  hadd par bhi maujooda halat reply (guest med refund qaaim),
  apply/print rukta hai.
- `net_pickup_request` / `net_drop_pickup_request` — 100 ms
  (client auto-request 0.6 s throttle, manual tap insaani raftaar).

Proof: naya v09 mode `host-bc|client-bc` (WebSocket pair) —
host **12/12**, client **5/5**; client spam burst (ping/emote-off/
roster/weapon/stance/heal/pickup/spawn_ready, kul 140 RPC aik
frame mein) par host drops **+121**, us ke baad legit crouch
stance host par aaya. ENet VM par untestable hai, phone par hoga.
Online (`online.gd`) GD-Sync stub disabled hai — AW wala note
qaaim, plugin/key ke baghair chhua nahi.

## Perf — hot path cheap wins (koi visual/balance tabdeeli nahi)

1. **Aim assist cache (match.gd):** `_aim_assist_target` har frame
   ADS par + har look input event par cone walay dushmanon par LOS
   raycast karta tha. Aik physics frame ka jawab cache — input
   slowdown + magnetism wohi frame ka target lete hain.
2. **Pickup prompt 20 Hz (match.gd):** tap-style prompt ka nearest
   scan + string har frame banta tha; ab grant scan wali 20 Hz
   cadence par. Bob ka sin/Time har pickup ki jagah aik dafa.
3. **Pickup grant scan (match.gd):** `duplicate()` + `pk not in`
   scan hata kar reverse index (grant beech mein erase kar sakta
   hai, reverse mein index mehfooz).
4. **Separation loops (match.gd):** har physics frame do `range()`
   arrays bantay thay; while + size cache.
5. **Nameplate modulate (player.gd):** `lightened()` + Color har
   physics frame har bot par; alpha/team badle par hi set.
6. **Flash mats (player.gd):** loop har physics frame chalta tha
   halanke energy sirf hit par badalti hai; applied-energy guard,
   look rebuild par reset (naye mats par energy dobara lage).

## dev_update.gd harness — AX background flow par (AZ gap band)

Purana harness blocking flow par tha (Download = bara bar, Cancel/
Retry, restart popup). Ab naye flow ke checks hain, aur AX ka drip
server repo mein save hai (`project/tools_src/update_drip_server.py`,
Range 206 + drip rate + drop-first option) taake dobara chal sake.

Phases: `makepack` (PCKPacker se test pack: marker UPDATED + 4 MB
padding), `clean` (user://updates saaf), `download`, `boot`,
`badsha`, `progress`. Manifest contentVersion baked (7) se oopar
(8), minApk 60.

Verify (xvfb 1920x1080, drip 700 KB/s, logs/bc-upd-*.log) — sab
**fails=0**:

- **download:** offer → Download → pill visible + overlay band
  (screen azad) + pending.json → 25% pill label → pill tap bara
  card → Play minimise → pill tap → Cancel → cancelled card,
  pending saaf, .part 3,489,792 B rakha → Download resume
  (server log: `Range: bytes=3489792-` → 206) → verify →
  countdown (label '8', left 7.9) → Later → restart_wait pill →
  pill tap restart card → Restart Now hook fire. Marker restart
  tak BASE raha.
- **boot:** fresh process marker UPDATED, contentVersion meta 8.
- **badsha:** auto fresh re-download (retry_wait dekha, 3 koshish)
  → failed pill "UPDATE FAILED • tap", active.json kabhi nahi,
  pending saaf → pill tap card → Close → idle.
- **progress:** pill → bara card, labels 38.3% / 50.4% / 93.0%
  (1-decimal, MB/total, speed+ETA, fill barhta hua), countdown →
  Restart Now hook.
- Shots: screenshots/update-{pill-background,countdown,progress-50}.png
  (+ baaki /tmp/bc-upd/shots mein thay).

## QA (logs/bc-*.log)

- Import clean, 0 SCRIPT ERROR (bc-import2.log).
- QA UI **34/34**, touch **72/72**, collision **38/38**, route
  **111/111** — sab exit 0, 0 SCRIPT ERROR.
- Sim target10 oopar table, 6/6 stuck 0.
- LAN v09 bc pair host 12/12 + client 5/5 (WebSocket).
- Updater harness sab phases fails=0 (drip server local).

## Files changed (mine)

`project/scripts/match.gd` (LAN rate limits + pickup guard + perf),
`project/scripts/player.gd` (nameplate/flash perf),
`project/scripts/dev_update.gd` (AX flow harness),
`project/tools_src/update_drip_server.py` (naya, saved drip server),
`project/tests/lan_v09_test.gd` (bc mode), ye doc.
BA/BB ki files (character_look, character_preview, gun glb,
hair textures, build_guns) meri nahi. No commit.

## Gaps

- Phone test baqi: touch/gyro/FPS/heat, LAN ENet par rate-limit
  feel (legit fast switch/stance hadd se takraye to batao),
  background download + countdown asal phone par.
- Online GD-Sync stub waisa hi (plugin/key Omer step).
- Bot stuck timing-variable hai; 6 naye seeds saaf hain lekin
  asal match feel phone par confirm hoga.
