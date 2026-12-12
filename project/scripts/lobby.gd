extends CanvasLayer
# Lobby / profile / settings / friends / armory / inventory / offline-room /
# login screens + loading & searching overlays. PUBG-style placement,
# original art & colours (teal/orange identity), Roman-Urdu flavour text.
# Account hook: see ui_kit.gd (defensive; missing Account never crashes).

var main_ref: Node = null
var _screens := {}
var _room_list: VBoxContainer
var _room_status: Label
var _refresh_t := 0.0
var _room_sig := ""
var _online_status: Label
var _online_code_label: Label

# lobby header / preview
var _profile_btn: Button
var _profile_name: Label
var _profile_sub: Label
var _xp_bar: ProgressBar
var _xp_label: Label
var _coins_label: Label
var _gems_label: Label
var _friends_strip: Control
var _mode_map: Label
var _preview: Node3D
# v4.2 dost lobby saath: 2 friend slots (right pehla dost, left doosra)
var _friend_previews: Array = []
var _friend_labels: Array = []
var _friend_sigs: Array = ["", ""]
var _room_chip: Label
var _leave_room_b: Button
var _last_drag_msec := 0
var _mode_idx := 0
var _mode_title: Label
var _mode_sub: Label
var _fpp_chip: Button
var _swatch_row: HBoxContainer
var _daily_btn: Button
var _rank_label: Label
var _inv_loadout: Label

# profile / friends rebuild containers
var _profile_head: VBoxContainer
var _profile_rows: VBoxContainer
var _history_rows: VBoxContainer
var _friends_rows: VBoxContainer
var _account_status_label: Label

# settings sync
var _checks := {}
var _crosshair_preview: Control
var _slot_label: Label

# armory
var _armory_cards := {}
var _armory_gun_root: Node3D
var _armory_detail: VBoxContainer
var _armory_selected := "viper"

# inventory
var _inv_preview: Node3D
var _inv_category := "character"
var _inv_selected := ""
var _inv_grid: GridContainer
var _inv_detail: VBoxContainer
var _inv_coins: Label
var _inv_tabs := {}
var _emote_row: HBoxContainer

# overlays
var _loading: Control
var _loading_bar: ProgressBar
var _loading_status: Label
var _loading_tip: Label
var _loading_mode: Label
var _searching: Control
var _searching_label: Label
var _search_cancelled := false
var _starting := false
var _tutorial: Control

const UiKit := preload("res://scripts/ui_kit.gd")
const HudEditorScript := preload("res://scripts/hud_editor.gd")
const CharacterPreviewScript := preload("res://scripts/character_preview.gd")
const InventoryData := preload("res://scripts/inventory_data.gd")

const ACCENT := UiKit.ACCENT
const TEAL := UiKit.TEAL
const PANEL := UiKit.PANEL
# v3.0 lobby palette (LOBBY-RESEARCH.md): one amber accent, dark panels,
# white/grey text. Fixed colours, no teal/blue/brown fills.
const AMBER := Color(0.914, 0.694, 0.047)
const DARK := Color(0.04, 0.05, 0.07, 0.72)

const MODES := [
	{"id": "bots", "title": "TDM 4v4", "sub": "First to 40 · Bots", "target": 40},
	{"id": "training", "title": "TRAINING", "sub": "First to 10 · Bots", "target": 10},
	{"id": "lan", "title": "OFFLINE ROOM", "sub": "LAN · Same Wi-Fi", "target": 40},
]
const TIPS := [
	"Peek & Fire on karke corner se bina poora nikle fire karo.",
	"Map ke centre mein P-249 hai — contest karo, magar cover rakho.",
	"Settings → Controls → Customize HUD se har button apni jagah rakho.",
	"Crouch karne se spread kam hota hai, prone se aur bhi kam.",
	"Headshot par 2.4x damage lagta hai — nishana sar par rakho.",
	"Spawn hut se nikalte hi protection khatam ho jati hai.",
	"Warehouse ke andar grenade pehle, entry baad mein.",
	"Sprint karte hue nishana bikharta hai — fire se pehle ruko ya ADS karo.",
	"Reload cover ke peeche karo, khule mein magazine badalna khatarnak hai.",
	"Team ke saath lane pakdo — akela rush aksar pehli elimination banta hai.",
]

func _mk_button(parent: Node, text: String, font := 22, bg := PANEL) -> Button:
	return UiKit.button(parent, text, font, bg)

func _mk_label(parent: Node, text: String, font := 20, color := Color.WHITE) -> Label:
	return UiKit.label(parent, text, font, color)

func _place(c: Control, ax: float, ay: float, w: float, h: float) -> void:
	UiKit.place(c, ax, ay, w, h)

# 15500 -> "15,500" (currency / big stat numbers)
func _fmt_num(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out

func build(p_main: Node) -> void:
	main_ref = p_main
	# dusk gradient sky behind the 3D lobby scene (original colours)
	var bg := TextureRect.new()
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.48, 0.68, 1.0])
	grad.colors = PackedColorArray([Color(0.30, 0.42, 0.55), Color(0.47, 0.56, 0.63),
		Color(0.62, 0.59, 0.51), Color(0.30, 0.29, 0.27)])  # Child R: deeper zenith, was flat pale wash
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	bg.texture = gtex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# v3.2: title sat behind the hero's hair (centre, head top ~7%H);
	# raised + shrunk so the whole line clears the head.
	var title := _mk_label(self, "T D M   A R E N A", 15, Color(1, 1, 1, 0.75))
	_place(title, 0.5, 16.0 / 720.0, 400, 20)  # v4.6: 8/720 par title upar kat-ta tha
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 1)

	_build_lobby()
	_build_profile()
	_build_settings()
	_build_friends()
	_build_armory()
	_build_inventory()
	_build_offline()
	_build_login()
	_build_loading()
	_build_searching()
	_build_credits()
	_build_tutorial()
	Net.lobby_roster_changed.connect(_refresh_friend_previews)
	Net.lobby_match_starting.connect(_on_lobby_match_starting)
	Net.host_lost.connect(_on_lobby_host_lost)
	show_screen("lobby")
	# First launch only: controls basics overlay (skip = seen, persisted).
	if not bool(GS.settings.get("tutorial_seen", false)):
		_tutorial.visible = true
	_wire_clicks(self)
	Sfx.start_lobby_music()

# Every lobby button gets a UI-bus click (back/confirm variants by label);
# buttons with their own feedback sound opt out via meta "no_click".
func _wire_clicks(root: Node) -> void:
	for node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.has_meta("click_wired"):
			continue
		b.set_meta("click_wired", true)
		var label := b.text
		b.pressed.connect(func():
			if b.has_meta("no_click"):
				return
			if label.contains("BACK"):
				Sfx.play_ui("ui_back", -11.0)
			elif label.contains("START"):
				Sfx.play_ui("ui_confirm", -8.0)
			else:
				Sfx.play_ui("ui_click", -13.0))

func _new_screen(sname: String) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.visible = false
	add_child(c)
	_screens[sname] = c
	return c

func show_screen(sname: String) -> void:
	for k in _screens:
		_screens[k].visible = k == sname
	if sname == "offline":
		Net.start_discovery()
	else:
		Net.stop_discovery()
	match sname:
		"lobby":
			if _preview:
				_preview.rotation.y = -0.6  # front 3/4 to lobby camera
			_refresh_lobby_header()
			_refresh_swatches()
			if _preview:
				_preview.apply_equipment()
			_refresh_friend_previews()
		"profile":
			_refresh_profile()
		"friends":
			_refresh_friends()
		"inventory":
			if _inv_preview:
				_inv_preview.rotation.y = -0.6
			_refresh_inventory()
			if _inv_preview:
				_inv_preview.apply_equipment()
		"armory":
			_select_armory(_armory_selected)
		"login":
			_refresh_login()

# ---------------------------------------------------------------- lobby ----
# Flat square style (PUBG language: radius 2-3, hairline border, small margins)
func _sb(bg: Color, radius := 3, border := Color(1, 1, 1, 0.14), bw := 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb

func _dark_button(parent: Node, text: String, font := 15) -> Button:
	var b := _mk_button(parent, text, font, DARK)
	b.add_theme_stylebox_override("normal", _sb(DARK))
	b.add_theme_stylebox_override("hover", _sb(Color(0.10, 0.12, 0.15, 0.85)))
	b.add_theme_stylebox_override("pressed", _sb(Color(0.16, 0.18, 0.21, 0.92)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

# Right-edge icon tile (ref RP/shop column): 60x60, icon over 10px label.
func _tile(parent: Node, icon: String, text: String) -> Button:
	var b := _dark_button(parent, "\n" + text, 10)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.88))
	var ic := UiKit.make_icon(icon)
	ic.anchor_left = 0.5
	ic.anchor_right = 0.5
	ic.offset_left = -15
	ic.offset_right = 15
	ic.offset_top = 5
	ic.offset_bottom = 35
	b.add_child(ic)
	return b

func _build_lobby() -> void:
	# v3.0 exact rebuild from reference/LOBBY-RESEARCH.md (measured % of
	# 1280x720): START bottom-left 236x86, mode card above it, character
	# centre ~47%W / 85%H, avatar+friends TL, currency TR, icon tiles right
	# edge, chat+emote bottom-right, floating text nav. One amber accent.
	var s := _new_screen("lobby")
	_preview = _make_preview(s, 0.5, 0.5, 1280, 720, true)
	# v4.2: dost saath khara — same backdrop/viewport, right slot pehla
	# dost, left slot doosra; exact look Net roster se (host-validated)
	var vp := _preview.get_parent()
	for i in range(2):
		var fp := Node3D.new()
		fp.set_script(CharacterPreviewScript)
		fp.position = Vector3(0.88 if i == 0 else -0.88, 0.0, -0.30)
		fp.rotation.y = -0.45 if i == 0 else -0.75
		fp.scale = Vector3.ONE * 0.94
		fp.visible = false
		vp.add_child(fp)
		_friend_previews.append(fp)
		var fl := _mk_label(s, "", 16, Color.WHITE)
		_place(fl, 0.795 if i == 0 else 0.195, 0.150 if i == 0 else 0.190, 260, 30)
		fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fl.add_theme_stylebox_override("normal", _sb(DARK))
		fl.visible = false
		_friend_labels.append(fl)
	# room status chip (sirf LAN room mein) + leave
	_room_chip = _mk_label(s, "", 14, Color(1, 0.9, 0.6))
	_place(_room_chip, 0.5, 52.0 / 720.0, 560, 30)
	_room_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_room_chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_room_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_chip.add_theme_stylebox_override("normal", _sb(DARK))
	_room_chip.visible = false
	_leave_room_b = _dark_button(s, "LEAVE ROOM", 13)
	_place(_leave_room_b, 0.5, 668.0 / 720.0, 150, 30)
	_leave_room_b.visible = false
	_leave_room_b.pressed.connect(func():
		Net.leave()
		_refresh_friend_previews()
		UiKit.toast(self, "Room chhor diya."))
	# soft top/bottom scrims (gradient, no hard edge, no nav bar panel)
	for spec in [[0.0, 0.16, true], [0.84, 1.0, false]]:
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 1.0])
		var dark := Color(0.02, 0.03, 0.04, 0.30)
		var clear := Color(0.02, 0.03, 0.04, 0.0)
		grad.colors = PackedColorArray([dark, clear] if spec[2] else [clear, dark])
		var gtex := GradientTexture2D.new()
		gtex.gradient = grad
		gtex.fill_from = Vector2(0.5, 0.0)
		gtex.fill_to = Vector2(0.5, 1.0)
		var scrim := TextureRect.new()
		scrim.texture = gtex
		scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		scrim.anchor_top = spec[0]
		scrim.anchor_right = 1.0
		scrim.anchor_bottom = spec[1]
		scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_child(scrim)

	# ---- profile TL: 54px avatar + bare name/Lv/XP text, no panel
	_profile_btn = _mk_button(s, "", 18, Color(0, 0, 0, 0))
	_place(_profile_btn, 146.0 / 1280.0, 42.0 / 720.0, 260, 64)
	_profile_btn.add_theme_stylebox_override("normal", _sb(Color(0, 0, 0, 0), 3, Color(0, 0, 0, 0), 0))
	_profile_btn.add_theme_stylebox_override("hover", _sb(Color(0, 0, 0, 0.25), 3, Color(0, 0, 0, 0), 0))
	_profile_btn.add_theme_stylebox_override("pressed", _sb(Color(0, 0, 0, 0.40), 3, Color(0, 0, 0, 0), 0))
	_profile_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_profile_btn.pressed.connect(func(): show_screen("profile"))
	var avatar := PanelContainer.new()
	avatar.add_theme_stylebox_override("panel", _sb(Color(0.09, 0.11, 0.13, 0.90), 3, Color(1, 1, 1, 0.35), 1))
	avatar.offset_left = 0
	avatar.offset_top = 5
	avatar.offset_right = 54
	avatar.offset_bottom = 59
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_profile_btn.add_child(avatar)
	var avatar_ic := UiKit.make_icon("person")
	avatar_ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	avatar.add_child(avatar_ic)
	_profile_name = _mk_label(_profile_btn, "", 19, Color.WHITE)
	_profile_name.offset_left = 64
	_profile_name.offset_top = 4
	_profile_name.offset_right = 260
	_profile_name.offset_bottom = 28
	_profile_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_profile_name.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_profile_name.add_theme_constant_override("shadow_offset_y", 1)
	_profile_sub = _mk_label(_profile_btn, "", 13, Color(1, 1, 1, 0.70))
	_profile_sub.offset_left = 64
	_profile_sub.offset_top = 28
	_profile_sub.offset_right = 260
	_profile_sub.offset_bottom = 46
	_profile_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_xp_bar = ProgressBar.new()
	_xp_bar.min_value = 0
	_xp_bar.max_value = 100
	_xp_bar.show_percentage = false
	_xp_bar.offset_left = 64
	_xp_bar.offset_top = 50
	_xp_bar.offset_right = 214
	_xp_bar.offset_bottom = 55
	_xp_bar.add_theme_stylebox_override("background", _sb(Color(0, 0, 0, 0.55), 2, Color(0, 0, 0, 0), 0))
	_xp_bar.add_theme_stylebox_override("fill", _sb(AMBER, 2, Color(0, 0, 0, 0), 0))
	_xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_profile_btn.add_child(_xp_bar)
	_xp_label = _mk_label(_profile_btn, "", 10, Color(1, 1, 1, 0.60))
	_xp_label.offset_left = 196
	_xp_label.offset_top = 30
	_xp_label.offset_right = 260
	_xp_label.offset_bottom = 46
	_xp_label.visible = false  # bar only, PUBG-style; text crowded the ID line
	_xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_xp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# ---- friends/teammates strip TL under avatar (ref spot): count +
	# avatar squares + invite square. Filled by _refresh_lobby_header.
	_friends_strip = Control.new()  # manual offsets: HBox compressed/clipped children
	_place(_friends_strip, 204.0 / 1280.0, 104.0 / 720.0, 312, 40)  # +32: strip rendered shifted left in shots
	s.add_child(_friends_strip)

	# ---- currency TR: bare icon + number + plus, h34 (no pills)
	_coins_label = _currency_chip(s, 994.0 / 1280.0, "⬢", Color(0.95, 0.76, 0.30))
	_gems_label = _currency_chip(s, 1128.0 / 1280.0, "◆", Color(0.72, 0.82, 0.90))
	var settings_b := UiKit.hud_icon_button("gear")
	_place(settings_b, 1242.0 / 1280.0, 26.0 / 720.0, 38, 38)
	settings_b.add_theme_stylebox_override("normal", _sb(Color(0.04, 0.05, 0.07, 0.55)))
	settings_b.add_theme_stylebox_override("hover", _sb(Color(0.10, 0.12, 0.15, 0.75)))
	settings_b.add_theme_stylebox_override("pressed", _sb(Color(0.16, 0.18, 0.21, 0.9)))
	s.add_child(settings_b)
	settings_b.pressed.connect(func(): show_screen("settings"))

	# ---- right-edge icon tiles (rooms / daily / account)
	var room_b := _tile(s, "home", "ROOM")
	_place(room_b, 1234.0 / 1280.0, 118.0 / 720.0, 60, 60)
	room_b.pressed.connect(func(): show_screen("offline"))
	var online_b := _tile(s, "users", "ONLINE")
	_place(online_b, 1234.0 / 1280.0, 186.0 / 720.0, 60, 60)
	online_b.pressed.connect(func(): show_screen("offline"))
	_daily_btn = _dark_button(s, "", 12)
	_place(_daily_btn, 1234.0 / 1280.0, 254.0 / 720.0, 60, 60)
	_daily_btn.add_theme_color_override("font_color", AMBER)
	_daily_btn.set_meta("no_click", true)
	_daily_btn.pressed.connect(func():
		var today := Time.get_date_string_from_system()
		if String(GS.profile.get("daily_claim", "")) == today:
			Sfx.play_ui("ui_error", -11.0)
			UiKit.toast(self, "DAILY ✓ CLAIMED")
		else:
			GS.profile["daily_claim"] = today
			GS.profile["coins"] = int(GS.profile["coins"]) + 500
			GS.save()
			Sfx.play_ui("ui_buy", -8.0)
			UiKit.toast(self, "DAILY ✓  +500 ⬢")
			_refresh_lobby_header())
	var account_b := _tile(s, "person", "ACCOUNT")
	_place(account_b, 1234.0 / 1280.0, 322.0 / 720.0, 60, 60)
	account_b.pressed.connect(func(): show_screen("login"))

	# ---- mode card bottom-left, START below it (measured stack)
	var mode_card := _dark_button(s, "", 15)
	_place(mode_card, 138.0 / 1280.0, 549.0 / 720.0, 236, 102)
	mode_card.set_meta("no_click", true)
	mode_card.pressed.connect(func():
		Sfx.play_ui("ui_tab", -11.0)
		_mode_idx = (_mode_idx + 1) % MODES.size()
		_refresh_mode_card())
	_mode_map = _mk_label(mode_card, "DEPOT YARD", 20, Color.WHITE)
	_mode_map.offset_left = 12
	_mode_map.offset_top = 8
	_mode_map.offset_right = 200
	_mode_map.offset_bottom = 36
	_mode_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_title = _mk_label(mode_card, "", 15, AMBER)
	_mode_title.offset_left = 12
	_mode_title.offset_top = 38
	_mode_title.offset_right = 224
	_mode_title.offset_bottom = 60
	_mode_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_sub = _mk_label(mode_card, "", 13, Color(1, 1, 1, 0.65))
	_mode_sub.offset_left = 12
	_mode_sub.offset_top = 66
	_mode_sub.offset_right = 148
	_mode_sub.offset_bottom = 90
	_mode_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mode_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var swap := _mk_label(mode_card, "⇄", 18, Color(1, 1, 1, 0.75))
	swap.offset_left = 198
	swap.offset_top = 8
	swap.offset_right = 228
	swap.offset_bottom = 34
	swap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	swap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fpp_chip = _dark_button(mode_card, "", 12)
	_fpp_chip.offset_left = 152
	_fpp_chip.offset_top = 66
	_fpp_chip.offset_right = 226
	_fpp_chip.offset_bottom = 92
	_fpp_chip.set_meta("no_click", true)
	_fpp_chip.pressed.connect(func():
		Sfx.play_ui("ui_tab", -11.0)
		GS.settings["fpp"] = not bool(GS.settings.get("fpp", false))
		GS.save()
		_sync_check("fpp")
		_refresh_mode_card())
	var start := _mk_button(s, "START", 34, AMBER)
	_place(start, 138.0 / 1280.0, 649.0 / 720.0, 236, 86)
	start.add_theme_stylebox_override("normal", _sb(AMBER, 3, Color(0, 0, 0, 0.25), 1))
	start.add_theme_stylebox_override("hover", _sb(AMBER.lightened(0.10), 3, Color(0, 0, 0, 0.25), 1))
	start.add_theme_stylebox_override("pressed", _sb(AMBER.darkened(0.12), 3, Color(0, 0, 0, 0.25), 1))
	start.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	start.add_theme_color_override("font_color", Color(0.05, 0.05, 0.05))
	start.add_theme_color_override("font_hover_color", Color(0.05, 0.05, 0.05))
	start.add_theme_color_override("font_pressed_color", Color(0.05, 0.05, 0.05))
	start.pressed.connect(func(): _on_start())
	# tiny text links bottom-left (ref region/time line spot)
	var howto_b := _dark_button(s, "HOW TO PLAY", 11)
	_place(howto_b, 72.0 / 1280.0, 697.0 / 720.0, 104, 20)
	howto_b.add_theme_stylebox_override("normal", _sb(Color(0, 0, 0, 0), 0, Color(0, 0, 0, 0), 0))
	howto_b.add_theme_color_override("font_color", Color(1, 1, 1, 0.60))
	howto_b.pressed.connect(func(): _tutorial.visible = true)
	var credits_b := _dark_button(s, "CREDITS", 11)
	_place(credits_b, 162.0 / 1280.0, 697.0 / 720.0, 72, 20)
	credits_b.add_theme_stylebox_override("normal", _sb(Color(0, 0, 0, 0), 0, Color(0, 0, 0, 0), 0))
	credits_b.add_theme_color_override("font_color", Color(1, 1, 1, 0.60))
	credits_b.pressed.connect(func(): show_screen("credits"))

	# ---- chat/team strip + emote (ref bottom-right row)
	var chat_b := _dark_button(s, "TEAM UP  ·  FRIENDS", 13)
	_place(chat_b, 957.0 / 1280.0, 636.0 / 720.0, 430, 32)
	chat_b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	chat_b.add_theme_color_override("font_color", Color(1, 1, 1, 0.80))
	chat_b.pressed.connect(func(): show_screen("friends"))
	var emote_b := UiKit.hud_icon_button("emote")
	_place(emote_b, 1206.0 / 1280.0, 636.0 / 720.0, 38, 38)
	emote_b.add_theme_stylebox_override("normal", _sb(DARK))
	emote_b.add_theme_stylebox_override("hover", _sb(Color(0.10, 0.12, 0.15, 0.85)))
	emote_b.add_theme_stylebox_override("pressed", _sb(Color(0.16, 0.18, 0.21, 0.92)))
	emote_b.tooltip_text = "EMOTE"
	s.add_child(emote_b)
	emote_b.set_meta("no_click", true)
	emote_b.pressed.connect(func():
		Sfx.play_ui("ui_tab", -11.0)
		_emote_row.visible = not _emote_row.visible)
	_emote_row = HBoxContainer.new()
	_emote_row.add_theme_constant_override("separation", 5)
	_place(_emote_row, 1012.0 / 1280.0, 592.0 / 720.0, 344, 40)
	_emote_row.visible = false
	s.add_child(_emote_row)
	for spec in [["WAVE", "wave"], ["DANCE", "dance"],
			["SPIN", "spin"], ["BOW", "bow"]]:
		var eb := _dark_button(_emote_row, spec[0], 13)
		eb.custom_minimum_size = Vector2(82, 40)
		eb.set_meta("no_click", true)
		var style: String = spec[1]
		eb.pressed.connect(func():
			Sfx.play_ui("ui_equip", -11.0)
			_preview.play_emote(style))

	# v4.1 (Omer): paon ke paas nameplate/level + neeche hoodie/cloth
	# buttons KHATAM — kapray/character sirf INVENTORY mein select honge,
	# jo final chhorein wahi lobby/match har jagah show hoga.
	# ---- bottom nav: floating text tabs centre-right, no bar panel
	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_END
	nav.add_theme_constant_override("separation", 2)
	_place(nav, 1014.0 / 1280.0, 699.0 / 720.0, 500, 28)
	s.add_child(nav)
	_nav_item(nav, "SEASON 1", "lobby", true)
	_nav_item(nav, "ARMORY", "armory", false)
	_nav_item(nav, "INVENTORY", "inventory", false)
	_nav_item(nav, "FRIENDS", "friends", false)
	_nav_item(nav, "PROFILE", "profile", false)
	_nav_item(nav, "SETTINGS", "settings", false)
	_refresh_lobby_header()
	_refresh_mode_card()
	_refresh_swatches()
