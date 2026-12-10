extends Control
# Minimap placeholder: arena outline + player dots (team colours), north up.

var match_ref: Node = null

func _ready() -> void:
    mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.10, 0.12, 0.72))
    draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.35), false, 1.5)
    # warehouse block
    var wh := Rect2(_map(Vector2(-10, -9)), _map(Vector2(10, 9)) - _map(Vector2(-10, -9)))
    draw_rect(wh, Color(1, 1, 1, 0.18))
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
            draw_circle(pos, 5.0, Color.WHITE)
            draw_circle(pos, 3.5, col)
        else:
            draw_circle(pos, 3.5, col)

func _map(world: Vector2) -> Vector2:
    return Vector2((world.x + 42.0) / 84.0 * size.x, (world.y + 26.0) / 52.0 * size.y)
