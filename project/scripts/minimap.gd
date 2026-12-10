extends Control
# Minimap: arena outline (warehouse, spawn huts, lanes) + own-team dots,
# local player with facing wedge, north up. Size/opacity from HUD layout.

var match_ref: Node = null

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.10, 0.12, 0.72))
	# lane hints
	for z in [-17.0, 17.0]:
		var a := _map(Vector2(-42, z))
		var b := _map(Vector2(42, z))
		draw_line(a, b, Color(1, 1, 1, 0.10), 5.0)
	# warehouse block + spawn huts
	draw_rect(Rect2(_map(Vector2(-10, -9)), _map(Vector2(10, 9)) - _map(Vector2(-10, -9))), Color(1, 1, 1, 0.18))
	draw_rect(Rect2(_map(Vector2(-42, -6)), _map(Vector2(-34, 6)) - _map(Vector2(-42, -6))), Color(0.25, 0.55, 1.0, 0.30))
	draw_rect(Rect2(_map(Vector2(34, -6)), _map(Vector2(42, 6)) - _map(Vector2(34, -6))), Color(1.0, 0.35, 0.30, 0.30))
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.35), false, 1.5)
	draw_string(get_theme_default_font(), Vector2(size.x / 2 - 4, 14), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.8))
	if match_ref == null:
		return
	for p in match_ref.players:
		if not p.alive:
			continue
		var is_local: bool = match_ref.local_player == p
		if p.team != match_ref.local_team and not is_local:
			continue  # only show own team (like TDM minimap)
		var pos := _map(Vector2(p.global_position.x, p.global_position.z))
		var col: Color = Player.TEAM_COLORS[p.team]
		if is_local:
			var fwd3: Vector3 = -p.global_transform.basis.z
			var fwd := Vector2(fwd3.x, fwd3.z)
			if fwd.length() > 0.01:
				fwd = fwd.normalized()
				var side := Vector2(-fwd.y, fwd.x)
				draw_colored_polygon(PackedVector2Array([
					pos + fwd * 13.0, pos - fwd * 4.0 + side * 6.0, pos - fwd * 4.0 - side * 6.0]),
					Color(1, 1, 1, 0.55))
			draw_circle(pos, 5.0, Color.WHITE)
			draw_circle(pos, 3.5, col)
		else:
			draw_circle(pos, 3.5, col)

func _map(world: Vector2) -> Vector2:
	return Vector2((world.x + 42.0) / 84.0 * size.x, (world.y + 26.0) / 52.0 * size.y)
