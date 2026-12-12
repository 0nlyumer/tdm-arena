extends Node
# Autoload "GS": settings, profile, friends, HUD layouts, input actions,
# save/load, UI click sound.
#
# Save file: user://depot_yard_save.json
#   {save_version, settings{...}, profile{...}, friends[{name,note}]}
# HUD layouts live in settings.hud_layouts = {"1": {id:{x,y,s,o}}, "2": {}, "3": {}}
# and settings.hud_layout_slot (1..3) picks the active one. See ui_layout.gd.

const UiLayout := preload("res://scripts/ui_layout.gd")

var settings := {
	"sensitivity": 1.0,        # legacy, kept for old saves
	"ads_sensitivity": 0.6,    # legacy, kept for old saves
	"graphics_tier": "Balanced",
	"fps_cap": 60,
	"left_fire": false,
	"ads_mode": "tap",         # tap | hold
	"music_volume": 0.7,
	"sfx_volume": 0.9,
	"master_volume": 1.0,
	"ui_volume": 0.8,
	"sens_tpp": 1.25,
	"sens_reddot": 0.55,
	"sens_2x": 0.45,
	"sens_4x": 0.35,
	"sens_8x": 0.25,
	"gyro_mode": "off",        # off | scope | always
	"gyro_sens": 3.0,
	"aim_assist": true,
	"peek_fire": false,        # holding peek also fires (hud.gd)
	"fpp": false,
	"fov": 72.0,
	"layout_preset": "classic",  # classic | arena | claw
	"button_opacity": 0.85,    # bulk-set into layout entries from Controls tab
	"button_scale": 1.0,       # global multiplier over per-element size
	"hud_layout_slot": 1,
	"hud_layouts": {"1": {}, "2": {}, "3": {}},
	"shadows": true,
	"aa": "Auto",  # Auto = tier decides (old default MSAA2 capped Ultra HD)
	"brightness": 1.0,
	"style": "Realistic",
	"crosshair_color": "green",
	"crosshair_size": 1.0,
	"crosshair_style": "cross",  # cross | dot | circle | cross_dot
	"crosshair_opacity": 0.95,
	"crosshair_thickness": 1.0,
	"show_fps": true,
	# v0.7.0 settings completeness (all persisted; consumers noted)
	"language": "en",          # en | ur — settings labels (lobby.gd)
	"damage_numbers": false,   # match.gd floating damage (was pause-only)
	"hitmarker": true,         # match.gd/hud.gd hit ticks (v1.8 toggle)
	"gyro_invert_x": false,    # match.gd _gyro_rates sign flips (v1.8)
	"gyro_invert_y": false,
	"bot_difficulty": "normal",  # easy | normal | hard (match.gd)
	"left_fire_always": true,  # false = left fire hides while ADS (hud.gd)
	"peek_mode": "hold",       # hold | tap toggle (hud.gd)
	"camera_height": 0.0,      # -0.3..0.5 m offset (player.gd _update_camera)
	"sprint_sensitivity": 1.0, # joystick forward scale -> sprint (hud.gd)
	"joystick_deadzone": 0.12, # hud.gd remap over joystick.gd base 0.12
	"render_scale": "Auto",    # Auto (tier) | 70% | 85% | 100%
	"music_mute": false,
	"sfx_mute": false,
	"ui_mute": false,
	# Pick-Up tab (v0.8.0 live in match.gd): auto_pickup + pickup_style
	# (auto = walk-over, tap = prompt/F) + pickup_range gate the local
	# human; pickup_auto_equip switches to a picked LMG;
	# auto_equip_attachments equips the LMG's fitted set on pickup.
	"auto_pickup": true,
	"pickup_auto_equip": true,
	"pickup_style": "auto",    # auto | tap
	"auto_equip_attachments": true,
	"pickup_range": 2.0,
	# v3.3 first-launch defaults made explicit (were .get() fallbacks
	# scattered across hud/match/lobby): PUBG halves on, tutorial
	# overlay shows once on a fresh install.
	"look_mode": "pubg_halves",  # pubg_halves | classic
	"hide_own_helmet": false,  # v4.0 own character helmet hide; enemy hamesha show
	# v4.1 lobby display toggles (Omer): weapon/helmet/vest-backpack
	# show ya na; teeno off = simple character.
	"show_lobby_weapon": true,
	"show_lobby_helmet": true,
	"show_lobby_vest_bag": true,
	"tutorial_seen": false,
}
var profile := {
	"name": "Omer",
	"id": "DY-1001",
	"level": 12,
	"xp": 0,  # v2.2: real XP toward next level (was a fake lobby formula)
	"matches": 0,
	"wins": 0,
	"kills": 0,
	"deaths": 0,
	"headshots": 0,
	# v0.7.0 career depth; v0.8.0 match.gd _end_match accumulates these
	# (assists/damage/shots) so profile accuracy/avg damage are real.
	"assists": 0,
	"damage_total": 0,
	"shots_fired": 0,
	"shots_hit": 0,
	"attachments": {},  # {weapon_id: {slot: option_id}} armory; live in-match v0.8.0
	"coins": 12500,
	"gems": 340,
	"outfit": "teal",
	"history": [],             # [{result, score, kills, deaths}] newest first
	"account_mode": "guest",   # guest | google (set by login UI / Account hook)
	# Inventory: equipped item id per category + owned item ids (see
	# inventory_data.gd for the catalog). Empty owned = defaults granted.
	"inventory": {"equipped": {}, "owned": []},
	# Weapon skins: equipped finish per gun + owned per-gun item ids
	# (weapon_skins.gd catalog; legacy global skins migrate in).
	"weapon_skins": {"equipped": {}, "owned": [], "migrated": false},
	# v4.1 loadout: max 4 primary + pistol + melee (lobby armory select)
	"loadout": {"primaries": ["viper", "bear", "falcon", "wasp"],
		"pistol": "pistol", "melee": "pan"},
}
var friends: Array = []  # [{name, note}]
var match_target_score := 40
var pending_mode := "bots"  # bots | lan_host | lan_client

