extends Node
# Child AJ: guns skins attachments gear helmet vest bag-A detail polish.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v61aj_gear.tscn -- --tag=before|after
const PreviewScript := preload("res://scripts/character_preview.gd")
var _tag := "after"
var _mode := "all"
var _only: Array = []
var _cam: Camera3D
var _stage: Node3D
var _fails := 0

func check(nm: String, ok: bool, detail := "") -> void:
	print("[AJ] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func _wait(s: float) -> void:
	await get_tree().create_timer(s * 0.55).timeout
	for i in range(3):
		await get_tree().process_frame

func _shot(fname: String) -> void:
	_cam.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[AJ] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _clear() -> void:
	for c in _stage.get_children():
		_stage.remove_child(c)
		c.queue_free()
	await _wait(0.2)

func _equip(iid: String) -> void:
	if not GS.inventory_owned().has(iid):
		GS.inventory_owned().append(iid)
	GS.equip_item(iid)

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
	seed(61017)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
		if a.begins_with("--only="):
			_only = a.trim_prefix("--only=").split(",")
	get_tree().create_timer(600.0).timeout.connect(func() -> void:
		print("[AJ] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	GS.settings["hide_own_helmet"] = false
	GS.profile["character"] = 1
	GS.profile["coins"] = 99999
	GS.profile["loadout"] = {"primaries": ["viper"],
		"pistol": "pistol", "melee": "pan"}
	_build_stage()
	if _mode in ["all", "gear"]:
		await _gear_shots()
	if _mode in ["all", "attach"]:
		await _attach_shots()
	if _mode in ["all", "skin"]:
		await _skin_preview_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[AJ] DONE tag=", _tag, " fails=", _fails)
	get_tree().quit(_fails)

func _build_stage() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 140, 0)
	fill.light_energy = 0.35
	fill.light_color = Color(1.0, 0.85, 0.7)
	add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.52, 0.58, 0.66)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.88)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.7
	we.environment = env
	add_child(we)
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(40, 40)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.86, 0.86, 0.84)
	gm.material = gmat
	ground.mesh = gm
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 34.0
	add_child(_cam)
	_cam.current = true
	_stage = Node3D.new()
	add_child(_stage)

func _preview(rot_y: float) -> Node3D:
	var p := Node3D.new()
	p.set_script(PreviewScript)
	p.rotation.y = rot_y
	_stage.add_child(p)
	return p

func _gear_shots() -> void:
	_equip("bag3_assault")
	# helmet Lv1/2/3 front + side closeups
	for combo in [["helm1_steel", "helm1"], ["helm2_olive", "helm2"],
			["helm3_blackgold", "helm3"]]:
		_equip(combo[0])
		for view in ["front", "side"]:
			await _clear()
			var p := _preview(0.0 if view == "front" else PI / 2.0)
			await _wait(0.8)
			p.apply_equipment()
			await _wait(0.5)
			_cam.position = Vector3(0.18, 1.74, 1.30)
			_cam.look_at(Vector3(0, 1.52, 0))
			await _shot("v61aj-%s-%s-%s.png" % [_tag, combo[1], view])
	# bag A Lv1/2/3 back + front (vest read on front)
	_equip("helm2_olive")
	for combo in [["bag1_canvas", "bag1"], ["bag2_olive", "bag2"],
			["bag3_assault", "bag3"]]:
		_equip(combo[0])
		for view in ["back", "front", "side"]:
			await _clear()
			var rot: float = {"back": PI, "front": 0.0,
				"side": PI / 2.0}[view]
			var p := _preview(rot)
			await _wait(0.8)
			p.apply_equipment()
			await _wait(0.5)
			_cam.position = Vector3(0.25, 1.32, 2.60)
			_cam.look_at(Vector3(0, 1.00, 0))
			await _shot("v61aj-%s-%s-%s.png" % [_tag, combo[1], view])
	# vest+bag off (toggle) front: sheet look wapas
	GS.settings["show_lobby_vest_bag"] = false
	await _clear()
	var p2 := _preview(0.0)
	await _wait(0.8)
	p2.apply_equipment()
	await _wait(0.5)
	_cam.position = Vector3(0.25, 1.32, 2.60)
	_cam.look_at(Vector3(0, 1.00, 0))
	await _shot("v61aj-%s-vestbag-off.png" % _tag)
	GS.settings["show_lobby_vest_bag"] = true

