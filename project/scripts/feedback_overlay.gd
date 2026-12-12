class_name FeedbackOverlay
extends CanvasLayer
# Combat feedback layer (gameplay-owned; hud.gd untouched):
#   hitmarker (white = hit, gold+large = headshot, red = kill)
#   kill-confirm banner, damage-direction arc, low-health vignette pulse.
# Match drives it: show_hit(), show_damage(angle), set_health_frac(), show_kill().

var _hit_t := 0.0
var _hit_headshot := false
var _hit_kill := false
var _dmg_t := 0.0
var _dmg_angle := 0.0  # radians, 0 = attacker ahead, + = to the right
var _health_frac := 1.0
var _kill_t := 0.0
var _kill_text := ""
var _stun_t := 0.0      # stun white-out remaining (v4.0)
var _stun_total := 0.0
var _draw: Control

func _ready() -> void:
    layer = 8  # above HUD
    _draw = Control.new()
    _draw.set_anchors_preset(Control.PRESET_FULL_RECT)
    _draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _draw.draw.connect(_on_draw)
    add_child(_draw)

func show_hit(headshot: bool, kill: bool) -> void:
    _hit_t = 0.42  # AY: hitmarker dair tak (v4.8 0.34 tha)
    _hit_headshot = headshot
    _hit_kill = kill
    _draw.queue_redraw()

## Stun grenade white-out: full white at impact, holds, then fades
## with a bright vignette tail. Match calls this for the local player.
func show_stun(duration: float) -> void:
    _stun_total = maxf(duration, 0.1)
    _stun_t = _stun_total
    _draw.queue_redraw()

func stun_frac() -> float:
    return clampf(_stun_t / maxf(_stun_total, 0.001), 0.0, 1.0) \
        if _stun_t > 0.0 else 0.0

func show_kill(text: String) -> void:
    _kill_text = text
    _kill_t = 1.6
    _draw.queue_redraw()

## angle: direction of the attacker relative to where the player faces.
func show_damage(angle: float) -> void:
    _dmg_angle = angle
    _dmg_t = 1.15  # AY point 7: damage indication dair tak
    _draw.queue_redraw()

func set_health_frac(f: float) -> void:
    var prev := _health_frac
    _health_frac = clampf(f, 0.0, 1.0)
    # v1.7: crossing the vignette threshold must redraw, else regen/heal
    # back above 35 HP left stale red edges until the next hit event
    if (prev < 0.35) != (_health_frac < 0.35) and _draw:
        _draw.queue_redraw()

func _process(delta: float) -> void:
    var dirty := false
    if _hit_t > 0.0: _hit_t -= delta; dirty = true
    if _dmg_t > 0.0: _dmg_t -= delta; dirty = true
    if _kill_t > 0.0: _kill_t -= delta; dirty = true
    if _stun_t > 0.0: _stun_t -= delta; dirty = true
    if _health_frac < 0.35: dirty = true  # vignette pulse
    if dirty:
        _draw.queue_redraw()

func _on_draw() -> void:
    var size := _draw.size
    if size.x < 10.0:
        return
    var centre := size * 0.5
    # stun white-out (v4.0): opaque white first ~45%, then fade out
    if _stun_t > 0.0:
        var f := stun_frac()
        var a := 1.0 if f > 0.55 else clampf(f / 0.55, 0.0, 1.0)
        _draw.draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, a))
        if a < 1.0:  # bright edge tail while vision returns
            for i in range(6):
                var inset := float(i) * 16.0
                _draw.draw_rect(Rect2(inset, inset,
                    size.x - inset * 2, size.y - inset * 2),
                    Color(1, 1, 0.96, a * 0.35 * (1.0 - float(i) / 6.0)),
                    false, 24.0)
    # low-health vignette: stacked translucent red edge bands, pulsing
    if _health_frac < 0.35:
        var strength := (0.35 - _health_frac) / 0.35
        var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 180.0)
        for i in range(9):  # v1.7: 9 thin bands, no visible steps
            var inset := float(i) * 13.0
            # v1.7: was 0.16 (near-invisible in shots, outer alpha ~0.05
            # at 18 HP); PUBG-strength edge, still fades in from 35 HP
            var a := minf(0.62, strength * pulse * 1.4 * pow(1.0 - float(i) / 9.0, 1.6))
            _draw.draw_rect(Rect2(inset, inset, size.x - inset * 2, size.y - inset * 2),
                Color(0.85, 0.08, 0.05, a), false, 20.0)
    # damage direction arc around the crosshair + AY edge flash:
    # har hit par kinaron par surkh jhalak (sirf low-HP par nahi),
    # taake apna damage foran parha jaye.
    if _dmg_t > 0.0:
        var alpha := clampf(_dmg_t / 0.55, 0.0, 1.0)  # hold, then fade
        for i in range(5):
            var inset := float(i) * 15.0
            _draw.draw_rect(Rect2(inset, inset,
                size.x - inset * 2, size.y - inset * 2),
                Color(0.85, 0.08, 0.05,
                    alpha * 0.42 * (1.0 - float(i) / 5.0)), false, 22.0)
        var r := minf(size.x, size.y) * 0.17
        # screen angle: ahead = up, right = right
        var mid := -PI / 2.0 + _dmg_angle
        _draw.draw_arc(centre, r, mid - 0.62, mid + 0.62, 24,
            Color(0.95, 0.20, 0.12, alpha), 11.0, true)
    # hitmarker: 4 diagonal ticks; headshot gold+bigger, kill red
    if _hit_t > 0.0:
        var alpha := clampf(_hit_t / 0.16, 0.0, 1.0)  # full until 0.16 left
        var col := Color(1, 1, 1, alpha)
        var gap := 12.0
        var len := 18.0
        var width := 4.0
        if _hit_headshot:
            col = Color(1.0, 0.78, 0.20, alpha)
            gap = 12.0; len = 16.0; width = 3.5
        if _hit_kill:
            col = Color(1.0, 0.22, 0.15, alpha)
            gap = 13.0; len = 17.0; width = 4.0
        for sx in [-1.0, 1.0]:
            for sy in [-1.0, 1.0]:
                var dir := Vector2(sx, sy).normalized()
                _draw.draw_line(centre + dir * gap, centre + dir * (gap + len), col, width, true)
    # kill confirm banner under the crosshair
    if _kill_t > 0.0 and _kill_text != "":
        var alpha := clampf(_kill_t / 0.5, 0.0, 1.0)
        var font := ThemeDB.fallback_font
        var fs := 26
        var tw := font.get_string_size(_kill_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
        var pos := centre + Vector2(-tw * 0.5, minf(size.y, size.x) * 0.14)
        _draw.draw_string(font, pos + Vector2(1.5, 1.5), _kill_text,
            HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, alpha * 0.8))
        _draw.draw_string(font, pos, _kill_text,
            HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.85, 0.35, alpha))