const SAVE_PATH := "user://depot_yard_save.json"
const SAVE_VERSION := 2

# Outfit colours (lobby preview tint; player.gd may read outfit_color() too).
const OUTFITS := {
	"teal": Color(0.38, 0.44, 0.32),
	"orange": Color(0.55, 0.42, 0.28),
	"crimson": Color(0.48, 0.30, 0.26),
	"sand": Color(0.62, 0.55, 0.40),
	"violet": Color(0.36, 0.38, 0.42),
	"charcoal": Color(0.28, 0.30, 0.32),
}

var _ui_player: AudioStreamPlayer
var _ui_stream: AudioStreamWAV

func _ready() -> void:
	_setup_input()
	load_save()
	apply_graphics()
	apply_audio()
	_setup_ui_sound()

# ---------------------------------------------------------------- audio ----
func apply_audio() -> void:
	for bus_name in ["Music", "SFX", "UI"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, float(settings["master_volume"]))))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(0.001, float(settings["music_volume"]))))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(maxf(0.001, float(settings["sfx_volume"]))))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("UI"), linear_to_db(maxf(0.001, float(settings.get("ui_volume", 0.8)))))
	# Per-channel mutes (Audio tab) — live on the buses.
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), bool(settings.get("music_mute", false)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), bool(settings.get("sfx_mute", false)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("UI"), bool(settings.get("ui_mute", false)))

# Short synthesised UI click (original). If an audio module later provides its
# own sounds it can replace this stream; callers only use play_ui_click().
func _setup_ui_sound() -> void:
	var rate := 22050
	var frames := int(rate * 0.055)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / rate
		var env := exp(-t * 90.0)
		var v := int(clampf(sin(TAU * 1350.0 * t) * env, -1.0, 1.0) * 9000.0)
		data.encode_s16(i * 2, v)
	_ui_stream = AudioStreamWAV.new()
	_ui_stream.format = AudioStreamWAV.FORMAT_16_BITS
	_ui_stream.mix_rate = rate
	_ui_stream.data = data
	_ui_player = AudioStreamPlayer.new()
	_ui_player.stream = _ui_stream
	_ui_player.bus = "UI"
	add_child(_ui_player)

func play_ui_click() -> void:
	if _ui_player and float(settings.get("ui_volume", 0.8)) > 0.01:
		_ui_player.pitch_scale = randf_range(0.96, 1.05)
		_ui_player.play()