func _gun_shot(wid: String, sel: Dictionary, label: String) -> void:
	if not _only.is_empty() and label not in _only:
		return
	await _clear()
	var data := Weapons.get_data(wid)
	var gun: Node3D = load(String(data["model"])).instantiate()
	var holder := Node3D.new()
	holder.position = Vector3(0, 1.15, 0)
	holder.add_child(gun)
	_stage.add_child(holder)
	Player._apply_attachment_meshes(gun, data, wid, sel)
	await _wait(0.3)
	var ab := _aabb(gun)
	var overlays: Array = []
	for n in gun.find_children("attach_aj_*", "", true, false):
		overlays.append(String(n.name))
	print("[AJ] GUN ", wid, " ", label, " aabb=",
		ab.size.snapped(Vector3.ONE * 0.001), " overlays=", overlays)
	if _tag == "after" and label not in ["none", "suppressor", "grip-vertical",
			"mag-extended", "scope-red_dot"]:
		check("distinct " + label, overlays.size() > 0, str(overlays))
	gun.position = -ab.get_center()
	var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.45
	_cam.position = Vector3(0, 1.15, dist)
	_cam.look_at(Vector3(0, 1.15, 0))
	await _wait(0.2)
	await _shot("v61aj-%s-attach-%s.png" % [_tag, label])

func _attach_shots() -> void:
	var base := {"scope": "iron", "grip": "none", "mag": "standard",
		"muzzle": "none", "stock": "none", "laser": "none"}
	await _gun_shot("viper", base, "none")
	for mz in ["suppressor", "compensator", "muzzle_brake",
			"flash_hider"]:
		var s := base.duplicate()
		s["muzzle"] = mz
		await _gun_shot("viper", s, mz)
	for gr in ["vertical", "angled", "thumb", "half", "light"]:
		var s := base.duplicate()
		s["grip"] = gr
		await _gun_shot("viper", s, "grip-" + gr)
	for st in ["tactical", "cheek_pad"]:
		var s := base.duplicate()
		s["stock"] = st
		await _gun_shot("viper", s, "stock-" + st)
	for mg in ["extended", "quickdraw", "ext_quickdraw"]:
		var s := base.duplicate()
		s["mag"] = mg
		await _gun_shot("viper", s, "mag-" + mg)
	for sc in ["red_dot", "holo"]:
		var s := base.duplicate()
		s["scope"] = sc
		await _gun_shot("viper", s, "scope-" + sc)
	var full := {"scope": "holo", "grip": "angled",
		"mag": "ext_quickdraw", "muzzle": "compensator",
		"stock": "tactical", "laser": "laser"}
	await _gun_shot("viper", full, "full-kit")
	var sg := {"scope": "iron", "grip": "none", "mag": "standard",
		"muzzle": "choke", "stock": "bullet_loops", "laser": "none"}
	await _gun_shot("pump", sg, "pump-choke-loops")
	# fitted node transforms (anchor audit for overlay placement)
	var data := Weapons.get_data("viper")
	var gun: Node3D = load(String(data["model"])).instantiate()
	_stage.add_child(gun)
	await _wait(0.3)
	for a in Weapons.attachments("viper"):
		var node := gun.find_child(String(a["mesh"]), true, false) \
			as Node3D
		if node:
			var rel: Transform3D = gun.global_transform.affine_inverse() \
				* node.global_transform
			print("[AJ] NODE ", a["mesh"], " pos=",
				rel.origin.snapped(Vector3.ONE * 0.001),
				" scale=", rel.basis.get_scale().snapped(
					Vector3.ONE * 0.001))
	print("[AJ] VIPER aabb=", _aabb(gun))

func _skin_preview_shots() -> void:
	_equip("helm2_olive")
	_equip("bag2_olive")
	if not GS.inventory_owned().has("skin_viper_dragon_flame"):
		GS.inventory_owned().append("skin_viper_dragon_flame")
	GS.equip_weapon_skin("viper", "dragon_flame")
	await _clear()
	var p := _preview(0.35)
	await _wait(0.8)
	p.apply_equipment()
	await _wait(0.6)
	_cam.position = Vector3(0.45, 1.35, 2.6)
	_cam.look_at(Vector3(0, 1.02, 0))
	await _shot("v61aj-%s-preview-skin-dragon.png" % _tag)
	# armory-style full skin reference (same gun, profile)
	await _clear()
	var data := Weapons.get_data("viper")
	var gun: Node3D = load(String(data["model"])).instantiate()
	var holder := Node3D.new()
	holder.position = Vector3(0, 1.15, 0)
	holder.add_child(gun)
	_stage.add_child(holder)
	Player._apply_attachment_meshes(gun, data, "viper",
		{"scope": "holo", "grip": "angled", "mag": "ext_quickdraw",
		"muzzle": "compensator", "stock": "tactical",
		"laser": "laser"})
	var n := WeaponSkins.apply(gun, "dragon_flame")
	print("[AJ] SKIN surfaces=", n)
	check("skin surfaces > 0", n > 0, str(n))
	await _wait(0.3)
	var ab := _aabb(gun)
	gun.position = -ab.get_center()
	_cam.position = Vector3(0, 1.15, maxf(ab.size.x, 0.6) * 1.45)
	_cam.look_at(Vector3(0, 1.15, 0))
	await _shot("v61aj-%s-armory-skin-dragon.png" % _tag)
