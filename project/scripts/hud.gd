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
var _score_a: Label
var _score_b: Label
var _compass: Control
var _team_rows: VBoxContainer
var _team_row_data := []
var _team_panel_sb: StyleBoxFlat
var _team_bar_bg_sb: StyleBoxFlat
var _team_refresh_t := 0.0
var _grenade_badge: Label
var _throw_toggle: Button  # v1.5 AUTO/UNDER/OVER pill on the frag button
var _last_shot_seen := {}
var _weapon_label: Label
var _ammo_label: Label
var _killfeed: VBoxContainer
var _team_list: Label
var _hitmarker: Label
var _scope: Control
var _respawn_label: Label
var _pickup_prompt: Button
var _end_panel: PanelContainer
var _end_label: Label
var _joystick: Control
var _weapon_buttons := {}
var _fps_label: Label
var _pause_panel: PanelContainer
var _countdown_label: Label
var _countdown_sub: Label
var _fuse_arc: Control
var _results_box: VBoxContainer
var _bag_panel: PanelContainer
var _scoreboard: PanelContainer  # v1.7 mid-match scoreboard (TAB hold / tap score)
var _sb_box: VBoxContainer
var _sb_touch_open := false
var _sb_refresh_t := 0.0
var _shield_pill: PanelContainer  # v1.7 spawn-protection timer
var _shield_label: Label
var _shield_bar: ProgressBar
var _bag_label: Label
var _fire_held := false
var _peek_fire_held := false
var _last_buzz_ammo := 0  # pick-up auto-equip edge detect
# HUD-side backpack counts (display only). Healing itself is match.gd
# request_heal(): host-validated in LAN (v0.9.0), so health is never
# written here and the host sync cannot overwrite a guest heal.
var _bandages := 3
var _medkits := 1
var _heal_cooldown := 0.0

const JoystickScript := preload("res://scripts/joystick.gd")

# Grenade-cook fuse arc: ring fills green->amber->red as the fuse burns.
class FuseArc:
	extends Control
	var frac := 0.0
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.42
		draw_arc(c, r, 0.0, TAU, 48, Color(0, 0, 0, 0.45), 9.0, true)
		var col := Color(0.45, 0.95, 0.50) if frac < 0.55 else \
			(Color(1.0, 0.75, 0.25) if frac < 0.82 else Color(1.0, 0.30, 0.20))
		draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * frac, 48, col, 9.0, true)
		var font := get_theme_default_font()
		var left := "%.1f" % maxf(0.0, (1.0 - frac) * Weapons.GRENADE_FUSE)
		draw_string(font, c + Vector2(-14, r + 30), left,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col)
