# TDM Arena child BO — gameplay/perf/QA, LAN flake + freed-instance (12 Dec 2026)

Scope: bot seeds sweep target10, BL LAN pad-timing flake +
`_kill` freed-instance SCRIPT ERROR investigation/fix, perf,
QA UI34/touch72/collision38/route111 regression.
**No commit/push/release/version.** Live Content v10 (v5.10 APK),
phone test pending — kuch bhi phone-proven claim nahi. Map
placement exact, balance numbers, lobby1/bagA locked/untouched.
BM/BN concurrent thay (character/gun files un ke, nahi chhuay).
Sab sims/QA sequential, timeout ke saath (VM OOM).

## Bot-stuck sweep — 6 naye seeds target10

Pehle covered 31 seeds (BK table: 1–21 gapless siwa 22, phir
23/31/42/48/58/64/77/99/123/2026). BO naye gap-fill
(logs/bo-sim-seed*-t10.log, sequential):

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 22 | 8-10 | 46s | 0 | 0 |
| 24 | 8-10 | 50s | 0 | 0 |
| 25 | 10-8 | 46s | 0 | 0 |
| 26 | 10-3 | 43s | 0 | 0 |
| 27 | 10-6 | 48s | 1 | 0 |
| 28 | 4-10 | 41s | 0 | 1 (roof_dwell) |

Seed27 pehle run mein stuck_events=1: Jawan (anchor, lane0,
route 0/9, wp (-7,0,-11)) pos (-10,1,1) par vault=true,
still>=6s, stuck_eps=2 — crate-top vault loop jaisa. Rerun
(logs/bo-sim-seed27-t10-rerun.log) FINAL 8-10 stuck=0 —
timing-variable (BL seed14 / BH seed12 wala pattern), dono
logs rakhe hain. Match dono dafa complete hua. Kul 37 seeds
target10, 36 saaf + 1 timing-variable. Bot movement code
nahi chhua; vault arc scripted max 0.78 s hai, loop route
re-entry se banta hai — phone feel par nazar rahegi.

## Bug 1 — `_kill` freed-instance SCRIPT ERROR (BL LAN flake)

BL verify mein ek LAN run mein host log par:
`SCRIPT ERROR: Trying to assign invalid previously freed
instance. at: _kill (match.gd:1189)` — final pair saaf tha,
flake log rakha gaya. Root cause pakra:

- Guest mid-match join kare to `_on_peer_joined` ek enemy bot
  ko replace karke `_free_player_now` se **foran free** karta
  hai (name reuse ke liye, v2.1). Wohi bot agar pichhle 6 s
  mein kisi ko damage kar chuka ho to woh victim ke
  `recent_damagers` (assist window) mein stale reh jata tha.
- Agla kill us victim ka ho to `_kill` mein
  `var helper: Player = e["player"]` typed assign
  `is_instance_valid(helper)` check se **pehle** freed
  instance par SCRIPT ERROR deta tha — check kabhi chalta hi
  nahi tha. Score/feed phir bhi aata tha (error ke baad
  function aage barhta hai), is liye flake masoom lagta tha.
