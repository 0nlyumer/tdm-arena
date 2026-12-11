extends Node
# v1.7.0 child-B gameplay QA: hit feedback, damage direction, grenade
# falloff + wall occlusion, scoreboard, spawn-protection pill.
# Run: tools/godot --headless --path project res://tests/v17b_test.tscn
# Exit code = failures. Prints [V17B] PASS/FAIL lines + summary.

const MatchScript := preload("res://scripts/match.gd")

var _fails := 0
var _checks := 0

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V17B] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V17B] FAIL ", name, " ", detail)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _ready() -> void:
	_run()

func _run() -> void:
	GS.match_target_score = 40
	GS.settings["hitmarker"] = true  # v2.8: isolate from save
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
	var enemy2: Player = null
	for p in m.players:
		if p != local:
			p.set_physics_process(false)
		if p.team != local.team and enemy == null:
			enemy = p
		elif p.team != local.team and enemy2 == null:
			enemy2 = p
		p.invincible_until = 0.0
		p.health = 100.0
		p.alive = true
	# park everyone else far away so blasts only touch the test pair
	for p in m.players:
		if p != local and p != enemy and p != enemy2:
			p.global_position = Vector3(38, 0.1, 22)
	local.global_position = Vector3(-24, 0.1, 18)
	local.yaw = 0.0  # facing -Z; +X is to the right
	await _wait(0.2)

	# --- damage direction: attacker on the RIGHT must arc right (+PI/2)
	enemy.global_position = local.global_position + Vector3(5, 0, 0)
	m._apply_damage(local, 10.0, enemy, "viper", false)
	var ang: float = m.feedback._dmg_angle
	check("damage arc attacker-right", absf(ang - PI / 2.0) < 0.05,
		"angle=%.3f want=%.3f" % [ang, PI / 2.0])
	# attacker behind -> arc bottom (angle ~PI)
	enemy.global_position = local.global_position + Vector3(0, 0, 5)
	m._apply_damage(local, 10.0, enemy, "viper", false)
	ang = m.feedback._dmg_angle
	check("damage arc attacker-behind", absf(absf(ang) - PI) < 0.05,
		"angle=%.3f" % ang)
	# attacker ahead -> arc top (angle ~0)
	enemy.global_position = local.global_position + Vector3(0, 0, -5)
	m._apply_damage(local, 10.0, enemy, "viper", false)
	ang = m.feedback._dmg_angle
	check("damage arc attacker-ahead", absf(ang) < 0.05, "angle=%.3f" % ang)

	# --- low-HP vignette state
	local.health = 20.0
	m.feedback.set_health_frac(0.20)
	check("low-hp vignette armed", m.feedback._health_frac < 0.35,
		"frac=%.2f" % m.feedback._health_frac)
	local.health = 100.0
	m.feedback.set_health_frac(1.0)

	# --- hitmarker white on hit, red on kill + kill banner
	enemy.health = 100.0
	enemy.alive = true
	m._apply_damage(enemy, 30.0, local, "viper", false)
	check("hitmarker on hit (not kill)",
		m.feedback._hit_t > 0.0 and not m.feedback._hit_kill)
	m._apply_damage(enemy, 200.0, local, "viper", false)
	check("hitmarker red on kill + banner",
		m.feedback._hit_kill and m.feedback._kill_t > 0.0
		and m.feedback._kill_text.contains("ELIMINATED"),
		m.feedback._kill_text)
	check("kill-confirm clip exists", Sfx.NAMES.has("kill_confirm")
		and ResourceLoader.exists("res://assets/audio/kill_confirm.wav"))
	await _wait(0.1)

	# --- grenade falloff bands (open ground, explosion at origin-ish)
	# revive enemy, keep local far away
	var blast := Vector3(-6, 0.1, 6.5)
	for spec in [[2.0, 100.0], [6.0, 40.0], [9.5, 5.0]]:
		enemy.alive = true
		enemy.health = 200.0
		enemy.invincible_until = 0.0
		enemy.stance = "stand"
		enemy.global_position = blast + Vector3(float(spec[0]), 0, 0)
		await _wait(0.1)
		m._explode(blast, local)
		var dealt := 200.0 - enemy.health
		check("grenade falloff %.1fm" % float(spec[0]),
			dealt >= float(spec[1]) and dealt <= 135.0,
			"dealt=%.1f" % dealt)
	# beyond max radius: nothing
	enemy.alive = true
	enemy.health = 200.0
	enemy.global_position = blast + Vector3(11.0, 0, 0)
	await _wait(0.1)
	m._explode(blast, local)
	check("grenade no damage at 11m", enemy.health == 200.0,
		"hp=%.1f" % enemy.health)

	# --- wall occlusion: indoor container at (0,0,-3.2), 2.6 m tall.
	# Enemy behind it (z=-6), blast in front (z=0): ~6 m, must be blocked.
	enemy.alive = true
	enemy.health = 200.0
	enemy.stance = "stand"
	enemy.global_position = Vector3(0, 0.1, -6.0)
	local.global_position = Vector3(30, 0.1, 18)
	await _wait(0.1)
	m._explode(Vector3(0, 0.1, 0), local)
	check("grenade blocked by container", enemy.health == 200.0,
		"hp=%.1f" % enemy.health)
	# same distance, no container between (shifted x clear of it): damage
	enemy.global_position = Vector3(5.5, 0.1, -5.0)
	await _wait(0.1)
	m._explode(Vector3(5.5, 0.1, 1.0), local)
	check("grenade open at same 6m hurts", enemy.health < 200.0,
		"hp=%.1f" % enemy.health)
	# prone behind the container: still fully blocked
	enemy.alive = true
	enemy.health = 200.0
	enemy.stance = "prone"
	enemy.global_position = Vector3(0, 0.1, -6.0)
	await _wait(0.1)
	m._explode(Vector3(0, 0.1, 0), local)
	check("grenade blocked for prone behind container",
		enemy.health == 200.0, "hp=%.1f" % enemy.health)
	enemy.stance = "stand"

	# --- scoreboard: builds both teams with K/D/A rows
	local.kills = 7
	local.deaths = 3
	local.assists = 2
	enemy.kills = 5
	m.hud.set_scoreboard_open(true)
	await _wait(0.15)
	var sb = m.hud._scoreboard
	check("scoreboard visible", sb != null and sb.visible)
	var texts: Array = []
	for l in sb.find_children("*", "Label", true, false):
		texts.append((l as Label).text)
	check("scoreboard has both teams + K/D/A",
		texts.has("BLUE TEAM") and texts.has("RED TEAM")
		and texts.count("K") >= 2 and texts.count("D") >= 2
		and texts.count("A") >= 2, str(texts.size()) + " labels")
	var has_local := false
	for t in texts:
		if String(t).contains("(you)"):
			has_local = true
	check("scoreboard marks local player", has_local)
	m.hud.set_scoreboard_open(false)
	check("scoreboard closes", not sb.visible)

	# --- spawn-protection pill follows invincibility timer
	local.alive = true
	# inside own hut (protection ends on leaving it, match.gd hut check)
	var hut: AABB = m.map_info["hut_bounds"][local.team]
	local.global_position = hut.get_center() + Vector3(0, -1.4, 0)
	local.invincible_until = Time.get_ticks_msec() / 1000.0 + 3.2
	await _wait(0.15)
	check("shield pill visible while protected",
		m.hud._shield_pill.visible
		and m.hud._shield_label.text.contains("SPAWN PROTECTION"),
		m.hud._shield_label.text)
	local.invincible_until = 0.0
	await _wait(0.15)
	check("shield pill hides when protection ends",
		not m.hud._shield_pill.visible)

	print("[V17B] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)