const MinimapScript := preload("res://scripts/minimap.gd")
const HudEditorScript := preload("res://scripts/hud_editor.gd")
const UiLayout := preload("res://scripts/ui_layout.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

# v1.8 touch audit: small round buttons (gear 56px, peek 62px at the
# 720p design size) are hard thumb targets. TouchButton expands the
# HIT rect beyond the drawn circle (pad set in _apply_layout, hit
# diameter >= ~84px) without changing the visual size/placement.
class TouchButton:
	extends Button
	var hit_pad := Vector2.ZERO
	var _touch_id := -1
	var _base_modulate := Color.WHITE
	func _has_point(point: Vector2) -> bool:
		return Rect2(-hit_pad, size + hit_pad * 2.0).has_point(point)
	# v1.8 multi-touch: BaseButton only reacts to the emulated mouse
	# (emulate_mouse_from_touch), so while one finger holds the
	# joystick the fire/ADS buttons never press — move+aim+fire at
	# once was impossible. Handle real screen touches per-button
	# (each tracks its own touch index) and swallow the emulated
	# mouse twin (device -2) so nothing double-fires. Real mouse
	# (desktop) still goes through the normal Button path.
	var _mouse_down := false
	func _press_down() -> void:
		_base_modulate = modulate
		modulate = Color(1.25, 1.15, 0.9, modulate.a)
		if toggle_mode:
			button_pressed = not button_pressed
		button_down.emit()
		pressed.emit()
	func _press_up() -> void:
		modulate = _base_modulate
		button_up.emit()
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			var t := event as InputEventScreenTouch
			if t.pressed and _touch_id == -1:
				_touch_id = t.index
				_press_down()
			elif not t.pressed and t.index == _touch_id:
				_touch_id = -1
				_press_up()
			elif not t.pressed and t.index == -_touch_id - 100:
				_touch_id = -1  # release after slide-off cancel
			accept_event()
		elif event is InputEventScreenDrag:
			var d := event as InputEventScreenDrag
			if d.index == _touch_id and not _has_point(
					get_global_transform_with_canvas().affine_inverse()
					* d.position):
				# finger slid off the button: cancel like a real button
				_touch_id = -d.index - 100
				_press_up()
			accept_event()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.device == -2:
				accept_event()  # emulated twin of a touch handled above
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				# real mouse (desktop): same press semantics as touch.
				# (super._gui_input() is not callable for native
				# virtuals in GDScript, hence the manual path.)
				if mb.pressed and not _mouse_down:
					_mouse_down = true
					_press_down()
				elif not mb.pressed and _mouse_down:
					_mouse_down = false
					_press_up()
				accept_event()
		elif event is InputEventMouseMotion and _mouse_down:
			var mm := event as InputEventMouseMotion
			if not _has_point(mm.position):
				_mouse_down = false
				_press_up()

func _btn(id: String, _text: String, _font := 20) -> Button:
	# PUBG-style: circular, semi-transparent dark fill, thin light rim,
	# white code-drawn icon (ui_kit HudIcon). No text glyphs.
	var b := TouchButton.new()
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = false
	UiKit.style_hud_button(b, 80.0)
	var ic := UiKit.make_icon(String(UiKit.ICON_FOR_ELEMENT.get(id, "fire")))
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(ic)
	b.button_down.connect(func(): ic.queue_redraw())
	b.button_up.connect(func(): ic.queue_redraw())
	b.toggled.connect(func(_on): ic.queue_redraw())
	b.resized.connect(func(): ic.queue_redraw())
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
	# v0.9.0: no font shadow by default (each shadow is a canvas draw);
	# key readouts re-add it explicitly in build()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l



# v0.9.0: compass strip pre-rendered once (ticks/cardinals/degrees for
# 360 deg) and scrolled as one texture region; only bg + strip +
# gunfire markers + caret draw per frame (~5 draws vs ~20). Heading /
# marker behaviour identical to UiKit.CompassStrip.
class FastCompass:
	extends Control
	var heading := 0.0
	var target_heading := 0.0
	var _markers: Array = []
	const SPAN := 130.0
	const CARDINALS := {0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SW", 270: "W", 315: "NW"}
	static var _strip_tex: Texture2D
	static var _strip_ppd := 0.0

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		if _strip_tex == null:
			_render_strip()

	func _render_strip() -> void:
		# 5 px/degree, 44 px tall, rendered in a SubViewport once
		_strip_ppd = 5.0
		var vp := SubViewport.new()
		vp.size = Vector2i(1800, 44)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		var painter := StripPainter.new()
		painter.size = Vector2(1800, 44)
		vp.add_child(painter)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		if is_instance_valid(vp):
			_strip_tex = ImageTexture.create_from_image(vp.get_texture().get_image())
			vp.queue_free()
			queue_redraw()

	class StripPainter:
		extends Control
		func _draw() -> void:
			var font := get_theme_default_font()
			for deg in range(0, 360, 5):
				var x := float(deg) * 5.0
				var tick_h := 6.0
				if deg % 45 == 0:
					tick_h = 13.0
				elif deg % 15 == 0:
					tick_h = 10.0
				draw_line(Vector2(x, 44), Vector2(x, 44 - tick_h), Color(1, 1, 1, 0.75), 1.5)
				if CARDINALS.has(deg):
					var txt: String = CARDINALS[deg]
					var fs := 21 if txt.length() == 1 else 15
					var col := Color(1.0, 0.42, 0.28) if deg == 0 else Color(1, 1, 1, 0.95)
					var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
					draw_string(font, Vector2(x - tw / 2.0, 21.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
				elif deg % 15 == 0:
					var txt := str(deg)
					var tw2 := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
					draw_string(font, Vector2(x - tw2 / 2.0, 17.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.70))

	func add_gunfire(bearing: float) -> void:
		for m in _markers:
			if absf(wrapf(bearing - float(m["bearing"]), -180.0, 180.0)) < 7.0:
				m["bearing"] = bearing
				m["age"] = 0.0
				queue_redraw()
				return
		_markers.append({"bearing": fposmod(bearing, 360.0), "age": 0.0})
		while _markers.size() > 8:
			_markers.pop_front()
		queue_redraw()

	func _process(delta: float) -> void:
		var diff := wrapf(target_heading - heading, -180.0, 180.0)
		var dirty := absf(diff) > 0.02
		if dirty:
			heading = fposmod(heading + diff * minf(1.0, delta * 16.0), 360.0)
		for i in range(_markers.size() - 1, -1, -1):
			_markers[i]["age"] = float(_markers[i]["age"]) + delta
			dirty = true
			if float(_markers[i]["age"]) > 1.4:
				_markers.remove_at(i)
		if dirty:
			queue_redraw()

	func _draw() -> void:
		if size.x < 40.0:
			return
		var cx := size.x / 2.0
		var ppd := size.x / SPAN
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.13, 0.16, 0.20))  # v1.1 lighter/translucent PUBG band
		if _strip_tex:
			# source region: heading-SPAN/2 .. heading+SPAN/2 (wrap in 2 draws)
			var src_w := SPAN * _strip_ppd
			var src_x := fposmod((heading - SPAN / 2.0) * _strip_ppd, 1800.0)
			var first_w := minf(src_w, 1800.0 - src_x)
			var dst_first_w := first_w / _strip_ppd * ppd
			draw_texture_rect_region(_strip_tex,
				Rect2(0, 0, dst_first_w, size.y),
				Rect2(src_x, 0, first_w, 44))
			if first_w < src_w:
				draw_texture_rect_region(_strip_tex,
					Rect2(dst_first_w, 0, size.x - dst_first_w, size.y),
					Rect2(0, 0, src_w - first_w, 44))
		draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), Color(1, 1, 1, 0.16), 1.0)
		for m in _markers:
			var age := float(m["age"])
			var alpha := clampf(1.0 - age / 1.4, 0.0, 1.0)
			var d2 := wrapf(float(m["bearing"]) - heading, -180.0, 180.0)
			var clamped := clampf(d2, -SPAN / 2.0 + 3.0, SPAN / 2.0 - 3.0)
			if absf(d2) > SPAN / 2.0:
				alpha *= 0.45
			var mx := cx + clamped * ppd
			var mc := Color(1.0, 0.45, 0.15, alpha)
			draw_colored_polygon(PackedVector2Array([
				Vector2(mx - 7, 0), Vector2(mx + 7, 0), Vector2(mx, 12)]), mc)
			draw_line(Vector2(mx, 12), Vector2(mx, size.y - 4), mc, 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 6, 0), Vector2(cx + 6, 0), Vector2(cx, 9)]), Color(0.98, 0.55, 0.15, 0.95))
		draw_line(Vector2(cx, 9), Vector2(cx, size.y), Color(0.98, 0.55, 0.15, 0.55), 1.0)

# v0.9.0 canvas draw calls: HudIcon controls draw 3-9 primitives each
# (~17 buttons + 7 weapon slots = ~50 canvas draws). Rasterize each
# icon id once into a cached texture and swap the vector control for a
# TextureRect (1 draw); pressed-state amber becomes a modulate.
static var _icon_tex_cache := {}

