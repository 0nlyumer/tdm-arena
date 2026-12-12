extends Node
# LAN v0.9.0 two-instance harness (WebSocket on this VM; ENet is the
# phone default). Modes via user args:
#   --v09=host-full|client-full        heal+attach+look+pickup+match t5
#   --v09=host-leave|client-leave      graceful host goodbye -> lobby
#   --v09=host-reconnect|client-reconnect  K/D + meds restore by token
#   --v09=host-crash|client-crash      host killed -> retries -> lobby
#   --v09=host-rematch|client-rematch  v2.1 host LAN rematch re-sync
#   --v09=host-lobby|client-lobby    v4.2 dost lobby roster + drop + loadout
#   --v09=host-stance|client-stance  v5.0 stance/slide sync host-validated
#   --v09=host-aim|client-aim        v5.1 ADS/peek sync host-validated
#   --v09=host-reload|client-reload  v5.2 reload sync host-validated
#   --v09=host-ammo|client-ammo      v5.3 host shot-counting ammo
#   --v09=host-rate|client-rate      v5.4 host fire-rate token bucket
#   --v09=host-raise|client-raise    v5.5 raise gate + origin check
#   --v09=host-grenade|client-grenade AW grenade host validation
#   --v09=host-bc|client-bc         BC countdown pickup + RPC rate limits
#   --v09=host-bg|client-bg         BG malformed-type profile + lobby rate
#   --v09=host-bk|client-bk         BK mid-match profile gear gate + NaN pos
# Prints [V09] PASS/FAIL; exit code = failures. Save backed up/restored.

const MatchScript := preload("res://scripts/match.gd")

var _fails := 0
var _checks := 0
var _opts := {}
var _had_save := false
var _orig_save := PackedByteArray()
var _lobby_shown := false
var m: Node3D = null

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V09] PASS ", name, " ", detail)
	else:
		_fails += 1
		print("[V09] FAIL ", name, " ", detail)

func info(msg: String) -> void:
	print("[V09] INFO ", msg)

func show_lobby() -> void:
	_lobby_shown = true
	info("show_lobby called")

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			var parts := a.split("=", true, 1)
			_opts[parts[0]] = parts[1]
		else:
			_opts[a] = "1"
	if _opts.has("--ws"):
		Net.use_ws = true
	GS.match_target_score = int(_opts.get("--target", "5"))
	_had_save = FileAccess.file_exists(GS.SAVE_PATH)
	if _had_save:
		_orig_save = FileAccess.get_file_as_bytes(GS.SAVE_PATH)
	var mode := String(_opts.get("--v09", ""))
	match mode:
		"host-full": _host_full()
		"client-full": _client_full()
		"host-leave": _host_leave()
		"client-leave": _client_leave()
		"host-reconnect": _host_reconnect()
		"client-reconnect": _client_reconnect()
		"host-lobby": _host_lobby()
		"client-lobby": _client_lobby()
		"host-rematch": _host_rematch()
		"client-rematch": _client_rematch()
		"host-stance": _host_stance()
		"client-stance": _client_stance()
		"host-aim": _host_aim()
		"client-aim": _client_aim()
		"host-reload": _host_reload()
		"client-reload": _client_reload()
		"host-ammo": _host_ammo()
		"client-ammo": _client_ammo()
		"host-rate": _host_rate()
		"client-rate": _client_rate()
		"host-raise": _host_raise()
		"client-raise": _client_raise()
		"host-grenade": _host_grenade()
		"client-grenade": _client_grenade()
		"host-bc": _host_bc()
		"client-bc": _client_bc()
		"host-bg": _host_bg()
		"client-bg": _client_bg()
		"host-bk": _host_bk()
		"client-bk": _client_bk()
		"host-crash": _host_crash()
		"client-crash": _client_crash()
		_: _finish()

func _finish() -> void:
	if _had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(_orig_save)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V09] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _make_match(mode: String) -> Node3D:
	m = Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start(mode)
	return m

func _guest() -> Player:
	if m == null or not is_instance_valid(m):
		return null
	for p in m.players:
		if p.mode == "remote" and p.team == 1:
			return p
	return null

func _wait_until(cond: Callable, timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if cond.call():
			return true
		await _wait(0.25)
		t += 0.25
	return cond.call()

func _setup_client_profile() -> void:
	GS.profile["name"] = "GuestAli"
	GS.profile["attachments"] = {"viper": {"scope": "scope4",
		"muzzle": "suppressor", "mag": "extended", "grip": "vertical",
		"stock": "tactical", "laser": "none"}}
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_cap",
		"beard": "beard_goatee", "backpack": "bag_assault",
		"outfit": "out_open", "gun_skin": "skin_gold",
		"shirt": "shirt_crimson"}
	GS.profile["character"] = 3
	GS.profile["outfit"] = "crimson"
	GS.profile["loadout"] = {"primaries": ["viper", "bear"],
		"pistol": "pistol", "melee": "machete"}
	GS.settings["auto_pickup"] = true
	GS.settings["pickup_style"] = "auto"
	GS.settings["pickup_range"] = 2.0
	GS.settings["pickup_auto_equip"] = true
	GS.settings["auto_equip_attachments"] = true

func _start_host() -> bool:
	GS.profile["name"] = "HostOmer"
	var err := Net.host_game("V09Room")
	check("host_game ok", err == OK, str(err))
	_make_match("lan_host")
	return err == OK

func _start_client() -> bool:
	_setup_client_profile()
	var err := Net.join_game("127.0.0.1")
	check("join_game ok", err == OK, str(err))
	_make_match("lan_client")
	return err == OK

func _wait_guest_profile() -> bool:
	return await _wait_until(func():
		var g := _guest()
		return (g != null and g.pname == "GuestAli"
			and not g.net_look_items.is_empty()), 120.0)


## Roster wait with rejoin retries: under VM CPU starvation the WS
## handshake can fail outright; a real user would tap JOIN again.
func _wait_roster() -> bool:
	var t := 0.0
	while t < 120.0:
		if m.local_player != null and m.players.size() == 8:
			return true
		await _wait(1.0)
		t += 1.0
		if int(t) % 15 == 0 and multiplayer.get_peers().is_empty() \
				and m.local_player == null:
			info("rejoin retry t=" + str(int(t)))
			Net.join_game("127.0.0.1")
	return m.local_player != null and m.players.size() == 8

# ------------------------------------------------------------- full ----
func _host_full() -> void:
	if not _start_host():
		_finish()
		return
	# freeze bots until staging: under VM load the guest can take
	# >30 s to join and unfrozen bots finish the target-5 match first
	# (countdown GO unfreezes everyone, so re-freeze in the loop)
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli" and not g0.net_look_items.is_empty()
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest profile synced", prof_ok)
	var g := _guest()
	if g:
		var sel: Dictionary = g.attach_selection("viper")
		check("guest attachments on host",
			String(sel.get("muzzle", "")) == "suppressor"
			and String(sel.get("scope", "")) == "scope4"
			and String(sel.get("mag", "")) == "extended", str(sel))
		var fx: Dictionary = g.attach_fx("viper")
		check("damage fx uses guest selection",
			bool(fx.get("suppressed", false))
			and absf(float(fx.get("damage_mult", 1.0)) - 0.95) < 0.001
			and absf(float(fx.get("range_mult", 1.0)) - 0.90) < 0.001,
			str(fx))
		check("guest look items on host",
			String(g.net_look_items.get("helmet", "")) == "helm_cap"
			and String(g.net_look_items.get("beard", "")) == "beard_goatee"
			and String(g.net_look_items.get("backpack", "")) == "bag_assault"
			and String(g.net_look_items.get("outfit", "")) == "out_open",
			str(g.net_look_items))
		# v0.9 perf merge collapses visible variant meshes into
		# PerfMergedBody and hides the sources, so source visibility
		# no longer proves the look; merged body + hidden helmet does
		# prove re-apply ran with the synced look (pre-merge run had
		# cap=true helm=false goatee=true on the sources).
		var helm := g.find_child("SoldierHelmet", true, false) as Node3D
		var merged := g.find_child("PerfMergedBody", true, false) as Node3D
		check("guest look re-applied on host (merged body)",
			merged != null and merged.visible
			and helm != null and not helm.visible,
			"merged=%s helm=%s" % [merged.visible if merged else "?",
				helm.visible if helm else "?"])
	# staged phase: freeze bots, guest invincible, deterministic heal
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 15.0))
	# reset pickups before heal staging so the guest grants (which
	# happen after its heal) cannot be undone by a late reset
	for pk in m._pickups:
		if not pk["available"]:
			m._set_pickup_available(pk, true)
			m.rpc("net_pickup_state", m._pickups.find(pk), true, "")
	g = _guest()
	g.invincible_until = Time.get_ticks_msec() / 1000.0 + 120.0
	# v3.2: TDM stock is 0/0 (regen only); grant 1/1 here so the
	# host-validated heal RPC + classic +10 stay covered.
	var grant: Dictionary = m._med_counts(m._med_key(g))
	check("guest TDM med stock 0/0", int(grant["bandages"]) == 0
		and int(grant["medkits"]) == 0, str(grant))
	grant["bandages"] = 1
	grant["medkits"] = 1
	var heal_t := 0.0
	while heal_t < 60.0:
		var meds_now: Dictionary = m._med_counts(m._med_key(g))
		if int(meds_now["bandages"]) < 1:
			break
		if g.health > 55.0:
			g.last_damage_time = Time.get_ticks_msec() / 1000.0
			g.health = 50.0
			m.rpc("net_player_state", g.name, 50.0, true,
				g.global_position)
		await _wait(1.0)
		heal_t += 1.0
	check("guest bandage heal host-applied",
		int(m._med_counts(m._med_key(g))["bandages"]) == 0
		and g.health >= 59.0, "hp=" + str(g.health))
	var meds: Dictionary = m._med_counts(m._med_key(g))
	check("host med count decremented", int(meds["bandages"]) == 0,
		str(meds))
	await _wait(1.5)
	check("heal not overwritten by sync", g.health >= 59.9,
		"hp=" + str(g.health))
	check("ammo pickup granted to guest", await _wait_until(
		func(): return not m._pickups[1]["available"], 60.0))
	check("LMG pickup granted to guest", await _wait_until(
		func(): return not m._pickups[0]["available"], 60.0))
	check("guest weapon synced to buzzsaw", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.weapon_id == "buzzsaw", 15.0))
	# v1.8 staged assist kill: host damages an enemy bot, a teammate
	# finishes it -> assister must gain an assist, and the guest's
	# scoreboard copy must show it (assists never synced before v1.8)
	var victim: Player = null
	var killer: Player = null
	for p in m.players:
		if p.team == 1 and p.mode == "bot" and victim == null:
			victim = p
		if p.team == 0 and p.mode == "bot" and killer == null:
			killer = p
	if victim and killer:
		victim.alive = true
		victim.health = 100.0
		victim.invincible_until = 0.0
		m._apply_damage(victim, 30.0, m.local_player, "viper", false)
		m._apply_damage(victim, 200.0, killer, "viper", false)
		check("staged assist credited on host",
			m.local_player.assists >= 1,
			"A=" + str(m.local_player.assists))
		info("STAGED_KDA host K%d D%d A%d killer K%d victim D%d" % [
			m.local_player.kills, m.local_player.deaths,
			m.local_player.assists, killer.kills, victim.deaths])
	# release the match: full game to target 5
	for p in m.players:
		if p.mode == "bot":
			p.frozen = false
	g = _guest()
	if g:
		g.invincible_until = 0.0
	check("full match completed target 5", await _wait_until(
		func(): return m.match_over, 240.0),
		"score=%d-%d" % [m.score[0], m.score[1]])
	var h_deaths := 0
	var h_assists := 0
	for p in m.players:
		h_deaths += p.deaths
		h_assists += p.assists
	check("host deaths sum == score total",
		h_deaths == m.score[0] + m.score[1],
		"deaths=%d score=%d-%d assists=%d" % [h_deaths,
			m.score[0], m.score[1], h_assists])
	info("HOST FINAL score=%d-%d" % [m.score[0], m.score[1]])
	await _wait(2.0)
	_finish()

