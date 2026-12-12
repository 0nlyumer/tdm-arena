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
var _minimap_t := 0.0  # Child Y minimap redraw throttle
var _minimap_ctrl: Control  # BS perf: get_meta har frame tha
var _joy_active := false  # BS perf: has/get/set_meta har frame tha
var _grenade_badge: Label
var _reload_btn: Button  # AY point 10: wazeh reload button + caption
var _reload_cap: Label
var _throw_toggle: Button  # v1.5 AUTO/UNDER/OVER pill on the frag button
var _last_shot_seen := {}
var _weapon_label: Label
var _ammo_label: Label
var _killfeed: VBoxContainer
var _team_list: Label
var _hitmarker: Label
var _scope: Control
var _crosshair: Control
var _ch_dot: Control
var _scope_reticle: Control
var _respawn_label: Label
var _pickup_prompt: Button
var _end_panel: PanelContainer
var _end_label: Label
var _joystick: Control
var _look_circles: Control  # v3.1 PUBG-halves touch circles
var _weapon_buttons := {}
var _loadout_panel: PanelContainer  # v4.1 respawn-window loadout picker
var _loadout_row: HBoxContainer
var _loadout_sig := ""
var _loadout_ids: Array = []  # AK: cached on picker show, not per-frame
var _fps_label: Label
var _pause_panel: PanelContainer
var _countdown_label: Label
var _countdown_sub: Label
var _countdown_title: Label
var _countdown_ring: Control
var _banner_panel: PanelContainer
var _banner_title: Label
var _banner_sub: Label
var _banner_sb: StyleBoxFlat
var _banner_tween: Tween
var _end_dim: ColorRect
var _end_sb: StyleBoxFlat
var _rematch_btn: Button
var _fuse_arc: Control
var _results_box: VBoxContainer
var _bag_panel: PanelContainer
var _scoreboard: PanelContainer  # v1.7 mid-match scoreboard (TAB hold / tap score)
var _sb_box: VBoxContainer
var _sb_touch_open := false
var _sb_refresh_t := 0.0
var _sb_sig := ""  # Child AO: scoreboard rebuild sirf data badle par
var _shield_pill: PanelContainer  # v1.7 spawn-protection timer
var _shield_label: Label
var _shield_bar: ProgressBar
var _bag_label: Label
var _bag_scope_row: HFlowContainer
var _bag_scope_label: Label
var _fire_held := false  # right fire button
var _fire_left_held := false
var _peek_fire_held := false
var _last_buzz_ammo := 0  # pick-up auto-equip edge detect
var _team_list_ctrl: Control  # v2.1 single-draw team list
var _score_strip: Control  # v2.1 single-draw score strip
var _health_cluster: Control  # v2.1 single-draw health bar + number
var _baked_tex := {}  # v2.1 Button -> baked-art TextureRect
var _slot_tex := {}  # v2.1 weapon id -> [normal, selected] textures
var _fps_t := 0.0
var _throw_last_mode := ""  # BG: key string har frame allocate hota tha
var _throw_last_under := false
# v2.6.0 in-match emote wheel + procedural emote driver (local + bots).
# Bone offsets mirror character_preview.gd lobby emotes; applied in
# frame_pre_draw so they layer over clip + LifeRig + hand IK.
var _emote_btn: Button
var _emote_wheel: Control
var _emotes := {}  # player instance id -> state dict
var _emote_kill_seen := {}
var _bot_emote_next_at := 0.0
var _emote_poll_t := 0.0  # Child AS: bot-emote kill poll 5 Hz
const EMOTE_DUR := {"wave": 2.2, "dance": 2.8, "spin": 1.3,
	"jump": 1.5, "bow": 1.7}
const InventoryData := preload("res://scripts/inventory_data.gd")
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
# AY (Omer 12 Dec point 6): movement/aim drag gesture screen par
# SHOW nahi hoga -- koi touch indicator/circle nahi. State vars
# sirf is liye rakhe hain ke match.gd ka set_look_circles call aur
# touch harness (64/64) waisay hi chalein; draw bilkul band hai aur
# control hidden rehta hai. Joystick apni jagah hai (wo control hai,
# gesture indicator nahi).
class LookCircles:
	extends Control
	var cam_origin := Vector2.INF
	var cam_pos := Vector2.ZERO
	var aim_origin := Vector2.INF
	var aim_pos := Vector2.ZERO
	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		visible = false
	func _draw() -> void:
		pass  # AY: drag indicator kabhi draw nahi hota

# v2.0 countdown ring: dark disc + arc that drains 3 -> GO behind the
# big number (PUBG match-start presentation).
class CountdownRing:
	extends Control
	var frac := 1.0
	var go := false
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.46
		draw_circle(c, r, Color(0.03, 0.05, 0.08, 0.55))
		draw_arc(c, r, 0.0, TAU, 64, Color(1, 1, 1, 0.22), 5.0, true)
		var col := Color(0.45, 1.0, 0.50) if go else Color(1.0, 0.78, 0.25)
		if frac > 0.003:
			draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * frac, 64, col, 7.0, true)

# v2.1 HUD draw-call cut: static clusters that used to be 4-24 nested
# Controls (panel+labels+progress bars, each breaking canvas batching)
# are now ONE Control each. _draw emits all untextured shapes first,
# then strings grouped by font size, so Godot's canvas batcher merges
# each cluster into ~2-4 draws. Geometry/colours copied 1:1 from the
# old container layouts (verified by before/after screenshot diff).
class _Cluster:
	extends Control
	func _baseline(font: Font, fs: int, rect_y: float, rect_h: float) -> float:
		return rect_y + font.get_ascent(fs) + (rect_h - font.get_height(fs)) / 2.0
	func _sb(bg: Color, radius: int, border := Color(0, 0, 0, 0), bw := 0) -> StyleBoxFlat:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = border
		sb.set_border_width_all(bw)
		sb.set_corner_radius_all(radius)
		return sb

class TeamList:
	extends _Cluster
	var rows: Array = []  # {chip, chip_col, name, alive, hp}
	var _panel_sb: StyleBoxFlat
	var _bar_bg_sb: StyleBoxFlat
	var _fill_ok: StyleBoxFlat
	var _fill_low: StyleBoxFlat
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		_panel_sb = _sb(Color(0.10, 0.13, 0.16, 0.30), 5, Color(1, 1, 1, 0.13), 1)
		_bar_bg_sb = _sb(Color(0, 0, 0, 0.6), 4)
		_fill_ok = _sb(Color(0.45, 0.95, 0.55), 4)
		_fill_low = _sb(Color(0.95, 0.35, 0.25), 4)
	func _draw() -> void:
		var font := get_theme_default_font()
		for i in range(rows.size()):
			var y := float(i * 34)
			draw_style_box(_panel_sb, Rect2(0, y, 290, 30))
			draw_style_box(_bar_bg_sb, Rect2(148, y + 10, 74, 9))
			var hp := float(rows[i]["hp"])
			if hp > 0.0:
				draw_style_box(_fill_ok if hp > 35.0 else _fill_low,
					Rect2(148, y + 10, 74.0 * clampf(hp / 100.0, 0.0, 1.0), 9))
		for i in range(rows.size()):
			draw_string(font, Vector2(8, _baseline(font, 15, i * 34 + 4, 21)),
				str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 22, 15, rows[i]["chip_col"])
		for i in range(rows.size()):
			var col := Color.WHITE if rows[i]["alive"] else Color(1, 1, 1, 0.45)
			draw_string(font, Vector2(37, _baseline(font, 16, i * 34 + 3, 23)),
				String(rows[i]["name"]), HORIZONTAL_ALIGNMENT_LEFT, 104, 16, col)
		for i in range(rows.size()):
			var hp := float(rows[i]["hp"])
			draw_string(font, Vector2(229, _baseline(font, 14, i * 34 + 4, 21)),
				str(int(ceil(hp))) if rows[i]["alive"] else "\u2715",
				HORIZONTAL_ALIGNMENT_LEFT, 53, 14, Color.WHITE)

class ScoreStrip:
	extends _Cluster
	var score_a := 0
	var score_b := 0
	var target := 40
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
	func _chamfer(x: float, y: float, w: float, h: float, cut: float,
			flip: bool) -> PackedVector2Array:
		if flip:
			return PackedVector2Array([Vector2(x, y), Vector2(x + w, y),
				Vector2(x + w, y + h - cut), Vector2(x + w - cut, y + h),
				Vector2(x, y + h)])
		return PackedVector2Array([Vector2(x, y), Vector2(x + w, y),
			Vector2(x + w, y + h), Vector2(x + cut, y + h),
			Vector2(x, y + h - cut)])
	func _draw() -> void:
		# v4.1 counter (Omer): upar latest attractive, PUBG copy nahi —
		# chamfered team wings, beech diamond mein target, gold rule.
		var font := get_theme_default_font()
		var blue := Color(0.13, 0.32, 0.62, 0.88)
		var red := Color(0.62, 0.20, 0.16, 0.88)
		draw_colored_polygon(_chamfer(8, 2, 118, 38, 14, false), blue)
		draw_colored_polygon(_chamfer(214, 2, 118, 38, 14, true), red)
		draw_polyline(PackedVector2Array([Vector2(8, 40), Vector2(22, 40),
			Vector2(8, 26)]), Color(1, 1, 1, 0.55), 2.0, true)
		draw_polyline(PackedVector2Array([Vector2(332, 40), Vector2(318, 40),
			Vector2(332, 26)]), Color(1, 1, 1, 0.55), 2.0, true)
		# chevron ticks showing lead
		for i in range(3):
			var ca := Color(0.55, 0.80, 1.0, 0.95) if score_a > score_b \
				else Color(1, 1, 1, 0.28)
			var cb := Color(1.0, 0.62, 0.50, 0.95) if score_b > score_a \
				else Color(1, 1, 1, 0.28)
			draw_colored_polygon(PackedVector2Array([
				Vector2(96 + i * 9, 12), Vector2(103 + i * 9, 21),
				Vector2(96 + i * 9, 30), Vector2(100 + i * 9, 21)]), ca)
			draw_colored_polygon(PackedVector2Array([
				Vector2(244 - i * 9, 12), Vector2(237 - i * 9, 21),
				Vector2(244 - i * 9, 30), Vector2(240 - i * 9, 21)]), cb)
		var c := Vector2(170, 21)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -21),
			c + Vector2(34, 0), c + Vector2(0, 21), c + Vector2(-34, 0)]),
			Color(0.05, 0.07, 0.10, 0.92))
		draw_polyline(PackedVector2Array([c + Vector2(0, -21),
			c + Vector2(34, 0), c + Vector2(0, 21), c + Vector2(-34, 0),
			c + Vector2(0, -21)]), Color(0.95, 0.72, 0.25, 0.95), 2.0, true)
		draw_line(Vector2(8, 42), Vector2(332, 42),
			Color(0.95, 0.72, 0.25, 0.55), 2.0, true)
		var base := _baseline(font, 27, 0, 42)
		draw_string(font, Vector2(14, base), str(score_a),
			HORIZONTAL_ALIGNMENT_CENTER, 74, 27, Color.WHITE)
		draw_string(font, Vector2(252, base), str(score_b),
			HORIZONTAL_ALIGNMENT_CENTER, 74, 27, Color.WHITE)
		draw_string(font, Vector2(136, _baseline(font, 15, -4, 30)),
			str(target), HORIZONTAL_ALIGNMENT_CENTER, 68, 17,
			Color(0.98, 0.80, 0.35))
		draw_string(font, Vector2(136, _baseline(font, 10, 14, 24)),
			"TARGET", HORIZONTAL_ALIGNMENT_CENTER, 68, 10,
			Color(1, 1, 1, 0.65))

class HealthCluster:
	extends _Cluster
	var hp := 100.0
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
	func _process(_delta: float) -> void:
		if hp <= 35.0 and hp > 0.0:
			queue_redraw()  # low-HP pulse
	func _draw() -> void:
		# v4.1 health bar neeche: 10 segment, chamfered glass, HP number
		# + cross nishan; low par laal pulse. Traffic-signal rang nahi.
		var font := get_theme_default_font()
		var bg := PackedVector2Array([Vector2(14, 6), Vector2(386, 6),
			Vector2(398, 18), Vector2(386, 34), Vector2(14, 34),
			Vector2(2, 18)])
		draw_colored_polygon(bg, Color(0.03, 0.05, 0.08, 0.66))
		draw_polyline(PackedVector2Array([bg[0], bg[1], bg[2], bg[3],
			bg[4], bg[5], bg[0]]), Color(1, 1, 1, 0.38), 1.5, true)
		var frac := clampf(hp / 100.0, 0.0, 1.0)
		var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 160.0) \
			if hp <= 35.0 else 1.0
		var fill := Color(0.92, 0.94, 0.96) if hp > 35.0 \
			else Color(0.95, 0.30, 0.22, pulse)
		for i in range(10):
			var x := 58.0 + i * 32.5
			var seg_frac := clampf(frac * 10.0 - i, 0.0, 1.0)
			draw_rect(Rect2(x, 12, 28, 16), Color(1, 1, 1, 0.14))
			if seg_frac > 0.0:
				draw_rect(Rect2(x, 12, 28 * seg_frac, 16), fill)
		# cross nishan + number
		draw_rect(Rect2(24, 12, 6, 16), fill)
		draw_rect(Rect2(19, 17, 16, 6), fill)
		var txt := str(int(ceil(maxf(hp, 0.0))))
		draw_string(font, Vector2(150, _baseline(font, 21, 36, 24) + 1), txt,
			HORIZONTAL_ALIGNMENT_CENTER, 100, 21, Color(0, 0, 0, 0.85))
		draw_string(font, Vector2(149, _baseline(font, 21, 36, 24)), txt,
			HORIZONTAL_ALIGNMENT_CENTER, 100, 21,
			Color.WHITE if hp > 35.0 else Color(1, 0.55, 0.45))

