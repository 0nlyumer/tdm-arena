extends Node
# Dev harness child F (12 Dec): Char5 REFERENCE outfit proof shots at
# 1920 wide, lobby-mirror three-point lighting (warm key/rim, cool
# fill, ACES, ambient 0.42 — same values as lobby.gd backdrop stage).
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v58_ref5.tscn \
#   --resolution 1920x1080 -- v58
# Shots: screenshots/<prefix>-char5-{lobby,full,face,outfit,back}.png
# Prints clip count + LOD1/2 presence. Restores save.

const PreviewScript := preload("res://scripts/character_preview.gd")

var _cam: Camera3D

func _ready() -> void:
	seed(4242)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[REF5] WATCHDOG quit")
		get_tree().quit(9))
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["style"] = "Realistic"
	GS.apply_graphics()
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_none",
		"backpack": "bag_none", "gloves": "gloves_none",
		"mask": "mask_none", "cap": "cap_none", "shirt": "shirt_orig",
		"pants": "pants_orig", "boots": "boots_orig"}
	_build_stage()
	await _shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[REF5] DONE")
	get_tree().quit(0)

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.15, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.73, 0.78, 0.84)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.04
	env.adjustment_contrast = 1.06
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-40, -30, 0)
	key.light_energy = 1.55
	key.light_color = Color(1.0, 0.95, 0.87)
	key.shadow_enabled = true
	key.shadow_opacity = 0.92
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-28, 138, 0)
	rim.light_energy = 0.85
	rim.light_color = Color(1.0, 0.84, 0.62)
	add_child(rim)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 42, 0)
	fill.light_energy = 0.24
	fill.light_color = Color(0.74, 0.82, 0.94)
	add_child(fill)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.13, 0.12, 0.12)
	gm.roughness = 0.95
	ground.material_override = gm
	ground.position.y = -0.10
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 42.0
	add_child(_cam)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/" + name + ".png"
	var err := img.save_png(path)
	print("[REF5] shot ", name, " err=", err, " size=", img.get_size())

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _shots() -> void:
	var args := OS.get_cmdline_user_args()
	var prefix: String = args[0] if args.size() > 0 else "v58"
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = 5
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	add_child(preview)
	await _wait(0.8)
	for n in preview.find_children("LifeRig", "", true, false):
		n.set("debug_look", Vector2.ZERO)
	var anim := _find_anim(preview)
	var lod1 := preview.find_children("PerfMergedBodyLOD1", "", true, false)
	var lod2 := preview.find_children("PerfMergedBodyLOD2", "", true, false)
	print("[REF5] loaded=", preview.get("_loaded_character"),
		" clips=", anim.get_animation_list().size() if anim else -1,
		" lod1=", lod1.size(), " lod2=", lod2.size())
	var stack: Array = [preview]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			(n as MeshInstance3D).custom_aabb = AABB(
				Vector3(-400, -400, -400), Vector3(800, 800, 800))
		for c in n.get_children():
			stack.append(c)
	var gun = preview.get("_gun")
	# lobby framing: gun held, 3/4 view, lobby camera distance
	if gun:
		gun.visible = true
	for c in preview.get_children():
		c.visible = true
	preview.rotation.y = -0.55
	_cam.fov = 42.0
	_cam.position = Vector3(-0.25, 1.32, 3.1)
	_cam.look_at(Vector3(0.02, 0.90, 0))
	await _wait(1.4)
	await _shot(prefix + "-char5-lobby")
	# full body front, no gun (outfit read vs reference)
	preview.rotation.y = 0.0
	GS.settings["show_lobby_weapon"] = false
	for c in preview.get_children():
		if c != preview.get("_soldier"):
			c.visible = false
	if anim and anim.has_animation("ready_idle"):
		anim.play("ready_idle")
		anim.seek(0.4, true)
	_cam.position = Vector3(0, 1.02, 3.3)
	_cam.look_at(Vector3(0, 0.90, 0))
	await _wait(0.8)
	await _shot(prefix + "-char5-full")
	# outfit close: torso/corset/belt/knife
	preview.rotation.y = -0.30
	_cam.fov = 30.0
	_cam.position = Vector3(0.0, 1.18, 1.9)
	_cam.look_at(Vector3(0, 1.08, 0))
	await _wait(0.8)
	await _shot(prefix + "-char5-outfit")
	# face close-up
	preview.rotation.y = -0.35
	_cam.fov = 16.0
	_cam.position = Vector3(0.0, 1.66, 1.85)
	_cam.look_at(Vector3(0, 1.60, 0))
	await _wait(0.8)
	await _shot(prefix + "-char5-face")
	# back view (bob back, tank back, belt)
	preview.rotation.y = PI - 0.4
	_cam.fov = 42.0
	_cam.position = Vector3(0, 1.02, 3.3)
	_cam.look_at(Vector3(0, 0.90, 0))
	await _wait(0.8)
	await _shot(prefix + "-char5-back")
	remove_child(preview)
	preview.free()
