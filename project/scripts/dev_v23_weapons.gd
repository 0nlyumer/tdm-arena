extends Node
# v2.3 child-A weapon-feel harness: measured recoil / ADS / spread
# tables (from the live Weapons data + feel math) + staged screenshots
# (hip, ADS, scope+breath, dynamic crosshair bloom, firing FX, impacts).
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v23_weapons.tscn --resolution 854x480

const MatchScript := preload("res://scripts/match.gd")
const GUNS := ["viper", "bear", "falcon", "wasp", "marksman",
	"longshot", "twin", "buzzsaw"]

var _fails := 0


func check(name: String, ok: bool, detail := "") -> void:
	if ok:
		print("[V23] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V23] FAIL ", name, " ", detail)


func start_match(_mode: String, _map: Node3D = null,
		_info: Dictionary = {}) -> void:
	pass


func show_lobby() -> void:
	pass


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots".path_join(fname)
	print("[SHOT] ", path, " err=", img.save_png(path),
		" size=", img.get_size())


func _tables() -> void:
	print("[V23] RECOIL 10-round burst (bolt/shotgun: per shot)")
	for id in GUNS:
		var d := Weapons.get_data(id)
		var n := 10 if bool(d["auto"]) else 1
		var climb := 0.0
		var drift := 0.0
		for i in range(n):
			var k := Weapons.recoil_kick(id, i)
			climb += k.y
			drift += k.x  # yaw -= kick.x, so +pattern = drift right
		var px := 240.0 / tan(deg_to_rad(float(d["zoom_fov"]) * 0.5))
		print("[V23]   %-9s %-7s climbADS=%5.2fdeg climbHip=%5.2fdeg "
			% [id, d["kind"],
				rad_to_deg(climb * Weapons.RECOIL_CONTROL_ADS),
				rad_to_deg(climb * Weapons.RECOIL_CONTROL_HIP)]
			+ "driftADS=%+.2fdeg pxADS480=%5.1f ads_t=%.2fs bloom/shot=%.3f"
			% [rad_to_deg(drift * Weapons.RECOIL_YAW_ADS),
				climb * Weapons.RECOIL_CONTROL_ADS * px,
				float(d["ads_time"]), float(d.get("bloom", 0.0))])
	print("[V23] SPREAD hit% torso 0.46x0.62 @15m (MC 20000, seed 7)")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for id in GUNS:
		var d := Weapons.get_data(id)
		if String(d["kind"]) in ["Sniper", "Shotgun"]:
			continue
		var cells := {}
		# label -> [base_spread, bloom, speed, ads, stance]
		var specs := {
			"hip_still": [d["spread"], 0.0, 0.0, false, "stand"],
			"hip_move": [d["spread"], 0.0, 4.7, false, "stand"],
			"hip_crouch": [d["spread"], 0.0, 0.0, false, "crouch"],
			"hip_prone": [d["spread"], 0.0, 0.0, false, "prone"],
			"hip_burst10": [d["spread"],
				minf(Weapons.BLOOM_CAP, float(d["bloom"]) * 10.0),
				0.0, false, "stand"],
			"ads_still": [d["ads_spread"], 0.0, 0.0, true, "stand"],
			"ads_move": [d["ads_spread"], 0.0, 2.35, true, "stand"],
			"ads_burst10": [d["ads_spread"],
				minf(Weapons.BLOOM_CAP, float(d["bloom"]) * 10.0),
				0.0, true, "stand"],
		}
		for label in specs:
			var sp: Array = specs[label]
			var eff := float(sp[0]) * Weapons.spread_mult_for(
				float(sp[1]), float(sp[2]), bool(sp[3]),
				String(sp[4]), false, 1.0)
			var hits := 0
			var total := 20000
			for i in range(total):
				if absf(rng.randf_range(-eff, eff)) <= 0.23 / 15.0 \
						and absf(rng.randf_range(-eff, eff)) \
						<= 0.31 / 15.0:
					hits += 1
			cells[label] = 100.0 * float(hits) / float(total)
		print("[V23]   %-9s hip still=%5.1f move=%5.1f crouch=%5.1f "
			% [id, cells["hip_still"], cells["hip_move"],
				cells["hip_crouch"]]
			+ "prone=%5.1f burst10=%5.1f | ads still=%5.1f move=%5.1f burst10=%5.1f"
			% [cells["hip_prone"], cells["hip_burst10"],
				cells["ads_still"], cells["ads_move"],
				cells["ads_burst10"]])


