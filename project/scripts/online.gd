extends Node
# Autoload "Online": internet room-code multiplayer via GD-Sync relay.
#
# STATUS (v0.9.0): code-ready stub behind the API_KEY flag. The GD-Sync
# plugin is NOT vendored (project/addons/ does not exist) and no API key
# is set, so every entry point safely returns ERR_UNAVAILABLE and LAN
# (net.gd) is completely unaffected. Exact install steps: ONLINE-PLAN.md
# ("v0.9.0 update"). Pricing recap: Free = 4/lobby (2v2 test only),
# Indie $7/mo = 8/lobby (our 4v4) — see ONLINE-PLAN.md.
#
# When the plugin lands it registers an autoload singleton "GDSync".
# This file talks to it ONLY through dynamic call()/has_method()/
# has_signal() checks, so the project parses and runs with or without
# the plugin, and a plugin API rename degrades to ERR_UNAVAILABLE +
# online_failed instead of a crash. Planned plugin calls (VERIFY the
# exact signatures against the installed plugin version's docs before
# flipping ONLINE_ENABLED — they are the documented GD-Sync shape from
# ONLINE-PLAN.md, not yet exercised against a real plugin):
#   GDSync.start_multiplayer()            -> signal connected
#   GDSync.lobby_create(name, password, public, player_limit)
#                                         -> signal lobby_created
#   GDSync.lobby_join(name, password)     -> signal lobby_joined
#   GDSync.lobby_leave()                  -> signal lobby_left
#   GDSync.call_func(func_name, args) / call_func_on(peer, ...)
#   PropertySynchronizer node for position/health replication
# Gameplay sync mapping when wiring: match.gd's host-authoritative RPCs
# (net_shoot/net_heal_request/net_profile/net_pickup_request/...) map to
# call_func_* on the host client; position/rotation/health map to
# PropertySynchronizer (health host-authority, same split as LAN);
# bots stay host-local and are replaced by humans, exactly like LAN.
# Host migration (a GD-Sync lobby feature) replaces the LAN
# host-leave-ends-match behaviour once online is live.

const ONLINE_ENABLED := false  # flip only after plugin + API key are in
const PROVIDER := "gdsync"     # chosen provider; see ONLINE-PLAN.md
const MAX_PLAYERS := 8         # 4v4 (Indie tier; free tier caps at 4)
# OMER STEP: gd-sync.com par free account -> dashboard -> API key bana kar
# yahan paste karo (aur Muse ko batao). Phir Muse plugin install karke
# ONLINE_ENABLED true karega. Key ke baghair online room nahi banega.
const API_KEY := ""

signal online_ready
signal online_failed(reason: String)
signal room_created(room_code: String)
signal room_joined(room_code: String)
signal room_left
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal host_changed(peer_id: int)

var room_code := ""
var is_host := false
var _pending_action := ""  # "create" | "join" while connecting
var _pending_code := ""
var _pending_is_host := false
var _signals_hooked := false

func is_available() -> bool:
	return ONLINE_ENABLED and API_KEY != "" and _plugin() != null

func unavailable_reason() -> String:
	if API_KEY == "":
		return "api_key_missing"
	if _plugin() == null:
		return "plugin_missing"
	if not ONLINE_ENABLED:
		return "online_disabled"
	return ""

## Roman-Urdu status for the room-code UI (lobby.gd offline screen).
func status_text() -> String:
	match unavailable_reason():
		"api_key_missing":
			return "Online room ke liye GD-Sync API key baqi hai — gd-sync.com par free account bana kar key Muse ko do (ONLINE-PLAN.md). LAN room abhi chal raha hai."
		"plugin_missing":
			return "GD-Sync plugin install baqi hai — key milte hi Muse laga dega."
		"online_disabled":
			return "Online mode abhi band hai (testing ke baad on hoga)."
		_:
			return "Online taiyaar hai — room code banao ya dost ka code likh kar join karo."

func valid_room_code(code: String) -> bool:
	code = code.strip_edges().to_upper()
	if code.length() != 6:
		return false
	for ch in code:
		if not "ABCDEFGHJKMNPQRSTUVWXYZ23456789".contains(ch):
			return false
	return true

func _plugin() -> Node:
	# GD-Sync registers an autoload singleton named "GDSync" when installed.
	return get_node_or_null("/root/GDSync")

# Room codes: 6 chars, no look-alike characters (0/O, 1/I/L excluded).
func generate_room_code() -> String:
	const CHARS := "ABCDEFGHJKMNPQRSTUVWXYZ23456789"
	var code := ""
	var bytes := Crypto.new().generate_random_bytes(6)
	for b in bytes:
		code += CHARS[b % CHARS.length()]
	return code

