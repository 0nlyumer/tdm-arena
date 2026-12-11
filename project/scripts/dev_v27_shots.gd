extends Node
# v2.7 child A shots + checks: emote button in HUD editor, minimap
# exact-spot icons, 17.3-square warehouse.
#   xvfb-run tools/godot --path project res://scenes/dev_v27_shots.tscn \
#     --resolution 854x480 -- --mode=editor|minimap|warehouse|checks
# Save backed up + restored byte-for-byte. 854x480 light-memory.

const UiLayout := preload("res://scripts/ui_layout.gd")

var _outdir := ""
var _fails := 0
var _mode := "checks"
var _had_save := false
var _original := PackedByteArray()

func _check(name: String, ok: bool) -> void:
	print("[V27] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join("v27-%s.png" % name)
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())
	if err != OK:
		_fails += 1

func _finish() -> void:
	if _had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(_original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V27] DONE mode=", _mode, " fails=", _fails)
	get_tree().quit(_fails)

func _ready() -> void:
	_outdir = ProjectSettings.globalize_path("res://../screenshots")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
	_had_save = FileAccess.file_exists(GS.SAVE_PATH)
	_original = FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if _had_save else PackedByteArray()
	GS.profile["name"] = "Omer"
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.match_target_score = 40
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(load("res://scripts/match.gd"))
	add_child(m)
	m.start("bots")
	await _wait(1.6)
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.5)
	var local: Player = m.local_player
	for p in m.players:
		if p != local:
			p.set_physics_process(false)
			p.global_position = Vector3(33, 0.2, -4)
	local.global_position = Vector3(-13.5, 0.2, 0.0)
	local.yaw = -PI / 2.0  # face +x toward warehouse, TPP behind
	local.pitch = -0.03
	local.velocity = Vector3.ZERO
	await _wait(1.0)
	match _mode:
		"allshots":
			await _editor(m)
			for c in get_children():
				if c is CanvasLayer and c.layer == 40:
					c.visible = false
			await _minimap(m)
			var slot2 := str(GS.active_layout_slot())
			GS.settings["hud_layouts"][slot2] = {}
			m.hud._apply_layout()
			await _warehouse(m)
		"editor":
			await _editor(m)
		"minimap":
			await _minimap(m)
		"warehouse":
			await _warehouse(m)
		_:
			await _checks(m, local)
	_finish()

func _checks(m: Node3D, local: Player) -> void:
	# ui_layout entry + merge default (old saves without "emote")
	_check("layout has emote element", UiLayout.ELEMENTS.has("emote")
		and UiLayout.ORDER.has("emote"))
	var merged := UiLayout.merge({})
	_check("merge default emote centre",
		absf(float(merged["emote"]["x"]) - 0.862) < 0.001
		and absf(float(merged["emote"]["y"]) - 0.215) < 0.001)
	# in-match button registered + layout drives pos/size/opacity
	_check("hud emote btn registered", m.hud._elements.has("emote"))
	var slot := str(GS.active_layout_slot())
	GS.settings["hud_layouts"][slot] = {
		"emote": {"x": 0.70, "y": 0.30, "s": 1.5, "o": 0.55}}
	m.hud._apply_layout()
	var btn: Control = m.hud._elements["emote"]
	_check("emote btn moved/sized/faded by layout",
		absf(btn.anchor_left - 0.70) < 0.001
		and absf(btn.size.x - 84.0) < 1.0
		and absf(btn.modulate.a - 0.55) < 0.01)
	GS.settings["hud_layouts"][slot] = {}
	m.hud._apply_layout()
	# remote-applied emote (LAN path): starts, not frozen, cancels
	var bot: Player = null
	for p in m.players:
		if p.mode == "bot" and p.team == 0:
			bot = p
			break
	bot.global_position = Vector3(-13.5, 0.2, 2.5)
	bot.yaw = PI / 2.0
	await _wait(0.3)
	m.hud.apply_remote_emote(bot, "wave", true)
	_check("remote emote starts, bot not frozen",
		m.hud.emote_active(bot) and not bot.frozen)
	m.hud.apply_remote_emote(bot, "wave", false)
	_check("remote emote cancels", not m.hud.emote_active(bot))
	# local emote still works offline (no relay crash)
	_check("local emote offline", m.hud.play_local_emote("wave"))
	m.hud._stop_emote(local.get_instance_id())
	_check("local emote stop offline", not m.hud.emote_active(local))

func _editor(m: Node3D) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var editor := Control.new()
	editor.set_script(load("res://scripts/hud_editor.gd"))
	layer.add_child(editor)
	editor.open()
	_check("editor has emote proxy", editor._proxies.has("emote"))
	editor._layout["emote"] = {"x": 0.70, "y": 0.30, "s": 1.5, "o": 0.55}
	editor._select("emote")
	editor._refresh_proxy("emote")
	await _wait(0.6)
	var proxy: Button = editor._proxies["emote"]
	_check("editor emote proxy pos/size/opacity",
		absf(proxy.anchor_left - 0.70) < 0.001
		and absf(proxy.size.x - 84.0) < 1.5
		and absf(proxy.self_modulate.a - 0.55) < 0.01)
	await _shot("editor-emote")

func _minimap(m: Node3D) -> void:
	# enlarge minimap for the proof shot only (layout s=2.0)
	var slot := str(GS.active_layout_slot())
	GS.settings["hud_layouts"][slot] = {
		"minimap": {"x": 0.80, "y": 0.24, "s": 2.0, "o": 1.0}}
	m.hud._apply_layout()
	await _wait(0.8)
	await _shot("minimap")

func _warehouse(m: Node3D) -> void:
	await _wait(0.5)
	await _shot("warehouse")
	m.hud.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.global_position = Vector3(0, 76, 0)
	cam.look_at(Vector3.ZERO, Vector3(1, 0, 0))  # +x north up, +z right
	cam.fov = 55.0
	cam.current = true
	await _wait(1.0)
	await _shot("warehouse-topdown")
