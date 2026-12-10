extends Node
# Autoload "GS": settings, profile, friends, input actions, save/load.

var settings := {
    "sensitivity": 1.0,
    "ads_sensitivity": 0.6,
    "graphics_tier": "HD",
    "fps_cap": 60,
    "left_fire": false,
    "ads_mode": "tap",
    "music_volume": 0.7,
    "sfx_volume": 0.9,
    "master_volume": 1.0,
    "sens_tpp": 1.25,
    "sens_reddot": 0.55,
    "sens_2x": 0.45,
    "sens_4x": 0.35,
    "sens_8x": 0.25,
    "gyro_mode": "off",
    "gyro_sens": 3.0,
    "aim_assist": true,
    "peek_fire": false,
    "fpp": false,
    "fov": 72.0,
    "layout_preset": "classic",
    "button_opacity": 0.85,
    "button_scale": 1.0,
    "shadows": true,
    "aa": "MSAA2",
    "brightness": 1.0,
    "style": "Colorful",
    "crosshair_color": "green",
    "crosshair_size": 1.0,
    "crosshair_style": "cross",
}
var profile := {
    "name": "Omer",
    "id": "DY-1001",
    "level": 12,
    "matches": 0,
    "wins": 0,
    "kills": 0,
    "deaths": 0,
    "headshots": 0,
    "coins": 12500,
    "gems": 340,
}
var friends: Array = []  # [{name, note}]
var match_target_score := 40
var pending_mode := "bots"  # bots | lan_host | lan_client

const SAVE_PATH := "user://depot_yard_save.json"

func _ready() -> void:
    _setup_input()
    load_save()
    apply_graphics()
    apply_audio()

func apply_audio() -> void:
    for bus_name in ["Music", "SFX"]:
        if AudioServer.get_bus_index(bus_name) == -1:
            AudioServer.add_bus()
            AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
    AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, float(settings["master_volume"]))))
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(0.001, float(settings["music_volume"]))))
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(maxf(0.001, float(settings["sfx_volume"]))))

func _setup_input() -> void:
    var defs := {
        "move_forward": [KEY_W], "move_back": [KEY_S], "move_left": [KEY_A], "move_right": [KEY_D],
        "jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "crouch": [KEY_C, KEY_CTRL], "prone": [KEY_Z],
        "reload": [KEY_R], "peek_left": [KEY_Q], "peek_right": [KEY_E],
        "weapon_1": [KEY_1], "weapon_2": [KEY_2], "weapon_3": [KEY_3], "weapon_4": [KEY_4], "weapon_5": [KEY_5], "weapon_6": [KEY_6], "weapon_7": [KEY_7], "grenade": [KEY_G],
        "interact": [KEY_F], "scoreboard": [KEY_TAB],
    }
    for action in defs:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for k in defs[action]:
            var ev := InputEventKey.new()
            ev.physical_keycode = k
            InputMap.action_add_event(action, ev)

func load_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if f:
            var data = JSON.parse_string(f.get_as_text())
            if data is Dictionary:
                if data.has("settings"): settings.merge(data["settings"], true)
                if data.has("profile"): profile.merge(data["profile"], true)
                if data.has("friends"): friends = data["friends"]

func save() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify({"settings": settings, "profile": profile, "friends": friends}))

func add_friend(fname: String) -> bool:
    fname = fname.strip_edges()
    if fname == "":
        return false
    for fr in friends:
        if String(fr.get("name", "")).to_lower() == fname.to_lower():
            return false
    friends.append({"name": fname, "note": ""})
    save()
    return true

func apply_graphics() -> void:
    var tier := String(settings.get("graphics_tier", "HD"))
    Engine.max_fps = int(settings.get("fps_cap", 60))
    match tier:
        "Smooth":
            get_viewport().scaling_3d_scale = 0.7
            get_viewport().msaa_3d = Viewport.MSAA_DISABLED
        "Balanced":
            get_viewport().scaling_3d_scale = 0.85
            get_viewport().msaa_3d = Viewport.MSAA_DISABLED
        "HD":
            get_viewport().scaling_3d_scale = 1.0
            get_viewport().msaa_3d = Viewport.MSAA_2X
        "HDR":
            get_viewport().scaling_3d_scale = 1.0
            get_viewport().msaa_3d = Viewport.MSAA_4X
    match String(settings.get("aa", "MSAA2")):
        "Off":
            get_viewport().msaa_3d = Viewport.MSAA_DISABLED
            get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
        "FXAA":
            get_viewport().msaa_3d = Viewport.MSAA_DISABLED
            get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
        "MSAA2":
            get_viewport().msaa_3d = Viewport.MSAA_2X
        "MSAA4":
            get_viewport().msaa_3d = Viewport.MSAA_4X
