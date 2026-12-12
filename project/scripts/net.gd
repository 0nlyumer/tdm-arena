extends Node
# Autoload "Net": ENet LAN host/join + UDP broadcast room discovery.

signal peer_joined(peer_id)
signal peer_left(peer_id)
signal connected_to_host
signal connection_failed
signal host_lost          # server disconnected (host phone died/left)
signal reconnecting(attempt: int)
signal reconnected
signal reconnect_failed   # 3 auto-reconnect tries exhausted (v0.9.0)
signal lobby_roster_changed  # v4.2: dost lobby mein saath (roster dict)
signal lobby_match_starting  # host ne START dabaya / match chal raha hai
signal client_match_ready(peer_id)  # guest ka match node tayyar hai

const PORT := 7777
const DISCOVERY_PORT := 7778

var is_host := false
var use_ws := false  # WebSocket (TCP) fallback when UDP is blocked
var is_online := false
var room_name := ""
var _broadcast_peer: PacketPeerUDP
var _listen_peer: PacketPeerUDP
var _broadcast_timer := 0.0
var rooms := {}  # ip -> {name, players, time, ping}  ping = UDP RTT ms, -1 unknown
var ping_ms := -1        # in-match ping to host (ENet RTT or WS probe)
var last_join_ip := ""   # for reconnect
var _reconnect_left := 0
var _reconnect_t := 0.0
var _ping_probe_t := 0.0
var _ping_sent := {}     # ip -> msec sent (discovery ping/pong)
var _host_listen: PacketPeerUDP  # host answers discovery pings here
var _ever_connected := false       # auto-reconnect only after a real join
var _intentional_leave := false    # we left on purpose: never reconnect
var _host_leaving := false         # host said goodbye (graceful): no retry
var _reconnecting_active := false
# v4.2 lobby-together: host-authoritative roster, peer-id(str) -> entry
# {name, look, outfit, gun_skin, weapon, loadout, attach}. Lobby phase
# mein dost saath khara dikhta hai; match start host announce karta hai.
var lobby_roster := {}
var lobby_match_started := false
var _match_ready_local := false  # client: mera match node ban gaya
var _ready_peers := {}           # host: peer_id -> true (match ready)
var _lobby_poll_t := 0.0
var _lobby_sent_sig := ""
var _lobby_profile_at := {}  # peer -> last accepted net_lobby_profile msec (BG)
const InventoryData := preload("res://scripts/inventory_data.gd")
const ATTACH_SLOTS := ["scope", "grip", "mag", "muzzle", "stock", "laser"]
const ATTACH_OPTIONS := {
    "scope": ["none", "iron", "red_dot", "holo", "scope2", "scope3", "scope4", "scope8"],
    "grip": ["none", "vertical", "angled", "foregrip"],
    "mag": ["standard", "extended", "quickdraw", "ext_mag"],
    "muzzle": ["none", "compensator", "suppressor"],
    "stock": ["none", "tactical"],
    "laser": ["none", "laser"],
}

func _ready() -> void:
    multiplayer.peer_connected.connect(func(id):
        peer_joined.emit(id)
        if is_host:
            # naye dost ko foran poora roster (host samait) — us ki
            # screen par main, meri screen par wo (profile aate hi)
            rpc_id(id, "net_lobby_roster", lobby_roster,
                lobby_match_started))
    multiplayer.peer_disconnected.connect(func(id):
        peer_left.emit(id)
        if is_host:
            _ready_peers.erase(id)
            _lobby_profile_at.erase(id)
            if lobby_roster.erase(str(id)):
                _broadcast_lobby_roster())
    multiplayer.connected_to_server.connect(func():
        _ever_connected = true
        if _reconnecting_active:
            _reconnecting_active = false
            _reconnect_left = 0
            print("[NET] reconnected to ", last_join_ip)
            reconnected.emit()
        _send_lobby_profile()
        if _match_ready_local:
            rpc_id(1, "net_client_match_ready")
        connected_to_host.emit())
    multiplayer.connection_failed.connect(func():
        connection_failed.emit()
        _maybe_reconnect())
    multiplayer.server_disconnected.connect(func():
        print("[NET] host lost")
        lobby_roster.clear()
        lobby_match_started = false
        lobby_roster_changed.emit()
        host_lost.emit()
        _maybe_reconnect())

