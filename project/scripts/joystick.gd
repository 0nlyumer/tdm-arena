extends Control
# Floating virtual joystick (bottom-left).

var value := Vector2.ZERO
var _touch_id := -1
var _centre := Vector2.ZERO
var _knob := Vector2.ZERO
var radius := 95.0

func _ready() -> void:
    mouse_filter = MOUSE_FILTER_IGNORE
    _centre = size / 2.0
    _knob = _centre

func _draw() -> void:
    draw_circle(_centre, radius, Color(1, 1, 1, 0.10))
    draw_arc(_centre, radius, 0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
    draw_circle(_knob, 42.0, Color(1, 1, 1, 0.28))
    draw_arc(_knob, 42.0, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.0)
    # sprint marker
    draw_circle(_centre + Vector2(0, -radius - 16), 7.0, Color(1, 0.85, 0.3, 0.8))

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var t := event as InputEventScreenTouch
        var local := t.position - global_position
        if t.pressed and _touch_id == -1 and local.distance_to(_centre) < radius * 1.7:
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
    if value.length() < 0.12:
        value = Vector2.ZERO
    queue_redraw()