class Crosshair:
	extends _Cluster
	var rects: Array = []
	var col := Color.GREEN
	# v2.3 dynamic gap: ticks ride the live spread cone (bloom /
	# movement / stance / ADS), PUBG-style. gap<0 = legacy static rects.
	var gap := -1.0
	var tick_len := 10.0
	var thick := 2.0
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		if gap < 0.0:
			for r in rects:
				draw_rect(r, col)
			return
		var ht := thick * 0.5
		var g := gap
		var l := tick_len
		# dark outline pass first so ticks read on bright ground
		# Child BK perf: _draw har frame chalta hai (dynamic gap);
		# do Rect2 arrays allocate honay ki bajaye seedha draw.
		var outline := Color(0, 0, 0, 0.55)
		draw_rect(Rect2(-g - l - 1, -ht - 1, l + 2, thick + 2), outline)
		draw_rect(Rect2(g - 1, -ht - 1, l + 2, thick + 2), outline)
		draw_rect(Rect2(-ht - 1, -g - l - 1, thick + 2, l + 2), outline)
		draw_rect(Rect2(-ht - 1, g - 1, thick + 2, l + 2), outline)
		draw_rect(Rect2(-g - l, -ht, l, thick), col)
		draw_rect(Rect2(g, -ht, l, thick), col)
		draw_rect(Rect2(-ht, -g - l, thick, l), col)
		draw_rect(Rect2(-ht, g, thick, l), col)

# v2.3 scope reticle: mil-dot cross inside the scope window + breath
# bar (shows while breath is spent / held). Window matches the black
# bars built in build(): x 0.30-0.70, y 0.18-0.82 of the screen.
class ScopeReticle:
	extends Control
	var breath_frac := 1.0
	var holding := false
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
	func _draw() -> void:
		var c := size * 0.5
		var ink := Color(0.05, 0.05, 0.05, 0.92)
		var x0 := size.x * 0.30
		var x1 := size.x * 0.70
		var y0 := size.y * 0.18
		var y1 := size.y * 0.82
		draw_line(Vector2(x0, c.y), Vector2(x1, c.y), ink, 2.0)
		draw_line(Vector2(c.x, y0), Vector2(c.x, y1), ink, 2.0)
		# heavier posts at the window edges (duplex reticle)
		draw_line(Vector2(x0, c.y), Vector2(c.x - size.x * 0.09, c.y), ink, 6.0)
		draw_line(Vector2(c.x + size.x * 0.09, c.y), Vector2(x1, c.y), ink, 6.0)
		draw_line(Vector2(c.x, y1), Vector2(c.x, c.y + size.y * 0.13), ink, 6.0)
		# mil dots
		for i in range(1, 5):
			var dx := size.x * 0.035 * float(i)
			var dy := size.y * 0.055 * float(i)
			draw_circle(Vector2(c.x - dx, c.y), 3.0, ink)
			draw_circle(Vector2(c.x + dx, c.y), 3.0, ink)
			draw_circle(Vector2(c.x, c.y + dy), 3.0, ink)
		# breath bar under centre
		if breath_frac < 0.999 or holding:
			var w := 120.0
			var top := c.y + size.y * 0.16
			draw_rect(Rect2(c.x - w * 0.5, top, w, 5.0),
				Color(0, 0, 0, 0.55))
			draw_rect(Rect2(c.x - w * 0.5, top, w * breath_frac, 5.0),
				Color(0.55, 0.85, 1.0, 0.95) if holding
				else Color(1, 1, 1, 0.8))

const MinimapScript := preload("res://scripts/minimap.gd")
const HudEditorScript := preload("res://scripts/hud_editor.gd")
const UiLayout := preload("res://scripts/ui_layout.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

# v1.8 touch audit: small round buttons (gear 56px, peek 62px at the
# 720p design size) are hard thumb targets. TouchButton expands the
# HIT rect beyond the drawn circle (pad set in _apply_layout, hit
# diameter >= ~92px) without changing the visual size/placement.
class TouchButton:
	extends Button
	var hit_pad := Vector2.ZERO
	var round_hit := false  # circular hit area matching the drawn disc
	var _touch_id := -1
	var _cancelled_id := -1  # finger that slid off; dead until release
	var _is_down := false
	var _mouse_down := false
	var _last_touch_msec := -10000
	var _base_modulate := Color.WHITE
	func _has_point(point: Vector2) -> bool:
		if round_hit:
			# v2.3: square hit rects overlapped neighbours at the
			# corners (fire/crouch) and fired from invisible corners
			# outside the drawn circle. Hit = the disc + pad only.
			var r := minf(size.x, size.y) * 0.5 + hit_pad.x
			return point.distance_to(size * 0.5) <= r
		return Rect2(-hit_pad, size + hit_pad * 2.0).has_point(point)
	func _local_point(global_pos: Vector2) -> Vector2:
		return get_global_transform_with_canvas().affine_inverse() * global_pos
	# v1.8 multi-touch: BaseButton only reacts to the emulated mouse
	# (emulate_mouse_from_touch), so while one finger holds the
	# joystick the fire/ADS buttons never press. Handle real screen
	# touches per-button (each tracks its own touch index) and
	# swallow the emulated mouse twin (negative device id).
	# v2.3 phone-test fix: press still comes through _gui_input (GUI
	# picking = topmost button only, panels block), but RELEASE and
	# slide-off are tracked in _input, which sees the finger wherever
	# it ends. Before, a release outside the rect never reached
	# _gui_input, _touch_id stuck forever, and the button (ADS!)
	# never responded again -- scope opened once, then would not
	# close. _is_down also makes a duplicate down (emulated twin
	# slipping through) a no-op instead of a second toggle.
	func _press_down() -> void:
		if _is_down or disabled:
			return
		_is_down = true
		_base_modulate = modulate
		modulate = Color(1.25, 1.15, 0.9, modulate.a)
		if toggle_mode:
			button_pressed = not button_pressed
		button_down.emit()
		pressed.emit()
	func _press_up() -> void:
		if not _is_down:
			return
		_is_down = false
		modulate = _base_modulate
		button_up.emit()
	func force_release() -> void:
		_touch_id = -1
		_cancelled_id = -1
		_mouse_down = false
		_press_up()
	func _notification(what: int) -> void:
		if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
			force_release()  # hidden mid-hold (left-fire in ADS) ends it
		elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
			force_release()
	func _input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			var t := event as InputEventScreenTouch
			if not t.pressed and t.index == _touch_id:
				_touch_id = -1
				_last_touch_msec = Time.get_ticks_msec()
				_press_up()
			elif not t.pressed and t.index == _cancelled_id:
				_cancelled_id = -1
		elif event is InputEventScreenDrag:
			var d := event as InputEventScreenDrag
			if d.index == _touch_id:
				# slide-off cancels, with 22px hysteresis so thumb
				# jitter on the rim does not drop fire/ADS-hold
				var lp := _local_point(d.position)
				var grown := Rect2(-hit_pad - Vector2(22, 22),
					size + (hit_pad + Vector2(22, 22)) * 2.0)
				if round_hit:
					var r := minf(size.x, size.y) * 0.5 + hit_pad.x + 22.0
					if lp.distance_to(size * 0.5) > r:
						_cancelled_id = d.index
						_touch_id = -1
						_press_up()
				elif not grown.has_point(lp):
					_cancelled_id = d.index
					_touch_id = -1
					_press_up()
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			var t := event as InputEventScreenTouch
			_last_touch_msec = Time.get_ticks_msec()
			if t.pressed and _touch_id == -1 and t.index != _cancelled_id:
				_touch_id = t.index
				_press_down()
			accept_event()
		elif event is InputEventScreenDrag:
			accept_event()  # button finger never becomes a look drag
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.device < 0 or _touch_id != -1 or _cancelled_id != -1 \
					or Time.get_ticks_msec() - _last_touch_msec < 200:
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
		elif event is InputEventMouseMotion and _mouse_down \
				and event.device >= 0:
			var mm := event as InputEventMouseMotion
			if not _has_point(mm.position):
				_mouse_down = false
				_press_up()

# v2.5.0 prone glyph (original drawing): body flat on the ground line,
# head raised at left, rifle pointing left along the floor, one leg
# bent. Reads "prone" at a glance like PUBG's, shape is our own.
class ProneIcon:
	extends Control
	var icon_id := "prone"  # _apply_baked hides vector icon under baked art
	func _draw() -> void:
		if size.x < 8.0:
			return
		var c := size * 0.5
		var u := minf(size.x, size.y) * 0.335
		var active := false
		var parent := get_parent()
		if parent is Button:
			var b := parent as Button
			active = b.is_pressed() or b.button_pressed or bool(b.get_meta("hud_active", false))
		var col := Color(1.0, 0.82, 0.45, 1.0) if active else Color(1, 1, 1, 0.95)
		var w := maxf(2.0, u * 0.14)
		var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * u
		draw_circle(P.call(-0.62, -0.30), 0.21 * u, col)              # head
		draw_line(P.call(-0.44, -0.16), P.call(0.30, 0.28), col, w, true)   # torso
		draw_line(P.call(0.30, 0.28), P.call(0.95, 0.34), col, w, true)     # straight leg
		draw_line(P.call(0.30, 0.28), P.call(0.62, 0.62), col, w, true)     # bent leg
		draw_line(P.call(0.62, 0.62), P.call(0.98, 0.60), col, w, true)
		draw_line(P.call(-0.30, -0.04), P.call(-0.52, 0.42), col, w, true)  # support arm
		draw_line(P.call(-1.02, 0.30), P.call(-0.10, 0.16), col, w * 1.15, true)  # rifle
		draw_line(P.call(-0.46, 0.24), P.call(-0.40, 0.50), col, w, true)   # magazine
		draw_line(P.call(-0.95, 0.88), P.call(0.98, 0.88), col, w * 0.8, true)  # ground

# Slide glyph (v3.1, original drawing): low body leaning back,
# legs forward, speed lines + ground streak.
class SlideIcon:
	extends Control
	var icon_id := "slide"
	func _draw() -> void:
		if size.x < 8.0:
			return
		var c := size * 0.5
		var u := minf(size.x, size.y) * 0.335
		var active := false
		var parent := get_parent()
		if parent is Button:
			var b := parent as Button
			active = b.is_pressed() or b.button_pressed or bool(b.get_meta("hud_active", false))
		var col := Color(1.0, 0.82, 0.45, 1.0) if active else Color(1, 1, 1, 0.95)
		var w := maxf(2.0, u * 0.14)
		var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * u
		draw_circle(P.call(-0.55, -0.42), 0.20 * u, col)              # head
		draw_line(P.call(-0.42, -0.24), P.call(0.05, 0.42), col, w, true)   # torso leaning back
		draw_line(P.call(0.05, 0.42), P.call(0.92, 0.52), col, w, true)     # legs forward
		draw_line(P.call(0.05, 0.42), P.call(0.78, 0.78), col, w, true)
		draw_line(P.call(-0.30, -0.02), P.call(-0.72, 0.38), col, w, true)  # trailing arm
		draw_line(P.call(-1.0, -0.55), P.call(-0.62, -0.55), col, w * 0.8, true)  # speed lines
		draw_line(P.call(-1.0, -0.18), P.call(-0.70, -0.18), col, w * 0.8, true)
		draw_line(P.call(-0.95, 0.92), P.call(0.98, 0.92), col, w * 0.8, true)  # ground

# Smiley glyph for the emote button (original code drawing).
class EmoteIcon:
	extends Control
	var icon_id := "emote"
	func _draw() -> void:
		if size.x < 8.0:
			return
		var c := size * 0.5
		var u := minf(size.x, size.y) * 0.335
		var col := Color(1, 1, 1, 0.95)
		var w := maxf(2.0, u * 0.13)
		draw_arc(c, 0.78 * u, 0, TAU, 48, col, w, true)
		draw_circle(c + Vector2(-0.30, -0.22) * u, 0.10 * u, col)
		draw_circle(c + Vector2(0.30, -0.22) * u, 0.10 * u, col)
		draw_arc(c + Vector2(0, 0.05) * u, 0.42 * u,
			deg_to_rad(25.0), deg_to_rad(155.0), 32, col, w, true)

# v4.1 advanced button art (Omer): chamfered octagon glass, double ring,
# corner ticks, per-button accent arc — traffic-signal gol rang NAHI.
class AdvancedBtnArt:
	extends Control
	var element_id := "fire"
	func _accent() -> Color:
		match element_id:
			"fire", "fire_left": return Color(0.98, 0.55, 0.15)
			"ads": return Color(0.25, 0.85, 0.90)
			"peek_l", "peek_r": return Color(0.55, 0.80, 1.0)
			"grenade": return Color(0.62, 0.78, 0.35)
			"jump", "slide": return Color(0.95, 0.80, 0.35)
			_: return Color(0.85, 0.88, 0.92)
	func _draw() -> void:
		if size.x < 20.0:
			return
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.48
		var cut := r * 0.42
		var pts := PackedVector2Array()
		for k in range(8):
			var a := TAU * float(k) / 8.0 + PI / 8.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, Color(0.03, 0.05, 0.08, 0.58))
		var rim := PackedVector2Array(pts)
		rim.append(pts[0])
		draw_polyline(rim, Color(1, 1, 1, 0.62), maxf(2.0, r * 0.045), true)
		draw_arc(c, r * 0.80, 0, TAU, 56, Color(1, 1, 1, 0.20),
			maxf(1.5, r * 0.03), true)
		# accent arc (top sweep) + corner ticks
		var acc := _accent()
		draw_arc(c, r * 0.90, -PI * 0.82, -PI * 0.18, 40, acc,
			maxf(2.5, r * 0.07), true)
		for k in range(4):
			var a2 := PI / 4.0 + k * PI / 2.0
			var dir := Vector2(cos(a2), sin(a2))
			draw_line(c + dir * r * 0.86, c + dir * r * 0.99,
				Color(1, 1, 1, 0.75), maxf(2.0, r * 0.05), true)
		draw_circle(c, r * 0.62, Color(1, 1, 1, 0.05))

