extends Node
# Child AB: remaining guns exact exact-looks proof. Big armory profile (gun
# alone, factory finish, fitted attachments), lobby closeup, match
# stand. Run: xvfb-run -a tools/godot --path project --resolution
# 1920x1080 res://scenes/dev_v59_gunsab.tscn -- --tag=before
const PreviewScript := preload("res://scripts/character_preview.gd")
var _tag := "after"
var _cam: Camera3D
var IDS := ["viper", "falcon", "hornet", "twin", "pistol", "pan", "machete", "crowbar", "sickle", "marksman", "longshot"]

func _wait(s: float) -> void:
	for i in range(maxi(2, int(s * 24.0))):
		await get_tree().process_frame

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[GUNSAB] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != root:
			xf = xf * (n as Node3D).transform
		if n is MeshInstance3D and (n as MeshInstance3D).visible:
			var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
			result = ab if first else result.merge(ab)
			first = false
		for c in n.get_children():
			stack.append([c, xf])
	return result

func _ready() -> void:
	seed(58017)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--only="):
			IDS = a.trim_prefix("--only=").split(",")
	get_tree().create_timer(600.0).timeout.connect(func() -> void:
		print("[GUNSAB] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["shadows"] = true
	GS.settings["fps_cap"] = 240
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = 1
	if GS.profile.has("inventory"):
		GS.profile["inventory"]["equipped"]["gun_skin"] = "skin_factory"
	GS.apply_graphics()
	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.8
	sun.shadow_enabled = false
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 125, 0)
	fill.light_energy = 0.6
	world.add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.80, 0.84, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.78, 0.84)
	env.ambient_light_energy = 0.9
	we.environment = env
	world.add_child(we)
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(60, 60)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.88, 0.88, 0.86)
	gm.material = gmat
	ground.mesh = gm
	world.add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 32.0
	world.add_child(_cam)
	_cam.current = true

	# ---------- armory big profile ----------
	for wid in IDS:
		var data := Weapons.get_data(wid)
		var packed = load(String(data["model"]))
		var gun: Node3D = packed.instantiate()
		var holder := Node3D.new()
		holder.position = Vector3(0, 1.15, 0)
		holder.add_child(gun)
		world.add_child(holder)
		var attach: Dictionary = {}
		for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
			attach[slot] = GS.get_attachment(wid, slot)
		Player._apply_attachment_meshes(gun, data, wid, attach)
		await _wait(0.3)
		var ab := _aabb(gun)
		print("[GUNSAB] ARMORY ", wid, " ", data["name"],
			" aabb=", ab.size.snapped(Vector3.ONE * 0.001),
			" grip_frac=", data["grip_frac"], " fore_frac=", data["fore_frac"])
		var c := ab.get_center()
		gun.position = -c
		var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.55
		_cam.position = Vector3(0, 1.15, dist)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v59ab-%s-armory-%s.png" % [_tag, wid])
		holder.queue_free()
		await _wait(0.2)

	# ---------- lobby closeup ----------
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	GS.profile["loadout"] = {"primaries": ["bear"],
		"pistol": "pistol", "melee": "pan"}
	world.add_child(preview)
	await _wait(0.8)
	for wid in IDS:
		preview._build_gun(wid)
		preview._idle_alt = true
		preview._idle_timer = 999.0
		preview._idle_next = 999.0
		preview._idle_beh = ""
		preview._relaxed_w = 1.0
		await _wait(0.55)
		_cam.position = Vector3(0.50, 1.36, 3.05)
		_cam.look_at(Vector3(0, 1.02, 0))
		await _wait(0.22)
		await _shot("v59ab-%s-lobby-%s.png" % [_tag, wid])
	preview.queue_free()
	await _wait(0.3)

	# ---------- match stand ----------
	var p := Player.new()
	p.setup(1, "GunsQ", "remote", 1, null)
	p.position = Vector3(0, 0.05, 0)
	p.rotation.y = PI
	p.yaw = PI
	p.pitch = 0.0
	world.add_child(p)
	await _wait(0.7)
	p.carried = ["bear", "pistol"]
	if p._label:
		p._label.visible = false
	for wid in IDS:
		p.switch_weapon(wid)
		await _wait(0.45)
		p.set_physics_process(false)
		p.sprinting = false
		p.velocity = Vector3.ZERO
		p.stance = "stand"
		p.ads = false
		for i in range(38):
			p._animate(1.0 / 30.0, 0.0)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var rh: Vector3 = (p._skel.global_transform
			* p._skel.get_bone_global_pose(p._bone_rh)).origin
		var lh: Vector3 = (p._skel.global_transform
			* p._skel.get_bone_global_pose(p._bone_lh)).origin
		var grip_w: Vector3 = p._gun_mount.global_position
		var fore_w: Vector3 = p._gun_mount.global_transform \
			* Vector3(0, Weapons.fore_y_off(wid), -p._fore_dist)
		print("[GUNSAB] STAND ", wid, " rh_grip=%.3f lh_fore=%.3f fore_dist=%.3f ik=%.2f" % [
			rh.distance_to(grip_w), lh.distance_to(fore_w),
			p._fore_dist, p._ik_amount],
			" lh_local=", p._hand_local(p._bone_lh).snapped(Vector3.ONE * 0.001))
		_cam.position = Vector3(0.62, 1.44, 3.15)
		_cam.look_at(Vector3(0, 1.05, 0))
		await _wait(0.22)
		await _shot("v59ab-%s-stand-%s.png" % [_tag, wid])
		_cam.fov = 30.0
		# finger-proof camera: character faces +z, gun on world -x
		# side; front-right offset sees fingers, body peeche rehta hai
		# (old +x offset torso/backpack ke peeche se dekhta tha)
		_cam.position = grip_w + Vector3(-0.78, 0.22, 0.58)
		_cam.look_at(grip_w + Vector3(0, -0.03, 0))
		await _wait(0.22)
		await _shot("v59ab-%s-handgrip-%s.png" % [_tag, wid])
		_cam.position = fore_w + Vector3(-0.78, 0.22, 0.58)
		_cam.look_at(fore_w + Vector3(0, -0.03, 0))
		await _wait(0.22)
		await _shot("v59ab-%s-handfore-%s.png" % [_tag, wid])
		_cam.fov = 32.0
	p.queue_free()
	await _wait(0.3)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[GUNSAB] DONE tag=", _tag)
	get_tree().quit(0)