func _rasterize_icons() -> void:
	var targets: Array = []  # [icon_control, button]
	var roots: Array = []
	for id in _elements:
		roots.append(_elements[id])
	for wid in _weapon_buttons:
		roots.append(_weapon_buttons[wid])
	for r in roots:
		for c in (r as Node).get_children():
			if c is Control and c.get("icon_id") != null:
				targets.append([c, r if r is Button else null])
	if targets.is_empty():
		return
	# render missing icon ids
	var missing := {}
	for t in targets:
		var iid := String((t[0] as Control).get("icon_id"))
		if not _icon_tex_cache.has(iid):
			missing[iid] = true
	if not missing.is_empty():
		# one atlas render (4 cols x 192px tiles), sliced per icon id
		var ids: Array = missing.keys()
		var cols := 4
		var rows := int(ceil(ids.size() / float(cols)))
		var vp := SubViewport.new()
		vp.size = Vector2i(cols * 192, rows * 192)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)  # root is busy during match setup; hud works
		for i in range(ids.size()):
			var ic := UiKit.make_icon(ids[i])
			ic.size = Vector2(192, 192)
			ic.position = Vector2((i % cols) * 192, int(i / cols) * 192)
			vp.add_child(ic)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		if not is_instance_valid(vp):
			return
		var atlas := ImageTexture.create_from_image(vp.get_texture().get_image())
		for i in range(ids.size()):
			var at := AtlasTexture.new()
			at.atlas = atlas
			at.region = Rect2((i % cols) * 192, int(i / cols) * 192, 192, 192)
			_icon_tex_cache[ids[i]] = at
		vp.queue_free()
		if not is_inside_tree():
			return
	for t in targets:
		var icon: Control = t[0]
		if not is_instance_valid(icon) or not icon.is_inside_tree():
			continue
		var iid := String(icon.get("icon_id"))
		if not _icon_tex_cache.has(iid):
			continue
		var tr := TextureRect.new()
		tr.texture = _icon_tex_cache[iid]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		# weapon-slot icons sit in a short wide rect, not full button
		if icon.anchor_right == 1.0 and icon.offset_bottom <= 26.0 and icon.offset_top == 0.0:
			tr.anchor_right = 1.0
			tr.offset_left = icon.offset_left
			tr.offset_right = icon.offset_right
			tr.offset_top = icon.offset_top
			tr.offset_bottom = icon.offset_bottom
		icon.get_parent().add_child(tr)
		icon.visible = false
		var b: Button = t[1]
		if b:
			var set_col := func() -> void:
				if is_instance_valid(tr) and is_instance_valid(b):
					var active := b.is_pressed() or b.button_pressed \
						or bool(b.get_meta("hud_active", false))
					tr.modulate = Color(1.0, 0.82, 0.45) if active else Color.WHITE
			b.button_down.connect(set_col)
			b.button_up.connect(set_col)
			b.toggled.connect(func(_on): set_col.call())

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
			# round buttons: square rect (diameter = smaller slot side),
			# centre/placement from the layout entry stays exactly as saved
			var d := minf(w, h)
			c.offset_left = -d / 2
			c.offset_top = -d / 2
			c.offset_right = d / 2
			c.offset_bottom = d / 2
			UiKit.style_hud_button(c as Button, d)
			if c is TouchButton:
				var pad := clampf((84.0 - d) / 2.0, 0.0, 14.0)
				(c as TouchButton).hit_pad = Vector2(pad, pad)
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

	# crosshair (settings: colour / size / style / opacity / thickness)
	var ch_op := clampf(float(GS.settings.get("crosshair_opacity", 0.95)), 0.1, 1.0)
	var ch_colors := {"green": Color(0.4, 1, 0.4, ch_op), "red": Color(1, 0.25, 0.2, ch_op),
		"cyan": Color(0.3, 0.95, 1, ch_op), "yellow": Color(1, 0.9, 0.3, ch_op),
		"white": Color(1, 1, 1, ch_op), "orange": Color(1, 0.55, 0.1, ch_op),
		"magenta": Color(1, 0.25, 0.9, ch_op)}
	var ch_col: Color = ch_colors.get(String(GS.settings.get("crosshair_color", "green")), Color.GREEN)
	var ch_size := float(GS.settings.get("crosshair_size", 1.0))
	var ch_thick := clampf(float(GS.settings.get("crosshair_thickness", 1.0)), 0.5, 3.0)
	var ch_style := String(GS.settings.get("crosshair_style", "cross"))
	if ch_style == "dot" or ch_style == "circle" or ch_style == "cross_dot":
		var dot := _label("○" if ch_style == "circle" else "•", 0.5, 0.5, int(34 * ch_size), ch_col)
		dot.offset_top = -24
	var ht := ch_thick  # half-thickness in px at size 1
	var ch_rects := [[-14, -ht, 10, 2 * ht], [4, -ht, 10, 2 * ht],
		[-ht, -14, 2 * ht, 10], [-ht, 4, 2 * ht, 10]] \
		if ch_style == "cross" or ch_style == "cross_dot" else []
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

	# top centre: compass strip (degrees/cardinals/ticks/gunfire) + score
	_compass = FastCompass.new()  # v0.9.0 pre-rendered strip
	_compass.anchor_left = 0.5
	_compass.anchor_right = 0.5
	_compass.offset_left = -300
	_compass.offset_right = 300
	_compass.offset_top = 0
	_compass.offset_bottom = 44
	add_child(_compass)
	_build_score()

	# top-left team list (number chip + name + health bar) + kill feed
	_team_rows = VBoxContainer.new()
	_team_rows.anchor_left = 0.0
	_team_rows.anchor_top = 0.0
	_team_rows.offset_left = 10
	_team_rows.offset_top = 10
	_team_rows.offset_right = 300
	_team_rows.add_theme_constant_override("separation", 4)
	_team_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_team_rows)
	_killfeed = VBoxContainer.new()
	# PUBG TDM position: top-centre under the score, clear of team list/fire
	_killfeed.anchor_left = 0.5
	_killfeed.anchor_right = 0.5
	_killfeed.anchor_top = 0.132
	_killfeed.offset_left = -235
	_killfeed.offset_right = 235
	_killfeed.add_theme_constant_override("separation", 3)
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
		if String(GS.settings.get("peek_mode", "hold")) == "tap":
			# tap = toggle peek; peek&fire fires while toggled on
			pb.pressed.connect(func():
				p.peek = 0.0 if p.peek == dir else dir
				_peek_fire_held = p.peek != 0.0 \
					and bool(GS.settings.get("peek_fire", false))
				_update_fire(p))
		else:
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
	_btn("jump", "JUMP", 15).button_down.connect(func(): p.press_jump())
	_btn("crouch", "CROUCH", 14).pressed.connect(func(): p.set_stance("stand" if p.stance == "crouch" else "crouch"))
	_btn("prone", "PRONE", 14).pressed.connect(func(): p.set_stance("stand" if p.stance == "prone" else "prone"))
	_btn("reload", "RELOAD", 15).button_down.connect(func(): p.press_reload())
	var grenade_b := _btn("grenade", "FRAG x2", 15)
	# hold = cook (fuse arc + trajectory), release = throw
	grenade_b.button_down.connect(func(): p.start_cook())
	grenade_b.button_up.connect(func(): p.release_cook())
	set_meta("grenade_btn", grenade_b)
	_grenade_badge = Label.new()
	_grenade_badge.text = "x2"
	_grenade_badge.add_theme_font_size_override("font_size", 15)
	_grenade_badge.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	_grenade_badge.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_grenade_badge.add_theme_constant_override("shadow_offset_x", 1)
	_grenade_badge.add_theme_constant_override("shadow_offset_y", 1)
	_grenade_badge.anchor_left = 1.0
	_grenade_badge.anchor_top = 1.0
	_grenade_badge.anchor_right = 1.0
	_grenade_badge.anchor_bottom = 1.0
	_grenade_badge.offset_left = -34
	_grenade_badge.offset_top = -24
	_grenade_badge.offset_right = -2
	_grenade_badge.offset_bottom = -2
	_grenade_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_grenade_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grenade_b.add_child(_grenade_badge)
	# v1.5 throw-mode toggle: tap cycles AUTO -> UNDER -> OVER (persisted
	# in GS "throw_mode"). Pill colour = effective throw: cyan underhand,
	# amber overhand -- same colours as the trajectory arc dots.
	_throw_toggle = TouchButton.new()
	_throw_toggle.text = "AUTO"
	_throw_toggle.add_theme_font_size_override("font_size", 14)
	_throw_toggle.focus_mode = Control.FOCUS_NONE
	_throw_toggle.anchor_left = 0.5
	_throw_toggle.anchor_top = 0.0
	_throw_toggle.anchor_right = 0.5
	_throw_toggle.anchor_bottom = 0.0
	_throw_toggle.offset_left = -36
	_throw_toggle.offset_right = 36
	_throw_toggle.offset_top = -34
	_throw_toggle.offset_bottom = -6
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.04, 0.06, 0.08, 0.72)
	tsb.border_color = Color(1.0, 0.85, 0.3, 0.9)
	tsb.set_border_width_all(2)
	tsb.set_corner_radius_all(14)
	_throw_toggle.add_theme_stylebox_override("normal", tsb)
	var tsb2 := tsb.duplicate() as StyleBoxFlat
	tsb2.bg_color = Color(1, 1, 1, 0.28)
	_throw_toggle.add_theme_stylebox_override("pressed", tsb2)
	_throw_toggle.add_theme_stylebox_override("hover", tsb)
	_throw_toggle.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	grenade_b.add_child(_throw_toggle)
	set_meta("throw_toggle", _throw_toggle)
	_throw_toggle.pressed.connect(func():
		p.toggle_throw_mode()
		_refresh_throw_toggle(p)
		# flipping mid-cook recolours + reshapes the arc this frame
		if p.is_cooking() and match_ref:
			match_ref.update_grenade_arc(p._grenade_arc_points(),
				p.throw_underhand()))
	_refresh_throw_toggle(p)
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
	bg.border_color = Color(1, 1, 1, 0.45)
	bg.set_border_width_all(1)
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
	_weapon_label = _label("", 0.47, 0.900, 19, Color(1, 0.9, 0.5))
	_ammo_label = _label("", 0.615, 0.898, 26, Color.WHITE)
	for kl in [_weapon_label, _ammo_label]:
		kl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		kl.add_theme_constant_override("shadow_offset_x", 1)
		kl.add_theme_constant_override("shadow_offset_y", 1)
	var weapons_group := Control.new()
	add_child(weapons_group)
	_elements["weapons"] = weapons_group
	for i in range(Weapons.LOADOUT.size()):
		var wid: String = Weapons.LOADOUT[i]
		var b := TouchButton.new()
		b.hit_pad = Vector2(2, 10)
		b.text = "\n" + Weapons.get_data(wid)["name"].split(" ")[0]
		b.offset_left = 4 + i * 79
		b.offset_right = 4 + i * 79 + 76
		b.offset_top = 2
		b.offset_bottom = 46
		b.add_theme_font_size_override("font_size", 13)
		b.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.06, 0.08, 0.45)
		sb.border_color = Color(1, 1, 1, 0.40)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(0)
		b.add_theme_stylebox_override("normal", sb)
		var sb2 := sb.duplicate() as StyleBoxFlat
		sb2.bg_color = Color(1, 1, 1, 0.35)
		b.add_theme_stylebox_override("pressed", sb2)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.focus_mode = Control.FOCUS_NONE
		var gun_ic := UiKit.make_icon("gun")
		gun_ic.anchor_right = 1.0
		gun_ic.offset_left = 8
		gun_ic.offset_right = -8
		gun_ic.offset_top = 0
		gun_ic.offset_bottom = 26
		b.add_child(gun_ic)
		weapons_group.add_child(b)
		b.pressed.connect(func(): p.switch_weapon(wid))
		_weapon_buttons[wid] = b

	# gear (pause) + backpack buttons
	_btn("gear", "⚙", 24).pressed.connect(func(): _toggle_pause(true))
	_btn("backpack", "BAG", 16).pressed.connect(func(): _toggle_bag(true))

	_respawn_label = _label("", 0.5, 0.42, 34, Color(1, 0.45, 0.35))
	_respawn_label.visible = false

	# manual pick-up prompt (tap style / auto pick-up off): tappable,
	# F key also works (match.gd try_manual_pickup)
	_pickup_prompt = TouchButton.new()
	_pickup_prompt.anchor_left = 0.5
	_pickup_prompt.anchor_right = 0.5
	_pickup_prompt.anchor_top = 0.62
	_pickup_prompt.anchor_bottom = 0.62
	_pickup_prompt.offset_left = -190
	_pickup_prompt.offset_right = 190
	_pickup_prompt.offset_top = -30
	_pickup_prompt.offset_bottom = 30
	_pickup_prompt.add_theme_font_size_override("font_size", 24)
	_pickup_prompt.add_theme_color_override("font_color", Color(1, 0.9, 0.55))
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.04, 0.06, 0.08, 0.72)
	psb.border_color = Color(1.0, 0.80, 0.25, 0.9)
	psb.set_border_width_all(2)
	psb.set_corner_radius_all(10)
	_pickup_prompt.add_theme_stylebox_override("normal", psb)
	var psb2 := psb.duplicate() as StyleBoxFlat
	psb2.bg_color = Color(0.98, 0.55, 0.15, 0.45)
	_pickup_prompt.add_theme_stylebox_override("pressed", psb2)
	_pickup_prompt.add_theme_stylebox_override("hover", psb)
	_pickup_prompt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_pickup_prompt.focus_mode = Control.FOCUS_NONE
	_pickup_prompt.visible = false
	_pickup_prompt.z_index = 60
	add_child(_pickup_prompt)
	_pickup_prompt.pressed.connect(func():
		if match_ref and match_ref.has_method("try_manual_pickup"):
			match_ref.try_manual_pickup())

	# match-start countdown (3-2-1-GO), big centre, PUBG style
	_countdown_label = _label("", 0.5, 0.30, 130, Color(1.0, 0.85, 0.30))
	_countdown_label.z_index = 65
	_countdown_label.offset_top = -90
	_countdown_label.offset_bottom = 90
	_countdown_label.visible = false
	_countdown_sub = _label("", 0.5, 0.46, 24, Color(1, 1, 1, 0.9))
	_countdown_sub.z_index = 65
	_countdown_sub.visible = false

	# grenade-cook fuse arc around the crosshair
	_fuse_arc = FuseArc.new()
	_fuse_arc.anchor_left = 0.5
	_fuse_arc.anchor_top = 0.5
	_fuse_arc.anchor_right = 0.5
	_fuse_arc.anchor_bottom = 0.5
	_fuse_arc.offset_left = -62
	_fuse_arc.offset_right = 62
	_fuse_arc.offset_top = -62
	_fuse_arc.offset_bottom = 86
	_fuse_arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fuse_arc.visible = false
	add_child(_fuse_arc)

	_build_pause()
	_build_bag()
	_build_scoreboard()
	_build_shield_pill()

	# match end panel
	_end_panel = PanelContainer.new()
	_end_panel.anchor_left = 0.5
	_end_panel.anchor_top = 0.5
	_end_panel.anchor_right = 0.5
	_end_panel.anchor_bottom = 0.5
	_end_panel.offset_left = -430
	_end_panel.offset_right = 430
	_end_panel.offset_top = -300
	_end_panel.offset_bottom = 300
	_end_panel.add_theme_stylebox_override("panel", UiKit.style(Color(0.07, 0.09, 0.13, 0.94), 14, UiKit.ACCENT, 2))
	_end_panel.visible = false
	_end_panel.z_index = 65
	add_child(_end_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_end_panel.add_child(vb)
	_results_box = VBoxContainer.new()
	_results_box.add_theme_constant_override("separation", 6)
	vb.add_child(_results_box)
	_end_label = Label.new()
	_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_label.add_theme_font_size_override("font_size", 24)
	_results_box.add_child(_end_label)
	UiKit.button(vb, "BACK TO LOBBY", 24, UiKit.ACCENT).pressed.connect(func(): match_ref.exit_to_lobby())

	_apply_layout()
	_rasterize_icons()
	_built = true
	set_health(100)
	set_weapon()
	set_score(0, 0)

func _build_score() -> void:
	# PUBG TDM style: blue score | FIRST TO n | red score under the compass
	var row := HBoxContainer.new()
	row.anchor_left = 0.5
	row.anchor_right = 0.5
	row.offset_left = -170
	row.offset_right = 170
	row.offset_top = 46
	row.offset_bottom = 88
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_score_a = _score_cell(row, Color(0.22, 0.44, 0.76, 0.62))
	var mid := PanelContainer.new()
	mid.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.13, 0.16, 0.42), 0, Color(1, 1, 1, 0.16), 1))
	mid.custom_minimum_size = Vector2(118, 42)
	row.add_child(mid)
	var mid_l := Label.new()
	mid_l.text = "FIRST TO " + str(match_ref.target_score)
	mid_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mid_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mid_l.add_theme_font_size_override("font_size", 15)
	mid_l.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	mid.add_child(mid_l)
	_score_b = _score_cell(row, Color(0.76, 0.28, 0.20, 0.62))
	_score_label = mid_l