- Wohi stale-reference class aur jagah bhi thi: grenade /
  fire-zone `thrower` (thrower free ho jaye to explosion par
  typed param / `.team` crash, team-damage rule bhi toot-ta),
  bot `_bot_target`, killcam killer, aim-assist cache, HUD
  emote dict (teen typed assigns), aur name-keyed sync ledgers
  (same-name naya player purani aim/stance/reload sig se pehli
  broadcast miss kar sakta tha; stale `_net_sane_pos` par
  teleport; purana `_died_at_ms` dead-man's-frag gate kholta).

Fix (match.gd + hud.gd):

1. `_free_player_now` ab free se pehle scrub karta hai: sab
   players ke `recent_damagers` se entry, `_bot_target`,
   grenade/fire-zone thrower null, killcam/aim cache null,
   emote stop, `_life_first_dmg`, aur saaray name-keyed
   ledgers (weapon/stance/aim/reload/slide/ads/buzz/sane-pos/
   died-at; fire buckets + raise gate pehle se thay).
   Saaray player-free paths isi function se guzarte hain
   (peer joined/left, roster rebuild, net_remove/spawn).
2. Grenade dict mein thrower **naam/team snapshot**; fire zone
   mein bhi. Thrower ja chuka ho to bhi team-damage rule,
   kill credit, feed, banner aur score sahi team ko jata hai
   (`_explode`/`_apply_damage`/`_kill` snapshot params,
   attacker null-safe — pehle `attacker.team` crash tha).
3. Defensive untyped reads jahan dict se player nikalta hai
   (`_kill` helper, grenade/fire thrower, HUD emote teen
   jagah + emote-cancel relay validity guard).
4. Regression staging bk host mode ke aakhir mein: helper bot
   ko guest ke `recent_damagers` mein daal kar free → entry
   scrub check; phir kill → score check; grenade phenk kar
   thrower free → explosion check. Host checks 13 → 16.

## Bug 2 — LAN ready-pad flake (BL bk rerun host 4/client 1 FAIL)

Root cause log se proven (`logs/bl-lan-host-rerunfail.log`):
bk client staging ke liye centre (0,1,0) khara hota hai,
spawn invincibility khatam, bots zinda thay — guest ko Raptor
ne maar diya (`kill Raptor [P-47] GuestAli`), phir ready pad
ka peek host ne reject kiya (`AIM_REJECT peek=1 alive=false`,
dead body lean nahi karti) aur respawn ne peek reset kar diya.
Pad host ko kabhi dikha hi nahi: host pad-1 60 s + pad-2
cascade FAIL, client lobby-wait FAIL. Timing flake nahi tha,
staging design tha — guest exposed + bots live.

Fix (tests/lan_v09_test.gd, harness-only):

- `_host_bk`/`_host_bg`: GO ke baad bots freeze (profile/NaN/
  malformed checks ko bot combat nahi chahiye). Guest ko
  invincible **nahi** kiya — bk gear-window invincibility par
  khul jata hai, test ulta ho jata.
- `_ready_pad` ab alive-aware hai: zinda honay ka wait, hold
  ke dauran maut par dobara pad (6 attempts), peek re-assert.
  Saaray LAN modes ko faida; host ne pehla peek dekh liya ho
  to doosra hold pad-clear wait (30 s) ke andar khatam hota
  hai.

## LAN audit (baaki surface)

16 any_peer RPCs match.gd + 2 net.gd dobara dekhe: sab
host-validated + rate/ledger gated qaaim (grenade/explode,
emote, pickup/drop, heal, weapon, stance, aim, reload,
roster/spawn_ready, shoot, ping, profile, lobby profile,
client_match_ready). Naya exploitable edge nahi mila.
Note (gap, fix nahi kiya): `net_stance_request` rate-drop
(40 ms) par correction reply nahi jata — legit rapid toggle
drop ho to guest stance host se alag reh sakti hai aglay
change tak; correction bhejna amplification wapas lata hai
aur local stance revert ka risk hai, is liye chhora.
Heal rate-drop par reply har dafa jata hai (BC design,
optimistic med refund) — 1:1 hai, amplification nahi.

## Perf

1. HUD `_update_emotes`: emote na ho to bhi har frame
   `_emotes.keys()` copy banti thi — empty early-out.
2. HUD compass `_poll_gunfire` + minimap gunfire dots:
   `pl.get("_last_shot_at")` string lookup har frame/draw
   (4 enemy) — direct field access.
3. `_free_player_now` scrub sirf leave/replace par hai,
   per-frame cost zero.

Perf gaps jo chhoray: aim/stance sig strings har frame
(host 8 players; int-pack mumkin lekin LAN sync logic chhuna
risk hai, phone FPS pehle), hud settings dict lookups,
FX pool tick, nameplate 4 Hz. Phone FPS/heat phone test se.

## QA (logs/bo-*.log, sab sequential + timeout)

- Import clean, 0 SCRIPT ERROR (bo-import.log; pehli koshish
  mein hud `cancel` type-inference error tha — untyped `p` ki
  wajah se, explicit bool laga kar theek, dobara clean).
- QA UI **34/34**, touch **72/72**, collision **38/38**,
  route **111/111** — sab exit 0, 0 SCRIPT ERROR.
- Sim target10 oopar table (seed27 rerun saaf).
- LAN bk pair host **16/16** (13 purane + 3 BO freed-instance
  regression) + client **4/4**, 0 SCRIPT ERROR dono taraf.
  Pehli BO staging run mein 581 SCRIPT ERROR aaye thay —
  staging ne helper/killer ko `players` se erase nahi kiya
  tha (asal paths karte hain); `_free_player_now` ab khud
  `players.erase` + local_player clear karta hai taake koi
  caller bhoolay to bhi freed ref na rahe, rerun saaf.
- LAN bg pair regression host **11/11** + client **4/4**
  (pad freeze + alive-aware ready pad ke baad), 0 SCRIPT ERROR.

## Files changed (mine)

`project/scripts/match.gd` (free scrub, grenade/fire snapshot,
null-attacker kill), `project/scripts/hud.gd` (emote
freed-safe + perf), `project/scripts/minimap.gd` (perf),
`project/tests/lan_v09_test.gd` (pad fix, bot freeze, BO
regression staging), ye doc. BM/BN ki files meri nahi.
No commit.

## Gaps

- Phone test baqi: Content v10 background delta, touch/gyro/
  FPS/heat, LAN ENet par freed-instance/pad fixes asal phone
  par, characters 100% gate.
- Stance rate-drop desync note oopar; guest movement
  client-authoritative (teleport/speed policing sirf
  ADS/slide) architecture tabdeeli hai, is round mein nahi.
- Bot stuck timing-variable hai; kul 37 seeds target10 ke
  baad bhi asal match feel phone par confirm hoga.