# Child AG: same detach-now rule as lobby -- queue_free alone left
# stale scope/loadout buttons in the row for a frame on every refresh.
func _clear_children(parent: Node) -> void:
	if parent == null:
		return
	for c in parent.get_children():
		parent.remove_child(c)
		c.queue_free()

func _make_btn_icon(id: String) -> Control:
	if id == "emote":
		var ei := EmoteIcon.new()
		ei.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return ei
	if id == "slide":
		var si := SlideIcon.new()
		si.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return si
	if id == "prone":
		var ic := ProneIcon.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return ic
	return UiKit.make_icon(String(UiKit.ICON_FOR_ELEMENT.get(id, "fire")))

func _btn(id: String, _text: String, _font := 20) -> Button:
	# PUBG-style: circular, semi-transparent dark fill, thin light rim,
	# white code-drawn icon (ui_kit HudIcon). No text glyphs.
	var b := TouchButton.new()
	b.round_hit = true
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = false
	UiKit.style_hud_button(b, 80.0)
	var ic := _make_btn_icon(id)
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
		# v4.1 compass (Omer): chamfered glass band, PUBG band copy nahi
		var band := PackedVector2Array([Vector2(26, 0), Vector2(size.x - 26, 0),
			Vector2(size.x, size.y), Vector2(0, size.y)])
		draw_colored_polygon(band, Color(0.04, 0.07, 0.11, 0.52))
		draw_polyline(PackedVector2Array([band[3], band[2]]),
			Color(0.95, 0.72, 0.25, 0.65), 2.0, true)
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
		# diamond centre marker + heading degree pill
		draw_colored_polygon(PackedVector2Array([Vector2(cx, 1),
			Vector2(cx + 8, 10), Vector2(cx, 19), Vector2(cx - 8, 10)]),
			Color(0.98, 0.72, 0.25, 0.97))
		draw_line(Vector2(cx, 19), Vector2(cx, size.y - 14),
			Color(0.98, 0.72, 0.25, 0.55), 1.5, true)
		var font := get_theme_default_font()
		var htxt := str(int(round(heading)) % 360) + "°"
		draw_rect(Rect2(cx - 24, size.y - 15, 48, 15),
			Color(0.04, 0.07, 0.11, 0.78))
		draw_string(font, Vector2(cx - 24, size.y - 3), htxt,
			HORIZONTAL_ALIGNMENT_CENTER, 48, 12, Color(0.98, 0.85, 0.45))

# v2.1 HUD draw-call cut (was v0.9 icon rasterize): every round button
# cost stylebox + icon texture (2 draws) and every weapon slot cost
# stylebox + icon + text (3). Now the whole static art (circle/panel +
# icon + slot name) is baked once into atlas textures; each button is
# a single TextureRect over an empty stylebox (1 draw). Pressed/active
# feedback = warm tint + TouchButton's own modulate brighten. Baked
# textures are cached statically, so HUD rebuilds (reconnect/rematch)
# reuse them. If baking is interrupted the vector icons stay visible
# as fallback (nothing is hidden until its texture exists).
static var _baked_cache := {}

func _rasterize_icons() -> void:
	# tile specs: {key, w, h, make: Callable -> Control replica}
	var tiles: Array = []
	tiles.append({"key": "icon:gun", "w": 192, "h": 192,
		"make": func() -> Control:
			var ic := UiKit.make_icon("gun")
			ic.size = Vector2(192, 192)
			return ic})
	var round_btns := {}  # element id -> Button
	for id in _elements:
		if _elements[id] is Button:
			round_btns[id] = _elements[id]
			var d: float = maxf(40.0, (_elements[id] as Control).size.x)
			var tile := int(clampf(d * 2.0, 96.0, 320.0))
			var eid: String = id  # captured by the bake lambda below
			tiles.append({"key": "btn:" + id + ":" + str(tile),
				"w": tile, "h": tile,
				"make": func() -> Control:
					var root := Control.new()
					var art := AdvancedBtnArt.new()
					art.element_id = eid
					art.size = Vector2(tile, tile)
					root.add_child(art)
					var ic := _make_btn_icon(eid)
					ic.size = Vector2(tile, tile)
					root.add_child(ic)
					return root})
	var missing: Array = tiles.filter(
		func(t): return not _baked_cache.has(t["key"]))
	if not missing.is_empty():
		# shelf-pack missing tiles into one atlas render
		var max_w := 1024
		var x := 0
		var y := 0
		var row_h := 0
		for t in missing:
			if x + int(t["w"]) > max_w and x > 0:
				x = 0
				y += row_h
				row_h = 0
			t["x"] = x
			t["y"] = y
			x += int(t["w"])
			row_h = maxi(row_h, int(t["h"]))
		var vp := SubViewport.new()
		vp.size = Vector2i(max_w, y + row_h)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)  # root is busy during match setup; hud works
		for t in missing:
			var replica: Control = t["make"].call()
			replica.position = Vector2(t["x"], t["y"])
			replica.size = Vector2(t["w"], t["h"])
			vp.add_child(replica)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		if not is_instance_valid(vp):
			return
		var atlas := ImageTexture.create_from_image(vp.get_texture().get_image())
		for t in missing:
			var at := AtlasTexture.new()
			at.atlas = atlas
			at.region = Rect2(t["x"], t["y"], t["w"], t["h"])
			_baked_cache[t["key"]] = at
		vp.queue_free()
		if not is_inside_tree():
			return
	var empty := StyleBoxEmpty.new()
	for id in round_btns:
		var b: Button = round_btns[id]
		if not is_instance_valid(b):
			continue
		var d2: float = maxf(40.0, b.size.x)
		var key: String = "btn:" + id + ":" + str(int(clampf(d2 * 2.0, 96.0, 320.0)))
		if not _baked_cache.has(key):
			continue
		_apply_baked(b, _baked_cache[key], empty)
		b.button_down.connect(func(): _refresh_baked_tint(b))
		b.button_up.connect(func(): _refresh_baked_tint(b))
		b.toggled.connect(func(_on): _refresh_baked_tint(b))
	if _built:
		set_weapon()

func _apply_baked(b: Button, tex: Texture2D, empty: StyleBoxEmpty) -> void:
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, empty)
	for c in b.get_children():
		if c is Control and c.get("icon_id") != null:
			(c as Control).visible = false
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(tr)
	b.set_meta("baked_art", true)
	_baked_tex[b] = tr
	_refresh_baked_tint(b)