func host_game(p_room_name: String) -> int:
    # Child AC: hosting while a previous session/discovery socket is
    # still up broke two things -- the old _host_listen/_listen_peer
    # kept DISCOVERY_PORT bound so the new ping-responder bind failed
    # (rooms listed with "ping..." forever; verified: second UDP bind
    # on the same port returns ERR_UNAVAILABLE), and a guest session
    # was replaced without closing. Full teardown first, always.
    if is_online:
        leave()
    stop_discovery()
    var peer: MultiplayerPeer
    var err: int
    if use_ws:
        peer = WebSocketMultiplayerPeer.new()
        err = peer.create_server(PORT)
    else:
        peer = ENetMultiplayerPeer.new()
        err = peer.create_server(PORT, 7)
    if err != OK:
        # Child AW: stop_discovery() upar chal chuka tha; fail par
        # offline screen ki room list hamesha ke liye jam jati thi
        # (refresh dabane tak). Discovery wapas chalao.
        start_discovery()
        return err
    multiplayer.multiplayer_peer = peer
    is_host = true
    is_online = true
    room_name = p_room_name
    _reconnect_left = 0
    _ever_connected = false
    _intentional_leave = false
    _host_leaving = false
    _reconnecting_active = false
    lobby_match_started = false
    _ready_peers.clear()
    _match_ready_local = false
    lobby_roster = {"1": local_lobby_entry()}
    _lobby_sent_sig = JSON.stringify(lobby_roster["1"])
    lobby_roster_changed.emit()
    # answer room-list ping probes so joiners see a real RTT
    _host_listen = PacketPeerUDP.new()
    if _host_listen.bind(DISCOVERY_PORT) != OK:
        _host_listen = null  # discovery ping just won't answer; join still works
    _broadcast_peer = PacketPeerUDP.new()
    _broadcast_peer.set_broadcast_enabled(true)
    _broadcast_peer.set_dest_address("255.255.255.255", DISCOVERY_PORT)
    print("[NET] Hosting room '", room_name, "' on port ", PORT, " local IPs: ", get_local_ips())
    return OK

## AK bug: a mistyped IP tore down the live host/guest session first
## (join_game leaves before create_client) and then hung 8 s -- the
## room the player was hosting died from a typo. Validate first.
static func valid_ipv4(ip: String) -> bool:
    var parts := ip.strip_edges().split(".")
    if parts.size() != 4:
        return false
    for part in parts:
        if part.is_empty() or part.length() > 3 or not part.is_valid_int() \
                or part.begins_with("+") or part.begins_with("-"):
            return false
        if part.length() > 1 and part.begins_with("0"):
            return false  # "010" is octal-ambiguous; reject
        var v := int(part)
        if v < 0 or v > 255:
            return false
    return ip.strip_edges() not in ["0.0.0.0", "255.255.255.255"]

func join_game(ip: String, is_reconnect := false) -> int:
    ip = ip.strip_edges()
    if not valid_ipv4(ip):
        return ERR_INVALID_PARAMETER
    if not is_reconnect and ip in get_local_ips():
        return ERR_INVALID_PARAMETER  # apne hi room ko join nahi hota
    # Child AC: joining while hosting left _host_listen bound to
    # DISCOVERY_PORT, so start_discovery() could never bind again and
    # the room list stayed empty until app restart. Tear the old
    # session down first (auto-reconnect keeps its state: it passes
    # is_reconnect=true and must not lose _ever_connected/attempts).
    if is_online and not is_reconnect:
        # Preserve match-ready across the teardown: leave() clears it,
        # but the guest match node still exists and the host waits for
        # net_client_match_ready before sending the roster -- without
        # this a JOIN retry (main.gd / harness) never gets a roster.
        var was_match_ready := _match_ready_local
        leave()
        _match_ready_local = was_match_ready
    var peer: MultiplayerPeer
    var err: int
    if use_ws:
        peer = WebSocketMultiplayerPeer.new()
        err = peer.create_client("ws://" + ip + ":" + str(PORT))
    else:
        peer = ENetMultiplayerPeer.new()
        err = peer.create_client(ip, PORT)
    if err != OK:
        return err
    multiplayer.multiplayer_peer = peer
    is_host = false
    is_online = true
    last_join_ip = ip
    ping_ms = -1
    if not is_reconnect:
        lobby_roster.clear()
        lobby_match_started = false
        lobby_roster_changed.emit()
        _ever_connected = false
        _intentional_leave = false
        _host_leaving = false
        _reconnecting_active = false
        _reconnect_left = 0
        _reconnect_t = 0.0
    print("[NET] Joining ", ip, ":", PORT,
        " (reconnect)" if is_reconnect else "")
    return OK

