extends Node
# Dev harness (not part of the game): persistence assertions + UI screenshots.
# Run: xvfb-run tools/godot --path project res://scenes/dev_ui_shots.tscn --resolution 1280x720
# Seeds demo profile/friends/history for screenshots, then restores the
# original save file byte-for-byte before quitting.

const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")

var _outdir := "res://../screenshots"
var _fails := 0

func _check(name: String, ok: bool) -> void:
	print("[UITEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()

	_run_persistence_tests()
	_seed_demo()

	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)  # main_ref stub: only start_match() would be called
	await _shot("v02-ui-lobby.png")
	lobby.show_screen("settings")
	await _shot("v02-ui-settings.png")
	_press_button(lobby, "Controls")
	await _wait(0.4)
	await _shot("v02-ui-settings-controls.png")
	_press_button(lobby, "CUSTOMIZE HUD")
	await _wait(0.6)
	await _shot("v02-ui-hud-editor.png")
	_press_button(lobby, "SAVE & CLOSE")
	await _wait(0.3)
	lobby.show_screen("inventory")
	await _wait(2.8)
	await _shot("v02-ui-inventory.png")
	lobby.show_screen("armory")
	await _wait(0.6)
	await _shot("v02-ui-armory.png")
	lobby.show_screen("profile")
	await _shot("v02-ui-profile.png")
	lobby.show_screen("friends")
	await _shot("v02-ui-friends.png")
	lobby.show_screen("login")
	await _shot("v02-ui-login.png")
	lobby.show_screen("lobby")
	lobby._loading.visible = true
	lobby._loading_bar.value = 62
	lobby._loading_status.text = "Bots position le rahe hain…"
	lobby._loading_tip.text = lobby.TIPS[2]
	await _shot("v02-ui-loading.png")
	lobby._loading.visible = false

	if OS.get_cmdline_user_args().has("--no-match"):
		_restore_and_quit(had_save, original, save_path)
		return
	# in-match HUD + backpack + pause (real bots match)
	lobby.queue_free()
	await _wait(0.3)
	var match_node := Node3D.new()
	match_node.set_script(MatchScript)
	add_child(match_node)
	match_node.start("bots")
	await _wait(2.5)
	await _shot("v02-ui-hud.png")
	match_node.hud._toggle_bag(true)
	await _shot("v02-ui-backpack.png")
	match_node.hud._toggle_bag(false)
	match_node.hud._toggle_pause(true)
	await _shot("v02-ui-pause.png")
	match_node.hud._toggle_pause(false)

	_restore_and_quit(had_save, original, save_path)

func _restore_and_quit(had_save: bool, original: PackedByteArray, save_path: String) -> void:
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[UITEST] DONE fails=", _fails)
	get_tree().quit(_fails)

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	print("[UITEST] start_match stub called (loading flow reached match start)")

func _run_persistence_tests() -> void:
	# HUD layout slot save + reload from disk
	GS.set_active_layout_slot(2)
	var layout := GS.hud_layout(2)
	layout["fire"]["x"] = 0.80
	layout["fire"]["y"] = 0.60
	layout["fire"]["s"] = 1.40
	layout["fire"]["o"] = 0.50
	GS.save_hud_layout(2, layout)
	GS.settings["hud_layouts"] = {"1": {}, "2": {}, "3": {}}
	GS.load_save()
	var reloaded := GS.hud_layout(2)
	_check("layout slot2 persists", absf(float(reloaded["fire"]["x"]) - 0.80) < 0.001
		and absf(float(reloaded["fire"]["s"]) - 1.40) < 0.001
		and absf(float(reloaded["fire"]["o"]) - 0.50) < 0.001)
	_check("active slot persists", GS.active_layout_slot() == 2)
	_check("slot1 untouched default", absf(float(GS.hud_layout(1)["fire"]["x"]) - 0.885) < 0.001)
	# preset applies + left fire
	GS.apply_layout_preset("claw")
	_check("claw preset left_fire", bool(GS.settings["left_fire"]))
	_check("claw preset fire_left pos", absf(float(GS.hud_layout()["fire_left"]["y"]) - 0.16) < 0.001)
	GS.reset_hud_layout(2)
	_check("reset slot", absf(float(GS.hud_layout(2)["fire_left"]["y"]) - 0.30) < 0.001)
	GS.set_active_layout_slot(1)
	# fps_cap int coercion after JSON reload
	GS.settings["fps_cap"] = 90
	GS.save()
	GS.settings["fps_cap"] = 60
	GS.load_save()
	_check("fps_cap int after reload", GS.settings["fps_cap"] is int and int(GS.settings["fps_cap"]) == 90)
	GS.settings["fps_cap"] = 60
	# inventory buy/equip/unequip
	GS.profile["coins"] = 20000
	GS.profile["inventory"] = {"equipped": {}, "owned": []}
	_check("default owned granted", GS.inventory_owned().has("out_teal"))
	_check("buy crimson outfit", GS.buy_item("out_crimson") == "" and int(GS.profile["coins"]) == 15500)
	_check("equip crimson syncs outfit", GS.equip_item("out_crimson") and String(GS.profile["outfit"]) == "crimson")
	GS.unequip_category("outfit")
	_check("unequip falls back to default", GS.inventory_equipped("outfit") == "out_teal")
	GS.profile["coins"] = 100
	_check("buy too-expensive blocked", GS.buy_item("skin_gold") != "" and int(GS.profile["coins"]) == 100)
	# friends add/remove
	GS.friends = []
	_check("add friend", GS.add_friend("TestDost") and not GS.add_friend("testdost"))
	_check("remove friend", GS.remove_friend("TestDost") and GS.friends.is_empty())
	GS.save()

func _seed_demo() -> void:
	GS.profile["name"] = "Omer"
	GS.profile["matches"] = 14
	GS.profile["wins"] = 8
	GS.profile["kills"] = 132
	GS.profile["deaths"] = 96
	GS.profile["headshots"] = 41
	GS.profile["coins"] = 15500
	GS.profile["history"] = [
		{"result": "WIN", "score": "40-31", "kills": 14, "deaths": 9},
		{"result": "LOSS", "score": "35-40", "kills": 11, "deaths": 12},
		{"result": "WIN", "score": "40-22", "kills": 18, "deaths": 6},
	]
	GS.friends = [{"name": "Haider", "note": ""}, {"name": "Zain", "note": ""}, {"name": "Arfan", "note": ""}]
	GS.equip_item("out_crimson")
	GS.equip_item("helm_visor") if GS.inventory_owned().has("helm_visor") else GS.buy_item("helm_visor")
	GS.equip_item("helm_visor")
	GS.equip_item("bag_trek")
	GS.equip_item("skin_desert")
	GS.save()

func _press_button(root: Node, text_contains: String) -> void:
	for node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree() and b.text.contains(text_contains):
			b.pressed.emit()
			return
	print("[UITEST] button not found: ", text_contains)
	_fails += 1

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(fname: String) -> void:
	await _wait(0.7)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join(fname)
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())
	if err != OK:
		_fails += 1