func _currency_chip(parent: Control, ax: float, glyph: String, col: Color) -> Label:
	var l := _mk_label(parent, glyph + " 0  +", 18, col)
	_place(l, ax, 26.0 / 720.0, 150, 34)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

func _nav_item(nav: HBoxContainer, text: String, target: String, active: bool) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(82, 28)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color.WHITE if active else Color(1, 1, 1, 0.72))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", AMBER)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = AMBER if active else Color(0, 0, 0, 0)
	sb.border_width_bottom = 2
	sb.set_content_margin_all(2)
	b.add_theme_stylebox_override("normal", sb)
	var sb2 := sb.duplicate() as StyleBoxFlat
	sb2.bg_color = Color(1, 1, 1, 0.10)
	b.add_theme_stylebox_override("hover", sb2)
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE
	nav.add_child(b)
	b.pressed.connect(func(): show_screen(target))

func _make_preview(parent: Control, ax: float, ay: float, w: float, h: float, backdrop := false) -> Node3D:
	var container := SubViewportContainer.new()
	container.stretch = true
	_place(container, ax, ay, w, h)
	parent.add_child(container)
	var vp := SubViewport.new()
	vp.size = Vector2i(int(w), int(h))
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(vp)
	var cam := Camera3D.new()
	if backdrop:
		cam.position = Vector3(0.0, 1.30, 2.78)  # v3.0 measured: char 85%H, feet 92%H
		cam.fov = 42.0
	else:
		cam.position = Vector3(0.10, 1.30, 2.05)
	vp.add_child(cam)
	cam.look_at(Vector3(0.14 if backdrop else 0.0, 0.90 if backdrop else 0.94, 0))  # char centre ~47%W
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, -30, 0)
	light.light_energy = 1.55
	light.light_color = Color(1.0, 0.95, 0.87)
	light.shadow_enabled = true
	light.shadow_opacity = 0.92
	vp.add_child(light)
	if backdrop:
		# v1.5 PUBG lobby three-point: warm rim from rear-left separates
		# the hero from containers, cool fill lifts the shadow side.
		var rim := DirectionalLight3D.new()
		rim.rotation_degrees = Vector3(-28, 138, 0)
		rim.light_energy = 0.85
		rim.light_color = Color(1.0, 0.84, 0.62)
		vp.add_child(rim)
		var fill := DirectionalLight3D.new()
		fill.rotation_degrees = Vector3(-18, 42, 0)
		fill.light_energy = 0.24  # v1.6 blue fill eased (props went cartoon)
		fill.light_color = Color(0.74, 0.82, 0.94)
		vp.add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.73, 0.78, 0.84)  # v1.6 less blue ambient
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.90 if backdrop else 1.02  # Child R: 0.85 greyed the backdrop  # v3.0 lobby scene desaturated (mature)
	env.adjustment_contrast = 1.05
	if backdrop:
		# v1.5 depth: backdrop hazes with distance, hero stays crisp
		env.fog_enabled = true
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_light_color = Color(0.55, 0.64, 0.74)
		env.fog_depth_begin = 14.0  # Child R: containers at 15-17 m were half-fogged
		env.fog_depth_end = 70.0  # v1.5b first pass ghosted the backdrop white
		env.fog_sky_affect = 0.0
	we.environment = env
	vp.add_child(we)
	if backdrop:
		_build_lobby_backdrop(vp)
	var preview := Node3D.new()
	preview.set_script(CharacterPreviewScript)
	vp.add_child(preview)
	# drag-to-rotate overlay
	var drag := Control.new()
	_place(drag, ax, ay, w, h)
	drag.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(drag)
	drag.gui_input.connect(func(event):
		if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
			preview.rotation.y += event.relative.x * 0.012
			_last_drag_msec = Time.get_ticks_msec())
	return preview

