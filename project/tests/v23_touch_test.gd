extends Node
# v2.3 phone-test harness: TOUCH/FIRE bug (Omer, 11 Dec: tap anywhere
# fired, scope opened once then would not close).
# Simulates the REAL Android event sequence: every finger sends
# InputEventScreenTouch AND its emulated InputEventMouseButton twin
# (device -2, emulate_mouse_from_touch=true); drags likewise pair
# ScreenDrag with emulated MouseMotion. parse_input_event may add
# its own emulation on top -- that only makes the test stricter.
# Run: tools/godot --headless --path project res://tests/v23_touch_test.tscn
# Screenshot: xvfb-run tools/godot --path project --resolution 854x480 \
#   res://tests/v23_touch_test.tscn -- --shot=<abs path>.png
# Exit code = failures. Save backed up/restored byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")

var _fails := 0
var _checks := 0
var _had_save := false
var _orig_save := PackedByteArray()
var _orig_settings := {}
var _shot_path := ""

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V23T] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V23T] FAIL ", name, " ", detail)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _win(pos: Vector2) -> Vector2:
	return get_viewport().get_screen_transform() * pos

# One Android finger down/up: touch + emulated mouse twin (device -2).
func _finger(index: int, pos: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.position = _win(pos)
	ev.pressed = pressed
	Input.parse_input_event(ev)
	var mb := InputEventMouseButton.new()
	mb.device = -2
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.position = _win(pos)
	mb.pressed = pressed
	Input.parse_input_event(mb)
	Input.flush_buffered_events()

func _finger_drag(index: int, pos: Vector2, rel: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = _win(pos)
	ev.relative = get_viewport().get_screen_transform().basis_xform(rel)
	Input.parse_input_event(ev)
	var mm := InputEventMouseMotion.new()
	mm.device = -2
	mm.position = _win(pos)
	mm.relative = get_viewport().get_screen_transform().basis_xform(rel)
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(mm)
	Input.flush_buffered_events()

func _centre(c: Control) -> Vector2:
	return c.global_position + c.size * 0.5

class RectOverlay:
	extends Control
	var hud: CanvasLayer
	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
	func _draw() -> void:
		var font := get_theme_default_font()
		# look-zone boundary (right of 32% = camera drag territory)
		draw_line(Vector2(size.x * 0.32, 0), Vector2(size.x * 0.32, size.y),
			Color(0.3, 0.9, 1.0, 0.8), 2.0)
		draw_string(font, Vector2(size.x * 0.32 + 6, 20), "CAMERA | AIM ->",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.3, 0.9, 1.0))
		for id in hud._elements:
			var c: Control = hud._elements[id]
			if not c.visible:
				continue
			var r := Rect2(c.global_position, c.size)
			draw_rect(r, Color(1.0, 0.25, 0.2, 0.9), false, 2.0)
			if c is Button and c.get("round_hit"):
				var rad := minf(c.size.x, c.size.y) * 0.5 \
					+ (c.get("hit_pad") as Vector2).x
				draw_arc(r.get_center(), rad, 0, TAU, 48,
					Color(0.4, 1.0, 0.4, 0.95), 2.0)
			draw_string(font, r.position + Vector2(2, -4), id,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.85, 0.3))

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot_path = a.trim_prefix("--shot=")
	_had_save = FileAccess.file_exists(GS.SAVE_PATH)
	if _had_save:
		_orig_save = FileAccess.get_file_as_bytes(GS.SAVE_PATH)
	_orig_settings = GS.settings.duplicate(true)
	_run()

