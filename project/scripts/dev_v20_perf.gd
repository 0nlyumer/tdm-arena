extends Node
# Dev harness (not part of the game): v2.0.0 perf profile.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v20_perf.tscn --resolution 854x480 -- \
#   --mode=views|ab|load --tag=before
# views: draws/prims/objects + median frame ms, 4 tiers x 3 views,
#        8-player bots match frozen in countdown, own camera.
# ab:    Balanced lane cost split (shadows / players / transparent).
# load:  Sfx eager-load time + prewarm + prewarmed match start.

const MatchScript := preload("res://scripts/match.gd")

var _tag := "run"
var _mode := "views"
var _tier := ""
var _m: Node

const VIEWS := [
	["overview", Vector3(0, 34, 38), Vector3(0, 0, 0), 55.0],
	["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
	["interior", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6), 58.0],
]

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
		if a.begins_with("--tier="):
			_tier = a.trim_prefix("--tier=").replace("_", " ")
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	match _mode:
		"ab":
			await _ab()
		"load":
			await _load()
		"census":
			await _census()
		_:
			await _views()
	print("[V20] DONE mode=", _mode, " tag=", _tag)
	get_tree().quit()

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _set_tier(tier: String) -> void:
	GS.settings["graphics_tier"] = tier
	GS.apply_graphics()
	EnvironmentSetup.apply_current(self)

func _start_match() -> Node:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	return m

func _frame_ms(samples := 10) -> float:
	var times: Array = []
	var last := Time.get_ticks_usec()
	for i in range(samples):
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
	times.sort()
	return times[times.size() / 2]

func _measure(label: String) -> void:
	await _wait(0.25)
	await RenderingServer.frame_post_draw
	var draws := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	var ms := await _frame_ms()
	print("[V20] ", label, " draws=", draws, " prims=", prims,
		" objects=", objs, " frame_ms_med=", snappedf(ms, 0.1))

func _views() -> void:
	_set_tier("Balanced")
	_m = _start_match()
	await _wait(0.8)
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	for tier in ([_tier] if _tier != "" else ["Smooth", "Balanced", "HD", "Ultra HD"]):
		_set_tier(tier)
		for v in VIEWS:
			cam.fov = v[3]
			cam.position = v[1]
			cam.look_at(v[2], Vector3.UP)
			await _measure("tier=%s view=%s" % [tier, v[0]])
			if tier == "Balanced":
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.save_png("res://../screenshots/v20-%s-%s.png" % [_tag, v[0]])

func _ab() -> void:
	_set_tier("Balanced")
	_m = _start_match()
	await _wait(0.8)
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	var v: Array = VIEWS[1]  # lane
	cam.fov = v[3]
	cam.position = v[1]
	cam.look_at(v[2], Vector3.UP)
	await _measure("ab=baseline-lane")
	var layers: Array = []
	var st: Array = [_m]
	while not st.is_empty():
		var nn: Node = st.pop_back()
		if nn is CanvasLayer:
			layers.append(nn)
		for c in nn.get_children():
			st.append(c)
	for l in layers:
		(l as CanvasLayer).visible = false
	print("[V20] canvas_layers=", layers.size())
	await _measure("ab=hud-hidden")
	for l in layers:
		(l as CanvasLayer).visible = true
	# shadows off
	for n in get_tree().get_nodes_in_group("environment_setup"):
		(n as EnvironmentSetup).sun.shadow_enabled = false
	await _measure("ab=shadows-off")
	for n in get_tree().get_nodes_in_group("environment_setup"):
		(n as EnvironmentSetup).sun.shadow_enabled = true
	# players hidden (skinning + gear cost)
	for p in _m.players:
		(p as Node3D).visible = false
	await _measure("ab=players-hidden")
	for p in _m.players:
		(p as Node3D).visible = true
	# transparent materials hidden (overdraw census)
	var hidden: Array = []
	var stack: Array = [_m]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh:
				for s in range(mi.mesh.get_surface_count()):
					var mat := mi.get_surface_override_material(s)
					if mat == null:
						mat = mi.mesh.surface_get_material(s)
					if mat is BaseMaterial3D and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
						mi.visible = false
						hidden.append(mi)
						break
		for c in n.get_children():
			stack.append(c)
	print("[V20] transparent_mesh_nodes=", hidden.size())
	await _measure("ab=transparent-hidden")
	for mi in hidden:
		(mi as MeshInstance3D).visible = true
	await _measure("ab=restored")


