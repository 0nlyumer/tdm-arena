extends CanvasLayer
# Lobby / profile / settings / friends / armory / offline-room screens.
# PUBG-style placement, original art & colours (teal/orange identity).

var main_ref: Node = null
var _screens := {}
var _room_list: VBoxContainer
var _room_status: Label
var _friends_list: Label
var _preview_model: Node3D
var _refresh_t := 0.0

const ACCENT := Color(0.98, 0.55, 0.15)
const TEAL := Color(0.10, 0.75, 0.72)
const PANEL := Color(0.08, 0.11, 0.16, 0.88)

func _style(bg: Color, radius := 12, border := Color(1, 1, 1, 0.18)) -> StyleBoxFlat:
    var sb := StyleBoxFlat.new()
    sb.bg_color = bg
    sb.border_color = border
    sb.set_border_width_all(1)
    sb.set_corner_radius_all(radius)
    sb.content_margin_left = 16
    sb.content_margin_right = 16
    sb.content_margin_top = 10
    sb.content_margin_bottom = 10
    return sb

func _mk_button(parent: Node, text: String, font := 22, bg := PANEL) -> Button:
    var b := Button.new()
    b.text = text
    b.add_theme_font_size_override("font_size", font)
    b.add_theme_stylebox_override("normal", _style(bg))
    b.add_theme_stylebox_override("hover", _style(bg.lightened(0.15)))
    b.add_theme_stylebox_override("pressed", _style(ACCENT))
    b.focus_mode = Control.FOCUS_NONE
    parent.add_child(b)
    return b

func _mk_label(parent: Node, text: String, font := 20, color := Color.WHITE) -> Label:
    var l := Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", font)
    l.add_theme_color_override("font_color", color)
    parent.add_child(l)
    return l

func _place(c: Control, ax: float, ay: float, w: float, h: float) -> void:
    c.anchor_left = ax
    c.anchor_top = ay
    c.anchor_right = ax
    c.anchor_bottom = ay
    c.offset_left = -w / 2
    c.offset_right = w / 2
    c.offset_top = -h / 2
    c.offset_bottom = h / 2

func build(p_main: Node) -> void:
    main_ref = p_main
    # background
    var bg := ColorRect.new()
    bg.color = Color(0.10, 0.16, 0.22)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var bg2 := ColorRect.new()
    bg2.color = Color(0.13, 0.23, 0.30, 0.85)
    bg2.anchor_top = 0.55
    bg2.anchor_right = 1.0
    bg2.anchor_bottom = 1.0
    add_child(bg2)
    var title := _mk_label(self, "TDM ARENA", 30, TEAL)
    _place(title, 0.5, 0.045, 600, 44)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    _build_lobby()
    _build_profile()
    _build_settings()
    _build_friends()
    _build_armory()
    _build_offline()
    show_screen("lobby")

func _new_screen(sname: String) -> Control:
    var c := Control.new()
    c.set_anchors_preset(Control.PRESET_FULL_RECT)
    c.visible = false
    add_child(c)
    _screens[sname] = c
    return c

func show_screen(sname: String) -> void:
    for k in _screens:
        _screens[k].visible = k == sname
    if sname == "offline":
        Net.start_discovery()
    else:
        Net.stop_discovery()
    if sname == "friends":
        _refresh_friends()