## Reconnect to the last host (same IP). Also armed automatically when
## an established connection drops unexpectedly (v0.9.0): 3 tries, 2 s
## apart; the host re-sends the roster on rejoin and restores the
## guest's K/D + meds by token (match.gd). A graceful host goodbye
## (expect_host_leave) or our own leave() disarms it, and exhausting
## the tries emits reconnect_failed so the match can return to lobby.
## NOTE host migration: not possible on ENet host-authoritative; if the
## host phone is gone for good the match ends. GD-Sync online relay
## provides real host migration (see ONLINE-PLAN.md).
func reconnect() -> int:
    if last_join_ip == "":
        return ERR_UNAVAILABLE
    _intentional_leave = false
    _host_leaving = false
    _ever_connected = true
    _reconnecting_active = true
    _reconnect_left = 3
    return join_game(last_join_ip, true)

## Host announced it is leaving (match net_host_leaving RPC): the
## coming disconnect is expected — do not auto-reconnect.
func expect_host_leave() -> void:
    _host_leaving = true
    _reconnect_left = 0
    _reconnect_t = 0.0
    _reconnecting_active = false

func _maybe_reconnect() -> void:
    if is_host or last_join_ip == "" or not _ever_connected \
            or _intentional_leave or _host_leaving:
        return
    if not _reconnecting_active:
        _reconnecting_active = true
        _reconnect_left = 3
    if _reconnect_left <= 0:
        _reconnecting_active = false
        is_online = false
        print("[NET] reconnect failed after 3 tries")
        reconnect_failed.emit()
        return
    _reconnect_left -= 1
    _reconnect_t = 2.0
    reconnecting.emit(3 - _reconnect_left)
    print("[NET] reconnect in 2s, attempts left ", _reconnect_left)

func enet_ping_ms() -> int:
    var peer := multiplayer.multiplayer_peer
    if peer is ENetMultiplayerPeer and not is_host:
        var host_peer := (peer as ENetMultiplayerPeer).get_peer(1)
        if host_peer:
            return int(host_peer.get_statistic(
                ENetPacketPeer.PEER_ROUND_TRIP_TIME))
    return ping_ms

## Manual room-list refresh: drop stale rooms, restart discovery.
func refresh_rooms() -> void:
    rooms.clear()
    _ping_sent.clear()
    if _listen_peer:
        _listen_peer.close()
        _listen_peer = null
    start_discovery()

func leave() -> void:
    if _broadcast_peer:
        _broadcast_peer.close()
        _broadcast_peer = null
    if _host_listen:
        _host_listen.close()
        _host_listen = null
    _reconnect_left = 0
    _reconnect_t = 0.0
    _reconnecting_active = false
    _ever_connected = false
    _intentional_leave = true
    _host_leaving = false
    ping_ms = -1
    lobby_roster.clear()
    lobby_match_started = false
    _ready_peers.clear()
    _match_ready_local = false
    _lobby_sent_sig = ""
    lobby_roster_changed.emit()
    multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
    is_host = false
    is_online = false

func start_discovery() -> void:
    if _listen_peer:
        return
    _listen_peer = PacketPeerUDP.new()
    var err := _listen_peer.bind(DISCOVERY_PORT)
    if err != OK:
        print("[NET] discovery bind failed: ", err)
        _listen_peer = null

func stop_discovery() -> void:
    if _listen_peer:
        _listen_peer.close()
        _listen_peer = null
    rooms.clear()

func get_local_ips() -> Array:
    var out := []
    for ip in IP.get_local_addresses():
        if ip.count(".") == 3 and not ip.begins_with("127."):
            out.append(ip)
    return out

