extends Node
# Root: lobby <-> match switching + headless test hooks.

const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")
const UpdaterScript := preload("res://scripts/updater.gd")

var _lobby: CanvasLayer
var _match: Node3D

# LAN join retry: the first handshake can fail outright while the host
# is still building its match (WS upgrade unanswered / ENet no reply),
# and Net only auto-reconnects joins that connected once. Retry a
# fresh, never-connected join a few times (the pattern the lan_v09
# harness uses) so one tap on JOIN is enough. Guards: never for the
# host, never after a successful connect (Net's reconnect owns drops
# after that), never after leave/cancel (Net.is_online goes off).
var _join_ever_connected := false
var _join_retries_left := 0
var _join_retry_wait := 0.0
var _join_attempt_age := 0.0
var _join_was_online := false

func _ready() -> void:
    randomize()
    Net.connected_to_host.connect(func():
        _join_ever_connected = true
        _join_retries_left = 0
        _join_retry_wait = 0.0)
    Net.connection_failed.connect(_on_join_failed)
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
    if opts.has("--difficulty"):
        # QA/sim only: in-memory, never saved over the player's setting
        GS.settings["bot_difficulty"] = String(opts["--difficulty"])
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

func _on_join_failed() -> void:
    if _join_ever_connected or _join_retries_left <= 0 \
            or _join_retry_wait > 0.0:
        return
    if Net.is_online and not Net.is_host and Net.last_join_ip != "" \
            and multiplayer.get_peers().is_empty():
        _join_retry_wait = 1.2  # host may still be building its match

func _retry_join() -> void:
    if _join_ever_connected or _join_retries_left <= 0:
        return
    if not Net.is_online or Net.is_host or Net.last_join_ip == "" \
            or not multiplayer.get_peers().is_empty():
        return
    _join_retries_left -= 1
    _join_attempt_age = 0.0
    print("[NET] join retry to ", Net.last_join_ip,
        " (left ", _join_retries_left, ")")
    Net.join_game(Net.last_join_ip)

func _process(delta: float) -> void:
    var joining := Net.is_online and not Net.is_host \
            and Net.last_join_ip != ""
    if not joining:
        _join_was_online = false
        _join_ever_connected = false
        _join_retries_left = 0
        _join_retry_wait = 0.0
        _join_attempt_age = 0.0
        return
    if not _join_was_online:
        _join_was_online = true
        _join_ever_connected = false
        _join_retries_left = 4
        _join_retry_wait = 0.0
        _join_attempt_age = 0.0
    if _join_ever_connected or not multiplayer.get_peers().is_empty():
        return
    _join_attempt_age += delta
    if _join_retry_wait > 0.0:
        _join_retry_wait -= delta
        if _join_retry_wait <= 0.0:
            _retry_join()
    elif _join_attempt_age >= 6.0:
        _retry_join()  # handshake hung with no failure signal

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
    var lane_samples := [[0, 0, 0], [0, 0, 0]]  # alive bots per lane, summed
    while t < max_seconds:
        await get_tree().create_timer(2.0).timeout
        t += 2.0
        if _match:
            print("[SIM] t=", int(t), " score=", _match.score[0], "-", _match.score[1],
                " alive=", _match.players.filter(func(p): return p.alive).size())
            for p in _match.players:
                if p.mode == "bot" and p.alive:
                    lane_samples[p.team][clampi(p.bot_lane, 0, 2)] += 1
            if int(t) % 20 == 0:
                for p in _match.players:
                    print("[SIM]   ", p.pname, " team=", p.team, " pos=", p.global_position.round(), " hp=", int(p.health), " wp=", p.weapon_id)
            if _match.match_over:
                print("[SIM] FINAL score=", _match.score[0], "-", _match.score[1])
                _sim_summary(t, lane_samples)
                get_tree().quit()
                return
    print("[SIM] TIMEOUT score=", _match.score[0], "-", _match.score[1])
    _sim_summary(t, lane_samples)
    get_tree().quit()

## v1.9 bot calibration readout: accuracy / TTK / reaction / lanes /
## grenades / heals + kill rate -> first-to-40 length estimate.
func _sim_summary(t: float, lane_samples: Array) -> void:
    if not _match:
        return
    var shots := 0
    var hits := 0
    var kills := 0
    for p in _match.players:
        shots += p.shots_fired
        hits += p.shots_hit
        kills += p.kills
        print("[SIMSTATS] ", p.pname, " team=", p.team, " lane=", p.bot_lane,
            " role=", p.bot_role, " wp=", p.weapon_id, " K=", p.kills,
            " D=", p.deaths, " shots=", p.shots_fired, " hit=", p.shots_hit,
            " acc=", snappedf(100.0 * float(p.shots_hit)
                / maxf(1.0, float(p.shots_fired)), 0.1), "% dmg=",
            int(p.damage_dealt), " grenades_left=", p.grenades)
    var bs: Dictionary = _match.bot_stats
    var play_t := maxf(1.0, t - 3.0)  # minus countdown
    var total_score: int = _match.score[0] + _match.score[1]
    print("[SIMSTATS] difficulty=", GS.settings.get("bot_difficulty", "normal"),
        " x", _match.bot_difficulty, " play_s=", int(play_t),
        " score=", _match.score[0], "-", _match.score[1],
        " shots=", shots, " hits=", hits,
        " acc=", snappedf(100.0 * float(hits) / maxf(1.0, float(shots)), 0.1),
        "% kills=", kills,
        " kills_per_min=", snappedf(60.0 * float(total_score) / play_t, 0.01),
        " est_first40_min=", snappedf(40.0 * play_t / 60.0
            / maxf(1.0, float(maxi(_match.score[0], _match.score[1]))), 0.1))
    print("[SIMSTATS] reaction_s avg=", _avg(bs["reaction_samples"]),
        " med=", _median(bs["reaction_samples"]),
        " n=", bs["reaction_samples"].size(),
        " ttk_s avg=", _avg(bs["ttk_samples"]),
        " med=", _median(bs["ttk_samples"]),
        " n=", bs["ttk_samples"].size())
    print("[SIMSTATS] lane_picks=", bs["lane_picks"],
        " lane_samples=", lane_samples,
        " grenade_throws=", bs["grenade_throws"],
        " grenade_dmg=", int(bs["grenade_dmg"]),
        " grenade_kills=", bs["grenade_kills"],
        " grenade_self_dmg=", int(bs["grenade_self_dmg"]),
        " grenade_blocked=", bs["grenade_blocked"],
        " heals=", bs["heals"])

func _avg(samples: Array) -> float:
    if samples.is_empty():
        return -1.0
    var s := 0.0
    for v in samples:
        s += float(v)
    return snappedf(s / samples.size(), 0.001)

func _median(samples: Array) -> float:
    if samples.is_empty():
        return -1.0
    var sorted := samples.duplicate()
    sorted.sort()
    return snappedf(float(sorted[sorted.size() / 2]), 0.001)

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
