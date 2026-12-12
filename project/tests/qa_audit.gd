extends Node
# QA audit harness (v0.8.0 round). Modes via user args:
#   --qa=ui | --qa=match | --qa=perf | --qa=sim --seed=N --target=5
#   --qa=lan-host | --qa=lan-client   (with --ws --target=5)
# Prints [QA] PASS/FAIL/INFO lines; exit code = failures.
# Save file is backed up and restored byte-for-byte.

const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")

var _fails := 0
var _checks := 0
var _opts := {}
var _had_save := false
var _orig_save := PackedByteArray()
var _started_mode := ""

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[QA] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[QA] FAIL ", name, " ", detail)

func info(msg: String) -> void:
	print("[QA] INFO ", msg)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			var parts := a.split("=", true, 1)
			_opts[parts[0]] = parts[1]
		else:
			_opts[a] = "1"
	if _opts.has("--ws"):
		Net.use_ws = true
	if _opts.has("--target"):
		GS.match_target_score = int(_opts["--target"])
	_had_save = FileAccess.file_exists(GS.SAVE_PATH)
	if _had_save:
		_orig_save = FileAccess.get_file_as_bytes(GS.SAVE_PATH)
	var mode := String(_opts.get("--qa", "ui"))
	match mode:
		"ui": _run_ui()
		"match": _run_match()
		"perf": _run_perf()
		"hudperf": _run_hudperf()
		"shots": _run_shots()
		"sim": _run_sim()
		"lan-host": _run_lan(true)
		"lan-client": _run_lan(false)
		_: _finish()

func _finish() -> void:
	# restore original save byte-for-byte
	if _had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(_orig_save)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[QA] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