func _refresh_baked_tint(b: Button) -> void:
	if not _baked_tex.has(b) or not is_instance_valid(_baked_tex[b]):
		return
	var active := b.is_pressed() or b.button_pressed \
		or bool(b.get_meta("hud_active", false))
	(_baked_tex[b] as TextureRect).modulate = \
		Color(1.0, 0.82, 0.45) if active else Color.WHITE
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
			if not c.has_meta("baked_art"):
				UiKit.style_hud_button(c as Button, d)
			if c is TouchButton:
				var pad := clampf((92.0 - d) / 2.0, 0.0, 16.0)
				(c as TouchButton).hit_pad = Vector2(pad, pad)
		if id == "health" or id == "weapons" or id == "killfeed":
			# groups keep base size and scale as a whole around their centre
			# (killfeed AY: editor size = entry scale, drag = position)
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
		_ch_dot = dot
	var ht := ch_thick  # half-thickness in px at size 1
	var ch_rects := [[-14, -ht, 10, 2 * ht], [4, -ht, 10, 2 * ht],
		[-ht, -14, 2 * ht, 10], [-ht, 4, 2 * ht, 10]] \
		if ch_style == "cross" or ch_style == "cross_dot" else []
	if not ch_rects.is_empty():
		var ch := Crosshair.new()
		ch.col = ch_col
		for rect in ch_rects:
			ch.rects.append(Rect2(rect[0] * ch_size, rect[1] * ch_size,
				rect[2] * ch_size, rect[3] * ch_size))
		ch.anchor_left = 0.5
		ch.anchor_top = 0.5
		ch.anchor_right = 0.5
		ch.anchor_bottom = 0.5
		ch.tick_len = 10.0 * ch_size
		ch.thick = 2.0 * ht * ch_size
		ch.gap = 4.0 * ch_size
		add_child(ch)
		_crosshair = ch
	_hitmarker = _label("\u2715", 0.5, 0.5, 30, Color(1, 0.3, 0.2))
	_hitmarker.modulate.a = 0.0
	_hitmarker.visible = false  # alpha-0 labels still cost a draw
	_look_circles = LookCircles.new()
	add_child(_look_circles)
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
	_scope_reticle = ScopeReticle.new()
	_scope.add_child(_scope_reticle)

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

	# top-left team list (single-draw cluster, v2.1) + kill feed
	_team_list_ctrl = TeamList.new()
	_team_list_ctrl.offset_left = 10
	_team_list_ctrl.offset_top = 10
	_team_list_ctrl.offset_right = 300
	_team_list_ctrl.offset_bottom = 142
	add_child(_team_list_ctrl)
	_killfeed = VBoxContainer.new()
	# AY point 11: kill message ki jagah HUD editor se drag-drop set
	# hoti hai (ui_layout "killfeed" element, position save hoti hai).
	# Default wahi purani jagah: top-centre under the score.
	_killfeed.anchor_left = 0.5
	_killfeed.anchor_right = 0.5
	_killfeed.anchor_top = 0.132
	_killfeed.offset_left = -235
	_killfeed.offset_right = 235
	_killfeed.add_theme_constant_override("separation", 3)
	_killfeed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_killfeed)
	_elements["killfeed"] = _killfeed

	# minimap (layout element)
	var mm := Control.new()
	mm.set_script(MinimapScript)
	add_child(mm)
	mm.match_ref = match_ref
	_elements["minimap"] = mm
	_minimap_ctrl = mm
	set_meta("minimap", mm)
	_fps_label = _label("", 0.880, 0.170, 14, Color(1, 1, 1, 0.75))  # v4.6: gear button se takrata tha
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
	lf.button_down.connect(func(): _fire_left_held = true; _update_fire(p))
	lf.button_up.connect(func(): _fire_left_held = false; _update_fire(p))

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
	# v3.1: crouch is press-and-hold aware -- running + crouch hold
	# slides (PUBG TDM), tap toggles crouch; dedicated slide button
	# above jump does the same on press, hold extends the slide.
	var crouch_b := _btn("crouch", "CROUCH", 14)
	crouch_b.button_down.connect(func(): p.press_crouch())
	crouch_b.button_up.connect(func(): p.release_crouch())
	var slide_b := _btn("slide", "SLIDE", 14)
	slide_b.button_down.connect(func(): p.press_slide())
	slide_b.button_up.connect(func(): p.release_slide())
	_btn("prone", "PRONE", 14).pressed.connect(func(): p.press_prone())
	# AY point 10: reload button wazeh -- 88px round (pehle w92xh62
	# ka diameter sirf 62px banta tha) + RELOAD caption neeche.
	# Dabane se reload (press_reload -> start_reload: ammo full ho
	# to trigger nahi hota, har gun ki apni reload sound wahi se,
	# empty par auto-reload try_shoot mein pehle se hai).
	_reload_btn = _btn("reload", "RELOAD", 15)
	_reload_btn.button_down.connect(func(): p.press_reload())
	_reload_cap = Label.new()
	_reload_cap.text = "RELOAD"
	_reload_cap.add_theme_font_size_override("font_size", 14)
	_reload_cap.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	_reload_cap.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_reload_cap.add_theme_constant_override("shadow_offset_x", 1)
	_reload_cap.add_theme_constant_override("shadow_offset_y", 1)
	_reload_cap.anchor_left = 0.0
	_reload_cap.anchor_right = 1.0
	_reload_cap.anchor_top = 1.0
	_reload_cap.anchor_bottom = 1.0
	_reload_cap.offset_left = -14
	_reload_cap.offset_right = 14
	_reload_cap.offset_top = -20
	_reload_cap.offset_bottom = 0
	_reload_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reload_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reload_btn.add_child(_reload_cap)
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
	_health_cluster = HealthCluster.new()
	_health_cluster.offset_right = 400
	_health_cluster.offset_bottom = 58
	health_group.add_child(_health_cluster)
	# weapon name/ammo (fixed) + slot row group (layout element)
	_weapon_label = _label("", 0.47, 0.918, 19, Color(1, 0.9, 0.5))  # v4.6: HP number se overlap tha
	_ammo_label = _label("", 0.615, 0.916, 26, Color.WHITE)
	for kl in [_weapon_label, _ammo_label]:
		kl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		kl.add_theme_constant_override("shadow_offset_x", 1)
		kl.add_theme_constant_override("shadow_offset_y", 1)
	var weapons_group := Control.new()
	add_child(weapons_group)
	_elements["weapons"] = weapons_group
	# v4.1 (Omer): neeche 1-7 weapon change KHATAM. Sirf carry-2 chips
	# (selected + pistol/enemy) + melee chip. Loadout badalna sirf
	# respawn no-damage window picker se (neeche _loadout_panel).
	for slot_i in range(3):
		var b := TouchButton.new()
		b.hit_pad = Vector2(2, 10)
		b.offset_left = 70 + slot_i * 142
		b.offset_right = 70 + slot_i * 142 + 136
		b.offset_top = 2
		b.offset_bottom = 46
		b.add_theme_font_size_override("font_size", 16)
		b.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.03, 0.05, 0.08, 0.62)
		sb.border_color = Color(1, 1, 1, 0.40)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(4)
		sb.corner_detail = 1
		sb.set_content_margin_all(0)
		b.add_theme_stylebox_override("normal", sb)
		var sb2 := sb.duplicate() as StyleBoxFlat
		sb2.bg_color = Color(1, 1, 1, 0.30)
		b.add_theme_stylebox_override("pressed", sb2)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.focus_mode = Control.FOCUS_NONE
		weapons_group.add_child(b)
		var si: int = slot_i
		b.pressed.connect(func():
			if si == 2:
				p.switch_weapon(p.melee_id)
			else:
				p.switch_weapon(String(p.carried[si])))
		_weapon_buttons[si] = b
	# respawn loadout picker (sirf no-damage window mein dikhta hai)
	_loadout_panel = PanelContainer.new()
	_loadout_panel.anchor_left = 0.5
	_loadout_panel.anchor_right = 0.5
	_loadout_panel.anchor_top = 0.755
	_loadout_panel.anchor_bottom = 0.755
	_loadout_panel.offset_left = -430
	_loadout_panel.offset_right = 430
	_loadout_panel.offset_top = -34
	_loadout_panel.offset_bottom = 34
	var lpsb := StyleBoxFlat.new()
	lpsb.bg_color = Color(0.03, 0.05, 0.08, 0.82)
	lpsb.border_color = Color(0.95, 0.72, 0.25, 0.95)
	lpsb.set_border_width_all(2)
	lpsb.set_corner_radius_all(6)
	lpsb.set_content_margin_all(8)
	_loadout_panel.add_theme_stylebox_override("panel", lpsb)
	_loadout_panel.visible = false
	_loadout_panel.z_index = 57
	add_child(_loadout_panel)
	var lp_vb := VBoxContainer.new()
	lp_vb.add_theme_constant_override("separation", 4)
	_loadout_panel.add_child(lp_vb)
	var lp_title := Label.new()
	lp_title.text = "LOADOUT — respawn window mein weapon badlo (max 4 + pistol/melee)"
	lp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lp_title.add_theme_font_size_override("font_size", 15)
	lp_title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	lp_vb.add_child(lp_title)
	_loadout_row = HBoxContainer.new()
	_loadout_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_loadout_row.add_theme_constant_override("separation", 8)
	lp_vb.add_child(_loadout_row)

	# gear (pause) + backpack buttons
	_btn("gear", "⚙", 24).pressed.connect(func(): _toggle_pause(true))
	_btn("backpack", "BAG", 16).pressed.connect(func(): _toggle_bag(true))
	_build_emote(p)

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

	# match-start countdown (3-2-1-GO): title, draining ring + big
	# number, objective line — PUBG presentation over the spawn sweep
	_countdown_title = _label("DEPOT YARD  ·  TDM 4v4", 0.5, 0.315, 26,
		Color(1, 1, 1, 0.92))
	_countdown_title.z_index = 65
	_countdown_title.offset_top = -131
	_countdown_title.offset_bottom = -105
	_countdown_title.add_theme_color_override("font_shadow_color",
		Color(0, 0, 0, 0.85))
	_countdown_title.add_theme_constant_override("shadow_offset_x", 2)
	_countdown_title.add_theme_constant_override("shadow_offset_y", 2)
	_countdown_title.visible = false
	_countdown_ring = CountdownRing.new()
	_countdown_ring.anchor_left = 0.5
	_countdown_ring.anchor_top = 0.315
	_countdown_ring.anchor_right = 0.5
	_countdown_ring.anchor_bottom = 0.315
	_countdown_ring.offset_left = -95
	_countdown_ring.offset_right = 95
	_countdown_ring.offset_top = -95
	_countdown_ring.offset_bottom = 95
	_countdown_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_ring.z_index = 64
	_countdown_ring.visible = false
	add_child(_countdown_ring)
	_countdown_label = _label("", 0.5, 0.315, 118, Color(1.0, 0.85, 0.30))
	_countdown_label.z_index = 65
	_countdown_label.offset_top = -90
	_countdown_label.offset_bottom = 90
	_countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_countdown_label.add_theme_color_override("font_shadow_color",
		Color(0, 0, 0, 0.85))
	_countdown_label.add_theme_constant_override("shadow_offset_x", 3)
	_countdown_label.add_theme_constant_override("shadow_offset_y", 3)
	_countdown_label.visible = false
	_countdown_sub = _label("", 0.5, 0.315, 24, Color(1, 1, 1, 0.95))
	_countdown_sub.z_index = 65
	_countdown_sub.offset_top = 103
	_countdown_sub.offset_bottom = 131
	_countdown_sub.add_theme_color_override("font_shadow_color",
		Color(0, 0, 0, 0.85))
	_countdown_sub.add_theme_constant_override("shadow_offset_x", 2)
	_countdown_sub.add_theme_constant_override("shadow_offset_y", 2)
	_countdown_sub.visible = false
	_build_streak_banner()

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

	# match end: dim backdrop (blocks HUD buttons behind) + results
	# panel with REMATCH (bots) / BACK TO LOBBY, PUBG results style
	_end_dim = ColorRect.new()
	_end_dim.color = Color(0.02, 0.03, 0.05, 0.58)
	_end_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_end_dim.z_index = 63
	_end_dim.visible = false
	add_child(_end_dim)
	_end_panel = PanelContainer.new()
	_end_panel.anchor_left = 0.5
	_end_panel.anchor_top = 0.5
	_end_panel.anchor_right = 0.5
	_end_panel.anchor_bottom = 0.5
	_end_panel.offset_left = -450
	_end_panel.offset_right = 450
	_end_panel.offset_top = -334
	_end_panel.offset_bottom = 334
	_end_sb = UiKit.style(Color(0.07, 0.09, 0.13, 0.96), 14, UiKit.ACCENT, 2)
	_end_panel.add_theme_stylebox_override("panel", _end_sb)
	_end_panel.visible = false
	_end_panel.z_index = 65
	add_child(_end_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_end_panel.add_child(vb)
	_results_box = VBoxContainer.new()
	_results_box.add_theme_constant_override("separation", 3)
	_results_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_results_box)
	_end_label = Label.new()
	_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_label.add_theme_font_size_override("font_size", 24)
	_results_box.add_child(_end_label)
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)
	_rematch_btn = UiKit.button(btn_row, "REMATCH", 25, UiKit.ACCENT)
	_rematch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rematch_btn.custom_minimum_size.y = 52
	# v2.1: LAN host can rematch too (in-place reset + roster re-sync)
	_rematch_btn.visible = match_ref.has_method("can_rematch") and match_ref.can_rematch()
	_rematch_btn.pressed.connect(func():
		if match_ref.has_method("rematch"):
			match_ref.rematch())
	var lobby_btn := UiKit.button(btn_row, "BACK TO LOBBY", 25,
		Color(0.14, 0.19, 0.26, 0.95))
	lobby_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_btn.custom_minimum_size.y = 52
	lobby_btn.pressed.connect(func(): match_ref.exit_to_lobby())

	_apply_layout()
	_rasterize_icons()
	_built = true
	set_health(100)
	set_weapon()
	set_score(0, 0)

func _build_score() -> void:
	# PUBG TDM style: blue score | FIRST TO n | red score under the
	# compass — one single-draw cluster (v2.1, was 3 panels + 3 labels)
	_score_strip = ScoreStrip.new()
	_score_strip.anchor_left = 0.5
	_score_strip.anchor_right = 0.5
	_score_strip.offset_left = -170
	_score_strip.offset_right = 170
	_score_strip.offset_top = 46
	_score_strip.offset_bottom = 88
	_score_strip.target = int(match_ref.target_score)
	add_child(_score_strip)
# Team list rows built from live player state (name + health bar + HP).
# set_team_list() text from match.gd is kept as a fallback trigger only.
func _refresh_team_list() -> void:
	if match_ref == null or _team_list_ctrl == null:
		return
	# Child AS: har 0.25 s 4 naye dict + lightened colour bante thay
	# aur deep-compare hota tha. Rows mutate karo, dirty field se.
	var rows: Array = _team_list_ctrl.rows
	var dirty := false
	var ri := 0
	for pl in match_ref.players:
		if pl.team != match_ref.local_team:
			continue
		var hp := ceilf(maxf(0.0, pl.health))  # Child AO quantize
		if ri >= rows.size():
			rows.append({"chip_col": Player.TEAM_COLORS[pl.team].lightened(0.25),
				"name": pl.pname, "alive": pl.alive, "hp": hp})
			dirty = true
		else:
			var row: Dictionary = rows[ri]
			if row["name"] != pl.pname or row["alive"] != pl.alive \
					or row["hp"] != hp:
				row["name"] = pl.pname
				row["alive"] = pl.alive
				row["hp"] = hp
				row["chip_col"] = Player.TEAM_COLORS[pl.team].lightened(0.25)
				dirty = true
		ri += 1
	if rows.size() != ri:
		rows.resize(ri)
		dirty = true
	if dirty:
		_team_list_ctrl.rows = rows
		_team_list_ctrl.queue_redraw()
func _update_fire(p: Player) -> void:
	p.touch_fire = _fire_held or _fire_left_held or _peek_fire_held

