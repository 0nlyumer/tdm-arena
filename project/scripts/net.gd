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

func _ready() -> void:
    multiplayer.peer_connected.connect(func(id): peer_joined.emit(id))
    multiplayer.peer_disconnected.connect(func(id): peer_left.emit(id))
    multiplayer.connected_to_server.connect(func():
        _ever_connected = true
        if _reconnecting_active:
            _reconnecting_active = false
            _reconnect_left = 0
            print("[NET] reconnected to ", last_join_ip)
            reconnected.emit()
        connected_to_host.emit())
    multiplayer.connection_failed.connect(func():
        connection_failed.emit()
        _maybe_reconnect())
    multiplayer.server_disconnected.connect(func():
        print("[NET] host lost")
        host_lost.emit()
        _maybe_reconnect())

func host_game(p_room_name: String) -> int:
    var peer: MultiplayerPeer
    var err: int
    if use_ws:
        peer = WebSocketMultiplayerPeer.new()
        err = peer.create_server(PORT)
    else:
        peer = ENetMultiplayerPeer.new()
        err = peer.create_server(PORT, 7)
    if err != OK:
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
    # answer room-list ping probes so joiners see a real RTT
    _host_listen = PacketPeerUDP.new()
    if _host_listen.bind(DISCOVERY_PORT) != OK:
        _host_listen = null  # discovery ping just won't answer; join still works
    _broadcast_peer = PacketPeerUDP.new()
    _broadcast_peer.set_broadcast_enabled(true)
    _broadcast_peer.set_dest_address("255.255.255.255", DISCOVERY_PORT)
    print("[NET] Hosting room '", room_name, "' on port ", PORT, " local IPs: ", get_local_ips())
    return OK

func join_game(ip: String, is_reconnect := false) -> int:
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

func _process(delta: float) -> void:
    if _reconnect_t > 0.0:
        _reconnect_t -= delta
        if _reconnect_t <= 0.0 and not is_host and last_join_ip != "":
            join_game(last_join_ip, true)
    # host: answer discovery ping probes (room-list RTT)
    if is_host and _host_listen:
        while _host_listen.get_available_packet_count() > 0:
            var pkt := _host_listen.get_packet()
            var from_ip := _host_listen.get_packet_ip()
            var from_port := _host_listen.get_packet_port()
            var data = JSON.parse_string(pkt.get_string_from_utf8())
            if data is Dictionary and data.get("game") == "depot_yard_tdm" \
                    and data.has("ping"):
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
        while _listen_peer.get_available_packet_count() > 0:
            var pkt := _listen_peer.get_packet()
            var ip := _listen_peer.get_packet_ip()
            var data = JSON.parse_string(pkt.get_string_from_utf8())
            if data is Dictionary and data.get("game") == "depot_yard_tdm":
                if data.has("pong"):
                    if rooms.has(ip) and _ping_sent.has(ip):
                        rooms[ip]["ping"] = Time.get_ticks_msec() - int(_ping_sent[ip])
                        _ping_sent.erase(ip)
                else:
                    var old_ping := int(rooms.get(ip, {}).get("ping", -1))
                    rooms[ip] = {"name": data.get("name", "Room"),
                        "players": data.get("players", 1),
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
