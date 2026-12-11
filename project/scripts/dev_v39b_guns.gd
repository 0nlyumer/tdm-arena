extends Node
# v3.9.0 child B: all-8 in-hand grip recheck + ADS + reload.
# Measures raw fore-hand distance (fore_frac-grip_frac over full AABB)
# vs the clamped _fore_dist actually used for the support-hand IK
# target, plus live left/right hand bone distance to their targets.
# Run: xvfb-run -a tools/godot --path project --resolution 854x480 \
#   res://scenes/dev_v39b_guns.tscn [-- --only=longshot,buzzsaw]
const MatchScript := preload("res://scripts/match.gd")
const GUNS := ["viper", "bear", "falcon", "wasp", "marksman", "twin",
	"longshot", "buzzsaw"]
var _fails := 0
var _cam: Camera3D
var _cam_on := false
var _pin_model: Player
var _cap_lh := Vector3.INF  # hand bones captured in frame_pre_draw,
var _cap_rh := Vector3.INF  # after the player's own IK callback

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V39B] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _process(_d: float) -> void:
	if _cam_on and _cam:
		_cam.current = true
	if _pin_model and _pin_model._model:
		_pin_model._model.visible = true

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V39B] shot ", fname, " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _capture_hands() -> void:
	if _pin_model and _pin_model._skel:
		_cap_lh = _hand_world(_pin_model, _pin_model._bone_lh)
		_cap_rh = _hand_world(_pin_model, _pin_model._bone_rh)

func _hand_world(p: Player, bone: int) -> Vector3:
	var gt: Transform3D = p._skel.global_transform \
		* p._skel.get_bone_global_pose(bone)
	return gt.origin

