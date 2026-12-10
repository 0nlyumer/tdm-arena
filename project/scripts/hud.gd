extends CanvasLayer
# PUBG-style HUD placement (original art). Every button/group is positioned,
# sized and faded from the saved HUD layout (GS.hud_layout(), edited in
# hud_editor.gd); fixed elements: compass, score, team list, kill feed,
# crosshair. Also: pause overlay (⚙) and backpack panel (🎒, HUD-side meds).

var match_ref: Node = null
var _built := false
var _elements := {}          # layout id -> Control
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
var _pause_panel: PanelContainer
var _bag_panel: PanelContainer
var _bag_label: Label
var _fire_held := false
var _peek_fire_held := false
# HUD-side backpack state (meds). HOOK: proper server-validated healing in
# LAN needs a match.gd RPC; offline/host this writes player.health directly.
var _bandages := 3
var _medkits := 1
var _heal_cooldown := 0.0

const JoystickScript := preload("res://scripts/joystick.gd")
const MinimapScript := preload("res://scripts/minimap.gd")
const HudEditorScript := preload("res://scripts/hud_editor.gd")
const UiLayout := preload("res://scripts/ui_layout.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

func _btn(id: String, text: String, font := 20) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font)
	b.set_meta("base_font", font)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.12, 0.16, 0.55)
	sb.border_color = Color(1, 1, 1, 0.45)
	sb.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", sb)
	var sb2 := sb.duplicate() as StyleBoxFlat
	sb2.bg_color = Color(0.95, 0.72, 0.18, 0.75)
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_stylebox_override("hover", sb)
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	_elements[id] = b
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