func _score_cell(row: HBoxContainer, col: Color) -> Label:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(col, 0, Color(1, 1, 1, 0.25), 1))
	panel.custom_minimum_size = Vector2(72, 42)
	row.add_child(panel)
	var l := Label.new()
	l.text = "0"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 28)
	panel.add_child(l)
	return l

# Team list rows built from live player state (name + health bar + HP).
# set_team_list() text from match.gd is kept as a fallback trigger only.
func _refresh_team_list() -> void:
	if match_ref == null:
		return
	var mates: Array = []
	for pl in match_ref.players:
		if pl.team == match_ref.local_team:
			mates.append(pl)
	if _team_panel_sb == null:
		_team_panel_sb = UiKit.style(Color(0.10, 0.13, 0.16, 0.30), 5, Color(1, 1, 1, 0.13), 1)
		_team_panel_sb.content_margin_left = 8
		_team_panel_sb.content_margin_right = 8
		_team_panel_sb.content_margin_top = 3
		_team_panel_sb.content_margin_bottom = 3
		_team_bar_bg_sb = StyleBoxFlat.new()
		_team_bar_bg_sb.bg_color = Color(0, 0, 0, 0.6)
		_team_bar_bg_sb.set_corner_radius_all(4)
	while _team_row_data.size() < mates.size():
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _team_panel_sb)
		panel.custom_minimum_size = Vector2(252, 30)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_team_rows.add_child(panel)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 7)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(h)
		var chip := Label.new()
		chip.add_theme_font_size_override("font_size", 15)
		chip.custom_minimum_size.x = 22
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(chip)
		var name_l := Label.new()
		name_l.add_theme_font_size_override("font_size", 16)
		name_l.custom_minimum_size.x = 104
		name_l.clip_text = true
		h.add_child(name_l)
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 100
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(74, 9)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var bfill := StyleBoxFlat.new()
		bfill.bg_color = Color(0.45, 0.95, 0.55)
		bfill.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("background", _team_bar_bg_sb)
		bar.add_theme_stylebox_override("fill", bfill)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(bar)
		var hp := Label.new()
		hp.add_theme_font_size_override("font_size", 14)
		h.add_child(hp)
		_team_row_data.append({"panel": panel, "chip": chip, "name": name_l, "bar": bar, "hp": hp})
	for i in range(_team_row_data.size()):
		var row: Dictionary = _team_row_data[i]
		(row["panel"] as Control).visible = i < mates.size()
		if i >= mates.size():
			continue
		var pl = mates[i]
		var chip_col: Color = Player.TEAM_COLORS[pl.team].lightened(0.25)
		(row["chip"] as Label).text = str(i + 1)
		(row["chip"] as Label).add_theme_color_override("font_color", chip_col)
		(row["name"] as Label).text = pl.pname
		(row["name"] as Label).modulate = Color.WHITE if pl.alive else Color(1, 1, 1, 0.45)
		var hpv := maxf(0.0, pl.health)
		(row["bar"] as ProgressBar).value = hpv
		var fill := (row["bar"] as ProgressBar).get_theme_stylebox("fill") as StyleBoxFlat
		fill.bg_color = Color(0.45, 0.95, 0.55) if hpv > 35.0 else Color(0.95, 0.35, 0.25)
		(row["hp"] as Label).text = str(int(ceil(hpv))) if pl.alive else "✕"

