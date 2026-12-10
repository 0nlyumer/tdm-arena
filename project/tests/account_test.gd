extends SceneTree
# Headless unit-ish test: godot --headless --path project -s res://tests/account_test.gd
# Uses throwaway user:// paths; never touches the real account save.

var failures := 0

func check(cond: bool, label: String) -> void:
	if cond:
		print("[ACCOUNT-TEST] PASS ", label)
	else:
		failures += 1
		printerr("[ACCOUNT-TEST] FAIL ", label)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame  # let autoloads/root become ready so _ready() fires
	var AccountScript = load("res://scripts/account.gd")
	var a = AccountScript.new()
	a.save_path = "user://account_test.json"
	a.token_path = "user://account_test_tokens.json"
	a.mock_delay_sec = 0.0
	for p in [a.save_path, a.token_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	root.add_child(a)  # _ready -> load_account -> guest created

	check(String(a.profile.get("provider", "")) == "guest", "guest auto-created")
	check(String(a.profile.get("id", "")).begins_with("guest-"), "guest id")
	check(String(a.profile.get("avatar_color", "")).begins_with("#"), "avatar colour")
	check(a.profile.get("stats", {}).has("kills"), "stats structure")
	var guest_id := String(a.profile["id"])

	a.set_display_name("Tester")
	a.record_match_result({"won": true, "kills": 5, "deaths": 2, "headshots": 1})
	check(int(a.profile["stats"]["kills"]) == 5, "record_match_result")

	# Save/load round-trip in a fresh instance.
	var b = AccountScript.new()
	b.save_path = a.save_path
	b.token_path = a.token_path
	root.add_child(b)
	check(String(b.profile.get("id", "")) == guest_id, "guest survives reload")
	check(String(b.profile.get("display_name", "")) == "Tester", "name survives reload")
	check(int(b.profile["stats"]["wins"]) == 1, "stats survive reload")
	b.queue_free()

	# PKCE: RFC 7636 test vector.
	var challenge: String = a._pkce_challenge("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
	check(challenge == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM", "PKCE S256 vector")

	# Redirect state guard.
	check(a.handle_redirect_url("com.googleusercontent.apps.x:/oauth2redirect?code=abc&state=wrong") == false,
		"redirect with bad state rejected")

	# Mock Google flow (desktop): guest stats carried over.
	check(a.sign_in_google() == true, "mock sign-in started")
	check(a.is_signed_in(), "mock signed in")
	check(String(a.profile.get("provider", "")) == "google", "provider=google")
	check(String(a.profile.get("email", "")) == "mock@example.com", "mock email")
	check(int(a.profile["stats"]["kills"]) == 5, "stats carried to google profile")
	check(a.state_history.has(a.State.SIGNING_IN)
		and a.state_history.has(a.State.EXCHANGING_TOKEN)
		and a.state_history.has(a.State.FETCHING_PROFILE)
		and a.state_history.has(a.State.SIGNED_IN), "state machine sequence")
	check(not a.get_public_profile().has("email"), "public profile hides email")

	# Signed-in state survives reload (tokens encrypted file).
	var c = AccountScript.new()
	c.save_path = a.save_path
	c.token_path = a.token_path
	root.add_child(c)
	check(c.is_signed_in(), "google session survives reload")
	c.queue_free()

	# Sign out -> back to same guest.
	a.sign_out()
	check(not a.is_signed_in(), "signed out")
	check(String(a.profile.get("id", "")) == guest_id, "guest restored after sign-out")

	# Online skeleton: disabled, room code shape.
	var OnlineScript = load("res://scripts/online.gd")
	var o = OnlineScript.new()
	root.add_child(o)
	check(o.is_available() == false, "online disabled by default")
	check(o.create_room() == ERR_UNAVAILABLE, "create_room unavailable while disabled")
	var code: String = o.generate_room_code()
	check(code.length() == 6, "room code length 6")
	check(o.join_room("bad") == ERR_INVALID_PARAMETER, "bad room code rejected")

	for p in [a.save_path, a.token_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	print("[ACCOUNT-TEST] ", "ALL PASS" if failures == 0 else str(failures) + " FAILURES")
	quit(1 if failures > 0 else 0)
