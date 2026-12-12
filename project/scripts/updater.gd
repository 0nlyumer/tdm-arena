extends CanvasLayer
# In-app update system (Omer, 12 Dec): updates download INSIDE the game with
# a PUBG-style progress bar; after download a popup asks to restart, and the
# restarted game plays the updated content - NO reinstall.
#
# Two update kinds, decided by version.json (see UPDATE-SYSTEM.md):
#  1. CONTENT update (normal): a Godot resource pack (.pck) is downloaded to
#     user://updates/, SHA-256 verified, recorded in active.json, and
#     mounted at next boot by content_boot.gd (first autoload) with
#     load_resource_pack(replace=true). Scripts/scenes/assets inside the
#     pack replace the APK-baked ones. First install of THIS system needs
#     one APK install; every content update after that needs none.
#  2. APK update (fallback): only when the change is native - engine
#     version, Android plugin, permissions, manifest. Manifest sets
#     requiresApkUpdate=true (or an old manifest with only apkUrl); the APK
#     downloads in-game with the same bar, then the system installer opens.
#
# Safety: downloads only from our own GitHub releases over HTTPS; size caps;
# content packs must carry a valid SHA-256 in the manifest or are refused;
# the active pack is only switched after a verified download, so a cancelled
# or interrupted download never touches the currently playable content.
# Partial downloads resume via HTTP Range on retry.

const Cfg := preload("res://scripts/update_config.gd")

const ORANGE := Color(0.98, 0.55, 0.15)
const PANEL_BG := Color(0.05, 0.07, 0.10, 0.97)
const TEXT_DIM := Color(0.75, 0.80, 0.86)

# Harness hooks (dev_update.gd): production code never changes these.
var version_url := Cfg.VERSION_URL
var test_mode := false  # allows http://127.0.0.1 manifest/downloads in QA
var state := "idle"     # idle|checking|offered|downloading|cancelled|failed|restart|apk_done
var download_fraction := 0.0

var _http: HTTPRequest
var _remote := {}
var _kind := ""  # "content" | "apk"
var _overlay: ColorRect
var _card: PanelContainer
var _title: Label
var _notes: Label
var _status: Label
var _bar_bg: Panel
var _bar_fill: ColorRect
var _bar_pct: Label
var _btn_primary: Button
var _btn_secondary: Button

var _dl: HTTPRequest
var _dl_url := ""
var _dl_part := ""       # user:// path of the .part file being built
var _dl_seg := ""        # resume segment file (Range response body)
var _dl_expected := 0    # manifest size, 0 = unknown
var _dl_sha := ""
var _dl_existing := 0    # bytes already in .part when this attempt started
var _dl_speed := 0.0
var _dl_last_bytes := 0
var _dl_last_time := 0.0
var _cancel_requested := false


func _ready() -> void:
	if DisplayServer.get_name() == "headless" and not test_mode:
		return
	_http = HTTPRequest.new()
	_http.timeout = 15.0
	add_child(_http)
	_http.request_completed.connect(_on_version_response)
	state = "checking"
	if _http.request(version_url) != OK:
		state = "idle"
		print("[UPDATE] check request failed to start")


# ---------------------------------------------------------------- manifest

func _url_allowed(url: String) -> bool:
	if url.begins_with(Cfg.ALLOWED_DOWNLOAD_PREFIX):
		return true
	return test_mode and url.begins_with("http://127.0.0.1")


