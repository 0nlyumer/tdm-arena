extends Node
# Autoload "Account": guest profile + Google Sign-In (OAuth 2.0 + PKCE).
#
# HOW IT WORKS
# ------------
# 1. Guest profile is created on first launch and saved to user://account.json.
#    The game is fully playable as guest; Google sign-in is optional.
# 2. sign_in_google() opens the system browser / Custom Tab via OS.shell_open()
#    to accounts.google.com with PKCE (S256). No client secret is used or
#    stored anywhere (Android OAuth clients have no secret).
# 3. Google redirects to the reversed-client-ID custom scheme:
#        com.googleusercontent.apps.<id>:/oauth2redirect?code=...&state=...
#    Android must deliver that intent to the game and the URL must reach
#    handle_redirect_url(). That needs the intent-filter below in the Android
#    build template manifest PLUS a tiny Android plugin forwarding
#    onNewIntent() (see GOOGLE-SIGNIN-SETUP.md). Until that plugin exists,
#    sign-in cannot complete on a phone; guest mode is unaffected.
# 4. The auth code is exchanged at oauth2.googleapis.com/token, the profile
#    is fetched from openidconnect.googleapis.com/v1/userinfo, and tokens are
#    kept in user://account_tokens.json encrypted with a device-derived key
#    (FileAccess encrypted file; "secure-ish" - not Android Keystore).
# 5. Desktop/editor: a mock sign-in runs instead, so UI flow can be tested
#    without a phone or a real client ID.
#
# CONFIG: paste the Android OAuth client ID from Google Cloud Console below.
# Leave empty to keep Google sign-in disabled (guest fallback). The client ID
# is public information, NOT a secret. Never put any secret in this file.
#
# ANDROID MANIFEST (android/build/AndroidManifest.xml, inside the main
# <activity>, after installing the Android build template):
#   <intent-filter>
#       <action android:name="android.intent.action.VIEW" />
#       <category android:name="android.intent.category.DEFAULT" />
#       <category android:name="android.intent.category.BROWSABLE" />
#       <data android:scheme="com.googleusercontent.apps.YOUR_CLIENT_ID_PREFIX" />
#   </intent-filter>
# Replace YOUR_CLIENT_ID_PREFIX with the part of the client ID before
# ".apps.googleusercontent.com".

const GOOGLE_ANDROID_CLIENT_ID := ""  # <-- Omer: yahan client ID paste karein
const MOCK_ON_DESKTOP := true         # editor/desktop par nakli (mock) sign-in
const AUTH_ENDPOINT := "https://accounts.google.com/o/oauth2/v2/auth"
const TOKEN_ENDPOINT := "https://oauth2.googleapis.com/token"
const USERINFO_ENDPOINT := "https://openidconnect.googleapis.com/v1/userinfo"
const REVOKE_ENDPOINT := "https://oauth2.googleapis.com/revoke"
const SCOPES := "openid email profile"

signal profile_changed(profile: Dictionary)
signal sign_in_started
signal sign_in_succeeded(profile: Dictionary)
signal sign_in_failed(reason: String)
signal signed_out

enum State { GUEST, SIGNING_IN, EXCHANGING_TOKEN, FETCHING_PROFILE, SIGNED_IN, ERROR }

var state: int = State.GUEST
var state_history: Array = []  # for tests / debugging
var profile: Dictionary = {}   # active profile (guest or google)
var save_path := "user://account.json"
var token_path := "user://account_tokens.json"
var mock_delay_sec := 0.6      # tests set this to 0

var _guest_profile: Dictionary = {}
var _google_profile: Dictionary = {}
var _tokens: Dictionary = {}
var _pending: Dictionary = {}  # {verifier, state} while browser is open
var _http: HTTPRequest

const AVATAR_COLORS := ["#e74c3c", "#e67e22", "#f1c40f", "#2ecc71", "#1abc9c",
	"#3498db", "#9b59b6", "#e91e63", "#00bcd4", "#8bc34a"]

func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)
	load_account()
	# If the app was cold-started by the OAuth redirect intent, some Android
	# builds pass the URL on the command line; pick it up if present.
	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if String(arg).contains("oauth2redirect"):
			handle_redirect_url(String(arg))
			break

# ---------------------------------------------------------------- profiles

func _new_stats() -> Dictionary:
	return {"matches": 0, "wins": 0, "kills": 0, "deaths": 0,
		"headshots": 0, "assists": 0, "damage_total": 0,
		"shots_fired": 0, "shots_hit": 0, "coins": 0, "gems": 0, "level": 1}

