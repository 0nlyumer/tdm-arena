extends Node
# Dev harness (not part of the game): v1.2.0 comparison round 3 shots +
# functional probes (killcam, barks, indoor zone, ambience, bot tricks).
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v12_shots.tscn --resolution 1280x720

const MatchScript := preload("res://scripts/match.gd")

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var draws := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/v12-%s.png" % name
	img.save_png(path)
	print("[V12] shot=", name, " draws=", draws, " prims=", prims)

func _soldier(pos: Vector3, rot_y: float, look: Dictionary) -> Node3D:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = rot_y
	add_child(holder)
	var inst: Node3D = load("res://assets/models_v03/soldier_realistic.glb").instantiate()
	inst.scale = Vector3.ONE * 0.92
	holder.add_child(inst)
	var stack: Array = [inst]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is AnimationPlayer and (n as AnimationPlayer).has_animation("ready_idle"):
			(n as AnimationPlayer).play("ready_idle")
		for c in n.get_children():
			stack.append(c)
	CharacterLook.apply(holder, "woodland", Color(0.35, 0.45, 0.62),
		Color(0, 0, 0, 0), false, look)
	return holder

func _char_shots() -> void:
	var world := Node3D.new()
	add_child(world)
	MapBuilder.build(world)
	# left: visor goggles + code (box) pack; right: dome + trek GLB pack
	_soldier(Vector3(-24, 0, -0.85), PI / 2 - 0.3,
		{"helmet_style": "visor", "backpack_style": "box", "beard_style": "full"})
	_soldier(Vector3(-24, 0, 0.85), PI / 2 + 0.3,
		{"helmet_style": "dome", "backpack_style": "trek", "beard_style": "full"})
	var cam := Camera3D.new()
	cam.fov = 38.0
	add_child(cam)
	cam.position = Vector3(-20.7, 1.5, 0)
	cam.look_at(Vector3(-24, 1.05, 0), Vector3.UP)
	cam.current = true
	await _wait(0.4)
	await _shot("character")
	cam.position = Vector3(-27.3, 1.65, 0.6)
	cam.look_at(Vector3(-24, 1.0, 0), Vector3.UP)
	await _wait(0.4)
	await _shot("backpack")

func _ready() -> void:
	var mode := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			mode = a.trim_prefix("--mode=")
	GS.settings["graphics_tier"] = "Balanced"
	if mode == "char":
		await _char_shots()
		print("[V12] DONE char")
		get_tree().quit()
		return
	GS.apply_graphics()
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(0.8)  # countdown: frozen at spawns
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	if mode == "killcam":
		m.countdown_active = false
		for p in m.players:
			p.frozen = false
		await _wait(0.5)
		var lp2 = m.local_player
		var killer2 = null
		for p in m.players:
			if p.mode == "bot" and p.team != lp2.team:
				killer2 = p
				break
		killer2.global_position = Vector3(-14, 0.1, 3)
		lp2.global_position = Vector3(-18, 0.1, 0)
		m._kill(lp2, killer2, "viper", false)
		m._killcam_until += 30.0  # dev staging: hold for the slow renderer
		killer2.invincible_until = Time.get_ticks_msec() / 1000.0 + 30.0
		for i in range(40):
			await get_tree().process_frame
			if m._killcam_cam and m._killcam_cam.current:
				break
		print("[V12] killcam_count=", m.killcam_count,
			" cam_current=", m._killcam_cam.current if m._killcam_cam else false,
			" ring_visible=", m._killcam_ring.visible if m._killcam_ring else false,
			" bark_count=", m.bark_count)
		await _shot("killcam")
		await _wait(2.2)
		print("[V12] after respawn alive=", lp2.alive,
			" local_cam_current=", lp2.get_camera().current)
		print("[V12] DONE killcam")
		get_tree().quit()
		return
	var views := [
		["overview", Vector3(0, 34, 38), Vector3(0, 0, 0), 55.0],
		["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
		["warehouse", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6), 58.0],
		["backdrop", Vector3(-30, 6, 26), Vector3(30, 4, -30), 58.0],
	]
	for v in views:
		cam.fov = v[3]
		cam.position = v[1]
		cam.look_at(v[2], Vector3.UP)
		cam.current = true
		await _wait(0.15)
		await _shot(v[0])
	# character close: prefer a visor/goggles bot, else any bot
	var subject = null
	for p in m.players:
		if p.mode == "bot" and String(CharacterLook.bot_look(p.pname)
				.get("helmet_style", "")) == "visor":
			subject = p
			break
	if subject == null:
		subject = m.players[4]
	print("[V12] character subject=", subject.pname, " look=",
		CharacterLook.bot_look(subject.pname))
	for p in m.players:
		p.frozen = true
	subject.global_position = Vector3(-20, 0.05, 7.5)
	subject.rotation.y = 2.6
	subject.velocity = Vector3.ZERO
	m.hud.visible = false
	await _wait(0.3)
	var sp: Vector3 = subject.global_position
	var fwd: Vector3 = -subject.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	cam.fov = 40.0
	cam.position = sp + fwd * 2.6 + Vector3(0, 1.55, 0) \
		+ Vector3(-fwd.z, 0, fwd.x) * 0.7
	cam.look_at(sp + Vector3(0, 1.25, 0), Vector3.UP)
	cam.current = true
	await _wait(0.15)
	await _shot("character")
	# backpack rear three-quarter on the same subject
	cam.position = sp - fwd * 2.4 + Vector3(0, 1.7, 0) \
		+ Vector3(-fwd.z, 0, fwd.x) * 1.1
	cam.look_at(sp + Vector3(0, 1.05, 0), Vector3.UP)
	await _wait(0.15)
	await _shot("backpack")
	m.hud.visible = true
	for p in m.players:
		p.frozen = false
	# indoor zone probe: put the local player in the warehouse
	var lp = m.local_player
	lp.global_position = Vector3(0, 0.1, 5.5)
	await _wait(1.0)
	var sfx = Sfx._inst
	print("[V12] indoor_mix=", sfx.indoor_mix if sfx else -1,
		" amb_battle_db=", sfx.amb_battle_db if sfx else -99,
		" battle_playing=", sfx._amb_battle.playing if sfx else false,
		" industrial_playing=", sfx._amb_industrial.playing if sfx else false,
		" indoor_bus=", AudioServer.get_bus_index("Indoor"))
	lp.global_position = Vector3(-20, 0.1, 0)
	await _wait(0.8)
	print("[V12] outdoor indoor_mix=", sfx.indoor_mix if sfx else -1)
	# killcam probe: enemy bot kills local, shoot mid-killcam
	var killer = null
	for p in m.players:
		if p.mode == "bot" and p.team != lp.team:
			killer = p
			break
	killer.global_position = Vector3(-14, 0.1, 3)
	lp.global_position = Vector3(-18, 0.1, 0)
	m._kill(lp, killer, "viper", false)
	await _wait(1.35)
	print("[V12] killcam_count=", m.killcam_count,
		" cam_current=", m._killcam_cam.current if m._killcam_cam else false,
		" ring_visible=", m._killcam_ring.visible if m._killcam_ring else false)
	await _shot("killcam")
	await _wait(2.0)  # respawn restores local camera
	print("[V12] after respawn alive=", lp.alive,
		" local_cam_current=", lp.get_camera().current)
	# let bots fight a while: barks + tricks counters
	await _wait(6.0)
	var tricks := 0
	for p in m.players:
		tricks += int(p.get("trick_count"))
	print("[V12] bark_count=", m.bark_count, " bot_tricks=", tricks,
		" score=", m.score)
	print("[V12] DONE")
	get_tree().quit()