func _update_fire(p: Player) -> void:
	p.touch_fire = _fire_held or _peek_fire_held

# ---------------------------------------------------------------- pause ----
func _build_pause() -> void:
	_pause_panel = PanelContainer.new()
	_pause_panel.add_theme_stylebox_override("panel", UiKit.style(UiKit.PANEL, 16, UiKit.TEAL, 2))
	UiKit.place(_pause_panel, 0.5, 0.5, 440, 545)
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
	# --- match settings (persisted; difficulty applies live) ---
	var dmg_check := CheckBox.new()
	dmg_check.text = "Damage numbers (floating)"
	dmg_check.add_theme_font_size_override("font_size", 19)
	dmg_check.button_pressed = bool(GS.settings.get("damage_numbers", false))
	dmg_check.toggled.connect(func(on):
		GS.settings["damage_numbers"] = on
		GS.save())
	vb.add_child(dmg_check)
	# v1.5 auto-vault option (sprint into cover = mantle over it)
	var av_check := CheckBox.new()
	av_check.text = "Auto-vault (sprint into cover)"
	av_check.add_theme_font_size_override("font_size", 19)
	av_check.button_pressed = bool(GS.settings.get("auto_vault", true))
	av_check.toggled.connect(func(on):
		GS.settings["auto_vault"] = on
		GS.save())
	vb.add_child(av_check)
	set_meta("auto_vault_check", av_check)
	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 10)
	vb.add_child(diff_row)
	UiKit.label(diff_row, "Bot difficulty", 19)
	var diff_opt := OptionButton.new()
	for dname in ["easy", "normal", "hard"]:
		diff_opt.add_item(dname.capitalize())
	diff_opt.selected = maxi(0, ["easy", "normal", "hard"].find(
		String(GS.settings.get("bot_difficulty", "normal"))))
	diff_opt.add_theme_font_size_override("font_size", 19)
	diff_opt.item_selected.connect(func(i):
		match_ref.set_bot_difficulty(["easy", "normal", "hard"][i]))
	diff_row.add_child(diff_opt)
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
	UiKit.label(vb, "Attachments armory se set karo — match mein lagte hain.", 15, Color(1, 1, 1, 0.55))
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
	if (full and _medkits <= 0) or (not full and _bandages <= 0):
		return
	# match/host validates + applies; LAN guest is optimistic here and
	# refunded via refund_med() if the host rejects (count/cooldown).
	if match_ref.has_method("request_heal") and not match_ref.request_heal(full):
		return
	if full:
		_medkits -= 1
	else:
		_bandages -= 1
	_heal_cooldown = 1.0
	set_health(p.health)
	_refresh_bag()

