extends Node
# Dev harness (not part of the game): v1.1.0 map-prim / LOD-fade /
# spawn-hitch measurements. Same views every run so before/after
# numbers are comparable.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v11_perf.tscn --resolution 1280x720 -- \
#   --mode=views|census|spawn|lod --tag=before
# views: 8-player bots match frozen in countdown, own camera.
# spawn: cold match-start time, then prewarm + warm match-start time
#        (second start in same process = caches warm; cold is first).

const MatchScript := preload("res://scripts/match.gd")

var _tag := "run"
var _mode := "views"

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
	GS.settings["graphics_tier"] = "Balanced"
	GS.apply_graphics()
	match _mode:
		"census":
			await _census()
		"spawn":
			await _spawn_timing()
		"spawncold":
			await _spawn_cold()
		"lod":
			await _lod_test()
		_:
			await _views()
	print("[V11] DONE mode=", _mode, " tag=", _tag)
	get_tree().quit()

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _mesh_tris(mesh: Mesh) -> int:
	var t := 0
	if mesh == null:
		return 0
	for s in range(mesh.get_surface_count()):
		var arrays: Array = []
		if mesh is ArrayMesh:
			arrays = (mesh as ArrayMesh).surface_get_arrays(s)
		elif mesh is PrimitiveMesh:
			arrays = (mesh as PrimitiveMesh).get_mesh_arrays()
		if arrays.is_empty():
			continue
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] \
			if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		t += (idx.size() if not idx.is_empty() else verts.size()) / 3
	return t

# ------------------------------------------------------------ census --
func _census() -> void:
	var world := Node3D.new()
	add_child(world)
	var t0 := Time.get_ticks_usec()
	MapBuilder.build(world)
	print("[V11] map_build_ms=", (Time.get_ticks_usec() - t0) / 1000.0)
	var rows: Array = []
	var total := 0
	var labels := 0
	var stack: Array = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label3D:
			labels += 1
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var tris := _mesh_tris(mi.mesh)
			total += tris
			var mat: Material = mi.mesh.surface_get_material(0) \
				if mi.mesh and mi.mesh.get_surface_count() > 0 else null
			var tex := ""
			if mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture:
				tex = (mat as StandardMaterial3D).albedo_texture.resource_path.get_file()
			rows.append([tris, mi.name, tex, mi.visibility_range_begin,
				mi.visibility_range_end, mi.global_position])
		if n is MultiMeshInstance3D:
			var mmi := n as MultiMeshInstance3D
			var tris := _mesh_tris(mmi.multimesh.mesh) \
				* mmi.multimesh.instance_count
			total += tris
			rows.append([tris, mmi.name + " x" + str(mmi.multimesh.instance_count),
				"", 0.0, 0.0, Vector3.ZERO])
		for c in n.get_children():
			stack.append(c)
	rows.sort_custom(func(a, b): return a[0] > b[0])
	print("[V11] census total_tris=", total, " labels=", labels,
		" mesh_nodes=", rows.size())
	for r in rows.slice(0, 28):
		print("[V11]   tris=", r[0], " ", r[1], " tex=", r[2],
			" vis=", r[3], "..", r[4], " pos=", r[5])

# ------------------------------------------------------------- views --
func _start_match() -> Node:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	return m

func _views() -> void:
	var m := _start_match()
	await _wait(0.8)  # countdown: players frozen at spawns
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	var views := [
		["overview", Vector3(0, 34, 38), Vector3(0, 0, 0), 55.0],
		["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
		["spawn", Vector3(-27.5, 1.7, 0), Vector3(-36, 1.2, 0), 58.0],
		["warehouse", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6), 58.0],
		["tpp", Vector3(-19.0, 2.4, 9.5), Vector3(-6, 1.4, 0), 58.0],
	]
	for v in views:
		cam.fov = v[3]
		cam.position = v[1]
		cam.look_at(v[2], Vector3.UP)
		await _wait(0.5)
		await RenderingServer.frame_post_draw
		var draws := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var prims := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		var objs := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
		var img := get_viewport().get_texture().get_image()
		var path := "res://../screenshots/v11-%s-%s.png" % [_tag, v[0]]
		img.save_png(path)
		print("[V11] view=", v[0], " draws=", draws, " prims=", prims,
			" objects=", objs, " shot=", path)

