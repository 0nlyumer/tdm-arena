extends Node
# v4.1 Omer feedback harness: PRIORITY lobby proper shot (saaray buttons
# placement), helmet Lv1-3 + bag Lv1-3 bari shots, bag NAYI design options
# A/B/C (sirf dikhane ke liye — equip/final lock NAHI), map/HUD/loadout proof.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v41_shots.tscn [-- --lobby-only|--gear-only|--map-only]
const LobbyScript := preload("res://scripts/lobby.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")
const MatchScript := preload("res://scripts/match.gd")
var _cam: Camera3D
var _stage: Node3D
var _fails := 0

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V41] ", "PASS " if ok else "FAIL ", nm, " ", detail)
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
	print("[V41] shot ", fname, " ", img.get_size(), " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _label(text: String, pos: Vector3, size := 72) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0016
	l.outline_size = 10
	l.outline_modulate = Color(0, 0, 0, 0.85)
	l.position = pos
	_stage.add_child(l)

func _clear() -> void:
	for c in _stage.get_children():
		_stage.remove_child(c)
		c.queue_free()
	await _wait(0.15)

func _ready() -> void:
	seed(41)
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[V41] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aa"] = "Off"
	_checks()
	var args := OS.get_cmdline_user_args()
	_build_stage()
	if "--gear-only" in args:
		await _gear_shots()
		await _bag_options()
	elif "--final-only" in args:
		await _bg_options()
		await _hud_shots()
	elif "--hud-only" in args:
		await _hud_shots()
	elif "--map-only" in args:
		await _map_shots()
		await _hud_shots()
	elif "--lobby-only" in args:
		await _lobby_shots()
	elif "--armory-only" in args:
		_stage.visible = false
		var lobby2 := CanvasLayer.new()
		lobby2.set_script(LobbyScript)
		add_child(lobby2)
		lobby2.build(self)
		await _wait(1.2)
		lobby2.show_screen("inventory")
		await _wait(1.0)
		await _shot("v41-inventory.png")
		lobby2.show_screen("armory")
		await _wait(0.7)
		lobby2._select_armory("viper")
		await _wait(0.7)
		await _shot("v41-armory-loadout.png")
	elif "--bg-only" in args:
		await _bg_options()
		await _idle_shots()
	else:
		await _lobby_shots()  # SAB SE PEHLE — placement hidayat ke liye
		await _bg_options()
		await _idle_shots()
		await _gear_shots()
		await _bag_options()
		await _map_shots()
		await _hud_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V41] DONE fails=", _fails)
	get_tree().quit(_fails)

func _checks() -> void:
	# loadout max4 + min1 + sidearm/melee
	GS.profile["loadout"] = {"primaries": ["viper", "bear", "falcon", "wasp"],
		"pistol": "pistol", "melee": "pan"}
	check("loadout max4 full", GS.toggle_loadout_primary("hornet") != "")
	check("loadout remove ok", GS.toggle_loadout_primary("wasp") == "")
	check("loadout add ok", GS.toggle_loadout_primary("hornet") == "")
	check("loadout primaries 4", GS.loadout_primaries().size() == 4,
		str(GS.loadout_primaries()))
	GS.set_loadout_sidearm("machete")
	check("melee set", String(GS.loadout_data()["melee"]) == "machete")
	GS.set_loadout_sidearm("pan")
	# map constants: spawn room offset, border/ramps exist in builder
	check("primary ids", Weapons.PRIMARY_IDS.size() == 12)
	check("sky panorama exists",
		ResourceLoader.exists("res://assets/textures/sky_panorama.png"))

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.36, 0.42, 0.52)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.94)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.34, 0.35, 0.36)
	gm.roughness = 0.95
	ground.material_override = gm
	ground.position.y = -0.02
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 42.0
	add_child(_cam)
	_stage = Node3D.new()
	add_child(_stage)

