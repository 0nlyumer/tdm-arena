extends CanvasLayer
# In-app update check (Flashy-style): fetch version.json from GitHub on launch,
# popup if newer, download APK, open installer.
# NOTE: reliable Android install intent needs REQUEST_INSTALL_PACKAGES +
# FileProvider (native plugin / gradle build). OS.shell_open on the .apk is
# the best pure-Godot route; see PROGRESS.md.

const VERSION_URL := "https://raw.githubusercontent.com/0nlyumer/tdm-arena/main/version.json"
const LOCAL_VERSION_CODE := 32
const LOCAL_VERSION_NAME := "5.3.0"

var _http: HTTPRequest
var _remote := {}
var _popup: PanelContainer
var _dl: HTTPRequest
var _dl_panel: PanelContainer
var _dl_status: Label

func _ready() -> void:
    if DisplayServer.get_name() == "headless":
        return
    _http = HTTPRequest.new()
    _http.timeout = 10.0  # v3.3: was 0 = wait forever on a dead network
    add_child(_http)
    _http.request_completed.connect(_on_version_response)
    var err := _http.request(VERSION_URL)
    if err != OK:
        print("[UPDATE] check request failed: ", err)

func _on_version_response(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    if result != HTTPRequest.RESULT_SUCCESS or code != 200:
        print("[UPDATE] version.json result=", result, " HTTP ", code)
        return
    var data = JSON.parse_string(body.get_string_from_utf8())
    if not data is Dictionary:
        return
    _remote = data
    print("[UPDATE] local v", LOCAL_VERSION_NAME, " (", LOCAL_VERSION_CODE, ") remote v",
        data.get("versionName"), " (", data.get("versionCode"), ")")
    # v3.3: only ever download from our own GitHub releases over HTTPS,
    # whatever version.json claims.
    var url := String(data.get("apkUrl", ""))
    if int(data.get("versionCode", 0)) > LOCAL_VERSION_CODE \
            and url.begins_with("https://github.com/0nlyumer/tdm-arena/releases/"):
        _show_popup()

func _show_popup() -> void:
    if _popup and is_instance_valid(_popup):
        return  # one popup only, even if the check somehow re-fires
    var panel := PanelContainer.new()
    _popup = panel
    panel.anchor_left = 0.5
    panel.anchor_top = 0.5
    panel.anchor_right = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -290
    panel.offset_right = 290
    panel.offset_top = -170
    panel.offset_bottom = 170
    var sb := StyleBoxFlat.new()
    sb.bg_color = Color(0.07, 0.09, 0.13, 0.97)
    sb.border_color = Color(0.98, 0.55, 0.15)
    sb.set_border_width_all(2)
    sb.set_corner_radius_all(14)
    sb.content_margin_left = 24
    sb.content_margin_right = 24
    sb.content_margin_top = 18
    sb.content_margin_bottom = 18
    panel.add_theme_stylebox_override("panel", sb)
    add_child(panel)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 14)
    panel.add_child(vb)
    var title := Label.new()
    title.text = "Update available — v" + String(_remote.get("versionName", ""))
    title.add_theme_font_size_override("font_size", 28)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    vb.add_child(title)
    var notes := Label.new()
    notes.text = String(_remote.get("notes", ""))
    notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    notes.add_theme_font_size_override("font_size", 18)
    vb.add_child(notes)
    var row := HBoxContainer.new()
    row.alignment = BoxContainer.ALIGNMENT_CENTER
    row.add_theme_constant_override("separation", 16)
    vb.add_child(row)
    var later := Button.new()
    later.text = "Later"
    later.custom_minimum_size = Vector2(180, 56)
    later.add_theme_font_size_override("font_size", 22)
    later.pressed.connect(panel.queue_free)
    row.add_child(later)
    var update := Button.new()
    update.text = "Update"
    update.custom_minimum_size = Vector2(180, 56)
    update.add_theme_font_size_override("font_size", 22)
    _dl_status = Label.new()
    _dl_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _dl_status.add_theme_font_size_override("font_size", 17)
    vb.add_child(_dl_status)
    # QA v0.8: double-tap spawned parallel APK downloads; lock both buttons
    update.pressed.connect(func():
        update.disabled = true
        update.text = "Downloading…"
        later.disabled = true
        _download_apk(panel, update, later))
    row.add_child(update)

func _process(_delta: float) -> void:
    # Download progress (80 MB on mobile data needs a visible %,
    # otherwise the locked popup reads as a hang).
    if _dl and is_instance_valid(_dl) and _dl_status:
        var total := _dl.get_body_size()
        var got := _dl.get_downloaded_bytes()
        if total > 0:
            _dl_status.text = "Downloading… %d%%  (%d / %d MB)" % [
                int(100.0 * got / total), got / 1048576, total / 1048576]
        elif got > 0:
            _dl_status.text = "Downloading… %d MB" % (got / 1048576)

func _download_apk(panel: PanelContainer, update: Button, later: Button) -> void:
    if _dl and is_instance_valid(_dl):
        return
    _dl = HTTPRequest.new()
    _dl.download_file = "user://tdm-arena-update.apk"
    add_child(_dl)
    var fail := func(why: String):
        # v3.3: was silent panel close on any failure; now retryable.
        print("[UPDATE] download failed: ", why)
        if _dl_status:
            _dl_status.text = "Download failed — check connection, tap Update to retry."
        update.disabled = false
        update.text = "Update"
        later.disabled = false
        if _dl and is_instance_valid(_dl):
            _dl.queue_free()
        _dl = null
    _dl.request_completed.connect(func(result, code, _h, _b):
        print("[UPDATE] APK download result=", result, " HTTP ", code)
        var size := 0
        var f := FileAccess.open("user://tdm-arena-update.apk", FileAccess.READ)
        if f:
            size = f.get_length()
            f.close()
        if result == HTTPRequest.RESULT_SUCCESS and code == 200 and size > 1048576:
            var path := ProjectSettings.globalize_path("user://tdm-arena-update.apk")
            print("[UPDATE] opening installer for ", path, " bytes=", size)
            if _dl_status:
                _dl_status.text = "Download complete — opening installer…"
            OS.shell_open(path)
            panel.queue_free()
            _popup = null
        else:
            fail.call("result=%d http=%d bytes=%d" % [result, code, size]))
    var err := _dl.request(String(_remote.get("apkUrl", "")))
    if err != OK:
        fail.call("request err %d" % err)