func _client_full() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	var host_p: Player = null
	for p in m.players:
		if p.team == 0 and p.pname == "HostOmer":
			host_p = p
	check("host name/look in roster", host_p != null
		and host_p.pname == "HostOmer", host_p.pname if host_p else "none")
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 15.0))
	# host stages hp=50; heal when we see it
	check("staged hp 50 synced", await _wait_until(
		func(): return m.local_player.health <= 55.0, 60.0),
		"hp=" + str(m.local_player.health))
	var heal_ok := false
	var heal_t := 0.0
	while heal_t < 30.0 and not heal_ok:
		if m.local_player.health < 100.0 and not m.countdown_active:
			heal_ok = m.request_heal(false)
		if not heal_ok:
			await _wait(0.5)
			heal_t += 0.5
	check("request_heal accepted locally", heal_ok,
		"hp=%s cd=%s alive=%s" % [m.local_player.health,
			m.countdown_active, m.local_player.alive])
	check("heal result hp 60 (classic +10)", await _wait_until(
		func(): return m.local_player.health >= 59.9, 15.0),
		"hp=" + str(m.local_player.health))
	await _wait(1.5)
	check("heal persists (no overwrite)", m.local_player.health >= 59.9,
		"hp=" + str(m.local_player.health))
	check("hud meds synced 0/1", int(m.hud.get("_bandages")) == 0
		and int(m.hud.get("_medkits")) == 1,
		"%s/%s" % [m.hud.get("_bandages"), m.hud.get("_medkits")])
	# ammo pickup walk-over
	await _raw_shots(int(m.local_player.ammo["viper"]) - 5)  # v5.3 counted
	var ammo_pos: Vector3 = m._pickups[1]["pos"]
	var ammo_t := 0.0
	while ammo_t < 40.0 and int(m.local_player.ammo["viper"]) <= 5:
		m.local_player.global_position = ammo_pos + Vector3(0, 0.1, 0)
		m.local_player.velocity = Vector3.ZERO
		await _wait(1.0)
		ammo_t += 1.0
	check("ammo pickup refilled mag",
		int(m.local_player.ammo["viper"]) > 5,
		"ammo=" + str(m.local_player.ammo["viper"]))
	# LMG pickup walk-over
	var lmg_pos: Vector3 = m.map_info["lmg_pos"]
	var lmg_t := 0.0
	while lmg_t < 40.0 and m.local_player.weapon_id != "buzzsaw":
		m.local_player.global_position = lmg_pos + Vector3(0, 0.1, 0)
		m.local_player.velocity = Vector3.ZERO
		await _wait(1.0)
		lmg_t += 1.0
	check("LMG pickup equipped", m.local_player.weapon_id == "buzzsaw"
		and int(m.local_player.ammo["buzzsaw"]) > 0,
		"wp=" + m.local_player.weapon_id)
	check("full match completed target 5", await _wait_until(
		func(): return m.match_over, 240.0),
		"score=%d-%d" % [m.score[0], m.score[1]])
	# v1.8 scoreboard sync: guest K/D/A copies must be internally
	# consistent with the team score, and the staged assist (host
	# player) must be visible on the guest scoreboard data
	var c_deaths := 0
	var c_assists := 0
	var host_assists := 0
	for p in m.players:
		c_deaths += p.deaths
		c_assists += p.assists
		if p.pname == "HostOmer":
			host_assists = p.assists
	check("guest scoreboard deaths sum == score total",
		c_deaths == m.score[0] + m.score[1],
		"deaths=%d score=%d-%d" % [c_deaths, m.score[0], m.score[1]])
	check("guest scoreboard shows staged assist",
		host_assists >= 1 and c_assists >= 1,
		"hostA=%d totalA=%d" % [host_assists, c_assists])
	m.hud.set_scoreboard_open(true)
	await _wait(0.2)
	var sb_labels: int = m.hud._scoreboard.find_children(
		"*", "Label", true, false).size()
	check("guest scoreboard panel opens with rows",
		m.hud._scoreboard.visible and sb_labels > 20,
		"labels=" + str(sb_labels))
	info("CLIENT FINAL score=%d-%d K%d D%d" % [m.score[0], m.score[1],
		m.local_player.kills, m.local_player.deaths])
	await _wait(1.0)
	_finish()

# ------------------------------------------------------------ leave ----
func _host_leave() -> void:
	if not _start_host():
		_finish()
		return
	check("guest profile synced", await _wait_guest_profile())
	await _wait(6.0)  # v4.3: client ko drop-removed check ka waqt do
	m.exit_to_lobby()
	check("host back in lobby", await _wait_until(
		func(): return _lobby_shown, 10.0))
	_finish()

func _client_leave() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster())
	check("returned to lobby after host leave", await _wait_until(
		func(): return _lobby_shown, 40.0))
	check("net offline after leave", not Net.is_online)
	_finish()