func _lobby_shots() -> void:
	_stage.visible = false
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	print("[V41] lobby build start")
	lobby.build(self)
	print("[V41] lobby built")
	await _wait(1.6)
	lobby.show_screen("lobby")
	await _wait(0.9)
	await _shot("v41-lobby-buttons.png")
	lobby.show_screen("armory")
	await _wait(0.8)
	if lobby.has_method("_select_armory"):
		lobby._select_armory("viper")
	await _wait(0.8)
	await _shot("v41-armory-loadout.png")
	lobby.show_screen("inventory")
	await _wait(1.6)
	await _shot("v41-inventory.png")
	lobby.queue_free()
	await _wait(0.3)
	_stage.visible = true

func _equip(iid: String) -> void:
	if not GS.inventory_owned().has(iid):
		GS.inventory_owned().append(iid)
	GS.equip_item(iid)

func _gear_shots() -> void:
	GS.profile["character"] = 1
	GS.settings["hide_own_helmet"] = false
	GS.settings["show_lobby_weapon"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	await _clear()
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	_stage.add_child(preview)
	await _wait(1.2)
	var combos := [
		["helm1_steel", "bag1_canvas", "lv1"],
		["helm2_olive", "bag2_olive", "lv2"],
		["helm3_blackgold", "bag3_assault", "lv3"]]
	for combo in combos:
		_equip(combo[0])
		_equip(combo[1])
		preview.apply_equipment()
		for view in ["front", "back", "head", "bagclose"]:
			for c in _stage.get_children():
				if c is Label3D:
					c.queue_free()
			preview.rotation.y = PI if view in ["back", "bagclose"] else -0.35
			_label(String(combo[2]).to_upper() + " HELMET + BAG — " + view.to_upper(),
				Vector3(0, 2.14, 0), 64)
			match view:
				"head":
					_cam.position = Vector3(0.62, 1.72, 1.45)
					_cam.look_at(Vector3(0, 1.56, 0))
				"bagclose":
					_cam.position = Vector3(0.55, 1.42, 1.25)
					_cam.look_at(Vector3(0, 1.22, 0))
				_:
					_cam.position = Vector3(0.25, 1.30, 3.3)
					_cam.look_at(Vector3(0, 0.98, 0))
			await _wait(0.45)
			await _shot("v41-gear-%s-%s.png" % [combo[2], view])

# ---- bag NAYI design options (prototype geometry, equip lock NAHI) ----
func _mat(c: Color, rough := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, c: Color,
		scale := Vector3.ONE, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.scale = scale
	mi.rotation = rot
	mi.material_override = _mat(c)
	parent.add_child(mi)
	return mi

func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 28
	s.rings = 18
	return s

func _capsule(r: float, h: float) -> CapsuleMesh:
	var s := CapsuleMesh.new()
	s.radius = r
	s.height = h
	s.radial_segments = 24
	return s

func _torus(inner: float, outer: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 28
	t.ring_segments = 12
	return t

func _bag_option(kind: String) -> Node3D:
	var root := Node3D.new()
	var olive := Color(0.36, 0.42, 0.28)
	var dark := Color(0.20, 0.22, 0.18)
	var tan := Color(0.62, 0.52, 0.36)
	match kind:
		"a":  # Gol Thaila: teardrop body, flap, side capsule pockets
			_part(root, _sphere(0.30), Vector3(0, 0, 0), olive,
				Vector3(0.92, 1.28, 0.62))
			_part(root, _sphere(0.24), Vector3(0, 0.30, 0.03), olive.darkened(0.12),
				Vector3(1.0, 0.55, 0.72))
			_part(root, _capsule(0.075, 0.34), Vector3(-0.30, -0.10, 0.02), tan)
			_part(root, _capsule(0.075, 0.34), Vector3(0.30, -0.10, 0.02), tan)
			_part(root, _torus(0.10, 0.135), Vector3(0, 0.42, -0.02), dark,
				Vector3.ONE, Vector3(0, 0, 0))
			for sx in [-0.13, 0.13]:
				var strap := BoxMesh.new()
				strap.size = Vector3(0.055, 0.62, 0.03)
				_part(root, strap, Vector3(sx, 0.02, 0.185), dark)
		"b":  # Assault Curve: squashed capsule, roll top, front pouch
			_part(root, _capsule(0.27, 0.86), Vector3(0, 0, 0),
				Color(0.30, 0.34, 0.30), Vector3(1.02, 1.0, 0.66))
			var roll := CylinderMesh.new()
			roll.top_radius = 0.13
			roll.bottom_radius = 0.13
			roll.height = 0.46
			roll.radial_segments = 24
			_part(root, roll, Vector3(0, 0.42, 0), tan, Vector3.ONE,
				Vector3(0, 0, PI / 2))
			_part(root, _sphere(0.20), Vector3(0, -0.16, 0.14),
				Color(0.36, 0.40, 0.34), Vector3(1.05, 1.15, 0.55))
			for i in range(3):
				var molle := BoxMesh.new()
				molle.size = Vector3(0.34, 0.035, 0.025)
				_part(root, molle, Vector3(0, -0.28 + i * 0.13, 0.245), dark)
		"c":  # Hard Shell: smooth shell, diagonal zips, grab handle
			_part(root, _sphere(0.31), Vector3(0, 0, 0),
				Color(0.16, 0.18, 0.22), Vector3(0.95, 1.30, 0.60))
			_part(root, _sphere(0.27), Vector3(0, -0.05, 0.06),
				Color(0.22, 0.26, 0.32), Vector3(0.88, 1.12, 0.55))
			for i in range(2):
				var zip := BoxMesh.new()
				zip.size = Vector3(0.44, 0.022, 0.02)
				_part(root, zip, Vector3(0, 0.16 - i * 0.30, 0.205),
					Color(0.85, 0.62, 0.20), Vector3.ONE, Vector3(0, 0, -0.42))
			_part(root, _torus(0.09, 0.12), Vector3(0, 0.44, 0), dark)
			_part(root, _capsule(0.06, 0.30), Vector3(-0.29, -0.18, 0.03),
				Color(0.30, 0.34, 0.40))
			_part(root, _capsule(0.06, 0.30), Vector3(0.29, -0.18, 0.03),
				Color(0.30, 0.34, 0.40))
	return root

func _bag_options() -> void:
	# teeno options aik saath bari shot + har aik alag close
	await _clear()
	var names := {"a": "A — GOL THAILA", "b": "B — ASSAULT CURVE",
		"c": "C — HARD SHELL"}
	var xs := {"a": -0.95, "b": 0.0, "c": 0.95}
	for kind in ["a", "b", "c"]:
		var bag := _bag_option(kind)
		bag.position = Vector3(xs[kind], 1.18, 0)
		_stage.add_child(bag)
		_label(names[kind], Vector3(xs[kind], 1.86, 0), 56)
	_label("BAG NAYI DESIGN — OMER SELECT KAREIN (FINAL LOCK NAHI)",
		Vector3(0, 2.14, 0), 52)
	_cam.position = Vector3(0, 1.35, 3.4)
	_cam.look_at(Vector3(0, 1.18, 0))
	await _wait(0.4)
	await _shot("v41-bag-options-abc.png")
	for kind in ["a", "b", "c"]:
		await _clear()
		_equip("helm2_olive")
		_equip("bag_none")
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		preview.rotation.y = PI - 0.35
		_stage.add_child(preview)
		await _wait(0.8)
		var bag := _bag_option(kind)
		bag.position = Vector3(0, 1.22, -0.21)
		bag.scale = Vector3.ONE * 0.80
		bag.rotation.y = PI
		preview.add_child(bag)
		_label("OPTION " + names[kind] + " — PEHNA HUA", Vector3(0, 2.14, 0), 56)
		_cam.position = Vector3(0.55, 1.45, 3.2)
		_cam.look_at(Vector3(0, 1.15, 0))
		await _wait(0.35)
		await _shot("v41-bag-option-%s-worn.png" % kind)

# ---- lobby background 3D place OPTIONS (final lock NAHI, Omer select) ----
func _bg_box(parent: Node3D, pos: Vector3, size: Vector3, c: Color,
		rot_y := 0.0, tex := "") -> void:
	if tex != "":
		var uv := Vector3(28, 28, 1) if size.y < 0.2 else Vector3.ZERO
		MapBuilder.add_tex_box(parent, pos, size, tex, c, rot_y, false,
			0.30, 0.88, 0.08, uv)
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = _mat(c, 0.92)
	mi.mesh = bm
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)

func _bg_cyl(parent: Node3D, pos: Vector3, r: float, h: float, c: Color,
		top_r := -1.0) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r if top_r < 0 else top_r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 20
	cm.material = _mat(c, 0.92)
	mi.mesh = cm
	mi.position = pos
	parent.add_child(mi)

func _bg_place(kind: String) -> Node3D:
	var root := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	match kind:
		"a":  # Depot Yard sunset: warehouse, containers, crane, poles
			_bg_box(root, Vector3(0, -0.05, -6), Vector3(70, 0.1, 46),
				Color(0.62, 0.60, 0.56), 0, "concrete")
			_bg_box(root, Vector3(-7, 3.2, -19), Vector3(17, 6.4, 7),
				Color(0.55, 0.58, 0.55), 0, "warehouse_wall")
			_bg_box(root, Vector3(-7, 6.8, -19), Vector3(17.6, 0.8, 7.6),
				Color(0.30, 0.28, 0.26))
			for i in range(5):
				_bg_box(root, Vector3(-13.5 + i * 3.2, 4.6, -15.4),
					Vector3(2.0, 1.6, 0.15), Color(0.85, 0.72, 0.42))
			var cont_cols := [Color(0.16, 0.28, 0.46), Color(0.50, 0.20, 0.14),
				Color(0.30, 0.38, 0.22), Color(0.28, 0.34, 0.40)]
			for i in range(6):
				var cx := -13.0 + i * 5.4
				_bg_box(root, Vector3(cx, 1.3, -12.5 - (i % 2) * 2.8),
					Vector3(6.0, 2.6, 2.5), cont_cols[i % 4],
					rng.randf_range(-0.06, 0.06), "container_side")
				if i % 2 == 0:
					_bg_box(root, Vector3(cx, 3.9, -12.5),
						Vector3(6.0, 2.6, 2.5), cont_cols[(i + 2) % 4],
						0, "container_side")
			# gantry crane door tak
			for sx in [-1, 1]:
				_bg_box(root, Vector3(11 + sx * 5.5, 6, -24),
					Vector3(0.7, 12, 0.7), Color(0.72, 0.48, 0.20))
			_bg_box(root, Vector3(11, 12.3, -24), Vector3(15, 0.9, 0.9),
				Color(0.78, 0.52, 0.22))
			for px in [-9.0, 8.0]:
				_bg_cyl(root, Vector3(px, 3.4, -7), 0.09, 6.8,
					Color(0.30, 0.32, 0.34))
				_bg_box(root, Vector3(px, 6.9, -7), Vector3(1.1, 0.18, 0.4),
					Color(0.95, 0.82, 0.55))
		"b":  # Rooftop city dusk: buildings, water tower, antennas
			_bg_box(root, Vector3(0, -0.05, -4), Vector3(46, 0.1, 30),
				Color(0.48, 0.48, 0.50), 0, "concrete")
			_bg_box(root, Vector3(0, 0.45, -9.5), Vector3(46, 0.9, 0.5),
				Color(0.38, 0.38, 0.40))
			for i in range(14):
				var bx := -34.0 + i * 5.2 + rng.randf_range(-1, 1)
				var bh := rng.randf_range(7, 22)
				var bz := -26.0 - rng.randf_range(0, 18)
				_bg_box(root, Vector3(bx, bh / 2 - 2, bz),
					Vector3(rng.randf_range(4, 7), bh, 6),
					Color(0.42, 0.46, 0.55).lightened(rng.randf_range(0, 0.14)),
					0, "warehouse_wall")
				for wy in range(4):
					for wx in range(3):
						if rng.randf() < 0.55:
							_bg_box(root, Vector3(bx - 1.4 + wx * 1.4,
								1.5 + wy * bh / 4.5, bz + 3.06),
								Vector3(0.65, 0.9, 0.08),
								Color(0.98, 0.80, 0.45))
			_bg_cyl(root, Vector3(6.5, 3.4, -8), 1.15, 2.2,
				Color(0.45, 0.36, 0.28))
			_bg_cyl(root, Vector3(6.5, 5.1, -8), 1.35, 1.2,
				Color(0.36, 0.30, 0.26), 0.25)
			for lx in [-6.0, 5.0]:
				_bg_cyl(root, Vector3(lx, 2.2, -5.5), 0.05, 4.4,
					Color(0.25, 0.25, 0.27))
			for i in range(11):  # string lights
				var t := float(i) / 10.0
				var lx2 := lerpf(-6.0, 5.0, t)
				var ly := 4.35 - sin(t * PI) * 0.55
				var bulb := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 0.07
				sm.height = 0.14
				var bmat := StandardMaterial3D.new()
				bmat.albedo_color = Color(1, 0.82, 0.45)
				bmat.emission_enabled = true
				bmat.emission = Color(1, 0.75, 0.35)
				bmat.emission_energy_multiplier = 2.0
				sm.material = bmat
				bulb.mesh = sm
				bulb.position = Vector3(lx2, ly, -5.5)
				root.add_child(bulb)
		"c":  # Mountain camp dawn: hills, pines, tent, campfire
			_bg_box(root, Vector3(0, -0.05, -8), Vector3(80, 0.1, 52),
				Color(0.42, 0.50, 0.34), 0, "grass")
			for i in range(6):
				var hx := -42.0 + i * 17.0
				_bg_cyl(root, Vector3(hx, 5.5, -42 - (i % 2) * 9),
					rng.randf_range(13, 20), 15,
					Color(0.24, 0.34, 0.28), 2.5)
				_bg_cyl(root, Vector3(hx, 12.2, -42 - (i % 2) * 9),
					3.4, 3.2, Color(0.92, 0.94, 0.96), 0.4)
			for i in range(26):
				var tx := rng.randf_range(-22, 22)
				if absf(tx) < 3.4:
					continue
				var tz := rng.randf_range(-20, -6)
				var th := rng.randf_range(2.6, 4.6)
				_bg_cyl(root, Vector3(tx, 0.5, tz), 0.09, 1.0,
					Color(0.32, 0.24, 0.18))
				_bg_cyl(root, Vector3(tx, 0.8 + th / 2, tz), th * 0.30, th,
					Color(0.16, 0.32, 0.20), 0.12)
			# tent (prism-ish: rotated box pair) + campfire glow
			_bg_box(root, Vector3(-4.6, 0.75, -4.6), Vector3(2.4, 0.12, 2.6),
				Color(0.72, 0.46, 0.20), 0.0)
			var tent_l := MeshInstance3D.new()
			var tb := BoxMesh.new()
			tb.size = Vector3(1.7, 0.08, 2.6)
			tb.material = _mat(Color(0.78, 0.50, 0.22))
			tent_l.mesh = tb
			tent_l.position = Vector3(-5.25, 0.72, -4.6)
			tent_l.rotation.z = 0.72
			root.add_child(tent_l)
			var tent_r := tent_l.duplicate() as MeshInstance3D
			tent_r.position = Vector3(-3.95, 0.72, -4.6)
			tent_r.rotation.z = -0.72
			root.add_child(tent_r)
			for i in range(7):
				var a := TAU * i / 7.0
				_bg_cyl(root, Vector3(3.8 + cos(a) * 0.55, 0.14,
					-3.6 + sin(a) * 0.55), 0.16, 0.28, Color(0.42, 0.42, 0.44))
			var fire := OmniLight3D.new()
			fire.position = Vector3(3.8, 0.7, -3.6)
			fire.light_color = Color(1, 0.62, 0.28)
			fire.light_energy = 2.2
			fire.omni_range = 7.0
			root.add_child(fire)
			_bg_cyl(root, Vector3(3.8, 0.35, -3.6), 0.30, 0.7,
				Color(0.98, 0.55, 0.18), 0.05)
	return root

func _bg_options() -> void:
	GS.profile["character"] = 1
	var names := {"a": "OPTION A — DEPOT YARD SUNSET",
		"b": "OPTION B — ROOFTOP CITY DUSK",
		"c": "OPTION C — MOUNTAIN CAMP DAWN"}
	for kind in ["a", "b", "c"]:
		await _clear()
		_stage.add_child(_bg_place(kind))
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		preview.rotation.y = -0.35
		_stage.add_child(preview)
		_label(names[kind] + "  (OMER SELECT — FINAL LOCK NAHI)",
			Vector3(0, 2.45, 0), 54)
		_cam.fov = 46.0
		_cam.position = Vector3(0.4, 1.55, 4.6)
		_cam.look_at(Vector3(0, 1.15, -4))
		await _wait(1.1)
		await _shot("v41-lobby-bg-option-%s.png" % kind)

func _idle_shots() -> void:
	GS.profile["character"] = 1
	await _clear()
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	preview.rotation.y = -0.2
	_stage.add_child(preview)
	await _wait(1.1)
	_cam.fov = 42.0
	_cam.position = Vector3(0.3, 1.45, 3.1)
	_cam.look_at(Vector3(0, 1.05, 0))
	for beh in ["look", "wave", "sneeze", "shift"]:
		for c in _stage.get_children():
			if c is Label3D:
				c.queue_free()
		preview.set("_idle_beh", beh)
		preview.set("_idle_beh_t", 0.0)
		preview.set("_idle_beh_dur", 3.0)
		_label("IDLE ZINDA — " + beh.to_upper(), Vector3(0, 2.14, 0), 60)
		await _wait(1.35)
		await _shot("v41-idle-%s.png" % beh)
		await _wait(1.8)
	# toggles: sab off = simple character, sab on = full
	for mode in ["simple", "full"]:
		for c in _stage.get_children():
			if c is Label3D:
				c.queue_free()
		var on: bool = mode == "full"
		GS.settings["show_lobby_weapon"] = on
		GS.settings["show_lobby_helmet"] = on
		GS.settings["show_lobby_vest_bag"] = on
		_equip("helm2_olive")
		_equip("bag2_olive")
		preview.apply_equipment()
		preview.rotation.y = PI - 0.4 if on else -0.35
		_label("TOGGLES " + ("SAB ON — WEAPON+HELMET+BAG" if on
			else "SAB OFF — SIMPLE CHARACTER"), Vector3(0, 2.14, 0), 56)
		await _wait(0.7)
		await _shot("v41-toggles-%s.png" % mode)
	GS.settings["show_lobby_weapon"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true

func _map_shots() -> void:
	await _clear()
	var world := Node3D.new()
	_stage.add_child(world)
	MapBuilder.build(world)
	await _wait(0.9)
	_cam.fov = 55.0
	var views := [
		["overview", Vector3(0, 58, 46), Vector3(0, 0, 0)],
		["spawn", Vector3(-36.5, 2.6, 9), Vector3(-24, 1.2, 0)],
		["spawnroom", Vector3(-30.5, 3.4, 13.5), Vector3(-35.5, 1.0, 7.5)],
		["inside", Vector3(-4.5, 1.9, 5.2), Vector3(6, 1.1, -2)],
		["lcontainer", Vector3(24, 4.2, 15), Vector3(17.5, 1.4, 6)],
		["border", Vector3(30, 2.2, -13), Vector3(39, 2.4, -4)],
		["sky", Vector3(-20, 2.0, 12), Vector3(30, 14, -20)]]
	for v in views:
		_cam.position = v[1]
		_cam.look_at(v[2])
		await _wait(0.45)
		await _shot("v41-map-%s.png" % v[0])

func _hud_shots() -> void:
	await _clear()
	_stage.visible = false
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(3.2)
	await _shot("v41-hud-match.png")
	# respawn loadout window state (protection) — picker proof
	if m.local_player:
		m.local_player.invincible_until = Time.get_ticks_msec() / 1000.0 + 5.0
	await _wait(0.5)
	await _shot("v41-hud-loadout-window.png")
	m.queue_free()
	await _wait(0.3)
	_stage.visible = true
