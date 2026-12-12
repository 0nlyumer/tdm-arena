extends Node3D
# Child BY (BV P0+P1+P2): chars 1-4 fresh shots + Char5 before/after.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v70by_chars.tscn --resolution 1600x900 -- v70by-before
var _cam: Camera3D
var _prefix := "v70by-before"

func _ready() -> void:
	seed(7005)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[BY] WATCHDOG"); get_tree().quit(9))
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _prefix = args[0]
	_stage()
	await _run()
	print("[BY] DONE")
	get_tree().quit(0)

func _stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.58, 0.63, 0.70)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.79, 0.85)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.03
	env.adjustment_contrast = 1.05
	we.environment = env
	add_child(we)
	for spec in [[Vector3(-42, -32, 0), 1.5, Color(1, 0.95, 0.87), true],
			[Vector3(-25, 130, 0), 0.55, Color(1, 0.86, 0.66), false],
			[Vector3(-15, 45, 0), 0.22, Color(0.74, 0.82, 0.94), false]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = spec[0]; l.light_energy = spec[1]
		l.light_color = spec[2]; l.shadow_enabled = spec[3]
		add_child(l)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new(); plane.size = Vector2(40, 40)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.41, 0.39); gm.roughness = 0.95
	ground.material_override = gm
	add_child(ground)
	_cam = Camera3D.new(); _cam.fov = 40.0
	add_child(_cam)

func _wait(s: float) -> void: await get_tree().create_timer(s).timeout

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[BY] shot ", n, " err=", img.save_png(
		"res://../screenshots/" + _prefix + "-" + n + ".png"))

func _spawn(ch: int, extra := {}) -> Node3D:
	var inst: Node3D = load(CharacterLook.model_path(ch)).instantiate()
	add_child(inst)
	var look := {"character": ch, "helmet_style": "none",
		"backpack_style": "none", "gloves_style": "none",
		"mask_style": "none", "cap_style": "none"}
	for k in extra: look[k] = extra[k]
	CharacterLook.apply(inst, "woodland", Color(0.35, 0.4, 0.3),
		Color(0, 0, 0, 0), false, look)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).custom_aabb = AABB(
			Vector3(-400, -400, -400), Vector3(800, 800, 800))
	return inst

func _pose(inst: Node3D, clip: String, phase: float) -> void:
	for n in inst.find_children("*", "AnimationPlayer", true, false):
		var anim := n as AnimationPlayer
		if anim.has_animation(clip):
			anim.play(clip)
			anim.seek(anim.get_animation(clip).length * phase, true)
			anim.advance(0.0)
		return

func _cam_at(pos: Vector3, look: Vector3, fov: float) -> void:
	_cam.fov = fov
	_cam.position = pos
	_cam.look_at(look)

func _run() -> void:
	for ch in [1, 2, 3, 4, 5]:
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		# merged AABB height (bind-ish idle pose, world)
		var lo := Vector3(9, 9, 9); var hi := Vector3(-9, -9, -9)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or mi.mesh == null: continue
			var ab: AABB = mi.global_transform * mi.get_aabb()
			lo = lo.min(ab.position); hi = hi.max(ab.position + ab.size)
		print("[BY] AABB char%d lo=%s hi=%s height=%.3f" % [ch,
			lo.snapped(Vector3.ONE * 0.001), hi.snapped(Vector3.ONE * 0.001),
			hi.y - lo.y])
		inst.rotation.y = -0.32
		_cam_at(Vector3(0, 1.08, 3.35), Vector3(0, 0.92, 0), 38.0)
		await _wait(0.10); await _shot("char%d-full" % ch)
		inst.rotation.y = 0.0
		_cam_at(Vector3(0, 1.70, 1.85), Vector3(0, 1.66, 0), 15.0)
		await _wait(0.10); await _shot("char%d-facefront" % ch)
		inst.rotation.y = -0.25
		_cam_at(Vector3(0, 1.36, 1.65), Vector3(0, 1.26, 0), 26.0)
		await _wait(0.10); await _shot("char%d-chest" % ch)
		_cam_at(Vector3(0.35, 1.05, 1.35), Vector3(0.30, 1.02, 0), 24.0)
		await _wait(0.10); await _shot("char%d-hands" % ch)
		if ch == 5:
			inst.rotation.y = PI / 2.0
			_cam_at(Vector3(0, 1.02, 3.35), Vector3(0, 0.90, 0), 38.0)
			await _wait(0.10); await _shot("char5-side")
			inst.rotation.y = PI - 0.3
			_cam_at(Vector3(0, 1.08, 3.35), Vector3(0, 0.92, 0), 38.0)
			await _wait(0.10); await _shot("char5-back")
			inst.rotation.y = 0.85
			_cam_at(Vector3(0, 1.66, 1.30), Vector3(0, 1.60, 0), 16.0)
			await _wait(0.10); await _shot("char5-jawside")
			inst.rotation.y = 0.0
			_cam_at(Vector3(0, 1.58, 1.25), Vector3(0, 1.52, 0), 20.0)
			await _wait(0.10); await _shot("char5-neckfront")
			inst.rotation.y = -0.30
			_cam_at(Vector3(0, 1.70, 1.85), Vector3(0, 1.66, 0), 15.0)
			await _wait(0.10); await _shot("char5-face")
		remove_child(inst); inst.free()
		await _wait(0.08)
	# rewearable proof char5
	var inst2 := _spawn(5, {"shirt_color": Color(0.55, 0.10, 0.14),
		"pants_color": Color(0.08, 0.32, 0.34),
		"boots_color": Color(0.62, 0.48, 0.30)})
	await _wait(0.18)
	_pose(inst2, "idle", 0.25)
	inst2.rotation.y = -0.32
	_cam_at(Vector3(0, 1.08, 3.35), Vector3(0, 0.92, 0), 38.0)
	await _wait(0.12); await _shot("char5-rewear")
	remove_child(inst2); inst2.free()
