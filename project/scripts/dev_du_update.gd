extends Node
# Dev harness (excluded from export), child DU update-system fix.
# Phases (user args):
#   --phase=makepack --outpack=/abs/x.pck --marker="TEXT" --padmb=4
#   --phase=clean
#   --phase=seed --pack=/abs/x.pck --version=14 [--corrupt] [--badmount]
#       copy pack into user://updates + write active.json (next process
#       boot-mounts it via ContentBoot, like the phone)
#   --phase=bootcheck --expect-version=7 --expect-marker=BASE
#       [--expect-boot-error=verify]
#   --phase=flow --server=http://127.0.0.1:PORT --outdir=/abs
#       --expect-version=15 --expect-marker=MINOR15
#       --expect-restart=0|1 [--expect-delta=0|1] [--expect-fallback=1]
#       silent check -> cloud badge (no popup) -> cloud tap -> offer ->
#       Download -> minor hot-apply (stamp changes, no restart) or
#       major countdown -> restart hook. Screenshots each step.

const UpdaterScript := preload("res://scripts/updater.gd")
const Cfg := preload("res://scripts/update_config.gd")

var _opts := {}
var _fails := 0
var _updater: CanvasLayer
var _restart_fired := false


func _check(name: String, ok: bool) -> void:
	print("[DUTEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1


func _finish() -> void:
	print("[DUTEST] DONE fails=", _fails)
	get_tree().quit(1 if _fails > 0 else 0)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			var parts := a.split("=", true, 1)
			_opts[parts[0].trim_prefix("--")] = parts[1]
		else:
			_opts[a.trim_prefix("--")] = "1"
	# Fake lobby behind updater.
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.09, 0.13)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := Label.new()
	title.text = "TDM ARENA — LOBBY"
	title.add_theme_font_size_override("font_size", 54)
	title.position = Vector2(140, 300)
	add_child(title)
	print("[DUTEST] phase=", _opts.get("phase", ""),
		" boot contentVersion=", Engine.get_meta("tdm_content_version", -1),
		" marker=", Cfg.marker_text(),
		" boot_error=", Engine.get_meta("tdm_boot_error", "?"))
	match String(_opts.get("phase", "")):
		"makepack":
			_makepack()
		"clean":
			_clean()
		"seed":
			_seed()
		"bootcheck":
			_bootcheck()
		"flow":
			_flow()
		"chain":
			_chain()
		_:
			_check("phase known", false)
			_finish()


func _makepack() -> void:
	var out := String(_opts.get("outpack", ""))
	var marker := String(_opts.get("marker", "MARKER"))
	var padmb := int(_opts.get("padmb", "1"))
	var mf := FileAccess.open("user://du_marker.txt", FileAccess.WRITE)
	mf.store_string(marker + "\n")
	mf.close()
	var pf := FileAccess.open("user://du_pad.bin", FileAccess.WRITE)
	var pad := PackedByteArray()
	pad.resize(1048576)
	# Non-zero pattern so packs differ byte-wise.
	for i in range(0, pad.size(), 4096):
		pad[i] = 65 + (marker.length() % 20)
	for i in padmb:
		pf.store_buffer(pad)
	pf.close()
	var packer := PCKPacker.new()
	_check("pck_start", packer.pck_start(out) == OK)
	_check("marker add", packer.add_file("res://update_marker.txt",
		ProjectSettings.globalize_path("user://du_marker.txt")) == OK)
	_check("pad add", packer.add_file("res://du_pad.bin",
		ProjectSettings.globalize_path("user://du_pad.bin")) == OK)
	_check("pck flush", packer.flush() == OK)
	_finish()


func _clean() -> void:
	var dir := DirAccess.open("user://updates")
	if dir:
		for f in dir.get_files():
			DirAccess.remove_absolute(
				ProjectSettings.globalize_path("user://updates/" + f))
	_check("clean", not FileAccess.file_exists(Cfg.ACTIVE_JSON))
	_finish()


func _seed() -> void:
	var version := int(_opts.get("version", "14"))
	var src := String(_opts.get("pack", ""))
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(Cfg.UPDATES_DIR))
	var file_name := "content_v%d.pck" % version
	var dest := Cfg.UPDATES_DIR + "/" + file_name
	var data := FileAccess.get_file_as_bytes(src)
	if _opts.has("badmount"):
		data = PackedByteArray()
		data.resize(65536)
		for i in range(0, data.size(), 1024):
			data[i] = 0xAB
	var f := FileAccess.open(dest, FileAccess.WRITE)
	f.store_buffer(data)
	f.close()
	var sha := Cfg.sha256_of_file(dest)
	if _opts.has("corrupt"):
		sha = "0".repeat(64)
	Cfg.write_json_file(Cfg.ACTIVE_JSON, {
		"contentVersion": version,
		"pckFile": file_name,
		"sha256": sha,
		"size": data.size(),
		"packs": [{"pckFile": file_name, "sha256": sha,
			"version": version, "size": data.size(), "mtime": 0}],
		"apkVersionCode": Cfg.BAKED_VERSION_CODE,
		"installedAt": "harness"})
	_check("seeded active v%d" % version,
		FileAccess.file_exists(Cfg.ACTIVE_JSON))
	_finish()


