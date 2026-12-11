extends Node
# v2.5 child B shots: lobby / inventory categories / emotes / TPP camera.
#   xvfb-run tools/godot --path project res://scenes/dev_v25b_shots.tscn \
#     --resolution 854x480 -- --tag=before|after
# Save backed up + restored byte-for-byte. 854x480 light-memory.

const LobbyScript := preload("res://scripts/lobby.gd")
const InventoryData := preload("res://scripts/inventory_data.gd")

var _outdir := ""
var _tag := "before"
var _fails := 0

func _check(name: String, ok: bool) -> void:
	print("[V25B] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	pass

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join("v25b-%s-%s.png" % [_tag, name])
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())
	if err != OK:
		_fails += 1

func _ready() -> void:
	_outdir = ProjectSettings.globalize_path("res://../screenshots")
	var mode := "shots"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		elif a.begins_with("--mode="):
			mode = a.trim_prefix("--mode=")
	if mode == "persist-write":
		GS.profile["coins"] = 60000
		for iid in ["shirt_crimson", "pants_teal", "cap_orange",
				"mask_black", "emote_dance"]:
			if not GS.inventory_owned().has(iid):
				GS.buy_item(iid)
			_check("equip " + iid, GS.equip_item(iid))
		GS.save()
		print("[V25B] persist-write fails=", _fails)
		get_tree().quit(_fails)
		return
	if mode == "persist-verify":
		_check("persist shirt", GS.inventory_equipped("shirt") == "shirt_crimson")
		_check("persist pants", GS.inventory_equipped("pants") == "pants_teal")
		_check("persist cap", GS.inventory_equipped("cap") == "cap_orange")
		_check("persist mask", GS.inventory_equipped("mask") == "mask_black")
		_check("persist emote", GS.inventory_equipped("emote") == "emote_dance")
		_check("catalog default helmet none", InventoryData.default_equipped("helmet") == "helm_none")
		_check("catalog default backpack none", InventoryData.default_equipped("backpack") == "bag_none")
		print("[V25B] persist-verify fails=", _fails)
		get_tree().quit(_fails)
		return
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	_seed()
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(2.2)
	await _shot("lobby")
	# emote mid-animation (wave default; dance if catalog has it)
	if lobby._preview:
		lobby._preview.play_emote("wave")
		await _wait(0.55)
		await _shot("emote-wave")
		lobby._preview.play_emote("dance")
		await _wait(0.85)
		await _shot("emote-dance")
		await _wait(2.2)
	lobby.show_screen("inventory")
	await _wait(2.0)
	await _shot("inventory")
	# colourful equipped set (only ids that exist in this build)
	var set_ids := ["shirt_crimson", "pants_teal", "boots_gold", "gloves_red",
		"mask_black", "cap_orange", "helm_gold", "bag_neon", "skin_gold"]
	GS.profile["coins"] = 60000
	var equipped_any := false
	for iid in set_ids:
		if not InventoryData.get_item(iid).is_empty():
			if not GS.inventory_owned().has(iid):
				GS.buy_item(iid)
			equipped_any = GS.equip_item(iid) or equipped_any
	if equipped_any:
		_check("colour set equipped", GS.inventory_equipped("shirt") == "shirt_crimson")
		lobby._inv_category = "shirt"
		lobby._inv_selected = "shirt_crimson"
		lobby._refresh_inventory()
		if lobby._inv_preview:
			lobby._inv_preview.apply_equipment()
		await _wait(1.6)
		await _shot("inventory-equipped")
		lobby.show_screen("lobby")
		await _wait(1.6)
		await _shot("lobby-equipped")
	lobby.queue_free()
	await _wait(0.4)
	# TPP gameplay framing
	GS.match_target_score = 40
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(load("res://scripts/match.gd"))
	add_child(m)
	m.start("bots")
	await _wait(1.4)
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.5)
	if m.local_player:
		m.local_player.global_position = Vector3(-20, 0.2, 0)
		m.local_player.yaw = -PI / 2.0  # face +x toward warehouse
		m.local_player.pitch = -0.04
	await _wait(1.2)
	await _shot("tpp")
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V25B] DONE tag=", _tag, " fails=", _fails)
	get_tree().quit(_fails)

func _seed() -> void:
	GS.profile["name"] = "Omer"
	GS.profile["level"] = 12
	GS.profile["xp"] = 640
	GS.profile["coins"] = 15500
	GS.profile["gems"] = 340
	GS.profile["character"] = 1
	GS.profile["inventory"] = {"equipped": {}, "owned": []}
	GS.friends = [{"name": "Haider", "note": ""}, {"name": "Zain", "note": ""},
		{"name": "Arfan", "note": ""}]
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.save()