func _ready() -> void:
	get_tree().create_timer(150.0).timeout.connect(func() -> void:
		print("[V23] WATCHDOG quit")
		get_tree().quit(9))
	var fx_only := "--fx-only" in OS.get_cmdline_user_args()
	if not fx_only:
		_tables()
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aim_assist"] = false
	GS.match_target_score = 40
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
	me.frozen = false
	me.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	# stage: south lane, facing +X down the lane; one enemy bot 15 m out
	me.global_position = Vector3(-24.0, 0.1, 0.0)
	me.yaw = -PI / 2.0
	me.pitch = 0.0
	me.velocity = Vector3.ZERO
	var foe: Player = null
	for p in m.players:
		if p.team != me.team:
			foe = p
			break
	foe.global_position = Vector3(-9.0, 0.1, 0.0)
	foe.yaw = PI / 2.0
	await _wait(1.2)
	if fx_only:
		await _fx_shots(m, me)
		_restore(had_save, original)
		print("[V23] DONE fails=", _fails)
		get_tree().quit(_fails)
		return
	await _shot("v23-hip-viper.png")
	# dynamic crosshair: full bloom hip vs ADS still
	me._bloom = Weapons.BLOOM_CAP
	me._last_trigger_at = Time.get_ticks_msec() / 1000.0 + 60.0
	await _wait(0.5)
	print("[V23] crosshair gap bloom-hip=",
		m.hud._crosshair.gap, " spread_rad=", me.current_spread_rad())
	await _shot("v23-crosshair-bloom.png")
	me._bloom = 0.0
	me._last_trigger_at = -99.0
	# ADS timing live: viper then marksman scope
	me.touch_ads = true
	var frames := 0
	while me.ads_blend() < 0.99 and frames < 600:
		await get_tree().physics_frame
		frames += 1
	print("[V23] viper ADS-in game_s=", frames / 60.0,
		" blend=", me.ads_blend())
	await _wait(0.4)
	print("[V23] crosshair gap ads=", m.hud._crosshair.gap)
	await _shot("v23-ads-viper.png")
	me.touch_ads = false
	await _wait(0.5)
	me.switch_weapon("marksman")
	await _wait(1.2)
	me.touch_ads = true
	frames = 0
	while me.ads_blend() < 0.99 and frames < 900:
		await get_tree().physics_frame
		frames += 1
	print("[V23] marksman ADS-in game_s=", frames / 60.0,
		" scope_visible=", m.hud._scope.visible)
	me._breath_left = 1.4  # breath bar partly spent
	await _wait(0.5)
	await _shot("v23-scope-marksman.png")
	check("scope overlay on at full blend", m.hud._scope.visible)
	check("hip crosshair hidden scoped", not m.hud._crosshair.visible)
	# sway: sample camera pitch offset over ~2 s scoped
	var sway_min := 99.0
	var sway_max := -99.0
	for i in range(150):  # 2.5 game-seconds of breath cycle
		await get_tree().physics_frame
		sway_min = minf(sway_min, me._sway_pitch)
		sway_max = maxf(sway_max, me._sway_pitch)
	print("[V23] sway_pitch range rad=", sway_min, "..", sway_max)
	check("scoped sway moves aim", sway_max - sway_min > 0.001,
		str(sway_max - sway_min))
	me.touch_ads = false
	await _wait(0.6)
	await _fx_shots(m, me)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V23] DONE fails=", _fails)
	get_tree().quit(_fails)


func _restore(had_save: bool, original: PackedByteArray) -> void:
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))


func _fx_shots(m: Node, me: Player) -> void:
	# firing FX: slow time so flash/tracer survive to the screenshot
	me.switch_weapon("viper")
	await _wait(1.2)
	print("[V23] fx suppressed=", me.attach_fx().get("suppressed"),
		" muzzle=", me.muzzle_global(), " pos=", me.global_position)
	Engine.time_scale = 0.005
	me.try_shoot()
	m._spawn_tracer(me.muzzle_global(),
		Vector3(-9.0, 1.25, 2.5), me.team)
	FxEffects.muzzle_flash(m, me.muzzle_global(),
		Vector3(1, 0, 0.15).normalized())
	await RenderingServer.frame_post_draw
	await _shot("v23-firing.png")
	Engine.time_scale = 1.0
	# impact kinds staged on ground/wall in view
	Engine.time_scale = 0.005
	var base := Vector3(-17.5, 0.05, 0.0)
	FxEffects.impact(m, base + Vector3(0, 0, -1.2), Vector3.UP, "dirt")
	FxEffects.impact(m, base + Vector3(0, 0.9, 0.6),
		Vector3(-1, 0, 0), "metal")
	FxEffects.impact(m, base + Vector3(0, 0.5, 1.8),
		Vector3(-1, 0, 0), "concrete")
	FxEffects.impact(m, base + Vector3(0, 0, 2.8), Vector3.UP, "grass")
	await RenderingServer.frame_post_draw
	await _shot("v23-impacts.png")
	Engine.time_scale = 1.0
	# ADS firing: gun shouldered, flash/tracer clear of the body
	me.touch_ads = true
	var frames := 0
	while me.ads_blend() < 0.99 and frames < 600:
		await get_tree().physics_frame
		frames += 1
	print("[V23] fx ads muzzle=", me.muzzle_global())
	Engine.time_scale = 0.005
	me.try_shoot()
	m._spawn_tracer(me.muzzle_global(),
		Vector3(-9.0, 1.25, 2.5), me.team)
	FxEffects.muzzle_flash(m, me.muzzle_global(),
		Vector3(1, 0, 0.15).normalized())
	await RenderingServer.frame_post_draw
	await _shot("v23-firing-ads.png")
	Engine.time_scale = 1.0
	me.touch_ads = false
