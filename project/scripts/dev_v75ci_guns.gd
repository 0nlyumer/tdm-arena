extends Node
# Child CI: crossbow+melee (pan/machete/crowbar/sickle) + attachments
# (standalone v07 GLB + AJ overlay scopes/grips/mags/muzzle/stocks) proof.
# Close crops dono sides + top + receiver/stock close + attach bare/full
# + LOD attach-node check + stand grip distances.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v75ci_guns.tscn -- --tag=before|after
var _tag := "after"
var _cam: Camera3D
var _fails := 0
var IDS := ["crossbow", "pan", "machete", "crowbar", "sickle"]
var ATTACH_MIN := {"crossbow": 1, "pan": 0, "machete": 0, "crowbar": 0, "sickle": 0}
# crop centres as AABB fractions (fx, fy) — crowbar/sickle GLB rotated
var CROPS := {
	"crossbow": {"recv": Vector2(0.55, 0.55), "stock": Vector2(0.16, 0.45),
		"mag": Vector2(0.82, 0.55)},
	"pan": {"recv": Vector2(0.68, 0.5), "stock": Vector2(0.22, 0.5),
		"mag": Vector2(0.90, 0.5)},
	"machete": {"recv": Vector2(0.58, 0.5), "stock": Vector2(0.12, 0.5),
		"mag": Vector2(0.92, 0.55)},
	"crowbar": {"recv": Vector2(0.50, 0.5), "stock": Vector2(0.14, 0.5),
		"mag": Vector2(0.92, 0.35)},
	"sickle": {"recv": Vector2(0.62, 0.72), "stock": Vector2(0.16, 0.22),
		"mag": Vector2(0.88, 0.55)},
}
# AJ overlay combos: [gun, label, selection, min attach_aj/attach nodes]
var AJ_COMBOS := [
	["viper", "holo-comp-angled-quick-tactical-laser",
		{"scope": "holo", "muzzle": "compensator", "grip": "angled",
		"mag": "quickdraw", "stock": "tactical", "laser": "laser"}, 10],
	["viper", "scope3-brake-thumb-extquick",
		{"scope": "scope3", "muzzle": "muzzle_brake", "grip": "thumb",
		"mag": "ext_quickdraw", "stock": "none", "laser": "none"}, 8],
	["falcon", "scope6-flash-half-extended",
		{"scope": "scope6", "muzzle": "flash_hider", "grip": "half",
		"mag": "extended", "stock": "none", "laser": "none"}, 8],
	["falcon", "light-suppressor-vertical",
		{"scope": "none", "muzzle": "suppressor", "grip": "light",
		"mag": "standard", "stock": "none", "laser": "none"}, 2],
	["longshot", "cheekpad-quickdraw",
		{"scope": "none", "muzzle": "none", "grip": "none",
		"mag": "quickdraw", "stock": "cheek_pad", "laser": "none"}, 5],
	["longshot", "bulletloops",
		{"scope": "none", "muzzle": "none", "grip": "none",
		"mag": "standard", "stock": "bullet_loops", "laser": "none"}, 4],
	["pump", "choke-bulletloops-vertical",
		{"scope": "none", "muzzle": "choke", "grip": "vertical",
		"mag": "standard", "stock": "bullet_loops", "laser": "none"}, 6],
	["twin", "choke-bulletloops",
		{"scope": "none", "muzzle": "choke", "grip": "none",
		"mag": "standard", "stock": "bullet_loops", "laser": "none"}, 6],
	["viper", "scope4swap-suppressor-extended",
		{"scope": "scope4", "muzzle": "suppressor", "grip": "vertical",
		"mag": "extended", "stock": "none", "laser": "laser"}, 5],
	["crossbow", "scope2swap",
		{"scope": "scope2", "muzzle": "none", "grip": "none",
		"mag": "standard", "stock": "none", "laser": "none"}, 1],
]
var STANDALONE := ["scope_2x", "scope_4x", "scope_8x", "red_dot",
	"suppressor", "foregrip", "ext_mag", "laser"]