# ------------------------------------------------------------- emotes ----
# PUBG-style: smiley button (left of gear, under minimap) opens a
# radial wheel WAVE/DANCE/SPIN/BOW + equipped emote. Tap outside or
# centre X closes. v2.7.0: button is a ui_layout element ("emote"),
# so the drag editor moves/resizes/fades it like every other button;
# LAN start/cancel relay lives in match.gd (net_emote*).
func _build_emote(p: Player) -> void:
	# emote bone offsets must land after AnimationPlayer (0),
	# UpperBodyLayer (95) and LifeRig (100) pose the frame;
	# frame_pre_draw alone was too late for the drawn skeleton pose
	process_priority = 120
	_emote_btn = TouchButton.new()
	_emote_btn.round_hit = true
	_emote_btn.focus_mode = Control.FOCUS_NONE
	_emote_btn.clip_contents = false
	UiKit.style_hud_button(_emote_btn, 56.0)
	var ic := EmoteIcon.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	_emote_btn.add_child(ic)
	add_child(_emote_btn)
	_elements["emote"] = _emote_btn  # placement/size/opacity: _apply_layout
	set_meta("emote_btn", _emote_btn)
	_emote_btn.pressed.connect(func():
		toggle_emote_wheel(not _emote_wheel.visible))
	# wheel overlay: dim tap-outside + 5 radial choices + centre close
	_emote_wheel = Control.new()
	_emote_wheel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_emote_wheel.z_index = 62
	_emote_wheel.visible = false
	add_child(_emote_wheel)
	set_meta("emote_wheel", _emote_wheel)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.38)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_emote_wheel.add_child(dim)
	dim.gui_input.connect(func(event):
		if (event is InputEventScreenTouch and event.pressed) \
				or (event is InputEventMouseButton and event.pressed \
				and event.device >= 0):
			toggle_emote_wheel(false)
			dim.accept_event())
	var equipped := InventoryData.get_item(GS.inventory_equipped("emote"))
	var eq_style := String(equipped.get("style", "wave"))
	var entries := [["wave", "WAVE"], ["dance", "DANCE"],
		["spin", "SPIN"], ["bow", "BOW"],
		[eq_style, "★ " + eq_style.to_upper()]]
	var centre := Vector2(0.70, 0.44)
	for i in range(entries.size()):
		var ang := -PI / 2.0 + TAU * float(i) / float(entries.size())
		var b := TouchButton.new()
		b.round_hit = true
		b.hit_pad = Vector2(8, 8)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_contents = false
		UiKit.style_hud_button(b, 96.0, i == entries.size() - 1)
		b.text = String(entries[i][1])
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_color_override("font_color", Color.WHITE)
		b.anchor_left = centre.x
		b.anchor_top = centre.y
		b.anchor_right = centre.x
		b.anchor_bottom = centre.y
		var off := Vector2(cos(ang), sin(ang)) * 128.0
		b.offset_left = off.x - 48
		b.offset_top = off.y - 48
		b.offset_right = off.x + 48
		b.offset_bottom = off.y + 48
		_emote_wheel.add_child(b)
		var style: String = entries[i][0]
		b.pressed.connect(func():
			toggle_emote_wheel(false)
			play_local_emote(style))
	var close_b := TouchButton.new()
	close_b.round_hit = true
	close_b.focus_mode = Control.FOCUS_NONE
	UiKit.style_hud_button(close_b, 60.0)
	close_b.text = "✕"
	close_b.add_theme_font_size_override("font_size", 22)
	close_b.add_theme_color_override("font_color", Color.WHITE)
	close_b.anchor_left = centre.x
	close_b.anchor_top = centre.y
	close_b.anchor_right = centre.x
	close_b.anchor_bottom = centre.y
	close_b.offset_left = -30
	close_b.offset_top = -30
	close_b.offset_right = 30
	close_b.offset_bottom = 30
	_emote_wheel.add_child(close_b)
	close_b.pressed.connect(func(): toggle_emote_wheel(false))
	var cap := _label("EMOTE", centre.x, centre.y, 17,
		Color(1, 1, 1, 0.75))
	cap.offset_top = 38
	cap.offset_bottom = 62
	remove_child(cap)
	_emote_wheel.add_child(cap)
	for pl in match_ref.players:
		_emote_kill_seen[pl.get_instance_id()] = pl.kills
	if not RenderingServer.frame_pre_draw.is_connected(_apply_emotes):
		RenderingServer.frame_pre_draw.connect(_apply_emotes)

func toggle_emote_wheel(on: bool) -> void:
	if _emote_wheel:
		_emote_wheel.visible = on

func _input(event: InputEvent) -> void:
	# desktop: T toggles the emote wheel (touch uses the smiley button)
	if event is InputEventKey and event.pressed and not event.echo \
			and event.keycode == KEY_T and _built:
		toggle_emote_wheel(not _emote_wheel.visible)

func play_local_emote(style: String) -> bool:
	if match_ref == null or match_ref.local_player == null:
		return false
	return _start_emote(match_ref.local_player, style, false)

func _start_emote(p: Player, style: String, is_bot: bool,
		remote := false) -> bool:
	if p == null or not p.alive or p.stance != "stand" or p.ads:
		return false
	if match_ref and match_ref.countdown_active:
		return false
	var now := Time.get_ticks_msec() / 1000.0
	if float(p.get("_reload_until")) > now or p.is_cooking():
		return false
	_stop_emote(p.get_instance_id(), false)
	var model: Node3D = p.get("_model")
	_emotes[p.get_instance_id()] = {
		"player": p, "style": style if EMOTE_DUR.has(style) else "wave",
		"t": 0.0, "dur": float(EMOTE_DUR.get(style, 2.2)),
		"applied": {}, "bones": {}, "bot": is_bot, "remote": remote,
		"health0": p.health, "dmg0": p.last_damage_time,
		"model_rot": model.rotation if model else Vector3.ZERO,
		"model_pos": model.position if model else Vector3.ZERO,
	}
	if is_bot:
		p.frozen = true  # stand and gesture; damage cancels (below)
	if not remote and match_ref and match_ref.has_method("net_emote_notify"):
		# LAN: local human (guest->host request / host broadcast) and
		# host bots relay to peers; remote-applied emotes never echo back
		match_ref.net_emote_notify(p, String(_emotes[p.get_instance_id()]["style"]), true)
	return true

# v2.7.0 LAN: host-relayed emote for a remote player (match.gd
# net_emote). Not frozen -- the owning peer controls movement and
# sends the cancel; damage/death/stance/ADS/duration cancel locally.
func apply_remote_emote(p: Player, style: String, on: bool) -> void:
	if p == null:
		return
	if on:
		if _start_emote(p, style, false, true):
			print("[NETTEST] EMOTE_REMOTE_START ", p.name, " ", style)
	else:
		var was := emote_active(p)
		_stop_emote(p.get_instance_id())
		if was:
			print("[NETTEST] EMOTE_REMOTE_CANCEL ", p.name)

func _stop_emote(id: int, restore := true) -> void:
	if not _emotes.has(id):
		return
	var st: Dictionary = _emotes[id]
	_emotes.erase(id)
	if not bool(st.get("remote", false)) and match_ref \
			and is_instance_valid(st["player"]) \
			and match_ref.has_method("net_emote_notify"):
		# LAN cancel relay (fire/move/damage/death/end all land here)
		match_ref.net_emote_notify(st["player"], String(st["style"]), false)
	var p = st["player"]  # BO: untyped, freed-safe (typed assign pehle error deta tha)
	if not is_instance_valid(p):
		return
	if bool(st["bot"]) and not (match_ref and match_ref.countdown_active):
		p.frozen = false
	if restore:
		var model: Node3D = p.get("_model")
		if model:
			model.rotation = st["model_rot"]
			model.position = st["model_pos"]
		var gun: Node3D = p.get("_gun_mount")
		if gun:
			gun.visible = true

func emote_active(p: Player) -> bool:
	return p != null and _emotes.has(p.get_instance_id())

func _update_emotes(delta: float, local: Player) -> void:
	if match_ref == null or _emotes.is_empty():
		return  # BO perf: keys() copy har frame, emote ho ya na ho
	# advance + cancel checks (fire/move/damage/death/ADS/stance/jump)
	for id in _emotes.keys():
		var st: Dictionary = _emotes[id]
		var p = st["player"]  # BO: untyped, freed-safe
		if not is_instance_valid(p) or not p.alive:
			_stop_emote(id)
			continue
		st["t"] = float(st["t"]) + delta
		var gun: Node3D = p.get("_gun_mount")
		if gun:
			gun.visible = false  # also pre_draw; physics re-shows it
		var cancel: bool = float(st["t"]) >= float(st["dur"]) \
			or p.health < float(st["health0"]) - 0.5 \
			or p.last_damage_time > float(st["dmg0"]) + 0.01 \
			or p.stance != "stand" or p.ads
		if not bool(st["bot"]) and not bool(st.get("remote", false)):
			cancel = cancel or p.touch_fire or p.mouse_fire_held() \
				or p.touch_move.length() > 0.30 \
				or Vector2(p.velocity.x, p.velocity.z).length() > 1.2 \
				or not p.is_on_floor() or p.is_cooking()
		if cancel:
			_stop_emote(id)
	# bots occasionally emote after a kill: rare, only when safe
	# Child AS: kill poll har frame 8 player + dict write tha; 5 Hz
	# par bhi chance per-kill aik hi dafa evaluate hota hai (seen
	# update ho jata hai), emote zyada se zyada 0.2 s late.
	_emote_poll_t -= delta
	if _emote_poll_t > 0.0:
		_apply_emotes()
		return
	_emote_poll_t = 0.2
	var now := Time.get_ticks_msec() / 1000.0
	for pl in match_ref.players:
		var id: int = pl.get_instance_id()
		var seen := int(_emote_kill_seen.get(id, pl.kills))
		if pl.kills > seen and pl.mode == "bot" and pl.alive \
				and now >= _bot_emote_next_at and randf() < 0.15 \
				and pl.health > 55.0 and not match_ref.countdown_active:
			var nearest := 999.0
			for other in match_ref.players:
				if other.team != pl.team and other.alive:
					nearest = minf(nearest,
						pl.global_position.distance_to(other.global_position))
			if nearest > 11.0:
				_bot_emote_next_at = now + 25.0
				_start_emote(pl,
					["wave", "dance", "spin", "bow"][randi() % 4], true)
		_emote_kill_seen[id] = pl.kills
	_apply_emotes()

func _emote_bone(st: Dictionary, skel: Skeleton3D, bone_name: String,
		offset: Quaternion) -> void:
	var bones: Dictionary = st["bones"]
	if not bones.has(bone_name):
		bones[bone_name] = skel.find_bone(bone_name)
	var bone := int(bones[bone_name])
	if bone < 0:
		return
	var applied: Dictionary = st["applied"]
	var cur := skel.get_bone_pose_rotation(bone)
	var base := cur
	if applied.has(bone):
		var rec: Array = applied[bone]
		if absf(cur.dot(rec[1])) > 0.99999:
			base = rec[0]
	var pose := base * offset
	skel.set_bone_pose_rotation(bone, pose)
	applied[bone] = [base, pose]

# Runs after clip + LifeRig + hand IK (connected after players spawn):
# gun hidden, bone offsets + model turn/bounce/bow over the idle pose.
func _apply_emotes() -> void:
	for id in _emotes:
		var st: Dictionary = _emotes[id]
		var p = st["player"]  # BO: untyped, freed-safe
		if not is_instance_valid(p) or not p.alive:
			continue
		var gun: Node3D = p.get("_gun_mount")
		if gun:
			gun.visible = false
		var t := float(st["t"])
		var dur := float(st["dur"])
		var env := clampf(minf(t / 0.28, (dur - t) / 0.35), 0.0, 1.0)
		env = env * env * (3.0 - 2.0 * env)
		var model: Node3D = p.get("_model")
		if model:
			var base_rot: Vector3 = st["model_rot"]
			var base_pos: Vector3 = st["model_pos"]
			model.rotation = base_rot
			model.position = base_pos
			match String(st["style"]):
				"spin":
					var k := clampf(t / 1.1, 0.0, 1.0)
					model.rotation.y = base_rot.y + TAU * k * k * (3.0 - 2.0 * k)
				"dance":
					model.position.y = base_pos.y + absf(sin(t * 7.0)) * 0.07 * env
					model.rotation.y = base_rot.y + TAU * clampf(t / 2.6, 0.0, 1.0)
				"jump":
					model.position.y = base_pos.y \
						+ absf(sin(clampf(t / 1.2, 0.0, 1.0) * PI * 2.0)) * 0.30
				"bow":
					var k := clampf(minf(t / 0.5, (dur - t) / 0.5), 0.0, 1.0)
					model.rotation.x = base_rot.x + 0.42 * k
		var skel: Skeleton3D = p.get("_skel")
		if skel == null:
			continue
		match String(st["style"]):
			"wave":
				_emote_bone(st, skel, "mixamorig_RightArm",
					Quaternion(Vector3(0, 0, 1), -2.35 * env))
				_emote_bone(st, skel, "mixamorig_RightForeArm",
					Quaternion(Vector3(1, 0, 0),
						(-0.35 + sin(t * 9.0) * 0.55) * env))
				_emote_bone(st, skel, "mixamorig_LeftArm",
					Quaternion(Vector3(0, 0, 1), 0.35 * env))
				_emote_bone(st, skel, "mixamorig_Head",
					Quaternion(Vector3(0, 0, 1), 0.14 * env))
			"dance":
				var sway := sin(t * 7.0)
				_emote_bone(st, skel, "mixamorig_RightArm",
					Quaternion(Vector3(0, 0, 1), (-2.5 + sway * 0.45) * env))
				_emote_bone(st, skel, "mixamorig_LeftArm",
					Quaternion(Vector3(0, 0, 1), (2.5 + sway * 0.45) * env))
				_emote_bone(st, skel, "mixamorig_RightForeArm",
					Quaternion(Vector3(1, 0, 0), (-0.5 - sway * 0.4) * env))
				_emote_bone(st, skel, "mixamorig_LeftForeArm",
					Quaternion(Vector3(1, 0, 0), (-0.5 + sway * 0.4) * env))
				_emote_bone(st, skel, "mixamorig_Spine2",
					Quaternion(Vector3(0, 0, 1), sway * 0.13 * env))
				_emote_bone(st, skel, "mixamorig_Head",
					Quaternion(Vector3(0, 0, 1), -sway * 0.16 * env))
			"spin", "jump":
				_emote_bone(st, skel, "mixamorig_RightArm",
					Quaternion(Vector3(0, 0, 1), -1.45 * env))
				_emote_bone(st, skel, "mixamorig_LeftArm",
					Quaternion(Vector3(0, 0, 1), 1.45 * env))
			"bow":
				_emote_bone(st, skel, "mixamorig_RightArm",
					Quaternion(Vector3(1, 0, 0), 0.5 * env))
				_emote_bone(st, skel, "mixamorig_LeftArm",
					Quaternion(Vector3(1, 0, 0), 0.5 * env))


