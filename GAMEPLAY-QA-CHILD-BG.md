# TDM Arena child BG — gameplay/perf/QA, LAN/online audit, AY regression (12 Dec 2026)

Scope: bot seeds sweep target10, LAN/online remaining edges, perf
allocations, HUD/aim/effects AY points regression harness se.
**No commit/push/release/version.** Live APK v5.10 Content v8.
Map placement, balance numbers, lobby1/bagA untouched. AW honest
map diffs (skylight neela vs dark grid, east spawn blocks baray,
bahir trees/poles, south log pile notch) Omer faislay hain — nahi
badlay. BE/BF concurrent thay (character/gun files un ke, nahi
chhuay). Phone test pending — kuch bhi phone-proven claim nahi.
Sab sims/QA sequential chalaye, har aik timeout ke saath (VM OOM).

## Bot-stuck sweep — 6 naye seeds target10, sab saaf

Pehle covered: 1/2/5/7/11/13/17/42/48/58/77/99/123 (purane) +
3/19/23/31/64/2026 (BC). BG naye (logs/bg-sim-seed*-t10.log,
post-fix code par, sequential):

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 4 | 10-8 | 47s | 0 | 0 |
| 6 | 10-4 | 30s | 0 | 0 |
| 8 | 7-10 | 45s | 0 | 0 |
| 9 | 6-10 | 50s | 0 | 3 |
| 10 | 2-10 | 32s | 0 | 0 |
| 12 | 10-7 | 42s | 0 | 1 |

Hold events sab `roof_dwell` hain (sniper container-roof par
prone/crouch dwell, jaan boojh kar) — stuck nahi. Koi naya stuck
nahi mila, bot movement code nahi chhua. Score timing-variable hai
(seed4 pehle pre-fix run mein 9-10 tha, sweep mein 10-8 — dono
stuck 0; grenade iteration order reverse honay se bhi chhota farq
par sakta hai, neeche perf note).

## LAN bug — malformed-type guest payload sanitize abort karta tha

Root cause (measured): guest payload ke andar galat type
(`name={"x":1}`, `primaries=[{...}]`, `look.character=[1]`) par
`String(Variant)` / `int(Variant)` runtime SCRIPT ERROR
("Nonexistent 'String' constructor") se sanitize function beech
mein abort ho jata tha. `net_lobby_profile` mein is ka matlab:
host lobby roster mein **null entry** ghus jata, phir roster
broadcast/UI us null par dobara error deta. `net_profile` mein
naam/token/look/attach par wahi abort aadha profile apply karke
ruk jata tha.

Fix (koi legit behavior tabdeeli nahi — legit client hamesha
String bhejta hai):

- `net.gd`: `Net._s(v, fallback)` type-safe string +
  `Net.clean_look(v)` (sirf String values + numeric character).
  `sanitize_loadout` / `sanitize_attach` / `sanitize_lobby_entry`
  sab guest fields in se guzarte hain.
- `match.gd` `net_profile`: name/token type-check, look
  `Net.clean_look` se, attach Dictionary guard;
  `sanitize_attachments` mein wid/slot-value sirf String
  (`Weapons.sanitize_selection` ke andar wala `String()` bhi is
  se mehfooz — weapons.gd nahi chhua).

## LAN bug 2 — alternating lobby profile broadcast + ping host guard

- `net_lobby_profile`: AW ka identical-profile guard tha, lekin do
  profiles alternate karke bhejne par har RPC poora roster sab ko
  broadcast karta tha. Ab 500 ms/peer hadd (legit refresh poll
  1.5 s par hai); disconnect par rate entry saaf.
- `net_ping`: host check nahi tha — guest doosre guest ko ping
  karke pong RPC trigger kar sakta tha (authority pong guest se
  qabool waisay bhi nahi hota). Ab sirf host jawab deta hai;
  BC wali 500 ms hadd qaaim.

Baaki any_peer surface dobara audit ki: grenade/explode (AW spend
gate: frozen/dead/empty/250 ms), emote, pickup/drop, heal, profile
(1 s), weapon, stance, aim, reload, roster_ready, spawn_ready,
shoot — sab host-validated + rate/ledger gated hain. Authority
RPCs guest spoof nahi kar sakta. Discovery UDP: 512 B cap,
32 packet/frame budget, rooms cap 32, pong probe-match — qaaim.
`net_client_match_ready` idempotent hai.

