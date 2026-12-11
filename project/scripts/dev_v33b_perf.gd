extends Node
# Dev harness (not part of the game): v3.3.0 child-B phone-feel audit.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v33b_perf.tscn --resolution 854x480 -- --mode=views
# views:       draws/prims/objects, 5 tiers x 4 views (overview/lane/
#              interior/spawn), 8-player bots match, own camera.
#              Balanced screenshots -> screenshots/v33b-<view>.png
# firstlaunch: defaults assertions + tutorial/updater screenshots
#              (1280x720) + watchdog unit-feed verification.

const MatchScript := preload("res://scripts/match.gd")
const LobbyScript := preload("res://scripts/lobby.gd")
const UpdaterScript := preload("res://scripts/updater.gd")

var _mode := "views"
var _fails := 0

const VIEWS := [
	["overview", Vector3(0, 34, 38), Vector3(0, 0, 0), 55.0],
	["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
	["interior", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6), 58.0],
	["spawn", Vector3(-34.5, 2.0, 0), Vector3(0, 1.6, 0), 58.0],
]
const TIERS := ["Smooth", "Balanced", "HD", "HDR", "Ultra HD"]

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	match _mode:
		"firstlaunch":
			await _firstlaunch()
		_:
			await _views()
	print("[V33B] DONE mode=", _mode, " fails=", _fails)
	get_tree().quit(1 if _fails > 0 else 0)

func _check(name: String, ok: bool) -> void:
	print("[V33B] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _set_tier(tier: String) -> void:
	GS.settings["graphics_tier"] = tier
	GS.apply_graphics()
	EnvironmentSetup.apply_current(self)

func _views() -> void:
	_set_tier("Balanced")
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	# Wait out the countdown: the intro sweep re-asserts its own
	# camera every frame (match.gd _update_intro), which silently
	# invalidated the v2.0 harness views.
	var guard := 0
	while m.countdown_active and guard < 60:
		await _wait(0.5)
		guard += 1
	await _wait(0.5)
	# Freeze gameplay so tiers are measured on identical poses
	# (bots otherwise wander between sequential tier passes).
	m.set_process(false)
	m.set_physics_process(false)
	for p in m.players:
		p.set_process(false)
		p.set_physics_process(false)
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	_check("harness cam active", get_viewport().get_camera_3d() == cam)
	for tier in TIERS:
		_set_tier(tier)
		for v in VIEWS:
			cam.current = true
			cam.fov = v[3]
			cam.position = v[1]
			cam.look_at(v[2], Vector3.UP)
			await _wait(0.25)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var draws := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var prims := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			var objs := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			print("[V33B] tier=", tier, " view=", v[0], " draws=", draws,
				" prims=", prims, " objects=", objs)
			if tier == "Balanced":
				var img := get_viewport().get_texture().get_image()
				img.save_png("res://../screenshots/v33b-%s.png" % v[0])

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://../screenshots/" + name)
	print("[V33B] shot ", name, " ", img.get_size())

func _firstlaunch() -> void:
	# Defaults as shipped in game_state.gd (fresh-install values; the
	# local save may override, so assert against a re-read of the
	# script defaults via a throwaway instance is overkill — assert
	# the live keys exist and the phone-sane ones are in range).
	_check("tier key present", GS.settings.has("graphics_tier"))
	_check("look_mode default halves",
		String(GS.settings.get("look_mode", "pubg_halves")) == "pubg_halves")
	_check("tutorial_seen key present", GS.settings.has("tutorial_seen"))
	_check("fps_cap sane", int(GS.settings.get("fps_cap", 0)) in [30, 60, 90, 120])
	_check("sens_tpp sane", float(GS.settings.get("sens_tpp", 0)) >= 0.5
		and float(GS.settings.get("sens_tpp", 0)) <= 2.0)
	print("[V33B] defaults tier=", GS.settings.get("graphics_tier"),
		" fps=", GS.settings.get("fps_cap"),
		" sens_tpp=", GS.settings.get("sens_tpp"),
		" reddot=", GS.settings.get("sens_reddot"),
		" look=", GS.settings.get("look_mode"),
		" aa=", GS.settings.get("aa"),
		" style=", GS.settings.get("style"))

	# Tutorial overlay forced visible over lobby.
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(0.6)
	lobby._tutorial.visible = true
	await _wait(0.3)
	await _shot("v33b-tutorial.png")
	lobby._tutorial.visible = false

	# Updater popup forced (network request cancelled immediately).
	var updater := CanvasLayer.new()
	updater.set_script(UpdaterScript)
	updater.layer = 50
	add_child(updater)
	if updater._http:
		updater._http.cancel_request()
	updater._remote = {"versionName": "9.9.9", "versionCode": 999,
		"apkUrl": "https://github.com/0nlyumer/tdm-arena/releases/download/v9.9.9/TDM-Arena.apk",
		"notes": "Test popup (forced by dev harness)."}
	updater._show_popup()
	await _wait(0.3)
	await _shot("v33b-updater.png")
	updater.queue_free()
	lobby.queue_free()
	await _wait(0.2)

	# Watchdog unit-feed: HD + sustained 50 ms frames must cap tier
	# down step by step; a manual tier change must clear the cap;
	# a deliberate 30 fps cap must not trigger at 33 ms frames.
	var env := EnvironmentSetup.new()
	add_child(env)
	env.build()
	GS.settings["graphics_tier"] = "HD"
	GS.settings["fps_cap"] = 60
	for i in range(500):  # 25 s of 50 ms frames
		env._watchdog(0.05)
	_check("watchdog caps HD->Balanced", env._auto_tier_cap == 1)
	for i in range(700):  # +35 s: past 25 s cooldown + 5 s slow
		env._watchdog(0.05)
	_check("watchdog caps ->Smooth", env._auto_tier_cap == 0)
	GS.settings["graphics_tier"] = "Balanced"  # manual change
	env._watchdog(0.016)
	_check("manual tier clears cap", env._auto_tier_cap == 99)
	# 30 fps cap: 33 ms frames are the cap working, not a slow tier.
	env._watch_age = 100.0
	env._last_drop_age = -999.0
	GS.settings["fps_cap"] = 30
	for i in range(400):
		env._watchdog(0.033)
	_check("30fps cap no false drop", env._auto_tier_cap == 99)
	GS.settings["fps_cap"] = 60
	env.queue_free()