# ------------------------------------------------- v4.2 lobby roster ----
## Is device ka lobby entry: naam + exact look items + outfit colour +
## gun skin + selected primary + poora loadout + us gun ke attachments.
func local_lobby_entry() -> Dictionary:
    var lo: Dictionary = GS.loadout_data()
    var prims: Array = lo.get("primaries", ["viper"])
    var weapon := String(prims[0]) if not prims.is_empty() else "viper"
    var attach := {}
    for slot in ATTACH_SLOTS:
        attach[slot] = GS.get_attachment(weapon, slot)
    return {"name": String(GS.profile.get("name", "Player")),
        "look": CharacterLook.equipped_items(),
        "outfit": String(GS.profile.get("outfit", "teal")),
        "gun_skin": String(GS.inventory_equipped("gun_skin")),
        "weapon": weapon,
        "loadout": {"primaries": prims.duplicate(),
            "pistol": String(lo.get("pistol", "pistol")),
            "melee": String(lo.get("melee", "pan"))},
        "attach": attach}

## Child BG: guest payload ke andar galat type (name={...},
## primaries=[{...}]) par String(Variant) runtime SCRIPT ERROR se
## sanitize function beech mein abort hota tha aur host roster mein
## null entry ghus jata tha. Har guest-facing field type-check se
## guzarta hai; legit client hamesha String bhejta hai.
static func _s(v: Variant, fallback := "") -> String:
    return v if v is String else fallback

## Look dict ko sanitize_look_items se pehle type-safe banao
## (us ke andar bhi String()/int() guest values par chalta hai).
static func clean_look(v: Variant) -> Dictionary:
    var out := {}
    if v is Dictionary:
        for k in v:
            if k is String and v[k] is String:
                out[k] = v[k]
        var ch: Variant = v.get("character", 0)
        if ch is int or ch is float:
            out["character"] = int(ch)
    return out

## Loadout host-validate: max 4 primary (catalog), 1 pistol, 1 melee.
static func sanitize_loadout(lo: Dictionary) -> Dictionary:
    var prims: Array = []
    var raw: Array = lo.get("primaries", []) \
        if lo.get("primaries") is Array else []
    for id in raw:
        if _s(id) in Weapons.PRIMARY_IDS and _s(id) not in prims:
            prims.append(_s(id))
    if prims.is_empty():
        prims = ["viper"]
    prims = prims.slice(0, Weapons.LOADOUT_MAX_PRIMARY)
    var pistol := _s(lo.get("pistol", "pistol"), "pistol")
    if pistol not in Weapons.PISTOL_IDS:
        pistol = "pistol"
    var melee := _s(lo.get("melee", "pan"), "pan")
    if melee not in Weapons.MELEE_IDS:
        melee = "pan"
    return {"primaries": prims, "pistol": pistol, "melee": melee}

static func sanitize_attach(sel_in: Dictionary) -> Dictionary:
    var sel := {}
    for slot in ATTACH_SLOTS:
        var opt := _s(sel_in.get(slot, ""))
        if opt in ATTACH_OPTIONS[slot]:
            sel[slot] = opt
    return sel

## Guest entry host par saaf: naam cap, look catalog-valid, outfit/
## gun-skin catalog-valid, weapon loadout ke andar, loadout sanitize.
func sanitize_lobby_entry(entry: Dictionary) -> Dictionary:
    var lo := sanitize_loadout(entry.get("loadout", {}) \
        if entry.get("loadout") is Dictionary else {})
    var weapon := _s(entry.get("weapon", ""))
    if weapon not in lo["primaries"]:
        weapon = String(lo["primaries"][0])
    var outfit := _s(entry.get("outfit", "teal"), "teal")
    if not GS.OUTFITS.has(outfit):
        outfit = "teal"
    var skin := _s(entry.get("gun_skin", ""))
    var skin_item: Dictionary = InventoryData.get_item(skin)
    if skin_item.is_empty() \
            or String(skin_item.get("category", "")) != "gun_skin":
        skin = "skin_factory"
    var nm := _s(entry.get("name", "Player"), "Player") \
        .strip_edges().substr(0, 16)
    return {"name": nm if nm != "" else "Player",
        "look": CharacterLook.sanitize_look_items(
            clean_look(entry.get("look", {}))),
        "outfit": outfit, "gun_skin": skin, "weapon": weapon,
        "loadout": lo,
        "attach": sanitize_attach(entry.get("attach", {})
            if entry.get("attach") is Dictionary else {})}

