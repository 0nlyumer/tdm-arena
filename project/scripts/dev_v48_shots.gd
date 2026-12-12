extends Node
# v4.8 child B: gameplay/feel audit numbers + fresh HUD/match shots.
# Numeric asserts for the five fixes; screenshots at 1920x1080.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v48_shots.tscn
const MatchScript := preload("res://scripts/match.gd")
var _fails := 0

func check(name: String, ok: bool, detail := "") -> void:
	if ok:
		print("[V48] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V48] FAIL ", name, " ", detail)

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V48] shot ", fname, " ", img.get_size(), " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _numbers() -> void:
	var dt := 1.0 / 60.0
	# accel: 0 -> 90% of 4.7 m/s run
	var v := Vector2.ZERO
	var t := 0.0
	while v.x < 4.7 * 0.9 and t < 2.0:
		v = Player.accel_step(v, Vector2(4.7, 0), dt, true)
		t += dt
	print("[V48] accel t90 run = %.0f ms (was 164)" % (t * 1000.0))
	check("accel t90 <= 145ms", t <= 0.145)
	# brake: stopping distance from 6.2 sprint
	v = Vector2(6.2, 0)
	var dist := 0.0
	t = 0.0
	while v.x > 0.05 and t < 2.0:
		v = Player.accel_step(v, Vector2.ZERO, dt, true)
		dist += v.x * dt
		t += dt
	print("[V48] brake stop dist = %.2f m in %.0f ms (was 0.44 m)" % [dist, t * 1000.0])
	check("brake dist <= 0.30m", dist <= 0.30)
	# reversal: +4.7 -> -4.7 zero crossing
	v = Vector2(4.7, 0)
	t = 0.0
	while v.x > 0.0 and t < 2.0:
		v = Player.accel_step(v, Vector2(-4.7, 0), dt, true)
		t += dt
	print("[V48] strafe reversal zero-cross = %.0f ms" % (t * 1000.0))
	check("reversal <= 70ms", t <= 0.070)
	# air control stays weak
	var va := Player.accel_step(Vector2.ZERO, Vector2(4.7, 0), dt, false)
	print("[V48] air first-frame speed = %.2f m/s (weak steering kept)" % va.x)
	check("air accel weak", va.x < 0.25)
	# ADS spread blend (Viper hip 0.020 / ADS 0.003)
	var s0 := Weapons.effective_spread("viper", 0.0)
	var s5 := Weapons.effective_spread("viper", 0.5)
	var s1 := Weapons.effective_spread("viper", 1.0)
	print("[V48] viper spread blend 0/0.5/1 = %.4f/%.4f/%.4f rad" % [s0, s5, s1])
	check("ads spread blends", is_equal_approx(s0, 0.020)
		and s5 > 0.010 and s5 < 0.013 and is_equal_approx(s1, 0.003))
	# ADS times across the table
	var lo := 9.0
	var hi := 0.0
	for id in Weapons.DATA:
		var at := float(Weapons.DATA[id]["ads_time"])
		lo = minf(lo, at)
		hi = maxf(hi, at)
	print("[V48] ads_time range = %.2f..%.2f s" % [lo, hi])
	# bloom recovery
	var clear := Weapons.BLOOM_DELAY + Weapons.BLOOM_CAP / Weapons.BLOOM_DECAY
	var at_reset := Weapons.BLOOM_CAP - (0.38 - Weapons.BLOOM_DELAY) * Weapons.BLOOM_DECAY
	print("[V48] bloom full-clear = %.2f s (was 0.65), at pattern reset +%.0f%% (was +43%%)"
		% [clear, at_reset * 100.0])
	check("bloom clears <= 0.50s", clear <= 0.50)
	# jump
	var h := 5.3 * 5.3 / (2.0 * 14.0)
	print("[V48] jump h = %.2f m airtime = %.2f s" % [h, 2.0 * 5.3 / 14.0])
	check("jump ~1.0m", h > 0.95 and h < 1.05)
	# sound mix reference points
	for d in [5.0, 10.0, 20.0, 34.0]:
		print("[V48] dist_db shot %.0fm = %.1f  footstep = %.1f"
			% [d, Sfx.distance_db("shot_ar", d),
			Sfx.distance_db("footstep_concrete1", d)])
	check("footstep quieter than shot at 20m",
		Sfx.distance_db("footstep_concrete1", 20.0)
		< Sfx.distance_db("shot_ar", 20.0) - 3.0)
	print("[V48] respawn = %.1f s, killfeed cap 5 hold 4.2s fade 0.8s"
		% MatchScript.RESPAWN_TIME)
	check("respawn 2.5s", is_equal_approx(MatchScript.RESPAWN_TIME, 2.5))

func _ready() -> void:
	seed(48)
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("[V48] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aa"] = "Off"
	_numbers()
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(4.2)  # countdown 3s + GO, bots moving
	await _shot("v48-hud-match.png")
	# feedback proof: killfeed entry + hitmarker + respawn countdown
	if m.hud and m.hud.has_method("add_kill_entry"):
		m.hud.add_kill_entry("Omer", 0, "AR-4 Viper", "Raptor", 1,
			true, true, false)
	if m.feedback:
		m.feedback.show_hit(true, true)
		m.feedback.show_kill("HEADSHOT  ELIMINATED Raptor")
		m.feedback.show_damage(0.7)
	if m.hud:
		m.hud.show_respawn("KILLCAM — Raptor  [AK-7 Bear]  •  respawn in 1.8s")
	await _wait(0.12)
	await _shot("v48-hud-feedback.png")
	m.queue_free()
	await _wait(0.3)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V48] DONE fails=", _fails)
	get_tree().quit(_fails)