# ---------------------------------------------------------------- input ----
func _setup_input() -> void:
	var defs := {
		"move_forward": [KEY_W], "move_back": [KEY_S], "move_left": [KEY_A], "move_right": [KEY_D],
		"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "crouch": [KEY_C, KEY_CTRL], "prone": [KEY_Z],
		"reload": [KEY_R], "peek_left": [KEY_Q], "peek_right": [KEY_E],
		"weapon_1": [KEY_1], "weapon_2": [KEY_2], "weapon_3": [KEY_3], "weapon_4": [KEY_4], "weapon_5": [KEY_5], "weapon_6": [KEY_6], "weapon_7": [KEY_7], "grenade": [KEY_G],
		"interact": [KEY_F], "scoreboard": [KEY_TAB],
	}
	for action in defs:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for k in defs[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)

# ----------------------------------------------------------------- save ----
func load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			var data = JSON.parse_string(f.get_as_text())
			if data is Dictionary:
				if data.get("settings") is Dictionary:
					settings.merge(data["settings"], true)
				if data.get("profile") is Dictionary:
					profile.merge(data["profile"], true)
				if data.get("friends") is Array:
					friends = data["friends"]
	_coerce_types()

# JSON turns every number into a float; restore ints so OptionButtons,
# array lookups and "%d" formatting behave after a reload.
func _coerce_types() -> void:
	settings["fps_cap"] = int(settings.get("fps_cap", 60))
	settings["hud_layout_slot"] = clampi(int(settings.get("hud_layout_slot", 1)), 1, 3)
	if not (settings.get("hud_layouts") is Dictionary):
		settings["hud_layouts"] = {"1": {}, "2": {}, "3": {}}
	for slot in ["1", "2", "3"]:
		if not (settings["hud_layouts"].get(slot) is Dictionary):
			settings["hud_layouts"][slot] = {}
	for k in ["level", "xp", "matches", "wins", "kills", "deaths", "headshots", "coins", "gems",
			"assists", "damage_total", "shots_fired", "shots_hit"]:
		profile[k] = int(profile.get(k, 0))
	if not (profile.get("attachments") is Dictionary):
		profile["attachments"] = {}
	if not (profile.get("history") is Array):
		profile["history"] = []
	if not (profile.get("inventory") is Dictionary):
		profile["inventory"] = {"equipped": {}, "owned": []}
	if not (profile["inventory"].get("equipped") is Dictionary):
		profile["inventory"]["equipped"] = {}
	if not (profile["inventory"].get("owned") is Array):
		profile["inventory"]["owned"] = []
	if not (profile.get("weapon_skins") is Dictionary):
		profile["weapon_skins"] = {"equipped": {}, "owned": [], "migrated": false}
	if not (profile["weapon_skins"].get("equipped") is Dictionary):
		profile["weapon_skins"]["equipped"] = {}
	if not (profile["weapon_skins"].get("owned") is Array):
		profile["weapon_skins"]["owned"] = []
	var clean_friends: Array = []
	for fr in friends:
		if fr is Dictionary and String(fr.get("name", "")).strip_edges() != "":
			clean_friends.append({"name": String(fr["name"]), "note": String(fr.get("note", ""))})
	friends = clean_friends

func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"save_version": SAVE_VERSION,
			"settings": settings, "profile": profile, "friends": friends}))

# -------------------------------------------------------------- friends ----
func add_friend(fname: String) -> bool:
	fname = fname.strip_edges()
	if fname == "":
		return false
	for fr in friends:
		if String(fr.get("name", "")).to_lower() == fname.to_lower():
			return false
	friends.append({"name": fname, "note": ""})
	save()
	return true

func remove_friend(fname: String) -> bool:
	for i in range(friends.size()):
		if String(friends[i].get("name", "")).to_lower() == fname.strip_edges().to_lower():
			friends.remove_at(i)
			save()
			return true
	return false

# ----------------------------------------------------------- HUD layout ----
func active_layout_slot() -> int:
	return clampi(int(settings.get("hud_layout_slot", 1)), 1, 3)

func set_active_layout_slot(slot: int) -> void:
	settings["hud_layout_slot"] = clampi(slot, 1, 3)
	save()

# Complete layout (every element, clamped) for a slot; -1 = active slot.
func hud_layout(slot := -1) -> Dictionary:
	if slot < 0:
		slot = active_layout_slot()
	var saved: Dictionary = settings["hud_layouts"].get(str(clampi(slot, 1, 3)), {})
	return UiLayout.merge(saved)

