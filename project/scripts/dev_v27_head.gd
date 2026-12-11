extends Node
# Dev harness (not part of game): v2.7 MH-head prototype proof.
# xvfb-run -a tools/godot --path project res://scenes/dev_v27_head.tscn --resolution 854x480
var _cam: Camera3D

func _ready() -> void:
	get_tree().create_timer(180.0).timeout.connect(func() -> void:
		print("[V27HEAD] WATCHDOG"); get_tree().quit(9))
	_build_stage()
	await _shots()
	print("[V27HEAD] DONE")
	get_tree().quit(0)

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.66, 0.72)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.84)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.02
	env.adjustment_contrast = 1.05
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.87)
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.55, 0.54, 0.52)
	gm.roughness = 0.95
	ground.material_override = gm
	ground.position.y = -0.10
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 40.0
	add_child(_cam)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png("res://../screenshots/" + name + ".png")
	print("[V27HEAD] shot ", name, " err=", err)

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _spawn(path: String) -> Node3D:
	var holder := Node3D.new()
	add_child(holder)
	var inst: Node3D = load(path).instantiate()
	inst.scale = Vector3.ONE * 0.92
	holder.add_child(inst)
	var look := {"character": 1, "helmet_style": "none",
		"backpack_style": "none", "beard_style": "clean",
		"gloves_style": "none", "mask_style": "none", "cap_style": "none",
		"shirt_color": Color(0, 0, 0, 0), "pants_color": Color(0, 0, 0, 0),
		"boots_color": Color(0, 0, 0, 0)}
	CharacterLook.apply(holder, "woodland", Color(0.35, 0.4, 0.3),
		Color(0, 0, 0, 0), true, look)
	var anim := _find_anim(inst)
	print("[V27HEAD] ", path, " clips=", anim.get_animation_list().size() if anim else -1)
	if anim and anim.has_animation("ready_idle"):
		anim.play("ready_idle")
		anim.seek(0.4, true)
	# widen AABBs so telephoto close-up is not culled (same as v26 harness)
	var stack: Array = [holder]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			(n as MeshInstance3D).custom_aabb = AABB(
				Vector3(-400, -400, -400), Vector3(800, 800, 800))
		for c in n.get_children():
			stack.append(c)
	return holder

func _shots() -> void:
	# prototype close-ups (same camera as v26-char1-face)
	var proto := _spawn("res://tools_src/head_proto/proto_char1_mh_head.glb")
	# proto head has real eyeballs; runtime eye/lid parts sit at old socket
	for n in proto.find_children("GearBeard", "", true, false):
		(n as Node3D).visible = false
	await _wait(1.2)
	_cam.fov = 19.0
	_cam.position = Vector3(0.42, 1.67, 1.85)
	_cam.look_at(Vector3(0, 1.62, 0))
	await _wait(0.7)
	await _shot("v27-proto-face")
	_cam.position = Vector3(0, 1.68, 1.85)
	_cam.look_at(Vector3(0, 1.63, 0))
	await _wait(0.5)
	await _shot("v27-proto-facefront")
	proto.rotation.y = -PI / 2.0
	await _wait(0.5)
	await _shot("v27-proto-side")
	proto.rotation.y = 0.0
	_cam.fov = 40.0
	_cam.position = Vector3(0, 1.05, 3.6)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.5)
	await _shot("v27-proto-full")
	# run clip on prototype (head/neck weights under motion)
	var anim := _find_anim(proto)
	if anim and anim.has_animation("ready_run"):
		anim.play("ready_run")
		anim.seek(anim.get_animation("ready_run").length * 0.45, true)
	proto.rotation.y = -0.5
	_cam.position = Vector3(0.4, 1.25, 3.5)
	_cam.look_at(Vector3(0, 0.85, 0))
	await _wait(0.6)
	await _shot("v27-proto-run")
	remove_child(proto)
	proto.free()
	await _wait(0.3)
	# shipped v2.6 char1, same pipeline/camera, for comparison
	var cur := _spawn("res://assets/models_v03/soldier_realistic.glb")
	await _wait(1.0)
	_cam.fov = 19.0
	_cam.position = Vector3(0.42, 1.67, 1.85)
	_cam.look_at(Vector3(0, 1.62, 0))
	await _wait(0.7)
	await _shot("v27-current-face")
	remove_child(cur)
	cur.free()
	# raw proto (no CharacterLook merge) - eye/skin texture isolation check
	var raw := Node3D.new()
	add_child(raw)
	var rinst: Node3D = load("res://tools_src/head_proto/proto_char1_mh_head.glb").instantiate()
	rinst.scale = Vector3.ONE * 0.92
	raw.add_child(rinst)
	var stack: Array = [raw]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			(n as MeshInstance3D).visible = String(n.name).begins_with("Char1")
			(n as MeshInstance3D).custom_aabb = AABB(Vector3(-400, -400, -400), Vector3(800, 800, 800))
		for c in n.get_children():
			stack.append(c)
	var ranim := _find_anim(rinst)
	if ranim and ranim.has_animation("ready_idle"):
		ranim.play("ready_idle")
		ranim.seek(0.4, true)
	await _wait(0.8)
	_cam.fov = 19.0
	_cam.position = Vector3(0, 1.68, 1.85)
	_cam.look_at(Vector3(0, 1.63, 0))
	await _wait(0.5)
	await _shot("v27-proto-rawface")
