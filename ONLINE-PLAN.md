# Online Multiplayer Plan — TDM Arena (room-code internet join)

Goal: dost internet par 6-digit room code se join karein (4v4 = 8 players),
bina port-forwarding ke. LAN mode (`net.gd`, ENet/WebSocket) pehle se chal
raha hai aur har option mein waisa hi rahega — online us ke upar add hoga,
us ki jagah nahi lega.

Current state in code: `project/scripts/online.gd` (autoload `Online`,
`ONLINE_ENABLED := false`) fixes the interface the lobby will call —
`create_room()`, `join_room(code)`, `leave_room()`, 6-char room codes —
and safely returns `ERR_UNAVAILABLE` until a provider is wired in.

## Options compared (checked 11 Dec 2026)

### 1. GD-Sync (managed relay + Godot plugin) — RECOMMENDED

- Godot-only plugin; global relay network (NAT/port-forwarding ka masla
  khatam), lobbies with name/password/player-limit/tags, host migration,
  accounts, leaderboards, cloud storage.
- Pricing (gd-sync.com/plans): **Free** = 4 players/lobby, 200 MB/day,
  25 MB storage, no card. **Indie $7/mo** = 8 players/lobby, 50 GB/month,
  100 MB storage. Core $19/mo = 10/lobby, 250 GB. No per-CCU charge.
- Hamari 4v4 ke liye free tier **kaafi nahi** (4 < 8) — lekin 2v2 testing
  free mein ho sakti hai; asal 4v4 ke liye Indie $7/mo chahiye.
- Bandwidth andaza: position/health sync ~8 players par takreeban
  30–80 MB per match-hour relay traffic (host-authoritative, 20 Hz ke
  aas-paas). 50 GB/month ≈ sainkadon match-hours — shuru ke liye bohat hai.
- Kaam: plugin AssetLib se install, free account + API key, phir
  player/match sync ko GD-Sync ke model (`GDSync` singleton,
  PropertySynchronizer, `call_func_*`) par adapt karna. Ye net.gd ka
  drop-in replacement nahi hai — sync layer ka kuch hissa dobara likhna
  hoga, lekin lobby/room-code UX `online.gd` interface se same rahega.
- Risk: third-party service par dependency; band ho jaye to online band
  (LAN phir bhi chalega).

### 2. Self-hosted Nakama (Heroic Labs, open source)

- Apache-2.0 server: accounts, friends, matchmaking, leaderboards,
  realtime matches; official Godot SDK. Software free, sirf VPS ka kharcha.
- VPS andaza: 2 GB RAM wala server ~$6–15/mo (chhote providers par is se
  kam bhi), 4 GB ~$15–30/mo. Saath mein PostgreSQL, TLS/domain, backups,
  updates — sab khud sambhalna hoga.
- Nakama matchmaking/lobby deta hai lekin hamari gameplay sync
  (positions, host-authoritative damage) phir bhi khud likhni hogi, aur
  NAT traversal ke liye relay/TURN alag se chahiye hoga — Nakama akela
  room-code P2P join solve nahi karta.
- Faida: data apna, koi per-lobby limit nahi, scale par sasta.
  Nuqsan: sab se zyada engineering + ops kaam; abhi ke stage par overkill.

### 3. Relay / NAT punch-through khud banana (noray jaisi approach)

- Ek chhota VPS par signaling + relay server (masalan noray) chala kar
  maujooda ENet transport ko hi internet par le jana.
- Kharcha sirf VPS (~$5/mo), lekin relay bandwidth, abuse protection,
  uptime — sab apni zimmedari; ENet UDP relay ka code bhi khud maintain
  karna hoga. GD-Sync yehi kaam $7 mein ready-made deta hai.

## Decision

**GD-Sync**, do marhalon mein:

1. **Abhi (free):** Omer gd-sync.com par free account bana kar API key de;
   plugin install karke 2v2 (4 players) online room-code join test karein.
   LAN bilkul untouched rahega; online `Online.ONLINE_ENABLED` flag ke
   peeche rahega.
2. **4v4 launch par:** Indie plan $7/mo (8/lobby) — jab online asal mein
   players ko dena ho, us se pehle nahi.

Nakama tab socha jaye jab accounts/leaderboards/scale ki asal zaroorat
pare aur monthly active players itne hon ke $7 wala relay mehenga lagne
lage — tab bhi account IDs (`account.gd` ke `id` field) sync-ready rakhe
gaye hain taake migration asaan ho.

## Exact next steps

1. Omer: https://www.gd-sync.com par free account banayein (card nahi
   chahiye), dashboard se **API key** bana kar Muse ko dein.
2. Muse: AssetLib se GD-Sync plugin install + enable, API key configure,
   `online.gd` ke TODO(plugin) hisse wire karein (`start_multiplayer`,
   `lobby_create(code, "", false, 8)`, `lobby_join(code, "")`).
3. Muse: player position/health + host damage/score sync ko GD-Sync
   model par adapt karein; bots host par hi rahenge, humans bots ki
   jagah lenge (LAN wala hi rule).