func save_hud_layout(slot: int, layout: Dictionary) -> void:
	settings["hud_layouts"][str(clampi(slot, 1, 3))] = layout.duplicate(true)
	save()

func reset_hud_layout(slot: int) -> void:
	settings["hud_layouts"][str(clampi(slot, 1, 3))] = {}
	save()

# Choosing a preset writes its overrides into the ACTIVE slot (the slot stays
# freely editable afterwards) and applies its left-fire choice.
func apply_layout_preset(preset: String) -> void:
	settings["layout_preset"] = preset
	var p: Dictionary = UiLayout.PRESETS.get(preset, UiLayout.PRESETS["classic"])
	settings["left_fire"] = bool(p["left_fire"])
	settings["hud_layouts"][str(active_layout_slot())] = UiLayout.preset_overrides(preset)
	save()

# Bulk opacity from the Controls tab: set every element in the active slot.
func set_all_button_opacity(opacity: float) -> void:
	settings["button_opacity"] = opacity
	var layout := hud_layout()
	for id in layout:
		layout[id]["o"] = opacity
	save_hud_layout(active_layout_slot(), layout)

# ------------------------------------------------------------ level / XP ----
# XP needed to leave `level` (default: current). Lobby header + profile
# read xp_progress(); match end should call add_xp() (hook: coordinator).
func xp_needed(level := -1) -> int:
	if level < 0:
		level = int(profile.get("level", 1))
	return 400 + maxi(level, 1) * 100

func xp_progress() -> Dictionary:
	var needed := xp_needed()
	var xp := clampi(int(profile.get("xp", 0)), 0, needed)
	return {"xp": xp, "needed": needed, "frac": float(xp) / float(maxi(needed, 1))}

# Adds XP, levelling up (possibly several times). Returns levels gained.
func add_xp(amount: int) -> int:
	var gained := 0
	profile["xp"] = maxi(0, int(profile.get("xp", 0)) + amount)
	# v4.5 hang audit: bounded -- a corrupt huge xp must not spin here
	while int(profile["xp"]) >= xp_needed() and gained < 1000:
		profile["xp"] = int(profile["xp"]) - xp_needed()
		profile["level"] = int(profile.get("level", 1)) + 1
		gained += 1
	if int(profile["xp"]) >= xp_needed():
		profile["xp"] = xp_needed() - 1
	save()
	return gained

# --------------------------------------------------------------- outfit ----
func outfit_color() -> Color:
	return OUTFITS.get(String(profile.get("outfit", "teal")), OUTFITS["teal"])

func set_outfit(name: String) -> void:
	if OUTFITS.has(name):
		profile["outfit"] = name
		save()

# ------------------------------------------------------------ inventory ----
const InventoryData := preload("res://scripts/inventory_data.gd")

func inventory_owned() -> Array:
	var owned: Array = profile["inventory"]["owned"]
	if owned.is_empty():
		owned = InventoryData.default_owned()
		profile["inventory"]["owned"] = owned
	return owned

func inventory_equipped(category: String) -> String:
	var eq: Dictionary = profile["inventory"]["equipped"]
	return String(eq.get(category, InventoryData.default_equipped(category)))

func equip_item(item_id: String) -> bool:
	var item := InventoryData.get_item(item_id)
	if item.is_empty():
		return false
	if item.has("weapon"):  # per-gun skin: equipped per gun, not global
		return equip_weapon_skin(String(item["weapon"]),
			String(item["finish"]))
	if not inventory_owned().has(item_id):
		return false
	profile["inventory"]["equipped"][String(item["category"])] = item_id
	if String(item["category"]) == "outfit" and item.has("outfit"):
		profile["outfit"] = String(item["outfit"])  # keep outfit_color() in sync
	save()
	return true

func unequip_category(category: String) -> void:
	profile["inventory"]["equipped"].erase(category)
	save()

# Buy with coins; returns "" on success or a reason string.
func buy_item(item_id: String) -> String:
	var item := InventoryData.get_item(item_id)
	if item.is_empty():
		return "ITEM NAHI MILA"
	if inventory_owned().has(item_id):
		return "ALREADY OWNED"
	var price := int(item.get("price", 0))
	if int(profile["coins"]) < price:
		return "COINS KAM · ⬢ " + str(price)
	profile["coins"] = int(profile["coins"]) - price
	inventory_owned().append(item_id)
	save()
	return ""

