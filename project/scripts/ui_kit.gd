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