func _on_version_response(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		print("[UPDATE] version.json result=", result, " HTTP ", code)
		state = "idle"
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary:
		state = "idle"
		return
	_remote = data
	var remote_code := int(data.get("versionCode", 0))
	var content_version := int(data.get("contentVersion", 0))
	var have_content := Cfg.effective_content_version()
	print("[UPDATE] apk v", Cfg.BAKED_VERSION_NAME, " (", Cfg.BAKED_VERSION_CODE,
		") content v", have_content, " | remote apk ", remote_code,
		" content v", content_version,
		" requiresApk=", bool(data.get("requiresApkUpdate", false)))

	# Native change (engine/plugin/permission): APK install is unavoidable.
	if bool(data.get("requiresApkUpdate", false)) and remote_code > Cfg.BAKED_VERSION_CODE \
			and _url_allowed(String(data.get("apkUrl", ""))):
		_kind = "apk"
		_show_offer()
		return
	# Normal path: content pack, no reinstall.
	var pck_url := String(data.get("contentPckUrl", ""))
	var pck_size := int(data.get("contentSize", 0))
	var pck_sha := String(data.get("contentSha256", "")).to_lower()
	if content_version > have_content and _url_allowed(pck_url) \
			and Cfg.BAKED_VERSION_CODE >= int(data.get("minApkVersionCode", 0)) \
			and pck_size > 0 and pck_size <= Cfg.MAX_CONTENT_BYTES \
			and Cfg.is_hex_sha256(pck_sha):
		_kind = "content"
		_show_offer()
		return
	if content_version > have_content:
		print("[UPDATE] content v", content_version,
			" offered but refused (url/size/sha/minApk check failed)")
	# Old-style manifest: only an APK on offer.
	if remote_code > Cfg.BAKED_VERSION_CODE \
			and _url_allowed(String(data.get("apkUrl", ""))):
		_kind = "apk"
		_show_offer()
		return
	state = "idle"
	print("[UPDATE] up to date")


# --------------------------------------------------------------------- UI

func _style(bg: Color, border: Color, radius: int = 12, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 22
	sb.content_margin_bottom = 22
	return sb


func _button(text: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(230, 60)
	b.add_theme_font_size_override("font_size", 23)
	if primary:
		b.add_theme_stylebox_override("normal", _style(ORANGE, ORANGE, 10, 0))
		b.add_theme_stylebox_override("hover", _style(Color(1.0, 0.62, 0.22), ORANGE, 10, 0))
		b.add_theme_stylebox_override("pressed", _style(Color(0.85, 0.45, 0.10), ORANGE, 10, 0))
		b.add_theme_color_override("font_color", Color(0.08, 0.05, 0.02))
	else:
		b.add_theme_stylebox_override("normal", _style(Color(0, 0, 0, 0), Color(0.45, 0.50, 0.58), 10, 2))
		b.add_theme_stylebox_override("hover", _style(Color(1, 1, 1, 0.08), Color(0.6, 0.65, 0.72), 10, 2))
		b.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97))
	return b


func _build_overlay() -> VBoxContainer:
	_close_overlay()
	_overlay = ColorRect.new()
	_overlay.color = Color(0.015, 0.025, 0.045, 0.93)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	_card = PanelContainer.new()
	_card.anchor_left = 0.5
	_card.anchor_top = 0.5
	_card.anchor_right = 0.5
	_card.anchor_bottom = 0.5
	_card.offset_left = -430
	_card.offset_right = 430
	_card.offset_top = -215
	_card.offset_bottom = 215
	_card.add_theme_stylebox_override("panel", _style(PANEL_BG, ORANGE, 16, 2))
	_overlay.add_child(_card)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	_card.add_child(vb)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 32)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_title)
	_notes = Label.new()
	_notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notes.add_theme_font_size_override("font_size", 19)
	_notes.add_theme_color_override("font_color", TEXT_DIM)
	vb.add_child(_notes)
	return vb


func _add_bar(vb: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	vb.add_child(row)
	_bar_bg = Panel.new()
	_bar_bg.custom_minimum_size = Vector2(0, 30)
	_bar_bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar_bg.add_theme_stylebox_override("panel",
		_style(Color(0.10, 0.13, 0.18), Color(0.35, 0.40, 0.48), 6, 1))
	row.add_child(_bar_bg)
	_bar_fill = ColorRect.new()
	_bar_fill.color = ORANGE
	_bar_fill.position = Vector2(2, 2)
	_bar_fill.size = Vector2(0, 26)
	_bar_bg.add_child(_bar_fill)
	_bar_pct = Label.new()
	_bar_pct.text = "0%"
	_bar_pct.custom_minimum_size = Vector2(96, 0)
	_bar_pct.add_theme_font_size_override("font_size", 34)
	_bar_pct.add_theme_color_override("font_color", ORANGE)
	row.add_child(_bar_pct)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 19)
	_status.add_theme_color_override("font_color", TEXT_DIM)
	vb.add_child(_status)


