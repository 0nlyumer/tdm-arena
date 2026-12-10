extends CanvasLayer
# PUBG-style HUD placement (original art): joystick BL, fire R, ADS/peek above,
# jump/crouch/prone far-right stack, health bottom-centre, minimap TR,
# compass top-centre, score top-centre, team list + killfeed top-left.

var match_ref: Node = null
var _built := false
var _health_bar: ProgressBar
var _health_label: Label
var _score_label: Label
var _compass_label: Label
var _weapon_label: Label
var _ammo_label: Label
var _killfeed: VBoxContainer
var _team_list: Label
var _hitmarker: Label
var _scope: Control
var _respawn_label: Label
var _end_panel: PanelContainer
var _end_label: Label
var _joystick: Control
var _weapon_buttons := {}
var _fps_label: Label

const JoystickScript := preload("res://scripts/joystick.gd")
const MinimapScript := preload("res://scripts/minimap.gd")

func _btn(text: String, ax: float, ay: float, w: float, h: float, font := 20) -> Button:
    w *= float(GS.settings.get("button_scale", 1.0))
    h *= float(GS.settings.get("button_scale", 1.0))
    var b := Button.new()
    b.modulate.a = float(GS.settings.get("button_opacity", 0.85))
    b.text = text
    b.anchor_left = ax
    b.anchor_top = ay
    b.anchor_right = ax
    b.anchor_bottom = ay
    b.offset_left = -w / 2
    b.offset_top = -h / 2
    b.offset_right = w / 2
    b.offset_bottom = h / 2
    b.add_theme_font_size_override("font_size", font)
    var sb := StyleBoxFlat.new()
    sb.bg_color = Color(0.10, 0.12, 0.16, 0.55)
    sb.border_color = Color(1, 1, 1, 0.45)
    sb.set_border_width_all(2)
    sb.set_corner_radius_all(int(minf(w, h) / 2.0))
    b.add_theme_stylebox_override("normal", sb)
    var sb2 := sb.duplicate()
    sb2.bg_color = Color(0.95, 0.72, 0.18, 0.75)
    b.add_theme_stylebox_override("pressed", sb2)
    b.add_theme_stylebox_override("hover", sb)
    b.focus_mode = Control.FOCUS_NONE
    add_child(b)
    return b