# v3.1 PUBG-halves helpers (match.gd look input).
# AY point 6: state store hota hai (harness/match contract), lekin
# screen par koi circle/indicator draw nahi hota.
func set_look_circles(cam_origin: Vector2, cam_pos: Vector2,
		aim_origin: Vector2, aim_pos: Vector2) -> void:
	if _look_circles == null:
		return
	_look_circles.cam_origin = cam_origin
	_look_circles.cam_pos = cam_pos
	_look_circles.aim_origin = aim_origin
	_look_circles.aim_pos = aim_pos
	_look_circles.visible = false

## True when a touch start belongs to the joystick (it never consumes
## the event, so match.gd must not claim that finger for camera/aim).
func look_touch_blocked(pos: Vector2) -> bool:
	if _joystick == null or not _joystick.visible:
		return false
	var centre := _joystick.global_position + _joystick.size * 0.5
	var grab: float = _joystick.get("radius") * 1.35 + 6.0
	return pos.distance_to(centre) < grab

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
	# v3.1 look halves toggle (default PUBG halves; off = classic)
	var look_check := CheckBox.new()
	look_check.text = "PUBG halves: left camera / right aim"
	look_check.add_theme_font_size_override("font_size", 19)
	look_check.button_pressed = String(GS.settings.get("look_mode", "pubg_halves")) == "pubg_halves"
	look_check.toggled.connect(func(on):
		GS.settings["look_mode"] = "pubg_halves" if on else "classic"
		GS.save())
	vb.add_child(look_check)
	set_meta("look_mode_check", look_check)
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

# v2.3: opening a panel / rematch ends every held button, so fire
# or ADS-hold can never stick on behind the panel.
func _release_all_buttons() -> void:
	for id in _elements:
		if _elements[id] is TouchButton:
			(_elements[id] as TouchButton).force_release()
	for wid in _weapon_buttons:
		if _weapon_buttons[wid] is TouchButton:
			(_weapon_buttons[wid] as TouchButton).force_release()
	if _pickup_prompt is TouchButton:
		(_pickup_prompt as TouchButton).force_release()
	_fire_held = false
	_fire_left_held = false
	_peek_fire_held = false
	if match_ref and match_ref.local_player:
		match_ref.local_player.touch_fire = false