## Hook plugin signals once, by name, only where they exist. Signal
## names are the documented GD-Sync set; a missing one is skipped and
## the matching flow simply never completes (online_failed on timeout
## is the caller's UI job, same as LAN join).
func _hook_plugin_signals() -> void:
	if _signals_hooked:
		return
	var g := _plugin()
	if g == null:
		return
	_signals_hooked = true
	var map := {
		"connected": "_on_plugin_connected",
		"connection_failed": "_on_plugin_failed",
		"disconnected": "_on_plugin_failed",
		"lobby_created": "_on_lobby_created",
		"lobby_joined": "_on_lobby_joined",
		"lobby_left": "_on_lobby_left",
		"client_joined": "_on_client_joined",
		"client_left": "_on_client_left",
		"host_changed": "_on_host_changed",
	}
	for sig in map:
		if g.has_signal(sig):
			g.connect(sig, Callable(self, map[sig]))

func _plugin_call(method: String, args: Array = []) -> bool:
	var g := _plugin()
	if g == null or not g.has_method(method):
		online_failed.emit("plugin_api_missing:" + method)
		return false
	g.callv(method, args)
	return true

func _start(action: String, code: String) -> int:
	if not is_available():
		online_failed.emit(unavailable_reason())
		return ERR_UNAVAILABLE
	# Child AC: double-tap CREATE/JOIN used to overwrite the pending
	# action mid-connect (two lobby_create calls, code label lying).
	if _pending_action != "" or room_code != "":
		online_failed.emit("already_in_room")
		return ERR_ALREADY_IN_USE
	_hook_plugin_signals()
	_pending_action = action
	_pending_code = code
	_pending_is_host = action == "create"
	# Child AC: publish code/host NOW -- the lobby reads room_code
	# immediately after create_room()/join_room() returns OK, but it
	# was only set in _on_lobby_joined, so the UI showed a blank
	# "ROOM CODE: ". Cleared again on failure/leave.
	room_code = code
	is_host = _pending_is_host
	# TODO(plugin): if the installed version wants the API key passed
	# here (vs Project Settings), pass API_KEY; verify in its docs.
	if not _plugin_call("start_multiplayer"):
		_pending_action = ""
		_pending_code = ""
		room_code = ""
		is_host = false
		return ERR_UNAVAILABLE
	return OK

func create_room() -> int:
	return _start("create", generate_room_code())

func join_room(code: String) -> int:
	code = code.strip_edges().to_upper()
	if not valid_room_code(code):
		online_failed.emit("bad_room_code")
		return ERR_INVALID_PARAMETER
	return _start("join", code)

func leave_room() -> void:
	if is_available():
		_plugin_call("lobby_leave")
	room_code = ""
	is_host = false
	_pending_action = ""
	_pending_code = ""
	_pending_is_host = false
	room_left.emit()

# --- plugin signal handlers (only reachable with plugin + key) -------
func _on_plugin_connected() -> void:
	# AK bug: leave_room() during connect cleared the pending action,
	# but this handler still created/joined the room afterwards.
	if _pending_action == "" or _pending_code == "":
		return
	online_ready.emit()
	var ok := true
	match _pending_action:
		"create":
			# lobby name = room code, no password, private, 8 players
			ok = _plugin_call("lobby_create",
				[_pending_code, "", false, MAX_PLAYERS])
		"join":
			ok = _plugin_call("lobby_join", [_pending_code, ""])
	_pending_action = ""
	if not ok:
		# AK: plugin API missing left room_code set forever, so every
		# later CREATE/JOIN hit already_in_room until app restart.
		_pending_code = ""
		_pending_is_host = false
		room_code = ""
		is_host = false

func _on_plugin_failed() -> void:
	_pending_action = ""
	_pending_code = ""
	_pending_is_host = false
	room_code = ""
	is_host = false
	online_failed.emit("connection_failed")

func _on_lobby_created() -> void:
	if _pending_code == "":
		return  # AK: left while creating; do not resurrect the room
	# creator joins its own lobby, then the room is live
	if not _plugin_call("lobby_join", [_pending_code, ""]):
		_pending_code = ""
		_pending_is_host = false
		room_code = ""
		is_host = false

func _on_lobby_joined() -> void:
	if _pending_code == "":
		return  # AK: left while joining; late signal must not revive it
	room_code = _pending_code
	is_host = _pending_is_host
	room_joined.emit(room_code)
	if is_host:
		room_created.emit(room_code)

func _on_lobby_left() -> void:
	room_code = ""
	is_host = false
	_pending_action = ""
	_pending_code = ""
	_pending_is_host = false
	room_left.emit()

func _on_client_joined(peer_id: int) -> void:
	peer_joined.emit(peer_id)

func _on_client_left(peer_id: int) -> void:
	peer_left.emit(peer_id)

func _on_host_changed(peer_id: int) -> void:
	host_changed.emit(peer_id)

# --- sync adapter seam (match.gd wiring point, post-plugin) ----------
## Host-authoritative call to every peer / one peer. Returns
## ERR_UNAVAILABLE until the plugin is in; LAN keeps using @rpc.
func call_all(func_name: String, args: Array = []) -> int:
	if not is_available():
		return ERR_UNAVAILABLE
	return OK if _plugin_call("call_func", [func_name, args]) \
		else ERR_UNAVAILABLE

func call_peer(peer_id: int, func_name: String, args: Array = []) -> int:
	if not is_available():
		return ERR_UNAVAILABLE
	return OK if _plugin_call("call_func_on", [peer_id, func_name, args]) \
		else ERR_UNAVAILABLE
