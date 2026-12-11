extends Node
# Dev harness (not part of the game): v1.7.0 child-B gameplay shots —
# hitmarker (white/kill-red), damage-direction arc, low-HP vignette,
# mid-match scoreboard, spawn-protection shield + timer pill.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v17b_shots.tscn --resolution 854x480
# Feedback timers are held open (_hit_t etc. pinned) because software
# rendering frames outlast the 0.28 s hitmarker. Restores save bytes.

const MatchScript := preload("res://scripts/match.gd")

var _outdir := "res://../screenshots"

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	seed(777)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["fpp"] = false
	GS.apply_graphics()
	await _run()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V17B-SHOTS] DONE")
	get_tree().quit(0)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join(name)
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())

func _run() -> void:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(3.8)  # countdown over
	var local: Player = m.local_player
	var enemy: Player = null
	var mate: Player = null
	var park := 0
	for p in m.players:
		if p.team != local.team and enemy == null:
			enemy = p
		elif p.team == local.team and p != local and mate == null:
			mate = p
		if p != local:
			p.frozen = true
			p.velocity = Vector3.ZERO
			var hx := -34.0 if p.team == 0 else 34.0
			p.global_position = Vector3(hx, 0.1, 5.6 - float(park % 4) * 1.5)
			park += 1
		p.invincible_until = 0.0
		p.health = 100.0
		p.alive = true
	# local in the west lane facing the warehouse (+X), enemy ahead
	local.global_position = Vector3(-17, 0.1, 0)
	local.velocity = Vector3.ZERO
	local.yaw = -PI / 2.0
	local.pitch = 0.0
	enemy.global_position = Vector3(-9, 0.1, 0)
	enemy.yaw = PI / 2.0
	await _wait(0.6)

	# 1) white hitmarker
	m.feedback.set_health_frac(1.0)
	m.feedback.show_hit(false, false)
	m.feedback._hit_t = 10.0
	await _shot("v17b-hitmarker.png")
	# 2) red kill hitmarker + ELIMINATED banner
	m.feedback.show_hit(false, true)
	m.feedback._hit_t = 10.0
	m.feedback.show_kill("ELIMINATED " + enemy.pname)
	m.feedback._kill_t = 10.0
	await _shot("v17b-kill.png")
	m.feedback._hit_t = 0.0
	m.feedback._kill_t = 0.0
	# 3) damage-direction arc, attacker to the RIGHT (+PI/2)
	m.feedback.show_damage(PI / 2.0)
	m.feedback._dmg_t = 10.0
	await _shot("v17b-damage-dir.png")
	m.feedback._dmg_t = 0.0
	# 4) low-HP vignette
	local.health = 12.0
	m.hud.set_health(12.0)
	m.feedback.set_health_frac(0.12)
	await _shot("v17b-lowhp.png")
	local.health = 100.0
	m.hud.set_health(100.0)
	m.feedback.set_health_frac(1.0)
	# 5) scoreboard with a lived-in K/D/A spread
	var kda := [[9, 4, 3], [7, 5, 2], [5, 6, 4], [3, 7, 1],
		[8, 5, 2], [6, 6, 3], [4, 8, 2], [2, 9, 1]]
	var i := 0
	for p in m.players:
		p.kills = kda[i][0]
		p.deaths = kda[i][1]
		p.assists = kda[i][2]
		i += 1
	m.score = [24, 21]
	m.hud.set_score(24, 21)
	m.hud.set_scoreboard_open(true)
	await _wait(0.3)
	await _shot("v17b-scoreboard.png")
	m.hud.set_scoreboard_open(false)
	# 6) spawn protection inside own hut: shield bubble on the teammate
	# ahead + timer pill for the local player (protection ends on
	# leaving the hut, so this is where it is actually seen)
	var hut: AABB = m.map_info["hut_bounds"][local.team]
	var c := hut.get_center()
	local.global_position = Vector3(c.x - 1.5, 0.1, 0)
	local.velocity = Vector3.ZERO
	local.yaw = -PI / 2.0  # face +X, toward hut exit / mate
	mate.global_position = Vector3(c.x + 2.2, 0.1, 0)
	mate.yaw = PI / 2.0
	var until := Time.get_ticks_msec() / 1000.0 + 4.2
	local.invincible_until = until
	mate.invincible_until = until
	await _wait(0.5)
	# re-pin after the hut-bounds sweep, then shoot promptly
	until = Time.get_ticks_msec() / 1000.0 + 4.2
	local.invincible_until = until
	mate.invincible_until = until
	await _shot("v17b-shield.png")
