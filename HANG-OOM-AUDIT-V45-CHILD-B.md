# Hang / OOM audit — v4.5.0 child B (killfeed pattern, baqi loops)

Scope: shipped runtime scripts only (`project/scripts/*.gd`, `dev_*` excluded —
export preset already excludes `scripts/dev_*` + `tests/*`). Pattern dhoonda:
while loop jis ki condition deferred `queue_free()` / no-progress / unbounded
allocation par depend kare (killfeed wala: `get_child_count()` queue_free se
frame-end tak nahi girta tha).

## Audit result (har runtime while loop check hua)

Safe (progress guaranteed, koi change nahi):
- Tree-walk stacks (`character_look`, `player`, `map_builder`, `lobby`,
  `character_preview`, `weapon_skins`): har iteration `pop_back()`, children
  finite tree se — Godot tree cycle allow nahi karta.
- Cache evictions (`character_look._cache_put` cap 32, LOD 32,
  `player._gun_mesh_cache` 40): `erase(keys()[0])` synchronous, size girta hai.
- Compass markers (`hud`, `ui_kit`): `pop_front()` synchronous, cap 8.
- Killfeed (`hud._push_feed`): v4.4 fix already `remove_child` + `queue_free`.
- `_arc_dots` (`match`): caller max 31 points (`player._grenade_arc_points`
  range(30)+1), pool wahi ruk jata hai.
- Bot route advance (`player`): idx barhta hai ya break.
- `lobby` comma format, parent-chain walk (`character_look._resolve_look`),
  await timers (`main`, `lobby` search): bounded / frame-yielding.
- FX pools (`fx_effects`): fixed sizes, host change par arrays clear.
  SFX pools fixed 16/24. Damage/grenade/smoke/fire/pickup lists: life/TTL
  expiry + erase; bot stats samples cap 400; history slice(0,10).
- `_departed`/`_med_state`/`_glint_cd`/`_bark_*`: per-match dicts, rematch
  par clear ya player-count bounded — chhota, fix nahi kiya (LIGHT).

## Fixes (is child mein)

1. `net.gd` — discovery packet loops uncapped thay: LAN flood par ek hi
   frame mein saaray packets JSON-parse hotay (hang). Ab 32 packets/frame
   cap dono loops (host pong + client listen); baqi next frame / UDP drop.
   `rooms` dict bhi cap 32 (spoofed source IPs se unbounded growth).
2. `match.gd` — bot replacement name `while has_node(randi)` unbounded
   retry tha; ab 64 tries + timestamp fallback.
3. `match.gd` — damage numbers har hit par naya Label3D, koi cap nahi
   (shotgun/LMG burst + net RPC). Ab cap 24, oldest steal
   (`remove_child` pehle, phir `queue_free` — killfeed lesson).
4. `game_state.gd` — `add_xp` while loop corrupt/huge profile xp par
   lakhon iterations spin kar sakta tha; ab max 1000 levels/call,
   bacha xp clamp.
5. `sfx.gd` — `_prev_grenades` (autoload, instance-id keyed) kabhi clear
   nahi hota tha; match-search reset par ab `_prev_players` ke saath clear.
6. `map_builder.gd` — synchronous `build()` stage loop aur `_merge_static`
   `while not done: pass` thay: koi stage no-progress return kare to hard
   hang. Ab 100000-slice guard + `push_error` + break. (Chunked build
   frame-yield karti hai, waisa hi chhoda.)

Note (fix nahi, sirf record): `main.show_lobby/start_match` purana
Match/Lobby `queue_free` karke same frame naya same-name node add karta hai —
ek frame dono tree mein rehte hain (naya auto-rename ho sakta hai). Hang/OOM
nahi, is liye LIGHT scope se bahar; coordinator chahe to alag fix.

## Long sim memory verify

Headless sim: `--sim --sim-seconds=240 --target=999`, RSS har 15 s sample.
Build ke baad RSS 336 MB -> t=30 s par 345,592 KB, phir t=100 s se t=224 s
tak bilkul flat 345,624 KB (koi growth nahi). Exit 0, score 32-46,
786 shots / 78 kills / 36 grenade throws — combat allocation paths garam thay.
Note: log mein headless dummy-renderer `mesh_get_surface_count` errors hain
(73x) — is child ke touched paths se nahi; baseline compare nahi kiya.
