extends Node
# Dev harness (not part of the game): v3.4.0 child B body-language proof.
# Run: xvfb-run -a tools/godot --path project --resolution 854x480 \
#   res://scenes/dev_v34b_shots.tscn
# Shots: screenshots/v34b-lobby{1..4}.png (relaxed, gun right hand),
# v34b-ready.png, v34b-emote-wave/dance.png, v34b-run/crouch/prone/
# slide/turn/land.png (match player, side camera). Save restored.

const PreviewScript := preload("res://scripts/character_preview.gd")
const MatchScript := preload("res://scripts/match.gd")

var _cam: Camera3D
var _pin := Vector3.ZERO
var _pin_on := false
var _turning := false
var _lp: Player

func _ready() -> void:
	seed(777)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[V34B] WATCHDOG quit")
		get_tree().quit(9))
	_run()

func _process(delta: float) -> void:
	if _pin_on and _lp and is_instance_valid(_lp):
		_lp.global_position = _pin
	if _turning and _lp and is_instance_valid(_lp):
		_lp.yaw += delta * 2.4

func _physics_process(_delta: float) -> void:
	if _pin_on and _lp and is_instance_valid(_lp):
		_lp.global_position = _pin

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/v34b-" + name + ".png"
	print("[V34B] shot ", path, " err=", img.save_png(path))

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.66, 0.72)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.84)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.87)
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.55, 0.54, 0.52)
	gm.roughness = 0.95
	ground.material_override = gm
	ground.position.y = -0.10
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 40.0
	add_child(_cam)
	_cam.current = true

func _run() -> void:
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["style"] = "Realistic"
	GS.apply_graphics()
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_none",
		"backpack": "bag_none", "gloves": "gloves_none",
		"mask": "mask_none", "cap": "cap_none", "shirt": "shirt_orig",
		"pants": "pants_orig", "boots": "boots_orig"}
	_build_stage()
	if "--match-only" in OS.get_cmdline_user_args():
		await _match_shots()
		_restore(had_save, original)
		print("[V34B] DONE match-only")
		get_tree().quit(0)
		return
	# ---- lobby relaxed stance x4 (gun in right hand only)
	for ch in [1, 2, 3, 4]:
		GS.profile["character"] = ch
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		add_child(preview)
		preview.rotation.y = -0.55
		_cam.position = Vector3(-0.25, 1.32, 3.35)
		_cam.look_at(Vector3(0.02, 0.90, 0))
		await _wait(1.8)
		print("[V34B] char", ch, " clip=", _find_anim(preview).current_animation,
			" relaxed_w=", snappedf(float(preview.get("_relaxed_w")), 0.01))
		await _shot("lobby%d" % ch)
		if ch == 1:
			# brief ready-idle variant for contrast
			preview.set("_idle_alt", false)
			preview.set("_idle_timer", 99.0)
			_find_anim(preview).play("ready_idle", 0.55)
			await _wait(1.4)
			await _shot("ready")
			preview.set("_idle_alt", true)
			preview.set("_idle_timer", 99.0)
			_find_anim(preview).play("idle", 0.55)
			await _wait(1.2)
			preview.call("play_emote", "wave")
			await _wait(1.1)
			await _shot("emote-wave")
			await _wait(1.4)
			preview.call("play_emote", "dance")
			await _wait(1.0)
			await _shot("emote-dance")
			await _wait(2.0)
		remove_child(preview)
		preview.free()
		await _wait(0.2)
	await _match_shots()
	_restore(had_save, original)
	print("[V34B] DONE")
	get_tree().quit(0)

func _match_shots() -> void:
	GS.profile["character"] = 1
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
	m.hud.visible = false
	_cam.current = true
	_pin_on = true
	_cam.position = _pin + Vector3(2.7, 1.45, -2.7)
	_cam.look_at(_pin + Vector3(0, 0.95, 0))
	await _wait(0.4)
	# run
	_lp.touch_sprint = true
	_lp.touch_move = Vector2(0, -1)
	await _wait(1.2)
	await _shot("run")
	# slide from sprint (legs-forward IK pose)
	_lp.press_crouch()
	await _wait(0.38)
	print("[V34B] sliding=", _lp.sliding, " slide_w=",
		snappedf(_lp._slide_pose_w, 0.01), " clip=", _lp._anim.current_animation)
	await _shot("slide")
	_lp.release_crouch()
	await _wait(1.0)
	_lp.touch_move = Vector2.ZERO
	_lp.touch_sprint = false
	_lp.stance = "stand"
	_lp._apply_stance()
	await _wait(0.7)
	# crouch + prone
	_lp.stance = "crouch"
	_lp._apply_stance()
	await _wait(0.8)
	await _shot("crouch")
	_lp.stance = "prone"
	_lp._apply_stance()
	await _wait(1.0)
	await _shot("prone")
	_lp.stance = "stand"
	_lp._apply_stance()
	await _wait(0.7)
	# turn lean while running
	_lp.touch_sprint = true
	_lp.touch_move = Vector2(0, -1)
	_turning = true
	await _wait(0.55)
	print("[V34B] turn_lean=", snappedf(_lp._turn_lean, 0.001))
	await _shot("turn")
	_turning = false
	_lp.yaw = 0.0
	_lp.touch_move = Vector2.ZERO
	_lp.touch_sprint = false
	await _wait(0.8)
	# landing squash/pitch envelope
	_lp._land_dip_target = 0.20
	_lp._land_until = Time.get_ticks_msec() / 1000.0 + 0.34
	await _wait(0.16)
	print("[V34B] land_dip=", snappedf(_lp._land_dip, 0.001),
		" model_scale_y=", snappedf(_lp._model.scale.y, 0.001))
	await _shot("land")
	_pin_on = false

func _restore(had_save: bool, original: PackedByteArray) -> void:
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