func _toggle_pause(on: bool) -> void:
	if on:
		_release_all_buttons()
	_pause_panel.visible = on
	if on:
		_toggle_bag(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on or OS.has_feature("mobile") else Input.MOUSE_MODE_CAPTURED

# ------------------------------------------------------------- backpack ----
func _build_bag() -> void:
	_bag_panel = PanelContainer.new()
	_bag_panel.add_theme_stylebox_override("panel", UiKit.style(UiKit.PANEL, 16, UiKit.TEAL, 2))
	UiKit.place(_bag_panel, 0.5, 0.5, 600, 640)  # v4.6: 470 mein list+SCOPE+CLOSE neeche kat-te thay
	_bag_panel.visible = false
	_bag_panel.z_index = 60
	add_child(_bag_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_bag_panel.add_child(vb)
	var t := UiKit.label(vb, "BACKPACK", 24, UiKit.TEAL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bag_label = UiKit.label(vb, "", 16)
	_bag_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bag_label.add_theme_constant_override("line_spacing", -4)  # v4.7: 20 lines, CLOSE screen se bahir tha
	# v3.2: PUBG TDM issues no manual meds (regen/boost only) — med row removed.
	_bag_scope_label = UiKit.label(vb, "SCOPE", 17, UiKit.TEAL)
	_bag_scope_row = HFlowContainer.new()  # v4.7: 8 scope options wrap, panel se bahir nahi
	_bag_scope_row.add_theme_constant_override("h_separation", 6)
	_bag_scope_row.add_theme_constant_override("v_separation", 6)
	vb.add_child(_bag_scope_row)
	UiKit.button(vb, "CLOSE", 20, UiKit.ACCENT).pressed.connect(func(): _toggle_bag(false))

func _toggle_bag(on: bool) -> void:
	if on:
		_release_all_buttons()
	_bag_panel.visible = on
	if on:
		_pause_panel.visible = false
		_refresh_bag()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on or OS.has_feature("mobile") else Input.MOUSE_MODE_CAPTURED

func _refresh_bag() -> void:
	if match_ref == null or match_ref.local_player == null:
		return
	var p: Player = match_ref.local_player
	# scope equip buttons for the current gun (PUBG attachment rules
	# via Weapons.scope_options); current choice highlighted.
	if _bag_scope_row:
		_clear_children(_bag_scope_row)
		var cur := p.current_scope_option()
		_bag_scope_label.text = "SCOPE — " + String(Weapons.get_data(p.weapon_id)["name"]) \
			+ ": " + String(Weapons.SCOPE_OPTION_LABEL.get(cur, cur))
		for opt in Weapons.scope_options(p.weapon_id):
			var o := String(opt)
			var bg := UiKit.ACCENT if o == cur else Color(0.10, 0.14, 0.18, 0.95)
			var btn := UiKit.button(_bag_scope_row,
				String(Weapons.SCOPE_OPTION_LABEL.get(o, o)), 14, bg)
			for st_name in ["normal", "hover", "pressed"]:
				var sbx := btn.get_theme_stylebox(st_name).duplicate() as StyleBoxFlat
				sbx.content_margin_left = 10
				sbx.content_margin_right = 10
				sbx.content_margin_top = 6
				sbx.content_margin_bottom = 6
				btn.add_theme_stylebox_override(st_name, sbx)
			btn.pressed.connect(func():
				p.set_scope_option(o)
				_refresh_bag())
	var lines: Array[String] = []
	lines.append("Health: %d / 100" % int(ceil(p.health)))
	var cur_wd := Weapons.get_data(p.weapon_id)
	lines.append("Current: %s — %s" % [String(cur_wd["name"]),
		"melee" if String(cur_wd["kind"]) == "Melee"
		else "%d in mag (reserve ∞)" % int(p.ammo.get(p.weapon_id, 0))])
	# Child AG: bag listed all 17 LOADOUT guns with full mags the
	# player never carried (and made the panel overflow). Carried
	# pair + melee + centre LMG (only once picked up) is the truth.
	var bag_ids: Array = []
	for wid in p.carried:
		if String(wid) != p.weapon_id and String(wid) not in bag_ids:
			bag_ids.append(String(wid))
	if p.melee_id != p.weapon_id:
		bag_ids.append(p.melee_id)
	if int(p.ammo.get("buzzsaw", 0)) > 0 and p.weapon_id != "buzzsaw":
		bag_ids.append("buzzsaw")
	for wid in bag_ids:
		var wd := Weapons.get_data(wid)
		lines.append("  %s — %s" % [String(wd["name"]),
			"melee" if String(wd["kind"]) == "Melee" else str(int(p.ammo.get(wid, 0)))])
	lines.append("P-Frag grenades: x%d" % p.grenades)
	lines.append("Boost: %d%%" % int(p.boost_gauge))
	_bag_label.text = "\n".join(lines)

func _use_med(full: bool) -> void:
	if match_ref == null or match_ref.local_player == null:
		return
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
	_update_emotes(delta, p)
	# Sprint sensitivity + deadzone (Settings): scale forward joystick so
	# sprint (player threshold touch_move.y < -0.92) triggers earlier/later.
	var joy: Vector2 = _joystick.value
	var dz := clampf(float(GS.settings.get("joystick_deadzone", 0.12)), 0.0, 0.4)
	var joy_len := joy.length()  # BS perf: length() 3x/frame tha
	if joy_len < dz or joy_len == 0.0:
		joy = Vector2.ZERO
	else:
		# rescale past the deadzone so speed ramps from 0 instead of
		# jumping straight to deadzone magnitude (v1.8 touch audit)
		joy = joy / joy_len * clampf(
			(joy_len - dz) / maxf(0.05, 1.0 - dz), 0.0, 1.0)
	if joy.y < 0.0:
		joy.y = clampf(joy.y * clampf(float(GS.settings.get("sprint_sensitivity", 1.0)), 0.5, 1.6), -1.0, 0.0)
	if joy != Vector2.ZERO:
		p.touch_move = joy
		_joy_active = true
	elif _joy_active:
		p.touch_move = Vector2.ZERO
		_joy_active = false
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
	# v2.3: scope overlay arrives with the ADS blend (was snapping on
	# at button press, ~0.45 s before the zoom), hip crosshair hides
	# under the reticle, and the crosshair gap tracks the live cone.
	# Child AC: was Weapons.scope_bucket(weapon, p.attach_selection())
	# every frame -- attach_selection allocates a dict + 6 profile
	# lookups and attachment_effects another dict, 60x/s for a value
	# that only changes on equip/scope swap. Player caches the same
	# fx dict (attach_fx); bucket fallback mirrors scope_bucket().
	var _fx_bucket := String(p.attach_fx().get("scope_bucket", ""))
	if _fx_bucket == "":
		_fx_bucket = String(Weapons.get_data(p.weapon_id)["scope"])
	var scoped_now: bool = p.ads and p.alive and p.ads_blend() > 0.8 \
		and (_fx_bucket == "4x" or _fx_bucket == "8x")  # BG: array alloc/frame tha
	_scope.visible = scoped_now
	if _scope_reticle:
		_scope_reticle.breath_frac = p.breath_frac
		_scope_reticle.holding = p.holding_breath
		if scoped_now:
			_scope_reticle.queue_redraw()
	if _crosshair:
		_crosshair.visible = not scoped_now and p.alive
		_crosshair.modulate.a = clampf(1.0 - p.cam_orbit.length() * 2.2, 0.15, 1.0)
		var cam := p.get_camera()
		var fov := cam.fov if cam else 72.0
		var gap_px := clampf(tan(p.current_spread_rad()) * 360.0
			/ tan(deg_to_rad(fov * 0.5)), 2.5, 34.0)
		var new_gap := lerpf(_crosshair.gap, gap_px,
			clampf(delta * 18.0, 0.0, 1.0))
		if absf(new_gap - _crosshair.gap) > 0.05:
			_crosshair.gap = new_gap
			_crosshair.queue_redraw()
	if _ch_dot:
		_ch_dot.visible = not scoped_now and p.alive
		_ch_dot.modulate.a = clampf(1.0 - p.cam_orbit.length() * 2.2, 0.15, 1.0)
	_compass.target_heading = fposmod(-rad_to_deg(p.yaw), 360.0)
	_poll_gunfire(p)
	_team_refresh_t -= delta
	if _team_refresh_t <= 0.0:
		_team_refresh_t = 0.25
		_refresh_team_list()
	_refresh_throw_toggle(p)
	_set_active("ads", p.ads)
	_set_active("crouch", p.stance == "crouch" and not p.sliding)
	_set_active("slide", p.sliding)
	_set_active("prone", p.stance == "prone")
	_fps_t -= delta
	if _fps_label.visible and _fps_t <= 0.0:
		_fps_t = 0.25  # v2.1: text relayout 4x/s, not every frame
		var fps_txt := str(Engine.get_frames_per_second()) + " FPS"
		if Net.is_online and Net.ping_ms >= 0:
			fps_txt += " · " + str(Net.ping_ms) + " ms"
		if _fps_label.text != fps_txt:
			_fps_label.text = fps_txt
	if _fuse_arc:
		var cooking: bool = p.is_cooking()
		_fuse_arc.visible = cooking
		if cooking:
			_fuse_arc.frac = p.cook_frac()
			_fuse_arc.queue_redraw()
			if match_ref:
				match_ref.update_grenade_arc(p._grenade_arc_points(),
				p.throw_underhand())
	var mm: Control = _minimap_ctrl
	if mm:
		# Child Y: minimap static geometry samet har frame redraw tha
		# (~80 canvas draws 60x/s). Dots 6 m/s par 20 Hz mein <1 px
		# hilte hain -- 20 Hz bilkul waisa parha jata hai.
		_minimap_t -= delta
		if _minimap_t <= 0.0:
			_minimap_t = 0.05
			mm.queue_redraw()
	_update_scoreboard(delta)
	_update_shield_pill(p)
	_refresh_loadout_picker(p)
	if _hitmarker.visible and _hitmarker.modulate.a > 0.0:
		_hitmarker.modulate.a = maxf(0.0, _hitmarker.modulate.a - delta * 3.0)
		if _hitmarker.modulate.a <= 0.0:
			_hitmarker.visible = false

# Pill label = selected mode; colour = effective throw right now
# (AUTO follows aim), matching the arc dots in match.gd.
func _refresh_throw_toggle(p: Player) -> void:
	if _throw_toggle == null or p == null:
		return
	var mode := p.throw_mode()
	var under := p.throw_underhand()
	if mode == _throw_last_mode and under == _throw_last_under:
		return  # v2.1: was restyling the pill every frame
	_throw_last_mode = mode
	_throw_last_under = under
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
		if _baked_tex.has(b):
			_refresh_baked_tint(b)
		else:
			for child in b.get_children():
				(child as Control).queue_redraw()

# Enemy gunfire -> compass bearing markers (polls each enemy's last-shot
# timestamp; no match.gd/player.gd changes needed). Range-gated like PUBG.
func _poll_gunfire(p: Player) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for pl in match_ref.players:
		if pl == p or pl.team == match_ref.local_team or not pl.alive:
			continue
		var shot_at: float = pl._last_shot_at  # BO perf: string get() har frame tha
		var key: int = pl.get_instance_id()
		if shot_at > float(_last_shot_seen.get(key, -99.0)):
			_last_shot_seen[key] = shot_at
			if now - shot_at < 0.25 and pl.global_position.distance_to(p.global_position) < 70.0:
				var d: Vector3 = pl.global_position - p.global_position
				_compass.add_gunfire(rad_to_deg(atan2(d.x, -d.z)))

# v4.1: picker sirf respawn no-damage (invincible) window mein.
func _refresh_loadout_picker(p: Player) -> void:
	if _loadout_panel == null or p == null:
		return
	var show: bool = p.alive and p.is_invincible() and p.mode == "human"
	if _loadout_panel.visible != show:
		_loadout_panel.visible = show
		_loadout_sig = ""
		if show:
			# AK perf: loadout_data() sanitizes+allocates; it cannot
			# change mid-match, so resolve once per respawn window
			# (was every _process frame while invincible).
			var lo := GS.loadout_data()
			_loadout_ids = []
			for id in lo["primaries"]:
				_loadout_ids.append(String(id))
			_loadout_ids.append(String(lo["pistol"]))
			_loadout_ids.append(String(lo["melee"]))
	if not show:
		return
	var ids: Array = _loadout_ids
	# BG: ids show par cache hain, sirf weapon badalta hai -- join
	# har frame (invincible window) bekaar allocate karta tha.
	var sig := p.weapon_id
	if sig == _loadout_sig:
		return
	_loadout_sig = sig
	_clear_children(_loadout_row)
	for wid in ids:
		var b := TouchButton.new()
		b.custom_minimum_size = Vector2(128, 44)
		b.text = String(Weapons.get_data(wid)["name"]).split(" ")[0] \
			+ (" ✓" if wid == p.weapon_id else "")
		b.add_theme_font_size_override("font_size", 17)
		b.focus_mode = Control.FOCUS_NONE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.98, 0.55, 0.15, 0.40) if wid == p.weapon_id \
			else Color(0.10, 0.13, 0.17, 0.90)
		sb.border_color = UiKit.ACCENT if wid == p.weapon_id \
			else Color(1, 1, 1, 0.45)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_loadout_row.add_child(b)
		var wcopy: String = wid
		b.pressed.connect(func():
			p.switch_weapon(wcopy)
			_loadout_sig = ""
			set_weapon())

func set_health(h: float) -> void:
	if not _built or _health_cluster == null:
		return
	if _health_cluster.hp != h:
		_health_cluster.hp = h
		_health_cluster.queue_redraw()
func set_weapon() -> void:
	if not _built or match_ref == null or match_ref.local_player == null:
		return
	var p: Player = match_ref.local_player
	var data := Weapons.get_data(p.weapon_id)
	_weapon_label.text = String(data["name"]) + ("  (reloading…)" if p.is_reloading() else "")
	_ammo_label.text = str(int(p.ammo.get(p.weapon_id, 0))) + " / ∞"
	# AY point 10: reload caption state -- full = halka, kam ammo =
	# amber, khali = surkh, reloading = cyan. Nazar foran parti hai.
	if _reload_cap:
		var ammo_now := int(p.ammo.get(p.weapon_id, 0))
		var cap_col := Color(1, 1, 1, 0.55)
		if p.is_reloading():
			cap_col = Color(0.45, 0.90, 1.0)
		elif ammo_now <= 0:
			cap_col = Color(1.0, 0.35, 0.25)
		elif ammo_now < p.mag_size(p.weapon_id):
			cap_col = Color(1.0, 0.80, 0.30)
		_reload_cap.add_theme_color_override("font_color", cap_col)
	if _grenade_badge:
		_grenade_badge.text = "x" + str(p.grenades)
	var slot_ids := [String(p.carried[0]), String(p.carried[1]), p.melee_id]
	var slot_tags := ["1 · ", "2 · ", "3 · "]
	for si in range(3):
		if not _weapon_buttons.has(si):
			continue
		var wb := _weapon_buttons[si] as Button
		var wid: String = slot_ids[si]
		wb.text = slot_tags[si] + String(Weapons.get_data(wid)["name"]).split(" ")[0]
		var sel: bool = wid == p.weapon_id
		wb.modulate = Color.WHITE if sel else Color(1, 1, 1, 0.82)
		var sb := wb.get_theme_stylebox("normal") as StyleBoxFlat
		if sb:
			sb.border_color = UiKit.ACCENT if sel else Color(1, 1, 1, 0.40)
			sb.set_border_width_all(3 if sel else 2)
			sb.bg_color = Color(0.98, 0.55, 0.15, 0.32) if sel \
				else Color(0.03, 0.05, 0.08, 0.62)
func set_score(a: int, b: int) -> void:
	if not _built or _score_strip == null:
		return
	if _score_strip.score_a != a or _score_strip.score_b != b:
		_score_strip.score_a = a
		_score_strip.score_b = b
		_score_strip.queue_redraw()
func set_team_list(_text: String) -> void:
	if not _built:
		return
	_refresh_team_list()

# ------------------------------------------------- v2.0 streak banner ----
## Centre-top announcement banner (FIRST BLOOD / DOUBLE KILL / TRIPLE
## KILL / RAMPAGE), timed to the v1.9 streak voice clips (+0.35 s so
## elimination/kill-confirm land first, same delay as sfx.gd).
func _build_streak_banner() -> void:
	_banner_panel = PanelContainer.new()
	_banner_panel.anchor_left = 0.5
	_banner_panel.anchor_right = 0.5
	_banner_panel.anchor_top = 0.365
	_banner_panel.anchor_bottom = 0.365
	_banner_panel.offset_left = -245
	_banner_panel.offset_right = 245
	_banner_panel.offset_top = -46
	_banner_panel.offset_bottom = 46
	_banner_sb = StyleBoxFlat.new()
	_banner_sb.bg_color = Color(0.04, 0.05, 0.08, 0.62)
	_banner_sb.border_color = Color(1.0, 0.72, 0.20, 0.95)
	_banner_sb.border_width_left = 7
	_banner_sb.border_width_right = 7
	_banner_sb.border_width_top = 1
	_banner_sb.border_width_bottom = 1
	_banner_sb.set_corner_radius_all(6)
	_banner_sb.content_margin_left = 18
	_banner_sb.content_margin_right = 18
	_banner_sb.content_margin_top = 8
	_banner_sb.content_margin_bottom = 8
	_banner_panel.add_theme_stylebox_override("panel", _banner_sb)
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.z_index = 58
	_banner_panel.visible = false
	add_child(_banner_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(vb)
	_banner_title = Label.new()
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_title.add_theme_font_size_override("font_size", 42)
	_banner_title.add_theme_color_override("font_shadow_color",
		Color(0, 0, 0, 0.9))
	_banner_title.add_theme_constant_override("shadow_offset_x", 2)
	_banner_title.add_theme_constant_override("shadow_offset_y", 2)
	_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_banner_title)
	_banner_sub = Label.new()
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.add_theme_font_size_override("font_size", 17)
	_banner_sub.add_theme_color_override("font_color",
		Color(1, 1, 1, 0.88))
	_banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_banner_sub)

const BANNER_KINDS := {
	"first_blood": ["FIRST BLOOD", Color(1.0, 0.36, 0.24)],
	"double": ["DOUBLE KILL", Color(1.0, 0.78, 0.25)],
	"triple": ["TRIPLE KILL", Color(1.0, 0.55, 0.16)],
	"rampage": ["RAMPAGE", Color(1.0, 0.28, 0.42)],
}

func show_streak_banner(kind: String, sub := "") -> void:
	if not _built or _banner_panel == null:
		print("[BANNER] ", kind, " ", sub)
		return
	var spec: Array = BANNER_KINDS.get(kind, [kind.to_upper(), Color.WHITE])
	_banner_title.text = String(spec[0])
	_banner_title.add_theme_color_override("font_color", spec[1])
	_banner_sb.border_color = Color(spec[1], 0.95)
	_banner_sub.text = sub
	_banner_sub.visible = sub != ""
	_banner_panel.visible = true
	_banner_panel.pivot_offset = Vector2(245, 46)
	_banner_panel.modulate = Color(1, 1, 1, 0)
	_banner_panel.scale = Vector2.ONE * 1.28
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(0.35)  # sync with streak voice clip
	_banner_tween.tween_property(_banner_panel, "modulate:a", 1.0, 0.10)
	_banner_tween.parallel().tween_property(_banner_panel, "scale",
		Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(1.55)
	_banner_tween.tween_property(_banner_panel, "modulate:a", 0.0, 0.5)
	_banner_tween.tween_callback(func(): _banner_panel.visible = false)

# ------------------------------------------------------ v2.0 kill feed ----
## Structured kill entry: killer (team colour) [gun icon + weapon]
## [HEADSHOT badge] victim (team colour). Local killer = gold border,
## local victim = red border, so your fights read at a glance.
func add_kill_entry(killer: String, killer_team: int, wname: String,
		victim: String, victim_team: int, headshot: bool,
		local_killer := false, local_victim := false) -> void:
	if not _built:
		print("[FEED] ", killer, " [", wname, "] ", victim)
		return
	var border := Color(1, 1, 1, 0.15)
	var bg := Color(0.04, 0.06, 0.08, 0.62)
	if local_killer:
		border = Color(1.0, 0.78, 0.25, 0.95)
		bg = Color(0.16, 0.11, 0.03, 0.72)
	elif local_victim:
		border = Color(0.95, 0.30, 0.22, 0.95)
		bg = Color(0.16, 0.05, 0.04, 0.72)
	var panel := _feed_panel(bg, border, 2 if border.a > 0.5 else 1)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	row.add_child(_feed_name(killer, killer_team, true))
	# weapon chip: gun icon + short name (AR-4 / AK-7 / FRAG ...)
	var chip := PanelContainer.new()
	var csb := UiKit.style(Color(1, 1, 1, 0.10), 4, Color(1, 1, 1, 0.20), 1)
	csb.content_margin_left = 6
	csb.content_margin_right = 6
	csb.content_margin_top = 1
	csb.content_margin_bottom = 1
	chip.add_theme_stylebox_override("panel", csb)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(chip)
	var chip_row := HBoxContainer.new()
	chip_row.add_theme_constant_override("separation", 4)
	chip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(chip_row)
	if _baked_cache.has("icon:gun"):
		var tr := TextureRect.new()
		tr.texture = _baked_cache["icon:gun"]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(32, 18)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip_row.add_child(tr)
	else:
		var ic := UiKit.make_icon("gun")
		ic.custom_minimum_size = Vector2(32, 18)
		chip_row.add_child(ic)
	var short := wname.split(" ")[0].to_upper()
	if short == "FRAG":
		short = "FRAG"
	var wl := Label.new()
	wl.text = short
	wl.add_theme_font_size_override("font_size", 14)
	wl.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	wl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip_row.add_child(wl)
	if headshot:
		# AY point 11: sirf killer + gun + killed -- zyada explain
		# nahi; headshot par bas chhota sa ☠ nishan.
		var hs := Label.new()
		hs.text = "☠"
		hs.add_theme_font_size_override("font_size", 15)
		hs.add_theme_color_override("font_color", Color(1.0, 0.80, 0.25))
		hs.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hs.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(hs)
	row.add_child(_feed_name(victim, victim_team))
	_push_feed(panel, "kill")

func _feed_name(pname: String, team: int, right := false) -> Label:
	var l := Label.new()
	l.text = pname
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color",
		Player.TEAM_COLORS[clampi(team, 0, 1)].lightened(0.45))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.custom_minimum_size.x = 112  # long names clip, entry stays centred
	l.clip_text = true
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if right:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _feed_panel(bg: Color, border: Color, border_w: int) -> PanelContainer:
	var panel := PanelContainer.new()
	var ksb := UiKit.style(bg, 5, border, border_w)
	ksb.content_margin_left = 10
	ksb.content_margin_right = 10
	ksb.content_margin_top = 3
	ksb.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", ksb)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return panel

# v4.9 feed priority: kills own the 5 slots. Radio barks and plain
# announcements ("note") are capped at 2 of the 5 and can NEVER evict
# a kill entry -- before, a bark burst (global cd 2.4 s, feed life
# 5.15 s) routinely pushed real kills off the feed. A note arriving
# at a full all-kill feed is dropped; a kill arriving at a full feed
# evicts the oldest note before the oldest kill. Notes also fade
# sooner (2.8+0.6 s vs kill 4.2+0.8 s) so slots return to kills.
const FEED_MAX := 5
const FEED_NOTE_MAX := 2

func _feed_kind(c: Node) -> String:
	return String(c.get_meta("feed_kind", "kill"))

func _evict_feed(c: Node) -> void:
	if c.has_meta("feed_tween"):
		(c.get_meta("feed_tween") as Tween).kill()
	# queue_free alone does not drop the child count until frame end,
	# so eviction must remove_child first (the v4.4 OOM-loop lesson).
	_killfeed.remove_child(c)
	c.queue_free()

## QA/debug: live feed composition {kill, note, total}.
func feed_counts() -> Dictionary:
	var out := {"kill": 0, "note": 0, "total": 0}
	if _killfeed:
		for c in _killfeed.get_children():
			out[_feed_kind(c)] = int(out.get(_feed_kind(c), 0)) + 1
			out["total"] = int(out["total"]) + 1
	return out

## Returns false when a note is dropped (feed full of kills).
func _push_feed(panel: PanelContainer, kind := "kill") -> bool:
	panel.set_meta("feed_kind", kind)
	var counts := feed_counts()
	if kind != "kill" and (int(counts["note"]) >= FEED_NOTE_MAX
			or int(counts["total"]) >= FEED_MAX):
		var oldest_note: Node = null
		for c in _killfeed.get_children():
			if _feed_kind(c) != "kill":
				oldest_note = c
				break
		if oldest_note == null:
			panel.queue_free()
			return false  # all-kill feed: bark yields, kill stays
		_evict_feed(oldest_note)  # freshest note wins the note slots
	_killfeed.add_child(panel)
	while _killfeed.get_child_count() > FEED_MAX:
		var victim: Node = _killfeed.get_child(0)
		for c in _killfeed.get_children():
			if _feed_kind(c) != "kill":
				victim = c  # notes evict before kills, oldest first
				break
		_evict_feed(victim)
	panel.modulate.a = 0.0
	var tw := create_tween()
	panel.set_meta("feed_tween", tw)
	# AY point 11: halki si animation -- kill entry halka sa pop
	# (scale 0.90 -> 1.0, back ease) + fade; note sirf fade.
	if kind == "kill":
		panel.pivot_offset = panel.get_combined_minimum_size() * 0.5
		panel.scale = Vector2.ONE * 0.90
		tw.set_parallel(true)
		tw.tween_property(panel, "modulate:a", 1.0, 0.16)
		tw.tween_property(panel, "scale", Vector2.ONE, 0.24) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.set_parallel(false)
	else:
		tw.tween_property(panel, "modulate:a", 1.0, 0.15)
	tw.tween_interval(4.2 if kind == "kill" else 2.8)
	tw.tween_property(panel, "modulate:a", 0.0,
		0.8 if kind == "kill" else 0.6)
	tw.tween_callback(panel.queue_free)
	return true

## Plain feed line (radio barks / announcements / net messages).
## kind "note" (default) is slot-capped and never evicts a kill;
## the structured-kill fallback path passes kind "kill".
func add_killfeed(text: String, color: Color, kind := "note") -> bool:
	if not _built:
		print("[FEED] ", text)
		return false
	var panel := _feed_panel(Color(0.04, 0.06, 0.08, 0.55),
		Color(1, 1, 1, 0.15), 1)
	panel.set_meta("feed_text", text)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(l)
	return _push_feed(panel, kind)

func show_hitmarker(kill: bool) -> void:
	if not bool(GS.settings.get("hitmarker", true)):
		return
	_hitmarker.visible = true
	_hitmarker.modulate = Color(1, 0.25, 0.15, 1) if kill else Color(1, 1, 1, 1)

func show_pickup_prompt(text: String) -> void:
	if _pickup_prompt == null:
		return
	if _pickup_prompt.text != text:
		_pickup_prompt.text = text
	_pickup_prompt.visible = text != ""

func show_respawn(text: String) -> void:
	# AK perf: match.gd calls this every frame with a 1-decimal timer;
	# only relayout when the visible string actually changes (10 Hz).
	if _respawn_label.text != text:
		_respawn_label.text = text
	_respawn_label.visible = text != ""

func show_countdown(text: String, sub := "") -> void:
	if _countdown_label == null:
		return
	_countdown_label.text = text
	_countdown_label.visible = text != ""
	_countdown_label.modulate = Color(0.45, 1.0, 0.50) if text == "GO!" \
		else Color(1.0, 0.85, 0.30)
	if _countdown_ring:
		_countdown_ring.visible = text != ""
		_countdown_ring.go = text == "GO!"
		if text == "GO!":
			_countdown_ring.frac = 1.0
		_countdown_ring.queue_redraw()
	if _countdown_title:
		_countdown_title.visible = text != "" and text != "GO!"
	if text != "":
		_countdown_label.pivot_offset = Vector2(260, 90)
		_countdown_label.scale = Vector2.ONE * 1.45
		var tw := create_tween()
		tw.tween_property(_countdown_label, "scale", Vector2.ONE, 0.32) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_countdown_sub.text = sub
	_countdown_sub.visible = sub != ""

## Ring drain fraction (1 at "3", 0 at GO); match.gd feeds it per frame.
func set_countdown_frac(frac: float) -> void:
	if _countdown_ring and _countdown_ring.visible:
		_countdown_ring.frac = clampf(frac, 0.0, 1.0)
		_countdown_ring.queue_redraw()

func show_end(text: String) -> void:
	# QA v0.8: show_results() frees _end_label with the other rows;
	# calling show_end afterwards dereferenced a freed label
	if not is_instance_valid(_end_label):
		_end_label = Label.new()
		_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_end_label.add_theme_font_size_override("font_size", 24)
		_results_box.add_child(_end_label)
	_end_label.text = text
	_show_end_panel(true)

func _show_end_panel(won: bool) -> void:
	if _end_sb:
		_end_sb.border_color = Color(1.0, 0.80, 0.25) if won \
			else Color(0.85, 0.35, 0.30)
	_end_dim.visible = true
	_end_panel.visible = true
	_pause_panel.visible = false
	_bag_panel.visible = false
	if _banner_panel:
		_banner_panel.visible = false
	# entrance: dim fades in, panel pops (PUBG results feel)
	_end_dim.modulate.a = 0.0
	_end_panel.modulate.a = 0.0
	_end_panel.pivot_offset = Vector2(450, 334)
	_end_panel.scale = Vector2.ONE * 0.94
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_end_dim, "modulate:a", 1.0, 0.35)
	tw.tween_property(_end_panel, "modulate:a", 1.0, 0.30)
	tw.tween_property(_end_panel, "scale", Vector2.ONE, 0.38) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## PUBG-style results: VICTORY/DEFEAT banner, big team score, MVP card,