# Realistic depot backdrop for the lobby scene: asphalt yard, corrugated
# warehouse + stacked containers, crates/barrels, light poles, warm sun.
func _build_lobby_backdrop(vp: SubViewport) -> void:
	var root := Node3D.new()
	vp.add_child(root)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 45)
	ground.mesh = plane
	ground.position = Vector3(0, -0.10, -10)
	ground.material_override = _pbr_mat("asphalt", Color(0.35, 0.37, 0.40), Vector3(16, 8, 1))  # Child R: blue-grey counters warm asphalt albedo (read as sand)
	root.add_child(ground)
	# warehouse block + roof, left-rear
	_tex_box(root, Vector3(-13, 2.6, -21), Vector3(22, 5.2, 5), "corrugated", Color(0.22, 0.25, 0.27))
	var roof := _tex_box(root, Vector3(-13, 5.45, -21), Vector3(22.6, 0.35, 5.8), "metal_roof", Color(0.32, 0.35, 0.38))
	roof.rotation.z = 0.045
	_tex_box(root, Vector3(14, 2.1, -22), Vector3(17, 4.2, 5), "brick", Color(0.34, 0.31, 0.29))
	# stacked shipping containers right + left
	_tex_box(root, Vector3(9.4, 1.30, -16.5), Vector3(7.2, 2.6, 2.6), "corrugated", Color(0.30, 0.23, 0.19), 0.10)  # v1.5 pushed back for depth
	_tex_box(root, Vector3(9.1, 3.92, -16.8), Vector3(7.2, 2.6, 2.6), "corrugated", Color(0.19, 0.25, 0.27), 0.06)
	_tex_box(root, Vector3(-9.8, 1.30, -15.5), Vector3(7.2, 2.6, 2.6), "corrugated", Color(0.22, 0.27, 0.21), -0.14)
	_tex_box(root, Vector3(-4.2, 1.05, -15.5), Vector3(6.0, 2.1, 2.4), "corrugated", Color(0.21, 0.24, 0.29), 0.35)
	# v4.0 (Omer): drums/crates/props khatam — saaf PUBG lobby,
	# sirf door ki buildings/containers + ring + light poles.

	# Child R BUGFIX: crane/far stacks/ring/puddle/light poles were
	# stranded inside the unused _mute_prop() below (never called in
	# this file), so the lobby backdrop silently lost them. Restored
	# here -- same current backdrop, no bg option locked in.
	# distant crane silhouette + far container stacks (depth layers)
	var crane_mat := _pbr_mat("painted_metal", Color(0.16, 0.18, 0.20), Vector3(1, 4, 1))
	for spec in [[Vector3(-19, 6.5, -30), Vector3(0.5, 13, 0.5)],
			[Vector3(-14.5, 12.8, -30), Vector3(10, 0.45, 0.45)],
			[Vector3(-10.5, 10.6, -30), Vector3(0.08, 4.2, 0.08)],
			[Vector3(-10.5, 8.2, -30), Vector3(2.4, 1.4, 1.4)]]:
		var part := MeshInstance3D.new()
		var bx := BoxMesh.new()
		bx.size = spec[1]
		part.mesh = bx
		part.position = spec[0]
		part.material_override = crane_mat
		root.add_child(part)
	_tex_box(root, Vector3(19, 1.3, -26), Vector3(7.2, 2.6, 2.6), "corrugated", Color(0.30, 0.36, 0.44), -0.08)
	_tex_box(root, Vector3(18.6, 3.92, -26.4), Vector3(7.2, 2.6, 2.6), "corrugated", Color(0.44, 0.34, 0.24), -0.05)
	_tex_box(root, Vector3(-20, 1.3, -24), Vector3(7.2, 2.6, 2.6), "corrugated", Color(0.34, 0.40, 0.30), 0.12)
	# painted ring + glossy puddle on the yard floor
	# v3.2: ring alpha had no transparency flag, so it rendered as an
	# opaque yellow hose loop across the yard/nameplate. Now a small
	# flat transparent painted ring at the hero's feet.
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.82
	torus.outer_radius = 0.90
	ring.mesh = torus
	ring.position = Vector3(0.1, -0.088, 0)
	ring.scale = Vector3(1.0, 0.18, 1.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring_mat := StandardMaterial3D.new()
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.albedo_color = Color(0.78, 0.62, 0.28, 0.38)
	ring_mat.roughness = 0.85
	ring.material_override = ring_mat
	root.add_child(ring)
	var puddle := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.5
	disc.bottom_radius = 1.5
	disc.height = 0.015
	puddle.mesh = disc
	puddle.position = Vector3(3.0, -0.09, 1.1)
	puddle.scale = Vector3(1.4, 1.0, 0.7)
	var pud_mat := StandardMaterial3D.new()
	pud_mat.albedo_color = Color(0.10, 0.14, 0.18)
	pud_mat.metallic = 0.85
	pud_mat.roughness = 0.12
	puddle.material_override = pud_mat
	root.add_child(puddle)
	# light poles with warm lamps
	for x in [-6.5, 6.5]:
		var pole := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.05
		cyl.bottom_radius = 0.07
		cyl.height = 5.4
		pole.mesh = cyl
		pole.position = Vector3(x, 2.7, -6.0)
		pole.material_override = _pbr_mat("painted_metal", Color(0.30, 0.32, 0.34), Vector3(1, 3, 1))
		root.add_child(pole)
		var lamp := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.16
		sph.height = 0.32
		lamp.mesh = sph
		lamp.position = Vector3(x, 5.45, -6.0)
		var lm := StandardMaterial3D.new()
		lm.albedo_color = Color(1.0, 0.82, 0.55)
		lm.emission_enabled = true
		lm.emission = Color(1.0, 0.75, 0.42)
		lm.emission_energy_multiplier = 2.2
		lamp.material_override = lm
		root.add_child(lamp)

## v1.6.0: desaturate/darken a GLB prop's materials in place.
## Textured surfaces take the warm-grey tint as an albedo multiplier;
## flat-colour surfaces (forklift yellow/orange) also lerp toward
## their luminance grey by `desat` — tint alone cannot desaturate.
func _mute_prop(root: Node, tint: Color, desat: float) -> void:
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			if not (mat is StandardMaterial3D):
				continue
			var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			var base := dup.albedo_color
			if desat > 0.0 and dup.albedo_texture == null:
				var lum := base.r * 0.299 + base.g * 0.587 + base.b * 0.114
				base = base.lerp(Color(lum, lum, lum, base.a), desat)
			dup.albedo_color = Color(base.r * tint.r, base.g * tint.g,
				base.b * tint.b, base.a)
			dup.roughness = maxf(dup.roughness, 0.68)
			dup.metallic = minf(dup.metallic, 0.25)
			mi.set_surface_override_material(s, dup)
func _pbr_mat(tex: String, tint: Color, uv: Vector3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	# v3.2 mint fix: raw corrugated/painted/roof/asphalt albedos carry
	# a fixed green/teal/rust/brown hue every tint multiplied through
	# (backdrop containers read mint). Use the v1.8 neutral variants
	# like map_builder; normal/rough stay on the base set, tints now
	# decide the colour.
	const NEUTRAL := {"corrugated": "container_neutral",
		"painted_metal": "painted_neutral",
		"metal_roof": "roof_neutral", "asphalt": "asphalt_neutral"}
	m.albedo_texture = load("res://assets/pbr/"
		+ String(NEUTRAL.get(tex, tex)) + "_albedo.jpg")
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = load("res://assets/pbr/" + tex + "_normal.jpg")
	m.roughness_texture = load("res://assets/pbr/" + tex + "_rough.jpg")
	m.roughness = 0.92
	m.uv1_scale = uv
	return m

func _tex_box(parent: Node3D, pos: Vector3, size: Vector3, tex: String, tint: Color, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.position = pos
	mi.rotation.y = rot_y
	mi.material_override = _pbr_mat(tex, tint, Vector3(maxf(size.x, size.z) / 1.6, size.y / 1.6, 1))  # Child R: corrugation/brick pitch was oversized
	parent.add_child(mi)
	return mi

func _refresh_lobby_header() -> void:
	if _profile_btn == null:
		return
	# QA v0.8: empty name (cleared in Settings) left header/plate blank
	var display_name := String(GS.profile["name"]).strip_edges()
	if display_name == "":
		display_name = "Player"
	_profile_name.text = display_name
	_profile_sub.text = "Lv." + str(GS.profile["level"]) + "   ·   ID " + String(GS.profile["id"])
	var xp := GS.xp_progress()
	_xp_bar.value = float(xp["frac"]) * 100.0
	if _xp_label:
		_xp_label.text = _fmt_num(int(xp["xp"])) + " / " + _fmt_num(int(xp["needed"])) + " XP"
	_coins_label.text = "⬢ " + _fmt_num(int(GS.profile["coins"])) + "  +"
	_gems_label.text = "◆ " + _fmt_num(int(GS.profile["gems"])) + "  +"
	if _rank_label:
		var kd := float(GS.profile["kills"]) / maxf(1.0, float(GS.profile["deaths"]))
		_rank_label.text = "Lv." + str(GS.profile["level"]) + "  ·  TDM 4v4  ·  K/D %.2f" % kd
	if _daily_btn:
		var claimed := String(GS.profile.get("daily_claim", "")) == Time.get_date_string_from_system()
		_daily_btn.text = "DAILY\n✓" if claimed else "DAILY\n⬢ 500"
		_daily_btn.modulate = Color(0.75, 0.75, 0.75) if claimed else Color.WHITE
	if _friends_strip:
		for c in _friends_strip.get_children():
			_friends_strip.remove_child(c)  # immediate: queue_free left strip expanded/clipped
			c.queue_free()
		var count := _mk_label(_friends_strip, str(GS.friends.size()) + "\nFRIENDS", 10, Color(1, 1, 1, 0.75))
		count.offset_right = 62
		count.offset_bottom = 40
		count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		count.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		count.add_theme_constant_override("shadow_offset_y", 1)
		var fi := 0
		for fr in GS.friends.slice(0, 3):
			var sq := _dark_button(_friends_strip, String(fr.get("name", "?")).left(1).to_upper(), 16)
			sq.offset_left = 67 + fi * 45
			sq.offset_right = sq.offset_left + 40
			sq.offset_bottom = 40
			fi += 1
			sq.tooltip_text = String(fr.get("name", ""))
			sq.pressed.connect(func(): show_screen("friends"))
		var invite := _dark_button(_friends_strip, "+", 20)
		invite.offset_left = 67 + fi * 45
		invite.offset_right = invite.offset_left + 40
		invite.offset_bottom = 40
		invite.add_theme_color_override("font_color", AMBER)
		invite.tooltip_text = "INVITE / ADD"
		invite.pressed.connect(func(): show_screen("friends"))

## Net roster -> friend slots + room chip. Apna entry skip; dost exact
## entry ke saath (character/kapray/helmet/weapon/skin sab usi ka).
func _refresh_friend_previews() -> void:
	if _friend_previews.is_empty():
		return
	var mine := str(multiplayer.get_unique_id())
	var others: Array = []
	var keys := Net.lobby_roster.keys()
	keys.sort()
	for k in keys:
		if String(k) != mine:
			others.append(Net.lobby_roster[k])
	for i in range(_friend_previews.size()):
		var fp: Node3D = _friend_previews[i]
		var fl: Label = _friend_labels[i]
		if i < others.size():
			var entry: Dictionary = others[i]
			var sig := JSON.stringify(entry)
			if sig != _friend_sigs[i]:
				_friend_sigs[i] = sig
				fp.set_remote_entry(entry)
			fp.visible = true
			fl.text = String(entry.get("name", "Dost")) + "  ·  " \
				+ String(Weapons.get_data(
					String(entry.get("weapon", "viper")))["name"])
			fl.visible = true
		else:
			_friend_sigs[i] = ""
			fp.visible = false
			fl.visible = false
	if _room_chip:
		_room_chip.visible = Net.is_online
		_leave_room_b.visible = Net.is_online
		if Net.is_online:
			var n := Net.lobby_roster.size()
			if Net.is_host:
				_room_chip.text = "ROOM LIVE · " \
					+ ", ".join(Net.get_local_ips()) + " · " + str(n) \
					+ " player(s) — START dabao, dost saath jayega"
			else:
				_room_chip.text = "ROOM JOINED · " + str(n) \
					+ " player(s) — host ke START ka intezaar"

func _on_lobby_match_starting() -> void:
	if Net.is_host or not Net.is_online or _starting:
		return
	_mode_idx = 2
	_start_with_loading("lan_client", 40)

func _on_lobby_host_lost() -> void:
	_refresh_friend_previews()
	if _screens.get("lobby") and _screens["lobby"].visible \
			and not _starting:
		UiKit.toast(self, "Host se connection toot gaya.")

func _refresh_mode_card() -> void:
	var mode: Dictionary = MODES[_mode_idx]
	_mode_title.text = String(mode["title"])
	_mode_sub.text = String(mode["sub"])
	_fpp_chip.text = ("FPP" if bool(GS.settings.get("fpp", false)) else "TPP") + "  ⇄"

func _refresh_swatches() -> void:
	# v2.4: character select — the 4 approved characters (persisted in
	# profile["character"], preview + match read it via CharacterLook)
	if _swatch_row == null:
		return
	for c in _swatch_row.get_children():
		c.queue_free()
	var chips := {1: Color(0.92, 0.92, 0.90), 2: Color(0.16, 0.16, 0.18),
		3: Color(0.36, 0.42, 0.26), 4: Color(0.55, 0.55, 0.55),
		5: Color(0.42, 0.50, 0.34), 6: Color(0.88, 0.88, 0.86),
		7: Color(0.20, 0.22, 0.20), 8: Color(0.40, 0.46, 0.32),
		9: Color(0.62, 0.62, 0.62)}
	var selected := clampi(int(GS.profile.get("character", 1)), 1, 9)
	for ch in [1, 2, 3, 4, 5, 6, 7, 8, 9]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(68, 32)
		b.text = "%d · %s" % [ch, CharacterLook.CHARACTERS[ch]]
		b.add_theme_font_size_override("font_size", 12)
		var sel: bool = ch == selected
		var col: Color = chips[ch]
		b.add_theme_stylebox_override("normal", UiKit.style(
			col.darkened(0.15), 3, Color.WHITE if sel else Color(0, 0, 0, 0.4),
			3 if sel else 1))
		b.add_theme_stylebox_override("hover", UiKit.style(col, 3, Color.WHITE, 2))
		b.add_theme_stylebox_override("pressed", UiKit.style(col.lightened(0.1), 3, Color.WHITE, 3))
		b.add_theme_color_override("font_color",
			Color(0.08, 0.08, 0.08) if ch in [1, 4, 6, 9] else Color.WHITE)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = CharacterLook.CHARACTER_SUB[ch]
		_swatch_row.add_child(b)
		var pick: int = ch
		b.set_meta("no_click", true)
		b.pressed.connect(func():
			if int(GS.profile.get("character", 1)) == pick:
				return
			Sfx.play_ui("ui_equip", -11.0)
			GS.profile["character"] = pick
			GS.save()
			_preview.apply_equipment()
			if _inv_preview:
				_inv_preview.apply_equipment()
			_refresh_swatches())

func _outfit_item(outfit_name: String) -> Dictionary:
	for it in InventoryData.items_in("outfit"):
		if String(it.get("outfit", "")) == outfit_name:
			return it
	return {}

func _on_start() -> void:
	if Net.is_online and Net.is_host:
		Net.announce_match_start()  # dost lobby se saath match mein
		_start_with_loading("lan_host", 40)
		return
	if Net.is_online:
		UiKit.toast(self, "Host ke START ka intezaar karo — dost saath khara hai.")
		return
	var mode: Dictionary = MODES[_mode_idx]
	if String(mode["id"]) == "lan":
		show_screen("offline")
		return
	_start_with_loading("bots", int(mode["target"]))

## v2.0 results-screen REMATCH: match.gd returns here and immediately
## re-enters the loading flow at the same target score.
func begin_rematch(target: int) -> void:
	_start_with_loading("bots", target)

# ------------------------------------------------------- loading/search ----
func _build_loading() -> void:
	# PUBG-style: full-bleed map preview, title top-left, tip panel
	# bottom-left, progress bar + status along the bottom edge.
	_loading = Control.new()
	_loading.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading.visible = false
	_loading.z_index = 90  # above tutorial/searching overlays
	add_child(_loading)
	var preview := TextureRect.new()
	preview.texture = load("res://assets/map_preview.jpg")
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.set_anchors_preset(Control.PRESET_FULL_RECT)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading.add_child(preview)
	# darken toward the bottom so bar/tip text stays readable
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 0.78, 1.0])
	grad.colors = PackedColorArray([Color(0.02, 0.04, 0.07, 0.35),
		Color(0.02, 0.04, 0.07, 0.05), Color(0.02, 0.04, 0.07, 0.55),
		Color(0.02, 0.04, 0.07, 0.92)])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	shade.texture = gtex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading.add_child(shade)
	var title := _mk_label(_loading, "DEPOT YARD", 54, Color.WHITE)
	_place(title, 0.5, 0.10, 900, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	_loading_mode = _mk_label(_loading, "TDM 4v4", 22, TEAL)
	_place(_loading_mode, 0.5, 0.165, 900, 34)
	_loading_mode.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# tip panel, bottom-left above the bar
	var tip_panel := PanelContainer.new()
	tip_panel.add_theme_stylebox_override("panel",
		UiKit.style(Color(0.03, 0.06, 0.09, 0.78), 10, TEAL, 1))
	_place(tip_panel, 0.315, 0.845, 760, 74)
	_loading.add_child(tip_panel)
	var tip_row := HBoxContainer.new()
	tip_row.add_theme_constant_override("separation", 14)
	tip_panel.add_child(tip_row)
	var chip := _mk_label(tip_row, "TIP", 20, ACCENT)
	chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_tip = _mk_label(tip_row, "", 19, Color(1, 1, 1, 0.92))
	_loading_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_loading_tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_loading_tip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_status = _mk_label(_loading, "Loading…", 20, Color.WHITE)
	_place(_loading_status, 0.5, 0.925, 1000, 32)
	_loading_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_bar = ProgressBar.new()
	_loading_bar.min_value = 0
	_loading_bar.max_value = 100
	_loading_bar.show_percentage = true
	_place(_loading_bar, 0.5, 0.968, 1180, 26)
	var bar_bg := UiKit.style(Color(0, 0, 0, 0.65), 6)
	var bar_fill := UiKit.style(ACCENT, 6)
	_loading_bar.add_theme_stylebox_override("background", bar_bg)
	_loading_bar.add_theme_stylebox_override("fill", bar_fill)
	_loading.add_child(_loading_bar)

func _start_with_loading(mode: String, target: int) -> void:
	if _starting:
		return
	_starting = true
	var load_t0 := Time.get_ticks_usec()
	Sfx.stop_lobby_music()
	GS.match_target_score = target
	_loading.visible = true
	_loading_bar.value = 0
	_loading_mode.text = "TDM 4v4 · First to %d" % target
	var tip_idx := randi() % TIPS.size()
	_loading_tip.text = TIPS[tip_idx]
	# v1.2.0: every merge that used to land in the match-start frame
	# runs here, one job per frame so the bar/tips keep moving.
	# v1.3.0: the map itself too - built stage-by-stage across loading
	# frames into a subtree the match then adopts as-is, so match
	# start no longer pays the ~1.8 s synchronous map build.
	# Bar weights track measured cost: materials 4%, map 48%,
	# weapons 22%, soldiers 22% (final tween to 100%).
	var host := Node3D.new()
	add_child(host)
	var gun_jobs := Player.prewarm_jobs()
	var body_jobs := CharacterLook.prewarm_look_jobs()
	_loading_status.text = "Map load ho raha hai…"
	MapBuilder.prewarm_materials()
	CharacterLook.prewarm_resources()
	await _loading_frac(0.04)
	var map_root := Node3D.new()
	map_root.name = "Map"
	main_ref.add_child(map_root)
	var map_info: Dictionary = await MapBuilder.build_chunked(map_root,
		func(frac: float, label: String) -> void:
			_loading_status.text = label
			_loading_bar.value = 96.0 * (0.04 + 0.48 * frac))
	# Warm camera behind the (opaque) loading overlay for a few
	# frames AFTER the merge: the finished map draws once so
	# shaders/textures upload during loading instead of hitching
	# the first match frames. (Not during the build: the unmerged
	# map is ~1,400 draws and would fight the loading bar.)
	var warm_cam := Camera3D.new()
	warm_cam.far = 600.0
	map_root.add_child(warm_cam)
	warm_cam.position = Vector3(0, 34, 42)
	warm_cam.look_at(Vector3.ZERO, Vector3.UP)
	warm_cam.current = true
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	warm_cam.queue_free()
	tip_idx = (tip_idx + 1) % TIPS.size()
	_loading_tip.text = TIPS[tip_idx]
	_loading_status.text = "Weapons taiyaar…"
	var done := 0
	for job in gun_jobs:
		Player.prewarm_one(host, job[0], job[1], String(job[2]))
		done += 1
		if done % 6 == 0:
			tip_idx = (tip_idx + 1) % TIPS.size()
			_loading_tip.text = TIPS[tip_idx]
		await _loading_frac(0.52 + 0.22 * float(done) / maxi(gun_jobs.size(), 1))
	_loading_status.text = "Soldiers taiyaar…"
	done = 0
	for job in body_jobs:
		CharacterLook.prewarm_look_one(host, job)
		done += 1
		tip_idx = (tip_idx + 1) % TIPS.size()
		_loading_tip.text = TIPS[tip_idx]
		await _loading_frac(0.74 + 0.22 * float(done) / maxi(body_jobs.size(), 1))
	host.queue_free()
	_loading_status.text = "Match shuru!"
	var tw := create_tween()
	tw.tween_property(_loading_bar, "value", 100.0, 0.25)
	await tw.finished
	Sfx.play_ui("countdown_go", -8.0)
	_starting = false
	print("[LOAD] total_ms=", snappedf((Time.get_ticks_usec() - load_t0) / 1000.0, 0.1))
	main_ref.start_match(mode, map_root, map_info)

## Bar tracks real work (weighted fraction, capped at 96 until the
## final tween); one frame per job keeps the loading screen alive.
func _loading_frac(frac: float) -> void:
	_loading_bar.value = minf(96.0, 96.0 * frac)
	await get_tree().process_frame

func _build_searching() -> void:
	_searching = Control.new()
	_searching.set_anchors_preset(Control.PRESET_FULL_RECT)
	_searching.visible = false
	_searching.z_index = 80
	add_child(_searching)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.72)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_searching.add_child(bg)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(PANEL, 16, TEAL, 2))
	_place(panel, 0.5, 0.5, 520, 300)
	_searching.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)
	var t := _mk_label(vb, "ROOM DHOONDH RAHE HAIN", 26, TEAL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_searching_label = _mk_label(vb, "Connecting…", 20)
	_searching_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_searching_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(vb, "CANCEL", 22, Color(0.45, 0.16, 0.14, 0.95)).pressed.connect(func():
		_search_cancelled = true
		_searching.visible = false
		Net.leave()
		_room_status.text = "Join cancel kar diya.")

# ------------------------------------------------------------ panel base ----
func _panel_screen(sname: String, title: String, w := 820.0, h := 620.0) -> VBoxContainer:
	var s := _new_screen(sname)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(PANEL, 16, TEAL))
	_place(panel, 0.5, 0.53, w, h)
	s.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)
	var t := _mk_label(vb, title, 32, TEAL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var back := _mk_button(s, "◀ BACK", 20)
	_place(back, 0.08, 0.07, 150, 52)
	back.pressed.connect(func(): show_screen("lobby"))
	return vb

func _scroll(parent: VBoxContainer) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(vb)
	return vb

# --------------------------------------------------------------- profile ----
# v2.2: PUBG-style presentation — identity header (avatar/name/XP/tier),
# 4 big stat tiles (K/D, matches, win%, headshot%), mini-stat grid,
# collections bars, recent-match cards. Labels only, no story copy.
func _build_profile() -> void:
	var s := _new_screen("profile")
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(PANEL, 16, TEAL))
	_place(panel, 0.5, 0.52, 1060, 664)
	s.add_child(panel)
	var back := _mk_button(s, "◀ BACK", 20)
	_place(back, 0.08, 0.07, 150, 52)
	back.pressed.connect(func(): show_screen("lobby"))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 14)
	vb.add_child(title_row)
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 64
	title_row.add_child(spacer)
	var t := _mk_label(title_row, "PROFILE", 32, TEAL)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_account_status_label = _mk_label(title_row, "", 16, Color(1, 1, 1, 0.6))
	_account_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var acc_b := _mk_button(title_row, "ACCOUNT", 17)
	acc_b.custom_minimum_size = Vector2(150, 44)
	acc_b.pressed.connect(func(): show_screen("login"))
	_profile_head = VBoxContainer.new()
	vb.add_child(_profile_head)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 22)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(cols)
	_profile_rows = VBoxContainer.new()
	_profile_rows.add_theme_constant_override("separation", 10)
	_profile_rows.custom_minimum_size.x = 540
	cols.add_child(_profile_rows)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	_mk_label(right, "RECENT MATCHES", 19, TEAL)
	var hist_scroll := ScrollContainer.new()
	hist_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hist_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(hist_scroll)
	_history_rows = VBoxContainer.new()
	_history_rows.add_theme_constant_override("separation", 8)
	_history_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hist_scroll.add_child(_history_rows)

