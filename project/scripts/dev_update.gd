extends Node
# Dev harness (excluded from export): proves the content-update flow
# against a local drip server (project/tools_src/update_drip_server.py).
# Child BC: purane blocking flow se AX background flow par update --
# Download ke baad screen azad (pill), bara card pill tap par, Cancel
# par pending saaf + .part resume, complete par countdown, Later par
# restart_wait pill, bad SHA par auto fresh re-download phir failed.
# Phases via user args:
#   --phase=makepack  test pack banao (--outpack=/abs/x.pck): marker
#                     UPDATED + padding, taake drip par waqt lage
#   --phase=clean     user://updates saaf (agla process BASE se shuru)
#   --phase=download  offer -> Download -> pill (screen azad) -> pill
#                     tap bara card -> Play -> pill -> Cancel ->
#                     cancelled card -> Download resume -> countdown
#                     -> Later -> restart_wait pill -> pill tap ->
#                     Restart Now (hook)
#   --phase=boot      fresh process: content_boot pack mount kare,
#                     marker UPDATED + contentVersion meta check
#   --phase=badsha    galat SHA: auto fresh re-download (2) ke baad
#                     failed pill, active.json kabhi nahi
#   --phase=progress  drip download, bara card khula: ~10/50/90% par
#                     label checks + shots, phir countdown -> hook
#   --server=http://127.0.0.1:PORT  --outdir=/abs/path
#   --expect-version=N (boot, default 8)  --pack-name=content_v8.pck
#
# Runner tartib (server --dir mein version.json + version_bad.json +
# pack; manifest contentVersion baked se oopar, minApk <= baked):
#   makepack -> clean -> download -> boot -> clean -> badsha
#   -> clean -> progress -> clean

const UpdaterScript := preload("res://scripts/updater.gd")

var _phase := "download"
var _server := "http://127.0.0.1:8943"
var _outdir := "/tmp"
var _outpack := ""
var _expect_version := 8
var _pack_name := "content_v8.pck"
var _fails := 0
var _marker_label: Label
var _updater: CanvasLayer
var _restart_fired := false
var _saw_retry_wait := false


func _process(_delta: float) -> void:
	if _updater and _updater.state == "retry_wait":
		_saw_retry_wait = true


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
		elif a.begins_with("--outpack="):
			_outpack = a.trim_prefix("--outpack=")
		elif a.begins_with("--expect-version="):
			_expect_version = int(a.trim_prefix("--expect-version="))
		elif a.begins_with("--pack-name="):
			_pack_name = a.trim_prefix("--pack-name=")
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
	_marker_label.add_theme_color_override("font_color",
		Color(0.98, 0.55, 0.15))
	_marker_label.position = Vector2(120, 230)
	_marker_label.size = Vector2(1680, 160)
	_marker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_marker_label)
	_refresh_marker()
	print("[UPDTEST] phase=", _phase, " marker='", _marker(),
		"' contentVersion=", Engine.get_meta("tdm_content_version", -1))
	match _phase:
		"makepack":
			_run_makepack()
		"clean":
			_run_clean()
		"download":
			_run_download(false)
		"badsha":
			_run_download(true)
		"boot":
			_run_boot()
		"progress":
			_run_progress()
		_:
			_check("known phase " + _phase, false)
			_finish()


func _refresh_marker() -> void:
	_marker_label.text = "Content: %s\n(contentVersion=%d)" % [
		_marker(), int(Engine.get_meta("tdm_content_version", -1))]


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_outdir + "/" + name)
	print("[UPDTEST] shot ", name, " ", img.get_width(), "x",
		img.get_height())


func _wait_state(want: String, timeout_s: float) -> bool:
	var t := 0.0
	while _updater.state != want and t < timeout_s:
		if _updater.state == "retry_wait":
			_saw_retry_wait = true
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return _updater.state == want


func _wait_frac(target: float, timeout_s: float) -> bool:
	var t := 0.0
	while _updater.download_fraction < target and t < timeout_s:
		await get_tree().create_timer(0.05).timeout
		t += 0.05
	return _updater.download_fraction >= target


func _press(btn_name: String) -> bool:
	var b := _updater.find_child(btn_name, true, false) as Button
	if b == null or not b.visible:
		return false
	b.pressed.emit()
	return true


func _pill_visible() -> bool:
	var p := _updater.find_child("UpdatePill", true, false) as Control
	return p != null and p.visible


func _pill_text() -> String:
	var l := _updater.find_child("PillLabel", true, false) as Label
	return l.text if l else ""


func _make_updater(bad_sha: bool) -> void:
	_updater = CanvasLayer.new()
	_updater.set_script(UpdaterScript)
	_updater.layer = 50
	_updater.test_mode = true
	_updater.version_url = _server + ("/version_bad.json" if bad_sha
		else "/version.json")
	_updater.retry_base_s = 1.0  # harness: backoff chhota, flow wohi
	_updater.restart_hook = func(): _restart_fired = true
	add_child(_updater)


