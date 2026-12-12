extends Node
# Child T QA: warehouse lobby final + CYBER-CARBON RIG bag Lv1/2/3.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v60_bag_lobby.tscn
const LobbyScript := preload("res://scripts/lobby.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")
var _fails := 0
var _cam: Camera3D
var _stage: Node3D

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V60] ", "PASS " if ok else "FAIL ", nm, " ", detail)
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
	print("[V60] shot ", fname, " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _clear() -> void:
	for c in _stage.get_children():
		_stage.remove_child(c)
		c.queue_free()
	await _wait(0.15)

func _equip(iid: String) -> void:
	if not GS.inventory_owned().has(iid):
		GS.inventory_owned().append(iid)
	check("equip " + iid, GS.equip_item(iid))

func _ready() -> void:
	seed(60)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[V60] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	GS.settings["hide_own_helmet"] = false
	GS.profile["character"] = 1
	GS.profile["coins"] = 50000
	# bot/remote look sanity: cyber family finishes only
	for nm in ["Falcon", "Raptor", "Jawan", "Sher", "Viper", "Cobra"]:
		var bl := CharacterLook.bot_look(nm)
		check("bot " + nm + " cyber bag",
			String(bl["backpack_finish"]).begins_with("cyber_"),
			String(bl["backpack_style"]) + "/" + String(bl["backpack_finish"]))
	_build_stage()
	var args := OS.get_cmdline_user_args()
	if "--lobby-only" in args:
		await _lobby_shots()
	elif "--rest" in args:
		await _bag_rest()
	else:
		await _bag_shots()
		await _lobby_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V60] DONE fails=", _fails)
	get_tree().quit(_fails)

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.13, 0.15, 0.19)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.94)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.7
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 2.2
	sun.shadow_enabled = true
	add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-25, 140, 0)
	rim.light_energy = 0.9
	rim.light_color = Color(1.0, 0.82, 0.6)
	add_child(rim)
	_cam = Camera3D.new()
	_cam.fov = 38.0
	add_child(_cam)
	_stage = Node3D.new()
	add_child(_stage)

func _preview_at(x: float, rot_y: float) -> Node3D:
	var p := Node3D.new()
	p.set_script(PreviewScript)
	p.position = Vector3(x, 0, 0)
	p.rotation.y = rot_y
	_stage.add_child(p)
	return p

func _bag_shots() -> void:
	_equip("helm2_olive")
	var levels := [["bag1_canvas", "lv1"], ["bag2_olive", "lv2"],
		["bag3_assault", "lv3"]]
	for combo in levels:
		_equip(combo[0])
		for view in ["back", "front", "side"]:
			await _clear()
			var rot: float = {"back": PI, "front": 0.0, "side": PI / 2.0}[view]
			var p := _preview_at(0, rot)
			await _wait(0.7)
			p.apply_equipment()
			await _wait(0.5)
			_cam.position = Vector3(0.25, 1.25, 2.35)
			_cam.look_at(Vector3(0, 0.95, 0))
			await _shot("v60-bag-%s-%s.png" % [combo[1], view])
	await _bag_rest()

func _bag_rest() -> void:
	# skins variants row (ice / teal / cyan Lv3 backs)
	await _clear()
	var variants := ["bag3_glacier", "bag3_dragon", "bag3_assault"]
	for i in range(3):
		_equip(variants[i])
		var p := _preview_at(-0.85 + i * 0.85, PI)
		await _wait(0.4)
		p.apply_equipment()
	await _wait(0.6)
	_cam.position = Vector3(0, 1.3, 3.1)
	_cam.look_at(Vector3(0, 0.95, 0))
	await _shot("v60-bag-skins-row.png")
	# helmet off + vest/bag toggle compatibility
	_equip("bag3_assault")
	GS.settings["show_lobby_helmet"] = false
	await _clear()
	var p2 := _preview_at(0, PI * 0.85)
	await _wait(0.7)
	p2.apply_equipment()
	await _wait(0.5)
	_cam.position = Vector3(0.25, 1.25, 2.35)
	_cam.look_at(Vector3(0, 0.95, 0))
	await _shot("v60-bag-helmet-off.png")
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = false
	await _clear()
	var p3 := _preview_at(0, PI)
	await _wait(0.7)
	p3.apply_equipment()
	await _wait(0.5)
	await _shot("v60-bag-vestbag-off.png")
	GS.settings["show_lobby_vest_bag"] = true
	# remote friend entry shows bag (local toggles must not hide it)
	GS.settings["show_lobby_vest_bag"] = false
	await _clear()
	var rp := _preview_at(0, PI)
	await _wait(0.7)
	rp.set_remote_entry({"name": "Dost", "weapon": "viper",
		"outfit": "teal", "gun_skin": "skin_factory",
		"look": {"helmet": "helm3_blackgold", "backpack": "bag3_dragon",
			"character": 1}})
	await _wait(0.6)
	await _shot("v60-bag-remote.png")
	GS.settings["show_lobby_vest_bag"] = true
	await _clear()

func _lobby_shots() -> void:
	_equip("helm2_olive")
	_equip("bag3_assault")
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(2.2)
	await _shot("v60-lobby-warehouse.png")
	# touch sim: drag rotate on preview overlay
	var before: float = lobby._preview.rotation.y
	for i in range(6):
		var ev := InputEventMouseMotion.new()
		ev.position = Vector2(960 + i * 40, 540)
		ev.relative = Vector2(40, 0)
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(ev)
		await _wait(0.08)
	check("touch drag rotates hero",
		absf(lobby._preview.rotation.y - before) > 0.5,
		str(before) + " -> " + str(lobby._preview.rotation.y))
	await _shot("v60-lobby-dragged.png")
	lobby._preview.rotation.y = -0.6
	# inventory backpack tab + equip Lv2 via card flow state
	lobby.show_screen("inventory")
	await _wait(1.2)
	lobby._inv_category = "backpack"
	lobby._inv_selected = "bag2_olive"
	lobby._refresh_inventory()
	await _wait(0.8)
	await _shot("v60-inventory-backpacks.png")
	_equip("bag2_olive")
	lobby._refresh_inventory()
	lobby._inv_preview.apply_equipment()
	await _wait(0.8)
	await _shot("v60-inventory-equipped-lv2.png")
	check("inventory equipped lv2",
		GS.inventory_equipped("backpack") == "bag2_olive")
	lobby.show_screen("lobby")
	await _wait(1.0)
	await _shot("v60-lobby-lv2.png")
	lobby.queue_free()
	await _wait(0.3)