# Guest -> Google merge (v0.7.0): career counters ADD, currency/level take
# the MAX (never double-count wallet), earliest created_at wins. Runs once
# per guest id (merged_from_guest flag) so re-sign-in cannot re-add guest
# stats. GS device profile (inventory/settings) is untouched — it stays the
# local progress store until a backend sync exists.
func merge_stats(google_stats: Dictionary, guest_stats: Dictionary) -> Dictionary:
	var out := _new_stats()
	for k in ["matches", "wins", "kills", "deaths", "headshots", "assists",
			"damage_total", "shots_fired", "shots_hit"]:
		out[k] = int(google_stats.get(k, 0)) + int(guest_stats.get(k, 0))
	for k in ["coins", "gems", "level"]:
		out[k] = maxi(int(google_stats.get(k, 0)), int(guest_stats.get(k, 0)))
	return out

func _make_profile(provider: String, id: String, display_name: String) -> Dictionary:
	var now := int(Time.get_unix_time_from_system())
	return {
		"schema_version": 1,
		"provider": provider,            # "guest" | "google"
		"id": id,                        # stable account id (sync key)
		"display_name": display_name,
		"email": "",
		"avatar_url": "",
		"avatar_color": avatar_color_for(id),
		"stats": _new_stats(),           # sync-ready: plain JSON types only
		"created_at": now,
		"updated_at": now,
		"last_sync_at": 0,               # set when a backend sync succeeds
	}

func avatar_color_for(id: String) -> String:
	return AVATAR_COLORS[abs(id.hash()) % AVATAR_COLORS.size()]

func create_guest(display_name: String = "") -> Dictionary:
	var suffix := _random_hex(4)
	var name := display_name.strip_edges()
	if name == "":
		name = "Guest" + suffix.substr(0, 4).to_upper()
	_guest_profile = _make_profile("guest", "guest-" + suffix, name)
	profile = _guest_profile
	_set_state(State.GUEST)
	save_account()
	profile_changed.emit(profile)
	return profile

func is_signed_in() -> bool:
	return state == State.SIGNED_IN and String(profile.get("provider", "")) == "google"

func is_google_configured() -> bool:
	return GOOGLE_ANDROID_CLIENT_ID.strip_edges() != ""

func set_display_name(display_name: String) -> void:
	var name := display_name.strip_edges()
	if name == "" or profile.is_empty():
		return
	profile["display_name"] = name
	_touch()
	save_account()
	profile_changed.emit(profile)

# Stats hook for match.gd / lobby (coordinator wires this; not called here).
func record_match_result(result: Dictionary) -> void:
	if profile.is_empty():
		return
	var s: Dictionary = profile.get("stats", _new_stats())
	s["matches"] = int(s.get("matches", 0)) + 1
	if bool(result.get("won", false)):
		s["wins"] = int(s.get("wins", 0)) + 1
	for k in ["kills", "deaths", "headshots", "assists", "damage_total",
			"shots_fired", "shots_hit"]:
		s[k] = int(s.get(k, 0)) + int(result.get(k, 0))
	profile["stats"] = s
	_touch()
	save_account()
	profile_changed.emit(profile)

# Safe to show other players / send over LAN (no email).
func get_public_profile() -> Dictionary:
	return {
		"id": String(profile.get("id", "")),
		"display_name": String(profile.get("display_name", "Guest")),
		"avatar_url": String(profile.get("avatar_url", "")),
		"avatar_color": String(profile.get("avatar_color", "#3498db")),
		"provider": String(profile.get("provider", "guest")),
		"stats": profile.get("stats", _new_stats()),
	}

func _touch() -> void:
	profile["updated_at"] = int(Time.get_unix_time_from_system())

func _set_state(s: int) -> void:
	state = s
	state_history.append(s)

# ------------------------------------------------------------- persistence

func save_account() -> void:
	var data := {"guest": _guest_profile, "google": _google_profile,
		"active_provider": String(profile.get("provider", "guest"))}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func load_account() -> void:
	if FileAccess.file_exists(save_path):
		var f := FileAccess.open(save_path, FileAccess.READ)
		if f:
			var data = JSON.parse_string(f.get_as_text())
			if data is Dictionary:
				_guest_profile = data.get("guest", {})
				_google_profile = data.get("google", {})
				_load_tokens()
				if String(data.get("active_provider", "guest")) == "google" \
						and not _google_profile.is_empty() \
						and not _tokens.is_empty():
					profile = _google_profile
					_set_state(State.SIGNED_IN)
					return
				if not _guest_profile.is_empty():
					profile = _guest_profile
					_set_state(State.GUEST)
					return
	create_guest()

func _token_key() -> String:
	# Device-derived obfuscation key. NOT a substitute for Android Keystore;
	# a rooted device / extracted user:// can still read tokens. Acceptable
	# for a game profile; revisit if payments ever attach to the account.
	var uid := OS.get_unique_id()
	if uid == "":
		uid = "tdm-arena-fallback"
	return uid.sha256_text()

