extends Node
# Root: lobby <-> match switching + headless test hooks.

const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")
const UpdaterScript := preload("res://scripts/updater.gd")

var _lobby: CanvasLayer
var _match: Node3D

func _ready() -> void:
    randomize()
    var updater := CanvasLayer.new()
    updater.set_script(UpdaterScript)
    updater.layer = 50
    add_child(updater)
    var args := OS.get_cmdline_user_args()
    var opts := {}
    for a in args:
        if a.contains("="):
            var parts := a.split("=", true, 1)
            opts[parts[0]] = parts[1]
        else:
            opts[a] = "1"
    if opts.has("--ws"):
        Net.use_ws = true
    if opts.has("--target"):
        GS.match_target_score = int(opts["--target"])
    if opts.has("--sim"):
        start_match("sim")
        _sim_watch(float(opts.get("--sim-seconds", "180")))
    elif opts.has("--host-test"):
        Net.host_game("TestRoom")
        start_match("lan_host")
        _host_watch()
    elif opts.has("--join-test"):
        var ip := String(opts["--join-test"])
        Net.join_game(ip)
        start_match("lan_client")
        _client_watch()
    elif opts.has("--screenshot-lobby"):
        show_lobby()
        _screenshot(String(opts["--screenshot-lobby"]), 2.0)
    elif opts.has("--screenshot-match"):
        start_match("bots")
        _screenshot(String(opts["--screenshot-match"]), 4.0, true)
    else:
        show_lobby()

func show_lobby() -> void:
    if _match:
        _match.queue_free()
        _match = null
    if _lobby:
        _lobby.queue_free()
    _lobby = CanvasLayer.new()
    _lobby.set_script(LobbyScript)
    add_child(_lobby)
    _lobby.build(self)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

## prebuilt_map/map_info: v1.3.0 loading-screen chunked map build,
## adopted by the match as-is. Null on direct paths (sim/LAN tests),
## where the match builds synchronously as before.
func start_match(mode: String, prebuilt_map: Node3D = null,
        map_info: Dictionary = {}) -> void:
    if _lobby:
        _lobby.queue_free()
        _lobby = null
    if _match:
        _match.queue_free()
    _match = Node3D.new()
    _match.name = "Match"
    _match.set_script(MatchScript)
    add_child(_match)
    _match.start(mode, prebuilt_map, map_info)

func _screenshot(path: String, delay: float, walk_forward := false) -> void:
    await get_tree().create_timer(delay).timeout
    if walk_forward and _match and _match.local_player:
        _match.local_player.touch_move = Vector2(0, -1)
        await get_tree().create_timer(2.5).timeout
        _match.local_player.touch_move = Vector2.ZERO
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    var err := img.save_png(path)
    print("[SHOT] saved ", path, " err=", err, " size=", img.get_size())
    get_tree().quit()

func _sim_watch(max_seconds: float) -> void:
    var t := 0.0
    while t < max_seconds:
        await get_tree().create_timer(2.0).timeout
        t += 2.0
        if _match:
            print("[SIM] t=", int(t), " score=", _match.score[0], "-", _match.score[1],
                " alive=", _match.players.filter(func(p): return p.alive).size())
            if int(t) % 20 == 0:
                for p in _match.players:
                    print("[SIM]   ", p.pname, " team=", p.team, " pos=", p.global_position.round(), " hp=", int(p.health), " wp=", p.weapon_id)
            if _match.match_over:
                print("[SIM] FINAL score=", _match.score[0], "-", _match.score[1])
                get_tree().quit()
                return
    print("[SIM] TIMEOUT score=", _match.score[0], "-", _match.score[1])
    get_tree().quit()

func _host_watch() -> void:
    var t := 0.0
    var joined_at := -1.0
    while t < 60.0:
        await get_tree().create_timer(1.0).timeout
        t += 1.0
        if joined_at < 0.0 and multiplayer.get_peers().size() > 0:
            joined_at = t
            print("[NETTEST] HOST_SEES_PEER t=", t)
        if joined_at > 0.0 and t - joined_at >= 9.0:
            for p in _match.players:
                print("[NETTEST] HOST_PLAYER ", p.name, " ", p.pname, " team=", p.team,
                    " pos=", p.global_position, " hp=", p.health)
            print("[NETTEST] HOST_DONE score=", _match.score[0], "-", _match.score[1])
            get_tree().quit()
            return
    print("[NETTEST] HOST_TIMEOUT no peer")
    get_tree().quit()

func _client_watch() -> void:
    var t := 0.0
    var roster_at := -1.0
    while t < 60.0:
        await get_tree().create_timer(1.0).timeout
        t += 1.0
        if roster_at < 0.0 and _match and _match.local_player:
            roster_at = t
            print("[NETTEST] CLIENT_IN_MATCH t=", t, " players=", _match.players.size())
            _match.local_player.touch_move = Vector2(0, -1)  # walk forward (synced to host)
        if roster_at > 0.0 and t - roster_at >= 7.0:
            print("[NETTEST] CLIENT_MY_POS ", _match.local_player.global_position,
                " hp=", _match.local_player.health)
            for p in _match.players:
                print("[NETTEST] CLIENT_PLAYER ", p.name, " ", p.pname, " team=", p.team, " pos=", p.global_position)
            print("[NETTEST] CLIENT_DONE")
            get_tree().quit()
            return
    print("[NETTEST] CLIENT_TIMEOUT")
    get_tree().quit()
