# TDM Arena child AC — gameplay online/LAN/HUD/map audit + delta pack (12 Dec 2026)

Scope: v5.8.0/content v2 par online/LAN/HUD/map polish audit, bugs fix,
perf, APK/content size trim, delta pack research+implement (safe).
**No commit, no version bump.** Parallel char (AA) / gun (AB) children
ke files untouched — siwaye character_look.gd ki 3 comment-swallow
syntax lines ke (neeche note), warna poora project parse nahi hota tha.

## Bugs fixed

1. **LAN room ping hamesha "ping…" (host discovery bind conflict).**
   Offline screen discovery socket ko 7778 par bind rakhta hai;
   CREATE ROOM par host ka ping-responder bhi 7778 bind karta tha —
   doosra UDP bind fail hota hai (Godot mein verify: err 2), responder
   kabhi banta hi nahi tha. Fix `net.gd`: `host_game()` pehle purana
   session `leave()` + `stop_discovery()` karta hai.
2. **Host ke baad join = room list hamesha khali.** Join-while-hosting
   `_host_listen` ko 7778 par bound chhor deta tha, phir
   `start_discovery()` kabhi bind nahi kar pata tha. Fix:
   `join_game()` (auto-reconnect ke siwa) pehle purana session band
   karta hai. Reconnect state (`_ever_connected`, attempts) mehfooz.
3. **Discovery packet type confusion.** Unauthenticated LAN JSON ka
   `name` dict/array ho to room-list button text crash, `players`
   kuch bhi dikha sakta tha. Ab: name String-only cap 32, players
   int clamp 0–8, packet >512 B drop, pong sirf numeric ping par.
4. **Online room code label khali.** Lobby `create_room()`/`join_room()`
   ke foran baad `Online.room_code` parhta hai, lekin wo sirf
   `lobby_joined` par set hota tha — UI "ROOM CODE: " khali dikhata.
   Ab code/host `_start()` mein publish, failure/leave par clear.
   Double-tap CREATE/JOIN bhi guard (`ERR_ALREADY_IN_USE`) — pehle
   pending action mid-connect overwrite ho jata tha.
5. **Health sync hamesha 20 Hz unreliable.** `SyncHealth`
   REPLICATION_MODE_ALWAYS tha (8 players, full HP/dead par bhi).
   Ab ON_CHANGE (reliable, sirf change par), `delta_interval=0.05`
   purani cadence; 0.5 s `net_player_state` RPC correction waisa hi.

## HUD / map perf (placement/look zero change)

- HUD scope-overlay check har frame `attach_selection()` (dict + 6
  profile lookups) + `attachment_effects()` (doosra dict) banata tha
  60×/s. Ab player ke cached `attach_fx()` se bucket (fallback
  `scope_bucket()` wala hi).
- Minimap static boundary/colours har 20 Hz redraw par re-allocate
  hotay thay — constants kar diye, values wahi.
- Map audit: tiering pehle se sahi (child Y/R) — detail HD+ only,
  Label3D 19/32 m cull, merged surfaces; is round map geometry/
  placement bilkul nahi chhua.

## Delta pack — research + implement (sab se bara size win)

Research: Godot 4.3 mein official `--export-patch` nahi (4.4+ mein
aaya; docs "Exporting packs, patches, and mods"). Lekin PCK format-2
directory named blobs hai aur `load_resource_pack(replace=true)`
overlay karta hai — to delta khud ban sakta hai.

- **Tool** `project/tools_src/make_delta_pack.py <base_full> <new_full>
  <delta_out> [--strict]`: MD5-diff, sirf changed+added entries,
  banned updater trio refuse, removed paths list (overlay deletion
  express nahi kar sakta; `--strict` script/scene/import removal par
  refuse). Measured v1→v2: **142 entries, 20,450,112 B vs full
  101,088,160 B (−80%, 80.6 MB bachat)**; 9 removed purani .ctex
  (etc2 se replace hui) orphan rehti hain — harmless.
- **Engine proof:** base v1 mount + delta mount par changed
  (hud.gdc), added (vit_pants5 etc2) aur unchanged (soldier .scn)
  teeno ke MD5 v2 full pack se exact match.
