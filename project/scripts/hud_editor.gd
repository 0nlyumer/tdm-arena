extends Control
# HUD drag-customize editor (PUBG-style): drag any button, resize via slider
# or corner handle, set opacity, 3 layout slots + presets + reset.
# Every change auto-saves to the active slot in the save file
# (settings.hud_layouts); hud.gd applies GS.hud_layout() on build and after
# this editor closes in-match. Open with: editor.open() after add_child().

signal closed

# v2.6.0: same prone glyph as in-match (hud.gd ProneIcon, v2.5.0):
# body flat on the ground line, head raised, rifle along the floor.
# Duplicated because hud.gd preloads this editor (circular import).
class ProneIcon:
	extends Control
	func _draw() -> void:
		if size.x < 8.0:
			return
		var c := size * 0.5
		var u := minf(size.x, size.y) * 0.335
		var col := Color(1, 1, 1, 0.95)
		var w := maxf(2.0, u * 0.14)
		var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * u
		draw_circle(P.call(-0.62, -0.30), 0.21 * u, col)
		draw_line(P.call(-0.44, -0.16), P.call(0.30, 0.28), col, w, true)
		draw_line(P.call(0.30, 0.28), P.call(0.95, 0.34), col, w, true)
		draw_line(P.call(0.30, 0.28), P.call(0.62, 0.62), col, w, true)
		draw_line(P.call(0.62, 0.62), P.call(0.98, 0.60), col, w, true)
		draw_line(P.call(-0.30, -0.04), P.call(-0.52, 0.42), col, w, true)
		draw_line(P.call(-1.02, 0.30), P.call(-0.10, 0.16), col, w * 1.15, true)
		draw_line(P.call(-0.46, 0.24), P.call(-0.40, 0.50), col, w, true)
		draw_line(P.call(-0.95, 0.88), P.call(0.98, 0.88), col, w * 0.8, true)

const UiLayout := preload("res://scripts/ui_layout.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

var _slot := 1
var _layout: Dictionary = {}
var _proxies := {}
var _selected := "fire"
var _dragging := false
var _drag_offset := Vector2.ZERO
var _resizing := false
var _resize_start := Vector2.ZERO
var _resize_start_s := 1.0

var _panel: PanelContainer
var _sel_label: Label
var _size_slider: HSlider
var _opacity_slider: HSlider
var _pos_label: Label
var _slot_buttons := {}
var _updating_sliders := false

func open() -> void:
	# Parent is a CanvasLayer (no rect), so size explicitly to the viewport.
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	size = get_viewport().get_visible_rect().size
	get_viewport().size_changed.connect(func():
		size = get_viewport().get_visible_rect().size
		queue_redraw())
	mouse_filter = Control.MOUSE_FILTER_STOP
	_slot = GS.active_layout_slot()
	_layout = GS.hud_layout(_slot)
	_build_background()
	_build_ghosts()
	for id in UiLayout.ORDER:
		_build_proxy(id)
	_build_top_bar()
	_build_panel()
	# AY point 11: KILL FEED proxy panel ke oopar rakho -- default
	# jagah (top-centre) par settings panel usay dhaank deta tha aur
	# drag shuru hi nahi ho pata tha. Select karne par panel neeche
	# chala jata hai (_position_panel).
	if _proxies.has("killfeed"):
		(_proxies["killfeed"] as Control).move_to_front()
	_select("fire")
	_refresh_all()

func _draw() -> void:
	# faint grid so positions are easy to judge
	var step := size.x / 16.0
	for i in range(1, 16):
		draw_line(Vector2(step * i, 0), Vector2(step * i, size.y), Color(1, 1, 1, 0.05), 1.0)
	step = size.y / 9.0
	for i in range(1, 9):
		draw_line(Vector2(0, step * i), Vector2(size.x, step * i), Color(1, 1, 1, 0.05), 1.0)

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.24, 0.30, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var ground := ColorRect.new()
	ground.color = Color(0.23, 0.30, 0.24, 1.0)
	ground.anchor_top = 0.62
	ground.anchor_right = 1.0
	ground.anchor_bottom = 1.0
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)