func _add_buttons(vb: VBoxContainer, primary_text: String, secondary_text: String) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	vb.add_child(row)
	_btn_secondary = _button(secondary_text, false)
	_btn_secondary.name = "BtnSecondary"
	row.add_child(_btn_secondary)
	_btn_primary = _button(primary_text, true)
	_btn_primary.name = "BtnPrimary"
	row.add_child(_btn_primary)


func _close_overlay() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	_card = null


func _show_offer() -> void:
	state = "offered"
	var vb := _build_overlay()
	if _kind == "content":
		_title.text = "UPDATE AVAILABLE"
		var notes := String(_remote.get("contentNotes", _remote.get("notes", "")))
		_notes.text = "New content v%d  •  %s\n%s\nDownloads inside the game — no reinstall needed." % [
			int(_remote.get("contentVersion", 0)),
			_fmt_mb(int(_remote.get("contentSize", 0))), notes]
	else:
		_title.text = "UPDATE AVAILABLE — v" + String(_remote.get("versionName", ""))
		_notes.text = "%s\nThis update changes the app itself (system/native), so Android will ask to install it once. Normal updates after this download inside the game." % \
			String(_remote.get("notes", ""))
	_add_buttons(vb, "Download", "Later")
	_btn_secondary.visible = not bool(_remote.get("contentMandatory", false))
	_btn_secondary.pressed.connect(func():
		_close_overlay()
		state = "idle")
	_btn_primary.pressed.connect(_start_download)


func _show_download_ui() -> void:
	var vb := _build_overlay()
	_title.text = "DOWNLOADING UPDATE"
	_notes.text = ("Content v%d — keep the game open." % int(_remote.get("contentVersion", 0))) \
		if _kind == "content" else "Downloading the new app version — keep the game open."
	_add_bar(vb)
	_add_buttons(vb, "Retry", "Cancel")
	_btn_primary.visible = false
	_btn_secondary.pressed.connect(_on_download_secondary)
	_btn_primary.pressed.connect(_start_download)
	_set_progress(_dl_existing, _dl_expected)


func _show_restart_popup() -> void:
	state = "restart"
	var vb := _build_overlay()
	_title.text = "UPDATE READY"
	_notes.text = "Content v%d downloaded and verified.\nRestart the game to play the updated version. If the game closes instead of restarting, just open it again — the update is saved." % \
		int(_remote.get("contentVersion", 0))
	_add_buttons(vb, "Restart Now", "Later")
	_btn_secondary.pressed.connect(func():
		_close_overlay()
		state = "idle")
	_btn_primary.pressed.connect(func():
		# active.json already points at the verified pack; content_boot.gd
		# mounts it on the next process start.
		OS.set_restart_on_exit(true, OS.get_cmdline_user_args())
		get_tree().quit())


# --------------------------------------------------------------- download

func _fmt_mb(bytes: int) -> String:
	return "%.1f MB" % (bytes / 1048576.0)


func _file_size(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var f := FileAccess.open(path, FileAccess.READ)
	var n := f.get_length() if f else 0
	if f:
		f.close()
	return n


func _start_download() -> void:
	if _dl and is_instance_valid(_dl):
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Cfg.UPDATES_DIR))
	if _kind == "content":
		_dl_url = String(_remote.get("contentPckUrl", ""))
		_dl_expected = int(_remote.get("contentSize", 0))
		_dl_sha = String(_remote.get("contentSha256", "")).to_lower()
		_dl_part = "%s/content_v%d.pck.part" % [Cfg.UPDATES_DIR, int(_remote.get("contentVersion", 0))]
	else:
		_dl_url = String(_remote.get("apkUrl", ""))
		_dl_expected = int(_remote.get("apkSize", 0))
		_dl_sha = String(_remote.get("apkSha256", "")).to_lower()
		_dl_part = "user://tdm-arena-update.apk.part"
	_dl_seg = _dl_part + ".seg"
	_dl_existing = _file_size(_dl_part)
	if _dl_expected > 0 and _dl_existing >= _dl_expected:
		_dl_existing = 0
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_part))
	_cancel_requested = false
	_dl_speed = 0.0
	_dl_last_bytes = _dl_existing
	_dl_last_time = Time.get_ticks_msec() / 1000.0
	_show_download_ui()
	state = "downloading"
	_dl = HTTPRequest.new()
	_dl.timeout = 30.0
	_dl.download_file = _dl_seg if _dl_existing > 0 else _dl_part
	add_child(_dl)
	_dl.request_completed.connect(_on_download_done)
	var headers := PackedStringArray()
	if _dl_existing > 0:
		headers.append("Range: bytes=%d-" % _dl_existing)
		print("[UPDATE] resuming at ", _dl_existing, " bytes")
	var err := _dl.request(_dl_url, headers)
	if err != OK:
		_download_failed("request error %d" % err)


