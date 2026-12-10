extends Node
# Autoload "Online": internet room-code multiplayer PREP (disabled by default).
#
# Decision (see ONLINE-PLAN.md): GD-Sync relay is the chosen path.
#  - Free tier: 4 players/lobby, 200 MB/day -> enough only for 2v2 testing.
#  - Indie $7/mo: 8 players/lobby (our 4v4), 50 GB/month.
# The GD-Sync plugin itself is NOT vendored yet: it needs Omer's free GD-Sync
# account + API key to do anything online, and its sync model (GDSync
# singleton, PropertySynchronizer / call_func_*) differs from net.gd's
# ENet + MultiplayerSynchronizer, so player/match sync must be adapted when
# the plugin lands. This skeleton fixes the interface the lobby UI will call,
# so that work does not change UI code. LAN (net.gd) is untouched and keeps
# working regardless of this flag.

const ONLINE_ENABLED := false  # flip only after plugin + API key are in
const PROVIDER := "gdsync"     # planned provider; see ONLINE-PLAN.md
# OMER STEP: gd-sync.com par free account -> dashboard -> API key bana kar
# yahan paste karo (aur Muse ko batao). Phir Muse plugin install karke
# ONLINE_ENABLED true karega. Key ke baghair online room nahi banega.
const API_KEY := ""

signal online_ready
signal online_failed(reason: String)
signal room_created(room_code: String)
signal room_joined(room_code: String)
signal room_left

var room_code := ""
var is_host := false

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

func create_room() -> int:
	if not is_available():
		online_failed.emit(unavailable_reason())
		return ERR_UNAVAILABLE
	# TODO(plugin): GDSync.start_multiplayer(); on connected:
	#   GDSync.lobby_create(code, "", false, 8); on lobby_created:
	#   GDSync.lobby_join(code, ""); room_created.emit(code)
	room_code = generate_room_code()
	is_host = true
	return OK

func join_room(code: String) -> int:
	code = code.strip_edges().to_upper()
	if not valid_room_code(code):
		online_failed.emit("bad_room_code")
		return ERR_INVALID_PARAMETER
	if not is_available():
		online_failed.emit(unavailable_reason())
		return ERR_UNAVAILABLE
	# TODO(plugin): GDSync.start_multiplayer(); on connected:
	#   GDSync.lobby_join(code, ""); room_joined.emit(code)
	room_code = code
	is_host = false
	return OK

func leave_room() -> void:
	# TODO(plugin): GDSync.lobby_leave()
	room_code = ""
	is_host = false
	room_left.emit()
