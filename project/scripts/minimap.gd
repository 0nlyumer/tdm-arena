extends Control
# Minimap: arena outline (warehouse, spawn huts, lanes) + own-team dots,
# local player with facing wedge, north up. Size/opacity from HUD layout.

var match_ref: Node = null
var _shot_seen := {}
var _shot_dots: Array = []  # {pos: Vector2 (world xz), age: float}

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.09, 0.11, 0.78))
	# faint grid
	for i in range(1, 6):
		draw_line(Vector2(size.x * i / 6.0, 0), Vector2(size.x * i / 6.0, size.y), Color(1, 1, 1, 0.05), 1.0)
		draw_line(Vector2(0, size.y * i / 6.0), Vector2(size.x, size.y * i / 6.0), Color(1, 1, 1, 0.05), 1.0)
	# lane hints
	for z in [-14.0, 14.0]:
		var a := _map(Vector2(-36, z))
		var b := _map(Vector2(36, z))
		draw_line(a, b, Color(1, 1, 1, 0.10), 5.0)
	# warehouse block + spawn huts
	draw_rect(Rect2(_map(Vector2(-8, -7)), _map(Vector2(8, 7)) - _map(Vector2(-8, -7))), Color(1, 1, 1, 0.18))
	draw_rect(Rect2(_map(Vector2(-35.5, -6.5)), _map(Vector2(-26.5, 6.5)) - _map(Vector2(-35.5, -6.5))), Color(0.25, 0.55, 1.0, 0.30))
	draw_rect(Rect2(_map(Vector2(26.5, -6.5)), _map(Vector2(35.5, 6.5)) - _map(Vector2(26.5, -6.5))), Color(1.0, 0.35, 0.30, 0.30))
	# enemy gunfire dots (recent shots, fading) — like the compass markers
	if match_ref != null and match_ref.local_player != null:
		var now := Time.get_ticks_msec() / 1000.0
		for pl in match_ref.players:
			if pl.team == match_ref.local_team or not pl.alive:
				continue
			var shot_at := float(pl.get("_last_shot_at"))
			var key: int = pl.get_instance_id()
			if shot_at > float(_shot_seen.get(key, -99.0)):
				_shot_seen[key] = shot_at
				if now - shot_at < 0.25:
					_shot_dots.append({"pos": Vector2(pl.global_position.x, pl.global_position.z), "age": 0.0})
		for i in range(_shot_dots.size() - 1, -1, -1):
			_shot_dots[i]["age"] = float(_shot_dots[i]["age"]) + get_process_delta_time()
			var age := float(_shot_dots[i]["age"])
			if age > 1.4:
				_shot_dots.remove_at(i)
				continue
			var sp := _map(_shot_dots[i]["pos"])
			var alpha := clampf(1.0 - age / 1.4, 0.0, 1.0)
			draw_circle(sp, 4.5, Color(1.0, 0.45, 0.15, alpha * 0.85))
			draw_arc(sp, 4.5 + age * 7.0, 0, TAU, 24, Color(1.0, 0.45, 0.15, alpha * 0.5), 1.5)
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.45), false, 1.5)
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
	return Vector2((world.x + 36.0) / 72.0 * size.x, (world.y + 23.0) / 46.0 * size.y)