## then a shaded table per team — Player | K | D | A | Damage | Accuracy.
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
		56, Color(1.0, 0.80, 0.25) if won else Color(0.95, 0.45, 0.40))
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_color_override("font_shadow_color",
		Color(0, 0, 0, 0.85))
	banner.add_theme_constant_override("shadow_offset_x", 3)
	banner.add_theme_constant_override("shadow_offset_y", 3)
	# big score: BLUE  40 — 31  RED (team colours, centre number)
	var score_row := HBoxContainer.new()
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_theme_constant_override("separation", 20)
	_results_box.add_child(score_row)
	var blue_l := UiKit.label(score_row, "BLUE", 26,
		Player.TEAM_COLORS[0].lightened(0.45))
	blue_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var score_l := UiKit.label(score_row,
		"%d  —  %d" % [int(sc[0]), int(sc[1])], 46, Color.WHITE)
	score_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var red_l := UiKit.label(score_row, "RED", 26,
		Player.TEAM_COLORS[1].lightened(0.45))
	red_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var rows: Array = data.get("rows", [])
	# MVP card: gold-tinted strip with the MVP's line
	var mvp_row: Dictionary = {}
	for r in rows:
		if bool(r.get("mvp", false)):
			mvp_row = r
	var mvp_card := PanelContainer.new()
	var msb := UiKit.style(Color(0.98, 0.72, 0.15, 0.16), 8,
		Color(1.0, 0.80, 0.25, 0.85), 1)
	msb.content_margin_left = 16
	msb.content_margin_right = 16
	msb.content_margin_top = 5
	msb.content_margin_bottom = 5
	mvp_card.add_theme_stylebox_override("panel", msb)
	_results_box.add_child(mvp_card)
	var mvp_h := HBoxContainer.new()
	mvp_h.add_theme_constant_override("separation", 14)
	mvp_card.add_child(mvp_h)
	UiKit.label(mvp_h, "★ MVP", 24, Color(1.0, 0.85, 0.35))
	var mvp_name := UiKit.label(mvp_h, String(data.get("mvp", "")), 27,
		Color.WHITE)
	mvp_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mvp_name.clip_text = true
	if not mvp_row.is_empty():
		UiKit.label(mvp_h, "%d K · %d D · %d A · %d DMG" % [
			int(mvp_row["kills"]), int(mvp_row["deaths"]),
			int(mvp_row["assists"]), int(mvp_row["damage"])],
			19, Color(1, 1, 1, 0.85))
	for team in [0, 1]:
		var head_panel := PanelContainer.new()
		var hsb := UiKit.style(
			Color(Player.TEAM_COLORS[team], 0.30), 5,
			Color(1, 1, 1, 0.0), 0)
		hsb.content_margin_left = 10
		hsb.content_margin_top = 3
		hsb.content_margin_bottom = 3
		head_panel.add_theme_stylebox_override("panel", hsb)
		_results_box.add_child(head_panel)
		var head := UiKit.label(head_panel,
			"BLUE TEAM" if team == 0 else "RED TEAM", 19,
			Player.TEAM_COLORS[team].lightened(0.55))
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_results_row(["Player", "K", "D", "A", "Damage", "Accuracy"],
			Color(1, 1, 1, 0.55), false, Color(0, 0, 0, 0))
		var idx := 0
		for r in rows:
			if int(r["team"]) != team:
				continue
			var pname := String(r["name"])
			if bool(r.get("mvp", false)):
				pname = "★ " + pname
			if bool(r.get("local", false)):
				pname += " (you)"
			var row_bg := Color(1, 1, 1, 0.05) if idx % 2 == 0 \
				else Color(1, 1, 1, 0.015)
			if bool(r.get("mvp", false)):
				row_bg = Color(0.98, 0.72, 0.15, 0.18)
			elif bool(r.get("local", false)):
				row_bg = Color(0.98, 0.55, 0.15, 0.14)
			_results_row([pname, str(int(r["kills"])), str(int(r["deaths"])),
				str(int(r["assists"])), str(int(r["damage"])),
				str(int(r["accuracy"])) + "%"],
				Color(1.0, 0.90, 0.55) if bool(r.get("local", false)) \
					else Color.WHITE,
				bool(r.get("mvp", false)), row_bg)
			idx += 1
	_show_end_panel(won)

func _results_row(cells: Array, color: Color, bold: bool,
		bg := Color(0, 0, 0, 0)) -> void:
	var panel := PanelContainer.new()
	var rsb := UiKit.style(bg, 4, Color(1, 1, 1, 0.0), 0)
	rsb.content_margin_left = 10
	rsb.content_margin_right = 6
	rsb.content_margin_top = 2
	rsb.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", rsb)
	_results_box.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var widths := [262, 64, 64, 64, 150, 150]
	for i in range(cells.size()):
		var l := UiKit.label(row, String(cells[i]), 21 if bold else 19, color)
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
	# Child AO: khula scoreboard har 0.3 s poora tree (~50 label)
	# dobara banata tha chahe kuch badla ho ya na. Sig wahi data hai
	# jo rows dikhate hain (score + K/D/A/alive per player).
	var sig := "%d-%d/%d|" % [int(match_ref.score[0]),
		int(match_ref.score[1]), int(match_ref.target_score)]
	for pl in match_ref.players:
		sig += "%s:%d,%d,%d,%s;" % [pl.pname, pl.kills, pl.deaths,
			pl.assists, str(pl.alive)]
	if sig == _sb_sig and _sb_box.get_child_count() > 0:
		return
	_sb_sig = sig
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
		# Child AO: 1-decimal label har frame relayout tha (AK respawn
		# label wala hi bug); string badle tab hi set karo (60->10 Hz)
		var shield_txt := "🛡 SPAWN PROTECTION %.1f" % left
		if _shield_label.text != shield_txt:
			_shield_label.text = shield_txt
		_shield_bar.value = clampf(left, 0.0, 5.0)

## v2.1 LAN rematch (host): hide results, clear transient feed/banner
## so the new countdown starts on a clean HUD. Score/health/weapon/
## meds are re-fed by match.gd right after this.
func reset_for_rematch() -> void:
	_release_all_buttons()
	if match_ref and match_ref.local_player:
		match_ref.local_player.touch_ads = false
	if _end_dim:
		_end_dim.visible = false
	if _end_panel:
		_end_panel.visible = false
	if _banner_panel:
		_banner_panel.visible = false
	if _pause_panel:
		_pause_panel.visible = false
	if _bag_panel:
		_bag_panel.visible = false
	_sb_touch_open = false
	_sb_sig = ""  # Child AO: rematch par fresh rows lazmi
	if _scoreboard:
		_scoreboard.visible = false
	if _killfeed:
		for c in _killfeed.get_children():
			_killfeed.remove_child(c)
			c.queue_free()
	if _respawn_label:
		_respawn_label.visible = false
	_team_refresh_t = 0.0
## QA/dev hook: force the scoreboard open/closed.
func set_scoreboard_open(open: bool) -> void:
	_sb_touch_open = open
	if _scoreboard:
		_scoreboard.visible = open
		if open:
			_refresh_scoreboard()