## Host med-count sync (join/reconnect restore + heal results).
func set_meds(bandages: int, medkits: int) -> void:
	_bandages = maxi(0, bandages)
	_medkits = maxi(0, medkits)
	if _bag_panel and _bag_panel.visible:
		_refresh_bag()

func refund_med(full: bool) -> void:
	if full:
		_medkits += 1
	else:
		_bandages += 1
	if _bag_panel and _bag_panel.visible:
		_refresh_bag()

# -------------------------------------------------------------- process ----
func _process(delta: float) -> void:
	if not _built or match_ref == null or match_ref.local_player == null:
		return
	_heal_cooldown = maxf(0.0, _heal_cooldown - delta)
	var p: Player = match_ref.local_player
	# Sprint sensitivity + deadzone (Settings): scale forward joystick so
	# sprint (player threshold touch_move.y < -0.92) triggers earlier/later.
	var joy: Vector2 = _joystick.value
	var dz := clampf(float(GS.settings.get("joystick_deadzone", 0.12)), 0.0, 0.4)
	if joy.length() < dz:
		joy = Vector2.ZERO
	else:
		# rescale past the deadzone so speed ramps from 0 instead of
		# jumping straight to deadzone magnitude (v1.8 touch audit)
		joy = joy.normalized() * clampf(
			(joy.length() - dz) / maxf(0.05, 1.0 - dz), 0.0, 1.0)
	if joy.y < 0.0:
		joy.y = clampf(joy.y * clampf(float(GS.settings.get("sprint_sensitivity", 1.0)), 0.5, 1.6), -1.0, 0.0)
	if joy != Vector2.ZERO:
		p.touch_move = joy
		set_meta("joy_active", true)
	elif has_meta("joy_active") and get_meta("joy_active"):
		p.touch_move = Vector2.ZERO
		set_meta("joy_active", false)
	# Left fire always-on (Settings): off = hide left fire while ADS.
	if _elements.has("fire_left"):
		(_elements["fire_left"] as Control).visible = \
			bool(GS.settings.get("left_fire", false)) \
			and (bool(GS.settings.get("left_fire_always", true)) or not p.ads)
	# Camera height lives in player.gd _update_camera (v0.8.0).
	# Pick-Up auto-equip: LMG ammo appearing = pickup happened (match.gd
	# walk-over); equip it immediately if the setting is on.
	var buzz_ammo := int(p.ammo.get("buzzsaw", 0))
	if buzz_ammo > _last_buzz_ammo and bool(GS.settings.get("pickup_auto_equip", true)) \
			and p.alive and p.weapon_id != "buzzsaw":
		p.switch_weapon("buzzsaw")
	_last_buzz_ammo = buzz_ammo
	_scope.visible = p.ads and (p.weapon_id == "marksman" or p.weapon_id == "longshot") and p.alive
	_compass.target_heading = fposmod(-rad_to_deg(p.yaw), 360.0)
	_poll_gunfire(p)
	_team_refresh_t -= delta
	if _team_refresh_t <= 0.0:
		_team_refresh_t = 0.25
		_refresh_team_list()
	_refresh_throw_toggle(p)
	_set_active("ads", p.ads)
	_set_active("crouch", p.stance == "crouch")
	_set_active("prone", p.stance == "prone")
	if _fps_label.visible:
		_fps_label.text = str(Engine.get_frames_per_second()) + " FPS"
		if Net.is_online and Net.ping_ms >= 0:
			_fps_label.text += " · " + str(Net.ping_ms) + " ms"
	if _fuse_arc:
		var cooking: bool = p.is_cooking()
		_fuse_arc.visible = cooking
		if cooking:
			_fuse_arc.frac = p.cook_frac()
			_fuse_arc.queue_redraw()
			if match_ref:
				match_ref.update_grenade_arc(p._grenade_arc_points(),
				p.throw_underhand())
	var mm: Control = get_meta("minimap")
	if mm:
		mm.queue_redraw()
	_update_scoreboard(delta)
	_update_shield_pill(p)
	if _hitmarker.modulate.a > 0.0:
		_hitmarker.modulate.a = maxf(0.0, _hitmarker.modulate.a - delta * 3.0)

# Pill label = selected mode; colour = effective throw right now
# (AUTO follows aim), matching the arc dots in match.gd.
func _refresh_throw_toggle(p: Player) -> void:
	if _throw_toggle == null or p == null:
		return
	var mode := p.throw_mode()
	var under := p.throw_underhand()
	var col := Color(0.35, 0.9, 1.0) if under else Color(1.0, 0.85, 0.3)
	_throw_toggle.text = mode.to_upper()
	_throw_toggle.add_theme_color_override("font_color", col)
	var sb := _throw_toggle.get_theme_stylebox("normal") as StyleBoxFlat
	if sb:
		sb.border_color = Color(col, 0.9)