func _build_lobby() -> void:
    var s := _new_screen("lobby")
    # profile top-left
    var prof := _mk_button(s, "", 18)
    _place(prof, 0.115, 0.10, 270, 74)
    prof.text = "◉ " + String(GS.profile["name"]) + "   Lv." + str(GS.profile["level"]) + "\nID " + String(GS.profile["id"])
    prof.pressed.connect(func(): show_screen("profile"))
    # currency top-right
    var coins := _mk_label(s, "⬢ " + str(GS.profile["coins"]) + "    ◆ " + str(GS.profile["gems"]), 22, Color(1, 0.85, 0.4))
    _place(coins, 0.87, 0.07, 300, 36)
    coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    var settings_b := _mk_button(s, "⚙", 26)
    _place(settings_b, 0.955, 0.16, 64, 64)
    settings_b.pressed.connect(func(): show_screen("settings"))

    # character preview centre-right
    var container := SubViewportContainer.new()
    container.stretch = true
    _place(container, 0.60, 0.52, 460, 600)
    s.add_child(container)
    var vp := SubViewport.new()
    vp.size = Vector2i(460, 600)
    vp.transparent_bg = true
    vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    container.add_child(vp)
    var cam := Camera3D.new()
    cam.position = Vector3(0, 1.35, 3.4)
    cam.look_at(Vector3(0, 0.95, 0))
    vp.add_child(cam)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-40, -30, 0)
    light.light_energy = 1.3
    vp.add_child(light)
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0, 0, 0, 0)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.7, 0.75, 0.85)
    env.ambient_light_energy = 0.8
    we.environment = env
    vp.add_child(we)
    _preview_model = Node3D.new()
    vp.add_child(_preview_model)
    var packed = load("res://assets/soldier.glb")
    if packed:
        var inst: Node3D = packed.instantiate()
        inst.scale = Vector3.ONE * 0.95
        _preview_model.add_child(inst)
        var gun_packed = load("res://assets/rifle_ar.glb")
        if gun_packed:
            var gun: Node3D = gun_packed.instantiate()
            gun.scale = Vector3.ONE * 0.32
            gun.position = Vector3(0.32, 1.15, 0.25)
            gun.rotation = Vector3(0.2, 0.5, 0)
            _preview_model.add_child(gun)
    var name_plate := _mk_label(s, String(GS.profile["name"]), 24, Color.WHITE)
    _place(name_plate, 0.60, 0.885, 400, 36)
    name_plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    # START + mode card left
    var start := _mk_button(s, "▶  START", 40, ACCENT)
    _place(start, 0.16, 0.52, 330, 96)
    start.pressed.connect(func(): main_ref.start_match("bots"))
    var mode_card := PanelContainer.new()
    mode_card.add_theme_stylebox_override("panel", _style(PANEL, 12, TEAL))
    _place(mode_card, 0.16, 0.665, 330, 92)
    s.add_child(mode_card)
    var mv := VBoxContainer.new()
    mode_card.add_child(mv)
    _mk_label(mv, "TDM 4v4 — Depot Yard", 22, TEAL)
    _mk_label(mv, "TPP · First to 40 · vs Bots", 16, Color(1, 1, 1, 0.75))
    var offline_b := _mk_button(s, "📶  OFFLINE ROOM (LAN)", 22, Color(0.10, 0.35, 0.38, 0.95))
    _place(offline_b, 0.16, 0.775, 330, 64)
    offline_b.pressed.connect(func(): show_screen("offline"))
    var online_b := _mk_button(s, "🌐  ONLINE (soon)", 20)
    _place(online_b, 0.16, 0.865, 330, 56)
    online_b.disabled = true

    # bottom nav
    var nav := HBoxContainer.new()
    nav.alignment = BoxContainer.ALIGNMENT_CENTER
    nav.add_theme_constant_override("separation", 14)
    nav.anchor_left = 0.5
    nav.anchor_right = 0.5
    nav.anchor_top = 1.0
    nav.anchor_bottom = 1.0
    nav.offset_left = -420
    nav.offset_right = 420
    nav.offset_top = -72
    nav.offset_bottom = -14
    s.add_child(nav)
    for item in [["ARMORY", "armory"], ["FRIENDS", "friends"], ["PROFILE", "profile"], ["SETTINGS", "settings"]]:
        var b := _mk_button(nav, item[0], 20)
        b.custom_minimum_size = Vector2(190, 54)
        var target: String = item[1]
        b.pressed.connect(func(): show_screen(target))

func _panel_screen(sname: String, title: String) -> VBoxContainer:
    var s := _new_screen(sname)
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _style(PANEL, 16, TEAL))
    _place(panel, 0.5, 0.52, 760, 600)
    s.add_child(panel)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 12)
    panel.add_child(vb)
    var t := _mk_label(vb, title, 32, TEAL)
    t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var back := _mk_button(s, "◀ BACK", 20)
    _place(back, 0.08, 0.07, 150, 52)
    back.pressed.connect(func(): show_screen("lobby"))
    return vb

