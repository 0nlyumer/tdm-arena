extends Node
# Dev harness (not part of the game): v3.2.0 character identity proof.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v39_chars.tscn \
#   --resolution 854x480
# Shots: screenshots/v24-charN-lobby.png (preview, gun in hand),
#        v24-charN-front.png (idle front, no gun — sheet comparison),
#        v39-anim-run/crouch/prone.png (char1 clips), v24-all4.png lineup.
# Also prints clip count + look persist check. Restores save byte-for-byte.

const PreviewScript := preload("res://scripts/character_preview.gd")

var _cam: Camera3D

func _ready() -> void:
	seed(4242)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[V39] WATCHDOG quit")
		get_tree().quit(9))
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["style"] = "Realistic"
	GS.apply_graphics()
	# sheet look only: no equipped helmet/backpack/etc over the faces
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_none",
		"backpack": "bag_none", "gloves": "gloves_none",
		"mask": "mask_none", "cap": "cap_none", "shirt": "shirt_orig",
		"pants": "pants_orig", "boots": "boots_orig"}
	_build_stage()
	await _shots()
	# persist check: select char 3, save, reload profile from disk
	GS.profile["character"] = 3
	GS.save()
	var txt := FileAccess.get_file_as_string(GS.SAVE_PATH)
	print("[V39] persist character=3 in save: ", txt.contains("\"character\":3")
		or txt.contains("\"character\": 3"))
	print("[V39] equipped_items: ", CharacterLook.equipped_items())
	print("[V39] bot characters: ", [CharacterLook.bot_look("Falcon")["character"],
		CharacterLook.bot_look("Raptor")["character"],
		CharacterLook.bot_look("Jawan")["character"],
		CharacterLook.bot_look("Sher")["character"],
		CharacterLook.bot_look("Viper")["character"],
		CharacterLook.bot_look("Cobra")["character"],
		CharacterLook.bot_look("Shaheen")["character"],
		CharacterLook.bot_look("Baaz")["character"]])
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V39] DONE")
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
	print("[V39] shot ", name, " err=", err)

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _shots() -> void:
	# lobby preview per character (gun in hand only)
	for ch in [1, 2, 3, 4]:
		GS.profile["character"] = ch
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		add_child(preview)
		for n in preview.find_children("LifeRig", "", true, false):
			n.set("debug_look", Vector2.ZERO)  # face proof: gaze locked
		preview.rotation.y = -0.55
		_cam.position = Vector3(-0.25, 1.32, 3.35)
		_cam.look_at(Vector3(0.02, 0.90, 0))
		await _wait(1.2)
		await _shot("v39-char%d-lobby" % ch)
		# front, gun + stage props hidden, for sheet comparison
		preview.rotation.y = 0.0
		var gun = preview.get("_gun")
		if gun:
			gun.visible = false
		for c in preview.get_children():
			if c != preview.get("_soldier") and c != gun:
				c.visible = false
		var anim := _find_anim(preview)
		if anim and anim.has_animation("ready_idle"):
			anim.play("ready_idle")
			anim.seek(0.4, true)
		_cam.position = Vector3(0, 1.05, 3.6)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.7)
		await _shot("v39-char%d-frontfull" % ch)
		# v2.6 face close-up (front 3/4) + full front for composite
		# merged-body AABB centre leaves the telephoto frame -> culling
		# would hide the body; widen AABBs for the close-up only
		var stack: Array = [preview]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n is MeshInstance3D:
				(n as MeshInstance3D).custom_aabb = AABB(
					Vector3(-400, -400, -400), Vector3(800, 800, 800))
			for c in n.get_children():
				stack.append(c)
		_cam.fov = 19.0
		_cam.position = Vector3(0.0, 1.67, 1.85)
		_cam.look_at(Vector3(0, 1.62, 0))
		await _wait(0.7)
		await _shot("v39-char%d-face" % ch)
		_cam.fov = 13.0
		_cam.position = Vector3(0.0, 1.66, 1.85)
		_cam.look_at(Vector3(0, 1.615, 0))
		await _wait(0.5)
		await _shot("v39-char%d-faceclose" % ch)
		for n in preview.find_children("LifeRig", "", true, false):
			n.set("debug_blink", true)
		await _wait(0.5)
		await _shot("v39-char%d-blink" % ch)
		for n in preview.find_children("LifeRig", "", true, false):
			n.set("debug_blink", false)
		_cam.fov = 40.0
		_cam.position = Vector3(0, 1.05, 3.6)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.4)
		await _shot("v39-char%d-front" % ch)
		# back view (hood / ponytail / check back / jeans pockets)
		preview.rotation.y = PI
		await _wait(0.5)
		await _shot("v39-char%d-back" % ch)
		# v3.3 relaxed sheet stance (idle clip, stance offsets live)
		preview.rotation.y = 0.0
		if anim and anim.has_animation("idle"):
			anim.play("idle")
			anim.seek(0.8, true)
		_cam.fov = 40.0
		_cam.position = Vector3(0, 1.05, 3.6)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.9)
		await _shot("v39-char%d-relaxed" % ch)
		# face profile (nose/lips/jaw/hair volume)
		preview.rotation.y = -1.35
		_cam.fov = 19.0
		_cam.position = Vector3(0.0, 1.67, 1.85)
		_cam.look_at(Vector3(0, 1.62, 0))
		await _wait(0.6)
		await _shot("v39-char%d-profile" % ch)
		# v3.5 hand close-up: relaxed hand at side (nails/grooves)
		preview.rotation.y = -0.35
		if gun:
			gun.visible = true
		if anim and anim.has_animation("ready_idle"):
			anim.play("ready_idle")
			anim.seek(0.4, true)
		_cam.fov = 26.0
		_cam.position = Vector3(0.20, 1.20, 0.88)
		_cam.look_at(Vector3(-0.02, 1.04, 0.08))
		await _wait(0.7)
		await _shot("v39-char%d-hands" % ch)
		# relaxed hang: left free hand close-up (natural curl proof)
		preview.rotation.y = 0.30
		if gun:
			gun.visible = false
		if anim and anim.has_animation("idle"):
			anim.play("idle")
			anim.seek(0.8, true)
		_cam.fov = 24.0
		_cam.position = Vector3(0.88, 1.02, 1.02)
		_cam.look_at(Vector3(0.30, 0.90, 0.02))
		await _wait(1.4)
		await _shot("v39-char%d-hang" % ch)
		# v3.8 feet/ankle + hair close-ups
		preview.rotation.y = 0.45
		_cam.fov = 30.0
		_cam.position = Vector3(0.55, 0.32, 1.05)
		_cam.look_at(Vector3(0.0, 0.10, 0.02))
		await _wait(0.6)
		await _shot("v39-char%d-feet" % ch)
		preview.rotation.y = -0.85
		if anim and anim.has_animation("ready_idle"):
			anim.play("ready_idle")
			anim.seek(0.4, true)
		_cam.fov = 22.0
		_cam.position = Vector3(0.35, 1.88, 1.55)
		_cam.look_at(Vector3(0, 1.66, 0))
		await _wait(0.6)
		await _shot("v39-char%d-hair" % ch)
		_cam.fov = 40.0
		remove_child(preview)
		preview.free()
		await _wait(0.2)
	# animation proof on char1: run / crouch / prone clips
	GS.profile["character"] = 1
	var preview2 := Node3D.new()
	preview2.set_script(PreviewScript)
	add_child(preview2)
	preview2.rotation.y = -0.5
	var anim2 := _find_anim(preview2)
	print("[V39] clips: ", anim2.get_animation_list().size() if anim2 else -1)
	_cam.position = Vector3(0.4, 1.25, 3.5)
	_cam.look_at(Vector3(0, 0.85, 0))
	for spec in [["ready_run", "v39-anim-run"], ["ready_crouch_idle", "v39-anim-crouch"],
			["prone_idle", "v39-anim-prone"], ["ready_idle", "v39-anim-ready"]]:
		if anim2 and anim2.has_animation(spec[0]):
			anim2.play(spec[0])
			anim2.seek(anim2.get_animation(spec[0]).length * 0.45, true)
		await _wait(0.6)
		await _shot(spec[1])
	remove_child(preview2)
	preview2.free()

	# v2.9 gear fit on hm08 skull: helmet / visor / cap+mask close-ups
	for spec in [[1, "helm_steel", "cap_none", "mask_none", "v39-gear-helmet"],
			[2, "helm_visor", "cap_none", "mask_none", "v39-gear-visor"],
			[4, "helm_none", "cap_black", "mask_black", "v39-gear-capmask"]]:
		GS.profile["character"] = spec[0]
		GS.profile["inventory"]["equipped"]["helmet"] = spec[1]
		GS.profile["inventory"]["equipped"]["cap"] = spec[2]
		GS.profile["inventory"]["equipped"]["mask"] = spec[3]
		var gp := Node3D.new()
		gp.set_script(PreviewScript)
		add_child(gp)
		gp.rotation.y = -0.35
		var gg = gp.get("_gun")
		if gg:
			gg.visible = false
		for c in gp.get_children():
			if c != gp.get("_soldier") and c != gg:
				c.visible = false
		var ga := _find_anim(gp)
		if ga and ga.has_animation("ready_idle"):
			ga.play("ready_idle")
			ga.seek(0.4, true)
		var gstack: Array = [gp]
		while not gstack.is_empty():
			var gn: Node = gstack.pop_back()
			if gn is MeshInstance3D:
				(gn as MeshInstance3D).custom_aabb = AABB(
					Vector3(-400, -400, -400), Vector3(800, 800, 800))
			for c in gn.get_children():
				gstack.append(c)
		_cam.fov = 19.0
		_cam.position = Vector3(0.42, 1.67, 1.85)
		_cam.look_at(Vector3(0, 1.62, 0))
		await _wait(0.8)
		await _shot(spec[4])
		remove_child(gp)
		gp.free()
		await _wait(0.2)
	# v3.7 outfit separation verify: recolour + attachments on new body
	GS.profile["character"] = 3
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_steel",
		"backpack": "bag_canvas", "gloves": "gloves_none",
		"mask": "mask_none", "cap": "cap_none", "shirt": "shirt_crimson",
		"pants": "pants_orig", "boots": "boots_orig"}
	var op := Node3D.new()
	op.set_script(PreviewScript)
	add_child(op)
	var og = op.get("_gun")
	if og:
		og.visible = false
	for c in op.get_children():
		if c != op.get("_soldier") and c != og:
			c.visible = false
	var oa := _find_anim(op)
	if oa and oa.has_animation("ready_idle"):
		oa.play("ready_idle")
		oa.seek(0.4, true)
	_cam.fov = 40.0
	_cam.position = Vector3(0, 1.05, 3.6)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.9)
	await _shot("v39-outfit-recolour")
	remove_child(op)
	op.free()
	await _wait(0.2)
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_none",
		"backpack": "bag_none", "gloves": "gloves_none",
		"mask": "mask_none", "cap": "cap_none", "shirt": "shirt_orig",
		"pants": "pants_orig", "boots": "boots_orig"}
	_cam.fov = 40.0
	# all four lineup
	var xs := [-1.65, -0.55, 0.55, 1.65]
	for i in range(4):
		GS.profile["character"] = i + 1
		var p := Node3D.new()
		p.set_script(PreviewScript)
		p.position.x = xs[i]
		add_child(p)
		p.rotation.y = 0.0
		var g = p.get("_gun")
		if g:
			g.visible = false
		for c in p.get_children():
			if c != p.get("_soldier") and c != g:
				c.visible = false
		var a := _find_anim(p)
		if a and a.has_animation("ready_idle"):
			a.play("ready_idle")
			a.seek(0.4, true)
	_cam.position = Vector3(0, 1.15, 4.6)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(1.2)
	await _shot("v39-all4")