func _broadcast_lobby_roster() -> void:
    lobby_roster_changed.emit()
    if is_host and is_online:
        rpc("net_lobby_roster", lobby_roster, lobby_match_started)

func _send_lobby_profile() -> void:
    if is_online and not is_host:
        var entry := local_lobby_entry()
        _lobby_sent_sig = JSON.stringify(entry)
        rpc_id(1, "net_lobby_profile", entry)

## Lobby mein equip/loadout badle to roster refresh (poll se bhi chalta
## hai; match shuru hone ke baad profile match.gd sambhalta hai).
func refresh_local_lobby() -> void:
    if not is_online or lobby_match_started:
        return
    if is_host:
        var entry := local_lobby_entry()
        var sig := JSON.stringify(entry)
        if sig != _lobby_sent_sig:
            _lobby_sent_sig = sig
            lobby_roster["1"] = entry
            _broadcast_lobby_roster()
    elif not multiplayer.get_peers().is_empty():
        var entry2 := local_lobby_entry()
        if JSON.stringify(entry2) != _lobby_sent_sig:
            _send_lobby_profile()

## Host START: sab doston ko match mein bulao (lobby se loading).
func announce_match_start() -> void:
    if not is_host:
        return
    lobby_match_started = true
    _broadcast_lobby_roster()
    print("[NET] lobby match start announced peers=",
        multiplayer.get_peers().size())

## Client match node tayyar: host tab hi roster bhejta hai jab guest ka
## match node ban chuka ho (lobby se aane par race khatam).
func set_match_ready() -> void:
    _match_ready_local = true
    if is_online and not is_host \
            and not multiplayer.get_peers().is_empty():
        rpc_id(1, "net_client_match_ready")

func ready_peers() -> Array:
    return _ready_peers.keys()

@rpc("any_peer", "call_remote", "reliable")
func net_lobby_profile(entry: Dictionary) -> void:
    if not is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    if sender <= 1:
        return
    # Child BG: identical-profile guard AW ka tha, lekin do profiles
    # alternate karke bhejne par har RPC poora roster broadcast karta
    # tha. Legit refresh poll 1.5 s par hai; 500 ms hadd kaafi hai.
    var now_ms := Time.get_ticks_msec()
    if now_ms - int(_lobby_profile_at.get(sender, -10000)) < 500:
        return
    _lobby_profile_at[sender] = now_ms
    var clean := sanitize_lobby_entry(entry)
    # Child AW: identical profile dobara bhejne par poora roster
    # broadcast nahi (spam amplification); asal tabdeeli waisi hi.
    if lobby_roster.get(str(sender), {}) == clean:
        return
    lobby_roster[str(sender)] = clean
    print("[NET] lobby profile peer=", sender, " name=",
        lobby_roster[str(sender)]["name"], " roster=",
        lobby_roster.size())
    _broadcast_lobby_roster()

@rpc("authority", "call_remote", "reliable")
func net_lobby_roster(roster: Dictionary, started: bool) -> void:
    if is_host:
        return
    lobby_roster = roster
    var was_started := lobby_match_started
    lobby_match_started = started
    lobby_roster_changed.emit()
    if started and not was_started:
        lobby_match_starting.emit()

@rpc("any_peer", "call_remote", "reliable")
func net_client_match_ready() -> void:
    if not is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    if sender > 1 and not _ready_peers.has(sender):
        _ready_peers[sender] = true
        print("[NET] client match ready peer=", sender)
        client_match_ready.emit(sender)

