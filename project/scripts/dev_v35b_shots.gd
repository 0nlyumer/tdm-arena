extends Node
# Dev harness (not part of the game): v3.5.0 child B proof.
# Run: xvfb-run -a tools/godot --path project --resolution 854x480 \
#   res://scenes/dev_v35b_shots.tscn
# Shots: screenshots/v35b-{lobby,spawn-variety,bot-slide,bot-turn,
# bot-land,bot-crouch}.png. Save restored byte-for-byte.

const PreviewScript := preload("res://scripts/character_preview.gd")
const MatchScript := preload("res://scripts/match.gd")

var _cam: Camera3D
var _pin := Vector3.ZERO
var _pin_on := false
var _turning := false
var _bot: Player
var _cam_on := false

func _ready() -> void:
	seed(35035)
	process_priority = 1000  # camera assertion runs last
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[V35B] WATCHDOG quit")
		get_tree().quit(9))
	_run()

func _process(delta: float) -> void:
	if _cam_on and _cam:
		_cam.current = true  # match countdown sweep / local cam steals it
	if _pin_on and _bot and is_instance_valid(_bot):
		_bot.global_position = _pin
	if _turning and _bot and is_instance_valid(_bot):
		_bot._turn_yaw_toward(_bot.yaw + 2.4, delta, 2.4)
		_bot.velocity = -_bot.global_transform.basis.z * 5.0
		_bot.velocity.y = 0.0
		_bot._animate(delta, 5.0)

func _physics_process(_delta: float) -> void:
	if _pin_on and _bot and is_instance_valid(_bot):
		_bot.global_position = _pin

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/v35b-" + name + ".png"
	print("[V35B] shot ", path, " err=", img.save_png(path))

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
	plane.size = Vector2(40, 40)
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
	# lobby preview (relaxed stance, per-visit idle timing variety)
	GS.profile["character"] = 1
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	add_child(preview)
	preview.rotation.y = -0.55
	_cam.position = Vector3(-0.25, 1.32, 3.35)
	_cam.look_at(Vector3(0.02, 0.90, 0))
	await _wait(1.8)
	await _shot("lobby")
	remove_child(preview)
	preview.free()
	await _match_shots()
	_restore(had_save, original)
	print("[V35B] DONE")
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
	# spawn variety: line four frozen countdown bots up for the camera
	var bots: Array = []
	for p in m.players:
		if p.mode == "bot":
			bots.append(p)
	var lineup: Array = []
	var seen := {}
	for b in bots:
		var key: String = b.stance + "/" + str(b.peek)
		if not seen.has(key):
			seen[key] = true
			lineup.append(b)
	for b in bots:
		if lineup.size() >= 4:
			break
		if b not in lineup:
			lineup.append(b)
	bots = lineup + bots.filter(func(b): return b not in lineup)
	_cam_on = true
	for i in range(bots.size()):
		var b: Player = bots[i]
		if i < 4:
			b.global_position = Vector3(-2.4 + i * 1.6, 0.1, 11.5)
			b.yaw = 0.0
			b.rotation.y = 0.0
			b.visible = true
		else:
			b.visible = false
			b.global_position = Vector3(38, 0.1, 22)
	m.local_player.visible = false
	m.local_player.global_position = Vector3(60, 0.1, 60)
	m.local_player.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	m.local_player.set_physics_process(false)
	m.hud.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_cam.current = true
	_cam.position = Vector3(0, 1.5, 15.6)
	_cam.look_at(Vector3(0, 0.95, 11.5))
	await _wait(0.7)
	for i in range(4):
		print("[V35B] spawn bot", i, " ", bots[i].pname,
			" stance=", bots[i].stance, " peek=", bots[i].peek)
	await _shot("spawn-variety")
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.4)
	_bot = bots[0]
	for p in m.players:
		if p != _bot:
			p.set_physics_process(false)
			p.visible = false
			p.global_position = Vector3(60, 0.1, 60)
	_bot.visible = true
	_bot.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	_pin = Vector3(0, 0.1, 11.5)
	_bot.global_position = _pin
	_bot.yaw = 0.0
	_bot.velocity = Vector3.ZERO
	_bot._switch_until = 0.0
	_bot._reload_until = 0.0
	_pin_on = true
	_cam.position = _pin + Vector3(2.7, 1.45, -2.7)
	_cam.look_at(_pin + Vector3(0, 0.95, 0))
	await _wait(0.4)
	# bot slide: legs-forward pose along travel, facing kept on enemy
	_bot.stance = "stand"
	_bot._apply_stance()
	for i in range(20):
		_bot.velocity = Vector3(0, 0, -6.0)
		_bot._slide_cd_until = 0.0
		if _bot.try_slide(Vector3(0, 0, -1)):
			break
		await _wait(0.1)
	print("[V35B] bot slide start=", _bot.sliding)
	_bot._bot_slide_held = true
	await _wait(0.38)
	print("[V35B] bot sliding=", _bot.sliding, " slide_w=",
		snappedf(_bot._slide_pose_w, 0.01), " clip=",
		_bot._anim.current_animation)
	await _shot("bot-slide")
	await _wait(0.9)
	_bot.stance = "stand"
	_bot._apply_stance()
	_bot.velocity = Vector3(0, 0, -5.0)
	# bot turn lean: capped-rate yaw turn at run speed (manual animate:
	# bot_move would fight the staged turn)
	_bot.set_physics_process(false)
	_turning = true
	await _wait(0.55)
	print("[V35B] bot turn_lean=", snappedf(_bot._turn_lean, 0.001),
		" yaw=", snappedf(_bot.yaw, 0.01))
	await _shot("bot-turn")
	_turning = false
	_bot.set_physics_process(true)
	_bot.yaw = 0.0
	_bot.velocity = Vector3.ZERO
	await _wait(0.8)
	# bot crouch transition dip + landing squash in crouch
	_bot.stance = "crouch"
	_bot._apply_stance()
	await _wait(0.8)
	await _shot("bot-crouch")
	_bot._land_dip_target = 0.20
	_bot._land_until = Time.get_ticks_msec() / 1000.0 + 0.34
	await _wait(0.16)
	print("[V35B] bot land_dip=", snappedf(_bot._land_dip, 0.001),
		" model_scale_y=", snappedf(_bot._model.scale.y, 0.001))
	await _shot("bot-land")
	_pin_on = false

func _restore(had_save: bool, original: PackedByteArray) -> void:
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