# Big stat tile: value / label / sub, centred.
func _stat_tile(parent: Node, value: String, label: String, sub: String, col: Color) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",
		UiKit.style(Color(0.13, 0.18, 0.25, 0.95), 10, Color(1, 1, 1, 0.16), 1))
	card.custom_minimum_size = Vector2(124, 92)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(card)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	card.add_child(vb)
	var v := _mk_label(vb, value, 32, col)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var l := _mk_label(vb, label, 13, Color(1, 1, 1, 0.6))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sb := _mk_label(vb, sub, 13, Color(1, 1, 1, 0.45))
	sb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

# Small label:value row in a flat chip.
func _mini_stat(parent: Node, label: String, value: String) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",
		UiKit.style(Color(0.10, 0.14, 0.20, 0.9), 8, Color(1, 1, 1, 0.10), 1))
	card.custom_minimum_size = Vector2(0, 40)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(card)
	var h := HBoxContainer.new()
	card.add_child(h)
	var l := _mk_label(h, label, 15, Color(1, 1, 1, 0.6))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var v := _mk_label(h, value, 18, Color.WHITE)
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _refresh_profile() -> void:
	if _profile_rows == null:
		return
	for c in _profile_head.get_children():
		c.queue_free()
	for c in _profile_rows.get_children():
		c.queue_free()
	for c in _history_rows.get_children():
		c.queue_free()
	var p := GS.profile
	var kills := int(p["kills"])
	var deaths := int(p["deaths"])
	var matches := int(p["matches"])
	var wins := int(p["wins"])
	var kd := float(kills) / float(maxi(deaths, 1))
	var win_pct := minf(100.0, 100.0 * float(wins) / float(maxi(matches, 1)))  # QA: clamp, inconsistent saves showed 800%
	var hs_pct := minf(100.0, 100.0 * float(int(p["headshots"])) / float(maxi(kills, 1)))
	var history: Array = p.get("history", [])
	# Career depth: totals from profile, falling back to history entries.
	var assists := int(p.get("assists", 0))
	var damage_total := int(p.get("damage_total", 0))
	var shots_fired := int(p.get("shots_fired", 0))
	var shots_hit := int(p.get("shots_hit", 0))
	var best_kills := 0
	var streak := 0
	var streak_open := true
	for entry in history:
		if not (entry is Dictionary):
			continue
		if assists == 0:
			assists += int(entry.get("assists", 0))
		if damage_total == 0:
			damage_total += int(entry.get("damage", 0))
		if shots_fired == 0:
			shots_fired += int(entry.get("shots_fired", 0))
			shots_hit += int(entry.get("shots_hit", 0))
		best_kills = maxi(best_kills, int(entry.get("kills", 0)))
		if streak_open:
			if String(entry.get("result", "")) == "WIN":
				streak += 1
			else:
				streak_open = false
	var accuracy := minf(100.0, 100.0 * float(shots_hit) / float(maxi(shots_fired, 1)))
	var avg_damage := float(damage_total) / float(maxi(matches, 1))
	var tier := "Bronze"
	var tier_col := Color(0.80, 0.55, 0.35)
	if wins >= 25:
		tier = "Diamond"
		tier_col = Color(0.55, 0.85, 1.0)
	elif wins >= 10:
		tier = "Platinum"
		tier_col = Color(0.75, 0.90, 0.92)
	elif wins >= 4:
		tier = "Gold"
		tier_col = Color(1.0, 0.80, 0.30)
	elif wins >= 1:
		tier = "Silver"
		tier_col = Color(0.80, 0.83, 0.88)
	var display_name := String(p["name"]).strip_edges()
	if display_name == "":
		display_name = "Player"
	# ---- identity header card
	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel",
		UiKit.style(Color(0.10, 0.16, 0.22, 0.95), 12, Color(1, 1, 1, 0.18), 1))
	_profile_head.add_child(head)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 16)
	head.add_child(hh)
	var avatar := PanelContainer.new()
	avatar.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.35, 0.38, 0.95), 10, TEAL, 2))
	avatar.custom_minimum_size = Vector2(76, 76)
	hh.add_child(avatar)
	var avatar_ic := UiKit.make_icon("person")
	avatar_ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	avatar.add_child(avatar_ic)
	var id_box := VBoxContainer.new()
	id_box.add_theme_constant_override("separation", 2)
	id_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hh.add_child(id_box)
	_mk_label(id_box, display_name, 30, Color.WHITE)
	_mk_label(id_box, "ID " + String(p["id"]) + "   ·   Lv." + str(p["level"]), 16, Color(1, 1, 1, 0.65))
	var xp := GS.xp_progress()
	var xp_row := HBoxContainer.new()
	xp_row.add_theme_constant_override("separation", 10)
	id_box.add_child(xp_row)
	var xp_bar := ProgressBar.new()
	xp_bar.min_value = 0
	xp_bar.max_value = 100
	xp_bar.value = float(xp["frac"]) * 100.0
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(300, 14)
	xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xp_bar.add_theme_stylebox_override("background", UiKit.style(Color(0, 0, 0, 0.6), 5))
	xp_bar.add_theme_stylebox_override("fill", UiKit.style(ACCENT, 5))
	xp_row.add_child(xp_bar)
	_mk_label(xp_row, _fmt_num(int(xp["xp"])) + " / " + _fmt_num(int(xp["needed"])) + " XP", 15, Color(1, 1, 1, 0.75))
	var tier_box := VBoxContainer.new()
	tier_box.add_theme_constant_override("separation", 0)
	hh.add_child(tier_box)
	var tier_l := _mk_label(tier_box, tier.to_upper(), 28, tier_col)
	tier_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var tier_sub := _mk_label(tier_box, "TIER", 13, Color(1, 1, 1, 0.55))
	tier_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var cur_l := _mk_label(tier_box, "⬢ " + _fmt_num(int(p["coins"])) + "    ◆ " + _fmt_num(int(p["gems"])), 16, Color(1, 0.85, 0.45))
	cur_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# ---- big stat tiles
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", 10)
	_profile_rows.add_child(tiles)
	_stat_tile(tiles, "%.2f" % kd, "K/D", str(kills) + " K · " + str(deaths) + " D", ACCENT)
	_stat_tile(tiles, str(matches), "MATCHES", str(wins) + " wins", Color.WHITE)
	_stat_tile(tiles, "%.0f%%" % win_pct, "WIN RATE", "streak " + str(streak), Color(0.45, 0.95, 0.55))
	_stat_tile(tiles, "%.0f%%" % hs_pct, "HEADSHOT", str(p["headshots"]) + " kills", Color(1, 0.85, 0.45))
	# ---- mini stats grid
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	_profile_rows.add_child(grid)
	_mini_stat(grid, "KILLS", _fmt_num(kills))
	_mini_stat(grid, "DEATHS", _fmt_num(deaths))
	_mini_stat(grid, "ASSISTS", _fmt_num(assists))
	_mini_stat(grid, "ACCURACY", ("%.0f%%" % accuracy) if shots_fired > 0 else "—")
	_mini_stat(grid, "AVG DAMAGE", _fmt_num(int(round(avg_damage))) if damage_total > 0 else "—")
	_mini_stat(grid, "BEST KILLS", str(best_kills) if best_kills > 0 else "—")
	# ---- collections bars
	_mk_label(_profile_rows, "COLLECTIONS", 17, TEAL)
	var owned: Array = GS.inventory_owned()
	var rarity_counts := {}
	var col_grid := GridContainer.new()
	col_grid.columns = 2
	col_grid.add_theme_constant_override("h_separation", 18)
	col_grid.add_theme_constant_override("v_separation", 6)
	_profile_rows.add_child(col_grid)
	for cat in InventoryData.CATEGORIES:
		var items := InventoryData.items_in(String(cat["id"]))
		var have := 0
		for it in items:
			if owned.has(String(it["id"])):
				have += 1
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col_grid.add_child(row)
		var a := _mk_label(row, String(cat["label"]), 14, Color(1, 1, 1, 0.65))
		a.custom_minimum_size.x = 104
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = maxi(items.size(), 1)
		bar.value = have
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(88, 12)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.add_theme_stylebox_override("background", UiKit.style(Color(0, 0, 0, 0.55), 5))
		bar.add_theme_stylebox_override("fill", UiKit.style(TEAL, 5))
		row.add_child(bar)
		_mk_label(row, "%d/%d" % [have, items.size()], 14,
			TEAL if have == items.size() else Color.WHITE)
	for id in owned:
		var it := InventoryData.get_item(String(id))
		if not it.is_empty():
			var r := String(it.get("rarity", "aam"))
			rarity_counts[r] = int(rarity_counts.get(r, 0)) + 1
	var rarity_line := ""
	for r in ["legend", "shahi", "khas", "aam"]:
		if int(rarity_counts.get(r, 0)) > 0:
			rarity_line += InventoryData.rarity_label(r) + " ×" + str(rarity_counts[r]) + "   "
	_mk_label(_profile_rows, rarity_line.strip_edges(), 15, Color(1, 0.85, 0.45))
	# ---- recent match cards
	if history.is_empty():
		var none := _mk_label(_history_rows, "NO MATCHES", 18, Color(1, 1, 1, 0.45))
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for entry in history:
		if not (entry is Dictionary):
			continue
		var result := String(entry.get("result", "—"))
		var win := result == "WIN"
		var col := Color(0.45, 0.95, 0.55) if win else Color(0.95, 0.45, 0.40)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel",
			UiKit.style(Color(0.10, 0.14, 0.20, 0.92), 10, Color(col.r, col.g, col.b, 0.45), 1))
		_history_rows.add_child(card)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		card.add_child(h)
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel",
			UiKit.style(Color(col.r * 0.35, col.g * 0.35, col.b * 0.35, 0.95), 7, col, 1))
		chip.custom_minimum_size = Vector2(62, 34)
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(chip)
		var chip_l := _mk_label(chip, result, 16, col)
		chip_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var score_l := _mk_label(h, String(entry.get("score", "")), 24, Color.WHITE)
		score_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var det := VBoxContainer.new()
		det.add_theme_constant_override("separation", 0)
		det.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(det)
		var kda := "K %d · D %d" % [int(entry.get("kills", 0)), int(entry.get("deaths", 0))]
		if int(entry.get("assists", 0)) > 0:
			kda += " · A %d" % int(entry["assists"])
		_mk_label(det, kda, 16, Color(1, 1, 1, 0.9))
		var sub := ""
		if int(entry.get("damage", 0)) > 0:
			sub += "DMG " + _fmt_num(int(entry["damage"]))
		if int(entry.get("accuracy", 0)) > 0:
			sub += ("   " if sub != "" else "") + "ACC %d%%" % int(entry["accuracy"])
		_mk_label(det, sub if sub != "" else "—", 14, Color(1, 1, 1, 0.55))
		if String(entry.get("date", "")) != "":
			var date_l := _mk_label(h, String(entry["date"]), 14, Color(1, 1, 1, 0.5))
			date_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_account_status_label.text = UiKit.account_status(get_tree())

# -------------------------------------------------------------- settings ----
# Settings labels: "English|Roman Urdu" — language setting switches live.
var _lang_controls: Array = []  # [{node, en, ur}]

func _lang() -> String:
	return String(GS.settings.get("language", "en"))

func _reg_lang(node: Control, title: String) -> String:
	var parts := title.split("|", false, 1)
	var en := parts[0]
	var ur := parts[1] if parts.size() > 1 else en
	_lang_controls.append({"node": node, "en": en, "ur": ur})
	return ur if _lang() == "ur" else en

func _refresh_language() -> void:
	for e in _lang_controls:
		var n: Control = e["node"]
		if is_instance_valid(n):
			n.text = String(e["ur"]) if _lang() == "ur" else String(e["en"])

