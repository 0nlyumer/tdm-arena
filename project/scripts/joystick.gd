extends Control
# Floating virtual joystick (bottom-left). Size/position/opacity come from the
# saved HUD layout (hud.gd sets rect + modulate); radius follows control size.

var value := Vector2.ZERO
var _touch_id := -1
var _centre := Vector2.ZERO
var _knob := Vector2.ZERO
var radius := 95.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_fit()
	resized.connect(_fit)

func _fit() -> void:
	_centre = size / 2.0
	radius = maxf(30.0, minf(size.x, size.y) / 2.0 - 14.0)
	if _touch_id == -1:
		_knob = _centre
	queue_redraw()

func _draw() -> void:
	draw_circle(_centre, radius, Color(1, 1, 1, 0.10))
	draw_arc(_centre, radius, 0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
	draw_circle(_knob, radius * 0.44, Color(1, 1, 1, 0.28))
	draw_arc(_knob, radius * 0.44, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.0)
	# sprint marker
	draw_circle(_centre + Vector2(0, -radius - 10), 7.0, Color(1, 0.85, 0.3, 0.8))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _touch_id != -1:
		_touch_id = -1
		value = Vector2.ZERO
		_knob = _centre
		queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		var local := t.position - global_position
		if t.pressed and _touch_id == -1 and local.distance_to(_centre) < radius * 1.35:
			_touch_id = t.index
			_update(local)
		elif not t.pressed and t.index == _touch_id:
			_touch_id = -1
			value = Vector2.ZERO
			_knob = _centre
			queue_redraw()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _touch_id:
			_update(d.position - global_position)

func _update(local: Vector2) -> void:
	var offset := local - _centre
	if offset.length() > radius:
		offset = offset.normalized() * radius
	_knob = _centre + offset
	value = offset / radius
	# deadzone is applied (with rescale) in hud.gd from the setting;
	# a second hard deadzone here made the setting's low end jump
	queue_redraw()