func _run_makepack() -> void:
	_check("outpack diya gaya", _outpack != "")
	if _outpack == "":
		_finish()
		return
	var mf := FileAccess.open("user://bc_marker.txt", FileAccess.WRITE)
	mf.store_string("UPDATED CONTENT v%d - test pack\n" % _expect_version)
	mf.close()
	var pf := FileAccess.open("user://bc_pad.bin", FileAccess.WRITE)
	var pad := PackedByteArray()
	pad.resize(1048576)
	for i in range(4):
		pf.store_buffer(pad)  # ~4 MB: drip par pill/countdown nazar aaye
	pf.close()
	var packer := PCKPacker.new()
	_check("pck_start", packer.pck_start(_outpack) == OK)
	_check("marker add", packer.add_file("res://update_marker.txt",
		ProjectSettings.globalize_path("user://bc_marker.txt")) == OK)
	_check("pad add", packer.add_file("res://bc_pad.bin",
		ProjectSettings.globalize_path("user://bc_pad.bin")) == OK)
	_check("pck flush", packer.flush() == OK)
	_finish()


func _run_clean() -> void:
	var dir := DirAccess.open("user://updates")
	if dir:
		for f in dir.get_files():
			DirAccess.remove_absolute(
				ProjectSettings.globalize_path("user://updates/" + f))
	_check("updates dir saaf",
		not FileAccess.file_exists("user://updates/active.json")
		and not FileAccess.file_exists("user://updates/pending.json"))
	_finish()


func _run_download(bad_sha: bool) -> void:
	_check("starts on BASE content", _marker().begins_with("BASE"))
	_make_updater(bad_sha)
	_check("update offered", await _wait_state("offered", 15.0))
	_check("updater layer forced to 100", _updater.layer == 100)
	await _shot("update-offer.png")
	_check("press Download", _press("BtnPrimary"))
	await get_tree().create_timer(0.5).timeout
	# AX flow: screen azad, sirf pill; pending consent save.
	_check("background download (state=%s)" % _updater.state,
		_updater.state in ["downloading", "retry_wait"])
	_check("pill visible, overlay band (screen azad)",
		_pill_visible() and _updater._overlay == null)
	_check("pending.json saved",
		FileAccess.file_exists("user://updates/pending.json"))
	if bad_sha:
		# Galat SHA: file phenk kar khud fresh download (2 dafa), phir
		# failed -- Retry dabana nahi padta, active pack kabhi nahi.
		_check("bad SHA -> failed state (auto retries ke baad)",
			await _wait_state("failed", 120.0))
		_check("retry_wait dekha (auto fresh re-download)",
			_saw_retry_wait)
		_check("no active.json after bad SHA",
			not FileAccess.file_exists("user://updates/active.json"))
		_check("pending cleared after terminal fail",
			not FileAccess.file_exists("user://updates/pending.json"))
		_check("failed pill visible ('%s')" % _pill_text(),
			_pill_visible() and _pill_text().contains("FAILED"))
		await _shot("update-badsha-failed-pill.png")
		_check("pill tap -> failed card", _press("PillTap"))
		await get_tree().create_timer(0.4).timeout
		_check("failed card open", _updater._overlay != null)
		_check("press Close", _press("BtnSecondary"))
		await get_tree().create_timer(0.3).timeout
		_check("close -> idle, pill band",
			_updater.state == "idle" and not _pill_visible())
		_finish()
		return
	var reached25 := await _wait_frac(0.25, 30.0)
	_check("progress reached 25%% (frac=%.2f)"
		% _updater.download_fraction, reached25)
	_check("pill label % dikhata hai ('%s')" % _pill_text(),
		_pill_text().contains("%"))
	await _shot("update-pill-background.png")
	_check("pill tap -> bara card", _press("PillTap"))
	await get_tree().create_timer(0.4).timeout
	_check("bara card open, pill chhupa",
		_updater._overlay != null and not _pill_visible())
	await _shot("update-download-bar.png")
	_check("press Play (minimise)", _press("BtnPrimary"))
	await get_tree().create_timer(0.3).timeout
	_check("wapas pill, download jaari",
		_pill_visible() and _updater._overlay == null
		and _updater.state in ["downloading", "retry_wait"])
	_check("pill tap dobara", _press("PillTap"))
	await get_tree().create_timer(0.4).timeout
	_check("press Cancel", _press("BtnSecondary"))
	_check("cancelled state", await _wait_state("cancelled", 15.0))
	_check("pending cleared on explicit cancel",
		not FileAccess.file_exists("user://updates/pending.json"))
	var part := "user://updates/" + _pack_name + ".part"
	var part_size := 0
	if FileAccess.file_exists(part):
		var f := FileAccess.open(part, FileAccess.READ)
		part_size = f.get_length()
		f.close()
	_check("partial kept for resume (%d bytes)" % part_size,
		part_size > 100000)
	await _shot("update-cancelled-card.png")
	_check("press Download (resume)", _press("BtnPrimary"))
	# Lobby (match nahi): complete par countdown khud.
	_check("countdown state after verify",
		await _wait_state("restart", 60.0))
	_check("countdown label numeric ('%s')" % _updater._count_label.text,
		_updater._count_label != null
		and _updater._count_label.text.is_valid_int())
	_check("countdown_left 0..8 (%.1f)" % _updater._countdown_left,
		_updater._countdown_left > 0.0
		and _updater._countdown_left <= 8.0)
	await _shot("update-countdown.png")
	_check("active.json written",
		FileAccess.file_exists("user://updates/active.json"))
	_check("pack file saved",
		FileAccess.file_exists("user://updates/" + _pack_name))
	_check("pending cleared after verify",
		not FileAccess.file_exists("user://updates/pending.json"))
	_check("still BASE until restart", _marker().begins_with("BASE"))
	_check("press Later", _press("BtnSecondary"))
	await get_tree().create_timer(0.3).timeout
	_check("Later -> restart_wait pill",
		_updater.state == "restart_wait" and _pill_visible()
		and _updater._overlay == null)
	await _shot("update-ready-pill.png")
	_check("pill tap -> restart card", _press("PillTap"))
	await get_tree().create_timer(0.4).timeout
	_check("restart card open", _updater._overlay != null)
	_check("press Restart Now", _press("BtnPrimary"))
	await get_tree().create_timer(0.3).timeout
	_check("restart hook fired", _restart_fired)
	_finish()


