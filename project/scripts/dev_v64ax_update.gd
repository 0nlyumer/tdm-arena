extends Node
# Dev harness (excluded from export), child AX: background download +
# auto-resume + restart countdown, against a local drip server that
# drops the first connection mid-download (see UPDATE-BACKGROUND-AX.md).
#   --phase=bg      offer -> Download -> pill (game unblocked) -> pill
#                   tap big card -> Play -> server drop -> AUTO retry +
#                   Range resume -> complete in "match" -> restart_wait
#                   pill -> lobby -> 8s countdown shots -> restart hook
#   --phase=resume  pending.json + .part pre-seeded (app-kill sim):
#                   updater must auto-resume with NO offer/tap, finish,
#                   countdown, restart hook
#   --server=http://127.0.0.1:PORT  --outdir=/abs/path

const UpdaterScript := preload("res://scripts/updater.gd")

var _phase := "bg"
var _server := "http://127.0.0.1:8941"
var _outdir := "/tmp"
var _fails := 0
var _updater: CanvasLayer
var _play_count := 0
var _play_label: Label
var _restart_fired := false
var _saw_retry_wait := false


func _process(_delta: float) -> void:
	if _updater and _updater.state == "retry_wait":
		_saw_retry_wait = true


func _check(name: String, ok: bool) -> void:
	print("[AXTEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--phase="):
			_phase = a.trim_prefix("--phase=")
		elif a.begins_with("--server="):
			_server = a.trim_prefix("--server=")
		elif a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	# Fake "game" behind the updater: lobby-ish screen with a PLAY
	# button that must stay usable while the download runs.
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.09, 0.13)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := Label.new()
	title.text = "TDM ARENA — LOBBY (game chal raha hai)"
	title.add_theme_font_size_override("font_size", 54)
	title.position = Vector2(140, 300)
	add_child(title)
	_play_label = Label.new()
	_play_label.text = "PLAY taps: 0"
	_play_label.add_theme_font_size_override("font_size", 40)
	_play_label.position = Vector2(140, 420)
	add_child(_play_label)
	var play := Button.new()
	play.name = "FakePlay"
	play.text = "PLAY"
	play.custom_minimum_size = Vector2(320, 90)
	play.position = Vector2(140, 520)
	play.add_theme_font_size_override("font_size", 40)
	play.pressed.connect(func():
		_play_count += 1
		_play_label.text = "PLAY taps: %d" % _play_count)
	add_child(play)
	print("[AXTEST] phase=", _phase, " contentVersion=",
		Engine.get_meta("tdm_content_version", -1))
	if _phase == "resume":
		_run_resume()
	else:
		_run_bg()


func _make_updater() -> void:
	_updater = CanvasLayer.new()
	_updater.set_script(UpdaterScript)
	_updater.test_mode = true
	_updater.version_url = _server + "/version.json"
	_updater.retry_base_s = 1.0
	_updater.restart_hook = func(): _restart_fired = true
	if _phase == "bg":
		# Download complete honay par "match" chal raha ho: countdown
		# hold hona chahiye, lobby par khud shuru.
		_updater.test_force_match = true
		_updater.test_in_match = true
	add_child(_updater)


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_outdir + "/" + name)
	print("[AXTEST] shot ", name, " ", img.get_width(), "x", img.get_height())


func _wait_state(want: String, timeout_s: float) -> bool:
	var t := 0.0
	while _updater.state != want and t < timeout_s:
		if _updater.state == "retry_wait":
			_saw_retry_wait = true
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return _updater.state == want


func _press(btn_name: String) -> bool:
	var b := _updater.find_child(btn_name, true, false) as Button
	if b == null:
		return false
	b.pressed.emit()
	return true


func _pill_visible() -> bool:
	var p := _updater.find_child("UpdatePill", true, false) as Control
	return p != null and p.visible