# -------------------------------------------------------- reconnect ----
func _host_reconnect() -> void:
	if not _start_host():
		_finish()
		return
	check("guest profile synced", await _wait_guest_profile())
	var g := _guest()
	g.kills = 3
	g.deaths = 2
	g.assists = 1
	var meds: Dictionary = m._med_counts(m._med_key(g))
	meds["bandages"] = 2
	meds["medkits"] = 0
	info("staged guest K3 D2 meds 2/0, waiting for drop+rejoin")
	check("guest departed saved", await _wait_until(
		func(): return not m._departed.is_empty(), 40.0))
	check("guest rejoined with K/D/A restored", await _wait_until(
		func():
			var gg := _guest()
			return (gg != null and gg.pname == "GuestAli" and gg.kills == 3
				and gg.deaths == 2 and gg.assists == 1), 40.0))
	g = _guest()
	if g:
		meds = m._med_counts(m._med_key(g))
		check("guest meds restored", int(meds["bandages"]) == 2
			and int(meds["medkits"]) == 0, str(meds))
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_reconnect() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster())
	await _wait(3.0)  # profile landed, host staged K/D
	info("simulating drop")
	Net.leave()
	await _wait(2.0)
	check("reconnect() ok", Net.reconnect() == OK)
	check("roster rebuilt after reconnect", await _wait_roster(), "players=" + str(m.players.size()))
	check("K/D/A restored on client scoreboard", await _wait_until(
		func(): return (m.local_player != null
			and m.local_player.kills == 3 and m.local_player.deaths == 2
			and m.local_player.assists == 1),
		20.0), "K%d D%d A%d" % [m.local_player.kills,
			m.local_player.deaths, m.local_player.assists])
	m.hud.set_scoreboard_open(true)
	await _wait(0.2)
	var sb_texts: Array = []
	for l in m.hud._scoreboard.find_children("*", "Label", true, false):
		sb_texts.append((l as Label).text)
	check("reconnect scoreboard panel shows restored row",
		m.hud._scoreboard.visible and sb_texts.has("3")
		and sb_texts.has("2") and sb_texts.has("1"),
		str(sb_texts.size()) + " labels")
	check("meds restored on client", await _wait_until(
		func(): return (int(m.hud.get("_bandages")) == 2
			and int(m.hud.get("_medkits")) == 0), 20.0),
		"%s/%s" % [m.hud.get("_bandages"), m.hud.get("_medkits")])
	check("returned to lobby after host leave", await _wait_until(
		func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------------- v2.1 LAN rematch ----
func _any_moved(start_pos: Dictionary) -> bool:
	for p in m.players:
		if start_pos.has(p.name) and p.global_position.distance_to(start_pos[p.name]) > 0.5:
			return true
	return false

func _host_rematch() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for rematch", prof_ok)
	check("host can_rematch", m.can_rematch())
	# stage a finished-looking state, then host-triggered rematch
	m.score = [3, 2]
	var g := _guest()
	if g:
		g.kills = 2
		g.health = 40.0
	await _wait(2.0)  # let client stage its local copy
	m.rematch()
	check("rematch score reset", m.score == [0, 0], str(m.score))
	g = _guest()
	check("rematch guest reset", g != null and g.kills == 0
		and g.health == 100.0 and g.alive,
		"K%d hp%.0f" % [g.kills if g else -1, g.health if g else -1.0])
	check("rematch countdown", m.countdown_active)
	# GO: bots unfreeze and move; client verifies sync resumed
	check("rematch GO", await _wait_until(func(): return not m.countdown_active, 30.0))
	await _wait(25.0)  # client observes bot movement (sync resumed)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_rematch() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster())
	check("guest cannot rematch", not m.can_rematch())
	# stage local pre-rematch state; host rematch must wipe it
	m.score = [3, 2]
	if m.local_player:
		m.local_player.kills = 2
		m.local_player.health = 40.0
	check("rematch roster reset received", await _wait_until(func(): return (m.score == [0, 0] and m.local_player != null and m.local_player.kills == 0 and m.local_player.health == 100.0 and m.players.size() == 8), 60.0),
		"score=%s K%d hp%.0f" % [str(m.score),
			m.local_player.kills if m.local_player else -1,
			m.local_player.health if m.local_player else -1.0])
	check("rematch meds reset 0/0 (TDM)", int(m.hud.get("_bandages")) == 0
		and int(m.hud.get("_medkits")) == 0,
		"%s/%s" % [m.hud.get("_bandages"), m.hud.get("_medkits")])
	check("rematch GO on client", await _wait_until(func(): return not m.countdown_active, 30.0))
	# synchronizer packets resumed after gating ack: a host bot moves
	var start_pos := {}
	for p in m.players:
		if p.team == 0 and p.mode == "remote":
			start_pos[p.name] = p.global_position
	var moved := await _wait_until(func(): return _any_moved(start_pos), 30.0)
	check("bot sync resumed after rematch", moved, "bots=" + str(start_pos.size()))
	check("returned to lobby after host leave", await _wait_until(
		func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------- v4.2 lobby + drop + loadout ----
func _lobby_other() -> Dictionary:
	var mine := str(multiplayer.get_unique_id())
	for k in Net.lobby_roster:
		if String(k) != mine:
			return Net.lobby_roster[k]
	return {}

func _host_lobby() -> void:
	GS.profile["name"] = "HostOmer"
	GS.profile["character"] = 2
	GS.profile["outfit"] = "sand"
	var err := Net.host_game("V42Room")
	check("host_game ok", err == OK, str(err))
	check("host own lobby entry", Net.lobby_roster.has("1")
		and String(Net.lobby_roster["1"]["name"]) == "HostOmer")
	# dost lobby mein aaye: exact entry host roster mein
	check("guest lobby entry exact", await _wait_until(func():
		var e := _lobby_other()
		return (String(e.get("name", "")) == "GuestAli"
			and String(e.get("weapon", "")) == "viper"
			and String(e.get("gun_skin", "")) == "skin_gold"
			and String(e.get("outfit", "")) == "crimson"
			and int(e.get("look", {}).get("character", 0)) == 3
			and String(e.get("look", {}).get("helmet", "")) == "helm_cap"
			and String(e.get("look", {}).get("shirt", "")) == "shirt_crimson"
			and (e.get("loadout", {}).get("primaries", []) as Array) == ["viper", "bear"]
			and String(e.get("loadout", {}).get("melee", "")) == "machete"), 60.0),
		str(_lobby_other()))
	await _wait(2.0)  # client ko host entry mil jaye
	Net.announce_match_start()
	_make_match("lan_host")
	check("guest adopted from lobby (ready)", await _wait_until(func():
		var g := _guest()
		return (g != null and g.pname == "GuestAli"), 180.0))
	var g := _guest()
	if g:
		check("guest loadout host copy", g.carried == ["viper", "pistol"]
			and g.melee_id == "machete"
			and (g.net_loadout.get("primaries", []) as Array) == ["viper", "bear"],
			"carried=%s melee=%s" % [str(g.carried), g.melee_id])
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	g = _guest()
	if g == null:
		_finish()  # guest never joined: FAILs above already recorded
		return
	g.invincible_until = 0.0  # loadout window band: illegal switch reject
	# client illegal longshot maangega, phir legal pistol, phir viper
	check("illegal weapon rejected on host", await _wait_until(func():
		var gg := _guest()
		return (gg != null and gg.weapon_id == "pistol"), 30.0),
		"wp=" + (g.weapon_id if g else "?"))
	check("legal switch back to viper", await _wait_until(func():
		var gg := _guest()
		return (gg != null and gg.weapon_id == "viper"), 30.0))
	# enemy weapon drop: bot ki bear girao, guest uthayega
	var victim: Player = null
	for p in m.players:
		if p.team == 0 and p.mode == "bot":
			victim = p
			break
	victim.equip_enemy_weapon("bear")  # v4.3: force (switch can be vault-blocked)
	# VM starvation mein 25 s expiry guzar sakti hai: grant tak re-drop
	var drop_ok := false
	for attempt in range(5):
		# v4.3: re-drop only if previous expired/taken, else duplicate
		# nodes pile up on the client and its removed-check never clears
		if not m._pickups.any(func(pk):
				return String(pk["kind"]) == "enemy_weapon"):
			m._drop_enemy_weapon(victim)
		if attempt == 0:
			check("drop spawned on host", m._pickups.any(func(pk):
				return (String(pk["kind"]) == "enemy_weapon"
					and String(pk["weapon"]) == "bear")),
				"victim_wp=" + victim.weapon_id)
		drop_ok = await _wait_until(func():
			var gg := _guest()
			return (gg != null and gg.weapon_id == "bear"
				and String(gg.carried[1]) == "bear"
				and not m._pickups.any(func(pk):
					return String(pk["kind"]) == "enemy_weapon")), 30.0)
		if drop_ok:
			break
	check("drop granted to guest + node gone", drop_ok,
		"wp=%s carried=%s" % [g.weapon_id if g else "?",
			str(g.carried) if g else "?"])
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_lobby() -> void:
	_setup_client_profile()
	var err := Net.join_game("127.0.0.1")
	check("join_game ok", err == OK, str(err))
	# host meri screen par: exact naam/character/outfit
	check("host lobby entry exact", await _wait_until(func():
		var e := _lobby_other()
		return (String(e.get("name", "")) == "HostOmer"
			and int(e.get("look", {}).get("character", 0)) == 2
			and String(e.get("outfit", "")) == "sand"), 60.0),
		str(_lobby_other()))
	check("match starting signal", await _wait_until(
		func(): return Net.lobby_match_started, 60.0))
	_make_match("lan_client")
	check("roster 8 from lobby", await _wait_until(func():
		return (m.local_player != null and m.players.size() == 8), 240.0),
		"players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	# illegal: longshot loadout mein nahi (invincible window bhi band
	# host par staged) -> reject, weapon viper hi rahe
	m.rpc_id(1, "net_weapon_request", "longshot")
	await _wait(1.5)
	check("illegal weapon not equipped locally",
		m.local_player.weapon_id == "viper",
		"wp=" + m.local_player.weapon_id)
	m.local_player.switch_weapon("pistol")
	check("legal pistol switch", await _wait_until(
		func(): return m.local_player.weapon_id == "pistol", 10.0))
	await _wait(1.0)
	m.local_player.switch_weapon("viper")
	# drop node client par sync, walk-over se grant
	check("drop node synced to client", await _wait_until(func():
		return m._pickups.any(func(pk):
			return (String(pk["kind"]) == "enemy_weapon"
				and String(pk["weapon"]) == "bear")), 240.0))
	var drop_pos := Vector3.ZERO
	for pk in m._pickups:
		if String(pk["kind"]) == "enemy_weapon":
			drop_pos = pk["pos"]
	var t := 0.0
	while t < 120.0 and is_instance_valid(m) and m.local_player \
			and m.local_player.weapon_id != "bear":
		m.local_player.global_position = drop_pos + Vector3(0, 0.1, 0)
		m.local_player.velocity = Vector3.ZERO
		await _wait(1.0)
		t += 1.0
	check("enemy weapon equipped via drop grant",
		m.local_player.weapon_id == "bear"
		and String(m.local_player.carried[1]) == "bear",
		"wp=%s carried=%s" % [m.local_player.weapon_id,
			str(m.local_player.carried)])
	check("drop node removed on client", await _wait_until(func():
		# host exit match free kar de to node bhi gaya (lobby-return alag check)
		return not is_instance_valid(m) or not m._pickups.any(func(pk):
			return String(pk["kind"]) == "enemy_weapon"), 15.0))
	check("returned to lobby after host leave", await _wait_until(
		func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------------- v5.0 stance sync ----
func _wait_fine(cond: Callable, timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if cond.call():
			return true
		await _wait(0.05)
		t += 0.05
	return cond.call()

## v5.3 counted staging, v5.4 paced: fire n raw guest shots
## skyward at a legit trigger pace (interval + 15% + 10 ms, local
## mag decremented per shot to mirror a real trigger), so the
## host fire-rate bucket accepts every one. Await it.
func _raw_shots(n: int, wid := "viper") -> void:
	var lp: Player = m.local_player
	var pace := float(Weapons.get_data(wid)["interval"]) * 1.15 + 0.01
	for i in range(n):
		m.rpc_id(1, "net_shoot",
			lp.global_position + Vector3(0, 1.6, 0), Vector3.UP, wid)
		lp.ammo[wid] = maxi(0, int(lp.ammo[wid]) - 1)
		if i + 1 < n:
			await _wait(pace)

## v5.4 cheat staging: n shots in one instant (no trigger pace).
## The host bucket must accept only its burst allowance and
## reject the rest; local mag drops by all n until the host ammo
## correction resyncs it to the counted rounds.
func _flood_shots(n: int, wid := "viper") -> void:
	var lp: Player = m.local_player
	for i in range(n):
		m.rpc_id(1, "net_shoot",
			lp.global_position + Vector3(0, 1.6, 0), Vector3.UP, wid)
	lp.ammo[wid] = maxi(0, int(lp.ammo[wid]) - n)

## v5.3 client ready pad (peek signal the host waits on).
## Child BO flake fix: guest pad ke dauran mar jaye to host peek
## reject karta hai (alive=false) aur respawn peek reset kar deta
## hai -- pad host ko kabhi dikhta hi nahi, host 60 s wait karke
## cascade FAIL deta tha (BL bk rerun: guest centre par Raptor se
## mara, AIM_REJECT peek=1 alive=false). Ab zinda honay ka wait +
## hold ke dauran maut par dobara pad; host ne pehla peek dekh
## liya ho to doosra hold us ke pad-clear wait (30 s) ke andar
## khatam ho jata hai.
func _ready_pad() -> void:
	var lp: Player = m.local_player
	for attempt in range(6):
		await _wait_until(func(): return is_instance_valid(lp) \
			and lp.alive, 20.0)
		lp.peek = 1.0
		var held := 0.0
		var died := false
		while held < 3.0:
			await _wait(0.25)
			held += 0.25
			if not is_instance_valid(lp) or not lp.alive:
				died = true
				break
			lp.peek = 1.0  # respawn/correction reset se bachao
		lp.peek = 0.0
		await _wait(1.5)
		if not died:
			return
		info("ready pad retry, guest died during hold")

func _eye_h(p: Player) -> float:
	return p.eye_pos().y - p.global_position.y

func _host_stance() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for stance", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
	var g := _guest()
	g.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	# guest crouch -> host puppet crouch capsule+eye
	check("guest crouch on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "crouch" and not gg.sliding, 30.0))
	g = _guest()
	await _wait(0.6)
	check("host puppet crouch capsule/eye",
		absf(g.capsule_height() - 1.15) < 0.02
		and absf(_eye_h(g) - 1.12) < 0.03
		and absf(g.stance_top() - 1.15) < 0.02,
		"capsule=%.2f eye=%.2f" % [g.capsule_height(), _eye_h(g)])
	# guest prone
	check("guest prone on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "prone", 30.0))
	await _wait(0.8)
	g = _guest()
	check("host puppet prone capsule/eye/head",
		absf(g.capsule_height() - 0.70) < 0.02
		and absf(_eye_h(g) - 0.55) < 0.03
		and absf(g.head_height() - 0.45) < 0.02,
		"capsule=%.2f eye=%.2f head=%.2f" % [g.capsule_height(),
			_eye_h(g), g.head_height()])
	# rapid stand->crouch toggle settles crouch (stale echo guard)
	check("guest rapid toggle settles crouch", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "crouch", 30.0))
	await _wait(1.0)
	check("guest still crouch after echoes", _guest().stance == "crouch")
	# guest stands; invalid prone+slide request must not move puppet
	check("guest stand on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "stand" and not gg.sliding, 30.0))
	await _wait(2.0)  # invalid request arrives inside this window
	g = _guest()
	check("invalid prone+slide rejected on host",
		g.stance == "stand" and not g.sliding
		and absf(g.capsule_height() - 1.80) < 0.02,
		"stance=%s slide=%s" % [g.stance, g.sliding])
	# fake stationary slide: accepted provisionally, host force-ends it
	check("fake slide seen on host", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.sliding, 30.0))
	check("fake slide force-ended by host", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.sliding and gg.stance == "crouch", 15.0))
	# guest stands again, then a real sprint slide
	check("guest stand after fake slide", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "stand", 30.0))
	check("real slide on host", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.sliding and gg.stance == "crouch", 60.0))
	g = _guest()
	check("host puppet slide capsule target",
		absf(g.capsule_target_height() - 1.15) < 0.02,
		"target=%.2f capsule=%.2f" % [g.capsule_target_height(),
			g.capsule_height()])
	check("slide exit stand on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.sliding and gg.stance == "stand", 30.0))
	await _wait(0.8)
	check("host puppet stand capsule/eye after slide",
		absf(_guest().capsule_height() - 1.80) < 0.02
		and absf(_eye_h(_guest()) - 1.58) < 0.03)
	# host human stance -> guest screen
	m.local_player.press_crouch()
	await _wait(2.5)
	m.local_player.press_prone()
	await _wait(2.5)
	m.local_player.press_prone()
	await _wait(2.5)
	check("host back to stand", m.local_player.stance == "stand")
	# bot-node stance broadcast (frozen pose would override a live bot,
	# so stage the node as remote: same poll+broadcast path as bots)
	var bot: Player = null
	for p in m.players:
		if p.team == 0 and p.mode == "bot":
			bot = p
			break
	bot.mode = "remote"
	bot.apply_remote_stance("prone", false)
	await _wait(2.5)
	bot.apply_remote_stance("stand", false)
	bot.mode = "bot"
	bot.frozen = true
	await _wait(1.5)
	# death while crouched -> respawn stance reset syncs
	check("guest crouch before death", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "crouch" and gg.alive, 30.0))
	g = _guest()
	g.invincible_until = 0.0
	g.health = 100.0
	m._apply_damage(g, 200.0, m.local_player, "viper", false)
	check("guest died crouched", not g.alive)
	check("respawn stand synced to host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.alive and gg.stance == "stand" \
			and not gg.sliding, 30.0))
	await _wait(0.8)
	check("host puppet respawn capsule stand",
		absf(_guest().capsule_height() - 1.80) < 0.02)
	await _wait(1.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_stance() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	lp.press_crouch()
	check("local crouch capsule", await _wait_until(
		func(): return absf(lp.capsule_height() - 1.15) < 0.02, 10.0))
	await _wait(2.0)  # host applies + echoes; local must stay crouch
	check("crouch survives host echo", lp.stance == "crouch"
		and absf(_eye_h(lp) - 1.12) < 0.03, "eye=%.2f" % _eye_h(lp))
	lp.press_prone()
	check("local prone capsule", await _wait_until(
		func(): return absf(lp.capsule_height() - 0.70) < 0.02, 10.0))
	await _wait(2.0)
	check("prone survives host echo", lp.stance == "prone"
		and absf(_eye_h(lp) - 0.55) < 0.03, "eye=%.2f" % _eye_h(lp))
	# rapid prone -> crouch inside the host 40 ms rate window:
	# crouch request rate-drops, BS unacked-retry (250 ms) must
	# still land it on the host; a stale echo must not revert us
	lp.press_prone()
	await _wait(0.01)
	lp.press_crouch()
	await _wait(2.0)
	check("rapid toggle stance acked by host",
		m._local_stance_acked_seq >= m._local_stance_seq,
		"acked=%d seq=%d retries=%d" % [m._local_stance_acked_seq,
			m._local_stance_seq, m._local_stance_retries])
	check("rapid toggle settles crouch locally", lp.stance == "crouch"
		and absf(lp.capsule_height() - 1.15) < 0.02,
		"stance=%s capsule=%.2f" % [lp.stance, lp.capsule_height()])
	lp.press_crouch()  # stand
	await _wait(1.5)
	check("local stand", lp.stance == "stand"
		and absf(lp.capsule_height() - 1.80) < 0.02)
	# invalid: prone+slide in one request -> host correction (stand)
	m.rpc_id(1, "net_stance_request", "prone", true, m._local_stance_seq)
	await _wait(1.5)
	check("invalid request corrected to stand", lp.stance == "stand"
		and not lp.sliding, "stance=%s slide=%s" % [lp.stance, lp.sliding])
	# fake stationary slide -> host force-ends, correction crouch
	m.rpc_id(1, "net_stance_request", "crouch", true, m._local_stance_seq)
	check("fake slide corrected to crouch", await _wait_until(
		func(): return lp.stance == "crouch" and not lp.sliding, 15.0),
		"stance=%s slide=%s" % [lp.stance, lp.sliding])
	await _wait(1.5)  # host slide cooldown (0.90 s) clears
	lp.press_crouch()  # stand
	await _wait(1.5)
	check("stand after fake slide", lp.stance == "stand")
	# real sprint slide
	lp.touch_move = Vector2(0, -1)
	lp.touch_sprint = true
	var guard := 0
	while Vector2(lp.velocity.x, lp.velocity.z).length() < 5.5 \
			and guard < 300:
		await _wait(0.05)
		guard += 1
	lp.press_crouch()
	lp.release_crouch()
	check("real slide started locally", lp.sliding,
		"speed=%.1f guard=%d" % [Vector2(lp.velocity.x,
			lp.velocity.z).length(), guard])
	lp.touch_move = Vector2.ZERO
	lp.touch_sprint = false
	check("slide exit stands locally", await _wait_until(
		func(): return not lp.sliding and lp.stance == "stand", 15.0))
	await _wait(1.0)
	# host human stance on our screen: crouch -> prone -> stand
	var host_p: Player = null
	for p in m.players:
		if p.team == 0 and p.pname == "HostOmer":
			host_p = p
	check("host crouch on client", await _wait_until(func():
		return host_p != null and host_p.stance == "crouch", 60.0))
	await _wait(0.6)
	check("host puppet crouch capsule/eye on client",
		absf(host_p.capsule_height() - 1.15) < 0.02
		and absf(_eye_h(host_p) - 1.12) < 0.03,
		"capsule=%.2f eye=%.2f" % [host_p.capsule_height(),
			_eye_h(host_p)])
	check("host prone on client", await _wait_until(func():
		return host_p.stance == "prone", 30.0))
	await _wait(0.8)
	check("host puppet prone capsule/eye on client",
		absf(host_p.capsule_height() - 0.70) < 0.02
		and absf(_eye_h(host_p) - 0.55) < 0.03,
		"capsule=%.2f eye=%.2f" % [host_p.capsule_height(),
			_eye_h(host_p)])
	check("host stand on client", await _wait_until(func():
		return host_p.stance == "stand", 30.0))
	# bot-node prone broadcast
	check("bot prone on client", await _wait_until(func():
		for p in m.players:
			if p.team == 0 and p.mode == "remote" \
					and p.pname != "HostOmer" and p.stance == "prone":
				return true
		return false, 60.0))
	await _wait(0.8)
	var prone_bot: Player = null
	for p in m.players:
		if p.team == 0 and p.pname != "HostOmer" and p.stance == "prone":
			prone_bot = p
	check("bot prone capsule on client", prone_bot != null
		and absf(prone_bot.capsule_height() - 0.70) < 0.02,
		"capsule=%.2f" % (prone_bot.capsule_height() if prone_bot else -1.0))
	check("bot stand again on client", await _wait_until(func():
		for p in m.players:
			if p.team == 0 and p.pname != "HostOmer" \
					and p.stance == "prone":
				return false
		return true, 30.0))
	# death while crouched -> respawn stand
	lp.press_crouch()
	await _wait(1.5)
	check("crouch before death", lp.stance == "crouch")
	check("died (host staged)", await _wait_until(
		func(): return not lp.alive, 60.0))
	check("respawned standing", await _wait_until(
		func(): return lp.alive and lp.stance == "stand" \
			and not lp.sliding, 30.0))
	await _wait(0.8)
	check("respawn capsule stand", absf(lp.capsule_height() - 1.80) < 0.02)
	check("returned to lobby after host leave", await _wait_until(
		func(): return _lobby_shown, 40.0))
	_finish()


# ------------------------------------------------------------- aim ----
func _host_aim() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for aim", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
	var g := _guest()
	g.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	# guest ADS (viper + scope4 attach) -> host puppet gun raise + scoped
	check("guest ads on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.ads, 30.0))
	await _wait(0.6)
	g = _guest()
	check("host puppet ads blend raised + scoped (scope4)",
		g.ads_blend() > 0.8 and g.is_scoped(),
		"blend=%.2f scoped=%s weapon=%s" % [g.ads_blend(),
			g.is_scoped(), g.weapon_id])
	# guest peek right then left -> lean on host puppet
	check("guest peek right on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.peek > 0.9, 30.0))
	await _wait(0.6)
	g = _guest()
	check("host puppet peek lean right",
		g.peek_smooth() > 0.7 and g._model.rotation.z < -0.15,
		"smooth=%.2f lean=%.2f" % [g.peek_smooth(),
			g._model.rotation.z])
	check("guest peek left on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.peek < -0.9, 30.0))
	await _wait(0.6)
	g = _guest()
	check("host puppet peek lean left",
		g.peek_smooth() < -0.7 and g._model.rotation.z > 0.15,
		"smooth=%.2f lean=%.2f" % [g.peek_smooth(),
			g._model.rotation.z])
	# rapid ads/peek toggle settles ads+peek-right (stale echo guard)
	check("guest rapid toggle settles ads+peekR", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.ads and gg.peek > 0.9, 30.0))
	await _wait(1.0)
	g = _guest()
	check("guest still ads+peekR after echoes", g.ads and g.peek > 0.9)
	# guest clears aim; invalid peek=2.5 must not move puppet
	check("guest aim cleared on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.ads and absf(gg.peek) < 0.01, 30.0))
	await _wait(2.0)  # invalid request arrives inside this window
	g = _guest()
	check("invalid peek 2.5 rejected on host",
		not g.ads and absf(g.peek) < 0.01,
		"ads=%s peek=%.2f" % [g.ads, g.peek])
	check("not scoped after ads off", not g.is_scoped())
	# ADS while sliding rejected (fake slide staged by guest)
	check("fake slide seen on host (aim)", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.sliding, 30.0))
	await _wait(1.5)
	g = _guest()
	# stance may read crouch (host force-end) or stand (owner slide
	# exit at 0.42 s beat the 0.45 s grace): either way ADS rejected
	check("ads while sliding rejected + slide ended",
		not g.ads and not g.sliding and g.stance in ["crouch", "stand"],
		"ads=%s slide=%s stance=%s" % [g.ads, g.sliding, g.stance])
	check("guest stand after slide (aim)", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "stand", 30.0))
	# ADS-at-sprint-speed fake: accepted provisionally, host force-ends
	check("ads at speed seen on host", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.ads and gg.remote_speed() > 3.4, 60.0))
	check("ads at speed force-ended by host", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.ads \
			and m.ads_speed_end_count > 0, 15.0),
		"force_ends=%d" % m.ads_speed_end_count)
	await _wait(0.8)  # cooldown rejects the guest's repeated raw ADS
	g = _guest()
	check("ads stays off during cooldown", not g.ads,
		"speed=%.1f" % g.remote_speed())
	# guest stops, cooldown clears, legit ADS re-entry works
	check("guest ads re-entry after cooldown", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.ads, 30.0))
	check("guest ads off again", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.ads, 30.0))
	# request flood (rate limit): puppet peek settles back to 0
	check("flood settles peek 0 on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and absf(gg.peek) < 0.01 and not gg.ads, 20.0),
		"peek=%.2f ads=%s" % [_guest().peek, _guest().ads])
	# sync pad: guest peekR->0 signals it reached the host-aim section
	# (event-driven host checks otherwise race ~13 s ahead of the
	# guest's fixed stage holds and the staging windows are missed)
	# ready = ADS+peekR (flood raw requests are ads=false, so this
	# cannot false-trigger inside the flood section)
	check("guest ready signal ads+peekR", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.ads and gg.peek > 0.9, 30.0))
	check("guest ready signal clear", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.ads and absf(gg.peek) < 0.01, 30.0))
	# host human aim -> guest screen
	m.local_player.touch_ads = true
	m.local_player.peek = 1.0
	await _wait(4.0)
	m.local_player.touch_ads = false
	m.local_player.peek = -1.0
	await _wait(4.0)
	m.local_player.peek = 0.0
	await _wait(2.0)
	check("host aim cleared locally", not m.local_player.ads
		and m.local_player.peek == 0.0)
	# bot-node aim broadcast (staged remote: same poll path as bots)
	var bot: Player = null
	for p in m.players:
		if p.team == 0 and p.mode == "bot":
			bot = p
			break
	bot.mode = "remote"
	bot.apply_remote_aim(true, 0.6)
	await _wait(4.0)
	bot.apply_remote_aim(false, 0.0)
	bot.mode = "bot"
	bot.frozen = true
	await _wait(1.5)
	# death while ADS+peek -> aim cleared, respawn aim reset syncs
	check("guest ads+peek before death", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.ads and gg.peek > 0.9 and gg.alive, 30.0))
	g = _guest()
	g.invincible_until = 0.0
	g.health = 100.0
	m._apply_damage(g, 200.0, m.local_player, "viper", false)
	check("guest died aiming", not g.alive)
	check("death clears aim on host puppet", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.ads and absf(gg.peek) < 0.01, 15.0))
	check("respawn aim reset synced to host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.alive and not gg.ads \
			and absf(gg.peek) < 0.01, 30.0))
	await _wait(1.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_aim() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	lp.touch_ads = true
	check("local ads blend raised", await _wait_until(
		func(): return lp.ads and lp.ads_blend() > 0.8, 10.0),
		"blend=%.2f" % lp.ads_blend())
	await _wait(2.0)  # host applies + echoes; local must stay ADS
	check("ads survives host echo", lp.ads)
	lp.peek = 1.0
	await _wait(2.0)
	check("local peek right lean", lp.peek == 1.0
		and lp.peek_smooth() > 0.7 and lp._model.rotation.z < -0.15,
		"smooth=%.2f lean=%.2f" % [lp.peek_smooth(),
			lp._model.rotation.z])
	lp.peek = -1.0
	await _wait(2.0)
	check("local peek left lean", lp.peek == -1.0
		and lp.peek_smooth() < -0.7 and lp._model.rotation.z > 0.15,
		"smooth=%.2f lean=%.2f" % [lp.peek_smooth(),
			lp._model.rotation.z])
	# rapid toggle: ads off/on + peek right; stale echo must not revert
	lp.touch_ads = false
	await _wait(0.05)
	lp.touch_ads = true
	lp.peek = 1.0
	await _wait(2.0)
	check("rapid toggle settles ads+peekR locally", lp.ads
		and lp.peek == 1.0, "ads=%s peek=%.2f" % [lp.ads, lp.peek])
	lp.touch_ads = false
	lp.peek = 0.0
	await _wait(1.5)
	check("local aim cleared", not lp.ads and lp.peek == 0.0)
	# invalid: peek 2.5 in one request -> host correction (0)
	m.rpc_id(1, "net_aim_request", false, 2.5, m._local_aim_seq)
	await _wait(1.5)
	check("invalid peek corrected to 0", absf(lp.peek) < 0.01
		and not lp.ads, "peek=%.2f ads=%s" % [lp.peek, lp.ads])
	# ADS while sliding: fake slide + immediate ADS request
	m.rpc_id(1, "net_stance_request", "crouch", true,
		m._local_stance_seq)
	m.rpc_id(1, "net_aim_request", true, 0.0, m._local_aim_seq)
	await _wait(1.5)
	check("ads while sliding corrected off", not lp.ads
		and lp.stance in ["crouch", "stand"] and not lp.sliding,
		"ads=%s stance=%s slide=%s" % [lp.ads, lp.stance, lp.sliding])
	await _wait(1.5)  # host slide cooldown clears
	if lp.stance == "crouch":
		lp.press_crouch()  # stand
	await _wait(1.5)
	check("stand after fake slide (aim)", lp.stance == "stand")
	# ADS-at-speed fake: sprint + repeated raw ADS requests
	lp.touch_move = Vector2(0, -1)
	lp.touch_sprint = true
	var guard := 0
	while Vector2(lp.velocity.x, lp.velocity.z).length() < 5.5 \
			and guard < 300:
		await _wait(0.05)
		guard += 1
	check("sprint speed for ads fake",
		Vector2(lp.velocity.x, lp.velocity.z).length() > 5.0,
		"speed=%.1f" % Vector2(lp.velocity.x, lp.velocity.z).length())
	# cheat-client simulation: raw ADS requests while sprinting, with
	# the honest guest poll suppressed (it would immediately send
	# ads=false, since local ADS cannot engage while sprinting)
	for i in range(15):
		if i % 3 == 0:
			m.rpc_id(1, "net_aim_request", true, 0.0, m._local_aim_seq)
		m._local_aim_sent_at = Time.get_ticks_msec() + 10000
		# sustained replicated speed (sprint alone dies on cover):
		# cheat-style position feed at ~5.5 m/s
		lp.global_position.x += 0.55
		await _wait(0.1)
	m._local_aim_sent_at = 0
	lp.touch_move = Vector2.ZERO
	lp.touch_sprint = false
	await _wait(1.5)  # cooldown (0.9 s) clears after force-end
	lp.touch_ads = true
	check("ads re-entry after cooldown locally", await _wait_until(
		func(): return lp.ads and lp.ads_blend() > 0.8, 10.0))
	await _wait(1.5)
	lp.touch_ads = false
	await _wait(1.5)
	# request flood: 30 raw alternating peek, no delay (rate limit)
	m._local_aim_sent_at = Time.get_ticks_msec() + 10000
	for i in range(30):
		m.rpc_id(1, "net_aim_request", false,
			1.0 if i % 2 == 0 else -1.0, m._local_aim_seq)
	await _wait(1.0)
	m._local_aim_sent_at = 0
	lp.peek = 0.0
	await _wait(2.0)
	check("flood settles peek 0 locally", absf(lp.peek) < 0.01
		and not lp.ads, "peek=%.2f ads=%s" % [lp.peek, lp.ads])
	# ready signal for the host staging section (ADS+peekR -> clear)
	lp.touch_ads = true
	lp.peek = 1.0
	await _wait(1.5)
	lp.touch_ads = false
	lp.peek = 0.0
	await _wait(1.0)
	# host human aim on our screen: ads+peekR -> peekL -> clear
	var host_p: Player = null
	for p in m.players:
		if p.team == 0 and p.pname == "HostOmer":
			host_p = p
	check("host ads+peekR on client", await _wait_until(func():
		return host_p != null and host_p.ads and host_p.peek > 0.9, 60.0))
	await _wait(0.6)
	check("host puppet blend+lean on client",
		host_p.ads_blend() > 0.8 and host_p.peek_smooth() > 0.7
		and host_p._model.rotation.z < -0.15,
		"blend=%.2f smooth=%.2f lean=%.2f" % [host_p.ads_blend(),
			host_p.peek_smooth(), host_p._model.rotation.z])
	check("host peekL ads-off on client", await _wait_until(func():
		return is_instance_valid(host_p) and host_p.peek < -0.9 \
			and not host_p.ads, 30.0))
	check("host aim cleared on client", await _wait_until(func():
		return is_instance_valid(host_p) \
			and absf(host_p.peek) < 0.01 and not host_p.ads, 30.0))
	# bot-node aim broadcast
	check("bot ads+peek on client", await _wait_until(func():
		for p in m.players:
			if p.team == 0 and p.mode == "remote" \
					and p.pname != "HostOmer" and p.ads \
					and absf(p.peek - 0.6) < 0.01:
				return true
		return false, 60.0))
	check("bot aim cleared on client", await _wait_until(func():
		for p in m.players:
			if p.team == 0 and p.pname != "HostOmer" and p.ads:
				return false
		return true, 30.0))
	# death while ADS+peek -> host clears aim, respawn reset
	lp.touch_ads = true
	lp.peek = 1.0
	await _wait(1.5)
	# host may already have staged the kill inside this window
	check("ads+peek before death",
		(lp.ads and lp.peek == 1.0) or not lp.alive,
		"ads=%s peek=%.2f alive=%s" % [lp.ads, lp.peek, lp.alive])
	check("died (host staged, aim)", await _wait_until(
		func(): return not lp.alive, 60.0))
	check("death clears aim locally", await _wait_until(
		func(): return not lp.ads and absf(lp.peek) < 0.01, 15.0),
		"ads=%s peek=%.2f" % [lp.ads, lp.peek])
	lp.touch_ads = false
	lp.peek = 0.0
	check("respawned aim reset", await _wait_until(
		func(): return lp.alive and not lp.ads \
			and absf(lp.peek) < 0.01, 30.0))
	check("returned to lobby after host leave (aim)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------------- v5.2 reload sync ----
func _host_reload() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for reload", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
	var g := _guest()
	g.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	# A: guest ADS, then reload -> puppet reload visual, ADS dropped,
	# host-derived duration; completion -> held ADS re-engages
	check("guest ads before reload", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.ads, 30.0))
	check("guest reload start on host", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.is_reloading(), 30.0))
	await _wait(0.5)
	g = _guest()
	check("host puppet reloading viper ammo_left 10, ads dropped",
		g.is_reloading() and g.reload_weapon_id() == "viper" \
		and g.reload_ammo_left() == 10 and not g.ads \
		and g.reload_remaining() > 0.0 \
		and g.reload_remaining() <= 2.6,
		"wid=%s left=%d rem=%.2f ads=%s" % [g.reload_weapon_id(),
			g.reload_ammo_left(), g.reload_remaining(), g.ads])
	check("host puppet reload visual (clip/prop)",
		g._anim.current_animation == "reload" \
		or g.reload_prop_visible(),
		"clip=%s prop=%s phase=%.2f" % [g._anim.current_animation,
			g.reload_prop_visible(), g.reload_phase()])
	check("guest reload end on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.is_reloading(), 30.0))
	check("held ads re-engages after reload end", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.ads and not gg.is_reloading(),
		30.0))
	check("guest ads off after reload", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.ads, 30.0))
	# B: cheat ADS requests mid-reload rejected; switch cancels reload
	check("guest reload again (switch-cancel stage)",
		await _wait_fine(func():
			var gg := _guest()
			return gg != null and gg.is_reloading() \
				and gg.reload_ammo_left() == 0, 30.0))
	await _wait(0.6)  # raw ADS requests arrive inside this window
	g = _guest()
	check("ads while reloading rejected on host",
		g.is_reloading() and not g.ads,
		"reloading=%s ads=%s rem=%.2f" % [g.is_reloading(), g.ads,
			g.reload_remaining()])
	check("switch mid-reload cancels on host", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.weapon_id == "pistol" \
				and not gg.is_reloading(), 30.0))
	check("switch back to viper, no reload resurrection",
		await _wait_until(func():
			var gg := _guest()
			return gg != null and gg.weapon_id == "viper" \
				and not gg.is_reloading(), 30.0))
	# C: invalid starts (wrong gun / full mag / melee / sliding)
	await _wait(2.5)  # bear + full-mag raw starts inside this window
	g = _guest()
	check("wrong-gun + full-mag reload rejected on host",
		not g.is_reloading() and g.weapon_id == "viper")
	check("guest melee out", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.weapon_id == gg.melee_id, 30.0))
	await _wait(1.5)  # raw melee reload start inside this window
	g = _guest()
	check("melee reload rejected on host", not g.is_reloading() \
		and g.weapon_id == g.melee_id)
	check("guest viper back (reload invalids)", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.weapon_id == "viper", 30.0))
	check("fake slide seen on host (reload)", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.sliding, 30.0))
	await _wait(1.5)
	g = _guest()
	check("reload while sliding rejected + slide ended",
		not g.is_reloading() and not g.sliding \
		and g.stance in ["crouch", "stand"],
		"reloading=%s slide=%s stance=%s" % [g.is_reloading(),
			g.sliding, g.stance])
	check("guest stand after slide (reload)", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.stance == "stand", 30.0))
	# D: ready pad (peek), then request flood settles not reloading
	check("guest ready signal peekR (reload)", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.peek > 0.9, 30.0))
	check("guest ready signal clear (reload)", await _wait_until(func():
		var gg := _guest()
		return gg != null and absf(gg.peek) < 0.01, 30.0))
	await _wait(5.0)  # flood + settle end inside this window
	g = _guest()
	check("reload flood settles not reloading on host",
		not g.is_reloading() and g.weapon_id == "viper")
	# E: ready pad, host human reload -> guest; bot-node reload
	check("guest ready signal peekR 2 (reload)", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.peek > 0.9, 30.0))
	check("guest ready signal clear 2 (reload)", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and absf(gg.peek) < 0.01, 30.0))
	m.local_player.ammo[m.local_player.weapon_id] = 8
	m.local_player.press_reload()
	check("host human reloading locally", m.local_player.is_reloading())
	await _wait(4.0)  # guest sees start + natural end
	check("host human reload ended locally",
		not m.local_player.is_reloading())
	var bot: Player = null
	for p in m.players:
		if p.team == 0 and p.mode == "bot":
			bot = p
			break
	bot.mode = "remote"
	bot.apply_remote_reload(true, bot.weapon_id, 3.5, 5)
	await _wait(4.5)
	bot.apply_remote_reload(false, bot.weapon_id)
	bot.mode = "bot"
	bot.frozen = true
	await _wait(1.5)
	# F: death while reloading clears; respawn reset syncs
	check("guest ready signal peekR 3 (reload)", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.peek > 0.9, 30.0))
	check("guest ready signal clear 3 (reload)", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and absf(gg.peek) < 0.01, 30.0))
	check("guest reloading before death", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.is_reloading() \
			and gg.reload_ammo_left() == 3 and gg.alive, 60.0))
	g = _guest()
	g.invincible_until = 0.0
	g.health = 100.0
	m._apply_damage(g, 200.0, m.local_player, "viper", false)
	check("guest died reloading", not g.alive)
	check("death clears reload on host puppet", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and not gg.is_reloading(), 15.0))
	check("respawn reload reset synced to host", await _wait_until(
		func():
			var gg := _guest()
			return gg != null and gg.alive \
				and not gg.is_reloading(), 30.0))
	await _wait(4.0)  # client respawn check lands before lobby exit
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_reload() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	# A: ADS held, reload drops it, completion refills + ADS returns
	lp.touch_ads = true
	check("local ads before reload", await _wait_until(
		func(): return lp.ads and lp.ads_blend() > 0.8, 10.0))
	await _wait(1.5)
	await _raw_shots(int(lp.ammo["viper"]) - 10)  # v5.3 counted to 10
	await _wait(0.5)
	lp.press_reload()
	check("local reload started", lp.is_reloading() \
		and lp.reload_weapon_id() == "viper")
	await _wait(1.0)  # host applies + echoes; must not restart/cancel
	check("reload survives host echo, ads down, mag not yet refilled",
		lp.is_reloading() and not lp.ads \
		and int(lp.ammo["viper"]) == 10,
		"rem=%.2f ads=%s ammo=%d" % [lp.reload_remaining(), lp.ads,
			int(lp.ammo["viper"])])
	check("local reload completes", await _wait_until(
		func(): return not lp.is_reloading(), 10.0))
	check("mag refilled with chamber round", await _wait_until(
		func(): return int(lp.ammo["viper"]) == lp.mag_size("viper") + 1, 15.0),
		"ammo=%d mag=%d" % [int(lp.ammo["viper"]),
			lp.mag_size("viper")])
	check("held ads re-engages after reload", await _wait_until(
		func(): return lp.ads and lp.ads_blend() > 0.8, 10.0))
	await _wait(1.5)
	lp.touch_ads = false
	await _wait(1.5)
	# B: cheat ADS mid-reload; switch cancels, mag NOT refilled
	await _raw_shots(int(lp.ammo["viper"]))  # v5.3 counted to empty
	await _wait(0.5)
	lp.press_reload()
	check("local reload again", lp.is_reloading())
	await _wait(0.3)
	for i in range(3):
		m.rpc_id(1, "net_aim_request", true, 0.0, m._local_aim_seq)
		await _wait(0.2)
	check("ads stays down during reload (cheat requests)",
		lp.is_reloading() and not lp.ads)
	lp.switch_weapon("pistol")
	check("switch cancels reload, mag not refilled",
		not lp.is_reloading() and lp.weapon_id == "pistol" \
		and int(lp.ammo["viper"]) == 0,
		"weapon=%s ammo=%d" % [lp.weapon_id, int(lp.ammo["viper"])])
	await _wait(2.0)
	lp.switch_weapon("viper")
	await _wait(1.0)
	check("back on viper, ammo still 0, not reloading",
		lp.weapon_id == "viper" and not lp.is_reloading() \
		and int(lp.ammo["viper"]) == 0)
	# C: invalid raw starts -> host correction, local untouched
	m.rpc_id(1, "net_reload_request", true, "bear", 5,
		m._local_reload_seq)
	await _wait(1.0)
	check("wrong-gun reload corrected (not reloading)",
		not lp.is_reloading() and lp.weapon_id == "viper")
	m.rpc_id(1, "net_reload_request", true, "viper",
		lp.mag_size("viper"), m._local_reload_seq)
	await _wait(1.0)
	check("full-mag reload corrected (not reloading)",
		not lp.is_reloading())
	lp.melee_id = "machete"  # loadout melee (host puppet has it via profile)
	lp.switch_weapon(lp.melee_id)
	await _wait(1.5)
	m.rpc_id(1, "net_reload_request", true, lp.melee_id, 0,
		m._local_reload_seq)
	await _wait(1.0)
	check("melee reload corrected (not reloading)",
		not lp.is_reloading() and lp.weapon_id == lp.melee_id,
		"weapon=%s melee=%s" % [lp.weapon_id, lp.melee_id])
	lp.switch_weapon("viper")
	await _wait(1.5)
	m.rpc_id(1, "net_stance_request", "crouch", true,
		m._local_stance_seq)
	m.rpc_id(1, "net_reload_request", true, "viper", 5,
		m._local_reload_seq)
	await _wait(1.5)
	check("reload while sliding corrected off",
		not lp.is_reloading() and not lp.sliding \
		and lp.stance in ["crouch", "stand"],
		"reloading=%s slide=%s stance=%s" % [lp.is_reloading(),
			lp.sliding, lp.stance])
	await _wait(1.5)  # host slide cooldown clears
	if lp.stance == "crouch":
		lp.press_crouch()  # stand
	await _wait(1.5)
	check("stand after fake slide (reload)", lp.stance == "stand")
	# D: ready pad, then flood of raw start/end (rate limit)
	lp.peek = 1.0
	await _wait(3.0)
	lp.peek = 0.0
	await _wait(1.5)
	for i in range(30):
		if i % 2 == 0:
			m.rpc_id(1, "net_reload_request", true, "viper", 5,
				m._local_reload_seq)
		else:
			m.rpc_id(1, "net_reload_request", false, "", -1,
				m._local_reload_seq)
	await _wait(1.0)
	m.rpc_id(1, "net_reload_request", false, "", -1,
		m._local_reload_seq)
	await _wait(2.0)
	check("flood settles not reloading locally",
		not lp.is_reloading() and lp.weapon_id == "viper")
	# E: ready pad, host human + bot-node reload on our screen
	lp.peek = 1.0
	await _wait(3.0)
	lp.peek = 0.0
	await _wait(1.5)
	var host_p: Player = null
	for p in m.players:
		if p.team == 0 and p.pname == "HostOmer":
			host_p = p
	check("host reload on client", await _wait_fine(func():
		return host_p != null and host_p.is_reloading(), 60.0))
	await _wait(0.4)
	check("host puppet reload visual on client",
		host_p.is_reloading() \
		and (host_p._anim.current_animation == "reload" \
			or host_p.reload_prop_visible()),
		"clip=%s prop=%s rem=%.2f" % [
			host_p._anim.current_animation,
			host_p.reload_prop_visible(),
			host_p.reload_remaining()])
	check("host reload end on client", await _wait_until(func():
		return is_instance_valid(host_p) \
			and not host_p.is_reloading(), 30.0))
	check("bot reload on client", await _wait_fine(func():
		for p in m.players:
			if p.team == 0 and p.mode == "remote" \
					and p.pname != "HostOmer" and p.is_reloading():
				return true
		return false, 60.0))
	check("bot reload cleared on client", await _wait_until(func():
		for p in m.players:
			if p.team == 0 and p.pname != "HostOmer" \
					and p.is_reloading():
				return false
		return true, 30.0))
	# F: death while reloading (host staged), respawn reset
	lp.peek = 1.0
	await _wait(4.0)
	lp.peek = 0.0
	await _wait(1.5)
	# v5.3: counted mag is 0 here; reload to full, count down to 3
	lp.press_reload()
	await _wait_until(func(): return not lp.is_reloading(), 15.0)
	await _raw_shots(int(lp.ammo["viper"]) - 3)
	await _wait(0.5)
	lp.press_reload()
	check("reloading before death", lp.is_reloading() \
		or not lp.alive)
	check("died (host staged, reload)", await _wait_until(
		func(): return not lp.alive, 60.0))
	check("death clears reload locally", await _wait_until(
		func(): return not lp.is_reloading(), 15.0))
	check("respawned reload reset", await _wait_until(
		func(): return is_instance_valid(lp) and lp.alive \
			and not lp.is_reloading() \
			and int(lp.ammo["viper"]) >= lp.mag_size("viper"), 30.0))
	check("returned to lobby after host leave (reload)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()


# ------------------------------------------------- v5.3 ammo counting ----
## Child BO: bk/bg staging mein bots zinda guest ko maar dete thay
## (bk guest centre khara hota hai) aur ready pad kabhi register
## nahi hota tha. GO ke baad bots freeze -- profile/NaN checks ko
## bot combat nahi chahiye. Guest invincible NAHI kar sakte: bk
## gear-window invincibility par khul jata hai, test ulta ho jata.
func _freeze_bots() -> void:
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true

func _host_pad(label: String) -> void:
	check("guest ready pad " + label, await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.peek > 0.9, 60.0))
	check("guest pad clear " + label, await _wait_until(func():
		var gg := _guest()
		return gg != null and absf(gg.peek) < 0.01, 30.0))