4. Do phones, alag networks (mobile data + Wi-Fi) par room-code join test.
5. 4v4 public karne se pehle Indie $7/mo; tab tak free 2v2.

## v0.6.0 update — room-code UI ready, exact Omer step

Code state ab: lobby mein **ONLINE ROOM (CODE)** button offline-room screen
khulta hai jahan CREATE ONLINE ROOM + 6-letter JOIN BY CODE UI taiyaar hai
(`lobby.gd`), interface `online.gd` mein hai (`create_room` / `join_room` /
`leave_room`, code validation, Roman-Urdu status text). LAN side par room
list refresh button, har room ke saath ping (ms) + players/8, in-match ping
display, aur host drop par auto-reconnect (3 tries, roster resync) lag gaya
hai. Host migration LAN/ENet par mumkin nahi (state host phone par hai) —
ye GD-Sync relay ke saath aayega.

**Omer ka exact step (sirf yehi baqi hai):**
1. https://www.gd-sync.com par free account banao (card nahi chahiye).
2. Dashboard se **API key** banao aur Muse ko bhejo.
3. Muse phir: GD-Sync plugin AssetLib se install + enable karega, key
   `project/scripts/online.gd` ke `API_KEY` constant mein rakhega,
   `ONLINE_ENABLED := true` karega, aur `online.gd` ke TODO(plugin) hisse
   (`start_multiplayer`, `lobby_create(code, "", false, 8)`,
   `lobby_join(code, "")`) + player/match sync GD-Sync model par wire karega.
4. Test: do phones, alag networks (mobile data + Wi-Fi), room code join.
   Free tier = 4/lobby (2v2 test); 4v4 ke liye Indie $7/mo launch par.

## v0.9.0 update — GD-Sync code-ready stub, exact install steps

Code state ab (`project/scripts/online.gd`): plugin absent hai
(`project/addons/` maujood nahi — verified) aur `API_KEY := ""` +
`ONLINE_ENABLED := false`, is liye har online entry point
`ERR_UNAVAILABLE` deta hai aur LAN bilkul unaffected hai. Interface
code-ready hai: `create_room()` / `join_room(code)` / `leave_room()`,
signals `online_ready/online_failed/room_created/room_joined/room_left/
peer_joined/peer_left/host_changed`, aur sync-adapter seam
`call_all()` / `call_peer()`. Plugin se baat sirf dynamic
`call()/has_method()/has_signal()` se hoti hai — plugin na ho ya API
rename ho jaye to crash nahi, `online_failed` aata hai. Planned plugin
calls code mein likhi hain (`start_multiplayer`,
`lobby_create(code, "", false, 8)`, `lobby_join(code, "")`,
`lobby_leave`, `call_func/call_func_on`) lekin **installed plugin
version ke docs se exact signatures verify kiye baghair
`ONLINE_ENABLED` true nahi karna** — ye abhi real plugin par test nahi
huin.

**Exact install steps (key milne ke baad, Muse karega):**
1. Omer: gd-sync.com free account → dashboard → API key bana kar do.
2. Godot editor mein AssetLib tab → "GD-Sync" search → Download →
   Install (plugin `project/addons/` ke andar aayega). AssetLib na
   chale to gd-sync.com se plugin zip le kar `project/addons/` mein
   unzip karo — folder ka naam plugin ke apne docs wala rakho.
3. Project → Project Settings → Plugins → GD-Sync **Enable** karo.
   Enable hote hi `GDSync` autoload singleton register hona chahiye;
   na ho to plugin docs ke mutabiq Autoload tab mein add karo.
4. API key `project/scripts/online.gd` ke `API_KEY` constant mein
   rakho (agar plugin version key Project Settings mein maangta hai
   to wahan bhi wahi key — docs verify karo), phir
   `ONLINE_ENABLED := true`.
5. Plugin docs se ye verify karo: `start_multiplayer` key leta hai ya
   nahi, `lobby_create/join` ke argument order, signal naam
   (`connected/lobby_created/lobby_joined/client_joined/host_changed`),
   aur `call_func` ka exact naam/signature. Farq ho to sirf
   `online.gd` ke `_plugin_call` naam/args badlo — lobby UI nahi.
6. Gameplay sync wire karo: `match.gd` ke host-authoritative RPCs
   (`net_shoot`, `net_heal_request`, `net_profile`,
   `net_pickup_request`, `net_grenade`, score/kill/end) host client par
   `call_func_*` se; position/rotation/health PropertySynchronizer se
   (health host-authority, LAN wala hi split — guest heal overwrite
   nahi hoga); bots host-local, humans bots ki jagah (LAN rule).
   Host migration GD-Sync lobby se milegi — LAN wala
   host-leave-ends-match online par migration se badlega.
7. Test: pehle free tier par 2v2 (4/lobby cap), do phones alag
   networks (mobile data + Wi-Fi) par room-code join; phir 4v4 launch
   se pehle Indie $7/mo (8/lobby). LAN har haal mein chalta rahega.
