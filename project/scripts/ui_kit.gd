extends RefCounted
# Shared UI helpers + Account integration hook.
#
# ACCOUNT HOOK: aligned with scripts/account.gd (Account autoload). The
# login UI calls, when present:
#   Account.create_guest(display_name) -> Dictionary
#   Account.sign_in_google() -> bool   (+ is_google_configured() -> bool)
#   Account.is_signed_in() -> bool
#   Account.get_public_profile() -> Dictionary {provider, display_name, ...}
# Lookup is defensive (root node, then Engine singleton) and every call is
# has_method()-guarded, so a missing/partial Account module never crashes UI.
# Without Account: Guest = local profile (works fully), Google shows a
# "jald aa raha hai" toast.

const ACCENT := Color(0.98, 0.55, 0.15)
const TEAL := Color(0.10, 0.75, 0.72)
const PANEL := Color(0.08, 0.11, 0.16, 0.88)
const PANEL_LIGHT := Color(0.14, 0.19, 0.26, 0.92)

static func style(bg: Color, radius := 12, border := Color(1, 1, 1, 0.18), border_w := 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

static func button(parent: Node, text: String, font := 22, bg := PANEL) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font)
	b.add_theme_stylebox_override("normal", style(bg))
	b.add_theme_stylebox_override("hover", style(bg.lightened(0.15)))
	b.add_theme_stylebox_override("pressed", style(ACCENT))
	b.add_theme_stylebox_override("disabled", style(Color(0.10, 0.12, 0.15, 0.55)))
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): GS.play_ui_click())
	parent.add_child(b)
	return b

