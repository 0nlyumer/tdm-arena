extends Node
# Child EJ: 13 firearms fitted attach helpers + recess depth proof harness.
# Close crops dono sides + top + receiver/stock close + attach bare/full
# + LOD attach-node check + stand grip distances.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v88ej_guns.tscn -- --tag=before|after
var _tag := "after"
var _cam: Camera3D
var _fails := 0
var IDS := ["viper", "bear", "wasp", "falcon", "marksman", "longshot", "buzzsaw", "ridge", "kite", "hornet", "pistol", "pump", "crossbow"]
var ATTACH_MIN := {"viper": 5, "bear": 5, "wasp": 3, "falcon": 5, "marksman": 2, "twin": 2, "longshot": 4, "buzzsaw": 5, "ridge": 3, "kite": 4, "hornet": 4, "pistol": 4, "pump": 2, "crossbow": 2}
# receiver/stock crop centres in model-local metres (x from stock end)
var CROPS := {
	"viper": {"recv": Vector3(0.40, 0.02, 0), "stock": Vector3(0.12, -0.02, 0), "mag": Vector3(0.45, -0.13, 0)},
	"bear": {"recv": Vector3(0.44, 0.01, 0), "stock": Vector3(0.13, -0.02, 0), "mag": Vector3(0.47, -0.10, 0)},
	"wasp": {"recv": Vector3(0.24, 0.01, 0), "stock": Vector3(0.08, -0.04, 0), "mag": Vector3(0.20, -0.14, 0)},
	"falcon": {"recv": Vector3(0.42, 0.02, 0), "stock": Vector3(0.12, -0.02, 0), "mag": Vector3(0.47, -0.12, 0)},
	"marksman": {"recv": Vector3(0.42, 0.01, 0), "stock": Vector3(0.14, -0.04, 0), "mag": Vector3(0.52, -0.03, 0)},
	"twin": {"recv": Vector3(0.37, 0.0, 0), "stock": Vector3(0.14, -0.05, 0), "mag": Vector3(0.58, -0.03, 0)},
	"longshot": {"recv": Vector3(0.47, 0.02, 0), "stock": Vector3(0.16, -0.04, 0), "mag": Vector3(0.51, -0.06, 0)},
	"buzzsaw": {"recv": Vector3(0.42, 0.01, 0), "stock": Vector3(0.13, -0.02, 0), "mag": Vector3(0.50, -0.12, 0)},
	"ridge": {"recv": Vector3(0.46, 0.01, 0), "stock": Vector3(0.15, -0.04, 0), "mag": Vector3(0.51, -0.06, 0)},
	"kite": {"recv": Vector3(0.47, 0.01, 0), "stock": Vector3(0.15, -0.04, 0), "mag": Vector3(0.54, -0.08, 0)},
	"hornet": {"recv": Vector3(0.42, 0.02, 0), "stock": Vector3(0.12, -0.03, 0), "mag": Vector3(0.44, -0.14, 0)},
	"pistol": {"recv": Vector3(0.11, 0.02, 0), "stock": Vector3(0.065, -0.07, 0), "mag": Vector3(0.10, -0.03, 0)},
	"pump": {"recv": Vector3(0.38, 0.01, 0), "stock": Vector3(0.14, -0.04, 0), "mag": Vector3(0.62, -0.03, 0)},
	"crossbow": {"recv": Vector3(0.42, 0.03, 0), "stock": Vector3(0.14, -0.04, 0), "mag": Vector3(0.42, -0.09, 0), "grip": Vector3(0.32, -0.08, 0)},
}