func _ghost(text: String, ax: float, ay: float, font := 16) -> void:
	var l := UiKit.label(self, text, font, Color(1, 1, 1, 0.45))
	UiKit.place(l, ax, ay, 420, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _build_ghosts() -> void:
	_ghost("NW   N   NE   E   (compass — fixed)", 0.5, 0.028)
	_ghost("0  |  FIRST TO 40  |  0   (score — fixed)", 0.5, 0.085, 20)
	_ghost("Team list (fixed)", 0.14, 0.06)
	_ghost("+", 0.5, 0.5, 30)

func _build_proxy(id: String) -> void:
	var def: Dictionary = UiLayout.ELEMENTS[id]
	var b: Button
	if UiKit.ICON_FOR_ELEMENT.has(id):
		# same round translucent icon button as in-match, tiny caption under icon
		b = UiKit.hud_icon_button(String(UiKit.ICON_FOR_ELEMENT[id]))
		if id == "prone":
			# swap the old UiKit prone drawing for the v2.5 glyph
			for child in b.get_children():
				child.queue_free()
			var ic := ProneIcon.new()
			ic.name = "Icon"
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic.set_anchors_preset(Control.PRESET_FULL_RECT)
			b.add_child(ic)
			b.resized.connect(func(): ic.queue_redraw())
		var cap := Label.new()
		cap.name = "Caption"
		cap.text = String(def["label"])
		cap.add_theme_font_size_override("font_size", 11)
		cap.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
		cap.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		cap.add_theme_constant_override("shadow_offset_x", 1)
		cap.add_theme_constant_override("shadow_offset_y", 1)
		cap.anchor_left = 0.0
		cap.anchor_right = 1.0
		cap.anchor_top = 1.0
		cap.anchor_bottom = 1.0
		cap.offset_top = -16
		cap.offset_bottom = 0
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(cap)
	else:
		b = Button.new()
		b.text = String(def["label"])
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
	add_child(b)
	_proxies[id] = b
	# corner resize handle
	var handle := Panel.new()
	handle.custom_minimum_size = Vector2(26, 26)
	handle.add_theme_stylebox_override("panel", UiKit.style(UiKit.ACCENT, 6, Color.WHITE, 2))
	handle.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	handle.offset_left = -13
	handle.offset_top = -13
	handle.offset_right = 13
	handle.offset_bottom = 13
	handle.visible = false
	handle.name = "Handle"
	b.add_child(handle)
	handle.gui_input.connect(func(event): _on_handle_input(id, event))
	b.gui_input.connect(func(event): _on_proxy_input(id, event))

func _refresh_proxy(id: String) -> void:
	var b: Button = _proxies[id]
	var def: Dictionary = UiLayout.ELEMENTS[id]
	var e: Dictionary = _layout[id]
	var gscale := float(GS.settings.get("button_scale", 1.0))
	var w := float(def["w"]) * float(e["s"]) * gscale
	var h := float(def["h"]) * float(e["s"]) * gscale
	b.anchor_left = float(e["x"])
	b.anchor_top = float(e["y"])
	b.anchor_right = float(e["x"])
	b.anchor_bottom = float(e["y"])
	if UiKit.ICON_FOR_ELEMENT.has(id):
		var d := minf(w, h)  # round, exactly like the in-match button
		b.offset_left = -d / 2
		b.offset_top = -d / 2
		b.offset_right = d / 2
		b.offset_bottom = d / 2
	else:
		b.offset_left = -w / 2
		b.offset_top = -h / 2
		b.offset_right = w / 2
		b.offset_bottom = h / 2
	var op := clampf(float(e["o"]), 0.10, 1.0)
	b.modulate.a = 1.0
	b.self_modulate.a = op
	var icon := b.get_node_or_null("Icon") as Control
	if icon == null and b.get_child_count() > 0 \
			and UiKit.ICON_FOR_ELEMENT.has(id):
		icon = b.get_child(0) as Control
	if icon:
		icon.modulate.a = op
	b.add_theme_font_size_override("font_size", int(clampf(16.0 * float(e["s"]), 11.0, 30.0)))
	var sel: bool = id == _selected
	if UiKit.ICON_FOR_ELEMENT.has(id):
		UiKit.style_hud_button(b, minf(w, h), sel)
	else:
		var bg := Color(0.98, 0.55, 0.15, 0.55) if sel else Color(0.04, 0.06, 0.08, 0.45)
		var border := UiKit.ACCENT if sel else Color(1, 1, 1, 0.45)
		for state in ["normal", "hover", "pressed"]:
			var sb := UiKit.style(bg, 10, border, 3 if sel else 2)
			sb.content_margin_left = 2
			sb.content_margin_right = 2
			sb.content_margin_top = 2
			sb.content_margin_bottom = 2
			b.add_theme_stylebox_override(state, sb)
	(b.get_node("Handle") as Control).visible = sel
	var cap := b.get_node_or_null("Caption") as Label
	if id == "fire_left" and not bool(GS.settings.get("left_fire", false)):
		if cap:
			cap.text = "FIRE L (off)"
		else:
			b.text = "FIRE L (off)"
	elif cap:
		cap.text = String(def["label"])
	elif not UiKit.ICON_FOR_ELEMENT.has(id):
		b.text = String(def["label"])

func _refresh_all() -> void:
	for id in _proxies:
		_refresh_proxy(id)
	for slot in _slot_buttons:
		var b: Button = _slot_buttons[slot]
		b.modulate = Color(1.3, 1.15, 0.8) if int(slot) == _slot else Color.WHITE
	_sync_panel()

func _build_top_bar() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	bar.anchor_right = 0.62
	bar.offset_left = 12
	bar.offset_top = 8
	bar.offset_bottom = 56
	add_child(bar)
	var title := UiKit.label(bar, "CUSTOMIZE HUD", 22, UiKit.TEAL)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for slot in [1, 2, 3]:
		var b := UiKit.button(bar, "SLOT " + str(slot), 18)
		b.custom_minimum_size = Vector2(96, 46)
		_slot_buttons[slot] = b
		var s: int = slot
		b.pressed.connect(func(): _switch_slot(s))
	for preset in ["classic", "arena", "claw"]:
		var b := UiKit.button(bar, preset.to_upper(), 16)
		b.custom_minimum_size = Vector2(104, 46)
		var p: String = preset
		b.pressed.connect(func():
			GS.apply_layout_preset(p)
			_layout = GS.hud_layout(_slot)
			_refresh_all()
			UiKit.toast(self, "Preset '" + p + "' slot " + str(_slot) + " par lag gaya."))
	var right := HBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.offset_left = -400
	right.offset_right = -12
	right.offset_top = 8
	right.offset_bottom = 56
	add_child(right)
	var reset := UiKit.button(right, "RESET", 18, Color(0.45, 0.16, 0.14, 0.95))
	reset.custom_minimum_size = Vector2(120, 46)
	reset.pressed.connect(func():
		GS.reset_hud_layout(_slot)
		_layout = GS.hud_layout(_slot)
		_refresh_all()
		UiKit.toast(self, "Slot " + str(_slot) + " default layout par reset ho gaya."))
	var save := UiKit.button(right, "SAVE & CLOSE", 19, UiKit.ACCENT)
	save.custom_minimum_size = Vector2(196, 46)
	save.pressed.connect(func():
		_save()
		closed.emit()
		queue_free())

func _build_panel() -> void:
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiKit.style(UiKit.PANEL, 14, UiKit.TEAL))
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.offset_left = -350
	_panel.offset_right = 350
	add_child(_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	_panel.add_child(vb)
	var row1 := HBoxContainer.new()
	vb.add_child(row1)
	_sel_label = UiKit.label(row1, "FIRE", 22, UiKit.ACCENT)
	_sel_label.custom_minimum_size.x = 220
	_pos_label = UiKit.label(row1, "", 16, Color(1, 1, 1, 0.65))
	var hint := UiKit.label(vb, "Button ko drag karo · corner handle ya slider se size · opacity slider se transparency. Sab auto-save hota hai.", 14, Color(1, 1, 1, 0.55))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_size_slider = _panel_slider(vb, "Size", 45.0, 190.0, func(v):
		_layout[_selected]["s"] = v / 100.0
		_refresh_proxy(_selected)
		_sync_pos_label()
		_save())
	_opacity_slider = _panel_slider(vb, "Opacity", 10.0, 100.0, func(v):
		_layout[_selected]["o"] = v / 100.0
		_refresh_proxy(_selected)
		_sync_pos_label()
		_save())

func _panel_slider(parent: VBoxContainer, title: String, mn: float, mx: float, on_change: Callable) -> HSlider:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := UiKit.label(row, title, 18, Color(1, 1, 1, 0.75))
	l.custom_minimum_size.x = 110
	var slider := HSlider.new()
	slider.min_value = mn
	slider.max_value = mx
	slider.step = 1.0
	slider.custom_minimum_size = Vector2(430, 34)
	row.add_child(slider)
	var val := UiKit.label(row, "", 18)
	val.custom_minimum_size.x = 70
	slider.value_changed.connect(func(v):
		val.text = str(int(v)) + "%"
		if not _updating_sliders:
			on_change.call(v))
	return slider

func _position_panel() -> void:
	# Keep the panel away from the selected element.
	if float(_layout[_selected]["y"]) > 0.52:
		_panel.anchor_top = 0.0
		_panel.anchor_bottom = 0.0
		_panel.offset_top = 64
		_panel.offset_bottom = 64 + 150
	else:
		_panel.anchor_top = 1.0
		_panel.anchor_bottom = 1.0
		_panel.offset_top = -162
		_panel.offset_bottom = -12

func _sync_pos_label() -> void:
	var e: Dictionary = _layout[_selected]
	_pos_label.text = "x %d%% · y %d%% · size %d%% · opacity %d%%" % [
		int(float(e["x"]) * 100), int(float(e["y"]) * 100),
		int(float(e["s"]) * 100), int(float(e["o"]) * 100)]

func _sync_panel() -> void:
	if _sel_label == null:
		return
	_sel_label.text = String(UiLayout.ELEMENTS[_selected]["label"])
	_updating_sliders = true
	_size_slider.value = float(_layout[_selected]["s"]) * 100.0
	_opacity_slider.value = float(_layout[_selected]["o"]) * 100.0
	_updating_sliders = false
	_sync_pos_label()
	_position_panel()

func _select(id: String) -> void:
	_selected = id
	_refresh_all()

func _switch_slot(slot: int) -> void:
	_save()
	_slot = slot
	GS.set_active_layout_slot(slot)
	_layout = GS.hud_layout(slot)
	_refresh_all()
	UiKit.toast(self, "Layout slot " + str(slot) + " active hai — match mein yehi lagega.")

func _save() -> void:
	GS.save_hud_layout(_slot, _layout)

func _on_proxy_input(id: String, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_select(id)
				_dragging = true
				var centre := Vector2(float(_layout[id]["x"]) * size.x, float(_layout[id]["y"]) * size.y)
				_drag_offset = centre - mb.global_position
			else:
				if _dragging:
					_dragging = false
					_save()
	elif event is InputEventMouseMotion and _dragging and id == _selected:
		var mm := event as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_LEFT:
			var centre := mm.global_position + _drag_offset
			_layout[id]["x"] = clampf(centre.x / maxf(size.x, 1.0), 0.02, 0.98)
			_layout[id]["y"] = clampf(centre.y / maxf(size.y, 1.0), 0.03, 0.98)
			_refresh_proxy(id)
			_sync_pos_label()
			_position_panel()

func _on_handle_input(id: String, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_resizing = mb.pressed
			_dragging = false
			if mb.pressed:
				_select(id)
				_resize_start = mb.global_position
				_resize_start_s = float(_layout[id]["s"])
			else:
				_save()
	elif event is InputEventMouseMotion and _resizing:
		var mm := event as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_LEFT:
			var d := (mm.global_position - _resize_start)
			_layout[id]["s"] = clampf(_resize_start_s + (d.x + d.y) / 260.0, 0.45, 1.9)
			_refresh_proxy(id)
			_sync_panel()