func _run_bg() -> void:
	_make_updater()
	# Child DU: silent check -> cloud badge, offer only on cloud tap.
	_check("update available silently (no popup)",
		await _wait_state("available", 10.0) and _updater._overlay == null)
	_check("cloud tap opens offer", _press("CloudTap"))
	await get_tree().create_timer(0.4).timeout
	_check("update offered", _updater.state == "offered")
	await _shot("v64ax-01-offer.png")
	_check("press Download", _press("BtnPrimary"))
	_check("pending.json saved for kill-resume",
		FileAccess.file_exists("user://updates/pending.json"))
	await get_tree().create_timer(0.6).timeout
	_check("downloading in background (state=%s)" % _updater.state,
		_updater.state == "downloading")
	_check("pill visible, screen unblocked", _pill_visible()
		and _updater._overlay == null)
	# Game must stay playable: fake PLAY button works mid-download.
	(find_child("FakePlay", true, false) as Button).pressed.emit()
	(find_child("FakePlay", true, false) as Button).pressed.emit()
	_check("game input works during download (taps=%d)" % _play_count,
		_play_count == 2)
	var t := 0.0
	while _updater.download_fraction < 0.25 and t < 20.0:
		await get_tree().create_timer(0.05).timeout
		t += 0.05
	_check("progress moving (frac=%.2f)" % _updater.download_fraction,
		_updater.download_fraction >= 0.25)
	await _shot("v64ax-02-pill-background.png")
	_check("tap pill opens big card", _press("PillTap"))
	await get_tree().create_timer(0.4).timeout
	_check("big card open", _updater._overlay != null)
	await _shot("v64ax-03-bigbar.png")
	_check("press Play minimises", _press("BtnPrimary"))
	await get_tree().create_timer(0.3).timeout
	_check("back to pill", _pill_visible() and _updater._overlay == null)
	# Server drops first connection at ~40%: NO tap from here on --
	# auto-retry + Range resume must finish it, then hold in match.
	_check("auto-retry + resume -> restart_wait (match hold)",
		await _wait_state("restart_wait", 60.0))
	_check("retry_wait seen (auto, no Retry tap)", _saw_retry_wait)
	_check("pending.json cleared after verify",
		not FileAccess.file_exists("user://updates/pending.json"))
	_check("active.json written",
		FileAccess.file_exists("user://updates/active.json"))
	await _shot("v64ax-04-ready-match-hold.png")
	# Match ends -> lobby: countdown must start by itself.
	_updater.test_in_match = false
	_check("countdown auto-starts in lobby",
		await _wait_state("restart", 10.0))
	t = 0.0
	while _updater._countdown_left > 4.7 and t < 10.0:
		await get_tree().create_timer(0.05).timeout
		t += 0.05
	await _shot("v64ax-05-countdown-5s.png")
	_check("countdown label at ~5 (='%s')" % _updater._count_label.text,
		_updater._count_label.text in ["4", "5", "6"])
	while _updater._countdown_left > 1.7 and t < 20.0:
		await get_tree().create_timer(0.05).timeout
		t += 0.05
	await _shot("v64ax-06-countdown-2s.png")
	_check("countdown label at ~2 (='%s')" % _updater._count_label.text,
		_updater._count_label.text in ["1", "2", "3"])
	t = 0.0
	while not _restart_fired and t < 10.0:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	_check("restart fired by itself at countdown end", _restart_fired)
	_finish()


func _run_resume() -> void:
	_make_updater()
	_updater.test_force_match = false
	await get_tree().create_timer(0.8).timeout
	_check("no offer popup on auto-resume (state=%s)" % _updater.state,
		_updater.state in ["downloading", "retry_wait"])
	_check("pill visible on auto-resume", _pill_visible())
	await _shot("v64ax-07-autoresume-pill.png")
	_check("auto-resume finishes -> countdown",
		await _wait_state("restart", 60.0))
	_check("pending.json cleared",
		not FileAccess.file_exists("user://updates/pending.json"))
	var t := 0.0
	while not _restart_fired and t < 15.0:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	_check("restart fired by itself", _restart_fired)
	_finish()


func _finish() -> void:
	print("[AXTEST] DONE phase=", _phase, " fails=", _fails)
	get_tree().quit(1 if _fails > 0 else 0)