func _set_active(id: String, on: bool) -> void:
	if not _elements.has(id):
		return
	var b := _elements[id] as Button
	if bool(b.get_meta("hud_active", false)) != on:
		b.set_meta("hud_active", on)
		for child in b.get_children():
			(child as Control).queue_redraw()

# Enemy gunfire -> compass bearing markers (polls each enemy's last-shot
# timestamp; no match.gd/player.gd changes needed). Range-gated like PUBG.
func _poll_gunfire(p: Player) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for pl in match_ref.players:
		if pl == p or pl.team == match_ref.local_team or not pl.alive:
			continue
		var shot_at := float(pl.get("_last_shot_at"))
		var key: int = pl.get_instance_id()
		if shot_at > float(_last_shot_seen.get(key, -99.0)):
			_last_shot_seen[key] = shot_at
			if now - shot_at < 0.25 and pl.global_position.distance_to(p.global_position) < 70.0:
				var d: Vector3 = pl.global_position - p.global_position
				_compass.add_gunfire(rad_to_deg(atan2(d.x, -d.z)))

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
	if _grenade_badge:
		_grenade_badge.text = "x" + str(p.grenades)
	for wid in _weapon_buttons:
		var wb := _weapon_buttons[wid] as Button
		var sel: bool = wid == p.weapon_id
		wb.modulate = Color(1.25, 1.12, 0.85) if sel else Color(1, 1, 1, 0.85)
		var sb := wb.get_theme_stylebox("normal") as StyleBoxFlat
		if sb:
			sb.border_color = UiKit.ACCENT if sel else Color(1, 1, 1, 0.40)
			sb.set_border_width_all(2 if sel else 1)
			sb.bg_color = Color(0.98, 0.55, 0.15, 0.30) if sel else Color(0.04, 0.06, 0.08, 0.45)

func set_score(a: int, b: int) -> void:
	if not _built:
		return
	_score_a.text = str(a)
	_score_b.text = str(b)

func set_team_list(_text: String) -> void:
	if not _built:
		return
	_refresh_team_list()

func add_killfeed(text: String, color: Color) -> void:
	if not _built:
		print("[FEED] ", text)
		return
	var panel := PanelContainer.new()
	var ksb := UiKit.style(Color(0.04, 0.06, 0.08, 0.55), 5, Color(1, 1, 1, 0.15), 1)
	ksb.content_margin_left = 8
	ksb.content_margin_right = 8
	ksb.content_margin_top = 3
	ksb.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", ksb)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_killfeed.add_child(panel)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(l)
	while _killfeed.get_child_count() > 5:
		_killfeed.get_child(0).queue_free()
	var tw := create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(panel, "modulate:a", 0.0, 0.8)
	tw.tween_callback(panel.queue_free)

func show_hitmarker(kill: bool) -> void:
	if not bool(GS.settings.get("hitmarker", true)):
		return
	_hitmarker.modulate = Color(1, 0.25, 0.15, 1) if kill else Color(1, 1, 1, 1)

func show_pickup_prompt(text: String) -> void:
	if _pickup_prompt == null:
		return
	if _pickup_prompt.text != text:
		_pickup_prompt.text = text
	_pickup_prompt.visible = text != ""

func show_respawn(text: String) -> void:
	_respawn_label.text = text
	_respawn_label.visible = text != ""

func show_countdown(text: String, sub := "") -> void:
	if _countdown_label == null:
		return
	_countdown_label.text = text
	_countdown_label.visible = text != ""
	_countdown_label.modulate = Color(0.45, 1.0, 0.50) if text == "GO!" else Color.WHITE
	if text != "":
		_countdown_label.pivot_offset = Vector2(260, 90)
		_countdown_label.scale = Vector2.ONE * 1.45
		var tw := create_tween()
		tw.tween_property(_countdown_label, "scale", Vector2.ONE, 0.32) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_countdown_sub.text = sub
	_countdown_sub.visible = sub != ""

func show_end(text: String) -> void:
	# QA v0.8: show_results() frees _end_label with the other rows;
	# calling show_end afterwards dereferenced a freed label
	if not is_instance_valid(_end_label):
		_end_label = Label.new()
		_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_end_label.add_theme_font_size_override("font_size", 24)
		_results_box.add_child(_end_label)
	_end_label.text = text
	_end_panel.visible = true
	_pause_panel.visible = false
	_bag_panel.visible = false

## PUBG-style results: VICTORY/DEFEAT banner, score, MVP line, then a
## table per team — Player | K | D | A | Damage | Accuracy.
func show_results(data: Dictionary) -> void:
	# QA v0.8: detach immediately — queue_free alone left the old rows
	# in the box for a frame, so a same-frame re-show duplicated them
	for c in _results_box.get_children():
		_results_box.remove_child(c)
		c.queue_free()
	var winner := int(data.get("winner", 0))
	var sc: Array = data.get("score", [0, 0])
	var won: bool = winner == match_ref.local_team
	var banner := UiKit.label(_results_box, "VICTORY" if won else "DEFEAT",
		54, Color(1.0, 0.80, 0.25) if won else Color(0.95, 0.45, 0.40))
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var score_l := UiKit.label(_results_box,
		"BLUE  %d  —  %d  RED" % [int(sc[0]), int(sc[1])], 26, Color.WHITE)
	score_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var mvp_l := UiKit.label(_results_box, "★ MVP — " + String(data.get("mvp", "")),
		24, Color(1.0, 0.85, 0.35))
	mvp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rows: Array = data.get("rows", [])
	for team in [0, 1]:
		var head := UiKit.label(_results_box,
			"BLUE TEAM" if team == 0 else "RED TEAM", 19,
			Player.TEAM_COLORS[team].lightened(0.45))
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_results_row(["Player", "K", "D", "A", "Damage", "Accuracy"],
			Color(1, 1, 1, 0.55), false)
		for r in rows:
			if int(r["team"]) != team:
				continue
			var pname := String(r["name"])
			if bool(r.get("mvp", false)):
				pname = "★ " + pname
			if bool(r.get("local", false)):
				pname += " (you)"
			_results_row([pname, str(int(r["kills"])), str(int(r["deaths"])),
				str(int(r["assists"])), str(int(r["damage"])),
				str(int(r["accuracy"])) + "%"],
				Color(1.0, 0.90, 0.55) if bool(r.get("local", false)) else Color.WHITE,
				bool(r.get("mvp", false)))
	_end_panel.visible = true
	_pause_panel.visible = false
	_bag_panel.visible = false

