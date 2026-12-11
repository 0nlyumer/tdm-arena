extends CanvasLayer
# In-app update check (Flashy-style): fetch version.json from GitHub on launch,
# popup if newer, download APK, open installer.
# NOTE: reliable Android install intent needs REQUEST_INSTALL_PACKAGES +
# FileProvider (native plugin / gradle build). OS.shell_open on the .apk is
# the best pure-Godot route; see PROGRESS.md.

const VERSION_URL := "https://raw.githubusercontent.com/0nlyumer/tdm-arena/main/version.json"
const LOCAL_VERSION_CODE := 24
const LOCAL_VERSION_NAME := "2.4.0"

var _http: HTTPRequest
var _remote := {}

func _ready() -> void:
    if DisplayServer.get_name() == "headless":
        return
    _http = HTTPRequest.new()
    add_child(_http)
    _http.request_completed.connect(_on_version_response)
    var err := _http.request(VERSION_URL)
    if err != OK:
        print("[UPDATE] check request failed: ", err)

func _on_version_response(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    if code != 200:
        print("[UPDATE] version.json HTTP ", code)
        return
    var data = JSON.parse_string(body.get_string_from_utf8())
    if not data is Dictionary:
        return
    _remote = data
    print("[UPDATE] local v", LOCAL_VERSION_NAME, " (", LOCAL_VERSION_CODE, ") remote v",
        data.get("versionName"), " (", data.get("versionCode"), ")")
    if int(data.get("versionCode", 0)) > LOCAL_VERSION_CODE and String(data.get("apkUrl", "")) != "":
        _show_popup()

func _show_popup() -> void:
    var panel := PanelContainer.new()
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
    # QA v0.8: double-tap spawned parallel APK downloads; lock both buttons
    update.pressed.connect(func():
        update.disabled = true
        update.text = "Downloading…"
        later.disabled = true
        _download_apk(panel))
    row.add_child(update)

func _download_apk(panel: PanelContainer) -> void:
    var dl := HTTPRequest.new()
    dl.download_file = "user://tdm-arena-update.apk"
    add_child(dl)
    dl.request_completed.connect(func(_r, code, _h, _b):
        print("[UPDATE] APK download HTTP ", code)
        if code == 200:
            var path := ProjectSettings.globalize_path("user://tdm-arena-update.apk")
            print("[UPDATE] opening installer for ", path)
            OS.shell_open(path)
        panel.queue_free())
    var err := dl.request(String(_remote.get("apkUrl", "")))
    if err != OK:
        print("[UPDATE] download request failed: ", err)
        panel.queue_free()