func _finish() -> void:
	GS.settings = _orig_settings
	if _had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(_orig_save)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V23T] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _run() -> void:
	GS.match_target_score = 40
	GS.settings["ads_mode"] = "tap"
	GS.settings["left_fire"] = false
	GS.settings["peek_fire"] = false
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(0.6)
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.35)
	var local: Player = m.local_player
	for p in m.players:
		if p != local:
			p.set_physics_process(false)
			p.global_position = Vector3(38, 0.1, 22)
	local.global_position = Vector3(-24, 0.1, 18)
	local.yaw = 0.0
	local.pitch = 0.0
	local.velocity = Vector3.ZERO
	local._switch_until = 0.0
	local._reload_until = 0.0
	local._shoot_cooldown = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # phone: no capture
	await _wait(0.3)
	var vp := get_viewport().get_visible_rect().size
	print("[V23T] INFO viewport=", vp, " window=", DisplayServer.window_get_size(),
		" emulate_mouse_from_touch=",
		ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"))
	# ---- rect audit ----
	for id in m.hud._elements:
		var c: Control = m.hud._elements[id]
		var pad: Vector2 = c.get("hit_pad") if c is Button else Vector2.ZERO
		print("[V23T] RECT ", id, " pos=", c.global_position.round(),
			" size=", c.size.round(), " pad=", pad, " visible=", c.visible)
		check("rect sane: " + id,
			c.size.x <= vp.x * 0.5 and c.size.y <= vp.y * 0.5,
			str(c.size))
	var fire_c := _centre(m.hud._elements["fire"])
	var ads_c := _centre(m.hud._elements["ads"])
	var jump_c := _centre(m.hud._elements["jump"])
	var joy_c := _centre(m.hud._joystick)

	if _shot_path != "" and "--shotonly" in OS.get_cmdline_user_args():
		var layer := CanvasLayer.new()
		layer.layer = 99
		add_child(layer)
		var ov := RectOverlay.new()
		ov.hud = m.hud
		layer.add_child(ov)
		await _wait(1.2)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		print("[V23T] SHOT ", _shot_path, " err=", img.save_png(_shot_path),
			" size=", img.get_size())
		_finish()
		return

	# ---- 1..3. tap empty points: centre / right / left must NOT fire ----
	var empties := {
		"centre": vp * Vector2(0.50, 0.50),
		"right-empty": vp * Vector2(0.60, 0.35),
		"left-empty": vp * Vector2(0.30, 0.35),
	}
	for label in empties:
		var shots0: int = local.shots_fired
		_finger(0, empties[label], true)
		await _wait(0.25)
		var emu := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		check(label + " tap: no touch_fire", not local.touch_fire)
		check(label + " tap: no mouse fire", not local.mouse_fire_held(),
			"emulated_polled=" + str(emu))
		_finger(0, empties[label], false)
		await _wait(0.2)
		check(label + " tap: zero shots", local.shots_fired == shots0,
			"%d->%d" % [shots0, local.shots_fired])

	# ---- 4. fire button: hold fires, slide-off cancels, re-tap works ----
	var shots1: int = local.shots_fired
	_finger(1, fire_c, true)
	await _wait(0.35)
	check("fire hold: touch_fire on", local.touch_fire)
	check("fire hold: shots fired", local.shots_fired > shots1,
		"%d->%d" % [shots1, local.shots_fired])
	var yaw0: float = local.yaw
	_finger_drag(1, fire_c + Vector2(30, 0), Vector2(30, 0))
	await _wait(0.1)
	# recoil yaw kick while firing is ~0.002; a look drag would be ~0.26
	check("fire finger drag: camera still", absf(local.yaw - yaw0) < 0.02,
		"yaw %f->%f" % [yaw0, local.yaw])
	check("fire small slide: still firing", local.touch_fire)
	_finger_drag(1, fire_c + Vector2(220, -160), Vector2(190, -160))
	await _wait(0.15)
	check("fire slide-off: cancels while finger down", not local.touch_fire)
	_finger(1, fire_c + Vector2(220, -160), false)  # release outside rect
	await _wait(0.15)
	_finger(1, fire_c, true)
	await _wait(0.2)
	check("fire re-tap after outside release works", local.touch_fire)
	_finger(1, fire_c, false)
	await _wait(0.15)
	check("fire release stops", not local.touch_fire)

	# ---- 5. ADS tap toggles open AND closed (incl. outside release) ----
	local.touch_ads = false
	local.ads = false
	_finger(2, ads_c, true)
	await _wait(0.2)
	check("ADS tap 1: opens", local.touch_ads and local.ads)
	_finger(2, ads_c + Vector2(160, 120), false)  # release far outside
	await _wait(0.15)
	check("ADS stays open after outside release", local.touch_ads)
	_finger(2, ads_c, true)
	await _wait(0.2)
	check("ADS tap 2: closes", not local.touch_ads)
	_finger(2, ads_c, false)
	await _wait(0.3)
	check("ADS closed state reaches player", not local.ads)
	# slide-off during ADS press must not stick the button either
	_finger(2, ads_c, true)
	await _wait(0.15)
	_finger_drag(2, ads_c + Vector2(-260, 0), Vector2(-260, 0))
	await _wait(0.1)
	_finger(2, ads_c + Vector2(-260, 0), false)
	await _wait(0.15)
	var ads_after_slide: bool = local.touch_ads
	_finger(2, ads_c, true)
	await _wait(0.15)
	check("ADS responsive after slide-off press",
		local.touch_ads != ads_after_slide)
	_finger(2, ads_c, false)
	await _wait(0.15)
	local.touch_ads = false
	local.ads = false

	# ---- 6. jump button: jumps, does not fire ----
	var shots2: int = local.shots_fired
	local.velocity = Vector3.ZERO
	_finger(3, jump_c, true)
	await _wait(0.25)
	check("jump tap: no fire", not local.touch_fire
		and local.shots_fired == shots2)
	check("jump tap: airborne/vaulting",
		local.velocity.y > 1.5 or local.is_vaulting()
		or local.global_position.y > 0.35,
		"vy=%.2f y=%.2f" % [local.velocity.y, local.global_position.y])
	_finger(3, jump_c, false)
	await _wait(0.9)
	local.global_position = Vector3(-24, 0.1, 18)
	local.velocity = Vector3.ZERO
	await _wait(0.2)

	# ---- 7. right-half drag = camera only, no fire, no double-rotate ----
	var shots3: int = local.shots_fired
	yaw0 = local.yaw
	var look_p := vp * Vector2(0.60, 0.35)
	_finger(4, look_p, true)
	for i in range(6):
		look_p += Vector2(20, 0)
		_finger_drag(4, look_p, Vector2(20, 0))
		await _wait(0.05)
	var dyaw: float = absf(local.yaw - yaw0)
	# 120px * 0.007 * sens_tpp(1.25 default) = 1.05 rad expected once
	check("look drag rotates camera", dyaw > 0.4, "dyaw=%.3f" % dyaw)
	check("look drag not double-rotated by emulated motion", dyaw < 1.6,
		"dyaw=%.3f" % dyaw)
	check("look drag: no fire", not local.touch_fire
		and local.shots_fired == shots3)
	_finger(4, look_p, false)
	await _wait(0.15)

	# ---- 8. joystick + fire + look simultaneously ----
	yaw0 = local.yaw
	_finger(0, joy_c, true)
	_finger_drag(0, joy_c + Vector2(0, -70), Vector2(0, -70))
	_finger(1, fire_c, true)
	look_p = vp * Vector2(0.60, 0.35)
	_finger(4, look_p, true)
	await _wait(0.15)
	look_p += Vector2(60, 0)
	_finger_drag(4, look_p, Vector2(60, 0))
	await _wait(0.2)
	check("multi: move+fire+look together",
		local.touch_move.y < -0.3 and local.touch_fire
		and absf(local.yaw - yaw0) > 0.15,
		"move=%s fire=%s dyaw=%.3f" % [local.touch_move,
			local.touch_fire, local.yaw - yaw0])
	_finger(1, fire_c, false)
	_finger(4, look_p, false)
	_finger(0, joy_c + Vector2(0, -70), false)
	await _wait(0.2)
	check("multi: release clears fire+move",
		not local.touch_fire and local.touch_move == Vector2.ZERO)

	# ---- 9. desktop real mouse still fires (captured, device 0) ----
	await _wait(0.3)  # clear the twin-guard window
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var mb := InputEventMouseButton.new()
	mb.device = 0
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = true
	Input.parse_input_event(mb)
	Input.flush_buffered_events()
	await _wait(0.1)
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		check("real mouse captured: fire held", local.mouse_fire_held())
	else:
		# headless DisplayServer cannot capture; then the same click
		# must NOT fire (uncaptured = menus). Xvfb run proves capture.
		print("[V23T] INFO mouse capture unavailable here, mode=",
			Input.mouse_mode)
		check("real mouse uncaptured: no fire", not local.mouse_fire_held())
	mb = InputEventMouseButton.new()
	mb.device = 0
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = false
	Input.parse_input_event(mb)
	Input.flush_buffered_events()
	await _wait(0.1)
	check("real mouse release: fire off", not local.mouse_fire_held())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# ---- 10. v3.1 PUBG halves: left=camera orbit, right=aim ----
	GS.settings["look_mode"] = "pubg_halves"
	local.cam_orbit = Vector2.ZERO
	local.yaw = 0.0
	local.pitch = 0.0
	var shots4: int = local.shots_fired
	var cam_p := vp * Vector2(0.27, 0.35)
	_finger(5, cam_p, true)
	for i in range(5):
		cam_p += Vector2(24, 0)
		_finger_drag(5, cam_p, Vector2(24, 0))
		await _wait(0.05)
	check("halves: left drag orbits camera", absf(local.cam_orbit.x) > 0.25,
		"orbit=%s" % local.cam_orbit)
	check("halves: left drag does not turn aim",
		absf(local.yaw) < 0.02 and absf(local.pitch) < 0.02,
		"yaw=%.3f pitch=%.3f" % [local.yaw, local.pitch])
	check("halves: camera circle shown",
		m.hud._look_circles.cam_origin != Vector2.INF)
	check("halves: left drag no fire", not local.touch_fire
		and local.shots_fired == shots4)
	_finger(5, cam_p, false)
	await _wait(0.9)
	check("halves: camera springs back on release",
		local.cam_orbit.length() < 0.06, "orbit=%s" % local.cam_orbit)
	# right half = aim, orbit untouched
	var aim_p := vp * Vector2(0.68, 0.35)
	_finger(4, aim_p, true)
	for i in range(5):
		aim_p += Vector2(24, 0)
		_finger_drag(4, aim_p, Vector2(24, 0))
		await _wait(0.05)
	check("halves: right drag aims", absf(local.yaw) > 0.4,
		"yaw=%.3f" % local.yaw)
	check("halves: right drag leaves camera orbit",
		local.cam_orbit.length() < 0.06, "orbit=%s" % local.cam_orbit)
	check("halves: aim circle shown",
		m.hud._look_circles.aim_origin != Vector2.INF)
	check("halves: right drag no fire", not local.touch_fire
		and local.shots_fired == shots4)
	_finger(4, aim_p, false)
	await _wait(0.15)
	# joystick finger is move only: never claimed for camera/aim
	local.yaw = 0.0
	local.cam_orbit = Vector2.ZERO
	_finger(0, joy_c, true)
	_finger_drag(0, joy_c + Vector2(0, -70), Vector2(0, -70))
	await _wait(0.25)
	check("halves: joystick still moves", local.touch_move.y < -0.3,
		"move=%s" % local.touch_move)
	check("halves: joystick finger not camera/aim",
		absf(local.yaw) < 0.02 and local.cam_orbit.length() < 0.02,
		"yaw=%.3f orbit=%s" % [local.yaw, local.cam_orbit])
	_finger(0, joy_c + Vector2(0, -70), false)
	await _wait(0.2)
	# both halves at once: camera + aim simultaneously
	cam_p = vp * Vector2(0.25, 0.35)
	aim_p = vp * Vector2(0.68, 0.35)
	# v4.3: stepped drags with frames between (real Android cadence);
	# one same-frame 80px batch lost the aim finger in the harness.
	_finger(5, cam_p, true)
	await _wait(0.1)
	_finger(4, aim_p, true)
	await _wait(0.1)
	for i in range(4):
		cam_p += Vector2(-20, 0)
		_finger_drag(5, cam_p, Vector2(-20, 0))
		aim_p += Vector2(20, 0)
		_finger_drag(4, aim_p, Vector2(20, 0))
		await _wait(0.05)
	check("halves: camera+aim together",
		absf(local.cam_orbit.x) > 0.15 and absf(local.yaw) > 0.15,
		"orbit=%s yaw=%.3f cam_id=%d aim_id=%d" % [local.cam_orbit,
			local.yaw, m._cam_touch_id, m._look_touch_id])
	check("halves: both drags still no fire",
		not local.touch_fire and local.shots_fired == shots4)
	_finger(5, cam_p, false)
	_finger(4, aim_p, false)
	await _wait(0.9)
	# classic mode: left half dead, old right zone aims
	GS.settings["look_mode"] = "classic"
	local.yaw = 0.0
	local.cam_orbit = Vector2.ZERO
	cam_p = vp * Vector2(0.25, 0.35)
	_finger(5, cam_p, true)
	cam_p += Vector2(100, 0)
	_finger_drag(5, cam_p, Vector2(100, 0))
	await _wait(0.15)
	check("classic: left drag does nothing",
		absf(local.yaw) < 0.02 and local.cam_orbit.length() < 0.02,
		"yaw=%.3f orbit=%s" % [local.yaw, local.cam_orbit])
	_finger(5, cam_p, false)
	await _wait(0.1)
	aim_p = vp * Vector2(0.40, 0.35)
	_finger(4, aim_p, true)
	aim_p += Vector2(80, 0)
	_finger_drag(4, aim_p, Vector2(80, 0))
	await _wait(0.15)
	check("classic: right-zone drag aims", absf(local.yaw) > 0.15,
		"yaw=%.3f" % local.yaw)
	_finger(4, aim_p, false)
	GS.settings["look_mode"] = "pubg_halves"
	await _wait(0.15)


	# ---- AW point 8: joystick sprint lock + crouch slide ----
	local.global_position = Vector3(-40, 0.1, -17.5)  # open north lane (GLB map)
	local.velocity = Vector3.ZERO
	local.stance = "stand"
	local.yaw = -PI / 2.0  # facing +x
	await _wait(0.3)
	local.touch_move = Vector2(0, -0.6)  # normal push: walk/run
	await _wait(0.8)
	var hsp := Vector2(local.velocity.x, local.velocity.z).length()
	check("AW normal push walk/run, no sprint",
		not local.sprinting and hsp > 1.8 and hsp < 4.2,
		"speed=%.2f sprint=%s" % [hsp, str(local.sprinting)])
	local.touch_move = Vector2(0, -1.0)  # full push: sprint lock
	await _wait(0.8)
	hsp = Vector2(local.velocity.x, local.velocity.z).length()
	check("AW full push sprint speed",
		local.sprinting and hsp > 5.5,
		"speed=%.2f sprint=%s" % [hsp, str(local.sprinting)])
	local.touch_move = Vector2(0, -0.7)  # relax: lock holds
	await _wait(0.6)
	hsp = Vector2(local.velocity.x, local.velocity.z).length()
	check("AW sprint lock holds on relax",
		local.sprinting and hsp > 5.2,
		"speed=%.2f sprint=%s" % [hsp, str(local.sprinting)])
	local.touch_move = Vector2(0, -0.3)  # pull back: unlock
	await _wait(0.5)
	check("AW sprint unlock on pull-back", not local.sprinting)
	local.touch_move = Vector2(0, -1.0)
	await _wait(0.9)
	var slides_before: int = local.slide_count
	local.press_crouch()  # max speed + crouch = slide
	await _wait(0.25)
	check("AW crouch at sprint triggers slide",
		local.sliding and local.slide_count == slides_before + 1,
		"sliding=%s count=%d" % [str(local.sliding), local.slide_count])
	check("AW slide pose weight rises (legs fwd/lean)",
		local._slide_pose_w > 0.4, "w=%.2f" % local._slide_pose_w)
	local.release_crouch()
	local.touch_move = Vector2.ZERO
	await _wait(0.9)
	check("AW slide exits to stand", not local.sliding
		and local.stance == "stand", "stance=" + local.stance)

	# ---- screenshot proof with hit rects/discs outlined ----
	if _shot_path != "" and DisplayServer.get_name() != "headless":
		var layer := CanvasLayer.new()
		layer.layer = 99
		add_child(layer)
		var ov := RectOverlay.new()
		ov.hud = m.hud
		layer.add_child(ov)
		await _wait(0.6)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		print("[V23T] SHOT ", _shot_path, " err=", img.save_png(_shot_path),
			" size=", img.get_size())
	_finish()