- **Updater** (`updater.gd`): manifest ke optional
  `contentDeltaFrom/Url/Size/Sha256` sirf tab istemal hotay hain jab
  device ka effective content version bilkul `contentDeltaFrom` ho,
  delta full se chhota ho, URL/SHA/size rules full wale hon, aur base
  chain provable ho (baked content ya active.json chain). Warna full
  pack — purane APK delta fields ignore karte hain. Offer/download UI
  asal download size dikhata hai.
- **Boot** (`content_boot.gd`): `active.json` ki ordered `packs`
  chain (base + delta) poori verify karke tartib se mount; legacy
  single-pack active.json waisa hi chalta hai. Chain cleanup base
  links ko delete nahi karta.
- **Release tool:** `make_content_release.py --delta <base> <delta.pck>`
  manifest fields + dono assets upload command deta hai.
- **E2E harness** `scenes/dev_ac_delta.tscn` (dev, export-excluded):
  local server manifest (v2 + deltaFrom=1) → updater ne delta chuna,
  20.45 MB download, full pack download NAHI hua, chain likhi gayi —
  **ALL PASS**; fresh process boot par chain mount, contentVersion=2
  — **ALL PASS**. Logs `logs/ac-delta-{download,boot}.log`.
- **Coordinator note:** delta tabhi faida dega jab ye updater/boot
  code naye APK mein baked ho; tab tak manifest mein delta fields
  dalna safe hai (purana updater full lega) lekin be-faida.

## APK / content size census + trim

APK 123,552,077 B: assets 98.7 MB, libgodot+libc++ 21.8 MB, dex
2.1 MB. Content v2 pack 101,088,160 B: ctex 63.8 MB (428), scn
30.1 MB (117), baaki ~7 MB. Arm64-only pehle se hai.

- **Trim applied:** dev QA scripts `char_shot.gd` + `gfx_screenshot.gd`
  dono presets (Android + ContentPack) se exclude — chhota (~4 KB
  gdc) lekin shipped dead code tha.
- **Measured, NOT applied (phone test chahiye):** APK assets stored
  (uncompressed) hain; ctex deflate se ~20.0 MB, scn se ~0.4 MB
  bachat mumkin hai, lekin Godot assets ko jaan-boojh kar stored
  rakhta hai (mmap/seek); compressed asset har seek par
  re-decompress karega — load-time/FPS phone par verify kiye baghair
  mat lagao. Flat-colour etc2 gun textures (0.67 MB fixed, zlib
  0.02–0.16 MB) asal wajah hain — un ka size cap gun-child ka faisla.
- **Duplicate textures:** 35 MD5 groups, 1,802,656 B waste content
  pack mein (worn_metal/magsteel/polymer har gun ke liye alag copy).
  Dedup asset-side hai (gun child), is round nahi chhua.
- Content download ka asal hal delta hai (upar): har agli update
  ~80% chhoti, jab tak ek hi version peeche hon.

## QA

- Import clean (0 SCRIPT ERROR) — `logs/ac-import3.log`. (Beech mein
  parallel child AA ki character_look.gd comment-swallow lines ne
  parse toda; 3 lines ka comment line-end par kiya, un ki values/
  textures bilkul waisi — Char5Skin/Char5Corset/Char9Legs/Char5Pants.)
- Sim `--sim --target=3`: **FINAL 3-2**, grenade self-dmg 0,
  reaction med 0.399 s (`logs/ac-sim.log`; "m null" headless noise
  purani logs mein bhi utna hi hai).
- Delta E2E download + boot: ALL PASS (upar).
- LAN stance pair (WebSocket, VM par ENet UDP blocked hai):
  **host 23/23, client 27/27 PASS** (`logs/ac-lan-{host,client}8.log`).
  Pehli koshish mein JOIN-retry roster nahi la raha tha — teardown
  `_match_ready_local` saaf kar deta tha; preserve karke fix kiya.
  Room-list ping ka asal verify phone par hoga (discovery UDP).

## Files changed (mine)

`project/scripts/net.gd`, `online.gd`, `hud.gd`, `minimap.gd`,
`match.gd` (health sync), `updater.gd`, `content_boot.gd`,
`project/tools_src/make_delta_pack.py` (new),
`project/tools_src/make_content_release.py` (--delta),
`project/scripts/dev_ac_delta.gd` + `scenes/dev_ac_delta.tscn` (new,
dev), `project/export_presets.cfg` (2 dev excludes),
`UPDATE-SYSTEM.md` (delta section), ye doc.
character_look.gd: sirf AA comment-swallow syntax repair (values same).
No commit.
