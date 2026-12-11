extends Node
# Dev harness: Char5 Vitruvian proof shots.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_vitruvian.tscn \
#   --resolution 1280x720
# Shots: screenshots/free-vitruvian-{lobby,full,face,back,run,crouch,prone,hands}.png
# Also prints clip count + 4->5 preview reload check. Restores save.

const PreviewScript := preload("res://scripts/character_preview.gd")

var _cam: Camera3D

func _ready() -> void:
	seed(4242)
	get_tree().create_timer(180.0).timeout.connect(func() -> void:
		print("[VIT] WATCHDOG quit")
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
	print("[VIT] DONE")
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
	var path := "res://../screenshots/" + name + ".png"
	var err := img.save_png(path)
	print("[VIT] shot ", name, " err=", err, " size=", img.get_size())

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _shots() -> void:
	# start on char4, then switch to 5 through apply_equipment (reload path)
	GS.profile["character"] = 4
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	add_child(preview)
	await _wait(0.6)
	GS.profile["character"] = 5
	preview.apply_equipment()
	print("[VIT] loaded_character after switch: ",
		preview.get("_loaded_character"))
	for n in preview.find_children("LifeRig", "", true, false):
		n.set("debug_look", Vector2.ZERO)
	var anim := _find_anim(preview)
	print("[VIT] clips: ", anim.get_animation_list().size() if anim else -1)
	if anim:
		print("[VIT] clip names: ", anim.get_animation_list())
	# lobby shot (preview stage + gun, 3/4 view)
	preview.rotation.y = -0.55
	_cam.position = Vector3(-0.25, 1.32, 3.35)
	_cam.look_at(Vector3(0.02, 0.90, 0))
	await _wait(1.4)
	await _shot("free-vitruvian-lobby")
	# full body front, gun/props hidden, ready idle
	preview.rotation.y = 0.0
	var gun = preview.get("_gun")
	if gun:
		gun.visible = false
	for c in preview.get_children():
		if c != preview.get("_soldier") and c != gun:
			c.visible = false
	if anim and anim.has_animation("ready_idle"):
		anim.play("ready_idle")
		anim.seek(0.4, true)
	_cam.position = Vector3(0, 1.05, 3.6)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.8)
	await _shot("free-vitruvian-full")
	# face close-up (widen AABBs vs merged-body culling)
	var stack: Array = [preview]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			(n as MeshInstance3D).custom_aabb = AABB(
				Vector3(-400, -400, -400), Vector3(800, 800, 800))
		for c in n.get_children():
			stack.append(c)
	preview.rotation.y = -0.35
	_cam.fov = 16.0
	_cam.position = Vector3(0.0, 1.66, 1.85)
	_cam.look_at(Vector3(0, 1.60, 0))
	await _wait(0.8)
	await _shot("free-vitruvian-face")
	# back view
	preview.rotation.y = PI - 0.4
	_cam.fov = 40.0
	_cam.position = Vector3(0, 1.05, 3.6)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.6)
	await _shot("free-vitruvian-back")
	# clip proof: run / crouch / prone / reload (gun back on)
	if gun:
		gun.visible = true
	preview.rotation.y = -0.5
	_cam.position = Vector3(0.4, 1.25, 3.5)
	_cam.look_at(Vector3(0, 0.85, 0))
	for spec in [["ready_run", "free-vitruvian-run"],
			["ready_crouch_idle", "free-vitruvian-crouch"],
			["prone_idle", "free-vitruvian-prone"],
			["reload", "free-vitruvian-reload"]]:
		if anim and anim.has_animation(spec[0]):
			anim.play(spec[0])
			anim.seek(anim.get_animation(spec[0]).length * 0.45, true)
		await _wait(0.6)
		await _shot(spec[1])
	# hands close-up on ready idle
	preview.rotation.y = -0.35
	if anim and anim.has_animation("ready_idle"):
		anim.play("ready_idle")
		anim.seek(0.4, true)
	_cam.fov = 26.0
	_cam.position = Vector3(0.20, 1.20, 0.88)
	_cam.look_at(Vector3(-0.02, 1.04, 0.08))
	await _wait(0.7)
	await _shot("free-vitruvian-hands")
	remove_child(preview)
	preview.free()