# Position/size/opacity every registered element from the saved layout.
func _apply_layout() -> void:
	var layout := GS.hud_layout()
	var gscale := float(GS.settings.get("button_scale", 1.0))
	for id in _elements:
		var c: Control = _elements[id]
		var def: Dictionary = UiLayout.ELEMENTS[id]
		var e: Dictionary = layout[id]
		var w := float(def["w"]) * float(e["s"]) * gscale
		var h := float(def["h"]) * float(e["s"]) * gscale
		c.anchor_left = float(e["x"])
		c.anchor_top = float(e["y"])
		c.anchor_right = float(e["x"])
		c.anchor_bottom = float(e["y"])
		c.offset_left = -w / 2
		c.offset_top = -h / 2
		c.offset_right = w / 2
		c.offset_bottom = h / 2
		c.modulate.a = float(e["o"])
		if c is Button:
			var bf := int(c.get_meta("base_font", 20))
			(c as Button).add_theme_font_size_override("font_size",
				int(clampf(bf * float(e["s"]) * gscale, 10.0, 40.0)))
			for state in ["normal", "pressed", "hover"]:
				var sb := (c as Button).get_theme_stylebox(state) as StyleBoxFlat
				if sb:
					sb.set_corner_radius_all(int(minf(w, h) / 2.0))
		if id == "health" or id == "weapons":
			# groups keep base size and scale as a whole around their centre
			c.offset_left = -float(def["w"]) / 2
			c.offset_right = float(def["w"]) / 2
			c.offset_top = -float(def["h"]) / 2
			c.offset_bottom = float(def["h"]) / 2
			c.pivot_offset = Vector2(float(def["w"]), float(def["h"])) / 2
			c.scale = Vector2.ONE * float(e["s"]) * gscale
	if _elements.has("fire_left"):
		(_elements["fire_left"] as Control).visible = bool(GS.settings.get("left_fire", false))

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

	# top centre: compass + score (fixed)
	_compass_label = _label("N", 0.5, 0.035, 22, Color(1, 1, 1, 0.9))
	_score_label = _label("0  —  0", 0.5, 0.085, 34, Color.WHITE)
	_label("FIRST TO " + str(match_ref.target_score), 0.5, 0.125, 14, Color(1, 1, 1, 0.7))

	# top-left team list + killfeed (fixed)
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

	# minimap (layout element)
	var mm := Control.new()
	mm.set_script(MinimapScript)
	add_child(mm)
	mm.match_ref = match_ref
	_elements["minimap"] = mm
	set_meta("minimap", mm)
	_fps_label = _label("", 0.93, 0.175, 14, Color(1, 1, 1, 0.75))
	_fps_label.visible = bool(GS.settings.get("show_fps", true))

	# joystick (layout element)
	_joystick = Control.new()
	_joystick.set_script(JoystickScript)
	add_child(_joystick)
	_elements["joystick"] = _joystick

	# fire buttons (left fire only shown when enabled in settings)
	var fire := _btn("fire", "FIRE", 24)
	fire.button_down.connect(func(): _fire_held = true; _update_fire(p))
	fire.button_up.connect(func(): _fire_held = false; _update_fire(p))
	var lf := _btn("fire_left", "FIRE", 20)
	lf.button_down.connect(func(): _fire_held = true; _update_fire(p))
	lf.button_up.connect(func(): _fire_held = false; _update_fire(p))

	# ADS / peek (peek & fire: holding peek also fires, if enabled)
	var ads_b := _btn("ads", "ADS", 19)
	if String(GS.settings.get("ads_mode", "tap")) == "hold":
		ads_b.button_down.connect(func(): p.touch_ads = true)
		ads_b.button_up.connect(func(): p.touch_ads = false)
	else:
		ads_b.pressed.connect(func(): p.touch_ads = not p.touch_ads)
	for spec in [["peek_l", -1.0], ["peek_r", 1.0]]:
		var pb := _btn(spec[0], "◀" if spec[1] < 0 else "▶", 22)
		var dir: float = spec[1]
		pb.button_down.connect(func():
			p.peek = dir
			if bool(GS.settings.get("peek_fire", false)):
				_peek_fire_held = true
				_update_fire(p))
		pb.button_up.connect(func():
			if p.peek == dir:
				p.peek = 0.0
			_peek_fire_held = false
			_update_fire(p))

	# right stack jump/crouch/prone + reload/grenade/sprint
	_btn("jump", "JUMP", 15).button_down.connect(func(): p.touch_jump = true)
	_btn("crouch", "CROUCH", 14).pressed.connect(func(): p.set_stance("stand" if p.stance == "crouch" else "crouch"))
	_btn("prone", "PRONE", 14).pressed.connect(func(): p.set_stance("stand" if p.stance == "prone" else "prone"))
	_btn("reload", "RELOAD", 15).pressed.connect(func(): p.start_reload())
	var grenade_b := _btn("grenade", "FRAG x2", 15)
	grenade_b.pressed.connect(func(): p.throw_grenade())
	set_meta("grenade_btn", grenade_b)
	var sprint_b := _btn("sprint", "SPRINT", 15)
	sprint_b.toggle_mode = true
	sprint_b.toggled.connect(func(on): p.touch_sprint = on)

	# health group (bar + number) bottom-centre
	var health_group := Control.new()
	health_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(health_group)
	_elements["health"] = health_group
	_health_bar = ProgressBar.new()
	_health_bar.min_value = 0
	_health_bar.max_value = 100
	_health_bar.value = 100
	_health_bar.show_percentage = false
	_health_bar.offset_left = 10
	_health_bar.offset_right = 390
	_health_bar.offset_top = 8
	_health_bar.offset_bottom = 26
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.92, 0.92, 0.92)
	fill.set_corner_radius_all(6)
	_health_bar.add_theme_stylebox_override("background", bg)
	_health_bar.add_theme_stylebox_override("fill", fill)
	_health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_group.add_child(_health_bar)
	_health_label = Label.new()
	_health_label.text = "100"
	_health_label.offset_left = 150
	_health_label.offset_right = 250
	_health_label.offset_top = 28
	_health_label.offset_bottom = 58
	_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_health_label.add_theme_font_size_override("font_size", 20)
	_health_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_health_label.add_theme_constant_override("shadow_offset_x", 1)
	_health_label.add_theme_constant_override("shadow_offset_y", 1)
	health_group.add_child(_health_label)

	# weapon name/ammo (fixed) + slot row group (layout element)
	_weapon_label = _label("", 0.5, 0.925, 19, Color(1, 0.9, 0.5))
	_ammo_label = _label("", 0.625, 0.925, 26, Color.WHITE)
	var weapons_group := Control.new()
	add_child(weapons_group)
	_elements["weapons"] = weapons_group
	for i in range(Weapons.LOADOUT.size()):
		var wid: String = Weapons.LOADOUT[i]
		var b := Button.new()
		b.text = Weapons.get_data(wid)["name"].split(" ")[0]
		b.offset_left = 4 + i * 79
		b.offset_right = 4 + i * 79 + 76
		b.offset_top = 4
		b.offset_bottom = 44
		b.add_theme_font_size_override("font_size", 14)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.12, 0.16, 0.55)
		sb.border_color = Color(1, 1, 1, 0.45)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		b.add_theme_stylebox_override("normal", sb)
		var sb2 := sb.duplicate() as StyleBoxFlat
		sb2.bg_color = Color(0.95, 0.72, 0.18, 0.75)
		b.add_theme_stylebox_override("pressed", sb2)
		b.add_theme_stylebox_override("hover", sb)
		b.focus_mode = Control.FOCUS_NONE
		weapons_group.add_child(b)
		b.pressed.connect(func(): p.switch_weapon(wid))
		_weapon_buttons[wid] = b

	# gear (pause) + backpack buttons
	_btn("gear", "⚙", 24).pressed.connect(func(): _toggle_pause(true))
	_btn("backpack", "BAG", 16).pressed.connect(func(): _toggle_bag(true))

	_respawn_label = _label("", 0.5, 0.42, 34, Color(1, 0.45, 0.35))
	_respawn_label.visible = false

	_build_pause()
	_build_bag()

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
	_end_panel.add_theme_stylebox_override("panel", UiKit.style(Color(0.07, 0.09, 0.13, 0.94), 14, UiKit.ACCENT, 2))
	_end_panel.visible = false
	add_child(_end_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_end_panel.add_child(vb)
	_end_label = Label.new()
	_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_label.add_theme_font_size_override("font_size", 24)
	vb.add_child(_end_label)
	UiKit.button(vb, "BACK TO LOBBY", 24, UiKit.ACCENT).pressed.connect(func(): match_ref.exit_to_lobby())

	_apply_layout()
	_built = true
	set_health(100)
	set_weapon()
	set_score(0, 0)

func _update_fire(p: Player) -> void:
	p.touch_fire = _fire_held or _peek_fire_held

# ---------------------------------------------------------------- pause ----
func _build_pause() -> void:
	_pause_panel = PanelContainer.new()
	_pause_panel.add_theme_stylebox_override("panel", UiKit.style(UiKit.PANEL, 16, UiKit.TEAL, 2))
	UiKit.place(_pause_panel, 0.5, 0.5, 420, 380)
	_pause_panel.visible = false
	_pause_panel.z_index = 60
	add_child(_pause_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	_pause_panel.add_child(vb)
	var t := UiKit.label(vb, "PAUSED", 32, UiKit.TEAL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.label(vb, "Match chalta rahega (online style) — jaldi wapas aao!", 15, Color(1, 1, 1, 0.6)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.button(vb, "▶  RESUME", 24, UiKit.ACCENT).pressed.connect(func(): _toggle_pause(false))
	UiKit.button(vb, "CUSTOMIZE HUD LAYOUT", 21).pressed.connect(func():
		_toggle_pause(false)
		var editor := Control.new()
		editor.set_script(HudEditorScript)
		editor.z_index = 70
		add_child(editor)
		editor.open()
		editor.closed.connect(func(): _apply_layout()))
	UiKit.button(vb, "BACK TO LOBBY", 21).pressed.connect(func(): match_ref.exit_to_lobby())

func _toggle_pause(on: bool) -> void:
	_pause_panel.visible = on
	if on:
		_toggle_bag(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED

# ------------------------------------------------------------- backpack ----
func _build_bag() -> void:
	_bag_panel = PanelContainer.new()
	_bag_panel.add_theme_stylebox_override("panel", UiKit.style(UiKit.PANEL, 16, UiKit.TEAL, 2))
	UiKit.place(_bag_panel, 0.5, 0.5, 560, 470)
	_bag_panel.visible = false
	_bag_panel.z_index = 60
	add_child(_bag_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_bag_panel.add_child(vb)
	var t := UiKit.label(vb, "BACKPACK", 28, UiKit.TEAL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bag_label = UiKit.label(vb, "", 19)
	_bag_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	vb.add_child(row)
	UiKit.button(row, "USE BANDAGE (+25)", 19, Color(0.12, 0.40, 0.22, 0.95)).pressed.connect(func(): _use_med(false))
	UiKit.button(row, "USE MEDKIT (FULL)", 19, Color(0.45, 0.16, 0.14, 0.95)).pressed.connect(func(): _use_med(true))
	UiKit.label(vb, "Attachments: scope / grip / extended mag — system jald aa raha hai.", 15, Color(1, 1, 1, 0.55))
	UiKit.button(vb, "CLOSE", 20, UiKit.ACCENT).pressed.connect(func(): _toggle_bag(false))

func _toggle_bag(on: bool) -> void:
	_bag_panel.visible = on
	if on:
		_pause_panel.visible = false
		_refresh_bag()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED

func _refresh_bag() -> void:
	var p: Player = match_ref.local_player
	var lines: Array[String] = []
	lines.append("Health: %d / 100" % int(ceil(p.health)))
	lines.append("Current gun: %s — %d in mag (reserve ∞)" % [
		String(Weapons.get_data(p.weapon_id)["name"]), int(p.ammo[p.weapon_id])])
	for wid in Weapons.LOADOUT:
		if wid != p.weapon_id:
			lines.append("  %s — %d" % [String(Weapons.get_data(wid)["name"]), int(p.ammo[wid])])
	lines.append("Frag grenades: x%d" % p.grenades)
	lines.append("Bandages: x%d      Medkits: x%d" % [_bandages, _medkits])
	_bag_label.text = "\n".join(lines)

func _use_med(full: bool) -> void:
	var p: Player = match_ref.local_player
	if not p.alive or _heal_cooldown > 0.0 or p.health >= 100.0:
		return
	if full:
		if _medkits <= 0:
			return
		_medkits -= 1
		p.health = 100.0
	else:
		if _bandages <= 0:
			return
		_bandages -= 1
		p.health = minf(100.0, p.health + 25.0)
	_heal_cooldown = 1.0
	set_health(p.health)
	_refresh_bag()

# -------------------------------------------------------------- process ----
func _process(delta: float) -> void:
	if not _built or match_ref == null or match_ref.local_player == null:
		return
	_heal_cooldown = maxf(0.0, _heal_cooldown - delta)
	var p: Player = match_ref.local_player
	if _joystick.value != Vector2.ZERO:
		p.touch_move = _joystick.value
		set_meta("joy_active", true)
	elif has_meta("joy_active") and get_meta("joy_active"):
		p.touch_move = Vector2.ZERO
		set_meta("joy_active", false)
	_scope.visible = p.ads and (p.weapon_id == "marksman" or p.weapon_id == "longshot") and p.alive
	var dirs := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var heading := fposmod(-rad_to_deg(p.yaw), 360.0)
	_compass_label.text = dirs[int(round(heading / 45.0)) % 8] + "  " + str(int(heading)) + "°"
	if _fps_label.visible:
		_fps_label.text = str(Engine.get_frames_per_second()) + " FPS"
	var mm: Control = get_meta("minimap")
	if mm:
		mm.queue_redraw()
	if _hitmarker.modulate.a > 0.0:
		_hitmarker.modulate.a = maxf(0.0, _hitmarker.modulate.a - delta * 3.0)

func set_health(h: float) -> void:
	if not _built:
		return
	_health_bar.value = h
	_health_label.text = str(int(ceil(h)))
	var fill := _health_bar.get_theme_stylebox("fill") as StyleBoxFlat
	fill.bg_color = Color(0.92, 0.92, 0.92) if h > 35 else Color(0.95, 0.30, 0.22)

func set_weapon() -> void:
	if not _built:
		return
	var p: Player = match_ref.local_player
	var data := Weapons.get_data(p.weapon_id)
	_weapon_label.text = String(data["name"]) + ("  (reloading…)" if p.is_reloading() else "")
	_ammo_label.text = str(int(p.ammo[p.weapon_id])) + " / ∞"
	if has_meta("grenade_btn"):
		(get_meta("grenade_btn") as Button).text = "FRAG x" + str(p.grenades)
	for wid in _weapon_buttons:
		(_weapon_buttons[wid] as Button).modulate = Color(1.35, 1.2, 0.85) if wid == p.weapon_id else Color.WHITE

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
	_pause_panel.visible = false
	_bag_panel.visible = false