func _ready() -> void:
	seed(39039)
	process_priority = 1000
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("[V39B] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	# save may carry fpp=true (v36-v38 in-hand shots were FPP viewmodel
	# + pinned model: floating gun, no hands) - grip check needs TPP
	GS.settings["fpp"] = false
	# save carries aa=MSAA8: software-GL xvfb crawls; harness-only light
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Smooth"
	GS.settings["shadows"] = false
	GS.settings["fps_cap"] = 30
	GS.apply_graphics()
	_cam = Camera3D.new()
	add_child(_cam)
	var only: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(1.0)
	m._countdown_left = 0.01
	await _wait(0.6)
	for p in m.players:
		p.frozen = true
	var me: Player = m.local_player
	_pin_model = me
	# connected after the player's IK callback (spawn) -> runs after it
	RenderingServer.frame_pre_draw.connect(_capture_hands)
	me.frozen = false
	me.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	me.global_position = Vector3(0.0, 0.1, 14.0)
	me.yaw = -PI / 2.0
	me.pitch = 0.0
	me.velocity = Vector3.ZERO
	for p in m.players:
		if p != me:
			p.visible = false  # stay at spawn: far teleport trips boundary rescue
			p.set_physics_process(false)
			p.set_process(false)
		if p._label:
			p._label.visible = false
	for n in m.find_children("*", "Label3D", true, false):
		(n as Label3D).visible = false
	# body-render comparison: one frozen bot beside the subject
	for p in m.players:
		if p != me:
			p.visible = true
			p.global_position = Vector3(-1.4, 0.1, 14.0)
			p.yaw = -PI / 2.0
			p.rotation.y = -PI / 2.0
			if p._label:
				p._label.visible = false
			print("[V39B] botdiag ", p.pname, " lod=", p._lod_state,
				" body0_vis=", p._lod_body[0].visible if p._lod_body.size() == 3 and p._lod_body[0] else "?",
				" model_vis=", p._model.visible if p._model else "?")
			break
	if m.hud:
		m.hud.visible = false
	await _wait(1.0)
	for id in GUNS:
		if not only.is_empty() and id not in only:
			continue
		var data := Weapons.get_data(id)
		# raw fore distance from the model AABB (incl. attachments),
		# same inputs _equip_model uses before clamping
		var inst: Node3D = load(data["model"]).instantiate()
		var ab := Player._model_aabb(inst)
		inst.free()
		var gun_len := maxf(ab.size.x, ab.size.z) \
			* float(data["view_scale"])
		var raw_fore := gun_len * (float(data.get("fore_frac", 0.58))
			- float(data["grip_frac"]))
		me.switch_weapon(id)
		await _wait(1.2)
		me.velocity = Vector3.ZERO
		me.global_position = Vector3(0.0, 0.1, 14.0)
		await _wait(0.3)
		# body-visibility diagnostic (v38/v39b shots: helmet+pack+gun, no body)
		var b0 = me._lod_body[0] if me._lod_body.size() == 3 else null
		print("[V39B] diag lod_state=", me._lod_state, " from=", me._lod_from,
			" fade=", snappedf(me._lod_fade_t, 0.01),
			" model_vis=", me._model.visible if me._model else "?",
			" body0=", b0.name if b0 else "null",
			" body0_vis=", b0.visible if b0 else "?",
			" body0_transp=", b0.transparency if b0 else "?",
			" body0_aabb=", b0.custom_aabb if b0 else "?",
			" body0_surfaces=", b0.mesh.get_surface_count() if b0 and b0.mesh else "?")
		await RenderingServer.frame_post_draw
		var lh := _cap_lh
		var rh := _cap_rh
		var tgt: Vector3 = me._ik_target.global_position
		var grip_w: Vector3 = me._gun_mount.global_position
		print("[V39B] ", id, " aabb_len=", snappedf(gun_len, 0.001),
			" raw_fore=", snappedf(raw_fore, 0.001),
			" used_fore=", snappedf(me._fore_dist, 0.001),
			" clamp_gap=", snappedf(raw_fore - me._fore_dist, 0.001),
			" lh_to_target=", snappedf(lh.distance_to(tgt), 0.001),
			" rh_to_grip=", snappedf(rh.distance_to(grip_w), 0.001),
			" ik_amount=", snappedf(me._ik_amount, 0.01))
		check(id + " support hand at measured fore point",
			absf(raw_fore - me._fore_dist) <= 0.015,
			"raw=%.3f used=%.3f" % [raw_fore, me._fore_dist])
		check(id + " firing hand on grip",
			rh.distance_to(grip_w) <= 0.10,
			"dist=%.3f" % rh.distance_to(grip_w))
		# in-hand TPP side shot, close enough to judge both hands
		_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		_cam.fov = 38.0
		_cam.position = me.global_position + Vector3(0.30, 1.38, 2.35)
		_cam.look_at(me.global_position + Vector3(0.30, 1.12, 0))
		_cam_on = true
		for p in m.players:
			if p._label:
				p._label.visible = false
		await _wait(0.4)
		for p in m.players:
			if p._label:
				p._label.visible = false
		await _shot("v39b-gun-%s-inhand.png" % id)
		# ADS through player camera (HUD back on, as in game)
		_cam_on = false
		if m.hud:
			m.hud.visible = true
		me.get_camera().current = true
		me.touch_ads = true
		var frames := 0
		while me.ads_blend() < 0.99 and frames < 600:
			await get_tree().physics_frame
			frames += 1
		check(id + " ADS blend", me.ads_blend() >= 0.99,
			"blend=%.2f frames=%d" % [me.ads_blend(), frames])
		await _wait(0.35)
		await RenderingServer.frame_post_draw
		lh = _cap_lh
		tgt = me._ik_target.global_position
		print("[V39B] ", id, " ADS lh_to_target=",
			snappedf(lh.distance_to(tgt), 0.001),
			" ik_amount=", snappedf(me._ik_amount, 0.01))
		await _shot("v39b-gun-%s-ads.png" % id)
		me.touch_ads = false
		await _wait(0.5)
		if m.hud:
			m.hud.visible = false
		# reload: partial mag -> mid-reload shot -> refill
		me.ammo[id] = maxi(1, me.mag_size(id) / 2)
		me.start_reload()
		await _wait(0.4)
		check(id + " reload started", me.is_reloading()
			or int(me.ammo[id]) >= me.mag_size(id))
		var total: float = maxf(0.1, me._reload_until - me._reload_started)
		await _wait(maxf(0.1, total * 0.45 - 0.4))
		_cam.position = me.global_position + Vector3(0.30, 1.38, 2.35)
		_cam.look_at(me.global_position + Vector3(0.30, 1.12, 0))
		_cam_on = true
		await _wait(0.15)
		await _shot("v39b-gun-%s-reload.png" % id)
		var t := 0.0
		while me.is_reloading() and t < 14.0:
			await _wait(0.25)
			t += 0.25
		check(id + " reload refills",
			int(me.ammo[id]) >= me.mag_size(id),
			"ammo=%d mag=%d" % [int(me.ammo[id]), me.mag_size(id)])
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V39B] DONE fails=", _fails)
	get_tree().quit(_fails)