func check(nm: String, ok: bool, detail := "") -> void:
	print("[EJ] ", "PASS " if ok else "FAIL ", nm, " ", detail)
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
	print("[EJ] shot ", fname, " err=", img.save_png(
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
	seed(70012)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
	get_tree().create_timer(600.0).timeout.connect(func() -> void:
		print("[EJ] WATCHDOG quit")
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
	GS.profile["coins"] = 50000
	if GS.profile.has("inventory"):
		GS.profile["inventory"]["equipped"]["gun_skin"] = "skin_factory"
	GS.apply_graphics()
	await _gun_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[EJ] DONE tag=", _tag, " fails=", _fails)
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

func _place_gun(world: Node3D, wid: String, variant: String) -> Array:
	var data := Weapons.get_data(wid)
	var packed = load(String(data["model"]))
	var gun: Node3D = packed.instantiate()
	var holder := Node3D.new()
	holder.position = Vector3(0, 1.15, 0)
	holder.add_child(gun)
	world.add_child(holder)
	var attach: Dictionary = {}
	for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
		var opts: Array = Weapons.attachment_options(wid, slot)
		attach[slot] = String(opts[-1]) if variant == "full" \
			and not opts.is_empty() else "none"
	if variant == "fitted":  # in-gun fitted helpers (scope none = fitted)
		var fitted_scope := {"viper": "red_dot", "bear": "red_dot",
			"wasp": "red_dot", "falcon": "scope2", "marksman": "scope4",
			"longshot": "scope8", "buzzsaw": "scope2", "ridge": "scope4",
			"kite": "scope4", "hornet": "red_dot", "pistol": "red_dot", "crossbow": "scope4"}
		attach = {"scope": String(fitted_scope.get(wid, "iron")),
			"grip": "vertical", "mag": "extended",
			"muzzle": "suppressor", "stock": "none", "laser": "laser"}
		if wid in ["twin", "pump"]:
			attach["muzzle"] = "choke"
			attach["stock"] = "bullet_loops"
	Player._apply_attachment_meshes(gun, data, wid, attach)
	await _wait(0.08)
	var ab := _aabb(gun)
	gun.position = -ab.get_center()
	return [holder, gun, ab, data]

func _gun_shots() -> void:
	var world := _stage()
	var fitted_only := _tag.contains("fittedonly")
	for wid in IDS:
		if fitted_only:
			var pf := await _place_gun(world, wid, "fitted")
			var hf: Node3D = pf[0]
			var abf: AABB = pf[2]
			print("[EJ] FITTED ", wid, " aabb=", abf.size.snapped(Vector3.ONE * 0.001))
			var cf2: Vector3 = CROPS[wid]["recv"]
			var tf2 := Vector3(cf2.x - abf.get_center().x, 1.15 + cf2.y + 0.05 - abf.get_center().y, 0)
			_cam.position = tf2 + Vector3(0.05, 0.04, clampf(abf.size.x * 0.42, 0.15, 0.38))
			_cam.look_at(tf2)
			await _wait(0.12)
			await _shot("v88ej-%s-close-fitted-%s.png" % [_tag, wid])
			var df := maxf(abf.size.x, abf.size.y * 1.78) * 1.30
			_cam.position = Vector3(0, 1.15, df)
			_cam.look_at(Vector3(0, 1.15, 0))
			await _wait(0.12)
			await _shot("v88ej-%s-attach-fitted-%s.png" % [_tag, wid])
			hf.queue_free()
			await _wait(0.1)
			continue
		# bare: armory visible side (+Z cam = Blender -Y), far side, top,
		# receiver / stock+grip / mag close crops (visible side)
		var placed := await _place_gun(world, wid, "bare")
		var holder: Node3D = placed[0]
		var ab: AABB = placed[2]
		var data: Dictionary = placed[3]
		print("[EJ] ARMORY ", wid, " ", data["name"],
			" aabb=", ab.size.snapped(Vector3.ONE * 0.001),
			" grip_frac=", data["grip_frac"], " fore_frac=", data["fore_frac"])
		check(wid + " aabb sane", ab.size.x > 0.15 and ab.size.y < 0.45,
			str(ab.size.snapped(Vector3.ONE * 0.001)))
		var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.30
		_cam.position = Vector3(0, 1.15, dist)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-armory-%s.png" % [_tag, wid])
		_cam.position = Vector3(0, 1.15, -dist)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-farside-%s.png" % [_tag, wid])
		_cam.position = Vector3(0, 1.15 + dist * 0.85, 0.001)
		_cam.look_at(Vector3(0, 1.15, 0), Vector3(0, 0, -1))
		await _wait(0.12)
		await _shot("v88ej-%s-top-%s.png" % [_tag, wid])
		# model-local (x, height) -> world: gun centred on holder
		var centre := ab.get_center()
		for crop in (["recv", "stock", "mag", "grip"] if CROPS[wid].has("grip") else ["recv", "stock", "mag"]):
			var c: Vector3 = CROPS[wid][crop]
			var target := Vector3(c.x - centre.x, 1.15 + c.y - centre.y, 0)
			var cd := clampf(ab.size.x * 0.55, 0.17, 0.46)
			_cam.position = target + Vector3(0.06, 0.03, cd)
			_cam.look_at(target)
			await _wait(0.12)
			await _shot("v88ej-%s-close-%s-%s.png" % [_tag, crop, wid])
		# far-side receiver close (both-sides detail proof)
		var c2: Vector3 = CROPS[wid]["recv"]
		var t2 := Vector3(c2.x - centre.x, 1.15 + c2.y - centre.y, 0)
		_cam.position = t2 + Vector3(-0.06, 0.03, -clampf(ab.size.x * 0.55, 0.17, 0.46))
		_cam.look_at(t2)
		await _wait(0.12)
		await _shot("v88ej-%s-close-recvfar-%s.png" % [_tag, wid])
		holder.queue_free()
		await _wait(0.1)
		# attach bare vs full
		for variant in ["bare", "fitted", "full"]:
			var p2 := await _place_gun(world, wid, variant)
			var h2: Node3D = p2[0]
			var g2: Node3D = p2[1]
			var ab2: AABB = p2[2]
			var vis: Array = []
			var stack: Array = [g2]
			while not stack.is_empty():
				var n: Node = stack.pop_back()
				if String(n.name).begins_with("attach_") and n is Node3D \
						and (n as Node3D).visible:
					vis.append(String(n.name))
				for ch in n.get_children():
					stack.append(ch)
			print("[EJ] ATTACH ", wid, " ", variant, " visible=", vis,
				" aabb=", ab2.size.snapped(Vector3.ONE * 0.001))
			if variant == "bare":
				check(wid + " attach bare hidden", vis.is_empty(), str(vis))
			elif variant == "fitted":
				var ingun := vis.filter(func(n): return not String(n).begins_with("attach_aj_"))
				check(wid + " fitted in-gun visible", ingun.size() >= 2, str(ingun))
			else:
				check(wid + " attach full visible", vis.size() >= int(ATTACH_MIN[wid]), str(vis))
			var d2 := maxf(ab2.size.x, ab2.size.y * 1.78) * 1.30
			_cam.position = Vector3(0, 1.15, d2)
			_cam.look_at(Vector3(0, 1.15, 0))
			await _wait(0.12)
			await _shot("v88ej-%s-attach-%s-%s.png" % [_tag, variant, wid])
			if variant == "fitted":
				var cf: Vector3 = CROPS[wid]["recv"]
				var tf := Vector3(cf.x - ab2.get_center().x, 1.15 + cf.y + 0.05 - ab2.get_center().y, 0)
				_cam.position = tf + Vector3(0.05, 0.04, clampf(ab2.size.x * 0.42, 0.15, 0.38))
				_cam.look_at(tf)
				await _wait(0.12)
				await _shot("v88ej-%s-close-fitted-%s.png" % [_tag, wid])
			h2.queue_free()
			await _wait(0.1)
	if fitted_only:
		return
	# shared texture set: textured materials par albedo lazmi resolve ho
	for wid in IDS:
		var p3 := await _place_gun(world, wid, "bare")
		var h3: Node3D = p3[0]
		var g3: Node3D = p3[1]
		var tex_ok := 0
		var tex_null := 0
		var st3: Array = [g3]
		while not st3.is_empty():
			var n3: Node = st3.pop_back()
			if n3 is MeshInstance3D and not String(n3.name).begins_with("attach_aj_"):  # AJ overlay flat mats, shared-tex check se bahar
				var mesh3 := (n3 as MeshInstance3D).mesh
				for s3 in range(mesh3.get_surface_count()):
					var m3 = mesh3.surface_get_material(s3)
					if m3 is StandardMaterial3D and (m3 as StandardMaterial3D).resource_name in ["GunMetalDark", "GunMetalMid", "GunPolymer", "GunDecal", "GunWood", "GunBakelite", "GunTan", "GunTanLight", "GunWalnut", "GunMagSteel", "GunGreen", "GunNickel", "GunBeltBox", "GunReceiverGrey", "GunSteelBright", "GunTanDark", "GunStockGrey"]:
						if (m3 as StandardMaterial3D).albedo_texture: tex_ok += 1
						else: tex_null += 1
			for ch3 in n3.get_children():
				st3.append(ch3)
		print("[EJ] TEX ", wid, " ok=", tex_ok, " null=", tex_null)
		check(wid + " shared tex resolve", tex_ok > 0 and tex_null == 0,
			"ok=%d null=%d" % [tex_ok, tex_null])
		h3.queue_free()
		await _wait(0.1)
	# LOD attach-node retention
	for wid in IDS:
		for lvl in [1, 2]:
			var path := Weapons.model_path(wid, lvl)
			var packed = load(path)
			check(wid + " lod" + str(lvl) + " loads", packed != null, path)
			if packed == null:
				continue
			var g: Node3D = packed.instantiate()
			world.add_child(g)
			await _wait(0.08)
			var names: Array = []
			var stack: Array = [g]
			while not stack.is_empty():
				var n: Node = stack.pop_back()
				names.append(String(n.name))
				for ch in n.get_children():
					stack.append(ch)
			var has_attach := false
			for nm in names:
				if nm.begins_with("attach_"):
					has_attach = true
			print("[EJ] LOD ", wid, " lvl=", lvl, " aabb=",
				_aabb(g).size.snapped(Vector3.ONE * 0.001),
				" attach_node=", has_attach)
			check(wid + " lod" + str(lvl) + " attach node", has_attach)
			g.queue_free()
			await _wait(0.08)
	# standalone red_dot decal clear-zone proof
	var rd = load("res://assets/models_v07/attach_red_dot.glb").instantiate()
	rd.position = Vector3(0, 1.15, 0)
	world.add_child(rd)
	await _wait(0.08)
	_cam.position = Vector3(0.02, 1.19, 0.22)
	_cam.look_at(Vector3(0, 1.18, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot.png" % _tag)
	_cam.position = Vector3(0.20, 1.20, 0.10)
	_cam.look_at(Vector3(0.02, 1.18, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-front.png" % _tag)
	# DK rear lens/ring faceting + glint side-profile proud check
	_cam.position = Vector3(-0.20, 1.20, -0.06)
	_cam.look_at(Vector3(-0.02, 1.18, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-rear.png" % _tag)
	_cam.position = Vector3(0.045, 1.186, 0.13)
	_cam.look_at(Vector3(0.035, 1.184, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-side.png" % _tag)
	# DM decal/battery overlap close crop (seedha side, text parhna)
	_cam.position = Vector3(-0.004, 1.184, 0.125)
	_cam.look_at(Vector3(0.0, 1.180, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-decal.png" % _tag)
	# DN turret 12-vert top + dot 7-gon front extreme close crops
	_cam.position = Vector3(-0.006, 1.365, 0.050)
	_cam.look_at(Vector3(-0.006, 1.208, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-turrettop.png" % _tag)
	_cam.position = Vector3(0.165, 1.192, 0.038)
	_cam.look_at(Vector3(0.040, 1.184, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-dot.png" % _tag)
	# DW battery cap flat disc close dono sides + turret tick top
	_cam.position = Vector3(0.022, 1.174, 0.105)
	_cam.look_at(Vector3(0.022, 1.172, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-battery.png" % _tag)
	_cam.position = Vector3(0.022, 1.174, -0.105)
	_cam.look_at(Vector3(0.022, 1.172, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-reddot-batteryfar.png" % _tag)
	rd.queue_free()
	await _wait(0.1)
	var em = load("res://assets/models_v07/attach_ext_mag.glb").instantiate()
	em.position = Vector3(0, 1.22, 0)
	world.add_child(em)
	await _wait(0.08)
	_cam.position = Vector3(0.03, 1.16, 0.34)
	_cam.look_at(Vector3(0.01, 1.14, 0))
	await _wait(0.12)
	await _shot("v88ej-%s-standalone-extmag.png" % _tag)
	em.queue_free()
	await _wait(0.1)
	# standalone scopes: decal clear-zone proof (CZ turret-forward zone)
	for sc in ["scope_2x", "scope_4x", "scope_8x"]:
		var so = load("res://assets/models_v07/attach_%s.glb" % sc).instantiate()
		so.position = Vector3(0, 1.15, 0)
		world.add_child(so)
		await _wait(0.08)
		print("[EJ] STANDALONE ", sc, " aabb=", _aabb(so).size.snapped(Vector3.ONE * 0.001))
		_cam.position = Vector3(-0.02, 1.19, 0.30)
		_cam.look_at(Vector3(-0.01, 1.17, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s.png" % [_tag, sc])
		# DM eyecup rear + objective glint front close crops
		_cam.position = Vector3(-0.24, 1.205, 0.08)
		_cam.look_at(Vector3(-0.08, 1.185, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-rear.png" % [_tag, sc])
		_cam.position = Vector3(0.24, 1.205, 0.08)
		_cam.look_at(Vector3(0.08, 1.185, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-front.png" % [_tag, sc])
		# DN objective ring lower-edge + parallax crescent + turret-cap
		# top + 2x band/mag tuck close crops (same camera before/after)
		var _fx: float = {"scope_2x": 0.0845, "scope_4x": 0.106, "scope_8x": 0.130}[sc]
		var _tx: float = {"scope_2x": 0.0237, "scope_4x": 0.0212, "scope_8x": 0.0182}[sc]
		_cam.position = Vector3(_fx + 0.085, 1.128, 0.105)
		_cam.look_at(Vector3(_fx - 0.012, 1.176, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-objclose.png" % [_tag, sc])
		_cam.position = Vector3(0.045, 1.192, 0.145)
		_cam.look_at(Vector3(0.045, 1.177, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-parallax.png" % [_tag, sc])
		_cam.position = Vector3(0.045, 1.192, -0.145)
		_cam.look_at(Vector3(0.045, 1.177, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-parallaxfar.png" % [_tag, sc])
		_cam.position = Vector3(_tx, 1.375, 0.055)
		_cam.look_at(Vector3(_tx, 1.205, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-turrettop.png" % [_tag, sc])
		if sc == "scope_2x":
			_cam.position = Vector3(-0.030, 1.190, 0.135)
			_cam.look_at(Vector3(-0.030, 1.177, 0))
			await _wait(0.12)
			await _shot("v88ej-%s-standalone-%s-band.png" % [_tag, sc])
		# DW knob cap tick/numbering close, front ring band bell
		# scallop close, extreme-angle hollow check (objective
		# below-side + eyecup rear) — same camera before/after
		_cam.position = Vector3(_tx, 1.186, 0.110)
		_cam.look_at(Vector3(_tx, 1.177, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-knobcap.png" % [_tag, sc])
		_cam.position = Vector3(_tx, 1.186, -0.110)
		_cam.look_at(Vector3(_tx, 1.177, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-knobcapfar.png" % [_tag, sc])
		var _bx: float = _fx * 0.54
		_cam.position = Vector3(_bx + 0.025, 1.205, 0.125)
		_cam.look_at(Vector3(_bx, 1.168, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-ringband.png" % [_tag, sc])
		_cam.position = Vector3(_fx + 0.135, 1.095, 0.135)
		_cam.look_at(Vector3(_fx - 0.025, 1.175, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-extreme.png" % [_tag, sc])
		_cam.position = Vector3(-_fx - 0.095, 1.125, 0.095)
		_cam.look_at(Vector3(-_fx + 0.015, 1.175, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-standalone-%s-eyerear.png" % [_tag, sc])
		so.queue_free()
		await _wait(0.1)
	# stand held: grip distances exact fractions unchanged
	var p := Player.new()
	p.setup(1, "GunsEB", "remote", 1, null)
	p.position = Vector3(0, 0.05, 0)
	p.rotation.y = PI
	p.yaw = PI
	p.pitch = 0.0
	world.add_child(p)
	await _wait(0.4)
	p.carried = ["viper", "crossbow"]
	if p._label:
		p._label.visible = false
	for wid in IDS:
		p.switch_weapon(wid)
		await _wait(0.25)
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
		print("[EJ] STAND ", wid, " rh_grip=%.3f lh_fore=%.3f fore_dist=%.3f" % [
			rh.distance_to(grip_w), lh.distance_to(fore_w), p._fore_dist])
		check(wid + " rh on grip", rh.distance_to(grip_w) < 0.06,
			"%.3f" % rh.distance_to(grip_w))
		_cam.position = Vector3(0.62, 1.44, 3.15)
		_cam.look_at(Vector3(0, 1.05, 0))
		await _wait(0.12)
		await _shot("v88ej-%s-stand-%s.png" % [_tag, wid])
	p.queue_free()
	await _wait(0.08)
