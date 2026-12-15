extends Control
# Minimap: GLB-rebuild arena outline + exact-spot yard icons
# (audited 1:1 vs map_builder centres/sizes/yaws; minimap rotation
# sign is the negative of world yaw because _map keeps +z down-screen)
# + own-team dots,
# local player with facing wedge, north up. Size/opacity from HUD layout.

# Child AC: static geometry/colours were re-allocated on every 20 Hz
# redraw; constants now (values unchanged, placement exact).
const BOUNDARY := [
	Vector2(-50.1, 9.4), Vector2(-50.1, -19.1), Vector2(-42.5, -21.5),
	Vector2(-30.6, -23.2), Vector2(-13.0, -36.3), Vector2(1.0, -30.9),
	Vector2(7.3, -31.0), Vector2(10.1, -29.1), Vector2(15.3, -25.5),
	Vector2(26.2, -19.2), Vector2(40.9, -12.9), Vector2(50.1, -12.8),
	Vector2(54.1, -12.5), Vector2(54.1, 16.0), Vector2(45.7, 17.2),
	Vector2(31.6, 18.3), Vector2(26.7, 25.8), Vector2(14.0, 35.6),
	Vector2(1.5, 28.8), Vector2(-7.6, 28.8), Vector2(-9.9, 26.9),
	Vector2(-17.6, 21.8), Vector2(-28.9, 17.2), Vector2(-31.4, 15.5),
	Vector2(-37.1, 13.4), Vector2(-42.9, 13.2), Vector2(-45.1, 11.1)]
const CREAM := Color(0.85, 0.82, 0.72, 0.50)
const SAGE := Color(0.55, 0.68, 0.55, 0.50)
const RUST := Color(0.78, 0.52, 0.40, 0.50)
const SLATE := Color(0.55, 0.65, 0.78, 0.50)
const WOOD := Color(0.85, 0.68, 0.40, 0.45)
# Child AS: yard icons [centre, dims, rot, colour] -- pehle har
# 20 Hz redraw par 17 _draw_rot_rect PackedVector2Array + corner
# array literal allocate karte thay. Placement exact waisa hi
# (Child M reference-layout icons, map_builder _stage_yards).
const ICONS := [
	[Vector2(-22.86, 6.76), Vector2(3.43, 13.86), -0.222, SLATE],
	[Vector2(25.34, -8.03), Vector2(3.43, 13.86), -0.243, RUST],
	[Vector2(-27.98, -10.05), Vector2(2.60, 10.24), 0.0, SAGE],
	[Vector2(28.49, 7.53), Vector2(2.60, 10.24), 0.0, SAGE],
	[Vector2(-17.61, -19.18), Vector2(2.60, 10.24), 0.0, SLATE],
	[Vector2(19.90, 18.14), Vector2(2.60, 10.24), 0.0, SLATE],
	[Vector2(-24.27, -6.25), Vector2(5.17, 2.60), 1.571, RUST],
	[Vector2(24.64, 3.85), Vector2(5.17, 2.60), 1.571, RUST],
	[Vector2(-32.63, 6.18), Vector2(3.00, 8.78), 0.0, SLATE],
	[Vector2(36.57, -7.13), Vector2(3.00, 8.78), 0.0, SLATE],
	[Vector2(-11.78, -25.73), Vector2(3.00, 8.78), 2.098, SAGE],
	[Vector2(14.51, 25.10), Vector2(3.00, 8.78), 2.218, RUST],
	[Vector2(-5.73, 18.92), Vector2(2.49, 6.14), 1.171, SLATE],
	[Vector2(8.09, -19.27), Vector2(2.49, 6.14), 1.171, SAGE],
	[Vector2(-9.30, -30.24), Vector2(6.53, 8.33), 0.506, WOOD],
	[Vector2(11.57, 29.31), Vector2(6.53, 8.33), 0.625, WOOD],
	[Vector2(37.22, 16.02), Vector2(3.35, 2.23), 1.571, CREAM],
]
const DOORS := [Vector2(12.06, 0), Vector2(-12.06, 0), Vector2(0, 10.73),
	Vector2(0, -10.73), Vector2(-12.06, -7.49), Vector2(12.06, 7.48)]