func _on_download_secondary() -> void:
	if state == "downloading":
		_cancel_download()
	else:
		_close_overlay()
		state = "idle"


func _cancel_download() -> void:
	if state != "downloading" or _dl == null:
		return
	# HTTPRequest.cancel_request() does NOT emit request_completed in
	# Godot 4.3, so finalize the cancel ourselves: free the request (its
	# partial download_file stays on disk), merge any resume segment and
	# offer Retry. The playable active pack is untouched either way.
	_cancel_requested = true
	_dl.cancel_request()
	_dl.queue_free()
	_dl = null
	_on_download_done(-1, 0, PackedStringArray(), PackedByteArray())  # -1 = canceled


func _merge_segment(code: int) -> void:
	# Fold a resume segment into the .part file. 206 = server honoured the
	# Range header (segment is the tail). 200 = range ignored (segment is
	# the whole file again). On cancel we have no status code, so infer
	# from size; the final SHA-256 check catches any wrong guess.
	if _dl_existing <= 0 or not FileAccess.file_exists(_dl_seg):
		return
	var seg_size := _file_size(_dl_seg)
	var whole_file := code == 200 or (_dl_expected > 0 and seg_size > _dl_expected - _dl_existing)
	if whole_file:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_part))
		DirAccess.rename_absolute(ProjectSettings.globalize_path(_dl_seg),
			ProjectSettings.globalize_path(_dl_part))
	elif seg_size > 0:
		var src := FileAccess.open(_dl_seg, FileAccess.READ)
		var dst := FileAccess.open(_dl_part, FileAccess.READ_WRITE)
		if src and dst:
			dst.seek_end()
			while not src.eof_reached():
				var chunk := src.get_buffer(1048576)
				if chunk.size() > 0:
					dst.store_buffer(chunk)
		if src:
			src.close()
		if dst:
			dst.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_seg))


func _on_download_done(result: int, code: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
	var was_cancel := _cancel_requested
	_cancel_requested = false
	if _dl and is_instance_valid(_dl):
		_dl.queue_free()
	_dl = null
	_merge_segment(code)
	var got := _file_size(_dl_part)
	print("[UPDATE] download result=", result, " HTTP ", code, " bytes=", got,
		" expected=", _dl_expected, " cancel=", was_cancel)
	if was_cancel:
		state = "cancelled"
		_set_progress(got, _dl_expected)
		_status.text = "Download paused at %s. Tap Retry to resume where it stopped." % _fmt_mb(got)
		_btn_primary.visible = true
		_btn_secondary.visible = true
		_btn_secondary.text = "Later"
		return
	if result != HTTPRequest.RESULT_SUCCESS or (code != 200 and code != 206):
		_download_failed("connection error (HTTP %d)" % code)
		return
	var cap := Cfg.MAX_CONTENT_BYTES if _kind == "content" else Cfg.MAX_APK_BYTES
	if got <= 0 or got > cap:
		_download_failed("downloaded size %d out of bounds" % got)
		return
	if _dl_expected > 0 and got != _dl_expected:
		_download_failed("size mismatch: got %d, expected %d" % [got, _dl_expected])
		return
	if _kind == "content" or Cfg.is_hex_sha256(_dl_sha):
		_status.text = "Verifying download…"
		if Cfg.sha256_of_file(_dl_part) != _dl_sha:
			# Corrupt or tampered: throw the partial away, never mount it.
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_part))
			_download_failed("verification failed (SHA-256 mismatch) — file discarded")
			return
	if _kind == "content":
		_finish_content_install(got)
	else:
		_finish_apk_install(got)


