extends Node
# Dev harness (not part of the game): v1.5.0 vault round checks + shot.
# Hand-plant IK / auto-vault / sideways vault / HUD throw toggle + arc
# colour, then screenshots/v15-vault.png (mid-vault, palms on ledge,
# UNDER pill + cyan arc). Restores the original save byte-for-byte.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v15_shots.tscn --resolution 1280x720

const MatchScript := preload("res://scripts/match.gd")

var _outdir := "res://../screenshots"
var _fails := 0

func _check(name: String, ok: bool) -> void:
	print("[V15TEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["throw_mode"] = "auto"
	GS.settings["auto_vault"] = true
	GS.settings["graphics_tier"] = "Balanced"
	GS.apply_graphics()
	await _run()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V15TEST] DONE fails=", _fails)
	get_tree().quit(_fails)

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	pass

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _run() -> void:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(3.8)  # countdown over
	var lp = m.local_player
	for p in m.players:
		if p != lp:
			p.frozen = true
	lp.invincible_until = Time.get_ticks_msec() / 1000.0 + 60.0
	lp.health = 100.0
	# dev-only concrete barrier in the open south yard
	MapBuilder.add_tex_box(m, Vector3(0, 0.55, 11.0), Vector3(3.6, 1.1, 0.5),
		"concrete", Color(0.72, 0.70, 0.66))
	await _wait(0.2)

	# --- HUD throw toggle: AUTO -> UNDER -> OVER -> AUTO + arc colour
	var hud = m.hud
	var toggle: Button = hud.get_meta("throw_toggle")
	_check("toggle exists AUTO", toggle != null and toggle.text == "AUTO")
	lp.pitch = 0.0
	toggle.pressed.emit()
	_check("UNDER forces underhand", lp.throw_mode() == "under"
		and lp.throw_underhand() and toggle.text == "UNDER")
	m.update_grenade_arc(lp._grenade_arc_points(), lp.throw_underhand())
	var dot_mat = (m._arc_dots[0].mesh as SphereMesh).material as StandardMaterial3D
	_check("arc cyan underhand", dot_mat.albedo_color.b > 0.9
		and dot_mat.albedo_color.r < 0.5)
	toggle.pressed.emit()
	lp.pitch = -0.6
	_check("OVER forces overhand", lp.throw_mode() == "over"
		and not lp.throw_underhand() and toggle.text == "OVER")
	m.update_grenade_arc(lp._grenade_arc_points(), lp.throw_underhand())
	_check("arc amber overhand", dot_mat.albedo_color.r > 0.9
		and dot_mat.albedo_color.b < 0.5)
	toggle.pressed.emit()
	_check("AUTO aim rule back", lp.throw_mode() == "auto"
		and lp.throw_underhand())  # pitch -0.6 = aim down
	lp.pitch = 0.0
	m.clear_grenade_arc()

	# --- auto-vault: sprint into the barrier, no jump press
	lp.global_position = Vector3(0, 0.1, 13.4)
	lp.velocity = Vector3.ZERO
	lp.yaw = 0.0
	lp.rotation.y = 0.0
	await _wait(0.15)
	lp.touch_move = Vector2(0, -1)
	lp.touch_sprint = true
	var t := 0.0
	while lp.auto_vault_count == 0 and t < 2.5:
		await _wait(0.1)
		t += 0.1
	lp.touch_move = Vector2.ZERO
	lp.touch_sprint = false
	_check("auto-vault triggered", lp.auto_vault_count >= 1)
	t = 0.0
	while lp.is_vaulting() and t < 2.0:
		await _wait(0.1)
		t += 0.1
	_check("auto-vault landed beyond", lp.global_position.z < 10.6)

	# --- sideways vault: facing +x, travel -z over the barrier
	lp.global_position = Vector3(0, 0.1, 12.0)
	lp.velocity = Vector3.ZERO
	lp.yaw = -PI / 2.0
	lp.rotation.y = lp.yaw
	await _wait(0.2)
	var ok_side: bool = lp.try_vault(Vector3(0, 0, -1))
	_check("sideways vault starts", ok_side and lp._vault_sideways)
	_check("sideways keeps facing", absf(lp.yaw + PI / 2.0) < 0.01)
	t = 0.0
	while lp.is_vaulting() and t < 2.0:
		await _wait(0.1)
		t += 0.1
	_check("sideways landed beyond", lp.global_position.z < 10.6
		and lp.sideways_vault_count >= 1)

	# --- screenshot: forward vault frozen mid-mantle, palms planted
	GS.settings["throw_mode"] = "under"
	hud._refresh_throw_toggle(lp)
	lp.global_position = Vector3(0, 0.1, 12.0)
	lp.velocity = Vector3.ZERO
	lp.yaw = 0.0
	lp.rotation.y = 0.0
	await _wait(0.2)
	_check("forward vault starts", lp.try_vault(Vector3(0, 0, -1)))
	t = 0.0
	while lp._vault_t < 0.42 and t < 1.0:
		await _wait(0.03)
		t += 0.03
	lp.frozen = true
	m.update_grenade_arc(lp._grenade_arc_points(), lp.throw_underhand())
	var cam := Camera3D.new()
	cam.far = 300.0
	m.add_child(cam)
	cam.global_position = Vector3(2.7, 1.9, 13.4)
	cam.look_at(Vector3(0, 1.0, 11.2), Vector3.UP)
	cam.current = true
	await _wait(2.2)  # software GL ~1fps: let IK settle on the plant
	await RenderingServer.frame_post_draw
	var pts: Dictionary = CharacterLook.vault_plant_points(lp._vault_ledge,
		lp._vault_dir, false, 1.0)
	var lh: Vector3 = lp.to_global(lp._hand_local(lp._bone_lh))
	var rh: Vector3 = lp.to_global(lp._hand_local(lp._bone_rh))
	var sh_l: Vector3 = lp.to_global(lp._hand_local(lp._skel.find_bone("mixamorig_LeftArm")))
	var sh_r: Vector3 = lp.to_global(lp._hand_local(lp._skel.find_bone("mixamorig_RightArm")))
	print("[V15TEST] lp=", lp.global_position, " ledge=", lp._vault_ledge,
		" plantL=", lp._plant_l, " plantR=", lp._plant_r,
		" shL=", sh_l, " shR=", sh_r, " handL=", lh, " handR=", rh)
	print("[V15TEST] plant L dist=", lh.distance_to(pts["left"]),
		" R dist=", rh.distance_to(pts["right"]),
		" plant_w=", lp._plant_weight,
		" vault_t=", lp._vault_t)
	_check("left palm on ledge", lh.distance_to(pts["left"]) < 0.30)
	_check("right palm on ledge", rh.distance_to(pts["right"]) < 0.30)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join("v15-vault.png")
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())
	_check("screenshot saved", err == OK)
