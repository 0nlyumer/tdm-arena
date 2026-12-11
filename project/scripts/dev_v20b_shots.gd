extends Node
# v2.0 child-B screenshots + checks: countdown sweep/ring, GO, busy
# kill feed (structured entries), streak banners (first blood /
# double / triple / rampage), results win + lose, rematch button.
# 854x480, save restored. Run:
# xvfb-run tools/godot --path project res://scenes/dev_v20b_shots.tscn --resolution 854x480

const MatchScript := preload("res://scripts/match.gd")

var _outdir := "res://../screenshots"
var _fails := 0
var _show_lobby_called := false

func check(name: String, ok: bool, detail := "") -> void:
	if ok:
		print("[V20B] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V20B] FAIL ", name, " ", detail)

# main.gd stand-ins for match.rematch()/exit_to_lobby()
func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	pass

func show_lobby() -> void:
	_show_lobby_called = true

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join(fname)
	print("[SHOT] ", path, " err=", img.save_png(path), " size=", img.get_size())

func _ready() -> void:
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.match_target_score = 40
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(1.1)
	# countdown: spawn sweep camera + ring + number
	check("countdown active", m.countdown_active)
	check("intro sweep cam current",
		m._intro_cam != null and m._intro_cam.current)
	check("countdown ring visible", m.hud._countdown_ring.visible)
	await _shot("v20b-countdown.png")
	m._countdown_left = 0.01
	await _wait(0.4)
	check("player cam restored at GO",
		m.local_player.get_camera().current)
	m.hud.show_countdown("GO!", "")  # real GO hides in 0.8 s (<1 frame here)
	await _wait(0.4)
	await _shot("v20b-go.png")
	m.hud.show_countdown("", "")
	# freeze the world so staged UI shots stay clean
	for p in m.players:
		p.frozen = true
	m.local_player.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	await _wait(1.2)  # GO label hides, announce feed entry ages
	# busy kill feed: 4 structured entries + local killer/victim marks
	for c in m.hud._killfeed.get_children():
		if c.has_meta("feed_tween"):
			(c.get_meta("feed_tween") as Tween).kill()
		m.hud._killfeed.remove_child(c)
		c.queue_free()
	var me: String = m.local_player.pname
	m.hud.add_kill_entry(me, 0, "AR-4 Viper", "Viper", 1, true, true, false)
	m.hud.add_kill_entry("Cobra", 1, "K-98 Marksman", "Raptor", 0, false)
	m.hud.add_kill_entry("Jawan", 0, "Frag Grenade", "Baaz", 1, false)
	m.hud.add_kill_entry("Sher", 1, "DB-12 Twin", me, 0, false, false, true)
	await _wait(0.5)
	check("killfeed 4 entries", m.hud._killfeed.get_child_count() == 4,
		str(m.hud._killfeed.get_child_count()))
	await _shot("v20b-killfeed.png")
	# streak banners, each state (0.35 s audio-sync delay + pop)
	for spec in [["first_blood", "You drew first blood"],
			["double", "2 kills in a row"],
			["triple", "3 kills in a row"],
			["rampage", "5 kills in a row"]]:
		m.hud.show_streak_banner(spec[0], spec[1])
		await _wait(1.0)
		check("banner " + spec[0], m.hud._banner_panel.visible
			and m.hud._banner_panel.modulate.a > 0.9,
			m.hud._banner_title.text)
		await _shot("v20b-banner-" + spec[0].replace("_", "-") + ".png")
	# banner logic via match (streak chain + first blood + death reset)
	m.score = [0, 0]
	m._first_blood_done = false
	m._streak_count = 0
	m.score = [1, 0]
	m._note_kill_banner(true, me, 0, false)
	check("first blood sets streak 1", m._first_blood_done
		and m._streak_count == 1)
	m.score = [2, 0]
	m._note_kill_banner(true, me, 0, false)
	check("chain -> double", m._streak_count == 2
		and m.hud._banner_title.text == "DOUBLE KILL")
	# results WIN: local MVP
	for i in range(m.players.size()):
		var p = m.players[i]
		p.kills = 14 - i
		p.deaths = 5 + i
		p.assists = 3
		p.damage_dealt = 1600.0 - 140.0 * i
		p.shots_fired = 200
		p.shots_hit = 90 - 6 * i
	m.score = [40, 31]
	m.hud.show_results(m.results_data(0))
	await _wait(0.9)
	check("results win visible", m.hud._end_panel.visible
		and m.hud._end_dim.visible)
	check("rematch button visible (bots)", m.hud._rematch_btn.visible
		and m.can_rematch())
	await _shot("v20b-results-win.png")
	# results LOSE: enemy MVP
	for i in range(m.players.size()):
		var p = m.players[i]
		p.kills = (6 + i) if p.team == 0 else (16 - (i - 4))
		p.deaths = 9
		p.damage_dealt = 700.0 + 60.0 * i
	m.score = [31, 40]
	m.hud.show_results(m.results_data(1))
	await _wait(0.9)
	await _shot("v20b-results-lose.png")
	# rematch press routes through lobby (stub records the call)
	m.hud._rematch_btn.pressed.emit()
	await _wait(0.3)
	check("rematch -> show_lobby", _show_lobby_called)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V20B] DONE fails=", _fails)
	get_tree().quit(_fails)
