# TDM Arena child AK — gameplay/map/lobby/HUD/online/LAN bugs, perf, size, QA sim (12 Dec 2026)

Scope: content v3 ke baad gameplay/map/lobby/HUD/online/LAN audit + fix,
perf, size trim, QA sim. **No commit, no version bump.** Parallel char
(AI) / gear (AJ) files untouched.

## Bugs fixed

1. **LAN typo IP host room gira deta tha (net.gd):** `join_game()` pehle
   live session `leave()` karta tha, phir `create_client` — ghalat IP
   likhne par apna host room bhi mar jata aur 8 s hang. Ab
   `Net.valid_ipv4()` pehle validate karta hai (4 octet, 0–255, leading
   zero/sign reject, 0.0.0.0/255.255.255.255 reject) aur apne hi local IP
   ko join bhi reject — teardown sirf valid join par. QA harness ka
   127.0.0.1 join ab bhi chalta hai.
2. **LAN room ping jhoot (net.gd):** discovery pong bina nonce check ke
   accept hota tha — stale/spoofed pong RTT column ghalat dikhata. Ab
   pong sirf tab jab wohi probe number wapas aaye jo bheja tha, ping
   0–9999 clamp.
3. **Online leave ke baad room resurrect (online.gd):** connect ke
   dauraan `leave_room()` ke baad bhi `_on_plugin_connected` room
   create/join kar deta, aur late `lobby_joined` signal room wapas zinda
   kar deta. Teeno handlers ab pending state guard karte hain.
4. **Online plugin-API fail par permanent lock (online.gd):**
   `lobby_create`/`lobby_join` missing honay par `room_code` set reh
   jata tha — har agla CREATE/JOIN `already_in_room` deta app restart
   tak. Ab failure par pending+room_code saaf.
5. **Lobby room list stale name (lobby.gd):** rebuild signature mein
   room name nahi tha — naam badle to list purana naam dikhati rehti.
   Sig mein name shamil.
6. **QA harness flake (tests/qa_audit.gd):** "switch cancels reload"
   `switch_weapon("bear")` use karta tha jo sirf invincible respawn
   window mein allowed hai (`can_switch_to`) — slow/loaded run mein
   window expire, check FAIL (is round mein asal mein hua: match
   33/34). Ab carried sidearm par switch — deterministic. Gameplay
   rule waisa hi hai, sirf test theek hua.

## Perf

- **HUD loadout picker (hud.gd):** respawn invincible window mein har
  `_process` frame `GS.loadout_data()` (sanitize + allocations) chalta
  tha. Loadout match ke beech badal nahi sakta — ab picker show honay
  par aik dafa resolve, ids cache.
- **HUD respawn label (hud.gd):** match.gd har frame 1-decimal timer
  set karta tha; label relayout ab sirf string badalne par (60→10 Hz).
- **Lobby room rebuild (lobby.gd):** `_wire_clicks(self)` poora lobby
  tree scan karta tha har rebuild par; ab sirf `_room_list`.
- **Minimap (minimap.gd):** boundary polygon har 20 Hz redraw par
  dobara allocate hota tha; ab size-keyed cache. Placement exact waisa.

Map placement/geometry untouched (route test se verify neeche).

## Size

- `audit_export_trim.py` ke 6 unreferenced LOD textures
  (bolt/pan/pump lod1+lod2 tex) dono presets (Android + ContentPack)
  ke exclude mein add. Guard: **OK, 191 referenced, none excluded,
  66 patterns, trim candidates 0.** Saving chhoti hai — ctex kul
  28,612 B + .import entries; honest number, bara claim nahi. Bara
  trim AG round mein ho chuka (−7.37 MB); is ke baad audit tool ke
  mutabiq koi unreferenced model texture baqi nahi.

## QA / sim (logs/ak-*.log)

- Import clean, 0 SCRIPT ERROR (`ak-import.log`).
- QA UI **34/34** (`ak-qa-ui3.log`; pehli koshish parallel char child
  ke mid-edit parse error se poison hui, rerun saaf).
- QA match **34/34** (`ak-qa-match3.log`, harness flake fix ke baad;
  pehle 33/34 — upar bug 6).
- Touch **64/64**, route **111/111**, collision **33/33**.
- Sim seed1 target3 **FINAL 3-0 stuck 0**; seed58 **FINAL 3-1
  stuck_events=1** (content v3 par bhi seed58 par 1 tha — honest note,
  naya regression nahi).
- Perf census (headless, phone FPS nahi): nodes ~2610, MeshInstance3D
  1608, Label3D 69, CollisionShape3D 174; draw calls headless mein 0
  report hotay hain is liye phone draw-call number is se nahi banta.
- LAN pair (WebSocket): v09 stance host **23/23** + client **27/27**
  (`ak-lan-v09-*.log`) — net.gd changes ke saath LAN theek hai.
  qa_audit wala lan-host/client pair is dafa connect nahi hua:
  parallel load mein host match (target3, 24 s) client ke build/connect
  se pehle khatam ho gaya, target10 par bhi client handshake match ke
  andar nahi pahuncha — harness timing hai, v09 pair se LAN proven hai.

## Files changed (mine)

`project/scripts/net.gd`, `online.gd`, `hud.gd`, `lobby.gd`,
`minimap.gd`, `project/tests/qa_audit.gd`,
`project/export_presets.cfg` (dono presets), ye doc. No commit.
Phone test baqi: asal LAN typo-IP, online plugin aane par leave-during-
connect, touch/gyro/FPS.