func _run_progress() -> void:
	_make_updater(false)
	_check("update offered", await _wait_state("offered", 15.0))
	_check("updater layer forced to 100", _updater.layer == 100)
	_check("press Download", _press("BtnPrimary"))
	await get_tree().create_timer(0.5).timeout
	_check("pill visible (background)", _pill_visible()
		and _updater._overlay == null)
	_check("pill tap -> bara card", _press("PillTap"))
	await get_tree().create_timer(0.4).timeout
	_check("bara card open", _updater._overlay != null)
	var seen_pct: Array[String] = []
	for target in [0.10, 0.50, 0.90]:
		var reached := await _wait_frac(target, 60.0)
		_check("reached %d%% (frac=%.3f)"
			% [int(target * 100), _updater.download_fraction], reached)
		var pct: String = _updater._bar_pct.text
		var status: String = _updater._status.text
		var speed: String = _updater._speed_label.text
		print("[UPDTEST] at ", int(target * 100), "%: pct='", pct,
			"' status='", status, "' speed='", speed,
			"' fill_w=", _updater._bar_fill.size.x,
			" track_w=", _updater._bar_bg.size.x)
		_check("pct label 1-decimal at %d%% ('%s')"
			% [int(target * 100), pct],
			pct.ends_with("%") and pct.contains("."))
		_check("status shows MB/total at %d%% ('%s')"
			% [int(target * 100), status], status.contains("MB /"))
		_check("speed+ETA shown at %d%% ('%s')"
			% [int(target * 100), speed],
			speed.contains("/s") and speed.contains("left"))
		_check("bar fill >0 at %d%%" % int(target * 100),
			_updater._bar_fill.size.x > 10.0)
		seen_pct.append(pct)
		await _shot("update-progress-%d.png" % int(target * 100))
	_check("pct values changed across shots %s" % str(seen_pct),
		seen_pct[0] != seen_pct[1] and seen_pct[1] != seen_pct[2])
	# Complete: card band, countdown khud (match nahi chal raha).
	_check("countdown after verify", await _wait_state("restart", 60.0))
	_check("countdown label numeric ('%s')" % _updater._count_label.text,
		_updater._count_label != null
		and _updater._count_label.text.is_valid_int())
	await _shot("update-progress-countdown.png")
	_check("press Restart Now", _press("BtnPrimary"))
	await get_tree().create_timer(0.3).timeout
	_check("restart hook fired", _restart_fired)
	_finish()


func _run_boot() -> void:
	await get_tree().create_timer(0.5).timeout
	_refresh_marker()
	_check("boot auto-mounted pack: marker UPDATED",
		_marker().begins_with("UPDATED"))
	_check("contentVersion meta == %d" % _expect_version,
		int(Engine.get_meta("tdm_content_version", -1))
		== _expect_version)
	await _shot("update-after-restart.png")
	_finish()


func _finish() -> void:
	print("[UPDTEST] DONE phase=", _phase, " fails=", _fails)
	get_tree().quit(1 if _fails > 0 else 0)
