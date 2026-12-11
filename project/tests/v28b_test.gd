extends Node
# v2.8.0 child-B: weapon feel (10-round burst pattern, ADS times,
# spread stance table), sensitivity aim curve, ui_kit emote icon.
# Run: tools/godot --headless --path project res://tests/v28b_test.tscn
# Shot: xvfb-run tools/godot --resolution 854x480 --path project \
#   res://tests/v28b_test.tscn -- --shot=<abs>.png  (HUD editor)
# Exit code = failures. Prints [V28B] lines; tables are the report data.

const UiKit := preload("res://scripts/ui_kit.gd")
const MatchScript := preload("res://scripts/match.gd")
const HudEditorScript := preload("res://scripts/hud_editor.gd")

var _fails := 0
var _checks := 0

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V28B] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V28B] FAIL ", name, " ", detail)

func _ready() -> void:
	var shot := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot = a.trim_prefix("--shot=")
	_run_weapons()
	_run_spread()
	_run_sensitivity()
	_run_emote_icon()
	if shot != "":
		await _shot_editor(shot)
	print("[V28B] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _run_weapons() -> void:
	print("[V28B] gun | pitch10deg yawNet yawRange | ads_s | hipCone adsCone deg | bloom10")
	var pitch := {}
	for id in Weapons.LOADOUT + ["buzzsaw"]:
		var d := Weapons.get_data(id)
		var b := Weapons.burst_pattern(id, 10, true)
		pitch[id] = float(b["pitch_deg"])
		print("[V28B] %s %s | %.2f %+.2f %+.2f..%+.2f | %.2f | %.2f %.2f | %.2f" % [
			id, d["kind"], b["pitch_deg"], b["yaw_net_deg"],
			b["yaw_min_deg"], b["yaw_max_deg"], float(d["ads_time"]),
			rad_to_deg(float(d["spread"])), rad_to_deg(float(d["ads_spread"])),
			minf(Weapons.BLOOM_CAP, float(d["bloom"]) * 10.0)])
	# class climb ordering over a 10-round ADS burst
	check("climb SMG<AR", pitch["wasp"] < pitch["viper"])
	check("climb Viper<Falcon<Bear", pitch["viper"] < pitch["falcon"]
		and pitch["falcon"] < pitch["bear"])
	check("climb LMG between Falcon and Bear",
		pitch["falcon"] < pitch["buzzsaw"] and pitch["buzzsaw"] < pitch["bear"])
	check("AK pitch10 sane 7..11deg", pitch["bear"] > 7.0 and pitch["bear"] < 11.0,
		"%.2f" % pitch["bear"])
	check("SMG pitch10 tight <3.5deg", pitch["wasp"] < 3.5, "%.2f" % pitch["wasp"])
	# learnable drift: no gun's 10-round yaw envelope exceeds 2deg,
	# and patterns are phase drift (sign changes <=2), not jitter
	for id in ["viper", "bear", "falcon", "wasp", "buzzsaw"]:
		var b := Weapons.burst_pattern(id, 10, true)
		var width := float(b["yaw_max_deg"]) - float(b["yaw_min_deg"])
		check("yaw envelope %s <=2deg" % id, width <= 2.0, "%.2f" % width)
		var pat: Array = Weapons.get_data(id)["pattern"]
		var changes := 0
		for i in range(1, pat.size()):
			if signf(float(pat[i])) != signf(float(pat[i - 1])) \
					and float(pat[i]) != 0.0 and float(pat[i - 1]) != 0.0:
				changes += 1
		check("pattern %s phase drift (sign changes<=2)" % id, changes <= 2,
			"changes=%d" % changes)
	# ADS time ordering per class
	var ads := {}
	for id in Weapons.LOADOUT + ["buzzsaw"]:
		ads[id] = float(Weapons.get_data(id)["ads_time"])
	check("ADS SMG fastest", ads["wasp"] < ads["twin"] and ads["wasp"] < ads["viper"])
	check("ADS shotgun < AR", ads["twin"] < ads["viper"])
	check("ADS ARs 0.20..0.28", ads["viper"] >= 0.20 and ads["bear"] <= 0.28)
	check("ADS LMG > AR, snipers slowest",
		ads["buzzsaw"] > ads["bear"] and ads["marksman"] > ads["buzzsaw"]
		and ads["longshot"] > ads["marksman"])
	# bloom: 10 rounds must visibly widen every auto gun, capped
	for id in ["viper", "bear", "falcon", "wasp", "buzzsaw"]:
		var bl := minf(Weapons.BLOOM_CAP,
			float(Weapons.get_data(id)["bloom"]) * 10.0)
		check("bloom10 %s 0.4..cap" % id, bl >= 0.4 and bl <= Weapons.BLOOM_CAP,
			"%.2f" % bl)

func _run_spread() -> void:
	# stance x movement table (mult over base cone, no bloom, no laser)
	print("[V28B] spread mult: stance | hip still | hip sprint | ads still | ads walk | air hip")
	var rows := {}
	for stance in ["stand", "crouch", "prone"]:
		var hip_still := Weapons.spread_mult_for(0.0, 0.0, false, stance, false, 1.0)
		var hip_sprint := Weapons.spread_mult_for(0.0, 6.2, false, stance, false, 1.0)
		var ads_still := Weapons.spread_mult_for(0.0, 0.0, true, stance, false, 1.0)
		var ads_walk := Weapons.spread_mult_for(0.0, 2.35, true, stance, false, 1.0)
		var air := Weapons.spread_mult_for(0.0, 0.0, false, stance, true, 1.0)
		rows[stance] = [hip_still, hip_sprint, ads_still, ads_walk, air]
		print("[V28B] %s | %.2f | %.2f | %.2f | %.2f | %.2f" % [stance,
			hip_still, hip_sprint, ads_still, ads_walk, air])
	check("stance prone<crouch<stand hip",
		rows["prone"][0] < rows["crouch"][0] and rows["crouch"][0] < rows["stand"][0])
	check("stance prone<crouch<stand ads",
		rows["prone"][2] < rows["crouch"][2] and rows["crouch"][2] < rows["stand"][2])
	check("movement widens hip more than ads",
		rows["stand"][1] - rows["stand"][0] > rows["stand"][3] - rows["stand"][2])
	check("airborne wild >=2x", rows["stand"][4] >= 2.0, "%.2f" % rows["stand"][4])
	check("laser helps hip only",
		Weapons.spread_mult_for(0.0, 0.0, false, "stand", false, 0.72) < 1.0
		and Weapons.spread_mult_for(0.0, 0.0, true, "stand", false, 0.72) == 1.0)

func _run_sensitivity() -> void:
	print("[V28B] aim curve touch knee25: px -> mult")
	var prev := 0.0
	var mono := true
	for px in [1.0, 2.0, 5.0, 10.0, 15.0, 25.0, 40.0, 80.0, 160.0]:
		var m: float = MatchScript.aim_curve_mult(px, 25.0)
		print("[V28B] touch %dpx %.3f" % [int(px), m])
		if m < prev:
			mono = false
		prev = m
	check("curve monotonic", mono)
	check("fine aim 2px slow 0.55..0.75",
		MatchScript.aim_curve_mult(2.0, 25.0) > 0.55
		and MatchScript.aim_curve_mult(2.0, 25.0) < 0.75,
		"%.3f" % MatchScript.aim_curve_mult(2.0, 25.0))
	check("normal drag 15px = 1.0 (sliders keep meaning)",
		absf(MatchScript.aim_curve_mult(15.0, 25.0) - 1.0) < 0.01)
	check("flick 80px fast >=1.35",
		MatchScript.aim_curve_mult(80.0, 25.0) >= 1.35,
		"%.3f" % MatchScript.aim_curve_mult(80.0, 25.0))
	check("flick/fine ratio >=2",
		MatchScript.aim_curve_mult(80.0, 25.0)
			/ MatchScript.aim_curve_mult(2.0, 25.0) >= 2.0)
	check("mouse curve: 1px fine < 10px flick",
		MatchScript.aim_curve_mult(1.0, 12.0) < 0.75
		and MatchScript.aim_curve_mult(10.0, 12.0) > 1.0,
		"%.3f %.3f" % [MatchScript.aim_curve_mult(1.0, 12.0),
			MatchScript.aim_curve_mult(10.0, 12.0)])
	# settings sliders exist with sane defaults (persist covered by QA ui)
	for key in ["sens_tpp", "sens_reddot", "sens_2x", "sens_4x", "sens_8x",
			"gyro_sens", "sprint_sensitivity"]:
		check("setting %s present" % key, GS.settings.has(key)
			and float(GS.settings[key]) > 0.0, str(GS.settings.get(key)))
	check("scope sens decreases with zoom",
		float(GS.settings["sens_reddot"]) > float(GS.settings["sens_2x"])
		and float(GS.settings["sens_2x"]) > float(GS.settings["sens_4x"])
		and float(GS.settings["sens_4x"]) > float(GS.settings["sens_8x"]))

func _run_emote_icon() -> void:
	check("ui_kit maps emote element",
		String(UiKit.ICON_FOR_ELEMENT.get("emote", "")) == "emote")
	var ic: Control = UiKit.make_icon("emote")
	check("make_icon emote id", String(ic.get("icon_id")) == "emote")
	var b := UiKit.hud_icon_button("emote")
	check("editor proxy button has emote icon child",
		b.get_child_count() >= 1
		and String(b.get_child(0).get("icon_id")) == "emote")
	b.free()
	ic.free()

func _shot_editor(path: String) -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var editor := Control.new()
	editor.set_script(HudEditorScript)
	layer.add_child(editor)
	editor.open()
	# select emote so its proxy is highlighted in the shot
	if editor.has_method("_select"):
		editor.call("_select", "emote")
	for i in range(20):
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(path)
	print("[V28B] shot ", path, " err=", err, " size=", img.get_size())
	check("editor screenshot saved", err == OK)