func _note(parent: VBoxContainer, title: String) -> void:
	var l := _mk_label(parent, "", 16, Color(1, 1, 1, 0.6))
	l.text = _reg_lang(l, title)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _build_settings() -> void:
	var vb := _panel_screen("settings", "SETTINGS", 1020, 630)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	vb.add_child(tabs)
	var pages := {}
	var tab_buttons := {}
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var tab_titles := {"Basic": "Basic|Bunyadi", "Controls": "Controls|Control",
		"Sensitivity": "Sensitivity|Hassasiyat", "Graphics": "Graphics|Graphics",
		"Audio": "Audio|Awaz", "Crosshair": "Crosshair|Nishana",
		"Pick-Up": "Pick-Up|Uthana"}
	for tab_name in ["Basic", "Controls", "Sensitivity", "Graphics", "Audio", "Crosshair", "Pick-Up"]:
		var page := VBoxContainer.new()
		page.add_theme_constant_override("separation", 10)
		page.visible = tab_name == "Basic"
		content.add_child(page)
		pages[tab_name] = page
		var b := _mk_button(tabs, "", 17)
		b.text = _reg_lang(b, String(tab_titles[tab_name]))
		b.custom_minimum_size = Vector2(132, 46)
		tab_buttons[tab_name] = b
		var tn: String = tab_name
		b.pressed.connect(func():
			for k in pages:
				pages[k].visible = k == tn
				tab_buttons[k].modulate = Color(1.3, 1.15, 0.8) if k == tn else Color.WHITE)
	tab_buttons["Basic"].modulate = Color(1.3, 1.15, 0.8)

	# --- Basic ---
	var basic: VBoxContainer = pages["Basic"]
	_note(basic, "Player name|Khiladi ka naam")
	var name_edit := LineEdit.new()
	name_edit.max_length = 16  # QA v0.8: unbounded names overflowed header/plate
	name_edit.text = String(GS.profile["name"])
	name_edit.add_theme_font_size_override("font_size", 22)
	name_edit.text_changed.connect(func(t):
		GS.profile["name"] = t
		GS.save()
		_refresh_lobby_header())
	basic.add_child(name_edit)
	_add_option(basic, "Language|Zuban", "language", ["en", "ur"],
		func(_v): _refresh_language(), ["English", "Urdu (Roman)"])
	_add_check(basic, "Aim assist|Nishana madad", "aim_assist")
	_add_check(basic, "Peek & Fire (hold peek = fire too)|Peek & Fire (peek dabao = fire bhi)", "peek_fire")
	_add_option(basic, "Peek mode|Peek tareeqa", "peek_mode", ["hold", "tap"],
		Callable(), ["Hold", "Tap toggle"])
	# v3.2: look_mode was pause-panel only; seed + row in lobby too.
	if not GS.settings.has("look_mode"):
		GS.settings["look_mode"] = "pubg_halves"
	_add_option(basic, "Look / aim halves|Look / aim halves", "look_mode",
		["pubg_halves", "classic"], Callable(),
		["Halves (right aim, left camera)", "Classic (right side aim)"])
	_add_check(basic, "Left fire button (claw)|Left fire button (claw)", "left_fire")
	_add_check(basic, "Left fire always on (off = hides in ADS)|Left fire hamesha on (off = ADS mein chhupe)", "left_fire_always")
	_add_check(basic, "ADS hold (off = tap toggle)|ADS hold (off = tap toggle)", "", func(on): GS.settings["ads_mode"] = "hold" if on else "tap", String(GS.settings["ads_mode"]) == "hold")
	_add_check(basic, "FPP camera (off = TPP)|FPP camera (off = TPP)", "fpp", func(_on): _refresh_mode_card())
	_add_slider(basic, "Camera FOV|Camera FOV", "fov", 60.0, 100.0)
	_add_slider(basic, "Camera height (m)|Camera unchai (m)", "camera_height", -0.3, 0.5)
	_add_option(basic, "Gyroscope|Gyroscope", "gyro_mode", ["off", "scope", "always"],
		Callable(), ["Off", "Scope only", "Always"])
	# v1.6.0: match settings complete in lobby too (were pause/HUD-only):
	# auto-vault + throw mode join damage numbers + bot difficulty here.
	# Seed defaults first — these keys live outside game_state defaults
	# (player.gd/hud.gd own them) and _add_check indexes the dict.
	if not GS.settings.has("auto_vault"):
		GS.settings["auto_vault"] = true
	if not GS.settings.has("throw_mode"):
		GS.settings["throw_mode"] = "auto"
	_add_check(basic, "Auto-vault (sprint into cover)|Auto-vault (cover par chadho)", "auto_vault")
	_add_option(basic, "Grenade throw mode|Grenade phenkna", "throw_mode",
		["auto", "under", "over"], Callable(),
		["Auto (aim decides)", "Underhand (roll)", "Overhand (lob)"])
	_add_check(basic, "Damage numbers (floating)|Damage number (udte hue)", "damage_numbers")
	_add_check(basic, "Hitmarker (hit ticks)|Hitmarker (nishan ke tick)", "hitmarker")
	_add_option(basic, "Bot difficulty|Bot mushkil", "bot_difficulty",
		["easy", "normal", "hard"], Callable(), ["Easy", "Normal", "Hard"])
	_add_check(basic, "Show FPS counter|FPS counter dikhao", "show_fps")
	# v4.1 display toggles (Omer): kuch select na ho to simple character
	for spec in [["Weapon haath mein dikhao", "show_lobby_weapon"],
			["Helmet dikhao", "show_lobby_helmet"],
			["Vest / backpack dikhao", "show_lobby_vest_bag"]]:
		var key: String = spec[1]
		_add_check(basic, spec[0], key, func(_on):
			if _preview: _preview.apply_equipment()
			if _inv_preview: _inv_preview.apply_equipment())

	# --- Controls ---
	var controls: VBoxContainer = pages["Controls"]
	_add_option(controls, "Layout preset (applies to active slot)|Layout preset (active slot par)", "layout_preset", ["classic", "arena", "claw"], func(v):
		GS.apply_layout_preset(String(v))
		_sync_check("left_fire")
		UiKit.toast(self, "Preset '" + String(v) + "' lag gaya (slot " + str(GS.active_layout_slot()) + ")."))
	var slot_row := HBoxContainer.new()
	slot_row.add_theme_constant_override("separation", 8)
	controls.add_child(slot_row)
	_slot_label = _mk_label(slot_row, "", 19, Color(1, 1, 1, 0.8))
	_slot_label.custom_minimum_size.x = 300
	for slot in [1, 2, 3]:
		var sb := _mk_button(slot_row, "SLOT " + str(slot), 18)
		sb.custom_minimum_size = Vector2(110, 46)
		var sl: int = slot
		sb.pressed.connect(func():
			GS.set_active_layout_slot(sl)
			_refresh_slot_label()
			UiKit.toast(self, "Layout slot " + str(sl) + " active."))
	_refresh_slot_label()
	var customize := _mk_button(controls, "✥  CUSTOMIZE HUD LAYOUT (drag / resize / opacity)", 22, ACCENT)
	customize.custom_minimum_size.y = 62
	customize.pressed.connect(func():
		var editor := Control.new()
		editor.set_script(HudEditorScript)
		editor.z_index = 70
		add_child(editor)
		editor.open()
		editor.closed.connect(func():
			_refresh_slot_label()
			UiKit.toast(self, "HUD layout save ho gaya — agle match mein lagega.")))
	var reset_b := _mk_button(controls, "Reset active slot to default", 18, Color(0.45, 0.16, 0.14, 0.95))
	reset_b.pressed.connect(func():
		GS.reset_hud_layout(GS.active_layout_slot())
		UiKit.toast(self, "Slot " + str(GS.active_layout_slot()) + " default par reset."))
	_add_slider(controls, "Button opacity (all buttons)|Button shaffafiyat (sab)", "button_opacity", 0.25, 1.0,
		func(v): GS.set_all_button_opacity(v))
	_add_slider(controls, "Button size (global)|Button size (sab)", "button_scale", 0.7, 1.4)
	_add_slider(controls, "Joystick deadzone|Joystick deadzone", "joystick_deadzone", 0.0, 0.35)
	_note(controls, "PC: WASD move · Mouse look · LMB fire · RMB ADS · Q/E peek · C crouch · Z prone · R reload · 1-7 weapons · G grenade")

	# --- Sensitivity ---
	var sens: VBoxContainer = pages["Sensitivity"]
	_note(sens, "Camera / ADS / gyro sensitivity — each scope separate.|Camera / ADS / gyro hassasiyat — har scope alag.")
	_add_slider(sens, "Camera (TPP no scope)|Camera (TPP bina scope)", "sens_tpp", 0.2, 2.5)
	_add_slider(sens, "ADS red dot / holo|ADS red dot / holo", "sens_reddot", 0.1, 1.5)
	_add_slider(sens, "ADS 2x|ADS 2x", "sens_2x", 0.1, 1.2)
	_add_slider(sens, "ADS 4x|ADS 4x", "sens_4x", 0.05, 1.0)
	_add_slider(sens, "ADS 8x|ADS 8x", "sens_8x", 0.05, 0.8)
	_add_slider(sens, "Gyroscope sensitivity|Gyroscope hassasiyat", "gyro_sens", 0.5, 6.0)
	_add_check(sens, "Invert gyro horizontal|Gyro ulta (dayein-bayein)", "gyro_invert_x")
	_add_check(sens, "Invert gyro vertical|Gyro ulta (upar-neeche)", "gyro_invert_y")
	_add_slider(sens, "Sprint sensitivity (joystick)|Sprint hassasiyat (joystick)", "sprint_sensitivity", 0.7, 1.4)

	# --- Graphics ---
	var gfx: VBoxContainer = pages["Graphics"]
	_add_option(gfx, "Quality tier|Quality tier", "graphics_tier", ["Smooth", "Balanced", "HD", "HDR", "Ultra HD"], func(_v): GS.apply_graphics())
	_add_option(gfx, "Frame rate|Frame rate", "fps_cap", [30, 60, 90, 120], func(_v): GS.apply_graphics())
	_add_option(gfx, "Anti-aliasing|Anti-aliasing", "aa", ["Auto", "Off", "FXAA", "MSAA2", "MSAA4", "MSAA8"], func(_v): GS.apply_graphics())
	_add_option(gfx, "Render scale|Render scale", "render_scale", ["Auto", "70%", "85%", "100%"], func(_v): GS.apply_graphics())
	_add_option(gfx, "Style|Style", "style", ["Classic", "Colorful", "Realistic", "Movie"])
	_add_check(gfx, "Shadows|Saaye (shadows)", "shadows")
	_add_slider(gfx, "Brightness|Roshni (brightness)", "brightness", 0.6, 1.4)
	_note(gfx, "Everything applies live — style/shadows/brightness update inside the match too.|Sab foran lagta hai — style/saaye/roshni match ke andar bhi badal jate hain.")

	# --- Audio ---
	var audio: VBoxContainer = pages["Audio"]
	_add_slider(audio, "Master volume|Master awaz", "master_volume", 0.0, 1.0, func(_v): GS.apply_audio())
	_add_slider(audio, "SFX volume (gunshots)|SFX awaz (goliyan)", "sfx_volume", 0.0, 1.0, func(_v): GS.apply_audio())
	_add_slider(audio, "Music volume|Music awaz", "music_volume", 0.0, 1.0, func(_v): GS.apply_audio())
	_add_slider(audio, "UI volume (button clicks)|UI awaz (button click)", "ui_volume", 0.0, 1.0, func(_v): GS.apply_audio())
	_add_check(audio, "Mute SFX|SFX band karo", "sfx_mute", func(_on): GS.apply_audio())
	_add_check(audio, "Mute music|Music band karo", "music_mute", func(_on): GS.apply_audio())
	_add_check(audio, "Mute UI sounds|UI awaz band karo", "ui_mute", func(_on): GS.apply_audio())
	var test_row := HBoxContainer.new()
	test_row.add_theme_constant_override("separation", 10)
	audio.add_child(test_row)
	_mk_button(test_row, "TEST CLICK", 18).pressed.connect(func(): Sfx.play_ui("ui_click", -8.0))
	var gun_test := _mk_button(test_row, "TEST GUNSHOT", 18)
	gun_test.set_meta("no_click", true)
	gun_test.pressed.connect(func(): Sfx.play("shot_ar", -7.0))
	var music_test := _mk_button(test_row, "LOBBY MUSIC ON/OFF", 18)
	music_test.set_meta("no_click", true)
	music_test.pressed.connect(func():
		if Sfx.lobby_music_playing():
			Sfx.stop_lobby_music()
		else:
			Sfx.start_lobby_music())

	# --- Crosshair ---
	var cross: VBoxContainer = pages["Crosshair"]
	_crosshair_preview = Control.new()
	_crosshair_preview.custom_minimum_size = Vector2(0, 130)
	cross.add_child(_crosshair_preview)
	_add_option(cross, "Colour|Rang", "crosshair_color",
		["green", "red", "cyan", "yellow", "white", "orange", "magenta"],
		func(_v): _refresh_crosshair_preview())
	_add_option(cross, "Style|Style", "crosshair_style",
		["cross", "dot", "circle", "cross_dot"], func(_v): _refresh_crosshair_preview(),
		["Cross", "Dot", "Circle", "Cross + Dot"])
	_add_slider(cross, "Size|Size", "crosshair_size", 0.5, 2.0, func(_v): _refresh_crosshair_preview())
	_add_slider(cross, "Opacity|Shaffafiyat", "crosshair_opacity", 0.2, 1.0, func(_v): _refresh_crosshair_preview())
	_add_slider(cross, "Thickness|Motai", "crosshair_thickness", 0.5, 3.0, func(_v): _refresh_crosshair_preview())
	_refresh_crosshair_preview()

	# --- Pick-Up ---
	var pick: VBoxContainer = pages["Pick-Up"]
	_note(pick, "Centre P-249 pickup settings.|Centre P-249 uthane ki settings.")
	_add_check(pick, "Auto pick-up (walk over)|Auto uthao (upar se guzro)", "auto_pickup")
	_add_check(pick, "Auto-equip picked weapon|Uthai banduq foran haath mein", "pickup_auto_equip")
	_add_option(pick, "Pick-up style|Uthane ka tareeqa", "pickup_style",
		["auto", "tap"], Callable(), ["Auto", "Tap button"])
	_add_check(pick, "Auto-equip better attachments|Behtar attachment khud lagao", "auto_equip_attachments")
	_add_slider(pick, "Pick-up range (m)|Uthane ki doori (m)", "pickup_range", 1.0, 4.0)
	_note(pick, "All pick-up settings apply in-match (LMG + ammo + frag pickups).|Saari pick-up settings match mein lagti hain (LMG + ammo + frag).")

func _refresh_slot_label() -> void:
	if _slot_label:
		_slot_label.text = "Active layout slot: " + str(GS.active_layout_slot())

func _refresh_crosshair_preview() -> void:
	if _crosshair_preview == null:
		return
	for c in _crosshair_preview.get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.24, 0.30)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crosshair_preview.add_child(bg)
	var op := clampf(float(GS.settings.get("crosshair_opacity", 0.95)), 0.1, 1.0)
	var colors := {"green": Color(0.4, 1, 0.4, op), "red": Color(1, 0.25, 0.2, op),
		"cyan": Color(0.3, 0.95, 1, op), "yellow": Color(1, 0.9, 0.3, op),
		"white": Color(1, 1, 1, op), "orange": Color(1, 0.55, 0.1, op),
		"magenta": Color(1, 0.25, 0.9, op)}
	var col: Color = colors.get(String(GS.settings.get("crosshair_color", "green")), Color.GREEN)
	var size := float(GS.settings.get("crosshair_size", 1.0))
	var thick := clampf(float(GS.settings.get("crosshair_thickness", 1.0)), 0.5, 3.0)
	var style := String(GS.settings.get("crosshair_style", "cross"))
	if style == "cross" or style == "cross_dot":
		var ht := 2.0 * thick
		for rect in [[-28, -ht, 20, 2 * ht], [8, -ht, 20, 2 * ht], [-ht, -28, 2 * ht, 20], [-ht, 8, 2 * ht, 20]]:
			var c := ColorRect.new()
			c.color = col
			c.anchor_left = 0.5
			c.anchor_top = 0.5
			c.anchor_right = 0.5
			c.anchor_bottom = 0.5
			c.offset_left = rect[0] * size
			c.offset_top = rect[1] * size
			c.offset_right = (rect[0] + rect[2]) * size
			c.offset_bottom = (rect[1] + rect[3]) * size
			_crosshair_preview.add_child(c)
	if style != "cross":
		var l := _mk_label(_crosshair_preview, "○" if style == "circle" else "•", int(54 * size), col)
		_place(l, 0.5, 0.5, 200, 70)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _add_check(parent: VBoxContainer, title: String, key: String, on_change := Callable(), initial := false) -> void:
	var cb := CheckBox.new()
	cb.text = _reg_lang(cb, title)
	cb.button_pressed = bool(GS.settings[key]) if key != "" else initial
	cb.add_theme_font_size_override("font_size", 20)
	cb.toggled.connect(func(on):
		Sfx.play_ui("ui_tab", -13.0)
		if key != "":
			GS.settings[key] = on
		if on_change.is_valid():
			on_change.call(on)
		GS.save())
	parent.add_child(cb)
	if key != "":
		_checks[key] = cb