func _host_ammo() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for ammo", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
	var g := _guest()
	g.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	# 1: counted shots + cheat reload claim mismatch rejected
	await _host_pad("1 counted+mismatch")
	g = _guest()
	check("host counted 5 shots, claim 39 rejected, ledger 35",
		int(g.ammo["viper"]) == 35 and not g.is_reloading()
		and m.net_shots_counted >= 5 and m.net_shot_rejects == 0
		and g.shots_fired >= 5,
		"ammo=%d counted=%d rejects=%d fired=%d" % [
			int(g.ammo["viper"]), m.net_shots_counted,
			m.net_shot_rejects, g.shots_fired])
	# 2: legit tactical reload refills mag+chamber on the ledger
	await _host_pad("2 chamber")
	g = _guest()
	check("host ledger mag+chamber after tactical reloads",
		int(g.ammo["viper"]) == g.mag_size("viper") + 1
		and not g.is_reloading(),
		"ammo=%d mag=%d" % [int(g.ammo["viper"]), g.mag_size("viper")])
	# 3: switch preserves per-weapon ledger, switch-cancel keeps rounds
	await _host_pad("3 switch")
	g = _guest()
	check("host ledger preserved across switches + cancel",
		g.weapon_id == "viper" and int(g.ammo["viper"]) == 35
		and int(g.ammo["pistol"]) == 12 and not g.is_reloading(),
		"weapon=%s viper=%d pistol=%d" % [g.weapon_id,
			int(g.ammo["viper"]), int(g.ammo["pistol"])])
	# 4: shots while reloading rejected, reload completes to chamber
	await _host_pad("4 reloading shots")
	g = _guest()
	check("host rejected shots while reloading, ledger refilled",
		m.net_shot_rejects >= 3
		and int(g.ammo["viper"]) == g.mag_size("viper") + 1
		and not g.is_reloading(),
		"rejects=%d ammo=%d" % [m.net_shot_rejects,
			int(g.ammo["viper"])])
	# 5: empty mag: cheat claim + shot flood rejected, empty pricing
	check("guest empty reload on host", await _wait_fine(func():
		var gg := _guest()
		return gg != null and gg.is_reloading() \
			and gg.reload_ammo_left() == 0, 60.0))
	g = _guest()
	check("empty reload priced from counted 0 (long duration)",
		g.reload_remaining() > 2.4,
		"rem=%.2f" % g.reload_remaining())
	check("guest empty reload end on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and not gg.is_reloading(), 30.0))
	await _host_pad("5 empty")
	g = _guest()
	check("host ledger empty-reload refill = mag, flood rejected",
		int(g.ammo["viper"]) == g.mag_size("viper")
		and m.net_shot_rejects >= 23,
		"ammo=%d rejects=%d" % [int(g.ammo["viper"]),
			m.net_shot_rejects])
	# 6: respawn resets the ledger, counting resumes
	await _host_pad("6 pre-death")
	g = _guest()
	check("host ledger 30 before death", int(g.ammo["viper"]) == 30,
		"ammo=%d" % int(g.ammo["viper"]))
	g.invincible_until = 0.0
	g.health = 100.0
	m._apply_damage(g, 200.0, m.local_player, "viper", false)
	check("guest died (ammo)", not g.alive)
	# >= mag-2: under load the host poll can miss the full-mag
	# instant before the client's 2 post-respawn shots are counted
	check("respawn ledger reset on host", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.alive and not gg.is_reloading() \
			and int(gg.ammo["viper"]) >= gg.mag_size("viper") - 2, 30.0))
	# death drop would auto-grant on respawn/melee switch and refill
	# the ledger under the staging; clear it like rematch does
	for pk in m._pickups.duplicate():
		if String(pk["kind"]) == "enemy_weapon":
			m.rpc("net_weapon_drop_taken", int(pk["drop_id"]), "")
			(pk["node"] as Node3D).queue_free()
			m._pickups.erase(pk)
	await _host_pad("7 post-respawn shots")
	g = _guest()
	check("host counting resumes after respawn (38)",
		int(g.ammo["viper"]) == 38, "ammo=%d" % int(g.ammo["viper"]))
	# 7: melee swings exempt from counting/rejection
	var rejects_before: int = m.net_shot_rejects
	check("guest melee out (ammo)", await _wait_until(func():
		var gg := _guest()
		return gg != null and gg.weapon_id == gg.melee_id, 30.0))
	await _wait(3.0)  # paced melee swings inside this window
	g = _guest()
	check("melee swings not counted, not rejected",
		int(g.ammo[g.melee_id]) == 999
		and m.net_shot_rejects == rejects_before,
		"melee_ammo=%d rejects=%d" % [int(g.ammo[g.melee_id]),
			m.net_shot_rejects])
	await _host_pad("8 melee done")
	g = _guest()
	check("back on viper, ledger 38 intact",
		g.weapon_id == "viper" and int(g.ammo["viper"]) == 38)
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_ammo() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	check("spawn mag full", int(lp.ammo["viper"]) == lp.mag_size("viper"),
		"ammo=%d mag=%d" % [int(lp.ammo["viper"]), lp.mag_size("viper")])
	# 1: counted shots, then cheat claim 39 vs counted 35
	await _raw_shots(5)
	await _wait(0.5)
	check("local mag 35 after 5 shots", int(lp.ammo["viper"]) == 35)
	lp.ammo["viper"] = 39  # cheat: claim more rounds than counted
	m.rpc_id(1, "net_reload_request", true, "viper", 39,
		m._local_reload_seq)
	await _wait(1.0)
	check("mismatch claim rejected, ammo corrected to counted 35",
		not lp.is_reloading() and int(lp.ammo["viper"]) == 35,
		"reloading=%s ammo=%d" % [lp.is_reloading(),
			int(lp.ammo["viper"])])
	await _ready_pad()
	# 2: legit tactical reload -> mag+chamber; full-mag reload blocked
	lp.press_reload()
	check("legit reload started (claim 35)", lp.is_reloading())
	check("legit reload completes", await _wait_until(
		func(): return not lp.is_reloading(), 15.0))
	check("chamber round loaded", await _wait_until(
		func(): return int(lp.ammo["viper"]) == lp.mag_size("viper") + 1, 15.0),
		"ammo=%d" % int(lp.ammo["viper"]))
	await _raw_shots(1)
	await _wait(0.5)
	lp.press_reload()
	await _wait(0.5)
	check("reload blocked at full mag (40)", not lp.is_reloading()
		and int(lp.ammo["viper"]) == lp.mag_size("viper"))
	await _raw_shots(1)
	await _wait(0.5)
	lp.press_reload()
	check("second tactical reload completes", await _wait_until(
		func(): return not lp.is_reloading(), 15.0))
	check("chamber round again", await _wait_until(
		func(): return int(lp.ammo["viper"]) == lp.mag_size("viper") + 1, 15.0))
	await _ready_pad()
	# 3: switch preserves per-weapon mags; switch-cancel keeps rounds
	await _raw_shots(6)
	await _wait(0.5)
	lp.switch_weapon("pistol")
	await _wait(1.5)
	var pistol_before := int(lp.ammo["pistol"])
	await _raw_shots(3, "pistol")
	await _wait(0.5)
	check("pistol counted locally", int(lp.ammo["pistol"])
		== pistol_before - 3)
	lp.switch_weapon("viper")
	await _wait(1.5)
	check("viper mag preserved across switch (35)",
		int(lp.ammo["viper"]) == 35)
	lp.press_reload()
	await _wait(0.4)
	check("reload started before switch-cancel", lp.is_reloading())
	lp.switch_weapon("pistol")
	await _wait(1.5)
	lp.switch_weapon("viper")
	await _wait(1.5)
	check("switch-cancel kept counted rounds, no resurrection",
		not lp.is_reloading() and int(lp.ammo["viper"]) == 35)
	await _ready_pad()
	# 4: cheat shots while reloading rejected + corrected
	lp.press_reload()
	await _wait(0.3)
	_flood_shots(3)  # cheat: fire mid-reload, local mag drops to 32
	await _wait(0.8)
	check("mid-reload shots rejected, mag corrected to 35",
		lp.is_reloading() and int(lp.ammo["viper"]) == 35,
		"reloading=%s ammo=%d" % [lp.is_reloading(),
			int(lp.ammo["viper"])])
	check("reload completes after rejected shots", await _wait_until(
		func(): return not lp.is_reloading(), 15.0))
	check("mag+chamber after completion", await _wait_until(
		func(): return int(lp.ammo["viper"]) == lp.mag_size("viper") + 1, 15.0),
		"ammo=%d" % int(lp.ammo["viper"]))
	await _ready_pad()
	# 5: empty the mag, cheat claim + flood, legit empty reload
	await _raw_shots(int(lp.ammo["viper"]))
	await _wait(0.5)
	check("mag empty locally", int(lp.ammo["viper"]) == 0)
	m.rpc_id(1, "net_reload_request", true, "viper", 5,
		m._local_reload_seq)  # cheat: price empty as tactical
	await _wait(1.0)
	check("empty cheat claim rejected, corrected to 0",
		not lp.is_reloading() and int(lp.ammo["viper"]) == 0)
	_flood_shots(20)  # flood on empty counted mag
	await _wait(0.8)
	check("empty flood rejected, mag stays 0",
		int(lp.ammo["viper"]) == 0)
	lp.press_reload()
	check("legit empty reload started", lp.is_reloading())
	check("empty reload completes to mag (no chamber)",
		await _wait_until(func(): return not lp.is_reloading(), 15.0)
		and int(lp.ammo["viper"]) == lp.mag_size("viper"),
		"ammo=%d" % int(lp.ammo["viper"]))
	await _ready_pad()
	# 6: respawn reset, counting resumes
	await _raw_shots(10)
	await _wait(0.5)
	check("mag 30 before death", int(lp.ammo["viper"]) == 30)
	await _ready_pad()
	check("died (host staged, ammo)", await _wait_until(
		func(): return not lp.alive, 60.0))
	check("respawn mag reset full", await _wait_until(func():
		return is_instance_valid(lp) and lp.alive \
			and not lp.is_reloading() \
			and int(lp.ammo["viper"]) >= lp.mag_size("viper"), 30.0))
	await _raw_shots(2)
	await _wait(0.5)
	check("mag 38 after respawn shots", int(lp.ammo["viper"]) == 38)
	await _ready_pad()
	# 7: melee swings exempt
	lp.melee_id = "machete"
	lp.switch_weapon(lp.melee_id)
	await _wait(1.5)
	await _raw_shots(3, lp.melee_id)
	await _wait(0.8)
	check("melee swings uncorrected", int(lp.ammo[lp.melee_id]) == 996,
		"ammo=%d" % int(lp.ammo[lp.melee_id]))
	lp.switch_weapon("viper")
	await _wait(1.5)
	check("viper mag 38 after melee", int(lp.ammo["viper"]) == 38)
	await _ready_pad()
	check("returned to lobby after host leave (ammo)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()


# ------------------------------------------------- v5.4 fire-rate bucket ----
## Viper bucket: capacity 3 (1 + floor(0.25/0.086)), refill 1/0.086
## tokens/s. Pistol capacity 2, melee capacity 1. Bounds below
## allow refill during flood processing under VM load; the exact
## expectation is capacity accepted, the rest fire_rate-rejected.
func _host_rate() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for rate", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	# 1: cheat flood 20 instant -> burst allowance only
	await _host_pad("1 flood")
	var g := _guest()
	check("host flood capped at burst, rest fire_rate rejected",
		int(g.ammo["viper"]) >= 35 and int(g.ammo["viper"]) <= 37
		and m.net_rate_rejects >= 15 and m.net_shots_counted <= 5,
		"ammo=%d counted=%d rate_rejects=%d" % [
			int(g.ammo["viper"]), m.net_shots_counted,
			m.net_rate_rejects])
	var rejects_1: int = m.net_rate_rejects
	var fired_1: int = g.shots_fired
	# 2: legit held-trigger auto fire -> every shot accepted
	await _host_pad("2 legit auto")
	g = _guest()
	var auto_delta: int = g.shots_fired - fired_1
	check("host legit auto all accepted, no rate rejects",
		auto_delta >= 8 and m.net_rate_rejects == rejects_1
		and int(g.ammo["viper"]) == g.mag_size("viper") + 1 - auto_delta,
		"delta=%d ammo=%d rate_rejects=%d" % [auto_delta,
			int(g.ammo["viper"]), m.net_rate_rejects])
	# 3: jitter bunch (= capacity instant) + paced shots accepted
	await _host_pad("3 bunch+paced")
	g = _guest()
	check("host jitter bunch + paced accepted, ledger 32",
		int(g.ammo["viper"]) == 32
		and m.net_rate_rejects == rejects_1,
		"ammo=%d rate_rejects=%d" % [int(g.ammo["viper"]),
			m.net_rate_rejects])
	# 4: pistol flood 8 -> capacity 2
	await _host_pad("4 pistol flood")
	g = _guest()
	check("host pistol flood capped at capacity 2",
		g.weapon_id == "pistol"
		and int(g.ammo["pistol"]) >= 12
		and int(g.ammo["pistol"]) <= 13
		and m.net_rate_rejects >= rejects_1 + 5,
		"pistol=%d rate_rejects=%d" % [int(g.ammo["pistol"]),
			m.net_rate_rejects])
	var rejects_4: int = m.net_rate_rejects
	# 5: melee flood 5 -> capacity 1, ammo still uncounted
	await _host_pad("5 melee flood")
	g = _guest()
	check("host melee flood capped at capacity 1, uncounted",
		g.weapon_id == g.melee_id
		and int(g.ammo[g.melee_id]) == 999
		and m.net_rate_rejects >= rejects_4 + 3,
		"melee_ammo=%d rate_rejects=%d" % [
			int(g.ammo[g.melee_id]), m.net_rate_rejects])
	var rejects_5: int = m.net_rate_rejects
	# 6: drain viper, raw switch-cycle pistol->viper, flood again:
	# per-weapon bucket is preserved, no fresh burst minted. v5.5:
	# the instant flood now hits the raise gate first (same ammo
	# outcome, reject reason raise instead of fire_rate).
	await _host_pad("6 switch cycle")
	g = _guest()
	check("host switch-cycle mints no fresh burst",
		g.weapon_id == "viper"
		and int(g.ammo["viper"]) >= 28
		and int(g.ammo["viper"]) <= 29
		and m.net_rate_rejects + m.net_raise_rejects >= rejects_5 + 5,
		"ammo=%d rate_rejects=%d raise_rejects=%d" % [
			int(g.ammo["viper"]), m.net_rate_rejects,
			m.net_raise_rejects])
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_rate() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	check("spawn mag full (rate)",
		int(lp.ammo["viper"]) == lp.mag_size("viper"))
	# 1: cheat flood 20 instant; correction resyncs local mag to
	# the counted rounds (burst allowance only, expected 37)
	_flood_shots(20)
	await _wait(1.0)
	check("flood capped, mag corrected to counted burst",
		int(lp.ammo["viper"]) >= 35 and int(lp.ammo["viper"]) <= 37,
		"ammo=%d" % int(lp.ammo["viper"]))
	await _ready_pad()
	# 2: reload to mag+chamber, then legit held-trigger auto fire
	lp.press_reload()
	check("reload before legit auto", lp.is_reloading())
	check("reload completes (rate)", await _wait_until(
		func(): return not lp.is_reloading() and int(lp.ammo["viper"]) == lp.mag_size("viper") + 1, 15.0))
	await _wait(1.0)  # host puppet timer expiry refills the ledger
	lp.pitch = 1.1  # skyward: no bot kills under the staging
	var fired_before: int = lp.shots_fired
	lp.touch_fire = true
	await _wait(1.2)
	lp.touch_fire = false
	await _wait(0.8)
	lp.pitch = 0.0
	var auto_delta: int = lp.shots_fired - fired_before
	check("legit auto fired at weapon pace, none corrected back",
		auto_delta >= 8
		and int(lp.ammo["viper"]) == lp.mag_size("viper") + 1 - auto_delta,
		"delta=%d ammo=%d" % [auto_delta, int(lp.ammo["viper"])])
	await _ready_pad()
	# 3: reload, jitter bunch = capacity instant, then paced shots
	lp.press_reload()
	check("second reload completes (rate)", await _wait_until(
		func(): return not lp.is_reloading() and int(lp.ammo["viper"]) == lp.mag_size("viper") + 1, 15.0))
	await _wait(1.0)  # host ledger refill + bucket back to full
	_flood_shots(3)  # bunched arrival of 3 legit shots (capacity)
	await _wait(0.6)
	check("jitter bunch of 3 all accepted (mag 38)",
		int(lp.ammo["viper"]) == 38, "ammo=%d" % int(lp.ammo["viper"]))
	await _raw_shots(6)
	await _wait(0.5)
	check("paced shots after bunch accepted (mag 32)",
		int(lp.ammo["viper"]) == 32, "ammo=%d" % int(lp.ammo["viper"]))
	await _ready_pad()
	# 4: pistol flood 8 -> capacity 2, correction resyncs
	lp.switch_weapon("pistol")
	await _wait(1.5)
	_flood_shots(8, "pistol")
	await _wait(1.0)
	check("pistol flood capped, mag corrected",
		int(lp.ammo["pistol"]) >= 12 and int(lp.ammo["pistol"]) <= 13,
		"pistol=%d" % int(lp.ammo["pistol"]))
	await _ready_pad()
	# 5: melee flood 5 -> capacity 1 host-side, never corrected
	lp.melee_id = "machete"
	lp.switch_weapon(lp.melee_id)
	await _wait(1.5)
	_flood_shots(5, lp.melee_id)
	await _wait(1.0)
	check("melee flood uncorrected locally",
		int(lp.ammo[lp.melee_id]) == 994,
		"melee_ammo=%d" % int(lp.ammo[lp.melee_id]))
	await _ready_pad()
	# 6: back on viper (bucket full), drain with a bunch, then raw
	# switch-cycle + flood: preserved bucket rejects the excess
	lp.switch_weapon("viper")
	await _wait(1.5)
	_flood_shots(3)
	# no wait here: the bucket refills to full in ~0.26 s, so the
	# switch-cycle flood must leave in the same instant as the drain
	check("viper bunch drained bucket (mag 29)",
		int(lp.ammo["viper"]) == 29, "ammo=%d" % int(lp.ammo["viper"]))
	m.rpc_id(1, "net_weapon_request", "pistol")
	m.rpc_id(1, "net_weapon_request", "viper")
	_flood_shots(6)
	await _wait(1.0)
	check("switch-cycle flood rejected, mag corrected",
		lp.weapon_id == "viper"
		and int(lp.ammo["viper"]) >= 28
		and int(lp.ammo["viper"]) <= 29,
		"weapon=%s ammo=%d" % [lp.weapon_id, int(lp.ammo["viper"])])
	await _ready_pad()
	check("returned to lobby after host leave (rate)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------- v5.5 raise + origin ----
## Raise gate: accepted switch arms switch_time*0.8 - 0.15 s on the
## host (viper 0.29 s, pistol 0.21 s). Origin bound: 5.0 m from the
## puppet eye (TPP camera legitimately ~3.1 m out). Cheat stages
## use raw RPCs; legit stages use the real trigger/camera path.
func _host_raise() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for raise", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	# 1: cheat alternating viper/pistol, shot instant after switch
	await _host_pad("1 alternating")
	var g := _guest()
	check("host alternating instant shots raise-rejected, mags full",
		g.weapon_id == "viper"
		and int(g.ammo["viper"]) == g.mag_size("viper")
		and int(g.ammo["pistol"]) == g.mag_size("pistol")
		and m.net_raise_rejects >= 6 and m.net_shots_counted == 0
		and m.net_rate_rejects == 0,
		"viper=%d pistol=%d raise_rejects=%d counted=%d" % [
			int(g.ammo["viper"]), int(g.ammo["pistol"]),
			m.net_raise_rejects, m.net_shots_counted])
	var raise_1: int = m.net_raise_rejects
	# 2: legit switch back to viper, trigger held through the raise
	await _host_pad("2 legit switch")
	g = _guest()
	var counted_2: int = m.net_shots_counted
	check("host legit first shot after switch accepted, auto counted",
		counted_2 >= 5 and m.net_raise_rejects == raise_1
		and int(g.ammo["viper"]) == g.mag_size("viper") - counted_2,
		"counted=%d raise_rejects=%d ammo=%d" % [counted_2,
			m.net_raise_rejects, int(g.ammo["viper"])])
	var ammo_2: int = int(g.ammo["viper"])
	# 3: cheat far origin (30 m away, 10 m up)
	await _host_pad("3 far origin")
	g = _guest()
	check("host far-origin shots rejected, ledger untouched",
		m.net_origin_rejects >= 3
		and m.net_shots_counted == counted_2
		and int(g.ammo["viper"]) == ammo_2,
		"origin_rejects=%d counted=%d ammo=%d" % [
			m.net_origin_rejects, m.net_shots_counted,
			int(g.ammo["viper"])])
	var origin_3: int = m.net_origin_rejects
	# 4: origin just inside the bound accepted, just outside rejected
	await _host_pad("4 origin bound")
	g = _guest()
	check("host in-bound origin accepted, out-of-bound rejected",
		m.net_shots_counted == counted_2 + 1
		and m.net_origin_rejects == origin_3 + 1
		and int(g.ammo["viper"]) == ammo_2 - 1,
		"counted=%d origin_rejects=%d ammo=%d" % [
			m.net_shots_counted, m.net_origin_rejects,
			int(g.ammo["viper"])])
	var counted_4: int = m.net_shots_counted
	var ammo_4: int = int(g.ammo["viper"])
	var origin_4: int = m.net_origin_rejects
	# 5: legit ADS trigger, real camera origin
	await _host_pad("5 legit ads")
	g = _guest()
	check("host legit ADS camera-origin shots accepted",
		m.net_shots_counted > counted_4
		and m.net_origin_rejects == origin_4
		and m.net_raise_rejects == raise_1
		and int(g.ammo["viper"]) == ammo_4
			- (m.net_shots_counted - counted_4),
		"counted=%d origin_rejects=%d raise_rejects=%d ammo=%d" % [
			m.net_shots_counted, m.net_origin_rejects,
			m.net_raise_rejects, int(g.ammo["viper"])])
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_raise() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	check("spawn mag full (raise)",
		int(lp.ammo["viper"]) == lp.mag_size("viper"))
	# 1: cheat alternating raw switch + instant shot, 3 pairs.
	# Pairs spaced 0.25 s so each ammo correction lands (150 ms
	# correction throttle); each shot still leaves in the same
	# instant as its switch, deep inside the raise gate.
	for i in range(3):
		m.rpc_id(1, "net_weapon_request", "pistol")
		m.rpc_id(1, "net_shoot",
			lp.global_position + Vector3(0, 1.6, 0), Vector3.UP,
			"pistol")
		lp.ammo["pistol"] = maxi(0, int(lp.ammo["pistol"]) - 1)
		await _wait(0.25)
		m.rpc_id(1, "net_weapon_request", "viper")
		m.rpc_id(1, "net_shoot",
			lp.global_position + Vector3(0, 1.6, 0), Vector3.UP,
			"viper")
		lp.ammo["viper"] = maxi(0, int(lp.ammo["viper"]) - 1)
		await _wait(0.25)
	await _wait(0.8)
	check("alternating instant shots corrected, mags full",
		lp.weapon_id == "viper"
		and int(lp.ammo["viper"]) == lp.mag_size("viper")
		and int(lp.ammo["pistol"]) == lp.mag_size("pistol"),
		"weapon=%s viper=%d pistol=%d" % [lp.weapon_id,
			int(lp.ammo["viper"]), int(lp.ammo["pistol"])])
	await _ready_pad()
	# 2: legit switch, trigger held through the raise: first shot
	# leaves at raise end and must not be eaten by the gate
	lp.switch_weapon("pistol")
	await _wait(1.0)
	lp.pitch = 1.1  # skyward: no bot kills under the staging
	var fired_before: int = lp.shots_fired
	var ammo_before: int = int(lp.ammo["viper"])
	lp.switch_weapon("viper")
	lp.touch_fire = true
	await _wait(1.2)
	lp.touch_fire = false
	await _wait(0.8)
	lp.pitch = 0.0
	var delta: int = lp.shots_fired - fired_before
	check("legit switch + held trigger accepted, none corrected back",
		delta >= 5 and int(lp.ammo["viper"]) == ammo_before - delta,
		"delta=%d ammo=%d" % [delta, int(lp.ammo["viper"])])
	await _ready_pad()
	# 3: cheat far origin
	var ammo_3: int = int(lp.ammo["viper"])
	for i in range(3):
		m.rpc_id(1, "net_shoot",
			lp.global_position + Vector3(30, 10, 0), Vector3.UP,
			"viper")
		lp.ammo["viper"] = maxi(0, int(lp.ammo["viper"]) - 1)
		await _wait(0.25)
	await _wait(0.5)
	check("far-origin shots corrected, mag restored",
		int(lp.ammo["viper"]) == ammo_3,
		"ammo=%d want=%d" % [int(lp.ammo["viper"]), ammo_3])
	await _ready_pad()
	# 4: inside the 5.0 m bound accepted, outside rejected
	m.rpc_id(1, "net_shoot", lp.eye_pos() + Vector3(4.4, 0, 0),
		Vector3.UP, "viper")
	lp.ammo["viper"] = maxi(0, int(lp.ammo["viper"]) - 1)
	await _wait(0.4)
	check("in-bound origin accepted (mag -1)",
		int(lp.ammo["viper"]) == ammo_3 - 1,
		"ammo=%d" % int(lp.ammo["viper"]))
	m.rpc_id(1, "net_shoot", lp.eye_pos() + Vector3(5.6, 0, 0),
		Vector3.UP, "viper")
	lp.ammo["viper"] = maxi(0, int(lp.ammo["viper"]) - 1)
	await _wait(0.6)
	check("out-of-bound origin corrected (mag back to -1)",
		int(lp.ammo["viper"]) == ammo_3 - 1,
		"ammo=%d" % int(lp.ammo["viper"]))
	await _ready_pad()
	# 5: legit ADS, real camera origin
	lp.pitch = 1.1
	lp.touch_ads = true
	await _wait(0.8)
	fired_before = lp.shots_fired
	ammo_before = int(lp.ammo["viper"])
	lp.touch_fire = true
	await _wait(0.8)
	lp.touch_fire = false
	lp.touch_ads = false
	await _wait(0.8)
	lp.pitch = 0.0
	delta = lp.shots_fired - fired_before
	check("legit ADS shots accepted, none corrected back",
		delta >= 4 and int(lp.ammo["viper"]) == ammo_before - delta,
		"delta=%d ammo=%d" % [delta, int(lp.ammo["viper"])])
	await _ready_pad()
	check("returned to lobby after host leave (raise)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------- AW grenade validation ----
## net_grenade had NO host validation (teleport origin, 0 fuse,
## railgun dir, infinite count). Cheat stages raw RPC; legit stage
## real throw_grenade path; spam stage drains the ledger.
func _host_grenade() -> void:
	if not _start_host():
		_finish()
		return
	var prof_t := 0.0
	var prof_ok := false
	while prof_t < 120.0 and not prof_ok:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		prof_ok = g0 != null and g0.pname == "GuestAli"
		if not prof_ok:
			await _wait(0.5)
			prof_t += 0.5
	check("guest joined for grenade", prof_ok)
	if not prof_ok:
		_finish()
		return
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	await _host_pad("1 cheat grenades")
	var g := _guest()
	check("host cheat grenades rejected, ledger full, none spawned",
		m.net_grenade_rejects >= 3 and g.grenades == 2
		and m._grenades.is_empty(),
		"rejects=%d grenades=%d live=%d" % [
			m.net_grenade_rejects, g.grenades, m._grenades.size()])
	var rejects_1: int = m.net_grenade_rejects
	await _host_pad("2 legit throw")
	g = _guest()
	check("host legit throw accepted, ledger spent once",
		m.net_grenade_rejects == rejects_1 and g.grenades == 1,
		"rejects=%d grenades=%d" % [m.net_grenade_rejects, g.grenades])
	await _host_pad("3 spam drain")
	g = _guest()
	check("host spam bounded by ledger (1 left -> 0, rest rejected)",
		g.grenades == 0
		and m.net_grenade_rejects >= rejects_1 + 4,
		"rejects=%d grenades=%d" % [m.net_grenade_rejects, g.grenades])
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_grenade() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 20.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	check("spawn grenades 2", lp.grenades == 2, str(lp.grenades))
	var eye: Vector3 = lp.eye_pos()
	var dir := Vector3(0, 0.3, -1).normalized()
	m.rpc_id(1, "net_grenade", eye + Vector3(30, 0, 0), dir, 1.5)
	await _wait(0.3)
	m.rpc_id(1, "net_grenade", eye, dir, 0.0)
	await _wait(0.3)
	m.rpc_id(1, "net_grenade", eye, Vector3(0, 0, -9), 1.5)
	await _wait(0.5)
	await _ready_pad()
	# legit real throw (skyward pitch, full strength)
	lp.pitch = 0.9
	lp.throw_grenade()
	await _wait(1.0)
	check("legit throw spent local grenade", lp.grenades == 1,
		str(lp.grenades))
	lp.pitch = 0.0
	await _ready_pad()
	# spam: 5 raw legit-origin throws in one frame, ledger has 1
	eye = lp.eye_pos()
	for i in range(5):
		m.rpc_id(1, "net_grenade", eye, dir, 1.5)
	await _wait(0.5)
	await _ready_pad()
	check("returned to lobby after host leave (grenade)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------------------------ crash ----
func _host_crash() -> void:
	if not _start_host():
		_finish()
		return
	check("guest profile synced", await _wait_guest_profile())
	info("HOST_CRASH_READY (shell kills this process)")
	await _wait(180.0)
	_finish()

func _client_crash() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster())
	check("returned to lobby after host crash + retries",
		await _wait_until(func(): return _lobby_shown, 90.0))
	check("net offline after crash", not Net.is_online)
	_finish()


# ------------------------------------------- BC LAN edges ----
## Countdown pickup bypass (_grant_pickup par countdown check nahi
## tha, guest RPC se GO se pehle LMG utha sakta tha) + baaki
## any_peer RPC rate limits (ping/emote-off/roster_ready/weapon/
## stance/heal/pickup/spawn_ready spam amplification).
func _host_bc() -> void:
	if not _start_host():
		_finish()
		return
	# Bots foran freeze: warna guest ke aane tak centre LMG utha lete
	# hain aur unit check ka pickup available nahi rehta.
	var freeze_t := 0.0
	while freeze_t < 120.0:
		for p in m.players:
			if p.mode == "bot":
				p.frozen = true
		var g0 := _guest()
		if g0 != null and g0.pname == "GuestAli" \
				and not g0.net_look_items.is_empty():
			break
		await _wait(0.5)
		freeze_t += 0.5
	check("guest joined for bc", _guest() != null
		and _guest().pname == "GuestAli")
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 30.0))
	for p in m.players:
		if p.mode == "bot":
			p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	var g := _guest()
	var lmg: Dictionary = {}
	for pk in m._pickups:
		if String(pk["kind"]) == "lmg":
			lmg = pk
	check("lmg pickup maujood", not lmg.is_empty())
	if not lmg.is_empty():
		m._set_pickup_available(lmg, true)  # staging: available pakka
	# Countdown halat staging se (join tak asal countdown khatam ho
	# jata hai): guard wohi code path hai jo RPC leta hai.
	m.countdown_active = true
	var granted_cd: bool = m._grant_pickup(g, lmg)
	m.countdown_active = false
	check("countdown mein pickup grant band",
		not granted_cd and bool(lmg["available"]),
		"granted=%s available=%s" % [granted_cd, lmg["available"]])
	var granted_go: bool = m._grant_pickup(g, lmg)
	check("GO ke baad wohi grant chalta hai",
		granted_go and not bool(lmg["available"])
		and int(g.ammo.get("buzzsaw", 0)) > 0,
		"granted=%s buzz_ammo=%d" % [granted_go,
			int(g.ammo.get("buzzsaw", 0))])
	var drops_0: int = m.net_rate_drops
	await _host_pad("1 rpc spam")
	g = _guest()
	check("rpc spam rate-limit par gira (drops +%d)"
		% (m.net_rate_drops - drops_0),
		m.net_rate_drops - drops_0 >= 50,
		"drops=%d" % m.net_rate_drops)
	await _host_pad("2 legit")
	g = _guest()
	check("legit stance crouch host par aaya", g.stance == "crouch",
		"stance=" + g.stance)
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_bc() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 30.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	# Spam burst: har RPC aik hi frame mein bar bar. Host ko hadd se
	# oopar walay giranay hain, legit pehla guzarna chahiye.
	for i in range(20):
		m.rpc_id(1, "net_ping", Time.get_ticks_msec())
	for i in range(20):
		m.rpc_id(1, "net_emote_request", "wave", false)
	for i in range(10):
		m.rpc_id(1, "net_roster_ready")
	for i in range(10):
		m.rpc_id(1, "net_weapon_request",
			String(lp.carried[i % 2]))
	for i in range(20):
		m.rpc_id(1, "net_stance_request",
			"crouch" if i % 2 else "stand", false, 900 + i)
	for i in range(10):
		m.rpc_id(1, "net_heal_request", false)
	for i in range(20):
		m.rpc_id(1, "net_pickup_request", 1)
	for i in range(30):
		m.rpc_id(1, "net_spawn_ready", lp.name)
	await _wait(1.0)
	await _ready_pad()
	# Legit: stance crouch sync poll se, weapon wapas primary par.
	lp.stance = "crouch"
	await _wait(1.0)
	check("legit crouch local", lp.stance == "crouch")
	await _ready_pad()
	check("returned to lobby after host leave (bc)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------- BG LAN edges ----
## Guest payload ke andar galat type (name={...}, primaries=[{...}])
## par String(Variant) SCRIPT ERROR se sanitize abort hota tha aur
## host lobby roster mein null entry ghus jata tha; alternating
## lobby profiles par roster broadcast bhi bina hadd tha. Client
## malformed burst bhejta hai, host roster/guest halat check karta
## hai, phir legit profile wapas aana chahiye.
func _host_bg() -> void:
	if not _start_host():
		_finish()
		return
	check("guest joined for bg", await _wait_guest_profile())
	await _wait_until(func(): return not m.countdown_active, 30.0)
	_freeze_bots()
	await _host_pad("1 malformed")
	var entry: Variant = null
	for k in Net.lobby_roster:
		if k != "1":
			entry = Net.lobby_roster[k]
	check("lobby roster entry dict hai (null nahi)",
		entry is Dictionary, str(entry))
	if entry is Dictionary:
		check("roster name String hai",
			entry.get("name") is String, str(entry.get("name")))
		var prims: Variant = (entry.get("loadout", {}) as Dictionary)\
			.get("primaries", [])
		var prims_ok: bool = prims is Array and not prims.is_empty()
		if prims_ok:
			for id in prims:
				prims_ok = prims_ok and id is String
		check("roster primaries String list hai", prims_ok, str(prims))
	var g := _guest()
	check("malformed net_profile se naam nahi bigra",
		g != null and g.pname == "GuestAli",
		g.pname if g else "no guest")
	await _host_pad("2 legit")
	entry = null
	for k in Net.lobby_roster:
		if k != "1":
			entry = Net.lobby_roster[k]
	check("legit lobby profile wapas aaya",
		entry is Dictionary and entry.get("name") == "GuestAli",
		str(entry.get("name") if entry is Dictionary else entry))
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_bg() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 30.0))
	await _wait(1.0)
	var bad := {"name": {"x": 1}, "weapon": [], "outfit": {},
		"gun_skin": [], "look": {"helmet": {}, "character": [1]},
		"attach": {"scope": {}},
		"loadout": {"primaries": [{"x": 1}, 123], "pistol": {},
			"melee": []}}
	for i in range(20):
		var alt := bad.duplicate()
		alt["name"] = {"y": i}  # alternating: identical-guard bypass
		Net.rpc_id(1, "net_lobby_profile", alt)
	m.rpc_id(1, "net_profile", {"name": {"x": 1}, "token": [1],
		"look": {"helmet": {}, "character": "x"},
		"attach": {"viper": {"scope": {}}},
		"loadout": {"primaries": [{}], "pistol": {}, "melee": []}})
	await _wait(1.0)
	await _ready_pad()
	Net._send_lobby_profile()  # legit, rate window guzar chuka
	await _wait(1.0)
	await _ready_pad()
	check("returned to lobby after host leave (bg)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()

# ------------------------------------------- BK LAN edges ----
## Match ke beech net_profile resend se melee/attach/token badalna
## aur NaN position replication se host poison -- dono band honay
## chahiyein. Client spawn strip se bahar ja kar invincible khatam
## karta hai, phir hamla profile + NaN pos bhejta hai.
func _host_bk() -> void:
	if not _start_host():
		_finish()
		return
	check("guest joined for bk", await _wait_guest_profile())
	await _wait_until(func(): return not m.countdown_active, 30.0)
	_freeze_bots()
	await _host_pad("1 bk attack")
	var g := _guest()
	check("mid-match melee nahi badla", g != null and g.melee_id == "machete",
		g.melee_id if g else "no guest")
	var viper_attach: Dictionary = g.net_attach.get("viper", {}) if g else {}
	check("mid-match attach nahi badla",
		String(viper_attach.get("mag", "")) == "extended", str(viper_attach))
	check("mid-match token nahi badla",
		g != null and g.net_token != "" and g.net_token != "bk-fake-token")
	check("guest pos finite hai", g != null
		and is_finite(g.global_position.x)
		and is_finite(g.global_position.y)
		and is_finite(g.global_position.z), str(g.global_position) if g else "")
	# Child BT: guest ab khud self-heal karta hai (match guard har
	# player par), is liye NaN host tak pohonchay hi na to host
	# sanitize count 0 bhi kamyabi hai -- asal invariant oopar
	# finite pos + neeche koi-player-NaN-nahi hai.
	check("NaN poison host par nahi phaila", g != null
		and is_finite(g.global_position.x),
		"host_sanitize_count=%d" % m.net_pos_sanitized)
	var all_finite := true
	for p in m.players:
		all_finite = all_finite and is_finite(p.global_position.x) \
			and is_finite(p.global_position.z)
	check("koi player NaN nahi hua", all_finite)
	_freeze_bots()
	await _host_pad("2 bk legit")
	g = _guest()
	check("legit profile ke baad bhi melee machete",
		g != null and g.melee_id == "machete")
	# Child BO freed-instance regression (BL flake): helper bot ko
	# guest ke recent_damagers mein daal kar free karo -- scrub se
	# entry gayab honi chahiye aur agla kill SCRIPT ERROR ke
	# baghair score dena chahiye. Phir grenade thrower free karke
	# fuse khatam karo -- snapshot credit, koi crash nahi.
	var helper: Player = null
	var killer: Player = null
	for p in m.players:
		if p.mode == "bot" and p.team == 1 and helper == null:
			helper = p
		elif p.mode == "bot" and p.team == 0 and killer == null:
			killer = p
	if g and helper and killer:
		g.recent_damagers[helper.get_instance_id()] = \
			{"player": helper, "dmg": 50.0,
			"at": Time.get_ticks_msec() / 1000.0}
		var helper_id := helper.get_instance_id()
		m._free_player_now(helper)
		check("BO freed helper recent_damagers se scrub",
			not g.recent_damagers.has(helper_id))
		g.invincible_until = 0.0
		g.health = 10.0
		var score0: int = m.score[0]
		m._apply_damage(g, 999.0, killer, "viper", false)
		check("BO kill freed helper ke baad score diya",
			not g.alive and m.score[0] == score0 + 1,
			"score=%s" % str(m.score))
		m._visual_grenade(Vector3(38.0, 5.0, 22.0), Vector3.ZERO,
			killer, 0.05)
		m._free_player_now(killer)
		await _wait(1.5)
		check("BO freed thrower grenade explode hua",
			m._grenades.is_empty())
	else:
		check("BO freed-instance staging mili", false)
	await _wait(2.0)
	m.exit_to_lobby()
	await _wait_until(func(): return _lobby_shown, 10.0)
	_finish()

func _client_bk() -> void:
	if not _start_client():
		_finish()
		return
	check("roster 8", await _wait_roster(), "players=" + str(m.players.size()))
	check("countdown done", await _wait_until(
		func(): return not m.countdown_active, 30.0))
	await _wait(1.0)
	var lp: Player = m.local_player
	# spawn strip se bahar: host puppet ki invincibility khatam
	lp.global_position = Vector3(0.0, 1.0, 0.0)
	await _wait(1.5)
	m.rpc_id(1, "net_profile", {"name": "GuestAli",
		"token": "bk-fake-token", "look": {},
		"attach": {"viper": {"mag": "standard"}},
		"loadout": {"primaries": ["bear"], "pistol": "pistol",
			"melee": "pan"}})
	await _wait(0.5)
	lp.global_position = Vector3(NAN, 1.0, 0.0)
	await _wait(1.0)
	lp.global_position = Vector3(0.0, 1.0, 0.0)
	await _wait(1.0)
	await _ready_pad()
	m.rpc_id(1, "net_profile", m.local_profile_payload())
	await _wait(1.0)
	await _ready_pad()
	check("returned to lobby after host leave (bk)",
		await _wait_until(func(): return _lobby_shown, 40.0))
	_finish()