func _bootcheck() -> void:
	var expect_v := int(_opts.get("expect-version", "-1"))
	var expect_m := String(_opts.get("expect-marker", ""))
	_check("boot mounted content v%d (meta=%s)" % [expect_v,
		Engine.get_meta("tdm_content_version", -1)],
		int(Engine.get_meta("tdm_content_version", -1)) == expect_v)
	if expect_m != "":
		_check("marker contains '%s' (marker=%s)" % [expect_m,
			Cfg.marker_text()], Cfg.marker_text().contains(expect_m))
	if _opts.has("expect-boot-error"):
		var be := Cfg.read_json_file(Cfg.BOOT_ERROR_JSON)
		_check("boot_error.json reason=%s" % be.get("reason", ""),
			String(be.get("reason", "")) == String(_opts["expect-boot-error"]))
		_check("active.bad.json quarantined",
			FileAccess.file_exists("user://updates/active.bad.json")
			or String(_opts["expect-boot-error"]) == "mount")
	_finish()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(String(_opts.get("outdir", "/tmp")) + "/" + name)
	print("[DUTEST] shot ", name, " ", img.get_width(), "x", img.get_height())


func _wait_until(cond: Callable, timeout_s: float) -> bool:
	var t := 0.0
	while not cond.call() and t < timeout_s:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return cond.call()


func _press(btn_name: String) -> bool:
	var b := _updater.find_child(btn_name, true, false) as Button
	if b == null:
		return false
	b.pressed.emit()
	return true


func _stamp_text() -> String:
	var l := _updater.find_child("ContentStamp", true, false) as Label
	return l.text if l else ""


func _flow() -> void:
	_updater = CanvasLayer.new()
	_updater.set_script(UpdaterScript)
	_updater.test_mode = true
	_updater.version_url = String(_opts.get("server", "")) + "/version.json"
	_updater.retry_base_s = 0.5
	_updater.countdown_seconds = 2.0
	_updater.restart_hook = func(): _restart_fired = true
	add_child(_updater)
	await get_tree().create_timer(0.3).timeout
	_check("stamp visible at start ('%s')" % _stamp_text(),
		_stamp_text().contains("content v"))
	_check("silent check: available, NO popup",
		await _wait_until(func(): return _updater.state == "available", 15.0)
		and _updater._overlay == null)
	var cloud := _updater.find_child("UpdateCloud", true, false)
	_check("cloud badge on", cloud != null and bool(cloud.get("badge")))
	await _shot(String(_opts.get("shot", "du")) + "-01-cloud-badge.png")
	if _opts.has("expect-delta"):
		_check("use_delta=%s" % _updater._use_delta,
			_updater._use_delta == (String(_opts["expect-delta"]) == "1"))
	_check("cloud tap", _press("CloudTap"))
	await get_tree().create_timer(0.4).timeout
	_check("offer card open", _updater._overlay != null
		and _updater.state == "offered")
	await _shot(String(_opts.get("shot", "du")) + "-02-offer.png")
	_check("press Download", _press("BtnPrimary"))
	await get_tree().create_timer(0.5).timeout
	_check("background download", _updater.state in [
		"downloading", "retry_wait", "verifying", "idle", "restart"])
	if _updater._dl and is_instance_valid(_updater._dl):
		_check("HTTPRequest total timeout OFF (root-cause fix)",
			_updater._dl.timeout == 0.0)
	await _shot(String(_opts.get("shot", "du")) + "-03-downloading.png")
	var expect_restart := String(_opts.get("expect-restart", "0")) == "1"
	var timeout_s := float(_opts.get("timeout", "90"))
	if expect_restart:
		_check("major: countdown -> restart hook",
			await _wait_until(func(): return _restart_fired, timeout_s))
	else:
		var want_v := int(_opts.get("expect-version", "0"))
		var applied := await _wait_until(func():
			return _updater.state == "idle" \
				and Cfg.effective_content_version() == want_v, timeout_s)
		_check("minor: hot-applied, back to idle, NO restart",
			applied and not _restart_fired)
	if _opts.has("expect-fallback"):
		_check("fallback reason visible ('%s')" % _updater._fallback_reason,
			_updater._fallback_reason != "")
	var expect_v := int(_opts.get("expect-version", "0"))
	_check("active.json at v%d" % expect_v,
		int(Cfg.read_active().get("contentVersion", 0)) == expect_v)
	if not expect_restart:
		_check("stamp shows content v%d ('%s')" % [expect_v, _stamp_text()],
			_stamp_text().contains("content v%d" % expect_v))
		var expect_m := String(_opts.get("expect-marker", ""))
		if expect_m != "":
			_check("marker now '%s' (marker=%s)" % [expect_m,
				Cfg.marker_text()], Cfg.marker_text().contains(expect_m))
	await _shot(String(_opts.get("shot", "du")) + "-04-final.png")
	_finish()


## Mount real release packs in order (full or delta chain) and report
## the marker after each -- proves override precedence on real packs.
func _chain() -> void:
	for path in String(_opts.get("packs", "")).split(","):
		var ok := ProjectSettings.load_resource_pack(path, true)
		print("[DUTEST] mount ", path.get_file(), " ok=", ok,
			" marker=", Cfg.marker_text())
		_check("mount " + path.get_file(), ok)
	_finish()