func _process(delta: float) -> void:
    if is_online and not lobby_match_started:
        _lobby_poll_t -= delta
        if _lobby_poll_t <= 0.0:
            _lobby_poll_t = 1.5
            refresh_local_lobby()
    if _reconnect_t > 0.0:
        _reconnect_t -= delta
        if _reconnect_t <= 0.0 and not is_host and last_join_ip != "":
            # Child AW: create_client fail ho to connection_failed
            # signal nahi aata tha -- reconnect hamesha ke liye atka
            # rehta tha. Fail ko bhi retry queue mein dalo.
            if join_game(last_join_ip, true) != OK:
                _maybe_reconnect()
    # host: answer discovery ping probes (room-list RTT)
    if is_host and _host_listen:
        # v4.5 hang audit: cap packets/frame -- a LAN flood otherwise
        # spins this loop (JSON parse per packet) for the whole frame;
        # leftovers stay queued for next frame / drop in the UDP buffer.
        var host_budget := 32
        while host_budget > 0 and _host_listen.get_available_packet_count() > 0:
            host_budget -= 1
            var pkt := _host_listen.get_packet()
            if pkt.size() > 512:
                continue  # discovery packets are tiny; drop junk fast
            var from_ip := _host_listen.get_packet_ip()
            var from_port := _host_listen.get_packet_port()
            var data = JSON.parse_string(pkt.get_string_from_utf8())
            if data is Dictionary and data.get("game") == "depot_yard_tdm" \
                    and (data.get("ping") is int or data.get("ping") is float):
                _host_listen.set_dest_address(from_ip, from_port)
                _host_listen.put_packet(JSON.stringify(
                    {"game": "depot_yard_tdm", "pong": data["ping"]}).to_utf8_buffer())
    if is_host and _broadcast_peer:
        _broadcast_timer -= delta
        if _broadcast_timer <= 0.0:
            _broadcast_timer = 1.0
            var info := {"game": "depot_yard_tdm", "name": room_name, "port": PORT,
                "players": multiplayer.get_peers().size() + 1}
            _broadcast_peer.put_packet(JSON.stringify(info).to_utf8_buffer())
    if _listen_peer:
        var listen_budget := 32  # v4.5 hang audit: see host loop above
        while listen_budget > 0 and _listen_peer.get_available_packet_count() > 0:
            listen_budget -= 1
            var pkt := _listen_peer.get_packet()
            if pkt.size() > 512:
                continue
            var ip := _listen_peer.get_packet_ip()
            var data = JSON.parse_string(pkt.get_string_from_utf8())
            if data is Dictionary and data.get("game") == "depot_yard_tdm":
                if data.has("pong"):
                    # AK: only accept the pong for the probe we sent --
                    # a stale/spoofed pong showed a lying RTT column.
                    if rooms.has(ip) and _ping_sent.has(ip) \
                            and (data["pong"] is int or data["pong"] is float) \
                            and int(data["pong"]) == int(_ping_sent[ip]):
                        rooms[ip]["ping"] = clampi(
                            Time.get_ticks_msec() - int(_ping_sent[ip]), 0, 9999)
                        _ping_sent.erase(ip)
                elif rooms.has(ip) or rooms.size() < 32:
                    # cap: spoofed source IPs must not grow rooms forever
                    var old_ping := int(rooms.get(ip, {}).get("ping", -1))
                    # Unauthenticated LAN JSON: never trust types --
                    # a dict/array "name" crashed the room-list button
                    # text build, a huge "players" lied in the UI.
                    var rname := String(data.get("name", "Room")) \
                        if data.get("name") is String else "Room"
                    var rplayers := clampi(int(data.get("players", 1)), 0, 8) \
                        if (data.get("players") is int \
                            or data.get("players") is float) else 1
                    rooms[ip] = {"name": rname.strip_edges().substr(0, 32),
                        "players": rplayers,
                        "time": Time.get_ticks_msec(), "ping": old_ping}
        var now := Time.get_ticks_msec()
        for ip in rooms.keys():
            if now - int(rooms[ip]["time"]) > 3500:
                rooms.erase(ip)
                _ping_sent.erase(ip)
        # ping every known room every 2 s for the list RTT column
        _ping_probe_t -= delta
        if _ping_probe_t <= 0.0:
            _ping_probe_t = 2.0
            for ip in rooms:
                _ping_sent[ip] = now
                _listen_peer.set_dest_address(ip, DISCOVERY_PORT)
                _listen_peer.put_packet(JSON.stringify(
                    {"game": "depot_yard_tdm", "ping": now}).to_utf8_buffer())