# --------------------------------------------------------- weapon skins ----
# Per-gun finishes (weapon_skins.gd): equipped finish per gun, owned
# per-gun item ids in profile.weapon_skins + the shared inventory owned
# list (buy_item appends there). Free finishes are always owned. Legacy
# global skins (skin_desert/jungle/royal/gold) migrate once: an owned
# legacy finish is granted on all 8 guns, the equipped one applies to
# all 8, so nobody loses a purchase.
func _weapon_skins() -> Dictionary:
	if not (profile.get("weapon_skins") is Dictionary):
		profile["weapon_skins"] = {"equipped": {}, "owned": [], "migrated": false}
	var ws: Dictionary = profile["weapon_skins"]
	if not (ws.get("equipped") is Dictionary):
		ws["equipped"] = {}
	if not (ws.get("owned") is Array):
		ws["owned"] = []
	if not bool(ws.get("migrated", false)):
		ws["migrated"] = true
		var legacy_owned := inventory_owned()
		for legacy_id in WeaponSkins.LEGACY_FINISH:
			if legacy_owned.has(legacy_id):
				var fin := String(WeaponSkins.LEGACY_FINISH[legacy_id])
				for gun in WeaponSkins.GUNS:
					var iid := WeaponSkins.item_id(gun, fin)
					if not ws["owned"].has(iid):
						ws["owned"].append(iid)
		var eq_fin := String(WeaponSkins.LEGACY_FINISH.get(
			inventory_equipped("gun_skin"), "factory"))
		for gun in WeaponSkins.GUNS:
			if not ws["equipped"].has(gun):
				ws["equipped"][gun] = eq_fin
	return ws

func weapon_skin_equipped(weapon_id: String) -> String:
	var fin := String(_weapon_skins()["equipped"].get(weapon_id, "factory"))
	return fin if WeaponSkins.FINISHES.has(fin) else "factory"

func weapon_skin_owned(weapon_id: String, finish: String) -> bool:
	if int(WeaponSkins.finish_data(finish)["price"]) == 0:
		return true
	var iid := WeaponSkins.item_id(weapon_id, finish)
	return _weapon_skins()["owned"].has(iid) or inventory_owned().has(iid)

func equip_weapon_skin(weapon_id: String, finish: String) -> bool:
	if weapon_id not in WeaponSkins.GUNS \
			or not WeaponSkins.FINISHES.has(finish) \
			or not weapon_skin_owned(weapon_id, finish):
		return false
	_weapon_skins()["equipped"][weapon_id] = finish
	# keep the legacy global slot in sync: character-preview gun tint
	profile["inventory"]["equipped"]["gun_skin"] = \
		String(WeaponSkins.finish_data(finish)["legacy"])
	save()
	return true

func unequip_weapon_skin(weapon_id: String) -> void:
	equip_weapon_skin(weapon_id, "factory")

## Equipped grenade item (type + finish); default frag.
func grenade_equipped() -> Dictionary:
	var item := InventoryData.get_item(inventory_equipped("grenade"))
	return item if not item.is_empty() else InventoryData.get_item("gren_frag")

# ---------------------------------------------------------- attachments ----
# Armory attachment choices per gun. v0.8.0 LIVE in-match: player.gd
# builds the selection per equipped gun and Weapons.attachment_effects()
# turns it into mag size / scope zoom / recoil / suppressor / laser
# behaviour + attach_* mesh visibility.
# ------------------------------------------------------------- loadout ----
func loadout_data() -> Dictionary:
	if not (profile.get("loadout") is Dictionary):
		profile["loadout"] = {"primaries": ["viper", "bear", "falcon", "wasp"],
			"pistol": "pistol", "melee": "pan"}
	var lo: Dictionary = profile["loadout"]
	var prims: Array = []
	for id in lo.get("primaries", []):
		if String(id) in Weapons.PRIMARY_IDS and String(id) not in prims:
			prims.append(String(id))
	if prims.is_empty():
		prims = ["viper"]
	lo["primaries"] = prims.slice(0, Weapons.LOADOUT_MAX_PRIMARY)
	if String(lo.get("pistol", "")) not in Weapons.PISTOL_IDS:
		lo["pistol"] = "pistol"
	if String(lo.get("melee", "")) not in Weapons.MELEE_IDS:
		lo["melee"] = "pan"
	return lo

