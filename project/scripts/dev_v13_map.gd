extends Node
# Dev harness (not part of the game): v1.3.0 map-build prewarm +
# trees + indoor zones. Measures sync vs chunked map build, loading
# bar smoothness through the real lobby flow, prebuilt match start,
# zone_at() probes, and takes v13-map-*.png screenshots.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v13_map.tscn --resolution 1280x720

const MatchScript := preload("res://scripts/match.gd")
const LobbyScript := preload("res://scripts/lobby.gd")

var _stub_map: Node3D = null
var _stub_info: Dictionary = {}
var _stub_called := false

# lobby main_ref stub
func start_match(_mode: String, map_root: Node3D = null,
		info: Dictionary = {}) -> void:
	_stub_map = map_root
	_stub_info = info
	_stub_called = true
	print("[V13MAP] lobby handed over prebuilt map=", map_root != null,
		" spawns=", (info.get("spawns", {}) as Dictionary).size())

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var draws := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://../screenshots/v13-map-%s.png" % shot_name)
	print("[V13MAP] shot=", shot_name, " draws=", draws, " prims=", prims)

func _ready() -> void:
	var quick := "--mode=quick" in OS.get_cmdline_user_args()
	GS.settings["graphics_tier"] = "Balanced"
	GS.apply_graphics()
	# --- indoor zone probes (pure function, no map needed) ---
	for probe in [
			["warehouse", Vector3(0, 0.1, 5.5)],
			["warehouse_door", Vector3(8.7, 0.1, 0)],
			["hut_alpha", Vector3(-31, 0.1, 0)],
			["hut_bravo", Vector3(31, 0.1, -3)],
			["hut_roof", Vector3(-31, 3.8, 0)],
			["shed_north", Vector3(0, 0.1, -17)],
			["shed_south", Vector3(2, 0.1, 17)],
			["shed_front_open", Vector3(0, 0.1, 14.2)],
			["lane_outdoor", Vector3(-18, 0.1, 14)],
			["warehouse_roof", Vector3(0, 5.4, 0)]]:
		var z := Sfx.zone_at(probe[1])
		print("[V13MAP] zone ", probe[0], " mix=", snappedf(float(z[0]), 0.01),
			" name=", z[1])
	# --- sync build baseline ---
	if quick:
		await _chunked_shots()
		print("[V13MAP] DONE quick")
		get_tree().quit()
		return
	var world := Node3D.new()
	add_child(world)
	var t0 := Time.get_ticks_usec()
	MapBuilder.build(world)
	print("[V13MAP] sync_build_ms=",
		snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1))
	world.queue_free()
	await _wait(0.3)
	await _chunked_shots()
	# --- real lobby loading flow: bar smoothness + handover ---
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(0.4)
	var bar_samples: Array = []
	var worst_frame := [0.0]
	_sample_bar(lobby, bar_samples, worst_frame)
	lobby._start_with_loading("bots", 40)
	# grab the loading screen mid-build for the record
	var shot_guard := 0.0
	while lobby._loading_bar.value < 30.0 and shot_guard < 60.0:
		await get_tree().process_frame
		shot_guard += get_process_delta_time()
	await _shot("loading")
	var guard := 0.0
	while not _stub_called and guard < 90.0:
		await get_tree().process_frame
		guard += get_process_delta_time()
	print("[V13MAP] loading_done=", _stub_called,
		" bar_samples=", bar_samples.size(),
		" worst_frame_ms=", snappedf(worst_frame[0] * 1000.0, 0.1))
	var steps := 0
	var last := -1.0
	for s in bar_samples:
		if float(s) > last + 0.01:
			steps += 1
			last = float(s)
	print("[V13MAP] bar_increases=", steps, " bar_final=", last)
	lobby.queue_free()
	await _wait(0.2)
	# --- match start adopting the lobby-built map ---
	if _stub_map:
		var m := Node3D.new()
		m.name = "Match"
		m.set_script(MatchScript)
		add_child(m)
		m.start("bots", _stub_map, _stub_info)
		await _wait(1.2)
		print("[V13MAP] prebuilt match players=", m.players.size(),
			" local=", m.local_player != null)
		await _shot("spawn")
		# live zone check: local player spawns inside the alpha hut
		await _wait(1.0)
		var sfx = Sfx._inst
		print("[V13MAP] live_zone=", sfx.indoor_zone if sfx else "?",
			" indoor_mix=", snappedf(sfx.indoor_mix, 0.01) if sfx else -1)
		m.queue_free()
	print("[V13MAP] DONE")
	get_tree().quit()

func _count_frames(frames: Array, counting: Array) -> void:
	while counting[0]:
		await get_tree().process_frame
		frames[0] += 1

func _sample_bar(lobby: Node, samples: Array, worst: Array) -> void:
	var prev := Time.get_ticks_usec()
	while not _stub_called:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		worst[0] = maxf(worst[0], (now - prev) / 1000000.0)
		prev = now
		if lobby._loading_bar:
			samples.append(lobby._loading_bar.value)

func _chunked_shots() -> void:
	# --- chunked build + screenshots ---
	var map_root := Node3D.new()
	map_root.name = "Map"
	add_child(map_root)
	var frames := [0]
	var counting := [true]
	_count_frames(frames, counting)
	var t0 := Time.get_ticks_usec()
	await MapBuilder.build_chunked(map_root)
	counting[0] = false
	print("[V13MAP] chunked_wall_ms=",
		snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1),
		" frames_during=", frames[0])
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	var views := [
		["overview", Vector3(0, 34, 38), Vector3(0, 0, 0), 55.0],
		["trees", Vector3(-16, 2.6, -13), Vector3(-6, 3.6, -34), 55.0],
		["trees-east", Vector3(18, 2.8, -16), Vector3(48, 3.6, -10), 55.0],
		["apron", Vector3(18, 17, 12), Vector3(44, 0, 34), 55.0],
		["backdrop", Vector3(-30, 6, 26), Vector3(30, 4, -30), 58.0],
		["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
	]
	for v in views:
		cam.fov = v[3]
		cam.position = v[1]
		cam.look_at(v[2], Vector3.UP)
		await _wait(0.25)
		await _shot(v[0])
	map_root.queue_free()
	cam.queue_free()
	await _wait(0.3)

