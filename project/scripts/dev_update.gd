extends Node
# Dev harness (excluded from export): proves the content-update flow against
# a local test server. Phases via user args:
#   --phase=download  offer -> download bar shot -> cancel -> resume ->
#                     verify -> restart popup shot -> Later
#   --phase=boot      fresh process: content_boot must auto-mount the pack,
#                     marker text must read UPDATED (shot)
#   --phase=badsha    manifest with wrong SHA-256 must be rejected
#   --phase=progress  drip download; screenshots + label checks at
#                     ~10/50/90% (values must visibly change)
#   --server=http://127.0.0.1:PORT  --outdir=/abs/path

const UpdaterScript := preload("res://scripts/updater.gd")

var _phase := "download"
var _server := "http://127.0.0.1:8931"
var _outdir := "/tmp"
var _fails := 0
var _marker_label: Label
var _updater: CanvasLayer


func _check(name: String, ok: bool) -> void:
	print("[UPDTEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1


func _marker() -> String:
	var f := FileAccess.open("res://update_marker.txt", FileAccess.READ)
	var t := f.get_as_text().strip_edges() if f else "<missing>"
	if f:
		f.close()
	return t


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--phase="):
			_phase = a.trim_prefix("--phase=")
		elif a.begins_with("--server="):
			_server = a.trim_prefix("--server=")
		elif a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := Label.new()
	title.text = "TDM ARENA"
	title.add_theme_font_size_override("font_size", 72)
	title.position = Vector2(120, 110)
	add_child(title)
	_marker_label = Label.new()
	_marker_label.add_theme_font_size_override("font_size", 34)
	_marker_label.add_theme_color_override("font_color", Color(0.98, 0.55, 0.15))
	_marker_label.position = Vector2(120, 230)
	_marker_label.size = Vector2(1680, 160)
	_marker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_marker_label)
	_refresh_marker()
	print("[UPDTEST] phase=", _phase, " marker='", _marker(),
		"' contentVersion=", Engine.get_meta("tdm_content_version", -1))
	match _phase:
		"download":
			_run_download(false)
		"badsha":
			_run_download(true)
		"boot":
			_run_boot()
		"progress":
			_run_progress()


func _refresh_marker() -> void:
	_marker_label.text = "Content: %s\n(contentVersion=%d)" % [
		_marker(), int(Engine.get_meta("tdm_content_version", -1))]


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_outdir + "/" + name)
	print("[UPDTEST] shot ", name, " ", img.get_width(), "x", img.get_height())


func _wait_state(want: String, timeout_s: float) -> bool:
	var t := 0.0
	while _updater.state != want and t < timeout_s:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return _updater.state == want


func _press(btn_name: String) -> bool:
	var b := _updater.find_child(btn_name, true, false) as Button
	if b == null:
		return false
	b.pressed.emit()
	return true


func _run_download(bad_sha: bool) -> void:
	_check("starts on BASE content", _marker().begins_with("BASE"))
	_updater = CanvasLayer.new()
	_updater.set_script(UpdaterScript)
	_updater.layer = 50
	_updater.test_mode = true
	_updater.version_url = _server + ("/version_bad.json" if bad_sha else "/version.json")
	add_child(_updater)
	_check("update offered", await _wait_state("offered", 10.0))
	await _shot("update-offer.png")
	_check("press Download", _press("BtnPrimary"))
	if bad_sha:
		_check("bad SHA rejected -> failed state", await _wait_state("failed", 30.0))
		_check("no active.json after bad SHA",
			not FileAccess.file_exists("user://updates/active.json"))
		await _shot("update-badsha-rejected.png")
		_finish()
		return
	# Wait for visible progress, screenshot the PUBG-style bar mid-download.
	var t := 0.0
	while _updater.download_fraction < 0.30 and t < 20.0:
		await get_tree().create_timer(0.05).timeout
		t += 0.05
	_check("progress reached 30%% (frac=%.2f)" % _updater.download_fraction,
		_updater.download_fraction >= 0.30)
	await _shot("update-download-bar.png")
	_check("press Cancel", _press("BtnSecondary"))
	_check("cancelled state", await _wait_state("cancelled", 10.0))
	var part := "user://updates/content_v1.pck.part"
	var part_size := 0
	if FileAccess.file_exists(part):
		var f := FileAccess.open(part, FileAccess.READ)
		part_size = f.get_length()
		f.close()
	_check("partial kept for resume (%d bytes)" % part_size, part_size > 100000)
	_check("press Retry (resume)", _press("BtnPrimary"))
	_check("restart popup after verify", await _wait_state("restart", 40.0))
	await _shot("update-restart-popup.png")
	_check("active.json written", FileAccess.file_exists("user://updates/active.json"))
	_check("pack file saved", FileAccess.file_exists("user://updates/content_v1.pck"))
	_check("still BASE until restart", _marker().begins_with("BASE"))
	_check("press Later", _press("BtnSecondary"))
	_finish()


func _run_progress() -> void:
	_updater = CanvasLayer.new()
	_updater.set_script(UpdaterScript)
	_updater.layer = 50
	_updater.test_mode = true
	_updater.version_url = _server + "/version.json"
	add_child(_updater)
	_check("update offered", await _wait_state("offered", 10.0))
	_check("updater layer forced to 100", _updater.layer == 100)
	_check("press Download", _press("BtnPrimary"))
	var seen_pct: Array[String] = []
	for target in [0.10, 0.50, 0.90]:
		var t := 0.0
		while _updater.download_fraction < target and t < 60.0:
			await get_tree().create_timer(0.05).timeout
			t += 0.05
		_check("reached %d%% (frac=%.3f)" % [int(target * 100), _updater.download_fraction],
			_updater.download_fraction >= target)
		var pct: String = _updater._bar_pct.text
		var status: String = _updater._status.text
		var speed: String = _updater._speed_label.text
		print("[UPDTEST] at ", int(target * 100), "%: pct='", pct,
			"' status='", status, "' speed='", speed,
			"' fill_w=", _updater._bar_fill.size.x,
			" track_w=", _updater._bar_bg.size.x)
		_check("pct label 1-decimal at %d%% ('%s')" % [int(target * 100), pct],
			pct.ends_with("%") and pct.contains("."))
		_check("status shows MB/total at %d%% ('%s')" % [int(target * 100), status],
			status.contains("MB /"))
		_check("speed+ETA shown at %d%% ('%s')" % [int(target * 100), speed],
			speed.contains("/s") and speed.contains("left"))
		_check("bar fill >0 at %d%%" % int(target * 100),
			_updater._bar_fill.size.x > 10.0)
		seen_pct.append(pct)
		await _shot("update-progress-%d.png" % int(target * 100))
	_check("pct values changed across shots %s" % str(seen_pct),
		seen_pct[0] != seen_pct[1] and seen_pct[1] != seen_pct[2])
	_check("restart popup after verify", await _wait_state("restart", 60.0))
	_finish()


func _run_boot() -> void:
	await get_tree().create_timer(0.5).timeout
	_refresh_marker()
	_check("boot auto-mounted pack: marker UPDATED", _marker().begins_with("UPDATED"))
	_check("contentVersion meta == 1",
		int(Engine.get_meta("tdm_content_version", -1)) == 1)
	await _shot("update-after-restart.png")
	_finish()


func _finish() -> void:
	print("[UPDTEST] DONE phase=", _phase, " fails=", _fails)
	get_tree().quit(1 if _fails > 0 else 0)