func _sync_check(key: String) -> void:
	if _checks.has(key):
		(_checks[key] as CheckBox).set_pressed_no_signal(bool(GS.settings.get(key, false)))

func _add_option(parent: VBoxContainer, title: String, key: String, options: Array, on_change := Callable(), labels: Array = []) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := _mk_label(row, "", 19, Color(1, 1, 1, 0.7))
	l.text = _reg_lang(l, title)
	l.custom_minimum_size.x = 340
	var ob := OptionButton.new()
	for i in range(options.size()):
		ob.add_item(String(labels[i]) if i < labels.size() else str(options[i]))
	var cur = GS.settings.get(key)
	var idx := options.find(cur)
	if idx < 0:  # JSON float vs int etc.
		for i in range(options.size()):
			if str(options[i]) == str(cur) or (options[i] is int and cur is float and int(cur) == options[i]):
				idx = i
				break
	ob.selected = maxi(0, idx)
	ob.add_theme_font_size_override("font_size", 20)
	ob.custom_minimum_size.x = 240
	ob.item_selected.connect(func(i):
		Sfx.play_ui("ui_tab", -13.0)
		GS.settings[key] = options[i]
		if on_change.is_valid():
			on_change.call(options[i])
		GS.save())
	row.add_child(ob)

func _add_slider(vb: VBoxContainer, title: String, key: String, mn: float, mx: float, on_change := Callable()) -> void:
	var row := HBoxContainer.new()
	vb.add_child(row)
	var l := _mk_label(row, "", 19, Color(1, 1, 1, 0.7))
	l.text = _reg_lang(l, title)
	l.custom_minimum_size.x = 340
	var slider := HSlider.new()
	slider.min_value = mn
	slider.max_value = mx
	slider.step = 0.05
	slider.value = float(GS.settings[key])
	slider.custom_minimum_size = Vector2(320, 36)
	row.add_child(slider)
	var val := _mk_label(row, "%.2f" % slider.value, 19)
	slider.drag_ended.connect(func(_changed): Sfx.play_ui("ui_tab", -15.0))
	slider.value_changed.connect(func(v):
		GS.settings[key] = v
		val.text = "%.2f" % v
		if on_change.is_valid():
			on_change.call(v)
		GS.save())

# --------------------------------------------------------------- friends ----
func _build_friends() -> void:
	var vb := _panel_screen("friends", "FRIENDS", 820, 620)
	_friends_rows = _scroll(vb)
	var row := HBoxContainer.new()
	vb.add_child(row)
	var edit := LineEdit.new()
	edit.placeholder_text = "Friend name…"
	edit.add_theme_font_size_override("font_size", 22)
	edit.custom_minimum_size.x = 420
	row.add_child(edit)
	var add := _mk_button(row, "ADD FRIEND", 20, ACCENT)
	add.set_meta("no_click", true)
	add.pressed.connect(func():
		if GS.add_friend(edit.text):
			Sfx.play_ui("ui_confirm", -10.0)
			edit.text = ""
			_refresh_friends()
			UiKit.toast(self, "ADDED ✓")
		else:
			Sfx.play_ui("ui_error", -11.0)
			UiKit.toast(self, "NAME EMPTY / DUPLICATE"))

func _refresh_friends() -> void:
	if _friends_rows == null:
		return
	_wire_clicks(self)
	for c in _friends_rows.get_children():
		c.queue_free()
	if GS.friends.is_empty():
		# Bare empty state (standing UI rule): icon + label, nothing else.
		var icon := _mk_label(_friends_rows, "◉", 54, Color(1, 1, 1, 0.25))
		icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var none := _mk_label(_friends_rows, "NO FRIENDS", 20, Color(1, 1, 1, 0.45))
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	_mk_label(_friends_rows, str(GS.friends.size()) + " FRIENDS", 15, Color(1, 1, 1, 0.55))
	for fr in GS.friends:
		var fname := String(fr.get("name", ""))
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel",
			UiKit.style(Color(0.10, 0.14, 0.20, 0.92), 10, Color(1, 1, 1, 0.14), 1))
		_friends_rows.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)
		var avatar := PanelContainer.new()
		avatar.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.35, 0.38, 0.95), 10, TEAL, 1))
		avatar.custom_minimum_size = Vector2(52, 52)
		row.add_child(avatar)
		var initial := _mk_label(avatar, fname.left(1).to_upper(), 26, Color.WHITE)
		initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var name_box := VBoxContainer.new()
		name_box.add_theme_constant_override("separation", 0)
		name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_box)
		_mk_label(name_box, fname, 22)
		_mk_label(name_box, "○ OFFLINE · LAN", 14, Color(1, 1, 1, 0.55))
		var remove := _mk_button(row, "✕ REMOVE", 16, Color(0.45, 0.16, 0.14, 0.95))
		remove.custom_minimum_size = Vector2(140, 48)
		remove.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var n := fname
		remove.set_meta("no_click", true)
		remove.pressed.connect(func():
			Sfx.play_ui("ui_back", -11.0)
			GS.remove_friend(n)
			_refresh_friends()
			UiKit.toast(self, "REMOVED · " + n))

# ---------------------------------------------------------------- armory ----
func _build_armory() -> void:
	var vb := _panel_screen("armory", "ARMORY — LOADOUT", 1080, 630)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(cols)
	var list_scroll := ScrollContainer.new()
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(list_scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list_scroll.add_child(list)
	for id in Weapons.LOADOUT + ["buzzsaw"]:
		var d := Weapons.get_data(id)
		var b := _mk_button(list, "", 19, PANEL)
		b.custom_minimum_size = Vector2(308, 48)
		_armory_cards[id] = b
		var name_l := _mk_label(b, String(d["name"]), 20, Color.WHITE)
		name_l.offset_left = 16
		name_l.offset_top = 4
		name_l.offset_right = 300
		name_l.offset_bottom = 30
		name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var dps_i := int(float(d["damage"]) * int(d["pellets"]) / float(d["interval"]))
		var sub_l := _mk_label(b, String(d["kind"]).to_upper() + "   ·   DPS " + str(dps_i) +
			"   ·   DMG " + str(int(d["damage"])) + (("×" + str(d["pellets"])) if int(d["pellets"]) > 1 else ""),
			14, Color(1, 1, 1, 0.6))
		sub_l.offset_left = 16
		sub_l.offset_top = 29
		sub_l.offset_right = 300
		sub_l.offset_bottom = 52
		sub_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if id == "buzzsaw":
			var star := _mk_label(b, "★", 20, Color(1, 0.80, 0.30))
			star.offset_left = 268
			star.offset_top = 6
			star.offset_right = 300
			star.offset_bottom = 34
			star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var wid: String = id
		b.set_meta("no_click", true)
		b.pressed.connect(func():
			Sfx.play("weapon_switch", -13.0, randf_range(0.96, 1.05))
			_select_armory(wid))
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	# 3D gun preview
	var container := SubViewportContainer.new()
	container.stretch = true
	container.custom_minimum_size = Vector2(0, 104)  # v4.7: scope row scroll-cut tha
	right.add_child(container)
	var vp := SubViewport.new()
	vp.size = Vector2i(640, 240)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(vp)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.25, 2.2)
	vp.add_child(cam)
	cam.look_at(Vector3.ZERO)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, -30, 0)
	light.light_energy = 2.4
	vp.add_child(light)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.9)
	env.ambient_light_energy = 1.25
	we.environment = env
	vp.add_child(we)
	_armory_gun_root = Node3D.new()
	vp.add_child(_armory_gun_root)
	var detail_scroll := ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(detail_scroll)
	_armory_detail = VBoxContainer.new()
	_armory_detail.add_theme_constant_override("separation", 4)
	_armory_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.add_child(_armory_detail)

func _select_armory(wid: String) -> void:
	_armory_selected = wid
	for cid in _armory_cards:
		var card := _armory_cards[cid] as Button
		var sel: bool = cid == wid
		var bg := Color(0.30, 0.20, 0.10, 0.97) if sel else (Color(0.35, 0.24, 0.08, 0.95) if cid == "buzzsaw" else PANEL)
		card.add_theme_stylebox_override("normal",
			UiKit.style(bg, 10, ACCENT if sel else Color(1, 1, 1, 0.18), 2 if sel else 1))
		card.add_theme_stylebox_override("hover",
			UiKit.style(bg.lightened(0.12), 10, ACCENT, 2))
	if _armory_gun_root:
		_armory_gun_root.rotation.y = 0.0  # start at side profile
	if _armory_detail == null:
		return
	for c in _armory_detail.get_children():
		c.queue_free()
	for c in _armory_gun_root.get_children():
		c.queue_free()
	var d := Weapons.get_data(wid)
	# gun model, auto-fitted by AABB, gun-skin tint applied
	var packed = load(String(d["model"]))
	if packed:
		var inst: Node3D = packed.instantiate()
		var aabb := _local_aabb(inst)
		var s := 4.4 / maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z)) if aabb.size.length() > 0.01 else 0.3
		var offset := Node3D.new()
		offset.position = -aabb.get_center()
		offset.add_child(inst)
		var orient := Node3D.new()
		orient.rotation.y = float(d.get("view_rot_y", PI / 2.0)) - PI / 2.0
		orient.scale = Vector3.ONE * s
		orient.add_child(offset)
		_armory_gun_root.add_child(orient)
		# fitted attachments only (same selection the match builds) +
		# this gun's equipped skin finish, full pattern not a tint
		var sel := {}
		for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
			sel[slot] = GS.get_attachment(wid, slot)
		Player._apply_attachment_meshes(inst, d, wid, sel)
		WeaponSkins.apply(inst, GS.weapon_skin_equipped(wid))
	var dps := float(d["damage"]) * int(d["pellets"]) / float(d["interval"])
	var title := _mk_label(_armory_detail, String(d["name"]) + "  ·  " + String(d["kind"]).to_upper() +
		("   ★ CENTRE SPAWN" if wid == "buzzsaw" else ""), 26, Color(1, 0.85, 0.45) if wid == "buzzsaw" else Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# v4.1 loadout (Omer): max 4 primary + pistol + melee, attachments
	# yahin lobby mein laga kar match jao. Toggle yahan se.
	var lo := GS.loadout_data()
	var lo_row := HBoxContainer.new()
	lo_row.add_theme_constant_override("separation", 8)
	lo_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_armory_detail.add_child(lo_row)
	if wid in Weapons.PRIMARY_IDS:
		var in_lo: bool = wid in lo["primaries"]
		var lb := _mk_button(lo_row, ("✓ LOADOUT MEIN HAI — HATAO" if in_lo
			else "+ LOADOUT MEIN DALO (%d/4)" % (lo["primaries"] as Array).size()),
			17, Color(0.10, 0.35, 0.30, 0.95) if in_lo else ACCENT)
		lb.set_meta("no_click", true)
		lb.pressed.connect(func():
			var err := GS.toggle_loadout_primary(wid)
			if err != "":
				Sfx.play_ui("ui_error", -10.0)
				UiKit.toast(self, err.to_upper())
			else:
				Sfx.play_ui("ui_equip", -10.0)
			_select_armory(wid))
	elif wid in Weapons.PISTOL_IDS or wid in Weapons.MELEE_IDS:
		var cur_side: bool = wid == String(lo["pistol"]) \
			or wid == String(lo["melee"])
		var sb2 := _mk_button(lo_row, ("✓ LOADOUT SIDEARM/MELEE" if cur_side
			else "LOADOUT MEIN SET KARO"), 17,
			Color(0.10, 0.35, 0.30, 0.95) if cur_side else ACCENT)
		sb2.set_meta("no_click", true)
		sb2.pressed.connect(func():
			GS.set_loadout_sidearm(wid)
			Sfx.play_ui("ui_equip", -10.0)
			_select_armory(wid))
	else:
		_mk_label(lo_row, "★ Centre spawn gun — loadout mein nahi aata",
			15, Color(1, 1, 1, 0.65))
	var lo_names: Array = []
	for pid in lo["primaries"]:
		lo_names.append(String(Weapons.get_data(String(pid))["name"]).split(" ")[0])
	_mk_label(_armory_detail, "LOADOUT: " + " · ".join(lo_names)
		+ "  +  " + String(Weapons.get_data(String(lo["pistol"]))["name"]).split(" ")[0]
		+ "  +  " + String(Weapons.get_data(String(lo["melee"]))["name"]),
		15, TEAL).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Attachment preview deltas (persisted per gun; in-match hook next round)
	var fx := {"damage": 0.0, "range": 0.0, "control": 0.0, "mag": 0, "reload": 0.0}
	for slot in InventoryData.ATTACHMENT_SLOTS:
		var opt := InventoryData.get_attachment_option(slot, GS.get_attachment(wid, slot))
		for k in opt.get("effects", {}):
			fx[k] = fx[k] + opt["effects"][k]
	# Bars share one scale per stat across the roster (PUBG-style);
	# attachment delta = green/red segment at the fill end.
	_stat_bar(_armory_detail, "Damage", float(d["damage"]) * int(d["pellets"]) / 120.0, float(fx["damage"]),
		str(int(d["damage"])) + (("×" + str(d["pellets"])) if int(d["pellets"]) > 1 else ""))
	_stat_bar(_armory_detail, "Fire rate", (60.0 / float(d["interval"])) / 1250.0, 0.0,
		str(int(round(60.0 / float(d["interval"])))) + " rpm")
	_stat_bar(_armory_detail, "Range", float(d["range"]) / 450.0, float(fx["range"]), str(int(d["range"])) + " m")
	_stat_bar(_armory_detail, "Control", 1.0 - float(d["recoil"]) / 2.8, float(fx["control"]), "recoil %.2f" % float(d["recoil"]))
	_stat_bar(_armory_detail, "Magazine", float(int(d["mag"])) / 100.0, float(int(fx["mag"])) / 100.0,
		str(int(d["mag"]) + int(fx["mag"])) + ((" (+" + str(int(fx["mag"])) + ")") if int(fx["mag"]) != 0 else ""))
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 8)
	_armory_detail.add_child(chips)
	_mini_stat(chips, "DPS", "~" + str(int(dps)))
	# v4.0 (Omer): reload time user-set NAHI — standard PUBG fixed;
	# quickdraw/ext farq attachment se khud, chip par sirf dikhta hai.
	var _sel := {}
	for _slot in InventoryData.ATTACHMENT_SLOTS:
		_sel[_slot] = GS.get_attachment(wid, _slot)
	var _std_reload := float(d["reload"])
	var _eff_reload := Weapons.reload_time(wid, _sel)
	_mini_stat(chips, "RELOAD", "%.1fs" % _std_reload if absf(_eff_reload - _std_reload) < 0.05 else "%.1f→%.1fs" % [_std_reload, _eff_reload])
	_mini_stat(chips, "FIRE", "AUTO" if bool(d["auto"]) else "SEMI")
	# --- attachments v4.0 (Omer): option click = tick equipped,
	# dobara click = utar gaya (simple toggle, cycle khatam) ---
	_mk_label(_armory_detail, "ATTACHMENTS", 16, TEAL)
	for slot in InventoryData.ATTACHMENT_SLOTS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_armory_detail.add_child(row)
		var slabel := _mk_label(row, slot.capitalize(), 14, Color(1, 1, 1, 0.65))
		slabel.custom_minimum_size = Vector2(56, 40)
		slabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(flow)
		var cur_id := GS.get_attachment(wid, slot)
		var def_id := InventoryData.default_attachment(slot)
		for opt in InventoryData.attachment_options(slot):
			var oid := String(opt["id"])
			if oid == def_id:
				continue  # none/standard = koi tick nahi
			var equipped: bool = oid == cur_id
			var ab := _mk_button(flow, ("✓ " if equipped else "") + String(opt["name"]), 13,
				Color(0.10, 0.35, 0.30, 0.95) if equipped else PANEL)
			ab.custom_minimum_size = Vector2(0, 40)
			# v4.7: tight side padding so all 7 scope options fit one
			# line (8x wrapped and was cut by the scroll viewport)
			for st_name in ["normal", "hover", "pressed"]:
				var sbx := ab.get_theme_stylebox(st_name).duplicate() as StyleBoxFlat
				sbx.content_margin_left = 9
				sbx.content_margin_right = 9
				ab.add_theme_stylebox_override(st_name, sbx)
			ab.set_meta("no_click", true)
			var sl: String = slot
			var oi: String = oid
			var df: String = def_id
			ab.pressed.connect(func():
				var now := GS.get_attachment(wid, sl)
				GS.set_attachment(wid, sl, df if now == oi else oi)
				Sfx.play_ui("ui_equip", -11.0)
				_select_armory(wid))
	# --- gun skins: this gun's finishes (equip owned / buy with coins;
	# pattern applies live in the preview above and in-hand in match) ---
	_mk_label(_armory_detail, "GUN SKIN · " + String(WeaponSkins.GUN_SHORT.get(wid, wid)).to_upper(), 16, TEAL)
	var skin_grid := GridContainer.new()
	skin_grid.columns = 3
	skin_grid.add_theme_constant_override("h_separation", 6)
	skin_grid.add_theme_constant_override("v_separation", 6)
	_armory_detail.add_child(skin_grid)
	var equipped_finish := GS.weapon_skin_equipped(wid)
	for finish in WeaponSkins.FINISH_ORDER:
		var item := WeaponSkins.catalog_item(wid, finish)
		var iid := String(item["id"])
		var owned_skin: bool = GS.weapon_skin_owned(wid, finish)
		var label := String(WeaponSkins.finish_data(finish)["name"])
		if finish == equipped_finish:
			label += "\n✓ EQUIPPED"
		elif not owned_skin:
			label += "\n⬢ " + str(int(item["price"]))
		var sb := _mk_button(skin_grid, label, 13,
			Color(0.10, 0.35, 0.30, 0.95) if finish == equipped_finish else PANEL)
		sb.custom_minimum_size = Vector2(140, 48)
		sb.set_meta("no_click", true)
		var fin: String = finish
		sb.pressed.connect(func():
			if not GS.weapon_skin_owned(wid, fin):
				var err := GS.buy_item(iid)
				if err != "":
					Sfx.play_ui("ui_error", -11.0)
					UiKit.toast(self, err)
					return
				UiKit.toast(self, "BOUGHT ✓ " + String(item["name"]))
			GS.equip_weapon_skin(wid, fin)
			Sfx.play_ui("ui_equip", -11.0)
			_refresh_lobby_header()
			_select_armory(wid))