Proof: naya v09 mode `host-bg|client-bg` (WebSocket pair) —
host **11/11**, client **4/4**, 0 SCRIPT ERROR. Client 20
alternating malformed lobby profiles + malformed net_profile
bhejta hai; host roster entry saaf Dictionary (name "Player",
primaries ["viper"]), guest naam "GuestAli" nahi bigra, phir
legit profile wapas aaya. BC pair regression bhi chalaya
(neeche QA). ENet VM par untestable hai, phone par hoga.

## Online audit

`online.gd` GD-Sync stub waisa hi: `ONLINE_ENABLED=false`,
API_KEY khali, plugin nahi — har entry ERR_UNAVAILABLE, LAN
mutasir nahi. Code parha: double-tap guard, leave-during-connect
guards, failure par state saaf — koi naya bug nahi mila, chhua
nahi. Plugin/key Omer step hai.

## Perf — allocations (koi visual/balance tabdeeli nahi)

1. **Grenades/zones duplicate (match.gd):** `_update_grenades`
   har substep (slow frame par 6x) `_grenades.duplicate()`
   allocate karta tha; `_update_grenade_zones` smoke/fire dono
   duplicate. Ab reverse index (explode/expire beech mein erase
   karta hai, reverse mein index mehfooz — BC pickup pattern).
   Note: aik se zyada grenade aik frame mein expire hon to
   explode order ulta ho jata hai — gameplay farq na honay ke
   barabar, lekin sim score timing se waisay bhi badalta hai.
2. **Scope bucket array (hud.gd):** `_fx_bucket in ["4x","8x"]`
   har frame array allocate karta tha; ab `==` comparison.
3. **Throw toggle key (hud.gd):** mode+"|u" string har frame
   banta tha sirf cache compare ke liye; ab do cached vars.
4. **Loadout picker sig (hud.gd):** `",".join(ids)` har frame
   (invincible window) — ids show par cache hain, sirf
   weapon_id badalta hai; sig ab wohi hai.

Perf gaps jo chhoray (risk/fayda kam): hud `_process` mein
`GS.settings.get` ~6 dict lookups/frame (settings pause se badal
saktay hain, cache invalidation ka risk); FX `_process` active
honay par saaray pool entries (~278) tick karta hai (process
sirf active FX par chalta hai); emote `_emotes.keys()` sirf
emote active honay par; nameplate text 4 Hz par. Phone FPS/heat
par asal asar phone test se pata chalega.

## AY regression — HUD/aim/effects (dev_v64ay_shots harness)

Full harness xvfb 1280x720 dobara chalaya (logs/bg-ay.log,
shots /tmp/bg-ay): **18/18 PASS**, 0 SCRIPT ERROR, numbers AY
walay hi:

- Crosshair/aim: hip lateral 0.620, head_x 547/640, impact diff
  0.00 px; ADS lateral 0.228, head_x 327/640, diff 0.00 px.
- Touch indicator hidden: `look_circles_hidden` PASS.
- FX pooled: pool_nodes=278 (pool waisa hi, per-shot alloc nahi).
- Reload: button 92.4 px, caption, full-no-trigger,
  button-starts, sound-per-gun, auto-on-empty — sab PASS.
- Killfeed: layout mein hai, editor proxy, drag saved
  x=0.260 y=0.380, applied centre (321, 270) — sab PASS.

## QA (logs/bg-*.log, sab sequential + timeout)

- Import clean, 0 SCRIPT ERROR (bg-import.log).
- QA UI **34/34**, touch **72/72**, collision **38/38**, route
  **111/111** — sab exit 0, 0 SCRIPT ERROR.
- Sim target10 oopar table, 6/6 stuck 0.
- LAN bg pair host 11/11 + client 4/4; BC pair regression
  host 12/12 + client 5/5 (bg-lanbc-*.log).
- AY harness 18/18.

## Files changed (mine)

`project/scripts/net.gd` (type-safe sanitize + lobby rate),
`project/scripts/match.gd` (profile type guards, ping host
guard, grenade/zone perf), `project/scripts/hud.gd` (alloc
trims), `project/tests/lan_v09_test.gd` (bg mode), ye doc.
BE/BF ki files (character_look, character_preview, gun glb,
hair textures, build_guns) meri nahi. No commit.

## Gaps

- Phone test baqi: touch/gyro/FPS/heat, AY aim/FX/reload/
  killfeed asal phone par, LAN ENet par malformed/rate feel.
- Online GD-Sync stub waisa hi (plugin/key Omer step).
- Bot stuck timing-variable hai; kul 25 seeds target10 saaf
  hain lekin asal match feel phone par confirm hoga.
- Rate-limit dicts (`_net_rpc_at` waghera) match lifetime mein
  peer ids se bandhay hain — bounded, saaf nahi kiye jatay;
  bohat lambi host session mein chhoti growth mumkin hai.