var match_ref: Node = null
var _poly_cache := PackedVector2Array()  # AK perf: boundary poly per size
var _poly_size := Vector2.ZERO
var _icon_cache: Array = []  # Child AS: icon polys per size
var _icon_size := Vector2.ZERO
var _shot_seen := {}
var _shot_dots: Array = []  # {pos: Vector2 (world xz), age: float}

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.09, 0.11, 0.78))
	# v2.5: hexagon boundary polygon (map_builder BOUNDARY, x/z)
	if _poly_size != size:
		_poly_size = size
		_poly_cache = PackedVector2Array()
		for v in BOUNDARY:
			_poly_cache.append(_map(v))
	var poly := _poly_cache
	draw_colored_polygon(poly, Color(0.16, 0.20, 0.18, 0.55))
	for i in range(poly.size()):
		draw_line(poly[i], poly[(i + 1) % poly.size()],
			Color(1, 1, 1, 0.55), 1.6)
	# faint grid
	for i in range(1, 6):
		draw_line(Vector2(size.x * i / 6.0, 0), Vector2(size.x * i / 6.0, size.y), Color(1, 1, 1, 0.05), 1.0)
		draw_line(Vector2(0, size.y * i / 6.0), Vector2(size.x, size.y * i / 6.0), Color(1, 1, 1, 0.05), 1.0)
	# lane hints (inside the hexagon at z=+-14, not full width)
	for z in [-19.0, 19.0]:
		draw_line(_map(Vector2(-30, z)), _map(Vector2(30, z)),
			Color(1, 1, 1, 0.10), 5.0)
	# warehouse block (Child M reference rectangle 19x11) + spawn strips
	draw_rect(Rect2(_map(Vector2(-12.06, -10.73)),
		_map(Vector2(12.06, 10.73)) - _map(Vector2(-12.06, -10.73))),
		Color(1, 1, 1, 0.18))
	# indoor containers + centre LMG dot + 4 door gaps
	_draw_rot_rect(Vector2(1.62, 2.76), Vector2(2.60, 7.90), 1.239,
		Color(1, 1, 1, 0.30))
	_draw_rot_rect(Vector2(-1.62, -2.76), Vector2(2.60, 7.90), 1.239,
		Color(1, 1, 1, 0.30))
	draw_circle(_map(Vector2.ZERO), 2.6, Color(0.98, 0.80, 0.25, 0.9))
	for d in DOORS:
		var dp := _map(d)
		draw_rect(Rect2(dp - Vector2(2.2, 2.2), Vector2(4.4, 4.4)),
			Color(0.06, 0.09, 0.11, 0.9))
	# spawn buildings (GLB shells, east half longer)
	draw_rect(Rect2(_map(Vector2(-50.12, -19.13)),
		_map(Vector2(-38.64, 9.35)) - _map(Vector2(-50.12, -19.13))),
		Color(0.25, 0.55, 1.0, 0.30))
	draw_rect(Rect2(_map(Vector2(42.63, -12.50)),
		_map(Vector2(54.11, 15.98)) - _map(Vector2(42.63, -12.50))),
		Color(1.0, 0.35, 0.30, 0.30))
	# Child AS: icon polys size-keyed cache se (placement exact)
	if _icon_size != size:
		_icon_size = size
		_icon_cache = []
		for icon in ICONS:
			_icon_cache.append(_rot_rect_pts(icon[0], icon[1],
				float(icon[2])))
	for i in range(ICONS.size()):
		draw_colored_polygon(_icon_cache[i], ICONS[i][3])
	# enemy gunfire dots (recent shots, fading) — like the compass markers
	if match_ref != null and match_ref.local_player != null:
		var now := Time.get_ticks_msec() / 1000.0
		for pl in match_ref.players:
			if pl.team == match_ref.local_team or not pl.alive:
				continue
			var shot_at: float = pl._last_shot_at  # BO perf: string get() har draw tha
			var key: int = pl.get_instance_id()
			if shot_at > float(_shot_seen.get(key, -99.0)):
				_shot_seen[key] = shot_at
				if now - shot_at < 0.25:
					# Child AO: auto-fire har shot par naya dot jodta tha
					# (4 enemy x ~14 = 56 dots/draw). Qareebi taaza dot
					# refresh karo, cap 24 -- read waisa hi.
					var spos := Vector2(pl.global_position.x, pl.global_position.z)
					var merged := false
					for d in _shot_dots:
						if now - float(d["at"]) < 0.35 \
								and (d["pos"] as Vector2).distance_to(spos) < 2.5:
							d["pos"] = spos
							d["at"] = now
							merged = true
							break
					if not merged:
						_shot_dots.append({"pos": spos, "at": now})
						while _shot_dots.size() > 24:
							_shot_dots.pop_front()
		for i in range(_shot_dots.size() - 1, -1, -1):
			# Child Y: age wall-clock se (pehle har _draw par frame delta
			# jama hota tha; redraw throttle ho to age galat ho jata)
			var age := now - float(_shot_dots[i].get("at", now))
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
	return Vector2((world.x + 52.0) / 108.0 * size.x, (world.y + 38.0) / 76.0 * size.y)

const CORNERS := [Vector2(-0.5, -0.5), Vector2(0.5, -0.5),
	Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]

func _rot_rect_pts(centre: Vector2, dims: Vector2,
		rot: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for c in CORNERS:
		var local := Vector2(c.x * dims.x, c.y * dims.y).rotated(rot)
		pts.append(_map(centre + local))
	return pts

func _draw_rot_rect(centre: Vector2, dims: Vector2, rot: float,
		col: Color) -> void:
	draw_colored_polygon(_rot_rect_pts(centre, dims, rot), col)