func _save_tokens() -> void:
	var f := FileAccess.open_encrypted_with_pass(token_path, FileAccess.WRITE, _token_key())
	if f:
		f.store_string(JSON.stringify({"tokens": _tokens, "pending": _pending}))

func _load_tokens() -> void:
	_tokens = {}
	_pending = {}
	if FileAccess.file_exists(token_path):
		var f := FileAccess.open_encrypted_with_pass(token_path, FileAccess.READ, _token_key())
		if f:
			var data = JSON.parse_string(f.get_as_text())
			if data is Dictionary:
				_tokens = data.get("tokens", {})
				_pending = data.get("pending", {})

func _clear_tokens() -> void:
	_tokens = {}
	_pending = {}
	if FileAccess.file_exists(token_path):
		DirAccess.remove_absolute(token_path)

# ------------------------------------------------------------------- OAuth

func redirect_uri() -> String:
	var cid := GOOGLE_ANDROID_CLIENT_ID.strip_edges()
	var suffix := ".apps.googleusercontent.com"
	if cid.ends_with(suffix):
		return "com.googleusercontent.apps." + cid.trim_suffix(suffix) + ":/oauth2redirect"
	return ""

func build_auth_url(verifier: String, oauth_state: String) -> String:
	var params := {
		"client_id": GOOGLE_ANDROID_CLIENT_ID.strip_edges(),
		"redirect_uri": redirect_uri(),
		"response_type": "code",
		"scope": SCOPES,
		"code_challenge": _pkce_challenge(verifier),
		"code_challenge_method": "S256",
		"state": oauth_state,
		"access_type": "offline",
		"prompt": "select_account",
	}
	var parts: Array = []
	for k in params:
		parts.append(k + "=" + String(params[k]).uri_encode())
	return AUTH_ENDPOINT + "?" + "&".join(parts)

func sign_in_google() -> bool:
	if is_signed_in():
		sign_in_succeeded.emit(profile)
		return true
	sign_in_started.emit()
	if OS.get_name() != "Android" and MOCK_ON_DESKTOP:
		_mock_sign_in()
		return true
	if not is_google_configured() or redirect_uri() == "":
		# Graceful fallback: stay guest, tell UI why.
		_set_state(State.GUEST if profile.get("provider", "guest") == "guest" else state)
		sign_in_failed.emit("google_not_configured")
		return false
	var verifier := _base64url(Crypto.new().generate_random_bytes(32))
	var oauth_state := _random_hex(16)
	_pending = {"verifier": verifier, "state": oauth_state}
	_save_tokens()  # survive process death while browser is open
	_set_state(State.SIGNING_IN)
	var err := OS.shell_open(build_auth_url(verifier, oauth_state))
	if err != OK:
		_pending = {}
		_save_tokens()
		_set_state(State.ERROR)
		sign_in_failed.emit("browser_open_failed")
		return false
	return true

# Called by the Android deep-link plugin (or tests) with the redirect URL.
func handle_redirect_url(url: String) -> bool:
	var q := url.split("?", false, 1)
	if q.size() < 2:
		sign_in_failed.emit("bad_redirect")
		return false
	var params := {}
	for pair in q[1].split("&"):
		var kv := pair.split("=", false, 1)
		if kv.size() == 2:
			params[kv[0]] = kv[1].uri_decode()
	if params.has("error"):
		_pending = {}
		_save_tokens()
		_set_state(State.GUEST)
		sign_in_failed.emit("google_error:" + String(params["error"]))
		return false
	if _pending.is_empty():
		_load_tokens()
	if String(params.get("state", "")) != String(_pending.get("state", "")) \
			or String(_pending.get("state", "")) == "":
		sign_in_failed.emit("state_mismatch")
		return false
	var code := String(params.get("code", ""))
	if code == "":
		sign_in_failed.emit("no_code")
		return false
	_exchange_code(code, String(_pending.get("verifier", "")))
	return true

func _exchange_code(code: String, verifier: String) -> void:
	_set_state(State.EXCHANGING_TOKEN)
	var body := "code=" + code.uri_encode() \
		+ "&client_id=" + GOOGLE_ANDROID_CLIENT_ID.strip_edges().uri_encode() \
		+ "&redirect_uri=" + redirect_uri().uri_encode() \
		+ "&grant_type=authorization_code" \
		+ "&code_verifier=" + verifier.uri_encode()
	var err := _http.request(TOKEN_ENDPOINT,
		["Content-Type: application/x-www-form-urlencoded"],
		HTTPClient.METHOD_POST, body)
	if err != OK:
		_fail("token_request_failed")
		return
	var res: Array = await _http.request_completed
	var parsed := _parse_json_response(res)
	if parsed.is_empty() or not parsed.has("access_token"):
		_fail("token_exchange_failed")
		return
	_tokens = {
		"access_token": String(parsed["access_token"]),
		"refresh_token": String(parsed.get("refresh_token", "")),
		"expires_at": int(Time.get_unix_time_from_system()) + int(parsed.get("expires_in", 3600)),
	}
	_pending = {}
	_save_tokens()
	_fetch_userinfo()