func _label(text: String, ax: float, ay: float, font := 20, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
    var l := Label.new()
    l.text = text
    l.anchor_left = ax
    l.anchor_top = ay
    l.anchor_right = ax
    l.anchor_bottom = ay
    l.offset_left = -260
    l.offset_right = 260
    l.offset_top = -16
    l.offset_bottom = 16
    l.horizontal_alignment = align
    l.add_theme_font_size_override("font_size", font)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
    l.add_theme_constant_override("shadow_offset_x", 1)
    l.add_theme_constant_override("shadow_offset_y", 1)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(l)
    return l

func build(p_match: Node) -> void:
    match_ref = p_match
    var p: Player = match_ref.local_player

    # crosshair (settings: colour / size / style)
    var ch_colors := {"green": Color(0.4, 1, 0.4, 0.95), "red": Color(1, 0.25, 0.2, 0.95),
        "cyan": Color(0.3, 0.95, 1, 0.95), "yellow": Color(1, 0.9, 0.3, 0.95), "white": Color(1, 1, 1, 0.95)}
    var ch_col: Color = ch_colors.get(String(GS.settings.get("crosshair_color", "green")), Color.GREEN)
    var ch_size := float(GS.settings.get("crosshair_size", 1.0))
    var ch_style := String(GS.settings.get("crosshair_style", "cross"))
    if ch_style == "dot" or ch_style == "circle":
        var dot := _label("○" if ch_style == "circle" else "•", 0.5, 0.5, int(34 * ch_size), ch_col)
        dot.offset_top = -24
    var ch_rects := [[-14, -1, 10, 2], [4, -1, 10, 2], [-1, -14, 2, 10], [-1, 4, 2, 10]] if ch_style == "cross" else []
    for rect in ch_rects:
        var c := ColorRect.new()
        c.color = ch_col
        c.anchor_left = 0.5
        c.anchor_top = 0.5
        c.anchor_right = 0.5
        c.anchor_bottom = 0.5
        c.offset_left = rect[0] * ch_size
        c.offset_top = rect[1] * ch_size
        c.offset_right = (rect[0] + rect[2]) * ch_size
        c.offset_bottom = (rect[1] + rect[3]) * ch_size
        c.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(c)
    _hitmarker = _label("✕", 0.5, 0.5, 30, Color(1, 0.3, 0.2))
    _hitmarker.modulate.a = 0.0

    # scope overlay (sniper ADS)
    _scope = Control.new()
    _scope.set_anchors_preset(Control.PRESET_FULL_RECT)
    _scope.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _scope.visible = false
    add_child(_scope)
    for r in [[0.0, 0.0, 0.30, 1.0], [0.70, 0.0, 0.30, 1.0], [0.30, 0.0, 0.40, 0.18], [0.30, 0.82, 0.40, 0.18]]:
        var c := ColorRect.new()
        c.color = Color(0, 0, 0, 0.92)
        c.anchor_left = r[0]
        c.anchor_top = r[1]
        c.anchor_right = r[0] + r[2]
        c.anchor_bottom = r[1] + r[3]
        c.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _scope.add_child(c)

    # top centre: compass + score
    _compass_label = _label("N", 0.5, 0.035, 22, Color(1, 1, 1, 0.9))
    _score_label = _label("0  —  0", 0.5, 0.085, 34, Color.WHITE)
    _label("FIRST TO " + str(match_ref.target_score), 0.5, 0.125, 14, Color(1, 1, 1, 0.7))

    # top-left team list + killfeed
    _team_list = _label("", 0.02, 0.03, 16, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
    _team_list.offset_left = 8
    _team_list.offset_right = 320
    _team_list.offset_bottom = 110
    _team_list.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    _killfeed = VBoxContainer.new()
    _killfeed.anchor_left = 0.02
    _killfeed.anchor_top = 0.20
    _killfeed.offset_left = 8
    _killfeed.offset_right = 460
    _killfeed.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_killfeed)

    # minimap top-right
    var mm := Control.new()
    mm.set_script(MinimapScript)
    mm.anchor_left = 1.0
    mm.anchor_right = 1.0
    mm.offset_left = -176
    mm.offset_right = -16
    mm.offset_top = 14
    mm.offset_bottom = 114
    add_child(mm)
    mm.match_ref = match_ref
    set_meta("minimap", mm)
    _fps_label = _label("", 0.93, 0.175, 14, Color(1, 1, 1, 0.75))

    # joystick bottom-left
    _joystick = Control.new()
    _joystick.set_script(JoystickScript)
    _joystick.anchor_top = 1.0
    _joystick.anchor_bottom = 1.0
    _joystick.offset_left = 30
    _joystick.offset_right = 250
    _joystick.offset_top = -250
    _joystick.offset_bottom = -30
    add_child(_joystick)

    # fire buttons
    var fire := _btn("FIRE", 0.885, 0.68, 128, 128, 24)
    fire.button_down.connect(func(): p.touch_fire = true)
    fire.button_up.connect(func(): p.touch_fire = false)
    if bool(GS.settings.get("left_fire", false)):
        var lf := _btn("FIRE", 0.085, 0.30, 104, 104, 20)
        lf.button_down.connect(func(): p.touch_fire = true)
        lf.button_up.connect(func(): p.touch_fire = false)

    # ADS / peek
    var ads_b := _btn("ADS", 0.795, 0.47, 84, 84, 19)
    if String(GS.settings.get("ads_mode", "tap")) == "hold":
        ads_b.button_down.connect(func(): p.touch_ads = true)
        ads_b.button_up.connect(func(): p.touch_ads = false)
    else:
        ads_b.pressed.connect(func(): p.touch_ads = not p.touch_ads)
    var peek_l := _btn("◀", 0.735, 0.335, 62, 62, 22)
    peek_l.button_down.connect(func(): p.peek = -1.0)
    peek_l.button_up.connect(func(): p.peek = 0.0)
    var peek_r := _btn("▶", 0.825, 0.335, 62, 62, 22)
    peek_r.button_down.connect(func(): p.peek = 1.0)
    peek_r.button_up.connect(func(): p.peek = 0.0)

    # right stack jump/crouch/prone
    var jump_b := _btn("JUMP", 0.955, 0.46, 76, 76, 15)
    jump_b.button_down.connect(func(): p.touch_jump = true)
    var crouch_b := _btn("CROUCH", 0.955, 0.60, 76, 76, 14)
    crouch_b.pressed.connect(func(): p.set_stance("stand" if p.stance == "crouch" else "crouch"))
    var prone_b := _btn("PRONE", 0.955, 0.74, 76, 76, 14)
    prone_b.pressed.connect(func(): p.set_stance("stand" if p.stance == "prone" else "prone"))
    var reload_b := _btn("RELOAD", 0.685, 0.80, 92, 62, 15)
    reload_b.pressed.connect(func(): p.start_reload())

    # health bottom-centre
    _health_bar = ProgressBar.new()
    _health_bar.min_value = 0
    _health_bar.max_value = 100
    _health_bar.value = 100
    _health_bar.show_percentage = false
    _health_bar.anchor_left = 0.5
    _health_bar.anchor_right = 0.5
    _health_bar.anchor_top = 1.0
    _health_bar.anchor_bottom = 1.0
    _health_bar.offset_left = -190
    _health_bar.offset_right = 190
    _health_bar.offset_top = -118
    _health_bar.offset_bottom = -100
    var bg := StyleBoxFlat.new()
    bg.bg_color = Color(0, 0, 0, 0.55)
    bg.set_corner_radius_all(6)
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color(0.92, 0.92, 0.92)
    fill.set_corner_radius_all(6)
    _health_bar.add_theme_stylebox_override("background", bg)
    _health_bar.add_theme_stylebox_override("fill", fill)
    _health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_health_bar)
    _health_label = _label("100", 0.5, 0.895, 16, Color.WHITE)

    # weapon slots bottom-centre
    _weapon_label = _label("", 0.5, 0.925, 19, Color(1, 0.9, 0.5))
    _ammo_label = _label("", 0.625, 0.925, 26, Color.WHITE)
    # sprint lock (above joystick) + grenade
    var sprint_b := _btn("SPRINT", 0.12, 0.50, 92, 62, 15)
    sprint_b.toggle_mode = true
    sprint_b.toggled.connect(func(on): p.touch_sprint = on)
    var grenade_b := _btn("💣 x2", 0.685, 0.665, 92, 72, 18)
    grenade_b.pressed.connect(func(): p.throw_grenade())
    set_meta("grenade_btn", grenade_b)
    var slot_x := [0.315, 0.377, 0.439, 0.501, 0.563, 0.625, 0.687]
    for i in range(Weapons.LOADOUT.size()):
        var wid: String = Weapons.LOADOUT[i]
        var b := _btn(Weapons.get_data(wid)["name"].split(" ")[0], slot_x[i], 0.972, 76, 40, 14)
        b.pressed.connect(func(): p.switch_weapon(wid))
        _weapon_buttons[wid] = b

    _respawn_label = _label("", 0.5, 0.42, 34, Color(1, 0.45, 0.35))
    _respawn_label.visible = false

    # match end panel
    _end_panel = PanelContainer.new()
    _end_panel.anchor_left = 0.5
    _end_panel.anchor_top = 0.5
    _end_panel.anchor_right = 0.5
    _end_panel.anchor_bottom = 0.5
    _end_panel.offset_left = -300
    _end_panel.offset_right = 300
    _end_panel.offset_top = -230
    _end_panel.offset_bottom = 230
    var psb := StyleBoxFlat.new()
    psb.bg_color = Color(0.07, 0.09, 0.13, 0.94)
    psb.border_color = Color(0.95, 0.72, 0.18)
    psb.set_border_width_all(2)
    psb.set_corner_radius_all(14)
    _end_panel.add_theme_stylebox_override("panel", psb)
    _end_panel.visible = false
    add_child(_end_panel)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 12)
    _end_panel.add_child(vb)
    _end_label = Label.new()
    _end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _end_label.add_theme_font_size_override("font_size", 24)
    vb.add_child(_end_label)
    var back := Button.new()
    back.text = "BACK TO LOBBY"
    back.add_theme_font_size_override("font_size", 24)
    back.pressed.connect(func(): match_ref.exit_to_lobby())
    vb.add_child(back)

    _built = true
    set_health(100)
    set_weapon()
    set_score(0, 0)

