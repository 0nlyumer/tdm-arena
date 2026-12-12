extends RefCounted
# Shared HUD layout data: element definitions + presets.
# Used by hud.gd (apply), hud_editor.gd (drag/resize/opacity) and game_state.gd
# (persistence). A saved layout entry is {x, y, s, o}:
#   x, y = element CENTRE as a fraction of the screen (0..1)
#   s    = size multiplier over the element's base w/h (px at 720p)
#   o    = opacity 0..1
# Missing entries fall back to the classic defaults below, so old saves and
# partially-customised slots always produce a complete layout.

const ELEMENTS := {
	"joystick":  {"label": "JOYSTICK", "x": 0.110, "y": 0.800, "w": 220.0, "h": 220.0},
	"sprint":    {"label": "SPRINT",   "x": 0.120, "y": 0.500, "w": 92.0,  "h": 62.0},
	"fire":      {"label": "FIRE",     "x": 0.885, "y": 0.680, "w": 128.0, "h": 128.0},
	"fire_left": {"label": "FIRE L",   "x": 0.085, "y": 0.300, "w": 104.0, "h": 104.0},
	"ads":       {"label": "ADS",      "x": 0.795, "y": 0.470, "w": 84.0,  "h": 84.0},
	"peek_l":    {"label": "◀ PEEK",   "x": 0.735, "y": 0.335, "w": 62.0,  "h": 62.0},
	"peek_r":    {"label": "PEEK ▶",   "x": 0.825, "y": 0.335, "w": 62.0,  "h": 62.0},
	"jump":      {"label": "JUMP",     "x": 0.955, "y": 0.460, "w": 76.0,  "h": 76.0},
	"slide":     {"label": "SLIDE",    "x": 0.955, "y": 0.325, "w": 68.0,  "h": 68.0},
	"crouch":    {"label": "CROUCH",   "x": 0.955, "y": 0.600, "w": 76.0,  "h": 76.0},
	"prone":     {"label": "PRONE",    "x": 0.955, "y": 0.740, "w": 76.0,  "h": 76.0},
	"reload":    {"label": "RELOAD",   "x": 0.685, "y": 0.795, "w": 88.0,  "h": 88.0},
	"killfeed":  {"label": "KILL FEED", "x": 0.500, "y": 0.229, "w": 470.0, "h": 140.0},
	"grenade":   {"label": "GRENADE",  "x": 0.685, "y": 0.665, "w": 92.0,  "h": 72.0},
	"health":    {"label": "HEALTH",   "x": 0.500, "y": 0.862, "w": 400.0, "h": 66.0},
	"weapons":   {"label": "WEAPONS",  "x": 0.501, "y": 0.963, "w": 560.0, "h": 48.0},
	"minimap":   {"label": "MINIMAP",  "x": 0.925, "y": 0.089, "w": 160.0, "h": 100.0},
	"backpack":  {"label": "BAG",   "x": 0.045, "y": 0.600, "w": 64.0,  "h": 64.0},
	"gear":      {"label": "⚙",        "x": 0.955, "y": 0.205, "w": 56.0,  "h": 56.0},
	"emote":     {"label": "EMOTE",  "x": 0.862, "y": 0.215, "w": 56.0,  "h": 56.0},
}
# Draw order in the editor (big/background-ish first).
const ORDER := ["joystick", "sprint", "fire", "fire_left", "ads", "peek_l", "peek_r",
	"jump", "slide", "crouch", "prone", "reload", "grenade", "health", "weapons", "minimap", "backpack", "gear", "emote", "killfeed"]

const DEFAULT_OPACITY := 0.85

# Presets are partial overrides merged over the classic defaults.
# "left_fire" is applied to settings when the preset is chosen.
const PRESETS := {
	"classic": {"left_fire": false, "overrides": {}},
	"arena": {"left_fire": true, "overrides": {
		"fire": {"x": 0.870, "y": 0.700, "s": 1.15},
		"fire_left": {"x": 0.085, "y": 0.260, "s": 1.0},
		"ads": {"x": 0.780, "y": 0.500, "s": 1.10},
		"peek_l": {"x": 0.420, "y": 0.400, "s": 1.05},
		"peek_r": {"x": 0.580, "y": 0.400, "s": 1.05},
		"jump": {"x": 0.950, "y": 0.420},
		"crouch": {"x": 0.950, "y": 0.570},
		"prone": {"x": 0.950, "y": 0.720},
		"reload": {"x": 0.660, "y": 0.820},
		"grenade": {"x": 0.660, "y": 0.680},
		"joystick": {"x": 0.110, "y": 0.790, "s": 1.05},
		"sprint": {"x": 0.110, "y": 0.520},
	}},
	"claw": {"left_fire": true, "overrides": {
		"fire_left": {"x": 0.090, "y": 0.160, "s": 1.35, "o": 0.90},
		"fire": {"x": 0.900, "y": 0.720, "s": 0.60, "o": 0.40},
		"ads": {"x": 0.880, "y": 0.300, "s": 1.05},
		"peek_l": {"x": 0.795, "y": 0.155, "s": 1.0},
		"peek_r": {"x": 0.885, "y": 0.155, "s": 1.0},
		"jump": {"x": 0.955, "y": 0.480},
		"crouch": {"x": 0.955, "y": 0.620},
		"prone": {"x": 0.955, "y": 0.760},
		"reload": {"x": 0.700, "y": 0.840},
		"grenade": {"x": 0.700, "y": 0.700},
		"sprint": {"x": 0.120, "y": 0.480},
		"joystick": {"x": 0.110, "y": 0.800},
	}},
}

static func default_entry(id: String) -> Dictionary:
	var d: Dictionary = ELEMENTS[id]
	return {"x": float(d["x"]), "y": float(d["y"]), "s": 1.0, "o": DEFAULT_OPACITY}

# Full layout for a saved slot dict (id -> partial/full entry). Always returns
# every element with clamped, float-typed values (JSON loads numbers as float).
static func merge(saved: Dictionary) -> Dictionary:
	var out := {}
	for id in ORDER:
		var e := default_entry(id)
		var s = saved.get(id, {})
		if s is Dictionary:
			for k in ["x", "y", "s", "o"]:
				if s.has(k):
					e[k] = float(s[k])
		e["x"] = clampf(e["x"], 0.01, 0.99)
		e["y"] = clampf(e["y"], 0.01, 0.99)
		e["s"] = clampf(e["s"], 0.45, 1.9)
		e["o"] = clampf(e["o"], 0.10, 1.0)
		out[id] = e
	return out

# Slot dict (overrides only) for a preset name.
static func preset_overrides(preset: String) -> Dictionary:
	var p: Dictionary = PRESETS.get(preset, PRESETS["classic"])
	return (p["overrides"] as Dictionary).duplicate(true)
