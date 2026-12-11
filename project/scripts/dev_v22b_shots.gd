extends Node
# Dev harness v2.2 child B (lobby/profile/armory depth): before/after shots
# + equip persistence across process restart. Not part of the game.
#   xvfb-run tools/godot --path project res://scenes/dev_v22b_shots.tscn \
#     --resolution 854x480 -- --tag=before
#   --mode=equip-write / --mode=equip-verify : no save restore (shell
#   backs up + restores the real save around the pair).
# Shots mode seeds a demo profile, then restores the save byte-for-byte.

const LobbyScript := preload("res://scripts/lobby.gd")

var _outdir := ""
var _tag := "before"
var _fails := 0

func _check(name: String, ok: bool) -> void:
	print("[V22B] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	_outdir = ProjectSettings.globalize_path("res://../screenshots")
	var mode := "shots"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		elif a.begins_with("--mode="):
			mode = a.trim_prefix("--mode=")
	match mode:
		"equip-write":
			_equip_write()
		"equip-verify":
			_equip_verify()
		_:
			_shots()

# ------------------------------------------------------------ equip test ----
# Write: own + equip a non-default set, persist, quit. Verify (fresh
# process): autoload already loaded the save; equipped ids + outfit sync
# must match exactly.
func _equip_write() -> void:
	GS.profile["coins"] = 30000
	for iid in ["out_crimson", "helm_visor", "skin_royal"]:
		if not GS.inventory_owned().has(iid):
			GS.buy_item(iid)
	_check("equip outfit", GS.equip_item("out_crimson"))
	_check("equip helmet", GS.equip_item("helm_visor"))
	_check("equip backpack", GS.equip_item("bag_trek"))
	_check("equip gun_skin", GS.equip_item("skin_royal"))
	GS.profile["level"] = 12
	GS.profile["xp"] = 1550
	_check("add_xp level-up", GS.add_xp(100) == 1 and int(GS.profile["level"]) == 13
		and int(GS.profile["xp"]) == 50)
	GS.profile["level"] = 12
	GS.profile["xp"] = 640
	GS.save()
	print("[V22B] wrote equipped=", GS.profile["inventory"]["equipped"],
		" outfit=", GS.profile["outfit"], " xp=", GS.profile.get("xp"))
	get_tree().quit(_fails)

func _equip_verify() -> void:
	_check("persist outfit", GS.inventory_equipped("outfit") == "out_crimson")
	_check("persist helmet", GS.inventory_equipped("helmet") == "helm_visor")
	_check("persist backpack", GS.inventory_equipped("backpack") == "bag_trek")
	_check("persist gun_skin", GS.inventory_equipped("gun_skin") == "skin_royal")
	_check("persist outfit sync", String(GS.profile["outfit"]) == "crimson")
	_check("persist xp", int(GS.profile.get("xp", 0)) == 640)
	print("[V22B] verify equipped=", GS.profile["inventory"]["equipped"])
	get_tree().quit(_fails)

# ----------------------------------------------------------------- shots ----
func _shots() -> void:
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	_seed_demo()
	GS.settings["tutorial_seen"] = true
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(2.0)
	await _shot("lobby")
	lobby.show_screen("profile")
	await _wait(0.8)
	await _shot("profile")
	lobby.show_screen("armory")
	await _wait(1.2)
	await _shot("armory")
	lobby._select_armory("longshot")
	await _wait(1.0)
	await _shot("armory-sniper")
	lobby.show_screen("inventory")
	await _wait(2.5)
	await _shot("inventory")
	lobby.show_screen("friends")
	await _wait(0.8)
	await _shot("friends")
	GS.friends = []
	lobby._refresh_friends()
	lobby._refresh_lobby_header()
	await _wait(0.6)
	await _shot("friends-empty")
	lobby.show_screen("lobby")
	await _wait(1.2)
	await _shot("lobby-nofriends")
	# equip flow: pick owned sand outfit, press EQUIP, catch the feedback
	lobby.show_screen("inventory")
	await _wait(1.5)
	lobby._inv_category = "outfit"
	lobby._inv_selected = "out_sand"
	lobby._refresh_inventory()
	await _wait(0.5)
	_press_button(lobby, "EQUIP")
	await _wait(0.45)
	await _shot("equip-toast")
	_check("equip sand applied", GS.inventory_equipped("outfit") == "out_sand"
		and String(GS.profile["outfit"]) == "sand")
	lobby.show_screen("lobby")
	await _wait(1.5)
	await _shot("lobby-equipped")
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V22B] DONE tag=", _tag, " fails=", _fails)
	get_tree().quit(_fails)

func _seed_demo() -> void:
	GS.profile["name"] = "Omer"
	GS.profile["level"] = 12
	GS.profile["xp"] = 640
	GS.profile["matches"] = 14
	GS.profile["wins"] = 8
	GS.profile["kills"] = 132
	GS.profile["deaths"] = 96
	GS.profile["headshots"] = 41
	GS.profile["assists"] = 58
	GS.profile["damage_total"] = 18400
	GS.profile["shots_fired"] = 2100
	GS.profile["shots_hit"] = 735
	GS.profile["coins"] = 15500
	GS.profile["gems"] = 340
	GS.profile["history"] = [
		{"result": "WIN", "score": "40-31", "kills": 14, "deaths": 9, "assists": 5, "damage": 1520, "accuracy": 38, "date": "10 Dec"},
		{"result": "WIN", "score": "40-22", "kills": 18, "deaths": 6, "assists": 3, "damage": 1980, "accuracy": 44, "date": "10 Dec"},
		{"result": "LOSS", "score": "35-40", "kills": 11, "deaths": 12, "assists": 6, "damage": 1210, "accuracy": 31, "date": "9 Dec"},
		{"result": "WIN", "score": "40-28", "kills": 12, "deaths": 8, "assists": 4, "damage": 1340, "accuracy": 35, "date": "9 Dec"},
		{"result": "LOSS", "score": "38-40", "kills": 15, "deaths": 11, "assists": 2, "damage": 1610, "accuracy": 36, "date": "8 Dec"},
		{"result": "WIN", "score": "40-19", "kills": 16, "deaths": 5, "assists": 7, "damage": 1750, "accuracy": 47, "date": "8 Dec"},
	]
	GS.friends = [{"name": "Haider", "note": ""}, {"name": "Zain", "note": ""}, {"name": "Arfan", "note": ""}]
	GS.profile["inventory"] = {"equipped": {}, "owned": []}
	GS.profile["coins"] = 30000
	for iid in ["out_crimson", "helm_visor"]:
		GS.buy_item(iid)
	GS.profile["coins"] = 15500
	GS.equip_item("out_crimson")
	GS.equip_item("helm_visor")
	GS.equip_item("bag_trek")
	GS.equip_item("skin_desert")
	GS.save()

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	print("[V22B] start_match stub")

func _press_button(root: Node, text_contains: String) -> void:
	for node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree() and b.text == text_contains:
			b.pressed.emit()
			return
	print("[V22B] button not found: ", text_contains)
	_fails += 1

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join("v22b-%s-%s.png" % [_tag, name])
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())
	if err != OK:
		_fails += 1