func _build_profile() -> void:
    var vb := _panel_screen("profile", "PROFILE")
    var p := GS.profile
    var kd := 0.0
    if int(p["deaths"]) > 0:
        kd = float(p["kills"]) / float(p["deaths"])
    var rows := [
        ["Name", String(p["name"])], ["ID", String(p["id"])], ["Level", str(p["level"])],
        ["Matches", str(p["matches"])], ["Wins", str(p["wins"])],
        ["Kills", str(p["kills"])], ["Deaths", str(p["deaths"])],
        ["K/D", "%.2f" % kd], ["Headshots", str(p["headshots"])],
        ["Tier", "Gold III"], ["Clan", "—"],
    ]
    for r in rows:
        var h := HBoxContainer.new()
        vb.add_child(h)
        var a := _mk_label(h, r[0], 22, Color(1, 1, 1, 0.65))
        a.custom_minimum_size.x = 260
        _mk_label(h, r[1], 22, Color.WHITE)

func _build_settings() -> void:
    var vb := _panel_screen("settings", "SETTINGS")
    var tabs := HBoxContainer.new()
    tabs.add_theme_constant_override("separation", 8)
    vb.add_child(tabs)
    var pages := {}
    var content := VBoxContainer.new()
    vb.add_child(content)
    for tab_name in ["Basic", "Controls", "Sensitivity", "Graphics", "Audio", "Crosshair"]:
        var page := VBoxContainer.new()
        page.add_theme_constant_override("separation", 10)
        page.visible = tab_name == "Basic"
        content.add_child(page)
        pages[tab_name] = page
        var b := _mk_button(tabs, tab_name, 18)
        b.custom_minimum_size = Vector2(118, 44)
        b.pressed.connect(func():
            for k in pages:
                pages[k].visible = k == tab_name)
    # --- Basic ---
    var basic: VBoxContainer = pages["Basic"]
    _mk_label(basic, "Player name", 19, Color(1, 1, 1, 0.7))
    var name_edit := LineEdit.new()
    name_edit.text = String(GS.profile["name"])
    name_edit.add_theme_font_size_override("font_size", 22)
    name_edit.text_changed.connect(func(t):
        GS.profile["name"] = t
        GS.save())
    basic.add_child(name_edit)
    _add_check(basic, "Aim assist", "aim_assist")
    _add_check(basic, "Peek & Fire", "peek_fire")
    _add_check(basic, "Left fire button (claw)", "left_fire")
    _add_check(basic, "ADS hold (off = tap toggle)", "", func(on): GS.settings["ads_mode"] = "hold" if on else "tap", String(GS.settings["ads_mode"]) == "hold")
    _add_check(basic, "FPP camera (off = TPP)", "fpp")
    _add_slider(basic, "Camera FOV", "fov", 60.0, 100.0)
    _add_option(basic, "Gyroscope", "gyro_mode", ["off", "scope", "always"])
    # --- Controls ---
    var controls: VBoxContainer = pages["Controls"]
    _add_option(controls, "Layout preset", "layout_preset", ["classic", "arena", "claw"], func(v):
        if v == "claw":
            GS.settings["left_fire"] = true
        GS.save())
    _add_slider(controls, "Button opacity", "button_opacity", 0.25, 1.0)
    _add_slider(controls, "Button size", "button_scale", 0.7, 1.4)
    _mk_label(controls, "Drag-to-customize layout: next update. Presets + size/opacity abhi live hain.", 16, Color(1, 1, 1, 0.6))
    _mk_label(controls, "PC: WASD move · Mouse look · LMB fire · RMB ADS · Q/E peek · C crouch · Z prone · R reload · 1-7 weapons · G grenade", 16, Color(1, 1, 1, 0.6))
    # --- Sensitivity ---
    var sens: VBoxContainer = pages["Sensitivity"]
    _add_slider(sens, "Camera (TPP no scope)", "sens_tpp", 0.2, 2.5)
    _add_slider(sens, "ADS red dot / holo", "sens_reddot", 0.1, 1.5)
    _add_slider(sens, "ADS 2x", "sens_2x", 0.1, 1.2)
    _add_slider(sens, "ADS 4x", "sens_4x", 0.05, 1.0)
    _add_slider(sens, "ADS 8x", "sens_8x", 0.05, 0.8)
    _add_slider(sens, "Gyroscope sensitivity", "gyro_sens", 0.5, 6.0)
    # --- Graphics ---
    var gfx: VBoxContainer = pages["Graphics"]
    _add_option(gfx, "Quality tier", "graphics_tier", ["Smooth", "Balanced", "HD", "HDR"], func(_v): GS.apply_graphics())
    _add_option(gfx, "Frame rate", "fps_cap", [30, 60, 90, 120], func(_v): GS.apply_graphics())
    _add_option(gfx, "Anti-aliasing", "aa", ["Off", "FXAA", "MSAA2", "MSAA4"], func(_v): GS.apply_graphics())
    _add_option(gfx, "Style", "style", ["Classic", "Colorful", "Realistic", "Movie"])
    _add_check(gfx, "Shadows", "shadows")
    _add_slider(gfx, "Brightness", "brightness", 0.6, 1.4)
    # --- Audio ---
    var audio: VBoxContainer = pages["Audio"]
    _add_slider(audio, "Master volume", "master_volume", 0.0, 1.0, func(_v): GS.apply_audio())
    _add_slider(audio, "SFX volume", "sfx_volume", 0.0, 1.0, func(_v): GS.apply_audio())
    _add_slider(audio, "Music volume", "music_volume", 0.0, 1.0, func(_v): GS.apply_audio())
    # --- Crosshair ---
    var cross: VBoxContainer = pages["Crosshair"]
    _add_option(cross, "Colour", "crosshair_color", ["green", "red", "cyan", "yellow", "white"])
    _add_option(cross, "Style", "crosshair_style", ["cross", "dot", "circle"])
    _add_slider(cross, "Size", "crosshair_size", 0.5, 2.0)

