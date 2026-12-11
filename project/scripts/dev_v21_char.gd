extends Node
# Dev harness (not part of the game): v2.1.0 character perf + look.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v21_char.tscn \
#   --resolution 854x480 -- --mode=census|shots --tag=before|after
# census: per-player draws/prims/shadow casters by category + distance
#         band totals + 8-player lane A/B (baseline/players-hidden).
# shots:  v21-<tag>-face|lobby|near|far|sprint.png + cloth sway sample.
# Restores the original save byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")

var _mode := "census"
var _tag := "run"
var _cam: Camera3D
var _m: Node

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
	seed(4242)
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("[V21] WATCHDOG quit")
		get_tree().quit(9))
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["style"] = "Realistic"
	GS.settings["fpp"] = false
	GS.apply_graphics()
	if _mode == "shots":
		await _shots()
	else:
		await _census()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V21] DONE mode=", _mode, " tag=", _tag)
	get_tree().quit(0)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _start_match() -> Node:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	return m

func _measure(label: String) -> void:
	await _wait(0.3)
	await RenderingServer.frame_post_draw
	var draws := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("[V21] ", label, " draws=", draws, " prims=", prims)

func _tris(mi: MeshInstance3D) -> int:
	var tris := 0
	if mi.mesh == null:
		return 0
	for sf in range(mi.mesh.get_surface_count()):
		var arr: Array = []
		if mi.mesh is ArrayMesh:
			arr = (mi.mesh as ArrayMesh).surface_get_arrays(sf)
		elif mi.mesh is PrimitiveMesh:
			arr = (mi.mesh as PrimitiveMesh).get_mesh_arrays()
		if arr.is_empty():
			continue
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] \
			if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		tris += (idx.size() if not idx.is_empty() else verts.size()) / 3
	return tris

# Category key for one mesh under a player: body0/1/2, gear-<holder>,
# gun0/1/2-<group>, other-<name>. Invisible originals are skipped by
# the caller except LOD bodies/guns (kept for band math).
func _category(mi: MeshInstance3D) -> String:
	var nm := String(mi.name)
	if nm == "PerfMergedBody":
		return "body0"
	if nm.begins_with("PerfMergedBodyLOD"):
		return "body" + nm.trim_prefix("PerfMergedBodyLOD")
	if nm == "PerfMergedGear":
		var holder := mi.get_parent()
		var hname := "?"
		if holder and holder.get_parent():
			hname = String(holder.get_parent().name)
		return "gear-" + hname
	var p: Node = mi.get_parent()
	while p:
		var pn := String(p.name)
		if pn.begins_with("GunLOD"):
			return "gun" + pn.trim_prefix("GunLOD") + "-" + nm
		p = p.get_parent()
	return "other-" + nm

