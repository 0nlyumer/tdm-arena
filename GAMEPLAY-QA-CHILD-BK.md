# TDM Arena child BK — gameplay/perf/QA, LAN/online audit, export trim (12 Dec 2026)

Scope: bot seeds sweep target10, LAN/online remaining edges, perf,
BH note walay 3 unreferenced bakelite textures ka export trim.
**No commit/push/release/version.** Live APK v5.10 Content v9.
Map placement, balance numbers, lobby1/bagA untouched. AW honest
map diffs Omer faislay hain — nahi badlay. BI/BJ concurrent thay
(character/gun files un ke, nahi chhuay). Phone test pending —
kuch bhi phone-proven claim nahi. Sab sims/QA sequential, timeout
ke saath (VM OOM; BI/BJ ke godot procs saath chal rahay thay).

## Bot-stuck sweep — 6 naye seeds target10, sab saaf

Pehle covered 25 seeds (BG table). BK naye (logs/bk-sim-seed*-t10.log,
post-fix code, sequential):

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 14 | 10-4 | 38s | 0 | 0 |
| 15 | 10-2 | 33s | 0 | 0 |
| 16 | 10-6 | 37s | 0 | 0 |
| 18 | 5-10 | 42s | 0 | 0 |
| 20 | 10-7 | 50s | 0 | 0 |
| 21 | 5-10 | 45s | 0 | 1 |

Seed21 hold `roof_dwell` hai (sniper marksman prone, container
roof, jaan boojh kar) — stuck nahi, still_events=1 wohi hai.
Kul 31 seeds target10 stuck 0. Bot movement code nahi chhua.

## LAN bug 1 — mid-match net_profile resend se gear/token badal jata tha

Legit profile sirf roster build par aata hai (join/rematch/
late-join — countdown ya spawn-invincible window), lekin host
1 s rate ke saath har resend poora apply kar deta tha. Match ke
beech resend se guest:

- **melee foran badal** sakta tha (`melee_id` seedha set,
  `_host_can_switch` usay maanta hai);
- **attachments badal** sakta tha (`set_net_attachments` →
  `refresh_attachments` → mag_size/damage fx host par badal);
- **token badal** kar fresh med pool (`_med_key` token se hai)
  ya departed K/D restore le sakta tha.

Fix (match.gd `net_profile`): gear/token sirf **gear window**
mein apply — pehla profile (token abhi khali; lobby seed token
nahi lagata), countdown, dead, ya spawn-invincible. Window ke
bahar token purana hi rehta hai (restore/med key wohi), loadout/
attach/melee chhuay nahi jatay. Naam/look cosmetic hain, har
dafa apply — lekin identical look/attach par rebuild skip
(`CharacterLook.apply` + gun equip mehenga hai; 1 s spam par
host CPU bachta hai, perf bhi yehi hai).

## LAN bug 2 — NaN/absurd remote position host ko poison karti thi

Guest apni position ka authority hai (MultiplayerSynchronizer,
20 Hz). NaN/Inf position host puppet par aaye to
`separate_pair` ka overlap NaN ban jata tha aur movable doosra
player (bot/host human) bhi NaN ho jata tha — poison phailta
tha; boundary rescue remote ko chhorta hai aur NaN comparisons
waisay bhi false hain.

Fix (match.gd `_physics_process`, separation se pehle): remote
position finite + sane hadd (|x|≤60, |z|≤40, y −5..30; arena
|x|≤41 |z|≤25 hai, spawn/roof/jump kabhi nahi katta) se bahar
ho to aakhri sane position wapas (`_net_sane_pos`, counter
`net_pos_sanitized` QA ke liye). NaN rotation bhi yaw par reset.
Client par bhi wohi guard hai (doosre guest ki NaN wahan bhi
nahi phailti). Teleport/speed policing architecture waisi hi
hai (client-authoritative movement) — ye sirf poison guard hai.

Proof: naya v09 mode `host-bk|client-bk` (WebSocket pair) —
host **13/13**, client **4/4**, 0 SCRIPT ERROR. Client spawn
strip se bahar ja kar invincibility khatam karta hai, phir
hamla profile (melee pan, mag standard, fake token) + 1 s NaN
position bhejta hai; host par melee machete, mag extended,
token purana, guest pos finite, `net_pos_sanitized=72`, koi
player NaN nahi. BG pair regression bhi chalaya (neeche QA).
ENet VM par untestable hai, phone par hoga.