func _local_aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != root:
			xf = xf * (n as Node3D).transform
		if n is MeshInstance3D:
			var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
			if first:
				result = ab
				first = false
			else:
				result = result.merge(ab)
		for c in n.get_children():
			stack.append([c, xf])
	return result

func _stat_bar(parent: VBoxContainer, title: String, base_frac: float, delta_frac: float, value: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var l := _mk_label(row, title, 18, Color(1, 1, 1, 0.75))
	l.custom_minimum_size.x = 120
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var track := Control.new()
	track.custom_minimum_size = Vector2(330, 20)
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(track)
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_theme_stylebox_override("panel", UiKit.style(Color(0, 0, 0, 0.55), 6))
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(bg)
	var base := clampf(base_frac, 0.02, 1.0)
	var fill := Panel.new()
	fill.anchor_right = base
	fill.anchor_bottom = 1.0
	fill.add_theme_stylebox_override("panel", UiKit.style(TEAL, 6))
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)
	if absf(delta_frac) > 0.004:
		var seg := Panel.new()
		seg.anchor_left = clampf(base + minf(delta_frac, 0.0), 0.0, 1.0)
		seg.anchor_right = clampf(base + maxf(delta_frac, 0.0), 0.0, 1.0)
		seg.anchor_bottom = 1.0
		seg.add_theme_stylebox_override("panel",
			UiKit.style(Color(0.45, 0.95, 0.55) if delta_frac > 0.0 else Color(0.95, 0.45, 0.40, 0.9), 6))
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track.add_child(seg)
	var v := _mk_label(row, value, 17)
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

# ------------------------------------------------------------- inventory ----
func _build_inventory() -> void:
	var s := _new_screen("inventory")
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(PANEL, 16, TEAL))
	_place(panel, 0.5, 0.53, 1180, 640)
	s.add_child(panel)
	var back := _mk_button(s, "◀ BACK", 20)
	_place(back, 0.08, 0.07, 150, 52)
	back.pressed.connect(func(): show_screen("lobby"))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var t := _mk_label(head, "INVENTORY", 32, TEAL)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_coins = _mk_label(head, "", 22, Color(1, 0.85, 0.4))
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 18)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(cols)
	# v4.1 (Omer): LEFT half poora character show, RIGHT half cloth
	# section — saaray kapray wahin, click = equipped overview wahin.
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 540
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left)
	var preview_holder := Control.new()
	preview_holder.custom_minimum_size = Vector2(540, 500)
	preview_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(preview_holder)
	_inv_preview = _make_preview(preview_holder, 0.5, 0.5, 540, 500)
	_inv_loadout = _mk_label(left, "", 15, Color(1, 1, 1, 0.8))
	_inv_loadout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_inv_loadout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.custom_minimum_size.x = 560
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	_mk_label(right, "CLOTHES — KAPRAY SELECT KARO", 18, TEAL)
	# category tabs right half ke upar (character/clothes pehle)
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	right.add_child(tabs)
	var all_cats := [{"id": "character", "label": "CHARACTER"}] \
		+ InventoryData.CATEGORIES
	for cat in all_cats:
		var b := _mk_button(tabs, String(cat["label"]), 14)
		b.custom_minimum_size = Vector2(0, 38)
		_inv_tabs[String(cat["id"])] = b
		var cid: String = cat["id"]
		b.set_meta("no_click", true)
		b.pressed.connect(func():
			Sfx.play_ui("ui_tab", -11.0)
			_inv_category = cid
			_inv_selected = WeaponSkins.item_id("viper",
				GS.weapon_skin_equipped("viper")) if cid == "gun_skin" \
				else ("char_" + str(int(GS.profile.get("character", 1)))
					if cid == "character" else GS.inventory_equipped(cid))
			_refresh_inventory())
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(sc)
	_inv_grid = GridContainer.new()
	_inv_grid.columns = 3
	_inv_grid.add_theme_constant_override("h_separation", 10)
	_inv_grid.add_theme_constant_override("v_separation", 10)
	_inv_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_inv_grid)
	_inv_detail = VBoxContainer.new()
	_inv_detail.add_theme_constant_override("separation", 6)
	right.add_child(_inv_detail)
	_inv_selected = "char_" + str(int(GS.profile.get("character", 1)))

func _refresh_inventory() -> void:
	if _inv_grid == null:
		return
	# v2.5: grant free catalog items missing from older saves
	var granted := false
	for it in InventoryData.ITEMS:
		if int(it.get("price", 0)) == 0 and not GS.inventory_owned().has(String(it["id"])):
			GS.inventory_owned().append(String(it["id"]))
			granted = true
	if granted:
		GS.save()
	_inv_coins.text = "⬢ " + _fmt_num(int(GS.profile["coins"]))
	for cid in _inv_tabs:
		(_inv_tabs[cid] as Button).modulate = Color(1.3, 1.15, 0.8) if cid == _inv_category else Color.WHITE
	for c in _inv_grid.get_children():
		c.queue_free()
	if _inv_category == "character":
		_refresh_character_cards()
		_wire_clicks(self)
		_refresh_loadout_label()
		_refresh_inv_detail()
		return
	var owned := GS.inventory_owned()
	var equipped := GS.inventory_equipped(_inv_category)
	for item in InventoryData.items_in(_inv_category):
		var iid := String(item["id"])
		var is_owned := owned.has(iid)
		var is_equipped := equipped == iid
		if item.has("weapon"):  # per-gun skin state
			is_owned = GS.weapon_skin_owned(String(item["weapon"]),
				String(item["finish"]))
			is_equipped = GS.weapon_skin_equipped(
				String(item["weapon"])) == String(item["finish"])
		var rarity_col := InventoryData.rarity_color(String(item["rarity"]))
		var status := "EQUIPPED ✓" if is_equipped else ("OWNED" if is_owned else "LOCKED  ⬢ " + str(item["price"]))
		var card := Button.new()
		card.custom_minimum_size = Vector2(196, 116)
		card.text = "\n\n%s\n%s %s\n%s" % [String(item["name"]),
			InventoryData.rarity_label(String(item["rarity"])),
			InventoryData.rarity_stars(String(item["rarity"])), status]
		card.add_theme_font_size_override("font_size", 17)
		card.add_theme_color_override("font_color",
			Color.WHITE if is_owned else Color(1, 1, 1, 0.55))
		var disp := InventoryData.display_color(item)
		var bg := Color(disp.r * 0.16, disp.g * 0.16, disp.b * 0.16, 0.97)
		var border_w := 4 if iid == _inv_selected else (3 if String(item["rarity"]) in ["shahi", "legend"] else 2)
		var border_col := Color.WHITE if iid == _inv_selected else rarity_col
		card.add_theme_stylebox_override("normal", UiKit.style(bg, 12, border_col, border_w))
		card.add_theme_stylebox_override("hover", UiKit.style(bg.lightened(0.18), 12, border_col, border_w))
		card.add_theme_stylebox_override("pressed", UiKit.style(bg.lightened(0.32), 12, Color.WHITE, 4))
		card.focus_mode = Control.FOCUS_NONE
		_inv_grid.add_child(card)
		# preview band in the item's display colour + glyph + rarity stripe
		var band := ColorRect.new()
		band.color = disp.darkened(0.15 if is_owned else 0.55)
		band.anchor_right = 1.0
		band.offset_left = 3
		band.offset_top = 3
		band.offset_right = -3
		band.offset_bottom = 42
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(band)
		var glyph := _mk_label(card, String(item.get("icon", "◆")), 26,
			Color(1, 1, 1, 0.95) if is_owned else Color(1, 1, 1, 0.45))
		glyph.anchor_right = 1.0
		glyph.offset_top = 4
		glyph.offset_bottom = 42
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_equipped:
			var badge := _mk_label(card, "✓", 22, Color(0.45, 0.95, 0.55))
			badge.anchor_left = 1.0
			badge.anchor_right = 1.0
			badge.offset_left = -34
			badge.offset_right = -8
			badge.offset_top = 4
			badge.offset_bottom = 34
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var stripe := ColorRect.new()
		stripe.color = rarity_col
		stripe.anchor_top = 1.0
		stripe.anchor_right = 1.0
		stripe.anchor_bottom = 1.0
		stripe.offset_left = 3
		stripe.offset_top = -9
		stripe.offset_right = -3
		stripe.offset_bottom = -3
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(stripe)
		var id_copy := iid
		card.set_meta("no_click", true)
		card.pressed.connect(func():
			Sfx.play_ui("ui_tab", -12.0)
			_inv_selected = id_copy
			_refresh_inventory()
			if _inv_category == "emote":
				_inv_preview.play_emote(String(InventoryData.get_item(id_copy).get("style", "wave"))))
	_wire_clicks(self)
	_refresh_loadout_label()
	_refresh_inv_detail()

func _refresh_loadout_label() -> void:
	if _inv_loadout == null:
		return
	var parts: Array = []
	for cat in ["shirt", "pants", "boots", "cap", "helmet", "backpack"]:
		var it := InventoryData.get_item(GS.inventory_equipped(cat))
		if not it.is_empty():
			parts.append(String(it["name"]))
	_inv_loadout.text = "  ·  ".join(parts)

func _refresh_character_cards() -> void:
	var chips := {1: Color(0.92, 0.92, 0.90), 2: Color(0.16, 0.16, 0.18),
		3: Color(0.36, 0.42, 0.26), 4: Color(0.55, 0.55, 0.55),
		5: Color(0.42, 0.50, 0.34), 6: Color(0.88, 0.88, 0.86),
		7: Color(0.20, 0.22, 0.20), 8: Color(0.40, 0.46, 0.32),
		9: Color(0.62, 0.62, 0.62)}
	var selected := clampi(int(GS.profile.get("character", 1)), 1, 9)
	for ch in [1, 2, 3, 4, 5, 6, 7, 8, 9]:
		var sel: bool = ch == selected
		var card := Button.new()
		card.custom_minimum_size = Vector2(170, 116)
		card.text = "\n\n%d · %s\n%s\n%s" % [ch,
			CharacterLook.CHARACTERS[ch], CharacterLook.CHARACTER_SUB[ch],
			"EQUIPPED ✓" if sel else "TAP = EQUIP"]
		card.add_theme_font_size_override("font_size", 16)
		card.add_theme_color_override("font_color",
			Color(0.08, 0.08, 0.08) if ch in [1, 4, 6, 9] else Color.WHITE)
		var col: Color = chips[ch]
		card.add_theme_stylebox_override("normal", UiKit.style(
			col.darkened(0.10), 12, Color.WHITE if sel else Color(0, 0, 0, 0.4),
			4 if sel else 2))
		card.add_theme_stylebox_override("hover", UiKit.style(col, 12, Color.WHITE, 3))
		card.add_theme_stylebox_override("pressed",
			UiKit.style(col.lightened(0.12), 12, Color.WHITE, 4))
		card.focus_mode = Control.FOCUS_NONE
		_inv_grid.add_child(card)
		var pick: int = ch
		card.set_meta("no_click", true)
		card.pressed.connect(func():
			_inv_selected = "char_" + str(pick)
			if int(GS.profile.get("character", 1)) != pick:
				Sfx.play_ui("ui_equip", -11.0)
				GS.profile["character"] = pick
				GS.save()
				_inv_preview.apply_equipment()
				if _preview:
					_preview.apply_equipment()
				UiKit.toast(self, "EQUIPPED ✓ " + CharacterLook.CHARACTERS[pick])
			_refresh_inventory())

func _refresh_inv_detail() -> void:
	for c in _inv_detail.get_children():
		c.queue_free()
	if _inv_category == "character":
		var ch := clampi(int(GS.profile.get("character", 1)), 1, 9)
		_mk_label(_inv_detail, "%s · %s — EQUIPPED ✓ (lobby + match yehi)"
			% [CharacterLook.CHARACTERS[ch], CharacterLook.CHARACTER_SUB[ch]],
			19, TEAL)
		return
	var item := InventoryData.get_item(_inv_selected)
	if item.is_empty():
		return
	var iid := String(item["id"])
	var owned := GS.inventory_owned().has(iid)
	var equipped := GS.inventory_equipped(_inv_category) == iid
	if item.has("weapon"):
		owned = GS.weapon_skin_owned(String(item["weapon"]),
			String(item["finish"]))
		equipped = GS.weapon_skin_equipped(String(item["weapon"])) \
			== String(item["finish"])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_inv_detail.add_child(row)
	var info_box := VBoxContainer.new()
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info_box)
	var info := _mk_label(info_box, "%s  ·  %s %s" % [String(item["name"]),
		InventoryData.rarity_label(String(item["rarity"])),
		InventoryData.rarity_stars(String(item["rarity"]))], 22,
		InventoryData.rarity_color(String(item["rarity"])))
	_mk_label(info_box, "EQUIPPED ✓" if equipped else ("OWNED" if owned else "⬢ " + _fmt_num(int(item["price"]))), 15, Color(1, 1, 1, 0.6))
	if equipped:
		var unequip_b := _mk_button(row, "UNEQUIP", 19, Color(0.45, 0.16, 0.14, 0.95))
		unequip_b.set_meta("no_click", true)
		unequip_b.pressed.connect(func():
			Sfx.play_ui("ui_back", -10.0)
			if item.has("weapon"):
				GS.unequip_weapon_skin(String(item["weapon"]))
			else:
				GS.unequip_category(_inv_category)
			_inv_preview.apply_equipment()
			if _preview:
				_preview.apply_equipment()
			_refresh_inventory()
			UiKit.toast(self, "UNEQUIPPED · " + String(item["name"])))
	elif owned:
		var equip_b := _mk_button(row, "EQUIP", 20, ACCENT)
		equip_b.set_meta("no_click", true)
		equip_b.pressed.connect(func():
			Sfx.play_ui("ui_equip", -9.0)
			GS.equip_item(iid)
			_inv_preview.apply_equipment()
			if _preview:
				_preview.apply_equipment()
			_refresh_inventory()
			_refresh_lobby_header()
			if _inv_category == "emote":
				_inv_preview.play_emote(String(item.get("style", "wave")))
			UiKit.toast(self, "EQUIPPED ✓ " + String(item["name"])))
	else:
		var buy := _mk_button(row, "BUY  ⬢ " + str(item["price"]), 20, ACCENT)
		buy.set_meta("no_click", true)
		buy.disabled = int(GS.profile["coins"]) < int(item["price"])
		buy.pressed.connect(func():
			var err := GS.buy_item(iid)
			if err == "":
				Sfx.play_ui("ui_buy", -8.0)
				GS.equip_item(iid)
				_inv_preview.apply_equipment()
				if _preview:
					_preview.apply_equipment()
				_refresh_inventory()
				_refresh_lobby_header()
				UiKit.toast(self, "BOUGHT + EQUIPPED ✓ " + String(item["name"]))
			else:
				Sfx.play_ui("ui_error", -10.0)
				UiKit.toast(self, err))