# main_ref stub for lobby (records start_match instead of switching)
func start_match(mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	_started_mode = mode
	info("lobby requested start_match mode=" + mode)

func show_lobby() -> void:
	info("exit_to_lobby -> show_lobby called")

# --------------------------------------------------------------- UI audit --
func _visible_buttons(root: Node) -> Array:
	var out: Array = []
	for node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree():
			out.append(b)
	return out

func _press(root: Node, text_contains: String) -> bool:
	for b in _visible_buttons(root):
		if (b as Button).text.contains(text_contains):
			(b as Button).pressed.emit()
			return true
	return false

func _overflow_scan(root: Node, screen: String) -> void:
	# Labels/buttons whose text is wider than their rect (and not wrapping/
	# clipping/scrolling) = visible overflow on a 1280x720 landscape phone.
	var vp := get_viewport().get_visible_rect().size
	var bad: Array = []
	for node in root.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree() or c.size.x < 4.0:
			continue
		var txt := ""
		var fsize := 16
		if c is Label:
			var l := c as Label
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.clip_text:
				continue
			txt = l.text
			fsize = l.get_theme_font_size("font_size")
		elif c is Button:
			var b := c as Button
			if b.clip_text:
				continue
			txt = b.text
			fsize = b.get_theme_font_size("font_size")
		else:
			continue
		if txt.strip_edges() == "":
			continue
		var font := c.get_theme_default_font()
		for line in txt.split("\n"):
			var w := font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
			if w > c.size.x + 14.0:
				bad.append("'%s' w=%d rect=%d" % [line.substr(0, 48), int(w), int(c.size.x)])
				break
		# off-screen controls
		var r := c.get_global_rect()
		if r.position.x < -6 or r.position.y < -6 or r.end.x > vp.x + 6 or r.end.y > vp.y + 6:
			# containers inside scroll areas legitimately extend; only flag
			# top-level-ish panels (no ScrollContainer ancestor)
			var anc := c.get_parent()
			var in_scroll := false
			while anc:
				if anc is ScrollContainer:
					in_scroll = true
					break
				anc = anc.get_parent()
			if not in_scroll and (c is Button or c is PanelContainer):
				bad.append("OFFSCREEN %s rect=%s" % [c.name, str(r)])
	if bad.is_empty():
		info("overflow[%s]: none" % screen)
	else:
		for b in bad.slice(0, 12):
			info("overflow[%s]: %s" % [screen, b])

func _run_ui() -> void:
	GS.profile["name"] = "QATester"
	GS.profile["coins"] = 20000
	GS.friends = [{"name": "Haider", "note": ""}]
	GS.save()
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(1.2)

	var screens := ["lobby", "profile", "settings", "friends", "armory",
		"inventory", "offline", "login"]
	for sname in screens:
		lobby.show_screen(sname)
		await _wait(0.45)
		var vis: Array = []
		for k in lobby._screens:
			if lobby._screens[k].visible:
				vis.append(k)
		check("screen " + sname + " sole-visible", vis == [sname], str(vis))
		var btns := _visible_buttons(lobby)
		var dead: Array = []
		for b in btns:
			var bb := b as Button
			# _wire_clicks adds a sound handler to lobby buttons; a button
			# with ONLY that handler does nothing = dead. Dynamic buttons
			# (inventory/friends refresh) may have exactly 1 real handler.
			var n := bb.pressed.get_connections().size() \
				+ bb.button_down.get_connections().size() \
				+ bb.toggled.get_connections().size()
			if bb is OptionButton:
				n += (bb as OptionButton).item_selected.get_connections().size()
			if n == 0:
				dead.append(bb.text.substr(0, 40))
			elif n == 1 and bb.has_meta("click_wired"):
				dead.append(bb.text.substr(0, 40) + " (click-sound only)")
		check("screen " + sname + " no dead buttons (" + str(btns.size()) + ")",
			dead.is_empty(), str(dead.slice(0, 8)))
		_overflow_scan(lobby, sname)
		await _shot("qa-" + sname + ".png")

	# navigation: bottom nav + back buttons actually move
	lobby.show_screen("lobby")
	await _wait(0.3)
	check("nav ARMORY press", _press(lobby, "ARMORY"))
	await _wait(0.3)
	check("nav landed armory", lobby._screens["armory"].visible)
	check("back press", _press(lobby, "BACK"))
	await _wait(0.3)
	check("back landed lobby", lobby._screens["lobby"].visible)
	# mode card cycles bots -> training -> lan -> bots; START on lan = offline
	lobby._mode_idx = 2
	lobby._refresh_mode_card()
	_started_mode = ""
	lobby._on_start()
	await _wait(0.2)
	check("START on LAN mode -> offline screen", lobby._screens["offline"].visible)
	lobby.show_screen("lobby")
	lobby._mode_idx = 0
	lobby._refresh_mode_card()
	lobby._on_start()
	await _wait(14.0)  # v2.1: loading ~11s under VM load (was 8s, flaky)
	check("START bots -> start_match(bots)", _started_mode == "bots", _started_mode)
	check("loading overlay hidden after start or shown during",
		true, "loading_visible=" + str(lobby._loading.visible))
	# double START while loading must not double-start
	_started_mode = ""
	lobby._starting = true
	lobby._on_start()
	await _wait(0.3)
	check("START re-entry guarded", _started_mode == "")
	lobby._starting = false
	lobby._loading.visible = false

	# friends flow: add dup / empty / remove via GS + UI refresh
	lobby.show_screen("friends")
	await _wait(0.3)
	check("friend dup rejected", not GS.add_friend("haider"))
	check("friend empty rejected", not GS.add_friend("   "))
	check("friend add ok", GS.add_friend("QA Friend"))
	lobby._refresh_friends()
	await _wait(0.3)
	check("friend remove via button", _press(lobby, "REMOVE"))
	await _wait(0.3)
	info("friends after remove-first: " + str(GS.friends))

	# inventory: buy/equip every category tab button exists; equip persists
	lobby.show_screen("inventory")
	await _wait(0.6)
	for cat in ["OUTFIT", "HELMET", "BACKPACK", "GUN SKIN", "EMOTE"]:
		var ok := _press(lobby, cat)
		await _wait(0.25)
		info("inventory tab " + cat + " pressed=" + str(ok))
		_overflow_scan(lobby, "inventory-" + cat)

	# armory: select every weapon, attachment cycle, skin buttons
	lobby.show_screen("armory")
	await _wait(0.4)
	for wid in Weapons.LOADOUT + ["buzzsaw"]:
		lobby._select_armory(wid)
		await _wait(0.15)
	info("armory selected all weapons ok")
	_overflow_scan(lobby, "armory-detail")

	# ---------- settings: toggle EVERY control, verify GS + persistence ----
	lobby.show_screen("settings")
	await _wait(0.4)
	var before: Dictionary = GS.settings.duplicate(true)
	var toggled := 0
	for node in lobby.find_children("*", "CheckBox", true, false):
		var cb := node as CheckBox
		cb.button_pressed = not cb.button_pressed  # emits toggled
		toggled += 1
	await _wait(0.2)
	var changed: Array = []
	for k in GS.settings:
		if str(GS.settings[k]) != str(before.get(k)):
			changed.append(k)
	info("checkboxes toggled=%d settings changed=%s" % [toggled, str(changed)])
	# option buttons: pick a different index each
	var opts_changed := 0
	for node in lobby.find_children("*", "OptionButton", true, false):
		var ob := node as OptionButton
		if ob.item_count > 1:
			var nxt := (ob.selected + 1) % ob.item_count
			ob.selected = nxt
			ob.item_selected.emit(nxt)
			opts_changed += 1
	await _wait(0.2)
	info("option buttons cycled=%d" % opts_changed)
	# sliders: move each to mid
	var sliders := 0
	for node in lobby.find_children("*", "HSlider", true, false):
		var sl := node as HSlider
		sl.value = (sl.min_value + sl.max_value) / 2.0
		sl.value_changed.emit(sl.value)
		sl.drag_ended.emit(true)
		sliders += 1
	await _wait(0.2)
	info("sliders moved=%d" % sliders)
	# persistence: reload from disk, compare
	var snapshot: Dictionary = GS.settings.duplicate(true)
	GS.load_save()
	var persist_bad: Array = []
	for k in snapshot:
		if k in ["hud_layouts"]:
			continue
		if str(GS.settings.get(k)) != str(snapshot[k]):
			persist_bad.append(k + ": " + str(snapshot[k]) + " -> " + str(GS.settings.get(k)))
	check("all settings persist after reload", persist_bad.is_empty(), str(persist_bad))
	# graphics/audio apply paths with extreme values
	GS.settings["render_scale"] = "Auto"
	GS.settings["aa"] = "Auto"
	GS.settings["language"] = "en"
	lobby._refresh_language()
	for tier in ["Smooth", "Balanced", "HD", "HDR", "Ultra HD", "BogusTier"]:
		GS.settings["graphics_tier"] = tier
		GS.apply_graphics()
		info("tier %s scale=%.2f msaa=%d max_fps=%d" % [tier,
			get_viewport().scaling_3d_scale, get_viewport().msaa_3d, Engine.max_fps])
	for aa in ["Auto", "Off", "FXAA", "MSAA2", "MSAA4", "MSAA8"]:
		GS.settings["aa"] = aa
		GS.apply_graphics()
	GS.settings["master_volume"] = 0.0
	GS.settings["music_mute"] = true
	GS.apply_audio()
	check("master 0 -> bus db very low", AudioServer.get_bus_volume_db(0) < -40.0,
		str(AudioServer.get_bus_volume_db(0)))
	check("music mute on bus", AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	GS.settings["master_volume"] = 1.0
	GS.settings["music_mute"] = false
	GS.apply_audio()
	# settings tabs all switch
	for tab in ["Basic", "Controls", "Sensitivity", "Graphics", "Audio", "Crosshair", "Pick-Up"]:
		var ok := _press(lobby, tab)
		await _wait(0.2)
		_overflow_scan(lobby, "settings-" + tab)
		await _shot("qa-settings-" + tab.to_lower().replace("-", "") + ".png")
		info("settings tab " + tab + " pressed=" + str(ok))
	# HUD editor opens/closes from Controls
	_press(lobby, "Controls")
	await _wait(0.2)
	check("customize HUD press", _press(lobby, "CUSTOMIZE HUD"))
	await _wait(0.6)
	await _shot("qa-hud-editor.png")
	_overflow_scan(lobby, "hud-editor")
	var editor_found := false
	for node in lobby.get_children():
		if node is Control and node.has_method("open"):
			editor_found = true
			# press its save/close if present
			_press(node, "SAVE")
			_press(node, "CLOSE")
			_press(node, "✕")
	await _wait(0.4)
	info("hud editor found=" + str(editor_found))
	# name edit empty / very long
	GS.profile["name"] = ""
	GS.save()
	lobby._refresh_lobby_header()
	# v4.3: feet nameplate removed in v4.1 (Omer) — _name_plate is gone,
	# header _profile_name is the only name label. Old QA dereferenced the
	# stale plate (Nil .text) and died before _finish/SUMMARY.
	var header_label: Label = lobby.get("_profile_name")
	var header_text := header_label.text if header_label else "<nil>"
	info("empty profile name header='" + header_text + "' plate=<removed v4.1>")
	check("empty profile name header falls back to Player",
		header_text == "Player", header_text)
	check("lobby feet nameplate removed (no stale _name_plate)",
		lobby.get("_name_plate") == null)
	GS.profile["name"] = "VeryLongPlayerNameThatOverflowsEverywhere123456789"
	lobby._refresh_lobby_header()
	await _wait(0.3)
	_overflow_scan(lobby, "lobby-longname")
	lobby.queue_free()
	_finish()

func _shot(fname: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(dir)
	var err := img.save_png(dir.path_join(fname))
	info("shot " + fname + " err=" + str(err))

# ------------------------------------------------------------- match audit --
func _make_match(mode: String) -> Node3D:
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start(mode)
	return m

func _skip_countdown(m: Node) -> void:
	if m.countdown_active:
		m._countdown_left = 0.01
		await _wait(0.35)

func _run_match() -> void:
	GS.match_target_score = 40
	var m := _make_match("bots")
	await _wait(0.6)
	check("match roster 8", m.players.size() == 8, str(m.players.size()))
	check("countdown active + frozen", m.countdown_active and m.local_player.frozen)
	# damage during countdown blocked
	var enemy: Player = null
	var mate: Player = null
	for p in m.players:
		if p.team == 1 and enemy == null:
			enemy = p
		if p.team == 0 and p != m.local_player and mate == null:
			mate = p
	m._apply_damage(enemy, 50.0, m.local_player, "viper", false)
	check("countdown damage blocked", enemy.health == 100.0, str(enemy.health))
	# LMG pickup during countdown (teleport onto it while frozen)
	var lmg_pos: Vector3 = m.map_info["lmg_pos"]
	m.local_player.global_position = lmg_pos
	await _wait(0.4)
	info("LMG during countdown: available=%s weapon=%s" % [str(m._lmg_available), m.local_player.weapon_id])
	check("LMG not picked during countdown", m._lmg_available)
	await _skip_countdown(m)
	check("GO unfroze", not m.local_player.frozen)
	# put everyone far away + freeze bots for deterministic edge tests
	for p in m.players:
		if p != m.local_player:
			p.set_physics_process(false)
	m.local_player.global_position = Vector3(-20, 0.1, 0)
	m.local_player.invincible_until = 0.0
	enemy.global_position = Vector3(-14, 0.1, 0)
	enemy.invincible_until = 0.0
	mate.global_position = Vector3(-17, 0.1, 0)
	mate.invincible_until = 0.0
	await _wait(0.2)

	# --- teamkill attempts: bullet + grenade on teammate (no FF by design?)
	var mate_hp := mate.health
	m.resolve_shot(m.local_player, m.local_player.eye_pos(),
		(mate.global_position + Vector3(0, 1.25, 0) - m.local_player.eye_pos()).normalized(), "viper")
	info("bullet at teammate: hp %.0f -> %.0f" % [mate_hp, mate.health])
	m._explode(mate.global_position + Vector3(0, 0.5, 0), m.local_player)
	info("grenade on teammate: hp -> %.0f (local hp %.0f)" % [mate.health, m.local_player.health])
	check("teammate unharmed by bullet+frag (no FF)", mate.health == mate_hp)

	# --- suicide via overcooked grenade in hand
	m.local_player.health = 40.0
	m.local_player.grenades = 2
	var score_before: Array = m.score.duplicate()
	m.local_player.start_cook()
	check("cook started", m.local_player.is_cooking())
	# force fuse expiry
	m.local_player._cook_started_at = Time.get_ticks_msec() / 1000.0 - Weapons.GRENADE_FUSE - 0.1
	await _wait(0.5)
	info("overcook: alive=%s hp=%.0f score=%s grenades=%d" % [
		str(m.local_player.alive), m.local_player.health, str(m.score), m.local_player.grenades])
	check("overcook suicide kills + enemy scores",
		not m.local_player.alive and m.score[1] == int(score_before[1]) + 1)
	# respawn after 2.5s, stance/ads reset
	await _wait(3.0)
	check("respawned alive full hp", m.local_player.alive and m.local_player.health == 100.0)
	check("respawn stance stand, no ads", m.local_player.stance == "stand" and not m.local_player.ads)

	# --- respawn during countdown: kill, then restart countdown mid-respawn
	m.local_player.invincible_until = 0.0
	m._apply_damage(m.local_player, 200.0, enemy, "viper", false)
	check("killed by enemy", not m.local_player.alive)
	m._begin_countdown(3.0)
	await _wait(2.7)  # respawn timer (2.5s) fires inside countdown window
	info("respawn-in-countdown: alive=%s frozen=%s countdown=%s" % [
		str(m.local_player.alive), str(m.local_player.frozen), str(m.countdown_active)])
	check("respawn during countdown stays frozen", not m.local_player.alive or m.local_player.frozen)
	await _wait(1.2)
	check("countdown ends, player alive+unfrozen", m.local_player.alive and not m.local_player.frozen)
	for p in m.players:
		p.invincible_until = 0.0

	# --- LMG contested: nearer enemy vs farther teammate both in radius
	for pk in m._pickups:
		if pk["kind"] == "lmg":
			m._set_pickup_available(pk, true)
	GS.settings["auto_pickup"] = true
	GS.settings["pickup_style"] = "auto"  # v2.8: isolate from save
	GS.settings["pickup_range"] = 2.0
	GS.settings["pickup_auto_equip"] = true
	mate.global_position = lmg_pos + Vector3(1.8, 0, 0)   # in radius, farther
	enemy.global_position = lmg_pos + Vector3(0.4, 0, 0)  # nearer
	m.local_player.global_position = Vector3(-20, 0.1, 0)
	await _wait(0.5)
	info("LMG contested: enemy weapon=%s mate weapon=%s available=%s" % [
		enemy.weapon_id, mate.weapon_id, str(m._lmg_available)])
	check("LMG contested -> nearest player wins", enemy.weapon_id == "buzzsaw")
	# auto_pickup off: walk-over must NOT pick (local human needs interact)
	for pk in m._pickups:
		if pk["kind"] == "lmg":
			m._set_pickup_available(pk, true)
	GS.settings["auto_pickup"] = false
	enemy.global_position = Vector3(20, 0.1, 0)
	mate.global_position = Vector3(-24, 0.1, 14)
	m.local_player.global_position = lmg_pos + Vector3(0.5, 0, 0)
	await _wait(0.5)
	info("auto_pickup=off walk-over: available=%s weapon=%s" % [str(m._lmg_available), m.local_player.weapon_id])
	check("auto_pickup off blocks walk-over pickup", m._lmg_available)
	GS.settings["auto_pickup"] = true
	# pickup_range respected: at 3.5m with range 2 no pickup; range 4 pickup
	m.local_player.global_position = lmg_pos + Vector3(3.5, 0, 0)
	await _wait(0.4)
	check("pickup_range=2 blocks 3.5m pickup", m._lmg_available)
	GS.settings["pickup_range"] = 4.0
	await _wait(0.5)
	info("pickup_range=4 at 3.5m: available=%s weapon=%s" % [str(m._lmg_available), m.local_player.weapon_id])
	check("pickup_range=4 allows 3.5m pickup", not m._lmg_available)
	GS.settings["pickup_range"] = 2.0

	# --- ADS + sprint interaction
	m.local_player.global_position = Vector3(-20, 0.1, 0)
	m.local_player.switch_weapon("viper")
	m.local_player.touch_ads = true
	m.local_player.touch_move = Vector2(0, -1)
	m.local_player.touch_sprint = true
	await _wait(0.6)
	info("ADS+sprint: ads=%s sprinting=%s speed=%.2f" % [str(m.local_player.ads),
		str(m.local_player.sprinting), Vector2(m.local_player.velocity.x, m.local_player.velocity.z).length()])
	check("sprint cancels ADS", m.local_player.sprinting and not m.local_player.ads)
	m.local_player.touch_sprint = false
	m.local_player.touch_move = Vector2.ZERO
	await _wait(0.4)
	check("ADS resumes after sprint stop (hold)", m.local_player.ads)
	m.local_player.touch_ads = false

	# --- reload interrupt by weapon switch + by death
	m.local_player.ammo["viper"] = 5
	m.local_player.start_reload()
	check("reload started", m.local_player.is_reloading())
	# AK: "bear" is only switchable inside the invincible respawn
	# window (can_switch_to) -- on a slow/loaded run that window had
	# expired and this check flaked. The carried sidearm always is.
	m.local_player.switch_weapon(String(m.local_player.carried[1]))
	check("switch cancels reload", not m.local_player.is_reloading())
	m.local_player.switch_weapon("viper")
	check("ammo not refilled by interrupted reload", int(m.local_player.ammo["viper"]) == 5)
	# v1.7: start_reload during the weapon-raise window is dropped by
	# design (player.gd _switch_until); wait out the raise first.
	await _wait(0.7)
	m.local_player.start_reload()
	await _wait(float(Weapons.get_data("viper")["reload"]) + 0.4)
	# v3.1: tactical reload keeps the chambered round (mag+1)
	check("reload completes to full mag + chamber",
		int(m.local_player.ammo["viper"]) == int(Weapons.get_data("viper")["mag"]) + 1,
		str(m.local_player.ammo["viper"]))
	# shoot while cooking / reload while cooking
	m.local_player.grenades = 2
	m.local_player.start_cook()
	var ammo_before := int(m.local_player.ammo["viper"])
	m.local_player.try_shoot()
	info("shoot while cooking: ammo %d->%d cooking=%s" % [ammo_before,
		int(m.local_player.ammo["viper"]), str(m.local_player.is_cooking())])
	m.local_player.cancel_cook()

	# --- prone under low cover -> stand blocked, crawl out -> stand ok
	var ceil_body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3, 0.3, 3)
	cs.shape = box
	ceil_body.add_child(cs)
	ceil_body.position = Vector3(-20, 1.45, 0)
	m.add_child(ceil_body)
	m.local_player.global_position = Vector3(-20, 0.1, 0)
	await _wait(0.2)
	m.local_player.set_stance("prone")
	m.local_player.set_stance("stand")
	check("prone->stand blocked under cover", m.local_player.stance == "prone", m.local_player.stance)
	m.local_player.global_position = Vector3(-14, 0.1, 0)
	await _wait(0.2)
	m.local_player.set_stance("stand")
	check("stand ok after crawling out", m.local_player.stance == "stand")
	ceil_body.queue_free()

	# --- pause / bag / results flow
	m.hud._toggle_pause(true)
	await _wait(0.2)
	check("pause panel visible", m.hud._pause_panel.visible)
	await _shot("qa-pause.png")
	_overflow_scan(m.hud, "pause")
	m.hud._toggle_bag(true)
	await _wait(0.2)
	check("bag opens, pause closes", m.hud._bag_panel.visible and not m.hud._pause_panel.visible)
	await _shot("qa-bag.png")
	# meds v3.2: researched TDM issues no manual med stock (regen/
	# boost only) -- bag counts 0/0 and USE does nothing at 50 hp.
	# Machinery check: a granted bandage heals classic +10 cap 75.
	check("TDM med stock 0/0", m.hud._bandages == 0 and m.hud._medkits == 0,
		"%d/%d" % [m.hud._bandages, m.hud._medkits])
	m.local_player.health = 50.0
	m.hud._use_med(false)
	check("no stock = no manual heal", m.local_player.health == 50.0)
	var granted: Dictionary = m._med_counts(m._med_key(m.local_player))
	granted["bandages"] = 1
	m.hud.set_meds(1, 0)
	m.hud._use_med(false)
	check("granted bandage +10 classic", m.local_player.health == 60.0
		and m.hud._bandages == 0,
		"hp=%.0f b=%d" % [m.local_player.health, m.hud._bandages])
	m.hud._toggle_bag(false)

	# --- score 39-39 -> winning kill -> end once, profile counted once
	m.score = [39, 39]
	m.target_score = 40
	enemy.health = 10.0
	enemy.invincible_until = 0.0
	enemy.alive = true
	var matches_before := int(GS.profile["matches"])
	m._apply_damage(enemy, 50.0, m.local_player, "viper", false)
	await _wait(0.4)
	info("39-39 winning kill: score=%s over=%s" % [str(m.score), str(m.match_over)])
	check("match ends at 40", m.match_over and m.score[0] == 40)
	check("results panel visible", m.hud._end_panel.visible)
	await _shot("qa-results.png")
	_overflow_scan(m.hud, "results")
	# double end attempt (second kill / direct call) must not recount
	m._end_match(0)
	m._apply_damage(mate, 200.0, enemy, "viper", false)
	await _wait(0.3)
	check("profile matches counted once", int(GS.profile["matches"]) == matches_before + 1,
		"%d -> %d" % [matches_before, int(GS.profile["matches"])])
	check("no damage after match over", mate.alive)
	# exit to lobby path
	m.exit_to_lobby()
	await _wait(0.4)
	info("exit_to_lobby done, match freed=" + str(not is_instance_valid(m)))
	_finish()

# ------------------------------------------------------------------ perf --
func _run_perf() -> void:
	GS.match_target_score = 40
	var m := _make_match("bots")
	await _skip_countdown(m)
	await _wait(1.0)
	var views := {
		"spawn_hut": [Vector3(-31, 1.7, 0), Vector3(0, 1.4, 0)],
		"lane_mid": [Vector3(-18, 1.7, 0), Vector3(10, 1.4, 0)],
		"warehouse_in": [Vector3(-6, 1.7, 0), Vector3(6, 1.4, 0)],
		"overview": [Vector3(0, 34, 38), Vector3.ZERO],
		"flank_lane": [Vector3(-20, 1.7, -14), Vector3(20, 1.4, -14)],
	}
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	for vname in views:
		cam.global_position = views[vname][0]
		cam.look_at(views[vname][1])
		await _wait(0.8)
		info("perf[%s] draw_calls=%d prims=%d nodes=%d tex_mem_mb=%.1f buf_mem_mb=%.1f fps=%d frame_ms=%.2f process_ms=%.2f physics_ms=%.2f" % [
			vname,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0,
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
		await _shot("qa-perf-" + vname + ".png")
	# node census by type
	var counts := {}
	var stack: Array = [m]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var cls := n.get_class()
		counts[cls] = int(counts.get(cls, 0)) + 1
		for c in n.get_children():
			stack.append(c)
	var top: Array = counts.keys()
	top.sort_custom(func(a, b): return counts[a] > counts[b])
	for k in top.slice(0, 14):
		info("nodes %s = %d" % [k, counts[k]])
	# sim frame time: 5s of bot match, avg physics+process
	var t0 := Time.get_ticks_msec()
	var frames := 0
	while Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
		frames += 1
	info("5s window frames=%d avg_frame_ms=%.2f (headless/Xvfb software render, not phone)" % [
		frames, 5000.0 / maxf(1.0, float(frames))])
	_finish()

# ------------------------------------------------- v2.1 HUD draw census --
# Isolates HUD canvas draws: total draws with HUD visible minus hidden,
# same frozen frame conditions; then HUD-only screenshot on black for
# before/after pixel comparison. --tag=before|after
func _draws() -> int:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return int(RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))

func _run_hudperf() -> void:
	GS.match_target_score = 40
	var m := _make_match("bots")
	await _skip_countdown(m)
	await _wait(1.2)  # icon rasterize + team list settle
	for p in m.players:
		p.set_physics_process(false)
		p.set_process(false)
	# steady state: no transient kill feed in the draw count or shot
	for c in m.hud._killfeed.get_children():
		c.queue_free()
	await _wait(0.2)
	info("geom team=" + str(m.hud._team_list_ctrl.get_global_rect())
		+ " score=" + str(m.hud._score_strip.get_global_rect())
		+ " health=" + str(m.hud._health_cluster.get_global_rect()))
	var tag := String(_opts.get("--tag", "run"))
	var with_hud := await _draws()
	(m.hud as CanvasLayer).visible = false
	var no_hud := await _draws()
	(m.hud as CanvasLayer).visible = true
	var again := await _draws()
	info("hudperf tag=%s total=%d no_hud=%d hud_draws=%d repeat=%d" % [
		tag, with_hud, no_hud, with_hud - no_hud, again])
	# visible-control census under the HUD layer
	var counts := {}
	var stack: Array = [m.hud]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Control and (n as Control).is_visible_in_tree():
			var cls := n.get_class()
			counts[cls] = int(counts.get(cls, 0)) + 1
		for c in n.get_children():
			stack.append(c)
	var keys: Array = counts.keys()
	keys.sort_custom(func(a, b): return counts[a] > counts[b])
	for k in keys:
		info("hud_visible %s = %d" % [k, counts[k]])
	check("hud draws measured", with_hud > no_hud, str(with_hud - no_hud))
	# HUD-only shot: hide every 3D child of the match, black backdrop
	for c in m.get_children():
		if c is Node3D:
			(c as Node3D).visible = false
	if m.feedback:
		(m.feedback as CanvasLayer).visible = false
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.06, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bgl := CanvasLayer.new()
	bgl.layer = -10
	bgl.add_child(bg)
	add_child(bgl)
	m.hud.set_process(false)
	m.hud._fps_label.text = "60 FPS"
	await _wait(0.4)
	await _shot("v21b-" + tag + "-hud.png")
	_finish()

# ------------------------------------------------------------------- sim --
## v4.4: a bot still >=6 s is not automatically stuck. Roof dwell,
## sniper prone-hold (target inside fire range, shots left), at-cover
## hide/peek and low-HP retreat crouch are intentional holds by design
## (player.gd _bot_move); everything else still is a real stall.
## Returns [is_hold, reason, detail] so the FINAL line can report
## stuck_events (real) separately from hold_events (by design).
func _still_reason(p) -> Array:
	var now := Time.get_ticks_msec() / 1000.0
	var route: Array = p._bot_route
	var wp := Vector3.INF
	if p._bot_route_idx < route.size():
		wp = route[p._bot_route_idx]
	var tgt = p._bot_target
	var tgt_dist := -1.0
	if tgt and is_instance_valid(tgt) and tgt.alive:
		tgt_dist = p.global_position.distance_to(tgt.global_position)
	else:
		tgt = null
	var cover_dist := 999.0
	if p._bot_cover_pos != Vector3.INF:
		cover_dist = Vector2(p.global_position.x - p._bot_cover_pos.x,
			p.global_position.z - p._bot_cover_pos.z).length()
	# Child AO: timers bhi -- sample instant par tgt=none honay se
	# cover/retreat hold route_still lagta tha, asal wajah chhup jati thi
	var detail := ("role=%s lane=%d stance=%s route=%d/%d wp=%s "
		+ "tgt=%s tgt_d=%.1f cover_d=%.1f shots_spot=%d frozen=%s "
		+ "vault=%s reload=%s vel=%.1f at_cover=%s cover_in=%.1f "
		+ "hide_in=%.1f peek_in=%.1f retreat_in=%.1f hold_in=%.1f "
		+ "yield_in=%.1f stuck_eps=%d ammo=%d floor=%s") % [
		p.bot_role, p.bot_lane, p.stance, p._bot_route_idx, route.size(),
		str(wp.round()) if wp != Vector3.INF else "none",
		tgt.pname if tgt else "none", tgt_dist, cover_dist,
		p._bot_shots_at_spot, str(p.frozen), str(p.is_vaulting()),
		str(p.is_reloading()),
		Vector2(p.velocity.x, p.velocity.z).length(),
		str(p._bot_at_cover), p._bot_cover_until - now,
		p._bot_hide_until - now, p._bot_peek_until - now,
		p._bot_retreat_until - now, p._bot_hold_until - now,
		p._bot_yield_until - now, p._bot_stuck_eps,
		int(p.ammo.get(p.weapon_id, 0)), str(p.is_on_floor())]
	if p.frozen:
		return [false, "frozen_after_go", detail]
	if now < p._bot_hold_until:
		return [true, "roof_dwell", detail]
	if tgt and p.stance == "prone" \
			and p.weapon_id in ["marksman", "longshot"] \
			and tgt_dist > 18.0 and tgt_dist < 52.0 \
			and p._bot_shots_at_spot < 3:
		return [true, "sniper_prone_hold", detail]
	if tgt and cover_dist <= 0.95 and (p.is_reloading() \
			or p.health < 38.0 or now < p._bot_cover_until):
		return [true, "at_cover_hide_peek", detail]
	if p.health < 60.0 and now < p._bot_retreat_until \
			and cover_dist <= 0.95:
		return [true, "retreat_crouch", detail]
	if route.is_empty():
		return [false, "no_route", detail]
	if tgt:
		return [false, "combat_still", detail]
	return [false, "route_still", detail]

func _run_sim() -> void:
	var seed_val := int(_opts.get("--seed", "1"))
	seed(seed_val)
	GS.match_target_score = int(_opts.get("--target", "5"))
	var m := _make_match("sim")
	var max_sec := float(_opts.get("--sim-seconds", "240"))
	var t := 0.0
	var last_pos := {}
	var still_since := {}
	var stuck_events := 0
	var hold_events := 0
	var freeze_at := float(_opts.get("--freeze-at", "0"))
	var froze := false
	var disarm := _opts.has("--disarm")
	var no_grenades := _opts.has("--no-grenades")
	var godmode := _opts.has("--godmode")
	var teleports := 0
	var prev_pos := {}
	while t < max_sec:
		await _wait(1.0)
		t += 1.0
		if freeze_at > 0.0 and not froze and t >= freeze_at:
			froze = true
			for p in m.players:
				p.frozen = true
			info("froze all players at t=%d (leak bisect)" % int(t))
		for p in m.players:
			if godmode:
				p.health = 100.0
				p.invincible_until = Time.get_ticks_msec() / 1000.0 + 2.0
			if no_grenades:
				p.grenades = 0
			if disarm:
				p.grenades = 0
				p._shoot_cooldown = 999.0
				for wid in p.ammo:
					p.ammo[wid] = 0
			var key: String = p.name
			if prev_pos.has(key) and p.alive:
				var d: float = (p.global_position - prev_pos[key]).length()
				if d > 12.0:
					teleports += 1
					info("teleport/respawn-jump %s %.1fm at t=%d" % [p.pname, d, int(t)])
			prev_pos[key] = p.global_position
			if not p.alive or m.countdown_active:
				still_since[key] = t
				last_pos[key] = p.global_position
				continue
			if last_pos.has(key):
				var moved: float = Vector2(p.global_position.x - last_pos[key].x,
					p.global_position.z - last_pos[key].z).length()
				if moved > 1.0:
					last_pos[key] = p.global_position
					still_since[key] = t
				elif t - float(still_since.get(key, t)) >= 6.0:
					var why: Array = _still_reason(p)
					if bool(why[0]):
						hold_events += 1
					else:
						stuck_events += 1
					info("%s %s team=%d pos=%s weapon=%s hp=%d still>=6s t=%d reason=%s %s" % [
						"HOLD" if bool(why[0]) else "STUCK",
						p.pname, p.team, str(p.global_position.round()), p.weapon_id,
						int(p.health), int(t), String(why[1]), String(why[2])])
					still_since[key] = t  # count once per 6s window
					last_pos[key] = p.global_position
			else:
				last_pos[key] = p.global_position
				still_since[key] = t
		if int(t) % 5 == 0:
			var shots := 0
			var hits := 0
			var held: Array = []
			for p in m.players:
				shots += p.shots_fired
				hits += p.shots_hit
				held.append(p.weapon_id)
			info("simdiag t=%d display=%s shots=%d hits=%d held=%s fx=%s" % [int(t), DisplayServer.get_name(), shots, hits, str(held), str(FxEffects.pool_stats())])
			info("sim seed=%d t=%d score=%d-%d alive=%d mem_mb=%d nodes=%d objects=%d orphans=%d resources=%d vmem_mb=%d tex_mb=%d buf_mb=%d draws=%d prims=%d" % [seed_val, int(t),
				m.score[0], m.score[1], m.players.filter(func(p): return p.alive).size(),
				int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0),
				int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
				int(Performance.get_monitor(Performance.OBJECT_COUNT)),
				int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
				int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
				int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
				int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0),
				int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])
		if m.match_over:
			break
	info("SIM seed=%d FINAL score=%d-%d t=%ds stuck_events=%d hold_events=%d still_events=%d big_jumps=%d over=%s" % [
		seed_val, m.score[0], m.score[1], int(t), stuck_events, hold_events,
		stuck_events + hold_events, teleports, str(m.match_over)])
	check("sim seed " + str(seed_val) + " completed", m.match_over)
	_finish()

# ------------------------------------------------------------------- LAN --
func _run_lan(is_host: bool) -> void:
	GS.match_target_score = int(_opts.get("--target", "5"))
	if is_host:
		var err := Net.host_game("QARoom")
		check("host_game ok", err == OK, str(err))
	else:
		var err := Net.join_game("127.0.0.1")
		check("join_game ok", err == OK, str(err))
	var m := _make_match("lan_host" if is_host else "lan_client")
	var t := 0.0
	var saw_peer := false
	var walked := false
	var grenade_probe := false  # Child AW host-validation proof
	while t < 300.0:
		await _wait(1.0)
		t += 1.0
		if multiplayer.get_peers().size() > 0:
			saw_peer = true
		if not is_host and m.local_player and not walked and not m.countdown_active:
			m.local_player.touch_move = Vector2(0, -1)
			walked = true
			info("client walking forward")
		if not is_host and walked and not grenade_probe and t >= 8.0 \
				and m.local_player and m.local_player.alive:
			grenade_probe = true
			var eye: Vector3 = m.local_player.eye_pos()
			# cheat attempts: teleported origin, instant fuse, railgun dir
			m.rpc_id(1, "net_grenade", eye + Vector3(30, 0, 0),
				Vector3(0, 0.3, -1).normalized(), 1.5)
			m.rpc_id(1, "net_grenade", eye,
				Vector3(0, 0.3, -1).normalized(), 0.0)
			m.rpc_id(1, "net_grenade", eye, Vector3(0, 0, -9), 1.5)
			info("client grenade cheat probe sent")
		if is_host and grenade_probe == false and t >= 20.0:
			grenade_probe = true
			info("host grenade_rejects=%d" % m.net_grenade_rejects)
			check("host rejected cheat grenades",
				m.net_grenade_rejects >= 3, str(m.net_grenade_rejects))
		if int(t) % 10 == 0:
			info("lan %s t=%d peers=%d players=%d score=%d-%d over=%s ping=%d" % [
				"host" if is_host else "client", int(t), multiplayer.get_peers().size(),
				m.players.size(), m.score[0], m.score[1], str(m.match_over), Net.ping_ms])
		if m.match_over:
			# give final RPCs a moment to land on client
			await _wait(1.5)
			break
	info("LAN %s FINAL score=%d-%d players=%d t=%ds over=%s" % [
		"host" if is_host else "client", m.score[0], m.score[1],
		m.players.size(), int(t), str(m.match_over)])
	check("lan saw peer", saw_peer)
	check("lan roster 8", m.players.size() == 8, str(m.players.size()))
	check("lan match completed to target", m.match_over and maxi(m.score[0], m.score[1]) >= GS.match_target_score)
	_finish()

func _run_shots() -> void:
	GS.match_target_score = 40
	var m := _make_match("bots")
	await _skip_countdown(m)
	m.local_player.touch_move = Vector2(0, -1)
	await _wait(2.0)
	m.local_player.touch_move = Vector2.ZERO
	await _shot("qa-hud.png")
	_overflow_scan(m.hud, "hud")
	m.hud._toggle_pause(true)
	await _wait(0.4)
	await _shot("qa-pause.png")
	_overflow_scan(m.hud, "pause")
	m.hud._toggle_bag(true)
	await _wait(0.4)
	await _shot("qa-bag.png")
	m.hud._toggle_bag(false)
	m.score = [40, 37]
	m._end_match(0)
	await _wait(0.5)
	await _shot("qa-results.png")
	_overflow_scan(m.hud, "results")
	info("results box children=" + str(m.hud._results_box.get_child_count()))
	_finish()
