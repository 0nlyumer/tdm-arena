extends Node
# v3.1 harness (child A): slide + reload timings/anims + damage/heal.
# Run: tools/godot --headless --path project res://tests/v31_test.tscn
# Shots: xvfb-run tools/godot --path project --resolution 854x480 \
#   res://tests/v31_test.tscn -- --shotdir=<abs dir>
# Exit code = failures. Save backed up/restored byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")

var _fails := 0
var _checks := 0
var _had_save := false
var _orig_save := PackedByteArray()
var _orig_settings := {}
var _shotdir := ""

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V31] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V31] FAIL ", name, " ", detail)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	if _shotdir == "":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _shotdir + "/v31-" + name + ".png"
	print("[V31] SHOT ", path, " err=", img.save_png(path),
		" size=", img.get_size())

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shotdir="):
			_shotdir = a.trim_prefix("--shotdir=")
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
	print("[V31] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _pure_checks() -> void:
	# ---- reload timings: tactical < empty, ext slower, QD -30% ----
	for wid in Weapons.DATA:
		if String(Weapons.DATA[wid]["kind"]) == "Melee":
			continue  # v3.9 melee: no reload/mag attachments
		var tac := Weapons.reload_time(wid, {}, 3)
		var emp := Weapons.reload_time(wid, {}, 0)
		var ext := Weapons.reload_time(wid, {"mag": "extended"}, 3)
		var qd := Weapons.reload_time(wid, {"mag": "quickdraw"}, 3)
		var eqd := Weapons.reload_time(wid, {"mag": "ext_quickdraw"}, 3)
		print("[V31] RELOAD ", wid, " tac=", tac, " empty=", emp,
			" ext=", ext, " qd=", snappedf(qd, 0.01),
			" ext_qd=", snappedf(eqd, 0.01))
		# crossbow: single bolt, empty == tactical is correct
		check(wid + " empty slower than tactical",
			emp > tac or wid == "crossbow")
		check(wid + " extended mag slower (+0.30)",
			absf(ext - tac - 0.30) < 0.001)
		# v3.9 attachments: quickdraw alone -45%, ext-quickdraw -30%
		check(wid + " quickdraw -45%",
			absf(qd - tac * 0.55) < 0.001)
		check(wid + " ext-quickdraw -30%",
			absf(eqd - tac * 0.70) < 0.001)
	check("shotgun 1 shell left = 2.0s",
		absf(Weapons.reload_time("twin", {}, 1) - 2.0) < 0.001)
	check("shotgun empty = 3.0s",
		absf(Weapons.reload_time("twin", {}, 0) - 3.0) < 0.001)
	check("chamber +1 AR tactical",
		Weapons.reload_capacity("viper", {}, 5) == 41)
	check("no chamber bonus empty",
		Weapons.reload_capacity("viper", {}, 0) == 40)
	check("no chamber bonus sniper/shotgun/LMG",
		Weapons.reload_capacity("marksman", {}, 2) == 5
		and Weapons.reload_capacity("twin", {}, 1) == 2
		and Weapons.reload_capacity("buzzsaw", {}, 9) == 100)
	check("sniper extended mag 5->7",
		Weapons.mag_size("marksman", {"mag": "extended"}) == 7)
	# ---- damage table (Lv2 helmet+vest, close range) ----
	var expect := {
		"viper": [2, 4, 5, 5], "bear": [2, 4, 4, 4],
		"falcon": [2, 4, 5, 5], "wasp": [4, 6, 7, 5],
		"marksman": [1, 2, 2, 3], "longshot": [1, 1, 1, 1],
		"twin": [5, 7, 8, 7], "buzzsaw": [2, 4, 4, 4],
		"ridge": [1, 2, 2, 2], "kite": [2, 3, 4, 3],
		"hornet": [4, 6, 7, 4], "pistol": [3, 5, 6, 4],
		"pump": [6, 7, 8, 8], "crossbow": [1, 2, 2, 2],
		"pan": [2, 3, 3, 2], "machete": [2, 3, 4, 2],
		"crowbar": [2, 3, 3, 2], "sickle": [3, 3, 4, 3]}
	for wid in Weapons.DATA:
		var row: Array = []
		for zone in ["head", "torso", "lower", "limbs"]:
			row.append(Weapons.shots_to_kill(wid, zone))
		print("[V31] DMG ", wid,
			" head=", snappedf(Weapons.damage_for(wid, "head", 0), 0.1),
			" chest=", snappedf(Weapons.damage_for(wid, "torso", 0), 0.1),
			" lower=", snappedf(Weapons.damage_for(wid, "lower", 0), 0.1),
			" limbs=", snappedf(Weapons.damage_for(wid, "limbs", 0), 0.1),
			" STK=", row)
		if expect.has(wid):
			check(wid + " STK table", row == expect[wid], str(row))
		else:
			print("[V31] STK-NEW ", wid, " ", row)  # fill expect above
	check("Kar98 chest Lv2 = 67.7 (bolt torso coeff)",
		absf(Weapons.damage_for("marksman", "torso", 0) - 67.7) < 0.15)
	check("Kar98 head Lv3 survives (88.9)",
		Weapons.damage_for("marksman", "head", 0, 3, 3) < 100.0)
	# ---- regen exact: 5s delay, 10 HP/s, gauge drains 1:1 ----
	var r1: Array = Weapons.regen_step(50.0, 50.0, 104.9, 100.0, 1.0)
	check("regen blocked inside 5s delay", float(r1[0]) == 50.0)
	var r2: Array = Weapons.regen_step(50.0, 50.0, 106.0, 100.0, 1.0)
	check("regen 10 HP/s + gauge -10",
		float(r2[0]) == 60.0 and float(r2[1]) == 40.0, str(r2))
	var r3: Array = Weapons.regen_step(95.0, 3.0, 106.0, 100.0, 1.0)
	check("regen capped by gauge", float(r3[0]) == 98.0
		and float(r3[1]) == 0.0, str(r3))
	var r4: Array = Weapons.regen_step(99.0, 50.0, 106.0, 100.0, 1.0)
	check("regen capped at 100 HP", float(r4[0]) == 100.0)

func _run() -> void:
	_pure_checks()
	GS.match_target_score = 40
	GS.settings["fpp"] = false
	for wid in ["viper", "twin", "marksman"]:
		GS.set_attachment(wid, "mag", "standard")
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
	var bot: Player = null
	for p in m.players:
		if p != local:
			if bot == null and p.mode == "bot":
				bot = p
			p.set_physics_process(false)
			p.visible = false
			p.global_position = Vector3(38, 0.1, 22)
	local.global_position = Vector3(-24, 0.1, 18)
	local.yaw = -PI / 2.0  # face +X, open lane for the slide
	local.pitch = 0.0
	local.velocity = Vector3.ZERO
	local._switch_until = 0.0
	local._reload_until = 0.0
	local._shoot_cooldown = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _wait(0.3)
	check("HUD slide button exists", m.hud._elements.has("slide"))
	# ---- slide: sprint + crouch press ----
	local.velocity = Vector3(6.2, 0, 0)
	local.press_crouch()
	check("sprint+crouch starts slide", local.sliding)
	check("slide stance crouch (low capsule)", local.stance == "crouch")
	check("slide dust emitting",
		local._slide_dust != null and local._slide_dust.emitting)
	await _wait(0.18)
	var spd := Vector2(local.velocity.x, local.velocity.z).length()
	check("slide burst speed > sprint", spd > 6.2, "spd=" + str(spd))
	await _shot("slide")
	# fire while sliding (PUBG: shooting stays free)
	var shots0: int = local.shots_fired
	local.touch_fire = true
	await _wait(0.22)
	local.touch_fire = false
	check("fire while sliding", local.shots_fired > shots0,
		"%d->%d" % [shots0, local.shots_fired])
	# jump cancels slide, momentum kept
	if not local.sliding:  # hold expired: re-slide for the cancel check
		local._slide_cd_until = 0.0
		local.stance = "stand"
		local._apply_stance()
		local.velocity = Vector3(6.2, 0, 0)
		local.press_slide()
	local.press_jump()
	await _wait(0.45)
	check("jump cancels slide", not local.sliding)
	check("slide cooldown active", local.slide_cooldown_left() > 0.0,
		"cd=" + str(local.slide_cooldown_left()) + " sliding=" + str(local.sliding))
	local.release_slide()
	local.release_crouch()
	await _wait(0.7)  # land + cooldown mostly over
	# cooldown blocks instant re-slide
	local.velocity = Vector3(6.2, 0, 0)
	local.stance = "stand"
	local._apply_stance()
	var blocked: bool = not local.try_slide()
	check("cooldown blocks re-slide (or already expired)",
		blocked or local.slide_cooldown_left() == 0.0)
	if local.sliding:
		local._end_slide(false)
	# ---- bot slide ----
	if bot:
		bot.global_position = Vector3(-18, 0.1, 18)
		bot.yaw = -PI / 2.0
		bot.velocity = Vector3(5.8, 0, 0)
		bot.stance = "stand"
		bot._apply_stance()
		var bc: int = bot.slide_count
		var ok: bool = bot.try_slide(Vector3(1, 0, 0))
		check("bot can slide", ok and bot.slide_count == bc + 1)
		bot._end_slide(false)
	# ---- reload live: tactical chamber +1, prop visible ----
	local.global_position = Vector3(-24, 0.1, 18)
	local.velocity = Vector3.ZERO
	local.stance = "stand"
	local._apply_stance()
	local.switch_weapon("viper")
	local._switch_until = 0.0
	local.ammo["viper"] = 5
	local.start_reload()
	check("reload started tactical", local.is_reloading())
	await _wait(1.15)  # phase ~0.55: new mag travelling to well
	check("reload prop visible mid-reload",
		local._reload_prop != null and local._reload_prop.visible,
		"reloading=" + str(local.is_reloading()) + " ammo="
		+ str(local.ammo["viper"]) + " phase="
		+ str((Time.get_ticks_msec() / 1000.0 - local._reload_started)
		/ maxf(0.1, local._reload_until - local._reload_started)))
	await _shot("reload-mag")
	await _wait(1.3)
	check("tactical reload refills mag+1 chamber",
		int(local.ammo["viper"]) == 41, "ammo=" + str(local.ammo["viper"]))
	check("reload prop hidden after", not local._reload_prop.visible)
	# empty reload takes longer (duration check, then cancel)
	local.ammo["viper"] = 0
	local.start_reload()
	var left := local._reload_until - Time.get_ticks_msec() / 1000.0
	check("empty reload duration 2.75s", absf(left - 2.75) < 0.15,
		"left=" + str(left))
	local.cancel_reload()
	check("cancel reload keeps ammo", int(local.ammo["viper"]) == 0)
	# shotgun shell prop + sniper round prop screenshots
	local.switch_weapon("twin")
	local._switch_until = 0.0
	local.ammo["twin"] = 0
	local.start_reload()
	await _wait(1.2)
	await _shot("reload-shell")
	local.cancel_reload()
	local.switch_weapon("marksman")
	local._switch_until = 0.0
	local.ammo["marksman"] = 2
	local.start_reload()
	await _wait(1.6)
	await _shot("reload-bolt")
	local.cancel_reload()
	# ---- regen live: gauge drain + kill top-up ----
	local.health = 50.0
	local.boost_gauge = 50.0
	local.last_damage_time = Time.get_ticks_msec() / 1000.0 - 6.0
	await _wait(1.0)
	check("live regen ~10 HP in 1s", local.health > 58.0
		and local.health < 63.0, "hp=" + str(local.health))
	check("live gauge drained", local.boost_gauge < 44.0,
		"gauge=" + str(local.boost_gauge))
	local.kills += 1
	await _wait(0.2)
	check("kill tops gauge +50 (cap 100)", local.boost_gauge > 85.0,
		"gauge=" + str(local.boost_gauge))
	await _shot("hud-slide-btn")
	# ---- proof shots: bot side-on slide + front reload (prop/hand) ----
	if bot:
		local.global_position = Vector3(-24, 0.1, 18)
		local.yaw = -PI / 2.0
		local.pitch = 0.0
		local.velocity = Vector3.ZERO
		bot.visible = true
		bot.frozen = true
		bot.set_physics_process(true)
		bot.global_position = Vector3(-19.5, 0.1, 18)
		bot.yaw = 0.0
		bot.stance = "stand"
		bot._apply_stance()
		bot.velocity = Vector3(0, 0, -6.2)
		bot._slide_cd_until = 0.0
		bot.try_slide(Vector3(0, 0, -1))
		await _wait(0.25)
		await _shot("slide-side")
		bot._end_slide(false)
		bot.stance = "stand"
		bot._apply_stance()
		bot.yaw = PI / 2.0  # face the camera
		bot.switch_weapon("viper")
		bot._switch_until = 0.0
		bot.ammo["viper"] = 5
		bot.start_reload()
		await _wait(1.15)
		await _shot("reload-front")
		bot.cancel_reload()
	_finish()
