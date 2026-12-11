extends Node
# v4.0 guns/lobby/gear harness (Omer feedback): detail guns bari shots,
# helmet/bag Lv1-3 pehne hue, saaf lobby, armory tick-toggle, map taaza,
# vest 30/40/55 + reload fixed/quickdraw + helmet hide-own checks.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1200 \
#   res://scenes/dev_v40_gear.tscn
const LobbyScript := preload("res://scripts/lobby.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")
const InventoryData := preload("res://scripts/inventory_data.gd")
var _fails := 0
var _cam: Camera3D
var _stage: Node3D

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V40GEAR] ", "PASS " if ok else "FAIL ", nm, " ", detail)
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
	print("[V40GEAR] shot ", fname, " err=", img.save_png(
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
	seed(40)
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("[V40GEAR] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aa"] = "Off"
	GS.settings["shadows"] = true
	_checks()
	_build_stage()
	var args := OS.get_cmdline_user_args()
	if "--map-only" in args:
		await _map_shots()
	elif "--rest" in args:
		await _gear_shots()
		await _lobby_shots()
		await _map_shots()
	elif "--gear-only" in args:
		await _gear_shots()
	elif "--guns-only" in args:
		await _gun_shots()
	else:
		await _gun_shots()
		await _gear_shots()
		await _lobby_shots()
		await _map_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V40GEAR] DONE fails=", _fails)
	get_tree().quit(_fails)

func _checks() -> void:
	# vest Lv1/2/3 = 30/40/55% (PUBG), helmet same table, limbs bare
	for lv in [1, 2, 3]:
		var want: float = [0.0, 0.30, 0.40, 0.55][lv]
		check("vest lv%d reduction" % lv,
			absf(Weapons.armour_reduction("torso", 2, lv) - want) < 0.001,
			str(Weapons.armour_reduction("torso", 2, lv)))
		check("helmet lv%d reduction" % lv,
			absf(Weapons.armour_reduction("head", lv, 2) - want) < 0.001)
	check("limbs bare", Weapons.armour_reduction("arm", 3, 3) == 0.0)
	var d1 := Weapons.damage_for("viper", "torso", 10.0, 2, 1)
	var d2 := Weapons.damage_for("viper", "torso", 10.0, 2, 2)
	var d3 := Weapons.damage_for("viper", "torso", 10.0, 2, 3)
	check("vest damage ladder", d1 > d2 and d2 > d3,
		"lv1=%.1f lv2=%.1f lv3=%.1f" % [d1, d2, d3])
	# reload standard fixed; quickdraw farq attachment se
	var std := Weapons.reload_time("viper", {"mag": "standard"})
	var qd := Weapons.reload_time("viper", {"mag": "quickdraw"})
	var ext := Weapons.reload_time("viper", {"mag": "extended"})
	check("reload std fixed", absf(std - float(Weapons.get_data("viper")["reload"])) < 0.01, str(std))
	check("quickdraw faster", qd < std * 0.7, "std=%.2f qd=%.2f" % [std, qd])
	check("extended slower", ext > std, "ext=%.2f" % ext)
	# attachment toggle semantics (armory click tick / dobara utar)
	GS.set_attachment("viper", "mag", "quickdraw")
	check("attach equip", GS.get_attachment("viper", "mag") == "quickdraw")
	GS.set_attachment("viper", "mag", InventoryData.default_attachment("mag"))
	check("attach unequip to standard", GS.get_attachment("viper", "mag") == "standard")
	# helmet hide own only: bot look hamesha helmet, own setting alag
	GS.settings["hide_own_helmet"] = true
	var bot := CharacterLook.bot_look("Falcon")
	check("enemy helmet always", String(bot.get("helmet_style", "")) != "none",
		String(bot.get("helmet_style", "")))
	check("hide_own setting on", bool(GS.settings.get("hide_own_helmet", false)))
	GS.settings["hide_own_helmet"] = false

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.15, 0.17, 0.21)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.94)
	env.ambient_light_energy = 0.95
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 2.3
	sun.shadow_enabled = true
	add_child(sun)
	_cam = Camera3D.new()
	add_child(_cam)
	_stage = Node3D.new()
	add_child(_stage)