func _results_row(cells: Array, color: Color, bold: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_results_box.add_child(row)
	var widths := [250, 60, 60, 60, 110, 110]
	for i in range(cells.size()):
		var l := UiKit.label(row, String(cells[i]), 20 if bold else 19, color)
		l.custom_minimum_size.x = widths[i]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i == 0 \
			else HORIZONTAL_ALIGNMENT_CENTER
		l.clip_text = true

# ------------------------------------------------- v1.7 scoreboard + shield --
## Mid-match scoreboard: hold TAB (desktop) or tap the score strip
## (touch) to toggle. Both teams, K/D/A, sorted by kills, local row
## highlighted, dead players dimmed. PUBG TDM placement: centre panel.
func _build_scoreboard() -> void:
	# transparent tap target over the score strip (touch toggle)
	var tap := TouchButton.new()
	tap.anchor_left = 0.5
	tap.anchor_right = 0.5
	tap.offset_left = -175
	tap.offset_right = 175
	tap.offset_top = 44
	tap.offset_bottom = 90
	tap.focus_mode = Control.FOCUS_NONE
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus"]:
		tap.add_theme_stylebox_override(st, empty)
	tap.pressed.connect(func():
		_sb_touch_open = not _sb_touch_open
		if _sb_touch_open:
			_refresh_scoreboard())
	add_child(tap)
	_scoreboard = PanelContainer.new()
	_scoreboard.anchor_left = 0.5
	_scoreboard.anchor_top = 0.5
	_scoreboard.anchor_right = 0.5
	_scoreboard.anchor_bottom = 0.5
	_scoreboard.offset_left = -380
	_scoreboard.offset_right = 380
	_scoreboard.offset_top = -152
	_scoreboard.offset_bottom = 152
	_scoreboard.add_theme_stylebox_override("panel",
		UiKit.style(Color(0.05, 0.07, 0.10, 0.88), 12, Color(1, 1, 1, 0.22), 1))
	_scoreboard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scoreboard.z_index = 62
	_scoreboard.visible = false
	add_child(_scoreboard)
	_sb_box = VBoxContainer.new()
	_sb_box.add_theme_constant_override("separation", 5)
	_sb_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scoreboard.add_child(_sb_box)

func _update_scoreboard(delta: float) -> void:
	if _scoreboard == null:
		return
	var open := _sb_touch_open or Input.is_key_pressed(KEY_TAB)
	if open != _scoreboard.visible:
		_scoreboard.visible = open
		if open:
			_refresh_scoreboard()
	if open:
		_sb_refresh_t -= delta
		if _sb_refresh_t <= 0.0:
			_sb_refresh_t = 0.3
			_refresh_scoreboard()

func _refresh_scoreboard() -> void:
	if _sb_box == null or match_ref == null:
		return
	for c in _sb_box.get_children():
		_sb_box.remove_child(c)
		c.queue_free()
	var title := UiKit.label(_sb_box, "BLUE  %d  —  %d  RED      FIRST TO %d" % [
		int(match_ref.score[0]), int(match_ref.score[1]),
		int(match_ref.target_score)], 26, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 18)
	cols.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sb_box.add_child(cols)
	for team in [0, 1]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 4)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cols.add_child(col)
		var head := UiKit.label(col, "BLUE TEAM" if team == 0 else "RED TEAM",
			19, Player.TEAM_COLORS[team].lightened(0.5))
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_sb_row(col, ["Player", "K", "D", "A"], Color(1, 1, 1, 0.55), false)
		var rows: Array = []
		for pl in match_ref.players:
			if pl.team == team:
				rows.append(pl)
		rows.sort_custom(func(a, b):
			if a.kills != b.kills:
				return a.kills > b.kills
			return a.deaths < b.deaths)
		for pl in rows:
			var col_c := Color.WHITE
			if pl == match_ref.local_player:
				col_c = Color(1.0, 0.90, 0.55)
			elif not pl.alive:
				col_c = Color(1, 1, 1, 0.40)
			var pname: String = pl.pname + (" (you)" if pl == match_ref.local_player else "")
			if not pl.alive:
				pname = "✕ " + pname
			_sb_row(col, [pname, str(pl.kills), str(pl.deaths), str(pl.assists)],
				col_c, pl == match_ref.local_player)
	var hint := UiKit.label(_sb_box, "TAB / tap score to close", 14,
		Color(1, 1, 1, 0.45))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _sb_row(parent: VBoxContainer, cells: Array, color: Color, bold: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	var widths := [205, 42, 42, 42]
	for i in range(cells.size()):
		var l := UiKit.label(row, String(cells[i]), 20 if bold else 19, color)
		l.custom_minimum_size.x = widths[i]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i == 0 \
			else HORIZONTAL_ALIGNMENT_CENTER
		l.clip_text = true
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Spawn-protection timer pill above the health bar (the 3D shield
## bubble is player.gd; this is the local player's countdown).
func _build_shield_pill() -> void:
	_shield_pill = PanelContainer.new()
	_shield_pill.anchor_left = 0.5
	_shield_pill.anchor_right = 0.5
	_shield_pill.anchor_top = 0.862
	_shield_pill.anchor_bottom = 0.862
	_shield_pill.offset_left = -150
	_shield_pill.offset_right = 150
	_shield_pill.offset_top = -86
	_shield_pill.offset_bottom = -44
	_shield_pill.add_theme_stylebox_override("panel",
		UiKit.style(Color(0.06, 0.16, 0.22, 0.78), 10,
		Color(0.40, 0.85, 1.0, 0.9), 2))
	_shield_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shield_pill.z_index = 58
	_shield_pill.visible = false
	add_child(_shield_pill)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shield_pill.add_child(vb)
	_shield_label = UiKit.label(vb, "🛡 SPAWN PROTECTION 5.0", 17,
		Color(0.65, 0.92, 1.0))
	_shield_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shield_bar = ProgressBar.new()
	_shield_bar.min_value = 0.0
	_shield_bar.max_value = 5.0
	_shield_bar.value = 5.0
	_shield_bar.custom_minimum_size = Vector2(260, 7)
	_shield_bar.show_percentage = false
	_shield_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	bg.set_corner_radius_all(4)
	_shield_bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.40, 0.85, 1.0)
	fill.set_corner_radius_all(4)
	_shield_bar.add_theme_stylebox_override("fill", fill)
	vb.add_child(_shield_bar)

func _update_shield_pill(p: Player) -> void:
	if _shield_pill == null:
		return
	var left := p.invincible_until - Time.get_ticks_msec() / 1000.0
	var show := p.alive and left > 0.0
	_shield_pill.visible = show
	if show:
		_shield_label.text = "🛡 SPAWN PROTECTION %.1f" % left
		_shield_bar.value = clampf(left, 0.0, 5.0)

## QA/dev hook: force the scoreboard open/closed.
func set_scoreboard_open(open: bool) -> void:
	_sb_touch_open = open
	if _scoreboard:
		_scoreboard.visible = open
		if open:
			_refresh_scoreboard()
