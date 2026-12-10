extends Node
# Autoload "Net": ENet LAN host/join + UDP broadcast room discovery.

signal peer_joined(peer_id)
signal peer_left(peer_id)
signal connected_to_host
signal connection_failed

const PORT := 7777
const DISCOVERY_PORT := 7778

var is_host := false
var use_ws := false  # WebSocket (TCP) fallback when UDP is blocked
var is_online := false
var room_name := ""
var _broadcast_peer: PacketPeerUDP
var _listen_peer: PacketPeerUDP
var _broadcast_timer := 0.0
var rooms := {}  # ip -> {name, players, time}

func _ready() -> void:
    multiplayer.peer_connected.connect(func(id): peer_joined.emit(id))
    multiplayer.peer_disconnected.connect(func(id): peer_left.emit(id))
    multiplayer.connected_to_server.connect(func(): connected_to_host.emit())
    multiplayer.connection_failed.connect(func(): connection_failed.emit())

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
    _broadcast_peer = PacketPeerUDP.new()
    _broadcast_peer.set_broadcast_enabled(true)
    _broadcast_peer.set_dest_address("255.255.255.255", DISCOVERY_PORT)
    print("[NET] Hosting room '", room_name, "' on port ", PORT, " local IPs: ", get_local_ips())
    return OK

func join_game(ip: String) -> int:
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
    print("[NET] Joining ", ip, ":", PORT)
    return OK

func leave() -> void:
    if _broadcast_peer:
        _broadcast_peer.close()
        _broadcast_peer = null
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
                rooms[ip] = {"name": data.get("name", "Room"), "players": data.get("players", 1),
                    "time": Time.get_ticks_msec()}
        var now := Time.get_ticks_msec()
        for ip in rooms.keys():
            if now - int(rooms[ip]["time"]) > 3500:
                rooms.erase(ip)
