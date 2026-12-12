extends Node
# Dev harness v4.8 WIP child A: sheet-4 Vitruvian chars 6-9 proof shots.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v48_sheet4.tscn \
#   --resolution 1600x1200
# Shots: screenshots/v48-char{6..9}-{lobby,full,face}.png
# Prints clip count + LOD1/2 merged-body presence per character. Restores save.

const PreviewScript := preload("res://scripts/character_preview.gd")

var _cam: Camera3D

func _ready() -> void:
	seed(4242)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[S4] WATCHDOG quit")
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
	print("[S4] DONE")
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
	print("[S4] shot ", name, " err=", err, " size=", img.get_size())

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _shots() -> void:
	GS.profile["character"] = 5
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	add_child(preview)
	await _wait(0.6)
	var args := OS.get_cmdline_user_args()
	var prefix: String = args[0] if args.size() > 0 else "v48"
	var chars: Array = [6, 7, 8, 9]
	if args.size() > 1:
		chars = []
		for a in args[1].split(","):
			chars.append(int(a))
	for ch in chars:
		GS.profile["character"] = ch
		preview.apply_equipment()
		await _wait(0.5)
		for n in preview.find_children("LifeRig", "", true, false):
			n.set("debug_look", Vector2.ZERO)
		var anim := _find_anim(preview)
		var lod1 := preview.find_children("PerfMergedBodyLOD1", "", true, false)
		var lod2 := preview.find_children("PerfMergedBodyLOD2", "", true, false)
		print("[S4] char", ch, " loaded=", preview.get("_loaded_character"),
			" clips=", anim.get_animation_list().size() if anim else -1,
			" lod1=", lod1.size(), " lod2=", lod2.size())
		# widen AABBs vs merged-body culling on close-ups
		var stack: Array = [preview]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n is MeshInstance3D:
				(n as MeshInstance3D).custom_aabb = AABB(
					Vector3(-400, -400, -400), Vector3(800, 800, 800))
			for c in n.get_children():
				stack.append(c)
		var gun = preview.get("_gun")
		# lobby: preview stage + gun, 3/4 view
		if gun:
			gun.visible = true
		for c in preview.get_children():
			c.visible = true
		preview.rotation.y = -0.55
		_cam.fov = 40.0
		_cam.position = Vector3(-0.25, 1.32, 3.35)
		_cam.look_at(Vector3(0.02, 0.90, 0))
		await _wait(1.2)
		await _shot(prefix + "-char%d-lobby" % ch)
		# full body front, gun/props hidden, ready idle
		preview.rotation.y = 0.0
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
		await _shot(prefix + "-char%d-full" % ch)
		# face close-up
		preview.rotation.y = -0.35
		_cam.fov = 16.0
		_cam.position = Vector3(0.0, 1.66, 1.85)
		_cam.look_at(Vector3(0, 1.60, 0))
		await _wait(0.8)
		await _shot(prefix + "-char%d-face" % ch)
	remove_child(preview)
	preview.free()