static func label(parent: Node, text: String, font := 20, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

# Centre-anchored placement: anchor point (ax, ay) = centre of the control.
static func place(c: Control, ax: float, ay: float, w: float, h: float) -> void:
	c.anchor_left = ax
	c.anchor_top = ay
	c.anchor_right = ax
	c.anchor_bottom = ay
	c.offset_left = -w / 2
	c.offset_right = w / 2
	c.offset_top = -h / 2
	c.offset_bottom = h / 2

static func toast(parent: Node, text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style(Color(0.05, 0.07, 0.10, 0.95), 12, TEAL))
	place(panel, 0.5, 0.90, 640, 56)
	panel.z_index = 90
	parent.add_child(panel)
	var l := label(panel, text, 20, Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tw := panel.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(panel, "modulate:a", 0.0, 0.4)
	tw.tween_callback(panel.queue_free)

# ------------------------------------------------------------ Account ----
static func account(tree: SceneTree) -> Object:
	if tree and tree.root:
		var n := tree.root.get_node_or_null("Account")
		if n:
			return n
	if Engine.has_singleton("Account"):
		return Engine.get_singleton("Account")
	return null

static func account_status(tree: SceneTree) -> String:
	var acc := account(tree)
	if acc == null:
		return "Guest (local profile)"
	if acc.has_method("get_public_profile"):
		var prof = acc.call("get_public_profile")
		if prof is Dictionary and String(prof.get("display_name", "")) != "":
			var provider := String(prof.get("provider", "guest"))
			return String(prof["display_name"]) + (" (Google)" if provider == "google" else " (Guest)")
	if acc.has_method("is_signed_in") and bool(acc.call("is_signed_in")):
		return "Signed in (Google)"
	return "Guest (local profile)"

# ------------------------------------------------------- HUD icon buttons ----
# PUBG-style round translucent buttons with original code-drawn white icons.
# No ripped art: every glyph below is lines/polygons drawn in _draw().
const ICON_FOR_ELEMENT := {
	"fire": "fire", "fire_left": "fire", "ads": "ads", "peek_l": "peek_l",
	"peek_r": "peek_r", "jump": "jump", "crouch": "crouch", "prone": "prone",
	"reload": "reload", "grenade": "grenade", "sprint": "sprint",
	"backpack": "backpack", "gear": "gear", "joystick": "joystick",
	"emote": "emote",
}

static func make_icon(icon_id: String) -> Control:
	var ic := HudIcon.new()
	ic.icon_id = icon_id
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return ic

static func hud_icon_button(icon_id: String) -> Button:
	var b := Button.new()
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = false
	style_hud_button(b, 80.0)
	var ic := make_icon(icon_id)
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(ic)
	b.button_down.connect(func(): ic.queue_redraw())
	b.button_up.connect(func(): ic.queue_redraw())
	b.toggled.connect(func(_on): ic.queue_redraw())
	b.resized.connect(func(): ic.queue_redraw())
	return b

static func style_hud_button(b: Button, diameter: float, selected := false) -> void:
	var r := int(maxf(diameter, 8.0) / 2.0)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.98, 0.55, 0.15, 0.38) if selected else Color(0.04, 0.06, 0.08, 0.42)
	normal.border_color = ACCENT if selected else Color(1, 1, 1, 0.55)
	normal.set_border_width_all(3 if selected else 2)
	normal.set_corner_radius_all(r)
	normal.set_content_margin_all(0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(1, 1, 1, 0.38)
	pressed.border_color = Color(1, 1, 1, 0.95)
	pressed.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", normal)

class HudIcon:
	extends Control
	var icon_id := "fire"
	var _c := Vector2.ZERO
	var _u := 10.0
	var _col := Color(1, 1, 1, 0.95)
	var _dark := Color(0.05, 0.07, 0.09, 0.85)

	func _pt(x: float, y: float) -> Vector2:
		return _c + Vector2(x, y) * _u

	func _line(x1: float, y1: float, x2: float, y2: float, w := 1.0, col := Color(-1, -1, -1, -1)) -> void:
		draw_line(_pt(x1, y1), _pt(x2, y2), _col if col.a < 0.0 else col, maxf(2.0, _u * 0.13 * w), true)

	func _poly(pts: Array, col := Color(-1, -1, -1, -1)) -> void:
		var arr := PackedVector2Array()
		for p in pts:
			arr.append(_pt(p.x, p.y))
		draw_colored_polygon(arr, _col if col.a < 0.0 else col)

	func _circ(x: float, y: float, r: float, filled := true, w := 1.0, col := Color(-1, -1, -1, -1)) -> void:
		var cc := _col if col.a < 0.0 else col
		if filled:
			draw_circle(_pt(x, y), r * _u, cc)
		else:
			draw_arc(_pt(x, y), r * _u, 0.0, TAU, 48, cc, maxf(2.0, _u * 0.12 * w), true)

	func _ellipse(x: float, y: float, rx: float, ry: float, col := Color(-1, -1, -1, -1)) -> void:
		var arr := PackedVector2Array()
		for i in range(36):
			var a := TAU * float(i) / 36.0
			arr.append(_pt(x + cos(a) * rx, y + sin(a) * ry))
		draw_colored_polygon(arr, _col if col.a < 0.0 else col)

	func _figure(head: Vector2, joints: Array, w := 1.05) -> void:
		_circ(head.x, head.y, 0.20)
		for seg in joints:
			_line(seg[0].x, seg[0].y, seg[1].x, seg[1].y, w)

	func _draw() -> void:
		if size.x < 8.0 or size.y < 8.0:
			return
		_c = size / 2.0
		_u = minf(size.x, size.y) * 0.335
		var active := false
		var parent := get_parent()
		if parent is Button:
			var b := parent as Button
			active = b.is_pressed() or b.button_pressed or bool(b.get_meta("hud_active", false))
		_col = Color(1.0, 0.82, 0.45, 1.0) if active else Color(1, 1, 1, 0.95)
		match icon_id:
			"fire": _draw_bullet(1.0)
			"ads":
				_circ(0, 0, 0.68, false, 1.1)
				_line(0, -0.98, 0, -0.40, 1.1); _line(0, 0.40, 0, 0.98, 1.1)
				_line(-0.98, 0, -0.40, 0, 1.1); _line(0.40, 0, 0.98, 0, 1.1)
				_circ(0, 0, 0.09)
			"jump":
				_figure(Vector2(-0.18, -0.66), [
					[Vector2(-0.18, -0.44), Vector2(-0.08, 0.02)],
					[Vector2(-0.15, -0.32), Vector2(0.38, -0.58)],
					[Vector2(-0.15, -0.32), Vector2(-0.58, -0.02)],
					[Vector2(-0.08, 0.02), Vector2(0.30, 0.38)],
					[Vector2(0.30, 0.38), Vector2(0.22, 0.78)],
					[Vector2(-0.08, 0.02), Vector2(-0.48, 0.32)],
					[Vector2(-0.48, 0.32), Vector2(-0.74, 0.18)]])
				_line(-0.55, 0.95, 0.55, 0.95, 0.8)
			"crouch":
				_figure(Vector2(0.10, -0.58), [
					[Vector2(0.02, -0.38), Vector2(-0.30, 0.02)],
					[Vector2(-0.08, -0.24), Vector2(0.48, 0.22)],
					[Vector2(-0.30, 0.02), Vector2(0.32, 0.32)],
					[Vector2(0.32, 0.32), Vector2(0.30, 0.82)],
					[Vector2(-0.30, 0.02), Vector2(-0.58, 0.48)],
					[Vector2(-0.58, 0.48), Vector2(-0.18, 0.82)]])
				_line(-0.70, 0.95, 0.70, 0.95, 0.8)
			"prone":
				_circ(-0.68, -0.22, 0.20)
				_line(-0.48, -0.10, 0.42, 0.22, 1.15)
				_line(0.42, 0.22, 0.92, 0.30, 1.05)
				_line(0.42, 0.22, 0.86, 0.58, 1.05)
				_line(-0.34, -0.02, -0.08, 0.46, 1.05)
				_line(-0.98, 0.34, -0.06, 0.12, 1.25)   # rifle
				_line(-0.42, 0.24, -0.34, 0.48, 1.0)    # magazine
				_line(-0.85, 0.92, 0.95, 0.92, 0.8)
			"peek_l": _draw_peek(-1.0)
			"peek_r": _draw_peek(1.0)
			"reload":
				draw_arc(_c, 0.68 * _u, deg_to_rad(-35.0), deg_to_rad(285.0), 48, _col, maxf(2.5, _u * 0.17), true)
				var tip := Vector2(cos(deg_to_rad(-35.0)), sin(deg_to_rad(-35.0))) * 0.68
				_poly([tip + Vector2(0.34, -0.05), tip + Vector2(-0.10, -0.30), tip + Vector2(-0.16, 0.22)])
				_draw_bullet(0.42)
			"grenade":
				_ellipse(0.0, 0.28, 0.52, 0.62)
				_line(-0.50, 0.05, 0.50, 0.05, 0.7, _dark)
				_line(-0.52, 0.48, 0.52, 0.48, 0.7, _dark)
				_line(0.0, -0.30, 0.0, 0.88, 0.7, _dark)
				_poly([Vector2(-0.20, -0.52), Vector2(0.20, -0.52), Vector2(0.20, -0.30), Vector2(-0.20, -0.30)])
				_line(0.16, -0.50, 0.62, -0.78, 0.9)
				_circ(0.66, -0.62, 0.20, false, 0.9)
			"sprint":
				_figure(Vector2(0.38, -0.68), [
					[Vector2(0.30, -0.46), Vector2(-0.02, -0.02)],
					[Vector2(0.18, -0.34), Vector2(0.62, -0.08)],
					[Vector2(0.62, -0.08), Vector2(0.42, 0.28)],
					[Vector2(0.18, -0.34), Vector2(-0.28, -0.52)],
					[Vector2(-0.02, -0.02), Vector2(0.48, 0.34)],
					[Vector2(0.48, 0.34), Vector2(0.44, 0.82)],
					[Vector2(-0.02, -0.02), Vector2(-0.52, 0.30)],
					[Vector2(-0.52, 0.30), Vector2(-0.88, 0.18)]])
				_line(-0.95, -0.55, -0.55, -0.55, 0.8)
				_line(-0.98, -0.22, -0.62, -0.22, 0.8)
			"backpack":
				_poly([Vector2(-0.50, 0.88), Vector2(-0.50, -0.30), Vector2(-0.30, -0.66),
					Vector2(0.30, -0.66), Vector2(0.50, -0.30), Vector2(0.50, 0.88)])
				draw_arc(_pt(0, -0.66), 0.22 * _u, PI, TAU, 24, _col, maxf(2.0, _u * 0.13), true)
				_line(-0.50, -0.22, 0.50, -0.22, 0.8, _dark)
				_line(-0.26, -0.22, -0.26, 0.88, 0.8, _dark)
				_line(0.26, -0.22, 0.26, 0.88, 0.8, _dark)
				_line(-0.50, 0.42, 0.50, 0.42, 0.8, _dark)
			"gear":
				for i in range(8):
					var a := TAU * float(i) / 8.0
					_line(cos(a) * 0.42, sin(a) * 0.42, cos(a) * 0.84, sin(a) * 0.84, 2.1)
				_circ(0, 0, 0.56)
				_circ(0, 0, 0.24, true, 1.0, _dark)
			"emote":
				# round smiley, same glyph as the in-match emote button
				# (hud.gd EmoteIcon) so the HUD-editor proxy matches it
				_circ(0, 0, 0.78, false, 1.0)
				_circ(-0.30, -0.22, 0.10)
				_circ(0.30, -0.22, 0.10)
				draw_arc(_pt(0, 0.05), 0.42 * _u, deg_to_rad(25.0),
					deg_to_rad(155.0), 32, _col, maxf(2.0, _u * 0.13), true)
			"joystick":
				_circ(0, 0, 0.88, false, 0.55)
				_circ(0, 0, 0.42, false, 0.7)
				_circ(0, 0, 0.14)
			"gun": _draw_gun()
			"person":
				_circ(0, -0.42, 0.34)
				draw_arc(_pt(0, 0.95), 0.62 * _u, PI, TAU, 32, _col, maxf(3.0, _u * 0.34), true)
			"users":
				_circ(-0.34, -0.40, 0.28)
				draw_arc(_pt(-0.34, 0.92), 0.48 * _u, PI, TAU, 28, _col, maxf(3.0, _u * 0.30), true)
				_circ(0.42, -0.34, 0.24)
				draw_arc(_pt(0.42, 0.92), 0.40 * _u, PI, TAU, 28, _col, maxf(3.0, _u * 0.26), true)
			"trophy":
				_poly([Vector2(-0.48, -0.75), Vector2(0.48, -0.75), Vector2(0.40, -0.05),
					Vector2(0.16, 0.22), Vector2(-0.16, 0.22), Vector2(-0.40, -0.05)])
				draw_arc(_pt(-0.55, -0.48), 0.24 * _u, PI * 0.5, PI * 1.5, 20, _col, maxf(2.0, _u * 0.12), true)
				draw_arc(_pt(0.55, -0.48), 0.24 * _u, -PI * 0.5, PI * 0.5, 20, _col, maxf(2.0, _u * 0.12), true)
				_line(0, 0.22, 0, 0.62, 1.4)
				_line(-0.42, 0.82, 0.42, 0.82, 1.6)
			"crate":
				_poly([Vector2(-0.75, -0.55), Vector2(0.75, -0.55), Vector2(0.75, 0.75), Vector2(-0.75, 0.75)])
				_line(-0.75, -0.55, 0.75, 0.75, 0.8, _dark)
				_line(0.75, -0.55, -0.75, 0.75, 0.8, _dark)
				_line(-0.75, -0.18, 0.75, -0.18, 0.8, _dark)
			"home":
				_poly([Vector2(0, -0.85), Vector2(0.80, -0.10), Vector2(0.58, -0.10),
					Vector2(0.58, 0.80), Vector2(-0.58, 0.80), Vector2(-0.58, -0.10), Vector2(-0.80, -0.10)])
				_poly([Vector2(-0.18, 0.80), Vector2(-0.18, 0.18), Vector2(0.18, 0.18), Vector2(0.18, 0.80)], _dark)
			_: _circ(0, 0, 0.5, false, 1.2)

	func _draw_bullet(s: float) -> void:
		_poly([Vector2(-0.27, -0.18) * s, Vector2(-0.27, -0.52) * s, Vector2(-0.14, -0.82) * s,
			Vector2(0, -0.98) * s, Vector2(0.14, -0.82) * s, Vector2(0.27, -0.52) * s,
			Vector2(0.27, -0.18) * s])
		_poly([Vector2(-0.27, -0.06) * s, Vector2(0.27, -0.06) * s,
			Vector2(0.27, 0.72) * s, Vector2(-0.27, 0.72) * s])
		_poly([Vector2(-0.34, 0.78) * s, Vector2(0.34, 0.78) * s,
			Vector2(0.34, 0.94) * s, Vector2(-0.34, 0.94) * s])
		_line(-0.27 * s, 0.16 * s, 0.27 * s, 0.16 * s, 0.7, _dark)
		_line(-0.27 * s, 0.52 * s, 0.27 * s, 0.52 * s, 0.7, _dark)

	func _draw_peek(dir: float) -> void:
		# head + shoulder leaning out from a wall, chevron shows the side
		_line(-dir * 0.42, -0.95, -dir * 0.42, 0.95, 2.2)
		_circ(dir * 0.18, -0.48, 0.30)
		draw_arc(_pt(dir * 0.18, 0.62), 0.46 * _u, PI, TAU, 28, _col, maxf(3.0, _u * 0.30), true)
		_line(dir * 0.42, 0.72, dir * 0.78, 0.95, 1.1)
		_line(dir * 0.78, 0.95, dir * 0.42, 1.0, 1.1)

	func _draw_gun() -> void:
		_poly([Vector2(-1.45, 0.05), Vector2(-1.05, -0.28), Vector2(-0.55, -0.30),
			Vector2(-0.45, -0.52), Vector2(-0.05, -0.52), Vector2(0.02, -0.30),
			Vector2(0.85, -0.28), Vector2(1.50, -0.20), Vector2(1.50, -0.02),
			Vector2(0.70, 0.02), Vector2(0.55, 0.48), Vector2(0.22, 0.48),
			Vector2(0.28, 0.05), Vector2(-0.30, 0.05), Vector2(-0.42, 0.42),
			Vector2(-0.72, 0.42), Vector2(-0.78, 0.08), Vector2(-1.30, 0.38)])

# ------------------------------------------------------------- compass ----
# Top-centre compass strip: degrees, cardinal letters, ticks, smooth yaw
# following and fading enemy-gunfire bearing markers.
class CompassStrip:
	extends Control
	var heading := 0.0        # smoothed, degrees 0=N 90=E
	var target_heading := 0.0
	var _markers: Array = []  # {bearing: float, age: float}
	const SPAN := 130.0       # degrees visible across the strip
	const CARDINALS := {0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SW", 270: "W", 315: "NW"}

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_process(true)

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
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.05, 0.07, 0.38))
		draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), Color(1, 1, 1, 0.28), 1.0)
		var font := get_theme_default_font()
		var first := int(floor((heading - SPAN / 2.0) / 5.0)) * 5
		for k in range(0, int(SPAN / 5.0) + 2):
			var deg := first + k * 5
			var d := wrapf(float(deg) - heading, -180.0, 180.0)
			var x := cx + d * ppd
			if x < 2.0 or x > size.x - 2.0:
				continue
			var norm := int(fposmod(float(deg), 360.0))
			var tick_h := 6.0
			if norm % 45 == 0:
				tick_h = 13.0
			elif norm % 15 == 0:
				tick_h = 10.0
			draw_line(Vector2(x, size.y), Vector2(x, size.y - tick_h), Color(1, 1, 1, 0.75), 1.5)
			if CARDINALS.has(norm):
				var txt: String = CARDINALS[norm]
				var fs := 21 if txt.length() == 1 else 15
				var col := Color(1.0, 0.42, 0.28) if norm == 0 else Color(1, 1, 1, 0.95)
				var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				draw_string(font, Vector2(x - tw / 2.0, 21.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
			elif norm % 15 == 0:
				var txt := str(norm)
				var tw2 := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
				draw_string(font, Vector2(x - tw2 / 2.0, 17.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.70))
		# enemy gunfire markers (orange wedge + tick, fade out)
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
		# centre caret + hairline
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 6, 0), Vector2(cx + 6, 0), Vector2(cx, 9)]), Color(0.98, 0.55, 0.15, 0.95))
		draw_line(Vector2(cx, 9), Vector2(cx, size.y), Color(0.98, 0.55, 0.15, 0.55), 1.0)