func _download_failed(why: String) -> void:
	print("[UPDATE] download failed: ", why)
	state = "failed"
	if _dl and is_instance_valid(_dl):
		_dl.queue_free()
	_dl = null
	if _status:
		_status.text = "Download failed — %s. Check connection and tap Retry." % why
	if _btn_primary:
		_btn_primary.visible = true
	if _btn_secondary:
		_btn_secondary.visible = true
		_btn_secondary.text = "Later"


func _finish_content_install(size: int) -> void:
	var version := int(_remote.get("contentVersion", 0))
	var file_name := "content_v%d.pck" % version
	var dest := Cfg.UPDATES_DIR + "/" + file_name
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dest))
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(_dl_part),
		ProjectSettings.globalize_path(dest))
	if err != OK:
		_download_failed("could not save update pack (error %d)" % err)
		return
	# Switch the active pack only now, after verification. Write via temp +
	# rename so a crash mid-write cannot leave a half-written active.json.
	var active := {
		"contentVersion": version,
		"pckFile": file_name,
		"sha256": _dl_sha,
		"size": size,
		"apkVersionCode": Cfg.BAKED_VERSION_CODE,
		"installedAt": Time.get_datetime_string_from_system(),
	}
	var tmp := Cfg.ACTIVE_JSON + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		_download_failed("could not write update record")
		return
	f.store_string(JSON.stringify(active))
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Cfg.ACTIVE_JSON))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(Cfg.ACTIVE_JSON))
	# Drop older packs; the verified new one is the only one kept.
	var dir := DirAccess.open(Cfg.UPDATES_DIR)
	if dir:
		for name in dir.get_files():
			if name.begins_with("content_v") and name != file_name:
				dir.remove(name)
	print("[UPDATE] content v", version, " verified + saved, awaiting restart")
	_show_restart_popup()


func _finish_apk_install(size: int) -> void:
	var dest := "user://tdm-arena-update.apk"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dest))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(_dl_part),
		ProjectSettings.globalize_path(dest))
	state = "apk_done"
	_status.text = "Download complete — opening installer…"
	_btn_secondary.visible = false
	print("[UPDATE] opening installer, bytes=", size)
	OS.shell_open(ProjectSettings.globalize_path(dest))


func _set_progress(got: int, total: int) -> void:
	download_fraction = clampf(float(got) / float(total), 0.0, 1.0) if total > 0 else 0.0
	if _bar_bg and is_instance_valid(_bar_bg):
		var w := _bar_bg.size.x - 4.0
		_bar_fill.size = Vector2(maxf(w * download_fraction, 0.0), 26)
	if _bar_pct:
		_bar_pct.text = "%d%%" % int(round(download_fraction * 100.0))


func _process(_delta: float) -> void:
	if state != "downloading" or _dl == null or not is_instance_valid(_dl):
		return
	var got := _dl_existing + _dl.get_downloaded_bytes()
	var total := _dl_expected
	if total <= 0 and _dl.get_body_size() > 0:
		total = _dl_existing + _dl.get_body_size()
	var now := Time.get_ticks_msec() / 1000.0
	var dt := now - _dl_last_time
	if dt >= 0.25:
		var inst := float(got - _dl_last_bytes) / dt
		_dl_speed = inst if _dl_speed <= 0.0 else lerpf(_dl_speed, inst, 0.35)
		_dl_last_bytes = got
		_dl_last_time = now
	_set_progress(got, total)
	if _status:
		var eta := ""
		if _dl_speed > 1024.0 and total > got:
			eta = "  •  %ds left" % int(ceil(float(total - got) / _dl_speed))
		_status.text = "%s / %s  •  %s/s%s" % [
			_fmt_mb(got), _fmt_mb(total) if total > 0 else "?",
			_fmt_mb(int(_dl_speed)), eta]