func _add_check(parent: VBoxContainer, title: String, key: String, on_change := Callable(), initial := false) -> void:
    var cb := CheckBox.new()
    cb.text = title
    cb.button_pressed = bool(GS.settings[key]) if key != "" else initial
    cb.add_theme_font_size_override("font_size", 20)
    cb.toggled.connect(func(on):
        if key != "":
            GS.settings[key] = on
        if on_change.is_valid():
            on_change.call(on)
        GS.save())
    parent.add_child(cb)

func _add_option(parent: VBoxContainer, title: String, key: String, options: Array, on_change := Callable()) -> void:
    var row := HBoxContainer.new()
    parent.add_child(row)
    var l := _mk_label(row, title, 19, Color(1, 1, 1, 0.7))
    l.custom_minimum_size.x = 300
    var ob := OptionButton.new()
    for o in options:
        ob.add_item(str(o))
    var cur = GS.settings.get(key)
    ob.selected = max(0, options.find(cur))
    ob.add_theme_font_size_override("font_size", 20)
    ob.custom_minimum_size.x = 240
    ob.item_selected.connect(func(i):
        GS.settings[key] = options[i]
        if on_change.is_valid():
            on_change.call(options[i])
        GS.save())
    row.add_child(ob)

func _add_slider(vb: VBoxContainer, title: String, key: String, mn: float, mx: float, on_change := Callable()) -> void:
    var row := HBoxContainer.new()
    vb.add_child(row)
    var l := _mk_label(row, title, 19, Color(1, 1, 1, 0.7))
    l.custom_minimum_size.x = 300
    var slider := HSlider.new()
    slider.min_value = mn
    slider.max_value = mx
    slider.step = 0.05
    slider.value = float(GS.settings[key])
    slider.custom_minimum_size = Vector2(300, 36)
    row.add_child(slider)
    var val := _mk_label(row, "%.2f" % slider.value, 19)
    slider.value_changed.connect(func(v):
        GS.settings[key] = v
        val.text = "%.2f" % v
        if on_change.is_valid():
            on_change.call(v)
        GS.save())

func _build_friends() -> void:
    var vb := _panel_screen("friends", "FRIENDS")
    _friends_list = _mk_label(vb, "", 22)
    _friends_list.custom_minimum_size.y = 260
    var row := HBoxContainer.new()
    vb.add_child(row)
    var edit := LineEdit.new()
    edit.placeholder_text = "Friend name…"
    edit.add_theme_font_size_override("font_size", 22)
    edit.custom_minimum_size.x = 420
    row.add_child(edit)
    var add := _mk_button(row, "ADD FRIEND", 20, ACCENT)
    add.pressed.connect(func():
        if GS.add_friend(edit.text):
            edit.text = ""
            _refresh_friends())

func _refresh_friends() -> void:
    if _friends_list == null:
        return
    if GS.friends.is_empty():
        _friends_list.text = "No friends yet.\nPlay an offline room and add your dost here."
    else:
        var text := ""
        for fr in GS.friends:
            text += "●  " + String(fr.get("name", "")) + "\n"
        _friends_list.text = text

