extends Node
# v2.6 child A shots + emote behaviour checks.
#   xvfb-run tools/godot --path project res://scenes/dev_v26_shots.tscn \
#     --resolution 854x480 -- --mode=emote|editor|topdown
# Save backed up + restored byte-for-byte. 854x480 light-memory.

var _outdir := ""
var _fails := 0
var _mode := "emote"
var _had_save := false
var _original := PackedByteArray()

func _check(name: String, ok: bool) -> void:
	print("[V26] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	if _mode == "checks":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join("v26-%s.png" % name)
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
	print("[V26] DONE mode=", _mode, " fails=", _fails)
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
	GS.profile["coins"] = 20000
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	if not GS.inventory_owned().has("emote_dance"):
		GS.buy_item("emote_dance")
	GS.equip_item("emote_dance")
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
	local.global_position = Vector3(-17, 0.2, -1.0)
	local.yaw = -PI / 2.0  # face +x toward warehouse, TPP behind
	local.pitch = -0.03
	local.velocity = Vector3.ZERO
	await _wait(1.0)
	if _mode == "dance":
		m.hud.play_local_emote("dance")
		await _wait(0.5)
		var st: Dictionary = m.hud._emotes[local.get_instance_id()]
		st["t"] = 0.9
		st["dur"] = 99.0
		await _shot("emote-dance")
	elif _mode == "editor":
		await _editor(m)
	elif _mode == "topdown":
		await _topdown(m)
	else:
		await _emote(m, local)
	_finish()

func _emote(m: Node3D, local: Player) -> void:
	m.hud.toggle_emote_wheel(true)
	await _wait(0.5)
	await _shot("emote-wheel")
	m.hud.toggle_emote_wheel(false)
	_check("dance starts", m.hud.play_local_emote("dance"))
	await _wait(0.85)
	_check("dance active mid", m.hud.emote_active(local))
	var skel: Skeleton3D = local.get("_skel")
	var ra := skel.find_bone("mixamorig_RightArm") if skel else -1
	print("[V26] DBG ra_bone=", ra, " pose=",
		skel.get_bone_pose_rotation(ra) if ra >= 0 else "-")
	m.hud._apply_emotes()
	print("[V26] DBG after apply pose=",
		skel.get_bone_pose_rotation(ra) if ra >= 0 else "-")
	var rh := skel.find_bone("mixamorig_RightHand")
	var hd := skel.find_bone("mixamorig_Head")
	print("[V26] DBG hand_y=", (skel.global_transform
		* skel.get_bone_global_pose(rh)).origin.y,
		" head_y=", (skel.global_transform
		* skel.get_bone_global_pose(hd)).origin.y,
		" skel_parent=", skel.get_parent().name,
		" model=", local.get("_model"))
	var gun: Node3D = local.get("_gun_mount")
	_check("gun hidden during emote", gun != null and not gun.visible)
	# hold mid-emote for the shot (software render is ~0.02 fps here;
	# otherwise the gesture ends before the drawn frame)
	var st: Dictionary = m.hud._emotes[local.get_instance_id()]
	st["t"] = 0.9
	st["dur"] = 99.0
	await _shot("emote-dance")
	st["dur"] = 0.95
	await _wait(2.3)
	_check("dance ends, gun back",
		not m.hud.emote_active(local) and gun.visible)
	m.hud.play_local_emote("wave")
	await _wait(0.4)
	local.health -= 12.0
	local.last_damage_time = Time.get_ticks_msec() / 1000.0
	await _wait(0.25)
	_check("damage cancels emote", not m.hud.emote_active(local))
	local.health = 100.0
	m.hud.play_local_emote("wave")
	await _wait(0.4)
	local.touch_fire = true
	await _wait(0.25)
	_check("fire cancels emote", not m.hud.emote_active(local))
	local.touch_fire = false
	m.hud.play_local_emote("spin")
	await _wait(0.3)
	local.velocity = Vector3(2.5, 0, 0)
	await _wait(0.25)
	_check("move cancels emote", not m.hud.emote_active(local))
	local.velocity = Vector3.ZERO
	var bot: Player = null
	for p in m.players:
		if p.mode == "bot" and p.team == 0:
			bot = p
			break
	bot.set_physics_process(true)
	bot.global_position = Vector3(-13.5, 0.2, 2.5)
	bot.yaw = PI / 2.0
	await _wait(0.4)
	_check("bot emote starts + frozen",
		m.hud._start_emote(bot, "wave", true) and bot.frozen)
	await _wait(0.7)
	var bst: Dictionary = m.hud._emotes[bot.get_instance_id()]
	bst["t"] = 0.8
	bst["dur"] = 99.0
	await _shot("emote-bot-wave")
	bst["dur"] = 0.85
	await _wait(1.8)
	_check("bot emote ends + unfrozen",
		not m.hud.emote_active(bot) and not bot.frozen)

func _editor(_m: Node3D) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var editor := Control.new()
	editor.set_script(load("res://scripts/hud_editor.gd"))
	layer.add_child(editor)
	editor.open()
	editor._layout["prone"]["o"] = 0.10
	editor._select("prone")
	await _wait(0.6)
	var proxy: Button = editor._proxies["prone"]
	_check("editor prone opacity exact 10%",
		absf(proxy.self_modulate.a - 0.10) < 0.01)
	await _shot("editor-prone-opacity")

func _topdown(m: Node3D) -> void:
	m.hud.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.global_position = Vector3(0, 76, 0)
	cam.look_at(Vector3.ZERO, Vector3(1, 0, 0))  # +x north up, +z right
	cam.fov = 55.0
	cam.current = true
	await _wait(1.0)
	await _shot("map-topdown")
