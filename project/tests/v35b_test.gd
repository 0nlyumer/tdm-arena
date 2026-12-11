extends Node
# v3.5.0 child B harness: match-feel input buffering + bot body language.
# Run: tools/godot --headless --path project res://tests/v35b_test.tscn
# Exit code = failures. Save backed up/restored byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")

var _fails := 0
var _checks := 0
var _had_save := false
var _orig_save := PackedByteArray()
var _orig_settings := {}

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V35B] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V35B] FAIL ", name, " ", detail)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _ready() -> void:
	_had_save = FileAccess.file_exists(GS.SAVE_PATH)
	if _had_save:
		_orig_save = FileAccess.get_file_as_bytes(GS.SAVE_PATH)
	_orig_settings = GS.settings.duplicate(true)
	get_tree().create_timer(180.0).timeout.connect(func() -> void:
		print("[V35B] WATCHDOG quit")
		get_tree().quit(9))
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
	print("[V35B] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _reset_local(local: Player) -> void:
	local.global_position = Vector3(-24, 0.1, 18)
	local.yaw = -PI / 2.0
	local.pitch = 0.0
	local.velocity = Vector3.ZERO
	local.stance = "stand"
	local._apply_stance()
	local._end_slide(false)
	local._slide_cd_until = 0.0
	local._switch_until = 0.0
	local._reload_until = 0.0
	local._buf_slide_until = 0.0
	local._buf_reload_until = 0.0
	local._buf_ads_until = 0.0
	local._buf_vault_action = ""
	local.touch_move = Vector2.ZERO
	local.touch_sprint = false
	local.touch_fire = false
	local.touch_ads = false
	local.release_crouch()
	local.release_slide()

func _run() -> void:
	seed(35035)
	GS.match_target_score = 40
	GS.settings["fpp"] = false
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(0.6)
	# ---- spawn body language: frozen bots hold varied poses ----
	var poses := {}
	for p in m.players:
		if p.mode == "bot":
			poses[p.stance + "/" + str(snappedf(p.peek, 0.01))] = true
	check("countdown bots varied stance/peek", poses.size() >= 2,
		str(poses.keys()))
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.35)
	var local: Player = m.local_player
	var bot: Player = null
	for p in m.players:
		if p != local:
			if bot == null and p.mode == "bot":
				bot = p
			p.set_physics_process(false)
			p.visible = false
			p.global_position = Vector3(38, 0.1, 22)
	local.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_reset_local(local)
	await _wait(0.3)

	# ---- slide buffer: crouch pressed airborne at run speed ----
	local.touch_move = Vector2(0, -1)
	local.touch_sprint = true
	local.global_position = Vector3(-24, 1.6, 18)
	local.velocity = Vector3(6.2, 0, 0)
	await _wait(0.05)
	local.press_crouch()
	check("airborne crouch queues slide, no stance toggle",
		local._buf_slide_until > 0.0 and local.stance == "stand",
		"stance=" + local.stance)
	var slid := false
	for i in range(40):
		await _wait(0.05)
		if local.sliding:
			slid = true
			break
	check("queued slide fires on touchdown", slid)
	# slide ends with input released -> stands back up
	local.release_crouch()
	local.touch_move = Vector2.ZERO
	local.touch_sprint = false
	await _wait(1.1)
	check("slide exit stands up (input released)",
		not local.sliding and local.stance == "stand",
		"stance=" + local.stance)

	# ---- slide buffer through cooldown tail ----
	_reset_local(local)
	await _wait(0.2)
	local.velocity = Vector3(6.2, 0, 0)
	local._slide_cd_until = Time.get_ticks_msec() / 1000.0 + 0.30
	local.press_slide()
	check("slide press in cooldown queues", local._buf_slide_until > 0.0)
	local.touch_move = Vector2(0, -1)
	slid = false
	for i in range(30):
		await _wait(0.05)
		if local.sliding:
			slid = true
			break
	check("queued slide fires after cooldown", slid)
	# prone ends the slide (old HUD path drove a prone capsule)
	local.press_prone()
	check("prone ends slide", not local.sliding
		and local.stance == "prone", "stance=" + local.stance)
	local.release_slide()
	local.touch_move = Vector2.ZERO

	# ---- reload mid-slide queues to slide exit ----
	_reset_local(local)
	await _wait(0.2)
	local.switch_weapon("viper")
	local._switch_until = 0.0
	local.ammo["viper"] = 5
	local.velocity = Vector3(6.2, 0, 0)
	local.press_slide()
	check("slide started for reload-queue", local.sliding)
	local.press_reload()
	await _wait(0.15)
	check("reload does not run mid-slide", not local.is_reloading())
	var reloading := false
	for i in range(40):
		await _wait(0.05)
		if local.is_reloading():
			reloading = true
			break
	check("queued reload starts at slide exit", reloading)
	local.cancel_reload()
	local.release_slide()

	# ---- ADS tap mid-slide queues to slide exit ----
	_reset_local(local)
	await _wait(0.2)
	local.velocity = Vector3(6.2, 0, 0)
	local.press_slide()
	local.press_ads()
	check("ADS tap mid-slide queues", local._buf_ads_until > 0.0)
	var ads_seen := false
	for i in range(40):
		await _wait(0.05)
		if local.ads:
			ads_seen = true
			break
	check("queued ADS engages at slide exit", ads_seen)
	local.release_slide()

	# ---- reload while sprinting: jog reload, deliberate re-push cancels ----
	_reset_local(local)
	await _wait(0.2)
	local.ammo["viper"] = 5
	local.touch_move = Vector2(0, -1)
	local.touch_sprint = true
	await _wait(0.5)
	check("sprinting before reload", local.sprinting)
	local.press_reload()
	await _wait(0.35)
	check("sprint reload not 1-frame cancelled", local.is_reloading())
	local.touch_sprint = false
	local.touch_move = Vector2.ZERO
	await _wait(0.15)
	local.touch_move = Vector2(0, -1)
	local.touch_sprint = true
	await _wait(0.35)
	check("re-pushed sprint cancels reload", not local.is_reloading())
	local.touch_move = Vector2.ZERO
	local.touch_sprint = false

	# ---- vault-window presses ----
	_reset_local(local)
	await _wait(0.2)
	local._vault_from = local.global_position
	local._vault_to = local.global_position
	local._vault_top_y = local.global_position.y
	local._vault_dur = 0.6
	local._vault_t = 0.2
	local.press_jump()
	var now := Time.get_ticks_msec() / 1000.0
	check("jump mid-vault queues past mantle end",
		local._buf_jump_until > now + 0.4,
		"buf=" + str(snappedf(local._buf_jump_until - now, 0.01)))
	local._buf_jump_until = 0.0
	local.press_prone()
	check("prone mid-vault buffers", local._buf_vault_action == "prone")
	await _wait(1.0)
	check("buffered prone executes after vault",
		local.stance == "prone", "stance=" + local.stance)
	_reset_local(local)
	await _wait(0.2)
	local._vault_from = local.global_position
	local._vault_to = local.global_position
	local._vault_top_y = local.global_position.y
	local._vault_dur = 0.6
	local._vault_t = 0.2
	Input.action_press("weapon_2")
	await _wait(0.1)
	Input.action_release("weapon_2")
	check("weapon switch mid-vault buffers",
		local._buf_vault_action == "weapon_1",
		"act=" + local._buf_vault_action)
	await _wait(1.0)
	check("buffered switch executes after vault",
		local.weapon_id == Weapons.LOADOUT[1],
		"weapon=" + local.weapon_id)
	local.switch_weapon("viper")
	local._switch_until = 0.0

	# ---- bot body language units ----
	bot.yaw = 0.0
	bot._turn_yaw_toward(PI, 1.0 / 60.0, 7.0)
	check("bot combat yaw turns, not snaps",
		absf(bot.yaw) > 0.05 and absf(bot.yaw) < 0.25, "yaw=" + str(bot.yaw))
	bot.yaw = 3.0
	bot._turn_yaw_toward(-3.0, 1.0 / 60.0, 7.0)
	check("bot yaw wrap takes short way", bot.yaw > 3.0,
		"yaw=" + str(bot.yaw))
	# slide hold variety: short slide ends+stands, held runs long
	bot.global_position = Vector3(-18, 0.1, 18)
	bot.stance = "stand"
	bot._apply_stance()
	bot.velocity = Vector3(6.0, 0, 0)
	bot._slide_cd_until = 0.0
	check("bot slide starts", bot.try_slide(Vector3(1, 0, 0)))
	bot._slide_t = Player.SLIDE_MIN_TIME - 0.01
	var sv: Vector3 = bot._slide_velocity(0.05, Vector3(1, 0, 0), false)
	check("short bot slide ends and stands",
		sv == Vector3.INF and not bot.sliding and bot.stance == "stand")
	bot.velocity = Vector3(6.0, 0, 0)
	bot._slide_cd_until = 0.0
	bot.try_slide(Vector3(1, 0, 0))
	bot._slide_t = Player.SLIDE_MIN_TIME + 0.05
	sv = bot._slide_velocity(0.016, Vector3(1, 0, 0), true)
	check("held bot slide runs past min time",
		sv != Vector3.INF and bot.sliding)
	bot._end_slide(false)
	# remote slide inference
	bot.mode = "remote"
	bot.stance = "crouch"
	bot._slide_pose_w = 0.0
	for i in range(30):
		bot._animate(1.0 / 60.0, 6.0)
	check("remote crouch+speed infers slide pose",
		bot._slide_pose_w > 0.5, "w=" + str(bot._slide_pose_w))
	bot.mode = "bot"
	bot.stance = "stand"
	bot._apply_stance()
	# crouch landing squash
	bot.stance = "crouch"
	bot._apply_stance()
	bot.velocity = Vector3.ZERO
	bot._land_dip = 0.20
	bot._land_dip_target = 0.20
	for i in range(20):
		bot._animate(1.0 / 60.0, 0.0)
		bot._land_dip_target = 0.20
	check("crouch landing squash", bot._model.scale.y < 0.99,
		"scale_y=" + str(snappedf(bot._model.scale.y, 0.001)))
	bot._land_dip = 0.0
	bot._land_dip_target = 0.0
	# turn lean while turning at speed
	bot.stance = "stand"
	bot._apply_stance()
	bot.velocity = Vector3(5.0, 0, 0)
	bot._turn_lean = 0.0
	for i in range(20):
		bot.yaw += 2.4 / 60.0
		bot._animate(1.0 / 60.0, 5.0)
	check("turn lean engages", absf(bot._turn_lean) > 0.03,
		"lean=" + str(snappedf(bot._turn_lean, 0.001)))

	_finish()