func _build_armory() -> void:
    var vb := _panel_screen("armory", "ARMORY — LOADOUT")
    for id in Weapons.LOADOUT + ["buzzsaw"]:
        var d := Weapons.get_data(id)
        var dps := float(d["damage"]) * int(d["pellets"]) / float(d["interval"])
        _mk_label(vb, String(d["name"]) + "  ·  " + String(d["kind"]) +
            "   DMG " + str(int(d["damage"])) + (("×" + str(d["pellets"])) if int(d["pellets"]) > 1 else "") +
            "   MAG " + str(d["mag"]) + "   DPS ~" + str(int(dps)), 21,
            Color(1, 0.85, 0.45) if id == "buzzsaw" else Color.WHITE)
    _mk_label(vb, "LMG-249 Buzzsaw spawns at map centre — contest it!", 17, Color(1, 1, 1, 0.65))

func _build_offline() -> void:
    var vb := _panel_screen("offline", "OFFLINE ROOM — LAN / HOTSPOT")
    _mk_label(vb, "Same Wi-Fi ya aik phone ka hotspot. Internet nahi chahiye.", 17, Color(1, 1, 1, 0.7))
    var host_b := _mk_button(vb, "CREATE ROOM (HOST)", 24, ACCENT)
    host_b.pressed.connect(func():
        var err := Net.host_game(String(GS.profile["name"]) + "'s Room")
        if err == OK:
            _room_status.text = "Room live! Dost ko ye IP batao: " + ", ".join(Net.get_local_ips()) + "\nPhir START MATCH dabao — dost beech match mein join kar lega."
        else:
            _room_status.text = "Host failed (error " + str(err) + ")")
    var start_b := _mk_button(vb, "START MATCH (HOST + BOTS)", 24, Color(0.10, 0.35, 0.38, 0.95))
    start_b.pressed.connect(func():
        if Net.is_host:
            main_ref.start_match("lan_host")
        else:
            _room_status.text = "Pehle CREATE ROOM dabao.")
    _room_status = _mk_label(vb, "", 18, Color(1, 0.9, 0.6))
    _room_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _mk_label(vb, "Nearby rooms (auto-search):", 19, TEAL)
    _room_list = VBoxContainer.new()
    vb.add_child(_room_list)
    var row := HBoxContainer.new()
    vb.add_child(row)
    var ip_edit := LineEdit.new()
    ip_edit.placeholder_text = "Host IP, e.g. 192.168.1.5"
    ip_edit.add_theme_font_size_override("font_size", 22)
    ip_edit.custom_minimum_size.x = 380
    row.add_child(ip_edit)
    var join_b := _mk_button(row, "JOIN BY IP", 20, ACCENT)
    join_b.pressed.connect(func(): _join(ip_edit.text.strip_edges()))

func _join(ip: String) -> void:
    if ip == "":
        _room_status.text = "IP likho pehle."
        return
    var err := Net.join_game(ip)
    if err != OK:
        _room_status.text = "Join failed (error " + str(err) + ")"
        return
    _room_status.text = "Connecting to " + ip + "…"
    var ok := await _wait_connected(6.0)
    if ok:
        main_ref.start_match("lan_client")
    else:
        _room_status.text = "Connect nahi hua — IP / Wi-Fi check karo."
        Net.leave()

func _wait_connected(timeout: float) -> bool:
    var t := 0.0
    while t < timeout:
        if multiplayer.get_peers().size() > 0:
            return true
        await get_tree().create_timer(0.2).timeout
        t += 0.2
    return false

func _process(delta: float) -> void:
    if _preview_model:
        _preview_model.rotation.y += delta * 0.5
    if _screens.get("offline") and _screens["offline"].visible:
        _refresh_t -= delta
        if _refresh_t <= 0.0:
            _refresh_t = 1.2
            for c in _room_list.get_children():
                c.queue_free()
            if Net.rooms.is_empty():
                _mk_label(_room_list, "Searching… (koi room nahi mila abhi)", 17, Color(1, 1, 1, 0.6))
            for ip in Net.rooms:
                var info: Dictionary = Net.rooms[ip]
                var b := _mk_button(_room_list, String(info["name"]) + "  ·  " + str(info["players"]) + " players  ·  " + ip, 19)
                b.pressed.connect(func(): _join(ip))