func _census() -> void:
	_set_tier("Balanced")
	_m = _start_match()
	await _wait(0.8)
	var rows: Array = []
	var stack: Array = [_m]
	var labels := 0
	var particles := 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label3D:
			labels += 1
		if n is GPUParticles3D or n is CPUParticles3D:
			particles += 1
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var tris := 0
			var transp := -1
			if mi.mesh:
				for sf in range(mi.mesh.get_surface_count()):
					var arr: Array = []
					if mi.mesh is ArrayMesh:
						arr = (mi.mesh as ArrayMesh).surface_get_arrays(sf)
					elif mi.mesh is PrimitiveMesh:
						arr = (mi.mesh as PrimitiveMesh).get_mesh_arrays()
					if arr.is_empty():
						continue
					var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
					var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					tris += (idx.size() if not idx.is_empty() else verts.size()) / 3
					var mat := mi.get_surface_override_material(sf)
					if mat == null:
						mat = mi.mesh.surface_get_material(sf)
					if mat is BaseMaterial3D:
						transp = maxi(transp, (mat as BaseMaterial3D).transparency)
			var under_player := false
			var p: Node = mi
			while p:
				if p in _m.players:
					under_player = true
					break
				p = p.get_parent()
			rows.append([tris, mi.name, mi.cast_shadow, transp,
				mi.visibility_range_end, under_player, mi.visible])
		for c in n.get_children():
			stack.append(c)
	rows.sort_custom(func(a, b): return a[0] > b[0])
	var tot := 0
	var ptot := 0
	var merged_n := 0
	var merged_t := 0
	for r in rows:
		tot += r[0]
		if r[5]:
			ptot += r[0]
		if String(r[1]).begins_with("Merged"):
			merged_n += 1
			merged_t += r[0]
	print("[V20] census mesh_nodes=", rows.size(), " total_tris=", tot,
		" player_tris=", ptot, " merged_surfaces=", merged_n,
		" merged_tris=", merged_t, " labels=", labels, " particles=", particles)

	# merged bucket + transparent breakdown
	var agg := {}
	var transp_rows: Array = []
	var stack2: Array = [_m]
	while not stack2.is_empty():
		var n: Node = stack2.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh:
			var mi := n as MeshInstance3D
			var mat := mi.mesh.surface_get_material(0)
			if mat is StandardMaterial3D:
				var sm := mat as StandardMaterial3D
				var tris := 0
				var arr: Array = (mi.mesh as ArrayMesh).surface_get_arrays(0) if mi.mesh is ArrayMesh else []
				if not arr.is_empty():
					var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
					tris = (idx.size() if not idx.is_empty() else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
				if mi.name.begins_with("Merged"):
					var k := "%s|r%.2f|m%.2f|e%s|sh%d|t%d|vis%.0f" % [
						sm.albedo_texture.resource_path.get_file() if sm.albedo_texture else "flat",
						sm.roughness, sm.metallic,
						str(sm.emission) if sm.emission_enabled else "-",
						mi.cast_shadow, sm.transparency, mi.visibility_range_end]
					if not agg.has(k):
						agg[k] = [0, 0]
					agg[k][0] += 1
					agg[k][1] += tris
				elif sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and mi.visible:
					transp_rows.append([tris, mi.name, sm.transparency,
						sm.albedo_texture.resource_path.get_file() if sm.albedo_texture else "flat"])
		for c in n.get_children():
			stack2.append(c)
	var keys: Array = agg.keys()
	keys.sort_custom(func(a, b): return agg[a][0] > agg[b][0])
	print("[V20] merged bucket kinds=", keys.size())
	for k in keys.slice(0, 25):
		print("[V20]   buckets=", agg[k][0], " tris=", agg[k][1], " ", k)
	transp_rows.sort_custom(func(a, b): return a[0] > b[0])
	print("[V20] transparent visible nodes=", transp_rows.size())
	for r in transp_rows.slice(0, 20):
		print("[V20]   transp tris=", r[0], " ", r[1], " mode=", r[2], " tex=", r[3])
	for r in rows.slice(0, 10):
		print("[V20]   tris=", r[0], " ", r[1], " shadow=", r[2],
			" transp=", r[3], " vis_end=", r[4], " player=", r[5], " vis=", r[6])

func _load() -> void:
	_set_tier("Balanced")
	# Sfx eager load: first _ensure() builds the node, _ready loads all clips.
	var t0 := Time.get_ticks_usec()
	var sfx_script: GDScript = load("res://scripts/sfx.gd")
	print("[V20] sfx_script_load_ms=", (Time.get_ticks_usec() - t0) / 1000.0)
	t0 = Time.get_ticks_usec()
	sfx_script.call("start_lobby_music")
	await _wait(0.05)
	print("[V20] sfx_first_ensure_ms(incl 50ms wait)=", (Time.get_ticks_usec() - t0) / 1000.0)
	var host := Node3D.new()
	add_child(host)
	t0 = Time.get_ticks_usec()
	var done: int = Player.prewarm_caches(host)
	print("[V20] cold_prewarm_ms=", (Time.get_ticks_usec() - t0) / 1000.0,
		" entries=", done)
	host.queue_free()
	t0 = Time.get_ticks_usec()
	_m = _start_match()
	print("[V20] prewarmed_match_start_ms=",
		(Time.get_ticks_usec() - t0) / 1000.0, " players=", _m.players.size())
	await _wait(0.3)
