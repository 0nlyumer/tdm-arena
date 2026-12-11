extends Node
# Dev harness (not part of the game): v3.1.0 child B proof shots.
# Movement sequence (side camera, player pinned, real velocity/clips):
#   xvfb-run -a tools/godot --path project --resolution 854x480 \
#     res://scenes/dev_v31b_shots.tscn -- --prefix=before
# Halves diagram (HUD + look-zone overlay):
#   ... -- --prefix=after --diagram
# Save backed up/restored byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")

var _prefix := "after"
var _diagram := false
var _cam: Camera3D
var _pin := Vector3.ZERO
var _pin_on := false
var _lp: Player

class HalvesOverlay:
	extends Control
	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
	func _draw() -> void:
		var font := get_theme_default_font()
		var sz := size
		if sz.x < 10.0:
			sz = get_viewport_rect().size
		var mid := sz.x * 0.5
		draw_rect(Rect2(0, 0, mid, sz.y), Color(0.2, 0.7, 1.0, 0.10))
		draw_rect(Rect2(mid, 0, mid, sz.y), Color(1.0, 0.55, 0.15, 0.10))
		draw_line(Vector2(mid, 0), Vector2(mid, sz.y), Color(1, 1, 1, 0.85), 2.0)
		draw_string(font, Vector2(18, 150), "LEFT HALF: CAMERA (drag = look around)",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.55, 0.9, 1.0))
		draw_string(font, Vector2(mid + 18, 150), "RIGHT HALF: AIM (drag circle = aim)",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(1.0, 0.75, 0.4))
		draw_string(font, Vector2(18, sz.y - 52),
			"joystick = move   |   fire ONLY on fire button",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 0.9))
		# touch circles: origin ring + knob where the finger dragged to
		for spec in [[Vector2(sz.x * 0.27, sz.y * 0.42),
				Vector2(sz.x * 0.33, sz.y * 0.36), Color(0.4, 0.85, 1.0)],
				[Vector2(sz.x * 0.68, sz.y * 0.40),
				Vector2(sz.x * 0.75, sz.y * 0.33), Color(1.0, 0.65, 0.25)]]:
			draw_arc(spec[0], 62.0, 0, TAU, 48, Color(spec[2], 0.9), 3.0, true)
			draw_circle(spec[0], 62.0, Color(spec[2], 0.10))
			draw_line(spec[0], spec[1], Color(spec[2], 0.9), 3.0)
			draw_circle(spec[1], 26.0, Color(spec[2], 0.35))
			draw_arc(spec[1], 26.0, 0, TAU, 40, Color(spec[2], 0.95), 3.0, true)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prefix="):
			_prefix = a.trim_prefix("--prefix=")
		if a == "--diagram":
			_diagram = true
	get_tree().create_timer(180.0).timeout.connect(func() -> void:
		print("[V31B] WATCHDOG quit")
		get_tree().quit(9))
	_run()

func _process(_delta: float) -> void:
	if _pin_on and _lp and is_instance_valid(_lp):
		_lp.global_position = _pin

func _physics_process(_delta: float) -> void:
	if _pin_on and _lp and is_instance_valid(_lp):
		_lp.global_position = _pin

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/v31b-" + name + ".png"
	print("[V31B] shot ", path, " err=", img.save_png(path),
		" clip=", _lp._anim.current_animation if _lp and _lp._anim else "?",
		" speed=", snappedf(Vector2(_lp.velocity.x, _lp.velocity.z).length(), 0.1) if _lp else -1)

func _run() -> void:
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.match_target_score = 40
	GS.settings["fpp"] = false
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(0.8)
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.4)
	_lp = m.local_player
	for p in m.players:
		if p != _lp:
			p.set_physics_process(false)
			p.global_position = Vector3(38, 0.1, 22)
	_pin = Vector3(0, 0.1, 11.5)
	_lp.global_position = _pin
	_lp.yaw = 0.0
	_lp.pitch = 0.0
	_lp.velocity = Vector3.ZERO
	_lp._switch_until = 0.0
	_lp._reload_until = 0.0
	_lp.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	if _lp._spring:
		_lp._spring.collision_mask = 0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _wait(0.4)
	if _diagram:
		# player TPP camera + HUD + halves overlay (proof diagram)
		var layer := CanvasLayer.new()
		layer.layer = 99
		add_child(layer)
		layer.add_child(HalvesOverlay.new())
		var vp := get_viewport().get_visible_rect().size
		m.hud.set_look_circles(vp * Vector2(0.27, 0.42), vp * Vector2(0.33, 0.36),
			vp * Vector2(0.68, 0.40), vp * Vector2(0.75, 0.33))
		_lp.touch_move = Vector2.ZERO
		await _wait(0.8)
		await _shot(_prefix + "-halves-diagram")
	else:
		m.hud.visible = false
		_cam = Camera3D.new()
		_cam.fov = 42.0
		add_child(_cam)
		_cam.current = true
		_pin_on = true
		# side view: player faces -Z (yaw 0), camera on his right
		_cam.position = _pin + Vector3(2.7, 1.45, -2.7)
		_cam.look_at(_pin + Vector3(0, 0.95, 0))
		var seq := [
			["run", Vector2(0, -0.75), false, "stand"],
			["sprint", Vector2(0, -1), true, "stand"],
			["strafe", Vector2(1, 0), false, "stand"],
			["backpedal", Vector2(0, 1), false, "stand"],
			["crouchwalk", Vector2(0, -1), false, "crouch"],
			["crouchstrafe", Vector2(-1, 0), false, "crouch"],
		]
		for spec in seq:
			_lp.stance = String(spec[3])
			_lp._apply_stance()
			_lp.touch_sprint = bool(spec[2])
			_lp.touch_move = spec[1]
			await _wait(1.1)
			await _shot(_prefix + "-" + String(spec[0]) + "-a")
			await _wait(0.28)
			await _shot(_prefix + "-" + String(spec[0]) + "-b")
		# crouch transition mid-frame: stand -> crouch, catch halfway
		_lp.touch_move = Vector2.ZERO
		_lp.touch_sprint = false
		_lp.stance = "stand"
		_lp._apply_stance()
		await _wait(0.7)
		_lp.stance = "crouch"
		_lp._apply_stance()
		await _wait(0.13)
		await _shot(_prefix + "-crouch-mid")
		await _wait(0.5)
		_lp.stance = "stand"
		_lp._apply_stance()
		await _wait(0.13)
		await _shot(_prefix + "-stand-mid")
		_pin_on = false
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V31B] DONE prefix=", _prefix, " diagram=", _diagram)
	get_tree().quit(0)
