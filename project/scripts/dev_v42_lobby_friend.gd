extends Node
# v4.2 lobby-friend shots: dost saath khara exact look/weapon.
# Run: xvfb-run -a tools/godot --path project --resolution 1280x720 \
#   res://scenes/dev_v42_lobby_friend.tscn
const LobbyScript := preload("res://scripts/lobby.gd")
var _fails := 0

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V42] ", "PASS " if ok else "FAIL ", nm, " ", detail)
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
	print("[V42] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _friend_entry() -> Dictionary:
	return {"name": "DostAli", "weapon": "bear", "outfit": "crimson",
		"gun_skin": "skin_gold",
		"look": {"character": 3, "helmet": "helm_cap",
			"backpack": "bag_assault", "beard": "beard_goatee",
			"outfit": "out_open", "shirt": "shirt_crimson",
			"pants": "pants_black", "boots": "boots_red"},
		"loadout": {"primaries": ["bear", "viper"],
			"pistol": "pistol", "melee": "machete"},
		"attach": {"scope": "scope4", "muzzle": "suppressor",
			"mag": "extended", "grip": "vertical",
			"stock": "tactical", "laser": "laser"}}

func _ready() -> void:
	seed(42)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aa"] = "Off"
	GS.settings["show_lobby_weapon"] = true
	GS.profile["name"] = "Omer"
	GS.profile["character"] = 1
	GS.profile["outfit"] = "teal"
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(1.5)
	# room live + dost roster mein (host screen)
	Net.is_online = true
	Net.is_host = true
	Net.room_name = "Omer's Room"
	Net.lobby_roster = {"1": Net.local_lobby_entry(),
		"4242": Net.sanitize_lobby_entry(_friend_entry())}
	lobby._refresh_friend_previews()
	await _wait(1.2)
	var fp: Node3D = lobby._friend_previews[0]
	check("friend slot visible", fp.visible)
	check("friend exact entry kept",
		String(fp.remote_entry.get("weapon", "")) == "bear"
		and String(fp.remote_entry.get("gun_skin", "")) == "skin_gold"
		and int(fp.remote_entry.get("look", {}).get("character", 0)) == 3,
		str(fp.remote_entry.get("weapon", "")))
	check("friend label", lobby._friend_labels[0].visible
		and lobby._friend_labels[0].text.contains("DostAli"),
		lobby._friend_labels[0].text)
	check("room chip", lobby._room_chip.visible, lobby._room_chip.text)
	await _shot("v42-lobby-friend.png")
	# doosra dost left slot
	var e2 := _friend_entry()
	e2["name"] = "Bilal"
	e2["weapon"] = "falcon"
	e2["outfit"] = "sand"
	e2["loadout"] = {"primaries": ["falcon", "viper"], "pistol": "pistol", "melee": "pan"}
	e2["look"] = {"character": 2, "helmet": "helm_steel",
		"backpack": "bag_trek", "shirt": "shirt_teal"}
	Net.lobby_roster["5555"] = Net.sanitize_lobby_entry(e2)
	lobby._refresh_friend_previews()
	await _wait(1.2)
	check("second friend visible", lobby._friend_previews[1].visible)
	await _shot("v42-lobby-friends2.png")
	Net.is_online = false
	Net.is_host = false
	Net.lobby_roster.clear()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V42] DONE fails=", _fails)
	get_tree().quit(_fails)