func _census() -> void:
	_m = _start_match()
	await _wait(1.0)
	_cam = Camera3D.new()
	_cam.far = 600.0
	_cam.fov = 58.0
	add_child(_cam)
	_cam.current = true
	_cam.position = Vector3(-23.5, 2.1, 7.5)
	_cam.look_at(Vector3(-6, 1.7, -1), Vector3.UP)
	await _measure("lane-baseline")
	for p in _m.players:
		(p as Node3D).visible = false
	await _measure("lane-players-hidden")
	for p in _m.players:
		(p as Node3D).visible = true
	# per-player census (all LOD copies listed; band math picks one)
	var band_tot := {4.0: [0, 0, 0], 10.0: [0, 0, 0],
		20.0: [0, 0, 0], 30.0: [0, 0, 0]}  # dist -> [draws, prims, shadow_draws]
	for p in _m.players:
		var cats := {}
		var stack: Array = [p]
		var labels := 0
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n is Label3D and (n as Node3D).visible:
				labels += 1
			if n is MeshInstance3D and (n as MeshInstance3D).mesh:
				var mi := n as MeshInstance3D
				var cat := _category(mi)
				# hidden originals / inactive LOD copies still count
				# for band math; truly-hidden non-LOD parts do not
				var is_lod := cat.begins_with("body") or cat.begins_with("gun")
				if mi.visible or is_lod:
					if not cats.has(cat):
						cats[cat] = [0, 0, 0, mi.visibility_range_end,
							mi.cast_shadow]
					cats[cat][0] += mi.mesh.get_surface_count()
					cats[cat][1] += _tris(mi)
					if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
						cats[cat][2] += mi.mesh.get_surface_count()
			for c in n.get_children():
				stack.append(c)
		var keys: Array = cats.keys()
		keys.sort()
		var line := "[V21] player=%s team=%d weapon=%s labels=%d" % [
			p.pname, p.team, p.weapon_id, labels]
		for k in keys:
			line += " %s:s%d/t%d/sh%d/vis%.0f" % [k, cats[k][0],
				cats[k][1], cats[k][2], cats[k][3]]
		print(line)
		# band totals: body/gun level by distance, gear by vis_end
		for dist in band_tot:
			var level := 0 if dist < 7.0 else (1 if dist < 16.0 else 2)
			var glevel := 0 if dist < 4.8 else (1 if dist < 13.0 else 2)
			for k in keys:
				var take := false
				if k.begins_with("body"):
					take = k == "body" + str(level)
				elif k.begins_with("gun"):
					take = k.begins_with("gun" + str(glevel) + "-")
				elif k.begins_with("gear-") or k.begins_with("other-"):
					var vis: float = cats[k][3]
					take = vis <= 0.0 or dist < vis
				if take:
					band_tot[dist][0] += cats[k][0]
					band_tot[dist][1] += cats[k][1]
					band_tot[dist][2] += cats[k][2]
			band_tot[dist][0] += labels  # nameplate (vis 40 m)
	for dist in band_tot:
		print("[V21] band dist=%.0fm 8players draws=%d prims=%d shadow_draws=%d per_player_draws=%.1f" % [
			dist, band_tot[dist][0], band_tot[dist][1], band_tot[dist][2],
			float(band_tot[dist][0]) / 8.0])

func _shot(name: String) -> void:
	if _cam:
		_cam.current = true
	await RenderingServer.frame_post_draw
	if _cam:
		_cam.current = true
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/v21-%s-%s.png" % [_tag, name]
	var err := img.save_png(path)
	var draws := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("[V21SHOT] ", path, " err=", err, " draws=", draws, " prims=", prims)

func _park_others(m, keep: Array) -> void:
	var park := 0
	for p in m.players:
		if p in keep:
			continue
		p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
		p.global_position = Vector3(-34.0, 0.1, 5.6 - float(park % 4) * 1.5)
		p.velocity = Vector3.ZERO
		p.visible = false
		park += 1

