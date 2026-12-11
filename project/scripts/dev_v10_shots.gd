extends Node
# Dev harness (not part of the game): v1.0.0 morning final screenshot set (Ultra HD only).
# 8 best views -> screenshots/v10-<view>.png Seeds a demo profile, then
# restores the original save file byte-for-byte before quitting.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v10_shots.tscn --resolution 1280x720

const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")

var _outdir := "res://../screenshots"
var _fails := 0

func _check(name: String, ok: bool) -> void:
	print("[V10TEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	_seed_demo()
	var sections := "map,lobby,match"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sections="):
			sections = a.trim_prefix("--sections=")
	if "map" in sections:
		await _map_views()
	if "lobby" in sections:
		await _lobby_views("Ultra HD", "ultra", true)
	if "match" in sections:
		await _match_views()
	# restore original save byte-for-byte
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V10TEST] DONE fails=", _fails)
	get_tree().quit(_fails)

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	print("[V10TEST] start_match stub")

func _seed_demo() -> void:
	GS.profile["name"] = "Omer"
	GS.profile["matches"] = 14
	GS.profile["wins"] = 8
	GS.profile["kills"] = 132
	GS.profile["deaths"] = 96
	GS.profile["headshots"] = 41
	GS.profile["coins"] = 15500
	GS.friends = [{"name": "Haider", "note": ""}, {"name": "Zain", "note": ""},
		{"name": "Arfan", "note": ""}]
	GS.settings["tutorial_seen"] = false
	GS.equip_item("out_crimson")
	if not GS.inventory_owned().has("helm_visor"):
		GS.buy_item("helm_visor")
	GS.equip_item("helm_visor")
	GS.equip_item("bag_trek")
	GS.save()

func _set_tier(tier: String) -> void:
	GS.settings["graphics_tier"] = tier
	GS.apply_graphics()
	EnvironmentSetup.apply_current(self)

# ------------------------------------------------------------- map views --
func _map_views() -> void:
	var world := Node3D.new()
	add_child(world)
	MapBuilder.build(world)
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	preview.position = Vector3(-14, 0, 16)
	preview.rotation.y = 0.5
	world.add_child(preview)
	var cam := Camera3D.new()
	cam.far = 600.0
	world.add_child(cam)
	cam.current = true
	var views := [
		["character", Vector3(-11.4, 1.45, 20.2), Vector3(-14, 1.0, 16), 42.0],
		["map-topdown", Vector3(0, 64, 0.01), Vector3(0, 0, 0), 40.0],
		["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
		["warehouse", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6), 58.0],
	]
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	for tier in [["Ultra HD", "ultra"]]:
		_set_tier(tier[0])
		await _wait(0.6)
		for v in views:
			if only != "" and not (v[0] in only.split(",")):
				continue
			cam.fov = v[3]
			cam.position = v[1]
			cam.look_at(v[2], Vector3.UP)
			await _shot("v10-%s.png" % v[0])
	world.queue_free()
	await _wait(0.4)

# ----------------------------------------------------------- lobby views --
func _lobby_views(tier: String, suffix: String, first: bool) -> void:
	_set_tier(tier)
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(1.6)
	if first and lobby._tutorial.visible:
		lobby._close_tutorial()
		await _wait(0.4)
	lobby._preview.rotation.y = -0.6
	lobby._last_drag_msec = Time.get_ticks_msec()  # freeze auto-rotate
	await _shot("v10-lobby.png")
	lobby.show_screen("inventory")
	await _wait(1.6)
	lobby._inv_preview.rotation.y = -0.6
	lobby._last_drag_msec = Time.get_ticks_msec()
	await _shot("v10-inventory.png")
	lobby.queue_free()
	await _wait(0.4)

# ----------------------------------------------------------- match views --
func _match_views() -> void:
	_set_tier("Ultra HD")
	var match_node := Node3D.new()
	match_node.set_script(MatchScript)
	add_child(match_node)
	match_node.start("bots")
	await _wait(4.5)  # countdown + bots moving
	# best HUD view: step the local player out into the lane, facing the
	# warehouse, instead of shooting from inside the spawn hut
	var lp = match_node.local_player
	if lp:
		lp.global_position = Vector3(-19.0, 0.1, 6.5)
		lp.velocity = Vector3.ZERO
		lp.yaw = -1.03
		lp.pitch = -0.03
		lp.health = 100.0
	await _wait(0.4)
	await _shot("v10-hud.png")
	# stage a finished match for the results screen (both tiers)
	match_node.score = [40, 31]
	var i := 0
	for p in match_node.players:
		p.kills = 14 - i
		p.deaths = 5 + i
		p.assists = 3
		p.damage_dealt = 1600.0 - i * 140.0
		p.shots_fired = 120
		p.shots_hit = 54 - i * 4
		p.headshots = 4
		i += 1
	match_node._end_match(0)
	await _wait(0.8)
	await _shot("v10-results.png")
	match_node.queue_free()
	await _wait(0.3)

func _press_button(root: Node, text_contains: String) -> void:
	for node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree() and b.text.contains(text_contains):
			b.pressed.emit()
			return
	print("[V10TEST] button not found: ", text_contains)
	_fails += 1

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(fname: String) -> void:
	await _wait(0.7)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join(fname)
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size(),
		" draw_calls=", RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	if err != OK:
		_fails += 1