func check(nm: String, ok: bool, detail := "") -> void:
	print("[CI] ", "PASS " if ok else "FAIL ", nm, " ", detail)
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
	print("[CI] shot ", fname, " err=", img.save_png(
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
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[CI] WATCHDOG quit")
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
	print("[CI] DONE tag=", _tag, " fails=", _fails)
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
	Player._apply_attachment_meshes(gun, data, wid, attach)
	await _wait(0.3)
	var ab := _aabb(gun)
	gun.position = -ab.get_center()
	return [holder, gun, ab, data]

func _gun_shots() -> void:
	var world := _stage()
	for wid in IDS:
		# bare: armory visible side (+Z cam = Blender -Y), far side, top,
		# receiver / stock+grip / mag close crops (visible side)
		var placed := await _place_gun(world, wid, "bare")
		var holder: Node3D = placed[0]
		var ab: AABB = placed[2]
		var data: Dictionary = placed[3]
		print("[CI] ARMORY ", wid, " ", data["name"],
			" aabb=", ab.size.snapped(Vector3.ONE * 0.001),
			" grip_frac=", data["grip_frac"], " fore_frac=", data["fore_frac"])
		check(wid + " aabb sane", ab.size.x > 0.15 and ab.size.y < 0.80,
			str(ab.size.snapped(Vector3.ONE * 0.001)))
		var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.30
		_cam.position = Vector3(0, 1.15, dist)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v75ci-%s-armory-%s.png" % [_tag, wid])
		_cam.position = Vector3(0, 1.15, -dist)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v75ci-%s-farside-%s.png" % [_tag, wid])
		_cam.position = Vector3(0, 1.15 + dist * 0.85, 0.001)
		_cam.look_at(Vector3(0, 1.15, 0), Vector3(0, 0, -1))
		await _wait(0.25)
		await _shot("v75ci-%s-top-%s.png" % [_tag, wid])
		# model-local (x, height) -> world: gun centred on holder
		for crop in ["recv", "stock", "mag"]:
			var c: Vector2 = CROPS[wid][crop]
			var target := Vector3((c.x - 0.5) * ab.size.x,
				1.15 + (c.y - 0.5) * ab.size.y, 0)
			var cd := clampf(ab.size.x * 0.55, 0.17, 0.46)
			_cam.position = target + Vector3(0.06, 0.03, cd)
			_cam.look_at(target)
			await _wait(0.25)
			await _shot("v75ci-%s-close-%s-%s.png" % [_tag, crop, wid])
		# far-side receiver close (both-sides detail proof)
		var c2: Vector2 = CROPS[wid]["recv"]
		var t2 := Vector3((c2.x - 0.5) * ab.size.x,
			1.15 + (c2.y - 0.5) * ab.size.y, 0)
		_cam.position = t2 + Vector3(-0.06, 0.03, -clampf(ab.size.x * 0.55, 0.17, 0.46))
		_cam.look_at(t2)
		await _wait(0.25)
		await _shot("v75ci-%s-close-recvfar-%s.png" % [_tag, wid])
		holder.queue_free()
		await _wait(0.2)
		# attach bare vs full
		for variant in ["bare", "full"]:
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
			print("[CI] ATTACH ", wid, " ", variant, " visible=", vis,
				" aabb=", ab2.size.snapped(Vector3.ONE * 0.001))
			if variant == "bare":
				check(wid + " attach bare hidden", vis.is_empty(), str(vis))
			else:
				check(wid + " attach full visible", vis.size() >= int(ATTACH_MIN[wid]), str(vis))
			var d2 := maxf(ab2.size.x, ab2.size.y * 1.78) * 1.30
			_cam.position = Vector3(0, 1.15, d2)
			_cam.look_at(Vector3(0, 1.15, 0))
			await _wait(0.25)
			await _shot("v75ci-%s-attach-%s-%s.png" % [_tag, variant, wid])
			h2.queue_free()
			await _wait(0.2)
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
			if n3 is MeshInstance3D:
				var mesh3 := (n3 as MeshInstance3D).mesh
				for s3 in range(mesh3.get_surface_count()):
					var m3 = mesh3.surface_get_material(s3)
					if m3 is StandardMaterial3D and (m3 as StandardMaterial3D).resource_name in ["GunMetalDark", "GunMetalMid", "GunPolymer", "GunDecal", "GunWood", "GunMagSteel", "GunSteelBright", "GunLimb", "GunCastIron", "GunBladeSteel", "GunCrowbarRed"]:
						if (m3 as StandardMaterial3D).albedo_texture: tex_ok += 1
						else: tex_null += 1
			for ch3 in n3.get_children():
				st3.append(ch3)
		print("[CI] TEX ", wid, " ok=", tex_ok, " null=", tex_null)
		check(wid + " shared tex resolve", tex_ok > 0 and tex_null == 0,
			"ok=%d null=%d" % [tex_ok, tex_null])
		h3.queue_free()
		await _wait(0.2)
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
			await _wait(0.15)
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
			print("[CI] LOD ", wid, " lvl=", lvl, " aabb=",
				_aabb(g).size.snapped(Vector3.ONE * 0.001),
				" attach_node=", has_attach)
			check(wid + " lod" + str(lvl) + " attach node", has_attach or wid != "crossbow")
			g.queue_free()
			await _wait(0.15)
	# crossbow fitted scope+quiver forced visible (detail proof)
	var pq := await _place_gun(world, "crossbow", "bare")
	var hq: Node3D = pq[0]
	var gq: Node3D = pq[1]
	for nm in ["attach_scope_4x", "attach_quiver"]:
		var nd := gq.find_child(nm, true, false) as Node3D
		check("crossbow fitted " + nm, nd != null)
		if nd: nd.visible = true
	var abq := _aabb(gq)
	gq.position = -abq.get_center()
	print("[CI] CROSSBOW fitted aabb=", abq.size.snapped(Vector3.ONE * 0.001))
	var dq := maxf(abq.size.x, abq.size.y * 1.78) * 1.25
	_cam.position = Vector3(0, 1.15, dq)
	_cam.look_at(Vector3(0, 1.15, 0))
	await _wait(0.25)
	await _shot("v75ci-%s-fitted-crossbow.png" % _tag)
	_cam.position = Vector3(0, 1.15 + dq * 0.85, 0.001)
	_cam.look_at(Vector3(0, 1.15, 0), Vector3(0, 0, -1))
	await _wait(0.25)
	await _shot("v75ci-%s-fittedtop-crossbow.png" % _tag)
	hq.queue_free()
	await _wait(0.2)
	# standalone attachment GLBs (models_v07): AABB/node/tex + shots
	for anm in STANDALONE:
		var apath: String = "res://assets/models_v07/attach_" + String(anm) + ".glb"
		var apacked = load(apath)
		check("standalone " + anm + " loads", apacked != null, apath)
		if apacked == null:
			continue
		var ah := Node3D.new()
		ah.position = Vector3(0, 1.15, 0)
		var ag: Node3D = apacked.instantiate()
		ah.add_child(ag)
		world.add_child(ah)
		await _wait(0.2)
		var aab := _aabb(ag)
		ag.position = -aab.get_center()
		var names2: Array = []
		var tok := 0
		var tnull := 0
		var stack2: Array = [ag]
		while not stack2.is_empty():
			var n2: Node = stack2.pop_back()
			names2.append(String(n2.name))
			if n2 is MeshInstance3D:
				var mesh2 := (n2 as MeshInstance3D).mesh
				for s2 in range(mesh2.get_surface_count()):
					var m2 = mesh2.surface_get_material(s2)
					if m2 is StandardMaterial3D and (m2 as StandardMaterial3D).resource_name in ["GunMetalDark", "GunMetalMid", "GunPolymer", "GunMagSteel", "GunDecal", "Attach_WornMetal", "Attach_Polymer", "Attach_MagSteel"]:
						if (m2 as StandardMaterial3D).albedo_texture: tok += 1
						else: tnull += 1
			for ch2 in n2.get_children():
				stack2.append(ch2)
		print("[CI] STANDALONE ", anm, " aabb=",
			aab.size.snapped(Vector3.ONE * 0.001), " nodes=", names2,
			" tex_ok=", tok, " tex_null=", tnull)
		check("standalone " + anm + " node", ("attach_" + anm) in names2)
		check("standalone " + anm + " tex", tok > 0 and tnull == 0,
			"ok=%d null=%d" % [tok, tnull])
		var da := maxf(aab.size.x, aab.size.y * 1.78) * 1.45
		_cam.position = Vector3(0.03, 1.18, da)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v75ci-%s-standalone-%s.png" % [_tag, anm])
		_cam.position = Vector3(-0.03, 1.18, -da)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v75ci-%s-standalonefar-%s.png" % [_tag, anm])
		ah.queue_free()
		await _wait(0.2)
	# AJ overlay combos on representative guns (fit retain proof)
	for combo in AJ_COMBOS:
		var wid2: String = combo[0]
		var label: String = combo[1]
		var data2 := Weapons.get_data(wid2)
		var packed2 = load(String(data2["model"]))
		var holder2 := Node3D.new()
		holder2.position = Vector3(0, 1.15, 0)
		var gun2: Node3D = packed2.instantiate()
		holder2.add_child(gun2)
		world.add_child(holder2)
		Player._apply_attachment_meshes(gun2, data2, wid2, combo[2])
		await _wait(0.3)
		var vis2: Array = []
		var stack3: Array = [gun2]
		while not stack3.is_empty():
			var n3: Node = stack3.pop_back()
			if String(n3.name).begins_with("attach_") and n3 is Node3D \
					and (n3 as Node3D).visible:
				vis2.append(String(n3.name))
			for ch3 in n3.get_children():
				stack3.append(ch3)
		var ab3 := _aabb(gun2)
		gun2.position = -ab3.get_center()
		print("[CI] AJ ", wid2, " ", label, " visible=", vis2.size(),
			" aabb=", ab3.size.snapped(Vector3.ONE * 0.001))
		check("aj " + wid2 + " " + label, vis2.size() >= int(combo[3]),
			str(vis2.size()))
		var d3 := maxf(ab3.size.x, ab3.size.y * 1.78) * 1.22
		_cam.position = Vector3(0, 1.15, d3)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.25)
		await _shot("v75ci-%s-aj-%s-%s.png" % [_tag, wid2, label])
		holder2.queue_free()
		await _wait(0.2)
	# stand held: grip distances exact fractions unchanged
	var p := Player.new()
	p.setup(1, "GunsCI", "remote", 1, null)
	p.position = Vector3(0, 0.05, 0)
	p.rotation.y = PI
	p.yaw = PI
	p.pitch = 0.0
	world.add_child(p)
	await _wait(0.7)
	p.carried = ["viper", "pistol"]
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
		print("[CI] STAND ", wid, " rh_grip=%.3f lh_fore=%.3f fore_dist=%.3f" % [
			rh.distance_to(grip_w), lh.distance_to(fore_w), p._fore_dist])
		check(wid + " rh on grip", rh.distance_to(grip_w) < (0.06 if wid == "crossbow" else 0.12),
			"%.3f" % rh.distance_to(grip_w))
		_cam.position = Vector3(0.62, 1.44, 3.15)
		_cam.look_at(Vector3(0, 1.05, 0))
		await _wait(0.22)
		await _shot("v75ci-%s-stand-%s.png" % [_tag, wid])
	p.queue_free()
	await _wait(0.3)