func _gun_shots() -> void:
	for wid in ["viper", "bear", "falcon", "wasp"]:
		var data := Weapons.get_data(wid)
		for mode in ["side", "close"]:
			await _clear()
			var inst: Node3D = load(String(data["model"])).instantiate()
			var sel := {"scope": "none", "grip": "none", "mag": "standard",
				"muzzle": "none", "stock": "none", "laser": "none"}
			Player._apply_attachment_meshes(inst, data, wid, sel)
			var ab := Player._model_aabb(inst)
			inst.position = Vector3(-ab.get_center().x, -ab.get_center().y, 0)
			_stage.add_child(inst)
			_label(String(data["name"]).to_upper() + " — " + mode.to_upper(),
				Vector3(0, ab.size.y * 0.5 + 0.14, 0), 64)
			_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			if mode == "side":
				_cam.size = 0.74
				_cam.position = Vector3(0, 0.02, 3)
				_cam.look_at(Vector3(0, 0.02, 0))
			else:  # receiver close-up: screws/pins/selector/charging
				_cam.size = 0.34
				_cam.position = Vector3(-0.08, 0.0, 3)
				_cam.look_at(Vector3(-0.08, 0.0, 0))
			await _wait(0.35)
			await _shot("v40-gun-%s-%s.png" % [wid, mode])

func _gear_shots() -> void:
	GS.profile["character"] = 1
	var combos := [
		["helm1_steel", "bag1_canvas", "lv1"],
		["helm2_olive", "bag2_olive", "lv2"],
		["helm3_blackgold", "bag3_assault", "lv3"]]
	for combo in combos:
		for view in ["front", "back", "head"]:
			await _clear()
			for iid in [combo[0], combo[1]]:
				if not GS.inventory_owned().has(iid):
					GS.inventory_owned().append(iid)
				GS.equip_item(iid)
			GS.settings["hide_own_helmet"] = false
			var preview := Node3D.new()
			preview.set_script(PreviewScript)
			preview.rotation.y = PI if view == "back" else -0.35
			_stage.add_child(preview)
			await _wait(1.1)  # stance settle
			_label(String(combo[2]).to_upper() + " HELMET + BAG — " + view.to_upper(),
				Vector3(0, 2.12, 0), 64)
			_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			_cam.fov = 42.0
			if view == "head":
				_cam.position = Vector3(0.42, 1.72, 1.05)
				_cam.look_at(Vector3(0, 1.55, 0))
			else:
				_cam.position = Vector3(0.25, 1.30, 3.3)
				_cam.look_at(Vector3(0, 0.98, 0))
			await _wait(0.3)
			await _shot("v40-gear-%s-%s.png" % [combo[2], view])
	# helmet hide own (lobby preview) vs show
	for hide in [false, true]:
		await _clear()
		GS.settings["hide_own_helmet"] = hide
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		preview.rotation.y = -0.35
		_stage.add_child(preview)
		await _wait(1.1)
		_label("OWN HELMET " + ("HIDDEN" if hide else "SHOWN"), Vector3(0, 2.12, 0), 64)
		_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		_cam.fov = 42.0
		_cam.position = Vector3(0.42, 1.72, 1.05)
		_cam.look_at(Vector3(0, 1.55, 0))
		await _wait(0.3)
		await _shot("v40-helmet-own-%s.png" % ("hidden" if hide else "shown"))
	GS.settings["hide_own_helmet"] = false

func _lobby_shots() -> void:
	await _clear()
	_stage.visible = false
	GS.set_attachment("viper", "mag", "quickdraw")
	GS.set_attachment("viper", "scope", "red_dot")
	GS.set_attachment("viper", "grip", "vertical")
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(1.6)
	lobby.show_screen("lobby")
	await _wait(1.2)
	await _shot("v40-lobby.png")
	lobby.show_screen("armory")
	await _wait(0.8)
	lobby._select_armory("viper")
	await _wait(0.8)
	await _shot("v40-armory-attachments.png")
	lobby.queue_free()
	await _wait(0.3)
	_stage.visible = true

func _map_shots() -> void:
	await _clear()
	var world := Node3D.new()
	_stage.add_child(world)
	MapBuilder.build(world)
	await _wait(0.8)
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.fov = 55.0
	var views := [
		["overview", Vector3(0, 62, 48), Vector3(0, 0, 0)],
		["spawn", Vector3(-34, 3.2, 10), Vector3(-10, 1.2, 0)],
		["inside", Vector3(-6, 2.0, 6), Vector3(8, 1.2, -2)],
		["yard", Vector3(16, 4.5, 16), Vector3(0, 1.0, 0)]]
	for v in views:
		_cam.position = v[1]
		_cam.look_at(v[2])
		await _wait(0.45)
		await _shot("v40-map-%s.png" % v[0])