func _process(_delta: float) -> void:
    if not _built or match_ref == null or match_ref.local_player == null:
        return
    var p: Player = match_ref.local_player
    if _joystick.value != Vector2.ZERO:
        p.touch_move = _joystick.value
        set_meta("joy_active", true)
    elif has_meta("joy_active") and get_meta("joy_active"):
        p.touch_move = Vector2.ZERO
        set_meta("joy_active", false)
    _scope.visible = p.ads and p.weapon_id == "marksman" and p.alive
    var dirs := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    var heading := fposmod(-rad_to_deg(p.yaw), 360.0)
    _compass_label.text = dirs[int(round(heading / 45.0)) % 8] + "  " + str(int(heading)) + "°"
    _fps_label.text = str(Engine.get_frames_per_second()) + " FPS"
    var mm: Control = get_meta("minimap")
    if mm:
        mm.queue_redraw()
    if _hitmarker.modulate.a > 0.0:
        _hitmarker.modulate.a = maxf(0.0, _hitmarker.modulate.a - _delta * 3.0)

func set_health(h: float) -> void:
    if not _built:
        return
    _health_bar.value = h
    _health_label.text = str(int(ceil(h)))
    var fill: StyleBoxFlat = _health_bar.get_theme_stylebox("fill")
    fill.bg_color = Color(0.92, 0.92, 0.92) if h > 35 else Color(0.95, 0.30, 0.22)