# ------------------------------------------------------------- spawn --
func _spawn_timing() -> void:
	# cold: first match start in this process (map build + 8 spawns,
	# every gun/body merge cache cold)
	var t0 := Time.get_ticks_usec()
	var m := _start_match()
	var cold_ms := (Time.get_ticks_usec() - t0) / 1000.0
	print("[V11] cold_match_start_ms=", cold_ms, " players=", m.players.size())
	await _wait(0.5)
	# frame times right after spawn (first-spawn frame + next 10)
	var frames: Array = []
	var last := Time.get_ticks_usec()
	for i in range(12):
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
	print("[V11] post_spawn_frame_ms=", frames)
	m.queue_free()
	await _wait(0.5)
	# prewarm (no-op stub print if not implemented yet), then warm start
	var player_script: GDScript = load("res://scripts/player.gd")
	var has_prewarm := false
	for md in player_script.get_script_method_list():
		if String(md.get("name", "")) == "prewarm_caches":
			has_prewarm = true
	if has_prewarm:
		var host := Node3D.new()
		add_child(host)
		t0 = Time.get_ticks_usec()
		var done: int = player_script.call("prewarm_caches", host)
		print("[V11] prewarm_ms=", (Time.get_ticks_usec() - t0) / 1000.0,
			" entries=", done)
		host.queue_free()
	else:
		print("[V11] prewarm_caches NOT IMPLEMENTED")
	t0 = Time.get_ticks_usec()
	var m2 := _start_match()
	print("[V11] warm_match_start_ms=", (Time.get_ticks_usec() - t0) / 1000.0,
		" players=", m2.players.size())
	await _wait(0.3)
	# weapon-switch hitch: equip every gun on the local player
	var lp = m2.local_player
	for wid in Weapons.DATA:
		t0 = Time.get_ticks_usec()
		lp.switch_weapon(wid)
		print("[V11] switch_", wid, "_ms=",
			(Time.get_ticks_usec() - t0) / 1000.0)
	m2.queue_free()
	await _wait(0.3)

## True loading flow: prewarm first (cold caches), then match start.
func _spawn_cold() -> void:
	var host := Node3D.new()
	add_child(host)
	var t0 := Time.get_ticks_usec()
	var done: int = Player.prewarm_caches(host)
	print("[V11] cold_prewarm_ms=", (Time.get_ticks_usec() - t0) / 1000.0,
		" entries=", done)
	host.queue_free()
	t0 = Time.get_ticks_usec()
	var m := _start_match()
	print("[V11] prewarmed_match_start_ms=",
		(Time.get_ticks_usec() - t0) / 1000.0, " players=", m.players.size())
	await _wait(0.5)
	var lp = m.local_player
	for wid in Weapons.DATA:
		t0 = Time.get_ticks_usec()
		lp.switch_weapon(wid)
		print("[V11] switch_", wid, "_ms=",
			(Time.get_ticks_usec() - t0) / 1000.0)
	m.queue_free()
	await _wait(0.3)

# --------------------------------------------------------------- lod --
func _lod_test() -> void:
	var m := _start_match()
	await _wait(0.8)
	var bot = m.players[4]  # first red bot
	bot.set_physics_process(false)  # isolate from camera-distance driver
	print("[V11] lod bot=", bot.pname, " state=",
		bot.get("_lod_state"), " jitter=", bot.get("_lod_jitter"))
	if bot.has_method("_lod_update"):
		# walk the camera distance across both bands both ways and
		# print state: hysteresis = different switch points up vs down
		for d in [20.0, 17.5, 16.5, 15.5, 14.5, 10.0, 8.0, 7.5, 7.0,
				6.5, 6.0, 5.0, 6.5, 7.0, 7.5, 8.0, 10.0, 15.5, 16.5,
				17.5, 20.0]:
			bot._lod_update(d, 0.016, true)
			print("[V11] lod dist=", d, " state=", bot.get("_lod_state"))
		# crossfade: step time and report transparencies
		bot._lod_update(5.0, 0.016, true)
		for i in range(6):
			bot._lod_update(5.0, 0.05, true)
			var tr: Array = []
			for mi in bot.get("_lod_body"):
				tr.append(snappedf((mi as GeometryInstance3D).transparency, 0.01))
			print("[V11] lod fade step=", i, " state=", bot.get("_lod_state"),
				" body_transparency=", tr)
	else:
		print("[V11] _lod_update NOT IMPLEMENTED")
	m.queue_free()
	await _wait(0.3)