func _shots() -> void:
	_m = _start_match()
	await _wait(3.8)  # countdown over
	_cam = Camera3D.new()
	_cam.far = 300.0
	_m.add_child(_cam)
	_cam.current = true
	# hide HUD + stop the local TPP camera reclaiming the viewport
	var stack: Array = [_m]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CanvasLayer:
			(n as CanvasLayer).visible = false
		if n is Label3D:
			(n as Label3D).visible = false
		for c in n.get_children():
			stack.append(c)
	var lp = _m.local_player
	if lp._camera:
		lp._camera.current = false
	var bot = null
	for p in _m.players:
		if p.mode == "bot" and p.team != lp.team:
			bot = p
			break
	# --- face + lobby distance via preview (lobby == match look)
	_park_others(_m, [])
	lp.visible = false
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	preview.position = Vector3(0, 0.02, 11.5)
	preview.rotation.y = 0.45
	_m.add_child(preview)
	await _wait(0.4)
	preview.set_process(false)
	var anim = preview.get("_anim")
	if anim:
		anim.seek(0.4, true)
		anim.speed_scale = 0.0
	for n in preview.find_children("*", "Node", true, false):
		if n.name == "LifeRig":
			n.set_process(false)
	_cam.fov = 38.0
	_cam.global_position = Vector3(0.62, 1.62, 12.62)
	_cam.look_at(Vector3(0, 1.50, 11.5), Vector3.UP)
	await _wait(0.25)
	await _shot("face")
	_cam.fov = 42.0
	_cam.global_position = Vector3(1.5, 1.55, 14.3)
	_cam.look_at(Vector3(0, 1.0, 11.5), Vector3.UP)
	await _wait(0.25)
	await _shot("lobby")
	preview.visible = false
	# --- near (4 m, LOD0) + far (28 m, LOD2 + gear culled) bot
	bot.visible = true
	bot.frozen = true
	bot.alive = true
	bot.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	bot.global_position = Vector3(0, 0.1, 11.5)
	bot.rotation.y = 0.4  # model faces +z: 3/4 to camera
	bot.velocity = Vector3.ZERO
	_cam.fov = 50.0
	_cam.global_position = Vector3(1.6, 1.6, 15.2)
	_cam.look_at(Vector3(0, 1.05, 11.5), Vector3.UP)
	bot._lod_update(4.0, 0.0, true)
	await _wait(0.35)
	await _shot("near")
	# far: same bot down the south lane, back 3/4 to camera (pack read)
	bot.global_position = Vector3(0.0, 0.1, 11.5)
	bot.rotation.y = -2.6  # back 3/4 to camera (pack read)
	_cam.fov = 30.0
	_cam.global_position = Vector3(9.0, 24.0, 34.0)
	_cam.look_at(Vector3(0.0, 0.8, 11.5), Vector3.UP)
	bot._lod_update(28.5, 0.0, true)
	await _wait(0.35)
	print("[V21] far lod_state=", bot._lod_state)
	await _shot("far")
	bot.visible = false
	# --- sprint cloth sway: local player sprinting, side/back camera,
	# sample LifeRig sway-part rotation range while sprinting
	lp.visible = true
	lp.frozen = false
	lp.alive = true
	lp.health = 100.0
	lp.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	lp.global_position = Vector3(-24.0, 0.1, 11.5)
	lp.velocity = Vector3.ZERO
	lp.yaw = -PI / 2.0  # sprint +x down the south lane
	lp.rotation.y = -PI / 2.0
	lp.pitch = 0.0
	lp.stance = "stand"
	lp._apply_stance()
	if lp._spring:
		lp._spring.collision_mask = 0
	lp.touch_move = Vector2(0, -1)
	lp.touch_sprint = true
	await _wait(1.1)
	var rig = lp.get("_life_rig")
	var rot_min := Vector3(99, 99, 99)
	var rot_max := Vector3(-99, -99, -99)
	var t := 0.0
	while t < 1.2:
		_cam.fov = 52.0
		_cam.global_position = lp.global_position + Vector3(-2.8, 1.9, -2.2)
		_cam.look_at(lp.global_position + Vector3(0, 1.05, 0), Vector3.UP)
		_cam.current = true
		if rig:
			for spec in rig.get("_parts"):
				var node: Node3D = spec[0]
				if is_instance_valid(node):
					var r: Vector3 = node.rotation - spec[5]
					rot_min = rot_min.min(r)
					rot_max = rot_max.max(r)
		await _wait(0.1)
		t += 0.1
	await _shot("sprint")
	var rng := rot_max - rot_min
	print("[V21] sprint speed=", snappedf(Vector2(lp.velocity.x, lp.velocity.z).length(), 0.1),
		" sprinting=", lp.sprinting,
		" sway_rot_range_deg=", Vector3(snappedf(rad_to_deg(rng.x), 1),
			snappedf(rad_to_deg(rng.y), 1), snappedf(rad_to_deg(rng.z), 1)),
		" sway_parts=", rig.get("_parts").size() if rig else -1)
	lp.touch_move = Vector2.ZERO
	lp.touch_sprint = false
