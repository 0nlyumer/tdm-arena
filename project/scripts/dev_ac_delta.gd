extends Node
# Child AC delta-pack E2E harness (dev only, export-excluded).
#   --phase=download  local manifest offers content --to=N with a delta
#                     from baked --from=N-1; updater must take the
#                     DELTA only, write a packs chain, keep restart
#   --phase=boot      fresh process: content_boot mounts the chain;
#                     effective content version must read --to
#   --server=http://127.0.0.1:PORT  --from=2 --to=3 (v5.9 baked v2)
const UpdaterScript := preload("res://scripts/updater.gd")
var _phase := "download"
var _server := "http://127.0.0.1:8937"
var _from := 2
var _to := 3
var _fails := 0
var _updater: CanvasLayer

func _check(name: String, ok: bool) -> void:
	print("[DELTA] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--phase="):
			_phase = a.trim_prefix("--phase=")
		elif a.begins_with("--server="):
			_server = a.trim_prefix("--server=")
		elif a.begins_with("--from="):
			_from = int(a.trim_prefix("--from="))
		elif a.begins_with("--to="):
			_to = int(a.trim_prefix("--to="))
	print("[DELTA] phase=", _phase, " contentVersion=",
		Engine.get_meta("tdm_content_version", -1))
	if _phase == "boot":
		_run_boot()
	else:
		_run_download()

func _wait_state(want: String, timeout_s: float) -> bool:
	var t := 0.0
	while _updater.state != want and t < timeout_s:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return _updater.state == want

func _run_download() -> void:
	_check("starts on baked v%d" % _from,
		int(Engine.get_meta("tdm_content_version", -1)) == _from)
	_updater = CanvasLayer.new()
	_updater.set_script(UpdaterScript)
	_updater.test_mode = true
	_updater.version_url = _server + "/version_delta.json"
	add_child(_updater)
	_check("update offered", await _wait_state("offered", 15.0))
	_check("delta chosen (_use_delta)", _updater._use_delta)
	var b := _updater.find_child("BtnPrimary", true, false) as Button
	_check("press Download", b != null)
	if b:
		b.pressed.emit()
	_check("restart popup after verify", await _wait_state("restart", 60.0))
	_check("delta file saved", FileAccess.file_exists(
		"user://updates/content_v%d_delta.pck" % _to))
	_check("full pack NOT downloaded", not FileAccess.file_exists(
		"user://updates/content_v%d.pck" % _to))
	var f := FileAccess.open("user://updates/active.json", FileAccess.READ)
	var active = JSON.parse_string(f.get_as_text()) if f else {}
	if f:
		f.close()
	_check("active.json packs chain = [delta v%d]" % _to,
		active is Dictionary
		and (active.get("packs", []) as Array).size() == 1
		and String(active["packs"][0].get("pckFile", "")) == "content_v%d_delta.pck" % _to
		and int(active["packs"][0].get("version", 0)) == _to)
	_finish()

func _run_boot() -> void:
	await get_tree().create_timer(0.5).timeout
	_check("boot mounted chain: contentVersion == %d" % _to,
		int(Engine.get_meta("tdm_content_version", -1)) == _to)
	_finish()

func _finish() -> void:
	print("[DELTA] ", "ALL PASS" if _fails == 0 else "FAILURES=%d" % _fails)
	get_tree().quit(1 if _fails > 0 else 0)