Baaki any_peer surface BG ke baad dobara dekhi: grenade/explode,
emote, pickup/drop, heal, weapon, stance, aim, reload,
roster/spawn_ready, shoot, ping, lobby profile — sab
host-validated + rate/ledger gated qaaim, koi naya edge nahi
mila. Authority RPCs guest spoof nahi kar sakta.

## Online audit

`online.gd` GD-Sync stub waisa hi: `ONLINE_ENABLED=false`,
API_KEY khali, plugin nahi — har entry ERR_UNAVAILABLE, LAN
mutasir nahi. Double-tap/leave-during-connect/failure guards
qaaim, koi naya bug nahi mila, chhua nahi. Plugin/key Omer step.

## Export trim — BH walay 3 bakelite textures bahar

BH note: `gun_bolt_rifle_ph_tex_bakelite.png` (models_v03) +
lod1/lod2 (models_v10) unreferenced shipped thay. Verify kiya:
teeno bolt GLB sirf `tex_walnut` + `tex_metal` reference karte
hain, code/scene mein koi reference nahi. Dono presets
(Android + ContentPack) ke exclude_filter mein teeno patterns
joday (AK tex_wood wala pattern). Bachat: ctex 69,974+69,974+
25,512 = **165,460 B** (+ .import) full pack/APK se.
`audit_export_trim.py` ab **OK (200 referenced, none excluded,
69 patterns)** aur trim-candidates list khali hai. Note release
child ke liye: delta par ye 3 paths (+.import/ctex) orphan
rahenge — game reference nahi karta, full pack se gayab honge.
BJ ne is dauran `gun_kite_world_tex_bakelite.png` naya joda hai
(un ka kaam) — release se pehle audit dobara chalana, woh
referenced hona chahiye.

## Perf

1. **Profile rebuild skip (match.gd):** identical look/attach
   par CharacterLook/gun rebuild nahi (oopar LAN bug 1).
2. **Crosshair draw (hud.gd):** dynamic gap par `_draw` har
   frame do Rect2 arrays allocate karta tha; ab 8 seedhay
   `draw_rect`, wohi rects/rang.
3. Sane-pos guard har physics frame sirf remote players par
   chand comparisons hai — negligible.

Perf gaps jo chhoray (BG walay hi): hud settings dict lookups,
FX pool tick, nameplate 4 Hz. Phone FPS/heat phone test se.

## QA (logs/bk-*.log, sab sequential + timeout)

- Import clean, 0 SCRIPT ERROR (bk-import.log; pehli koshish
  mein meri 2 type-inference errors theen, explicit type laga
  kar theek, dobara clean).
- audit_export_trim OK (200 referenced, 69 patterns, candidates 0).
- QA UI **34/34**, touch **72/72**, collision **38/38**, route
  **111/111** — sab exit 0, 0 SCRIPT ERROR.
- Sim target10 oopar table, 6/6 stuck 0.
- LAN bk pair host 13/13 + client 4/4; BG pair regression
  host 11/11 + client 4/4 (bk-lanbg-*.log).

## Files changed (mine)

`project/scripts/match.gd` (profile gear gate + identical-skip,
remote pos sanitize), `project/scripts/hud.gd` (crosshair draw
alloc), `project/export_presets.cfg` (3 bakelite exclude dono
presets), `project/tests/lan_v09_test.gd` (bk mode), ye doc.
BI/BJ ki files (character_look, hair textures, gun glb/kite
bakelite, dev_v67bi/bj) meri nahi. No commit.

## Gaps

- Phone test baqi: touch/gyro/FPS/heat, LAN ENet par gear-gate/
  NaN-guard asal phone par, bakelite trim ke baad bolt rifle
  texture phone par.
- Online GD-Sync stub waisa hi (plugin/key Omer step).
- Guest movement client-authoritative hai: teleport/speed
  policing sirf ADS/slide par hai, poora host movement
  validation architecture tabdeeli hai — is round mein nahi.
- Bot stuck timing-variable hai; kul 31 seeds target10 saaf
  hain lekin asal match feel phone par confirm hoga.