func loadout_primaries() -> Array:
	return (loadout_data()["primaries"] as Array).duplicate()

## Toggle a primary in/out of the lobby loadout. Max 4, min 1.
## Returns "" ok, else reason (full / last one).
func toggle_loadout_primary(id: String) -> String:
	if id not in Weapons.PRIMARY_IDS:
		return "primary nahi hai"
	var lo := loadout_data()
	var prims: Array = lo["primaries"]
	if id in prims:
		if prims.size() <= 1:
			return "kam az kam 1 weapon lazmi hai"
		prims.erase(id)
	else:
		if prims.size() >= Weapons.LOADOUT_MAX_PRIMARY:
			return "loadout full — max 4 weapons"
		prims.append(id)
	lo["primaries"] = prims
	save()
	return ""

func set_loadout_sidearm(id: String) -> void:
	var lo := loadout_data()
	if id in Weapons.PISTOL_IDS:
		lo["pistol"] = id
	elif id in Weapons.MELEE_IDS:
		lo["melee"] = id
	save()

func get_attachment(weapon_id: String, slot: String) -> String:
	var per_gun: Dictionary = profile.get("attachments", {}).get(weapon_id, {})
	if per_gun.has(slot):
		var want := String(per_gun[slot])
		# child AR: purani stored ghair-qanooni choice (crossbow
		# compensator, Uzi 8x) default par wapas -- armory/match/
		# preview sab isi darwazay se parhte hain
		if Weapons.DATA.has(weapon_id) and want != "none" \
				and want not in Weapons.attachment_options(weapon_id, slot):
			return String(Weapons.attachment_options(weapon_id, slot)[0])
		return want
	if slot == "laser":
		return "none"  # guns start simple; laser khud lagao (armory)
	return InventoryData.default_attachment(slot)

func set_attachment(weapon_id: String, slot: String, option_id: String) -> void:
	if not (profile.get("attachments") is Dictionary):
		profile["attachments"] = {}
	if not (profile["attachments"].get(weapon_id) is Dictionary):
		profile["attachments"][weapon_id] = {}
	profile["attachments"][weapon_id][slot] = option_id
	save()

# ------------------------------------------------------------- graphics ----
# Tier/AA/FPS/render-scale apply immediately here. shadows / style /
# brightness are polled live by environment_setup.gd during a match
# (apply_settings on change), so they also apply without a restart.
func apply_graphics() -> void:
	var tier := String(settings.get("graphics_tier", "Balanced"))
	Engine.max_fps = int(settings.get("fps_cap", 60))
	# v3.3: mirror environment_setup tier table exactly (Smooth scale
	# 0.65 not 0.7; Balanced tier AA is FXAA). Before, the "Auto" AA
	# branch below forced screen-space AA off, silently killing
	# Balanced FXAA whenever a setting changed mid-match (env poll
	# only re-applies on key change, so it never came back).
	match tier:
		"Smooth":
			get_viewport().scaling_3d_scale = 0.65
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		"Balanced":
			get_viewport().scaling_3d_scale = 0.85
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		"HD":
			get_viewport().scaling_3d_scale = 1.0
			get_viewport().msaa_3d = Viewport.MSAA_2X
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		"HDR":
			get_viewport().scaling_3d_scale = 1.0
			get_viewport().msaa_3d = Viewport.MSAA_4X
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		"Ultra HD":
			get_viewport().scaling_3d_scale = 1.0
			get_viewport().msaa_3d = Viewport.MSAA_8X
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	match String(settings.get("render_scale", "Auto")):
		"70%":
			get_viewport().scaling_3d_scale = 0.7
		"85%":
			get_viewport().scaling_3d_scale = 0.85
		"100%":
			get_viewport().scaling_3d_scale = 1.0
	match String(settings.get("aa", "Auto")):
		"Off":
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		"FXAA":
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		"MSAA2":
			get_viewport().msaa_3d = Viewport.MSAA_2X
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		"MSAA4":
			get_viewport().msaa_3d = Viewport.MSAA_4X
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		"MSAA8":
			get_viewport().msaa_3d = Viewport.MSAA_8X
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		_:  # "Auto" / "" — tier AA above stands (incl. Balanced FXAA)
			pass
