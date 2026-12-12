extends Node
# Child AV: weakest guns exactness (P-AWM/P-249/P-47/P-98) + lobby
# VESTS tab proof. Run: xvfb-run -a tools/godot --path project
# --resolution 1920x1080 res://scenes/dev_v64av_guns.tscn --
# --tag=before|after [--mode=guns|vest]
const LobbyScript := preload("res://scripts/lobby.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")
var _tag := "after"
var _mode := "guns"
var _cam: Camera3D
var _fails := 0
var IDS := ["longshot", "buzzsaw", "bear", "marksman"]

func check(nm: String, ok: bool, detail := "") -> void:
	print("[AV] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[AV] shot ", fname, " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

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
	seed(64017)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[AV] WATCHDOG quit")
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
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	GS.profile["character"] = 1
	GS.profile["coins"] = 50000
	if GS.profile.has("inventory"):
		GS.profile["inventory"]["equipped"]["gun_skin"] = "skin_factory"
	GS.apply_graphics()
	if _mode == "vest":
		await _vest_shots()
	elif _mode == "lineup":
		await _lineup_shots()
	elif _mode == "lobbygun":
		await _lobbygun_shots()
	else:
		await _gun_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[AV] DONE tag=", _tag, " mode=", _mode, " fails=", _fails)
	get_tree().quit(_fails)

func _stage() -> Node3D:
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
	_cam = Camera3D.new()
	_cam.fov = 32.0
	world.add_child(_cam)
	_cam.current = true
	return world

func _gun_shots() -> void:
	var world := _stage()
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
		print("[AV] ARMORY ", wid, " ", data["name"],
			" aabb=", ab.size.snapped(Vector3.ONE * 0.001),
			" grip_frac=", data["grip_frac"], " fore_frac=", data["fore_frac"])
		check(wid + " aabb sane", ab.size.x > 0.7 and ab.size.y < 0.45,
			str(ab.size.snapped(Vector3.ONE * 0.001)))
		gun.position = -ab.get_center()
		var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.45
		_cam.position = Vector3(0, 1.15, dist)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v64av-%s-armory-%s.png" % [_tag, wid])
		holder.queue_free()
		await _wait(0.2)
	# LOD optic retention: lod1/lod2 GLB still carries fitted scope node
	for wid in IDS:
		var data := Weapons.get_data(wid)
		for lvl in [1, 2]:
			var path := Weapons.model_path(wid, lvl)
			var packed = load(path)
			check(wid + " lod" + str(lvl) + " loads", packed != null, path)
			if packed == null:
				continue
			var g: Node3D = packed.instantiate()
			world.add_child(g)
			await _wait(0.15)
			var names: Array = []
			var stack: Array = [g]
			while not stack.is_empty():
				var n: Node = stack.pop_back()
				names.append(String(n.name))
				for c in n.get_children():
					stack.append(c)
			var has_optic := false
			for nm in names:
				if nm.begins_with("attach_scope") or nm.begins_with("attach_red_dot"):
					has_optic = true
			print("[AV] LOD ", wid, " lvl=", lvl, " aabb=",
				_aabb(g).size.snapped(Vector3.ONE * 0.001),
				" optic_node=", has_optic)
			check(wid + " lod" + str(lvl) + " optic node", has_optic)
			g.queue_free()
			await _wait(0.15)
	# match stand: both-hands grip distances
	var p := Player.new()
	p.setup(1, "GunsAV", "remote", 1, null)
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
		print("[AV] STAND ", wid, " rh_grip=%.3f lh_fore=%.3f fore_dist=%.3f" % [
			rh.distance_to(grip_w), lh.distance_to(fore_w), p._fore_dist])
		check(wid + " rh on grip", rh.distance_to(grip_w) < 0.06,
			"%.3f" % rh.distance_to(grip_w))
		_cam.position = Vector3(0.62, 1.44, 3.15)
		_cam.look_at(Vector3(0, 1.05, 0))
		await _wait(0.22)
		await _shot("v64av-%s-stand-%s.png" % [_tag, wid])
	p.queue_free()
	await _wait(0.3)

func _equip(iid: String) -> void:
	if not GS.inventory_owned().has(iid):
		GS.inventory_owned().append(iid)
	check("equip " + iid, GS.equip_item(iid))

func _vest_shots() -> void:
	# bag-independent combos in the real lobby inventory UI (VESTS tab)
	_equip("vest3_dragon")
	_equip("bag_none")
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(2.2)
	lobby.show_screen("inventory")
	await _wait(1.0)
	lobby._inv_category = "vest"
	lobby._inv_selected = "vest3_dragon"
	lobby._refresh_inventory()
	await _wait(0.9)
	await _shot("v64av-vest-lobby-tab.png")
	check("vest tab selected", lobby._inv_category == "vest")
	check("vest3 equipped", GS.inventory_equipped("vest") == "vest3_dragon",
		GS.inventory_equipped("vest"))
	# vest worn, no bag
	_equip("vest2_crimson")
	lobby._inv_selected = "vest2_crimson"
	lobby._refresh_inventory()
	lobby._inv_preview.apply_equipment()
	await _wait(0.9)
	await _shot("v64av-vest-lobby-worn-nobag.png")
	# no vest, bag on
	_equip("vest_none")
	_equip("bag3_assault")
	lobby._inv_selected = "vest_none"
	lobby._refresh_inventory()
	lobby._inv_preview.apply_equipment()
	await _wait(0.9)
	await _shot("v64av-vest-lobby-none-bag.png")
	check("vest_none equipped", GS.inventory_equipped("vest") == "vest_none")
	check("bag equipped", GS.inventory_equipped("backpack") == "bag3_assault",
		GS.inventory_equipped("backpack"))
	# back to lobby screen worn combo
	_equip("vest3_gold")
	lobby.show_screen("lobby")
	await _wait(1.2)
	await _shot("v64av-vest-lobby-gold.png")
	lobby.queue_free()
	await _wait(0.3)

func _lineup_shots() -> void:
	# Omer size-proportion: har class gun character ke saath full-body
	var world := _stage()
	var p := Player.new()
	p.setup(1, "GunsAV", "remote", 1, null)
	p.position = Vector3(0, 0.05, 0)
	p.rotation.y = PI
	p.yaw = PI
	world.add_child(p)
	await _wait(0.7)
	if p._label:
		p._label.visible = false
	for wid in ["bear", "viper", "wasp", "longshot", "marksman",
			"buzzsaw", "pump", "pistol"]:
		var data := Weapons.get_data(wid)
		p.carried = [wid, "pistol"]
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
		print("[AV] SIZE ", wid, " ", data["name"], " ", data["kind"],
			" view_scale=", data["view_scale"],
			" grip_frac=", data["grip_frac"], " fore_frac=", data["fore_frac"],
			" fore_dist=%.3f" % p._fore_dist)
		_cam.fov = 34.0
		_cam.position = Vector3(1.55, 1.05, 3.1)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.22)
		await _shot("v64av-size-%s.png" % wid)
	p.queue_free()
	await _wait(0.3)

func _lobbygun_shots() -> void:
	var world := _stage()
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	GS.profile["loadout"] = {"primaries": ["bear"],
		"pistol": "pistol", "melee": "pan"}
	world.add_child(preview)
	await _wait(1.0)
	for wid in ["bear", "longshot", "buzzsaw", "wasp"]:
		preview._build_gun(wid)
		preview._idle_alt = true
		preview._idle_timer = 999.0
		preview._idle_next = 999.0
		preview._idle_beh = ""
		preview._relaxed_w = 1.0
		await _wait(0.8)
		_cam.fov = 34.0
		_cam.position = Vector3(0.85, 1.12, 3.2)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.25)
		await _shot("v64av-size-lobby-%s.png" % wid)
	preview.queue_free()
	await _wait(0.3)