func set_weapon() -> void:
    if not _built:
        return
    var p: Player = match_ref.local_player
    var data := Weapons.get_data(p.weapon_id)
    _weapon_label.text = String(data["name"]) + ("  (reloading…)" if p.is_reloading() else "")
    _ammo_label.text = str(int(p.ammo[p.weapon_id])) + " / ∞"
    if has_meta("grenade_btn"):
        (get_meta("grenade_btn") as Button).text = "💣 x" + str(p.grenades)

func set_score(a: int, b: int) -> void:
    if not _built:
        return
    _score_label.text = str(a) + "   —   " + str(b)

func set_team_list(text: String) -> void:
    if not _built:
        return
    _team_list.text = text

func add_killfeed(text: String, color: Color) -> void:
    if not _built:
        print("[FEED] ", text)
        return
    var l := Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", 17)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
    l.add_theme_constant_override("shadow_offset_x", 1)
    l.add_theme_constant_override("shadow_offset_y", 1)
    _killfeed.add_child(l)
    while _killfeed.get_child_count() > 5:
        _killfeed.get_child(0).queue_free()
    var tw := create_tween()
    tw.tween_interval(4.0)
    tw.tween_property(l, "modulate:a", 0.0, 0.8)
    tw.tween_callback(l.queue_free)

func show_hitmarker(kill: bool) -> void:
    _hitmarker.modulate = Color(1, 0.25, 0.15, 1) if kill else Color(1, 1, 1, 1)

func show_respawn(text: String) -> void:
    _respawn_label.text = text
    _respawn_label.visible = text != ""

func show_end(text: String) -> void:
    _end_label.text = text
    _end_panel.visible = true