func _fetch_userinfo() -> void:
	_set_state(State.FETCHING_PROFILE)
	var err := _http.request(USERINFO_ENDPOINT,
		["Authorization: Bearer " + String(_tokens.get("access_token", ""))],
		HTTPClient.METHOD_GET)
	if err != OK:
		_fail("userinfo_request_failed")
		return
	var res: Array = await _http.request_completed
	var info := _parse_json_response(res)
	if info.is_empty() or not info.has("sub"):
		_fail("userinfo_failed")
		return
	_apply_google_profile(info)

func _apply_google_profile(info: Dictionary) -> void:
	var google_id := "google-" + String(info["sub"])
	var same_google := not _google_profile.is_empty() \
		and String(_google_profile.get("id", "")) == google_id
	var stats: Dictionary = _google_profile.get("stats", _new_stats()) \
		if same_google else _new_stats()
	var created_at := int(_google_profile.get("created_at", 0)) if same_google else 0
	# Merge guest progress into the Google account exactly once per guest.
	var guest_id := String(_guest_profile.get("id", ""))
	var already_merged := same_google \
		and String(_google_profile.get("merged_from_guest", "")) == guest_id \
		and guest_id != ""
	if not _guest_profile.is_empty() and not already_merged:
		stats = merge_stats(stats, _guest_profile.get("stats", _new_stats()))
		if created_at == 0 or int(_guest_profile.get("created_at", 0)) < created_at:
			created_at = int(_guest_profile.get("created_at", created_at))
	_google_profile = _make_profile("google", google_id,
		String(info.get("name", "Player")))
	_google_profile["email"] = String(info.get("email", ""))
	_google_profile["avatar_url"] = String(info.get("picture", ""))
	_google_profile["stats"] = stats
	if created_at > 0:
		_google_profile["created_at"] = created_at
	if guest_id != "":
		_google_profile["merged_from_guest"] = guest_id
	profile = _google_profile
	_set_state(State.SIGNED_IN)
	save_account()
	profile_changed.emit(profile)
	sign_in_succeeded.emit(profile)

func sign_out() -> void:
	# Best-effort revoke; local sign-out happens regardless.
	var token := String(_tokens.get("refresh_token", _tokens.get("access_token", "")))
	if token != "" and OS.get_name() == "Android":
		var req := HTTPRequest.new()
		add_child(req)
		req.request(REVOKE_ENDPOINT,
			["Content-Type: application/x-www-form-urlencoded"],
			HTTPClient.METHOD_POST, "token=" + token.uri_encode())
		req.request_completed.connect(func(_r, _c, _h, _b): req.queue_free())
	_clear_tokens()
	_google_profile = {}
	if _guest_profile.is_empty():
		create_guest()
	else:
		profile = _guest_profile
		_set_state(State.GUEST)
		save_account()
		profile_changed.emit(profile)
	signed_out.emit()

func _fail(reason: String) -> void:
	_set_state(State.ERROR)
	sign_in_failed.emit(reason)
	# Fall back to guest so the game stays playable.
	if not _guest_profile.is_empty():
		profile = _guest_profile
		_set_state(State.GUEST)
		profile_changed.emit(profile)

func _parse_json_response(res: Array) -> Dictionary:
	if res.size() < 4 or int(res[0]) != HTTPRequest.RESULT_SUCCESS:
		return {}
	if int(res[1]) < 200 or int(res[1]) >= 300:
		return {}
	var parsed = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
	return parsed if parsed is Dictionary else {}

# -------------------------------------------------------------------- mock

func _mock_sign_in() -> void:
	_set_state(State.SIGNING_IN)
	if mock_delay_sec > 0.0 and is_inside_tree():
		await get_tree().create_timer(mock_delay_sec).timeout
	_set_state(State.EXCHANGING_TOKEN)
	_set_state(State.FETCHING_PROFILE)
	_tokens = {"access_token": "mock-access-token", "refresh_token": "mock-refresh",
		"expires_at": int(Time.get_unix_time_from_system()) + 3600}
	_save_tokens()
	_apply_google_profile({
		"sub": "mock-0001", "name": "Mock Player",
		"email": "mock@example.com", "picture": "",
	})

# ----------------------------------------------------------------- helpers

func _random_hex(bytes: int) -> String:
	return Crypto.new().generate_random_bytes(bytes).hex_encode()

func _base64url(data: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(data).replace("+", "-").replace("/", "_").trim_suffix("=").trim_suffix("=")

func _pkce_challenge(verifier: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(verifier.to_utf8_buffer())
	return _base64url(ctx.finish())