# --------------------------------------------------------------- offline ----
func _build_offline() -> void:
	# QA v0.8: LAN + online-code sections together are taller than the
	# 620px panel — without a scroll the online row rendered below the
	# 720px screen bottom (unreachable). Scroll the whole body.
	var vb := _scroll(_panel_screen("offline", "OFFLINE ROOM — LAN / HOTSPOT"))
	_mk_label(vb, "Same Wi-Fi ya aik phone ka hotspot. Internet nahi chahiye.", 17, Color(1, 1, 1, 0.7))
	var host_b := _mk_button(vb, "CREATE ROOM (HOST)", 24, ACCENT)
	host_b.pressed.connect(func():
		var err := Net.host_game(String(GS.profile["name"]) + "'s Room")
		if err == OK:
			_mode_idx = 2
			_refresh_mode_card()
			show_screen("lobby")  # dost yahin saath khara hoga
			UiKit.toast(self, "Room live! Dost ko IP batao: "
				+ ", ".join(Net.get_local_ips()))
		else:
			_room_status.text = "Host failed (error " + str(err) + ")")
	var start_b := _mk_button(vb, "START MATCH (HOST + BOTS)", 24, Color(0.10, 0.35, 0.38, 0.95))
	start_b.pressed.connect(func():
		if Net.is_host:
			Net.announce_match_start()
			_start_with_loading("lan_host", 40)
		else:
			_room_status.text = "Pehle CREATE ROOM dabao.")
	_room_status = _mk_label(vb, "", 18, Color(1, 0.9, 0.6))
	_room_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var room_head := HBoxContainer.new()
	room_head.add_theme_constant_override("separation", 10)
	vb.add_child(room_head)
	_mk_label(room_head, "Nearby rooms (auto-search):", 19, TEAL)
	var refresh_b := _mk_button(room_head, "↻ REFRESH", 17)
	refresh_b.pressed.connect(func():
		Net.refresh_rooms()
		_room_sig = ""
		_room_status.text = "Rooms dobara dhoondh rahe hain…")
	if Net.last_join_ip != "":
		var rec_b := _mk_button(room_head, "RECONNECT (" + Net.last_join_ip + ")", 17)
		rec_b.pressed.connect(func(): _join(Net.last_join_ip))
	_room_list = VBoxContainer.new()
	vb.add_child(_room_list)
	_mk_label(vb, "Note: host ka phone band ho jaye to match ruk jata hai (host migration online mode mein aayega). Host wapas aaye to RECONNECT se dobara join ho jata hai.", 14, Color(1, 1, 1, 0.55)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := HBoxContainer.new()
	vb.add_child(row)
	var ip_edit := LineEdit.new()
	ip_edit.placeholder_text = "Host IP, e.g. 192.168.1.5"
	ip_edit.add_theme_font_size_override("font_size", 22)
	ip_edit.custom_minimum_size.x = 380
	row.add_child(ip_edit)
	var join_b := _mk_button(row, "JOIN BY IP", 20, ACCENT)
	join_b.pressed.connect(func(): _join(ip_edit.text.strip_edges()))

	# --- online room code (GD-Sync; ready for Omer's API key) ---
	_mk_label(vb, "ONLINE ROOM — 6-letter code se internet par join", 20, TEAL)
	_online_status = _mk_label(vb, Online.status_text(), 16, Color(1, 1, 1, 0.75))
	_online_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_online_code_label = _mk_label(vb, "", 30, Color(1.0, 0.85, 0.35))
	_online_code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var orow := HBoxContainer.new()
	orow.add_theme_constant_override("separation", 10)
	vb.add_child(orow)
	var create_b := _mk_button(orow, "CREATE ONLINE ROOM", 20, Color(0.10, 0.28, 0.42, 0.95))
	create_b.pressed.connect(func():
		var err := Online.create_room()
		if err == OK:
			_online_code_label.text = "ROOM CODE: " + Online.room_code
			_online_status.text = "Code doston ko bhejo — wo yehi code likh kar join karenge."
		else:
			_online_status.text = Online.status_text())
	var code_edit := LineEdit.new()
	code_edit.placeholder_text = "Room code, e.g. K7QX2M"
	code_edit.max_length = 6
	code_edit.add_theme_font_size_override("font_size", 22)
	code_edit.custom_minimum_size.x = 240
	orow.add_child(code_edit)
	var ojoin_b := _mk_button(orow, "JOIN BY CODE", 20, ACCENT)
	ojoin_b.pressed.connect(func():
		var code := code_edit.text.strip_edges().to_upper()
		if not Online.valid_room_code(code):
			_online_status.text = "Code 6 characters ka hota hai (0/O, 1/I/L nahi hote) — dobara check karo."
			return
		var err := Online.join_room(code)
		if err == OK:
			_online_code_label.text = "ROOM CODE: " + Online.room_code
			_online_status.text = "Room " + code + " join ho gaya — host ke start ka intezaar karo."
		else:
			_online_status.text = Online.status_text())

func _join(ip: String) -> void:
	if ip == "":
		_room_status.text = "IP likho pehle."
		return
	var err := Net.join_game(ip)
	if err != OK:
		_room_status.text = "Join failed (error " + str(err) + ")"
		return
	_search_cancelled = false
	_searching.visible = true
	_searching_label.text = "Connecting to " + ip + " …"
	var ok := await _wait_connected(8.0)
	_searching.visible = false
	if _search_cancelled:
		return
	if _starting:
		return  # match chal raha tha, signal ne loading shuru kar di
	if ok:
		_mode_idx = 2
		_refresh_mode_card()
		show_screen("lobby")  # host saath khara, START ka intezaar
		UiKit.toast(self, "Room join ho gaya — host ke START ka intezaar.")
	else:
		_room_status.text = "Connect nahi hua — IP / Wi-Fi check karo."
		Net.leave()

func _wait_connected(timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if _search_cancelled:
			return false
		if multiplayer.get_peers().size() > 0:
			return true
		_searching_label.text = "Connecting… " + ".".repeat(1 + int(t * 2.0) % 3) + "  (" + str(int(t)) + "s)"
		await get_tree().create_timer(0.2).timeout
		t += 0.2
	return false

# ----------------------------------------------------------------- login ----
var _login_status: Label

func _build_login() -> void:
	var vb := _panel_screen("login", "ACCOUNT", 640, 560)
	_mk_label(vb, "TDM ARENA", 36, TEAL).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_login_status = _mk_label(vb, "", 19, Color(1, 1, 1, 0.8))
	_login_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_login_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var guest := _mk_button(vb, "▶  PLAY AS GUEST", 24, ACCENT)
	guest.custom_minimum_size.y = 68
	guest.pressed.connect(func():
		var acc := UiKit.account(get_tree())
		if acc and acc.has_method("create_guest"):
			acc.call("create_guest", String(GS.profile["name"]))
		elif acc and acc.has_method("sign_in_guest"):
			acc.call("sign_in_guest")
		GS.profile["account_mode"] = "guest"
		GS.save()
		UiKit.toast(self, "Guest mode — profile is phone par save hoga.")
		show_screen("lobby"))
	var google := _mk_button(vb, "G  SIGN IN WITH GOOGLE", 22, Color(0.92, 0.92, 0.94, 0.97))
	google.add_theme_color_override("font_color", Color(0.15, 0.15, 0.18))
	google.custom_minimum_size.y = 68
	google.pressed.connect(func():
		var acc := UiKit.account(get_tree())
		if acc and acc.has_method("sign_in_google"):
			if acc.has_method("is_google_configured") and not bool(acc.call("is_google_configured")):
				UiKit.toast(self, "Google sign-in setup baqi hai — abhi Guest se khelo.")
			elif bool(acc.call("sign_in_google")):
				GS.profile["account_mode"] = "google"
				GS.save()
				UiKit.toast(self, "Google sign-in khul raha hai…")
				_refresh_login()
			else:
				UiKit.toast(self, "Google sign-in shuru nahi hua — Guest se khelo.")
		else:
			UiKit.toast(self, "Google sign-in jald aa raha hai — abhi Guest se khelo."))
	_mk_label(vb, "Guest profile (stats, inventory, settings) is device par save hota hai.\nGoogle account se progress har phone par milega (jald).", 16, Color(1, 1, 1, 0.6)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _refresh_login() -> void:
	if _login_status:
		_login_status.text = "Abhi: " + UiKit.account_status(get_tree()) + "\n" + String(GS.profile["name"]) + " · ID " + String(GS.profile["id"])

# --------------------------------------------------------------- process ----
func _process(delta: float) -> void:
	var idle := Time.get_ticks_msec() - _last_drag_msec > 2500
	var friend_here := false
	for fp in _friend_previews:
		if (fp as Node3D).visible:
			friend_here = true
	if _preview and _screens.get("lobby") and _screens["lobby"].visible and idle and not friend_here:
		_preview.rotation.y += delta * 0.5
	if _inv_preview and _screens.get("inventory") and _screens["inventory"].visible and idle:
		_inv_preview.rotation.y += delta * 0.4
	if _armory_gun_root and _screens.get("armory") and _screens["armory"].visible:
		_armory_gun_root.rotation.y += delta * 0.45
	if _screens.get("offline") and _screens["offline"].visible:
		_refresh_t -= delta
		if _refresh_t <= 0.0:
			_refresh_t = 1.2
			# rebuild only when the list actually changed (taps stay stable)
			var sig := ""
			for ip in Net.rooms:
				var info: Dictionary = Net.rooms[ip]
				sig += ip + ":" + str(info["players"]) + ":" + str(info.get("ping", -1)) + ";"
			if sig != _room_sig:
				_room_sig = sig
				for c in _room_list.get_children():
					c.queue_free()
				if Net.rooms.is_empty():
					_mk_label(_room_list, "Searching… (koi room nahi mila abhi)", 17, Color(1, 1, 1, 0.6))
				for ip in Net.rooms:
					var info: Dictionary = Net.rooms[ip]
					var ping := int(info.get("ping", -1))
					var ping_txt := ("  ·  " + str(ping) + " ms") if ping >= 0 else "  ·  ping…"
					var b := _mk_button(_room_list, String(info["name"]) + "  ·  " + str(info["players"]) + "/8 players" + ping_txt + "  ·  " + ip, 19)
					var room_ip: String = ip
					b.pressed.connect(func(): _join(room_ip))
				_wire_clicks(self)


# ------------------------------------------------- credits / tutorial ----
# CC-BY attributions (full detail: project/CREDITS.md + asset MANIFESTs).
const CREDITS_LINES := [
	["TDM ARENA", "Original 4v4 team-deathmatch game. All code, map layout,\nnames, UI art, icon and sounds are original for this project.\nNot affiliated with PUBG / Krafton."],
	["ENGINE", "Godot Engine 4.3 — MIT License (godotengine.org)"],
	["SOLDIER MODEL — CC-BY 4.0", "BAMEN — \"FREE [Military Soldier] RIGGED\" (body + rig)"],
	["MOTION CAPTURE — CC-BY 4.0", "Ian Mason / Sebastian Starke / Taku Komura — 100STYLE\nmocap clips used in the soldier animation set"],
	["TACTICAL SUIT — CC-BY 4.0", "DanlyVostok — \"Military tactical suit\""],
	["FIRST-PERSON ARMS / GUNS — CC-BY 4.0", "bumstrum (DJMaesen) FPS arms · Firewarden M4A1 ·\nRotuma MP5 · erhanmatur AWM · tris09 / ccransh Remington 870"],
	["SHOTGUN — CC-BY", "Harry_L — shotgun world model"],
	["SCAR-L — CC-BY 3.0", "AdamKokrito — SCAR-L world model"],
	["CC0 ASSETS (no attribution required)", "Poly Haven + ambientCG PBR textures & props · Quaternius\nguns / characters · Kenney props · 3DAssets.dev props"],
	["CHARACTER HEADS + HAIR — CC0 1.0", "MakeHuman Community hm08 base mesh, morph targets,\nskin texture and system hair (makehumancommunity.org)"],
	["VITRUVIAN CHARACTER — CC0 1.0", "Vitruvian base by Sean Buckley & Olaf Delgado-Friedrichs\n(CharMorph add-on; credit as good form, none required)"],
	["PROCEDURAL / ORIGINAL", "Camo, skin, map textures, all 73 sound effects, weapon\nattachments, character variants, icon & splash — generated\nfor this project (project/tools_src/)."],
	["LICENSES", "CC-BY 4.0: creativecommons.org/licenses/by/4.0\nCC-BY 3.0: creativecommons.org/licenses/by/3.0\nFull list: CREDITS.md in the project repository."],
]

func _build_credits() -> void:
	var vb := _panel_screen("credits", "CREDITS", 900, 640)
	var body := _scroll(vb)
	for entry in CREDITS_LINES:
		_mk_label(body, String(entry[0]), 19, TEAL)
		var l := _mk_label(body, String(entry[1]), 17, Color(1, 1, 1, 0.85))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

const TUTORIAL_ROWS := [
	["MOVE", "Left joystick — push fully forward to sprint"],
	["LOOK / AIM", "Right half drag = aim · left half drag = camera\n(gyro optional in Settings)"],
	["FIRE", "Big bullet button, right side (left fire optional)"],
	["ADS / SCOPE", "Scope button — tap or hold (Settings → Basic)"],
	["PEEK", "Q / E buttons — lean around corners"],
	["JUMP · CROUCH · PRONE", "Pose stack, right side"],
	["SLIDE · VAULT", "Sprint + crouch = slide · run at low cover\nto vault / climb it"],
	["RELOAD · GRENADE", "Buttons near fire — hold grenade to cook / aim arc"],
	["WEAPONS", "Weapon slots bottom-right — pick your gun at the\nspawn rack; centre of the map holds the P-249"],
	["GOAL", "First team to 40 kills wins. Respawn 2.5 s,\nspawn protection until you leave the hut / fire"],
	["PC KEYS", "WASD move · mouse look · Shift sprint · Space jump\nC crouch · Z prone · Q/E peek · R reload · G grenade · 1-7 guns"],
]

func _build_tutorial() -> void:
	_tutorial = Control.new()
	_tutorial.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial.visible = false
	_tutorial.z_index = 80
	add_child(_tutorial)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial.add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(PANEL, 16, TEAL))
	_place(panel, 0.5, 0.5, 880, 620)
	_tutorial.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	var t := _mk_label(vb, "HOW TO PLAY", 32, TEAL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var body := _scroll(vb)
	for row in TUTORIAL_ROWS:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 18)
		body.add_child(h)
		var a := _mk_label(h, String(row[0]), 18, ACCENT)
		a.custom_minimum_size.x = 250
		var b := _mk_label(h, String(row[1]), 18, Color.WHITE)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 16)
	vb.add_child(btns)
	var skip := _mk_button(btns, "SKIP", 20)
	skip.custom_minimum_size = Vector2(200, 54)
	skip.pressed.connect(_close_tutorial)
	var go := _mk_button(btns, "GOT IT — PLAY", 20, ACCENT)
	go.custom_minimum_size = Vector2(260, 54)
	go.pressed.connect(_close_tutorial)

func _close_tutorial() -> void:
	_tutorial.visible = false
	if not bool(GS.settings.get("tutorial_seen", false)):
		GS.settings["tutorial_seen"] = true
		GS.save()
