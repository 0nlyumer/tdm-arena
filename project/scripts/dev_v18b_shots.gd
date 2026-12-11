extends Node
# v1.8 child-B screenshots: settings rows (hitmarker / gyro invert),
# magenta crosshair + scoreboard in-match. 854x480, save restored.
# Run: xvfb-run tools/godot --path project res://scenes/dev_v18b_shots.tscn --resolution 854x480

const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")

var _outdir := "res://../screenshots"

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	pass

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(fname: String) -> void:
	await _wait(0.7)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join(fname)
	print("[SHOT] ", path, " err=", img.save_png(path), " size=", img.get_size())

func _press(root: Node, text_contains: String) -> void:
	for node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree() and b.text.contains(text_contains):
			b.pressed.emit()
			return
	print("[SHOT] button not found: ", text_contains)

func _ready() -> void:
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["crosshair_color"] = "magenta"
	GS.settings["hitmarker"] = true
	GS.settings["tutorial_seen"] = true
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(0.5)
	lobby.show_screen("settings")
	await _shot("v18b-settings-basic.png")
	_press(lobby, "Sensitivity")
	await _wait(0.4)
	await _shot("v18b-settings-sensitivity.png")
	lobby.queue_free()
	await _wait(0.3)
	GS.match_target_score = 40
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(1.2)
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.4)
	# staged K/D/A so the scoreboard shot shows real rows
	for i in range(m.players.size()):
		m.players[i].kills = (i * 2) % 7
		m.players[i].deaths = i % 4
		m.players[i].assists = i % 3
	await _shot("v18b-hud-crosshair.png")
	m.hud.set_scoreboard_open(true)
	await _wait(0.3)
	await _shot("v18b-scoreboard.png")
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	get_tree().quit(0)
