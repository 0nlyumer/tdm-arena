extends Node
# v1.9.0 child-B audio QA: explicit distance curve (dB at 10/30/60 m,
# monotonic, no jump at the 34 m distant swap), clip bank completeness
# (87 clips), lobby-music loop seam. Headless-safe: no playback needed.
# Run: tools/godot --headless --path project res://tests/v19_test.tscn
# Exit code = failures.

var _fails := 0
var _checks := 0

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V19] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V19] FAIL ", name, " ", detail)

func _ready() -> void:
	# ---- distance table (the numbers the report quotes) ----
	for sound in ["shot_ar", "shot_distant_ar", "shot_sniper",
			"explosion", "footstep_concrete1", "prone_crawl", "bark_contact"]:
		print("[V19DB] ", sound,
			" 10m=", snappedf(Sfx.distance_db(sound, 10.0), 0.1),
			" 30m=", snappedf(Sfx.distance_db(sound, 30.0), 0.1),
			" 60m=", snappedf(Sfx.distance_db(sound, 60.0), 0.1),
			" max=", Sfx.max_audible_m(sound), "m")
	# near shot sane falloff
	check("shot 10m", absf(Sfx.distance_db("shot_ar", 10.0) + 4.8) < 0.2)
	check("shot 30m", absf(Sfx.distance_db("shot_ar", 30.0) + 12.5) < 0.2)
	# swap continuity: distant at 34m is 2-4 dB under near at 34m,
	# never louder (the old unit_size jump made it louder)
	var near34 := Sfx.distance_db("shot_ar", 34.0)
	var far34 := Sfx.distance_db("shot_distant_ar", 34.0)
	check("swap no jump up", far34 < near34 and near34 - far34 < 4.0,
		"near=%.1f far=%.1f" % [near34, far34])
	check("distant 60m audible not loud",
		Sfx.distance_db("shot_distant_ar", 60.0) > -24.0
		and Sfx.distance_db("shot_distant_ar", 60.0) < -16.0)
	check("explosion 60m", absf(Sfx.distance_db("explosion", 60.0) + 11.4) < 0.3)
	check("footstep 10m", absf(Sfx.distance_db("footstep_dirt1", 10.0) + 8.9) < 0.2)
	check("footstep 20m quiet",
		Sfx.distance_db("footstep_dirt1", 20.0) < -13.0)
	check("footstep cutoff 34m", Sfx.max_audible_m("footstep_dirt1") == 34.0)
	# monotonic for every kind
	for sound in ["shot_ar", "shot_distant_heavy", "explosion",
			"footstep_metal1", "prone_crawl", "land"]:
		var mono := true
		var prev := 1.0
		for d in [1.0, 3.0, 5.0, 10.0, 20.0, 34.0, 55.0, 90.0]:
			var v := Sfx.distance_db(sound, d)
			if v > prev + 0.001:
				mono = false
			prev = v
		check("monotonic " + sound, mono)
	# ---- clip bank: every NAMES entry has a file, count is 87 ----
	check("clip count 87", Sfx.NAMES.size() == 87, str(Sfx.NAMES.size()))
	var missing := []
	for n in Sfx.NAMES:
		if not ResourceLoader.exists("res://assets/audio/" + n + ".wav"):
			missing.append(n)
	check("all clips on disk", missing.is_empty(), str(missing))
	for n in ["vault_grunt", "land_hard", "scope_breath", "first_blood",
			"streak_double", "streak_triple", "streak_rampage",
			"shot_sniper"]:
		check("wired clip " + n, n in Sfx.NAMES)
	# ---- lobby loop seam: exact-zero ends, 16 s, no silence gap ----
	var s := load("res://assets/audio/lobby_music.wav") as AudioStreamWAV
	check("lobby loads", s != null)
	if s:
		check("lobby 16s", absf(s.get_length() - 16.0) < 0.05,
			str(snappedf(s.get_length(), 0.01)))
		var data := s.data
		var first := data.decode_s16(0)
		var last := data.decode_s16(data.size() - 2)
		check("lobby seam zero", first == 0 and last == 0,
			"first=%d last=%d" % [first, last])
	print("[V19] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)
