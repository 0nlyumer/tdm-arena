extends Node
# v1.8.0 child-B QA: input buffering, settings completeness (crosshair
# colour / damage numbers / hitmarker toggle / gyro invert / auto
# pick-up), touch hit-areas + multi-touch + joystick deadzone.
# Run: tools/godot --headless --path project res://tests/v18b_test.tscn
# Exit code = failures. Save backed up/restored byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")
const HudScript := preload("res://scripts/hud.gd")

var _fails := 0
var _checks := 0
var _had_save := false
var _orig_save := PackedByteArray()
var _orig_settings := {}

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V18B] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V18B] FAIL ", name, " ", detail)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _wait_until(cond: Callable, timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if cond.call():
			return true
		await _wait(0.05)
		t += 0.05
	return cond.call()

func _touch(index: int, pos: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	# parse_input_event takes window coords; convert from logical
	ev.position = get_viewport().get_screen_transform() * pos
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func _drag(index: int, pos: Vector2, rel: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = get_viewport().get_screen_transform() * pos
	ev.relative = get_viewport().get_screen_transform().basis_xform(rel)
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func _ready() -> void:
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
	print("[V18B] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _run() -> void:
	GS.match_target_score = 40
	GS.settings["ads_mode"] = "tap"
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
	var enemy: Player = null
	for p in m.players:
		if p != local:
			p.set_physics_process(false)
			p.global_position = Vector3(38, 0.1, 22)
		if p.team != local.team and enemy == null:
			enemy = p
		p.invincible_until = 0.0
		p.health = 100.0
		p.alive = true
	enemy.global_position = Vector3(30, 0.1, -18)
	local.global_position = Vector3(-24, 0.1, 18)
	local.yaw = 0.0
	local.velocity = Vector3.ZERO
	await _wait(0.3)

	# ---------- 1. reload press during weapon-raise queues ----------
	local.switch_weapon("bear")
	local.ammo["bear"] = 5
	local.press_reload()
	check("reload during raise not instant, queued",
		not local.is_reloading() and local._buf_reload_until > 0.0)
	check("queued reload executes when raise ends",
		await _wait_until(func(): return local.is_reloading(), 1.2))
	# let the reload finish / cancel cleanly for the next staging
	local.cancel_reload()
	local._switch_until = 0.0
	local._reload_until = 0.0

	# ---------- 2. fire tap during raise queues one shot ----------
	local.switch_weapon("twin")  # semi-auto: held trigger alone drops
	var shots0: int = local.shots_fired
	local.touch_fire = true
	local.press_fire()
	await _wait(0.06)
	local.touch_fire = false  # released long before the raise ends
	check("buffered fire tap shoots when raise ends",
		await _wait_until(
			func(): return local.shots_fired > shots0, 1.2),
		"shots %d->%d" % [shots0, local.shots_fired])
	local._switch_until = 0.0
	local._shoot_cooldown = 0.0

	# ---------- 3. ADS press during reload queues ----------
	local.switch_weapon("viper")
	local._switch_until = 0.0
	local.ammo["viper"] = 5
	local.start_reload()
	# shorten the staged reload tail so the test stays fast; the
	# buffer queue math uses the real _reload_until either way
	local._reload_until = Time.get_ticks_msec() / 1000.0 + 0.45
	local.touch_ads = true
	local.press_ads()
	await _wait(0.06)
	local.touch_ads = false
	check("ADS held off during reload", not local.ads)
	check("buffered ADS engages at reload end",
		await _wait_until(func(): return local.ads, 1.0))
	await _wait(0.35)
	local.touch_ads = false
	local.ads = false
	local._buf_ads_until = 0.0

	# ---------- 4. jump buffer: late press lands into a jump ----------
	local.global_position = Vector3(-24, 0.8, 18)
	local.velocity = Vector3(0, -2.0, 0)
	await _wait(0.08)  # airborne + falling; land ~0.19 s after press
	local.press_jump()
	var jumped := false
	for i in range(16):
		await _wait(0.05)
		if local.velocity.y > 3.0 or local.is_vaulting():
			jumped = true
			break
	check("jump pressed before landing executes on land", jumped,
		"vy=%.2f pos=%s vault=%s buf_left=%.3f" % [local.velocity.y,
			local.global_position, local.is_vaulting(),
			local._buf_jump_until - Time.get_ticks_msec() / 1000.0])
	await _wait(0.9)  # land + settle
	# stale press from high up must expire, not latch until landing
	local.global_position = Vector3(-24, 7.0, 18)
	local.velocity = Vector3.ZERO
	await _wait(0.18)  # clear stale on-floor before pressing
	local.press_jump()
	var max_vy := -99.0
	var t := 0.0
	while t < 1.6:
		max_vy = maxf(max_vy, local.velocity.y)
		await _wait(0.05)
		t += 0.05
	check("stale jump press expires (no latch)", max_vy < 2.0,
		"max_vy=%.2f y=%.2f" % [max_vy, local.global_position.y])
	local.global_position = Vector3(-24, 0.1, 18)
	local.velocity = Vector3.ZERO
	await _wait(0.25)

	# ---------- 5. settings: crosshair colour reaches the HUD ----------
	GS.settings["crosshair_color"] = "magenta"
	GS.settings["crosshair_style"] = "cross"
	var hud2 := CanvasLayer.new()
	hud2.set_script(HudScript)
	m.add_child(hud2)
	hud2.build(m)
	await _wait(0.1)
	# v2.8: crosshair is a single-draw Crosshair control (v2.1), not
	# ColorRects -- check its colour field directly
	var magenta := false
	if hud2.get("_crosshair") != null:
		var col: Color = hud2.get("_crosshair").get("col")
		magenta = col.r > 0.9 and col.g < 0.4 and col.b > 0.8
	check("crosshair colour setting changes HUD crosshair", magenta)
	hud2.queue_free()
	await _wait(0.1)

	# ---------- 6. settings: damage numbers on/off ----------
	enemy.alive = true
	enemy.health = 100.0
	enemy.invincible_until = 0.0
	for e in m._dmg_numbers:
		(e["node"] as Node).queue_free()
	m._dmg_numbers.clear()
	GS.settings["damage_numbers"] = true
	m._apply_damage(enemy, 10.0, local, "viper", false)
	check("damage numbers ON spawns a number", m._dmg_numbers.size() > 0)
	for e in m._dmg_numbers:
		(e["node"] as Node).queue_free()
	m._dmg_numbers.clear()
	GS.settings["damage_numbers"] = false
	m._apply_damage(enemy, 10.0, local, "viper", false)
	check("damage numbers OFF spawns nothing", m._dmg_numbers.is_empty())

	# ---------- 7. settings: hitmarker toggle ----------
	GS.settings["hitmarker"] = false
	m.feedback._hit_t = 0.0
	m._apply_damage(enemy, 10.0, local, "viper", false)
	check("hitmarker OFF shows no hit ticks", m.feedback._hit_t == 0.0)
	GS.settings["hitmarker"] = true
	m._apply_damage(enemy, 10.0, local, "viper", false)
	check("hitmarker ON shows hit ticks", m.feedback._hit_t > 0.0)

	# ---------- 8. settings: gyro invert flips rates ----------
	local.ads = false
	GS.settings["gyro_invert_x"] = false
	GS.settings["gyro_invert_y"] = false
	var r0: Vector2 = m._gyro_rates(Vector3(1.0, 1.0, 0.0))
	GS.settings["gyro_invert_x"] = true
	var r1: Vector2 = m._gyro_rates(Vector3(1.0, 1.0, 0.0))
	GS.settings["gyro_invert_x"] = false
	GS.settings["gyro_invert_y"] = true
	var r2: Vector2 = m._gyro_rates(Vector3(1.0, 1.0, 0.0))
	check("gyro invert X flips yaw rate only",
		is_equal_approx(r1.x, -r0.x) and is_equal_approx(r1.y, r0.y),
		"%s -> %s" % [r0, r1])
	check("gyro invert Y flips pitch rate only",
		is_equal_approx(r2.y, -r0.y) and is_equal_approx(r2.x, r0.x),
		"%s -> %s" % [r0, r2])
	GS.settings["gyro_invert_y"] = false

	# ---------- 9. settings: auto pick-up on/off ----------
	local.weapon_id = "viper"
	local.ammo["viper"] = 5
	var ammo_pk: Dictionary = m._pickups[1]
	m._set_pickup_available(ammo_pk, true)
	local.global_position = (ammo_pk["pos"] as Vector3) + Vector3(0, 0.1, 0)
	local.velocity = Vector3.ZERO
	GS.settings["auto_pickup"] = false
	GS.settings["pickup_style"] = "auto"
	m._update_pickups()
	check("auto pick-up OFF: walk-over does not grant",
		int(local.ammo["viper"]) == 5 and bool(ammo_pk["available"]))
	GS.settings["auto_pickup"] = true
	m._update_pickups()
	check("auto pick-up ON: walk-over grants",
		int(local.ammo["viper"]) > 5 and not bool(ammo_pk["available"]),
		"ammo=" + str(local.ammo["viper"]))
	local.global_position = Vector3(-24, 0.1, 18)
	local.velocity = Vector3.ZERO
	await _wait(0.2)

	# phone has no captured mouse; desktop capture blocks GUI picking
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# ---------- 10. touch hit-areas ----------
	var gear: Control = m.hud._elements["gear"]
	var fire_b: Control = m.hud._elements["fire"]
	check("small button hit area padded beyond visual",
		gear.get("hit_pad") != null
		and (gear.get("hit_pad") as Vector2).x > 0.0,
		"gear size=%s pad=%s" % [gear.size, gear.get("hit_pad")])
	# tap just OUTSIDE the drawn circle (inside the pad) must press it
	_touch(5, gear.global_position + Vector2(-5, gear.size.y / 2.0), true)
	await _wait(0.15)
	_touch(5, gear.global_position + Vector2(-5, gear.size.y / 2.0), false)
	await _wait(0.15)
	check("tap in hit pad (outside visual) presses gear",
		m.hud._pause_panel.visible)
	m.hud._toggle_pause(false)
	await _wait(0.1)
	check("big fire button hit area unpadded",
		(fire_b.get("hit_pad") as Vector2) == Vector2.ZERO,
		"fire size=%s" % fire_b.size)

	print("[V18B] INFO viewport=", get_viewport().get_visible_rect().size,
		" window=", DisplayServer.window_get_size())
	# ---------- 11. multi-touch: move + ADS + fire together ----------
	local.touch_fire = false
	local.touch_ads = false
	local.ads = false
	var joy_c: Vector2 = (m.hud._joystick as Control).global_position \
		+ (m.hud._joystick as Control).size / 2.0
	var ads_c: Vector2 = (m.hud._elements["ads"] as Control).global_position \
		+ (m.hud._elements["ads"] as Control).size / 2.0
	var fire_c: Vector2 = fire_b.global_position + fire_b.size / 2.0
	_touch(0, joy_c, true)
	_drag(0, joy_c + Vector2(0, -70), Vector2(0, -70))
	_touch(1, ads_c, true)
	await _wait(0.15)
	_touch(2, fire_c, true)
	await _wait(0.25)
	check("multi-touch move+ads+fire simultaneously",
		local.touch_move.y < -0.3 and local.touch_ads and local.touch_fire,
		"move=%s ads=%s fire=%s" % [local.touch_move,
			local.touch_ads, local.touch_fire])
	_touch(2, fire_c, false)
	_touch(1, ads_c, false)
	_touch(0, joy_c + Vector2(0, -70), false)
	await _wait(0.2)
	check("multi-touch release clears fire+move",
		not local.touch_fire and local.touch_move == Vector2.ZERO,
		"fire=%s move=%s" % [local.touch_fire, local.touch_move])
	local.touch_ads = false
	local.ads = false

	# ---------- 12. joystick deadzone rescale + sprint threshold ----
	GS.settings["joystick_deadzone"] = 0.12
	GS.settings["sprint_sensitivity"] = 1.0
	m.hud._joystick.value = Vector2(0, -0.13)
	await _wait(0.12)
	check("just past deadzone = slow creep, not a jump",
		local.touch_move.length() > 0.0
		and local.touch_move.length() < 0.05,
		"move=%s" % local.touch_move)
	m.hud._joystick.value = Vector2(0, -1.0)
	await _wait(0.12)
	check("full forward reaches sprint threshold",
		local.touch_move.y < -0.92, "move=%s" % local.touch_move)
	m.hud._joystick.value = Vector2.ZERO
	await _wait(0.12)

	# ---------- 13. scoreboard stats sync handler (absolute) -------
	m.net_stats_sync([[enemy.name, 9, 8, 7]])
	check("net_stats_sync applies absolute K/D/A",
		enemy.kills == 9 and enemy.deaths == 8 and enemy.assists == 7)

	_finish()
