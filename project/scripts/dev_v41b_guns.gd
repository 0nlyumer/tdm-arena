extends Node
# v4.1 child B: remaining-9 gun detail studio side/close shots +
# hold rules (heavy two-hand, pistol single-hand) + stow hang
# (primary back slot, pistol belt slot, sway/swing).
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v41b_guns.tscn
const MatchScript := preload("res://scripts/match.gd")
const GUNS := ["marksman", "longshot", "twin", "buzzsaw", "hornet",
	"ridge", "kite", "pump", "pistol", "crossbow"]
var _fails := 0
var _cam: Camera3D
var _cam_on := false
var _pin_model: Player

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V41B] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _process(_d: float) -> void:
	if _cam_on and _cam:
		_cam.current = true
	if _pin_model and _pin_model._model:
		_pin_model._model.visible = true
		_pin_model.global_position = Vector3(0.0, 0.1, 14.0)
		_pin_model.yaw = -PI / 2.0
		_pin_model.rotation.y = -PI / 2.0
		_pin_model.velocity = Vector3.ZERO
		_pin_model.stance = "stand"
		_pin_model.alive = true

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V41B] shot ", fname, " ", img.get_size(),
		" err=", img.save_png("res://../screenshots".path_join(fname)))

func _ready() -> void:
	seed(41041)
	process_priority = 1000
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[V41B] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Smooth"
	GS.settings["shadows"] = false
	GS.settings["fps_cap"] = 30
	GS.apply_graphics()
	_cam = Camera3D.new()
	add_child(_cam)
	# ---- studio: side + receiver-close for each detailed gun ----
	var studio := Node3D.new()
	add_child(studio)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -30, 0)
	sun.light_energy = 1.6
	studio.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, 140, 0)
	fill.light_energy = 0.7
	studio.add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.17, 0.19)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.57, 0.6)
	env.ambient_light_energy = 0.8
	we.environment = env
	studio.add_child(we)
	_cam_on = true
	var holdonly := "--holdonly" in OS.get_cmdline_user_args()
	for id in ([] if holdonly else GUNS):
		var data := Weapons.get_data(id)
		var inst: Node3D = load(data["model"]).instantiate()
		studio.add_child(inst)
		# bare gun read: hide fitted attachments except choke/quiver
		for n in inst.find_children("attach_*", "Node3D", true, false):
			if not String(n.name) in ["attach_choke", "attach_quiver"]:
				(n as Node3D).visible = false
		var ab := Player._model_aabb(inst)
		var centre := ab.get_center()
		var label := Label3D.new()
		label.text = String(data["name"]).to_upper()
		label.font_size = 96
		label.pixel_size = 0.0016
		label.modulate = Color(0.95, 0.85, 0.55)
		label.position = Vector3(centre.x, ab.position.y - 0.10, 0.0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		studio.add_child(label)
		_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		_cam.fov = 32.0
		var dist := maxf(ab.size.x, 0.35) * 1.55
		_cam.position = Vector3(centre.x, centre.y + 0.04, dist)
		_cam.look_at(Vector3(centre.x, centre.y, 0))
		await _wait(0.25)
		await _shot("v41-gun-%s-side.png" % id)
		# receiver close-up (grip_frac area)
		var rx := ab.position.x + ab.size.x * \
			(float(data["grip_frac"]) + 0.13)
		_cam.position = Vector3(rx, centre.y + 0.03, 0.42)
		_cam.look_at(Vector3(rx, centre.y - 0.01, 0))
		await _wait(0.2)
		await _shot("v41-gun-%s-close.png" % id)
		inst.queue_free()
		label.queue_free()
		await _wait(0.1)
	studio.queue_free()
	# ---- hold / hang in a live match ----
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
	# bot subject: local player's own body LOD hides at this range;
	# bots render full body + factory skin
	var me: Player = null
	for p in m.players:
		if p != m.local_player:
			me = p
			break
	_pin_model = me
	if m.local_player:
		m.local_player.visible = false
		m.local_player.set_physics_process(false)
		m.local_player.set_process(false)
	me.frozen = false
	me.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	me.global_position = Vector3(0.0, 0.1, 14.0)
	me.yaw = -PI / 2.0
	me.pitch = 0.0
	me.velocity = Vector3.ZERO
	for p in m.players:
		if p != me:
			p.visible = false
			p.set_physics_process(false)
			p.set_process(false)
		if p._label:
			p._label.visible = false
	me.visible = true
	if m.hud:
		m.hud.visible = false
	me.carried = ["buzzsaw", "pistol"]
	# heavy two-hand + pistol belt hang
	me.switch_weapon("buzzsaw")
	await _wait(1.4)
	me.velocity = Vector3.ZERO
	me.global_position = Vector3(0.0, 0.1, 14.0)
	await _wait(0.4)
	check("buzzsaw two-hand IK firm", me._ik_amount > 0.85,
		"ik=%.2f" % me._ik_amount)
	print("[V41B] stow basis z=", me._stow_mount.transform.basis.z,
		" pos=", me._stow_mount.position, " yaw=", me.yaw,
		" body_vis=", me._model.visible if me._model else "?",
		" alive=", me.alive, " stance=", me.stance)
	check("pistol in belt slot", me._stow_id == "pistol"
		and me._stow_mount.visible, "stow=" + me._stow_id)
	_cam.fov = 38.0
	_cam.position = me.global_position + Vector3(0.30, 1.38, 2.35)
	_cam.look_at(me.global_position + Vector3(0.30, 1.12, 0))
	await _wait(0.3)
	await _shot("v41-hold-buzzsaw-twohand.png")
	_cam.position = me.global_position + Vector3(-0.55, 1.45, -2.35)
	_cam.look_at(me.global_position + Vector3(0.0, 1.05, 0))
	await _wait(0.3)
	await _shot("v41-hang-pistol-belt-back.png")
	# pistol single-hand + primary back hang
	me.switch_weapon("pistol")
	await _wait(1.4)
	me.velocity = Vector3.ZERO
	me.global_position = Vector3(0.0, 0.1, 14.0)
	await _wait(0.4)
	check("pistol single-hand (left IK off)", me._ik_amount < 0.08,
		"ik=%.2f" % me._ik_amount)
	check("primary in back slot", me._stow_id == "buzzsaw"
		and me._stow_mount.visible, "stow=" + me._stow_id)
	_cam.position = me.global_position + Vector3(0.30, 1.38, 2.35)
	_cam.look_at(me.global_position + Vector3(0.30, 1.12, 0))
	await _wait(0.3)
	await _shot("v41-hold-pistol-singlehand.png")
	_cam.position = me.global_position + Vector3(-0.55, 1.45, -2.35)
	_cam.look_at(me.global_position + Vector3(0.0, 1.05, 0))
	await _wait(0.3)
	await _shot("v41-hang-primary-back.png")
	# hang sway: transform must move with stride phase at speed
	me._bob_phase = 0.0
	me._update_stow(0.016, 6.0)
	var t1: Transform3D = me._stow_mount.transform
	me._bob_phase = PI / 2.0
	me._update_stow(0.016, 6.0)
	var t2: Transform3D = me._stow_mount.transform
	check("hang sway moves with stride",
		t1.basis.z.distance_to(t2.basis.z) > 0.02
		or t1.origin.distance_to(t2.origin) > 0.004,
		"dz=%.3f dy=%.3f" % [t1.basis.z.distance_to(t2.basis.z),
			absf(t1.origin.y - t2.origin.y)])
	# switch swing envelope present right after a switch
	me.switch_weapon("buzzsaw")
	check("switch swing armed", me._stow_swing > 0.5,
		"swing=%.2f" % me._stow_swing)
	await _wait(0.8)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V41B] DONE fails=", _fails)
	get_tree().quit(_fails)
