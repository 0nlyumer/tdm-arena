extends CanvasLayer
# In-app update system (Omer, 12 Dec): updates download INSIDE the game with
# a PUBG-style progress bar; after download a popup asks to restart, and the
# restarted game plays the updated content - NO reinstall.
#
# Two update kinds, decided by version.json (see UPDATE-SYSTEM.md):
#  1. CONTENT update (normal): a Godot resource pack (.pck) is downloaded to
#     user://updates/, SHA-256 verified, recorded in active.json, and
#     mounted at next boot by content_boot.gd (first autoload) with
#     load_resource_pack(replace=true). Scripts/scenes/assets inside the
#     pack replace the APK-baked ones. First install of THIS system needs
#     one APK install; every content update after that needs none.
#  2. APK update (fallback): only when the change is native - engine
#     version, Android plugin, permissions, manifest. Manifest sets
#     requiresApkUpdate=true (or an old manifest with only apkUrl); the APK
#     downloads in-game with the same bar, then the system installer opens.
#
# Safety: downloads only from our own GitHub releases over HTTPS; size caps;
# content packs must carry a valid SHA-256 in the manifest or are refused;
# the active pack is only switched after a verified download, so a cancelled
# or interrupted download never touches the currently playable content.
# Partial downloads resume via HTTP Range on retry.
#
# Child AX (Omer feedback 12 Dec point 13) -- background download:
#  (a) Download tap ke baad screen block NAHI hoti: chhota pill indicator
#      (compass ke neeche, top-centre) %/speed dikhata hai, game khelte
#      raho; pill tap = bara progress card, Play = wapas background.
#  (b) Network drop / stall / app band: AUTO-RESUME. Failure par
#      exponential backoff (2s -> 60s cap) se khud retry, .part se HTTP
#      Range resume (server 200 de to shuru se, SHA galat merge pakarta
#      hai). Consented download ka descriptor pending.json mein rehta
#      hai, is liye app dobara khulne par adhoora download khud resume
#      hota hai -- Retry button dabana hi nahi parta.
#  (c) Complete + verified: 8s countdown popup "game restart honay lagi
#      hai", phir khud restart. Match chal raha ho to countdown match
#      ke beech NAHI aata: pill "match ke baad restart" dikhata hai aur
#      lobby par aate hi countdown khud shuru ho jata hai (default
#      auto; Restart Now / Later dono maujood). Android relaunch ki
#      asal hadd UPDATE-BACKGROUND-AX.md mein hai: Godot 4.3 mein
#      set_restart_on_exit desktop-only hai aur JavaClassWrapper/
#      AndroidRuntime 4.4+ mein aaye, is liye 4.3 APK par countdown ke
#      baad game band hogi aur dobara kholne par update laga milega;
#      code future engine par AlarmManager relaunch khud try karega.

const Cfg := preload("res://scripts/update_config.gd")

const ORANGE := Color(0.98, 0.55, 0.15)
const PANEL_BG := Color(0.05, 0.07, 0.10, 0.97)
const TEXT_DIM := Color(0.75, 0.80, 0.86)

# Harness hooks (dev_update.gd / dev_v64ax_update.gd): production code
# never changes these.
var version_url := Cfg.VERSION_URL
var test_mode := false  # allows http://127.0.0.1 manifest/downloads in QA
var state := "idle"     # idle|checking|offered|downloading|retry_wait|cancelled|failed|restart_wait|restart|apk_done
var download_fraction := 0.0
var countdown_seconds := 8.0     # Omer: 5-10s; 8 default
var retry_base_s := 2.0          # backoff 2,4,8,... cap retry_cap_s
var retry_cap_s := 60.0
var stall_timeout_s := 30.0      # no bytes this long = dead link, auto-retry
var test_force_match := false    # harness: _in_match() override
var test_in_match := false
var restart_hook := Callable()   # harness: intercept instead of quitting
var restart_attempted := false   # harness/diagnostics: countdown fired

var _http: HTTPRequest
var _remote := {}
var _kind := ""  # "content" | "apk"
# Child AC delta pack: when the manifest carries contentDelta* fields
# AND this device's effective content version is exactly
# contentDeltaFrom, only the delta (changed entries) downloads --
# content v2 would have been 20.5 MB instead of 101 MB. Every other
# device (older/newer content, no usable base chain) gets the full
# pack exactly as before. Old APKs ignore the delta fields entirely.
var _use_delta := false
var _have_content := 0
var _overlay: ColorRect
var _card: PanelContainer
var _title: Label
var _notes: Label
var _status: Label
var _bar_bg: Panel
var _bar_fill: ColorRect
var _bar_shine: ColorRect
var _bar_tip: ColorRect
var _bar_pct: Label
var _speed_label: Label
var _btn_primary: Button
var _btn_secondary: Button

var _dl: HTTPRequest
var _dl_url := ""
var _dl_part := ""       # user:// path of the .part file being built
var _dl_seg := ""        # resume segment file (Range response body)
var _dl_expected := 0    # manifest size, 0 = unknown
var _dl_sha := ""
var _dl_existing := 0    # bytes already in .part when this attempt started
var _dl_speed := 0.0
var _dl_last_bytes := 0
var _dl_last_time := 0.0
var _cancel_requested := false
# Progress display state (Omer feedback 12 Dec: download chalti thi lekin
# kitni ho gayi nazar nahi aata tha). Fixes: percent 1-decimal + huge,
# MB 2-decimal, speed KB/s jab slow ho, ETA mm:ss, animated shine taake
# slow link par bhi movement nazar aye, aur file-size fallback polling
# (HTTPRequest counter kabhi stall ho to disk par likhe bytes ground truth).
var _dl_got := 0               # best-known downloaded bytes (incl. resumed)
var _dl_total := 0             # best-known total bytes, 0 = unknown yet
var _dl_started_at := 0.0
var _dl_file_check_at := 0.0
var _dl_text_at := 0.0
var _display_fraction := 0.0   # smoothed bar fill, har frame lerp
var _shine_t := 0.0
var _logged_pct_step := -1

# Child AX background-download state.
var _pill: PanelContainer
var _pill_label: Label
var _pill_fill: ColorRect
var _pill_bar_bg: Panel
var _retry_attempt := 0
var _retry_at := 0.0           # ticks-sec when the next auto-retry fires
var _retry_reason := ""
var _sha_retries := 0          # fresh re-downloads after SHA/size corruption
var _attempt_start_bytes := 0  # .part size when this attempt began
var _stall_last_bytes := 0
var _stall_last_at := 0.0
var _abort_reason := ""        # "" | "stall" (user cancel uses its own flag)
var _countdown_left := 0.0
var _count_label: Label
var _restart_postponed := false  # player tapped Later on the countdown
var _poll_at := 0.0              # restart_wait match poll throttle


func _ready() -> void:
	# Hamesha sab se oopar (lobby/bag/HUD kuch bhi ho, download UI kabhi
	# neeche na chhupe) aur pause se azad, taake polling/animation kabhi
	# freeze na ho.
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	if DisplayServer.get_name() == "headless" and not test_mode:
		return
	# Child AX: adhoora consented download hai to manifest check se pehle
	# wahi khud resume karo -- player pehle hi haan keh chuka hai, dobara
	# popup/tap nahi. Pending invalid/stale ho to normal manifest check.
	if _resume_pending():
		return
	_http = HTTPRequest.new()
	_http.timeout = 15.0
	add_child(_http)
	_http.request_completed.connect(_on_version_response)
	state = "checking"
	if _http.request(version_url) != OK:
		state = "idle"
		print("[UPDATE] check request failed to start")


# ------------------------------------------------------- pending (AX)

## Descriptor of the in-flight consented download, so a killed app /
## dead network / phone restart resumes by itself on next launch.
## Atomic tmp+rename like active.json; cleared on verified finish and
## on explicit user Cancel (never on failure -- failure must resume).
func _save_pending() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(Cfg.UPDATES_DIR))
	var pending := {
		"kind": _kind,
		"remote": _remote,
		"useDelta": _use_delta,
		"haveContent": _have_content,
		"apkVersionCode": Cfg.BAKED_VERSION_CODE,
		"savedAt": Time.get_datetime_string_from_system(),
	}
	var tmp := Cfg.PENDING_JSON + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		print("[UPDATE] could not write pending.json (resume-after-kill off)")
		return
	f.store_string(JSON.stringify(pending))
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Cfg.PENDING_JSON))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(Cfg.PENDING_JSON))


func _clear_pending() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Cfg.PENDING_JSON))


## True if a valid pending download was resumed. Every field is
## re-validated with the same rules as a fresh manifest (URL prefix,
## size caps, SHA hex, minApk, delta eligibility) -- pending.json is
## on-device data, never trusted blindly. Stale/invalid = cleared and
## the normal manifest check runs instead.
func _resume_pending() -> bool:
	if not FileAccess.file_exists(Cfg.PENDING_JSON):
		return false
	var f := FileAccess.open(Cfg.PENDING_JSON, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text()) if f else null
	if f:
		f.close()
	if not data is Dictionary \
			or int(data.get("apkVersionCode", -1)) != Cfg.BAKED_VERSION_CODE \
			or not data.get("remote") is Dictionary:
		print("[UPDATE] pending.json invalid/stale, discarding")
		_clear_pending()
		return false
	_remote = data["remote"]
	if not _validate_remote(_remote):
		print("[UPDATE] pending download no longer valid (already ",
			"installed or rules changed), discarding")
		_clear_pending()
		_remote = {}
		return false
	print("[UPDATE] auto-resuming pending ", _kind, " download (no tap needed)")
	_start_download()
	return true


# ---------------------------------------------------------------- manifest

func _url_allowed(url: String) -> bool:
	if url.begins_with(Cfg.ALLOWED_DOWNLOAD_PREFIX):
		return true
	return test_mode and url.begins_with("http://127.0.0.1")


## Delta is taken only when it is provably applicable: exact base
## version match, same URL/size/SHA rules as the full pack, smaller
## than the full pack, and a base to overlay -- either the APK-baked
## content or a verified active.json chain ending at have_content.
func _delta_eligible(data: Dictionary, have_content: int,
		full_size: int) -> bool:
	if int(data.get("contentDeltaFrom", -1)) != have_content:
		return false
	var d_url := String(data.get("contentDeltaUrl", ""))
	var d_size := int(data.get("contentDeltaSize", 0))
	var d_sha := String(data.get("contentDeltaSha256", "")).to_lower()
	if not _url_allowed(d_url) or d_size <= 0 \
			or d_size > Cfg.MAX_CONTENT_BYTES or d_size >= full_size \
			or not Cfg.is_hex_sha256(d_sha):
		return false
	if have_content == Cfg.BAKED_CONTENT_VERSION:
		return true  # delta overlays the baked content directly
	return not _active_chain(have_content).is_empty()


## The pack chain recorded in active.json, if it really ends at
## have_content for this APK; [] otherwise (delta then refused and
## the full pack is used -- never overlay onto an unknown base).
func _active_chain(have_content: int) -> Array:
	var active := Cfg.read_active()
	if int(active.get("apkVersionCode", -1)) != Cfg.BAKED_VERSION_CODE \
			or int(active.get("contentVersion", 0)) != have_content:
		return []
	var packs = active.get("packs", [])
	if packs is Array and not packs.is_empty():
		var out: Array = []
		for pk in packs:
			if not pk is Dictionary:
				return []
			out.append({"pckFile": String(pk.get("pckFile", "")),
				"sha256": String(pk.get("sha256", "")).to_lower(),
				"version": int(pk.get("version", 0))})
		return out
	var file_name := String(active.get("pckFile", ""))
	var sha := String(active.get("sha256", "")).to_lower()
	if file_name.is_empty() or not Cfg.is_hex_sha256(sha):
		return []
	return [{"pckFile": file_name, "sha256": sha,
		"version": have_content}]


func _on_version_response(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		print("[UPDATE] version.json result=", result, " HTTP ", code)
		state = "idle"
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary:
		state = "idle"
		return
	_remote = data
	var have_content := Cfg.effective_content_version()
	print("[UPDATE] apk v", Cfg.BAKED_VERSION_NAME, " (", Cfg.BAKED_VERSION_CODE,
		") content v", have_content, " | remote apk ",
		int(data.get("versionCode", 0)), " content v",
		int(data.get("contentVersion", 0)),
		" requiresApk=", bool(data.get("requiresApkUpdate", false)))
	if _validate_remote(data):
		_show_offer()
		return
	state = "idle"
	print("[UPDATE] up to date / nothing valid on offer")


## Decide kind + delta from a manifest-shaped dictionary, applying ALL
## safety rules (allowed URL prefix, size caps, SHA hex, minApk, delta
## exact-base). Used for the fresh manifest AND for pending.json
## re-validation on auto-resume. Sets _kind/_have_content/_use_delta.
func _validate_remote(data: Dictionary) -> bool:
	var remote_code := int(data.get("versionCode", 0))
	var content_version := int(data.get("contentVersion", 0))
	var have_content := Cfg.effective_content_version()
	# Native change (engine/plugin/permission): APK install is unavoidable.
	if bool(data.get("requiresApkUpdate", false)) \
			and remote_code > Cfg.BAKED_VERSION_CODE \
			and _url_allowed(String(data.get("apkUrl", ""))):
		_kind = "apk"
		_use_delta = false
		return true
	# Normal path: content pack, no reinstall.
	var pck_url := String(data.get("contentPckUrl", ""))
	var pck_size := int(data.get("contentSize", 0))
	var pck_sha := String(data.get("contentSha256", "")).to_lower()
	if content_version > have_content and _url_allowed(pck_url) \
			and Cfg.BAKED_VERSION_CODE >= int(data.get("minApkVersionCode", 0)) \
			and pck_size > 0 and pck_size <= Cfg.MAX_CONTENT_BYTES \
			and Cfg.is_hex_sha256(pck_sha):
		_kind = "content"
		_have_content = have_content
		_use_delta = _delta_eligible(data, have_content, pck_size)
		if _use_delta:
			print("[UPDATE] delta pack eligible: v", have_content,
				" -> v", content_version, " (",
				int(data.get("contentDeltaSize", 0)), " of ",
				pck_size, " bytes)")
		return true
	if content_version > have_content:
		print("[UPDATE] content v", content_version,
			" offered but refused (url/size/sha/minApk check failed)")
	# Old-style manifest: only an APK on offer.
	if remote_code > Cfg.BAKED_VERSION_CODE \
			and _url_allowed(String(data.get("apkUrl", ""))):
		_kind = "apk"
		_use_delta = false
		return true
	return false


# --------------------------------------------------------------------- UI

func _style(bg: Color, border: Color, radius: int = 12, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 22
	sb.content_margin_bottom = 22
	return sb


func _button(text: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(230, 60)
	b.add_theme_font_size_override("font_size", 23)
	if primary:
		b.add_theme_stylebox_override("normal", _style(ORANGE, ORANGE, 10, 0))
		b.add_theme_stylebox_override("hover", _style(Color(1.0, 0.62, 0.22), ORANGE, 10, 0))
		b.add_theme_stylebox_override("pressed", _style(Color(0.85, 0.45, 0.10), ORANGE, 10, 0))
		b.add_theme_color_override("font_color", Color(0.08, 0.05, 0.02))
	else:
		b.add_theme_stylebox_override("normal", _style(Color(0, 0, 0, 0), Color(0.45, 0.50, 0.58), 10, 2))
		b.add_theme_stylebox_override("hover", _style(Color(1, 1, 1, 0.08), Color(0.6, 0.65, 0.72), 10, 2))
		b.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97))
	return b


func _build_overlay() -> VBoxContainer:
	_close_overlay()
	_overlay = ColorRect.new()
	_overlay.color = Color(0.015, 0.025, 0.045, 0.93)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	_card = PanelContainer.new()
	# Phone aspect (expand) par bhi card bara aur centered rahe.
	var vp := get_viewport().get_visible_rect().size
	var card_w := clampf(vp.x - 96.0, 760.0, 1120.0)
	var card_h := clampf(vp.y - 72.0, 470.0, 580.0)
	_card.anchor_left = 0.5
	_card.anchor_top = 0.5
	_card.anchor_right = 0.5
	_card.anchor_bottom = 0.5
	_card.offset_left = -card_w * 0.5
	_card.offset_right = card_w * 0.5
	_card.offset_top = -card_h * 0.5
	_card.offset_bottom = card_h * 0.5
	_card.add_theme_stylebox_override("panel", _style(PANEL_BG, ORANGE, 16, 2))
	_overlay.add_child(_card)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	_card.add_child(vb)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 38)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_title)
	_notes = Label.new()
	_notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notes.add_theme_font_size_override("font_size", 22)
	_notes.add_theme_color_override("font_color", TEXT_DIM)
	vb.add_child(_notes)
	return vb


func _add_bar(vb: VBoxContainer) -> void:
	# PUBG-style: bara percent oopar-right, mota animated bar full width,
	# neeche MB/total bara, phir speed + ETA alag line. Slow link par bhi
	# 0.1% aur 0.01 MB ki tabdeeli + shine sweep se movement wazeh nazar aye.
	var pct_row := HBoxContainer.new()
	vb.add_child(pct_row)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pct_row.add_child(spacer)
	_bar_pct = Label.new()
	_bar_pct.text = "0.0%"
	_bar_pct.add_theme_font_size_override("font_size", 76)
	_bar_pct.add_theme_color_override("font_color", ORANGE)
	pct_row.add_child(_bar_pct)
	_bar_bg = Panel.new()
	_bar_bg.custom_minimum_size = Vector2(0, 48)
	_bar_bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar_bg.clip_contents = true
	_bar_bg.add_theme_stylebox_override("panel",
		_style(Color(0.10, 0.13, 0.18), Color(0.45, 0.52, 0.62), 8, 2))
	vb.add_child(_bar_bg)
	_bar_fill = ColorRect.new()
	_bar_fill.color = ORANGE
	_bar_fill.position = Vector2(3, 3)
	_bar_fill.size = Vector2(0, 42)
	_bar_bg.add_child(_bar_fill)
	# Sweeping shine: download zinda hai, ye har frame move karta hai —
	# bytes slow hon tab bhi bar frozen nahi lagta.
	_bar_shine = ColorRect.new()
	_bar_shine.color = Color(1, 1, 1, 0.35)
	_bar_shine.position = Vector2(-90, 3)
	_bar_shine.size = Vector2(80, 42)
	_bar_bg.add_child(_bar_shine)
	_bar_tip = ColorRect.new()
	_bar_tip.color = Color(1.0, 0.85, 0.55)
	_bar_tip.position = Vector2(3, 3)
	_bar_tip.size = Vector2(0, 42)
	_bar_bg.add_child(_bar_tip)
	_status = Label.new()
	_status.text = "Connecting…"
	_status.add_theme_font_size_override("font_size", 30)
	_status.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	vb.add_child(_status)
	_speed_label = Label.new()
	_speed_label.text = ""
	_speed_label.add_theme_font_size_override("font_size", 25)
	_speed_label.add_theme_color_override("font_color", TEXT_DIM)
	vb.add_child(_speed_label)


func _add_buttons(vb: VBoxContainer, primary_text: String, secondary_text: String) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	vb.add_child(row)
	_btn_secondary = _button(secondary_text, false)
	_btn_secondary.name = "BtnSecondary"
	row.add_child(_btn_secondary)
	_btn_primary = _button(primary_text, true)
	_btn_primary.name = "BtnPrimary"
	row.add_child(_btn_primary)


func _close_overlay() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	_card = null
	_bar_bg = null
	_bar_fill = null
	_bar_shine = null
	_bar_tip = null
	_bar_pct = null
	_status = null
	_speed_label = null
	_count_label = null


func _show_offer() -> void:
	state = "offered"
	var vb := _build_overlay()
	if _kind == "content":
		_title.text = "UPDATE AVAILABLE"
		var notes := String(_remote.get("contentNotes", _remote.get("notes", "")))
		_notes.text = "New content v%d  •  %s\n%s\nBackground mein download hoga — khelte raho, reinstall nahi chahiye. Complete honay par game khud restart ho jayegi." % [
			int(_remote.get("contentVersion", 0)),
			_fmt_mb(int(_remote.get("contentDeltaSize", 0)) if _use_delta
				else int(_remote.get("contentSize", 0))), notes]
	else:
		_title.text = "UPDATE AVAILABLE — v" + String(_remote.get("versionName", ""))
		_notes.text = "%s\nThis update changes the app itself (system/native), so Android will ask to install it once. Normal updates after this download inside the game." % \
			String(_remote.get("notes", ""))
	_add_buttons(vb, "Download", "Later")
	_btn_secondary.visible = not bool(_remote.get("contentMandatory", false))
	_btn_secondary.pressed.connect(func():
		_close_overlay()
		state = "idle")
	_btn_primary.pressed.connect(_start_download)


## Child AX: the big card is now OPTIONAL detail (pill tap). Download
## itself runs behind the game; Play minimises back to the pill.
func _show_download_ui() -> void:
	_hide_pill()
	var vb := _build_overlay()
	_title.text = "DOWNLOADING UPDATE"
	if _kind == "content":
		_notes.text = "content_v%d%s.pck  •  Content v%d  •  %s\nBackground mein download ho raha hai — khel sakte ho." % [
			int(_remote.get("contentVersion", 0)),
			"_delta" if _use_delta else "",
			int(_remote.get("contentVersion", 0)),
			_fmt_mb(_dl_expected)]
	else:
		_notes.text = "TDM-Arena.apk  •  v%s  •  %s\nBackground mein download ho raha hai — khel sakte ho." % [
			String(_remote.get("versionName", "")), _fmt_mb(_dl_expected)]
	_add_bar(vb)
	_add_buttons(vb, "Play", "Cancel")
	_btn_secondary.pressed.connect(_on_download_secondary)
	_btn_primary.pressed.connect(_on_download_primary)
	_set_progress(_dl_got, _dl_total if _dl_total > 0 else _dl_expected)
	if state == "retry_wait":
		_status.text = "Connection ruk gaya — khud dobara try hoga…"
		_speed_label.text = _retry_reason
	elif state == "cancelled":
		_status.text = "Download paused at %s." % _fmt_mb(_dl_got)
		_btn_primary.text = "Download"
		_btn_secondary.text = "Close"
	elif state == "failed":
		_status.text = "Download failed — %s" % _retry_reason
		_btn_primary.text = "Download"
		_btn_secondary.text = "Close"


func _on_download_primary() -> void:
	if state in ["downloading", "retry_wait", "verifying"]:
		# Play: screen azad, download background mein chalta rahega.
		_close_overlay()
		_show_pill()
	else:
		_start_download()


# ------------------------------------------------------------ pill (AX)

## Chhota background indicator: top-centre, compass (0-44px) ke neeche.
## Sirf % + speed + patli bar; poora pill tap target hai (bara card).
func _show_pill() -> void:
	if _pill and is_instance_valid(_pill):
		_pill.visible = true
		_refresh_pill()
		return
	_pill = PanelContainer.new()
	_pill.name = "UpdatePill"
	_pill.anchor_left = 0.5
	_pill.anchor_right = 0.5
	_pill.offset_left = -200
	_pill.offset_right = 200
	_pill.offset_top = 52
	_pill.offset_bottom = 108
	var sb := _style(Color(0.05, 0.07, 0.10, 0.88), ORANGE, 12, 2)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_pill.add_theme_stylebox_override("panel", sb)
	add_child(_pill)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill.add_child(vb)
	_pill_label = Label.new()
	_pill_label.name = "PillLabel"
	_pill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pill_label.add_theme_font_size_override("font_size", 21)
	_pill_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	_pill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_pill_label)
	_pill_bar_bg = Panel.new()
	_pill_bar_bg.custom_minimum_size = Vector2(0, 8)
	_pill_bar_bg.clip_contents = true
	_pill_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill_bar_bg.add_theme_stylebox_override("panel",
		_style(Color(0.10, 0.13, 0.18), Color(0, 0, 0, 0), 4, 0))
	vb.add_child(_pill_bar_bg)
	_pill_fill = ColorRect.new()
	_pill_fill.color = ORANGE
	_pill_fill.position = Vector2(0, 0)
	_pill_fill.size = Vector2(0, 8)
	_pill_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill_bar_bg.add_child(_pill_fill)
	var tap := Button.new()
	tap.name = "PillTap"
	tap.set_anchors_preset(Control.PRESET_FULL_RECT)
	tap.flat = true
	tap.focus_mode = Control.FOCUS_NONE
	tap.pressed.connect(_on_pill_tap)
	_pill.add_child(tap)
	_refresh_pill()


func _hide_pill() -> void:
	if _pill and is_instance_valid(_pill):
		_pill.visible = false


func _on_pill_tap() -> void:
	if state == "restart_wait":
		_show_restart_wait_card()
	elif state in ["downloading", "retry_wait", "verifying", "failed", "cancelled"]:
		_show_download_ui()


func _refresh_pill() -> void:
	if _pill == null or not is_instance_valid(_pill) or not _pill.visible:
		return
	if _pill_bar_bg and is_instance_valid(_pill_bar_bg):
		_pill_fill.size = Vector2(
			maxf(_pill_bar_bg.size.x, 0.0) * download_fraction, 8)
	match state:
		"downloading":
			_pill_label.text = "UPDATE %.1f%%  •  %s" % [
				download_fraction * 100.0,
				_fmt_speed(_dl_speed) if _dl_speed > 512.0 else "connecting…"]
		"retry_wait":
			var left := maxi(int(ceil(_retry_at
				- Time.get_ticks_msec() / 1000.0)), 0)
			_pill_label.text = "UPDATE %.1f%%  •  reconnecting %ds…" % [
				download_fraction * 100.0, left]
		"verifying":
			_pill_label.text = "UPDATE 100%  •  verifying…"
		"restart_wait":
			_pill_label.text = "UPDATE READY  •  match ke baad restart"
		"failed":
			_pill_label.text = "UPDATE FAILED  •  tap"
		_:
			_pill_label.text = "UPDATE %.1f%%" % (download_fraction * 100.0)


# ------------------------------------------------- restart countdown (AX)

## Match chal raha hai? Main (parent) ka _match node + match_over flag.
## Gameplay files chhue baghair sirf parhna hai.
func _in_match() -> bool:
	if test_force_match:
		return test_in_match
	var p := get_parent()
	if p and "_match" in p:
		var m = p.get("_match")
		if m != null and is_instance_valid(m):
			return not ("match_over" in m and bool(m.get("match_over")))
	return false


## Verified download ke baad: lobby mein foran countdown, match mein
## pehle pill par hold -- countdown match khatam/lobby par khud aayega.
func _begin_restart_flow() -> void:
	_close_overlay()
	if _in_match():
		state = "restart_wait"
		_restart_postponed = false
		download_fraction = 1.0
		_show_pill()
		print("[UPDATE] update ready, match chal raha hai -- ",
			"countdown match ke baad")
	else:
		_show_countdown()


func _show_restart_wait_card() -> void:
	_hide_pill()
	var vb := _build_overlay()
	_title.text = "UPDATE READY"
	_notes.text = "Content v%d downloaded and verified.\nMatch khatam hotay hi game khud restart ho jayegi. Abhi restart karna hai to Restart Now dabao." % \
		int(_remote.get("contentVersion", 0))
	_add_buttons(vb, "Restart Now",
		"After Match" if _in_match() else "Later")
	_btn_secondary.pressed.connect(func():
		_close_overlay()
		if not _in_match():
			_restart_postponed = true
		_show_pill())
	_btn_primary.pressed.connect(_do_restart)


func _show_countdown() -> void:
	state = "restart"
	_hide_pill()
	_countdown_left = countdown_seconds
	var vb := _build_overlay()
	_title.text = "UPDATE READY"
	_notes.text = "Content v%d downloaded and verified.\nGame restart honay lagi hai — updated version khulay ga. Agar game band ho jaye to dobara kholo, update lag chuka hoga." % \
		int(_remote.get("contentVersion", 0))
	_count_label = Label.new()
	_count_label.name = "CountdownLabel"
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count_label.add_theme_font_size_override("font_size", 130)
	_count_label.add_theme_color_override("font_color", ORANGE)
	vb.add_child(_count_label)
	_add_buttons(vb, "Restart Now", "Later")
	_btn_secondary.pressed.connect(func():
		# Later = abhi nahi; pill reh jayega, match khel kar lobby aane
		# par countdown dobara khud aayega (postponed flag match mein
		# reset hota hai, _process dekho).
		_close_overlay()
		state = "restart_wait"
		_restart_postponed = true
		download_fraction = 1.0
		_show_pill())
	_btn_primary.pressed.connect(_do_restart)
	_refresh_countdown()


func _refresh_countdown() -> void:
	if _count_label and is_instance_valid(_count_label):
		_count_label.text = str(maxi(int(ceil(_countdown_left)), 0))


## Asal restart. Desktop: set_restart_on_exit proven. Android Godot
## 4.3: set_restart_on_exit desktop-only hai (docs) aur
## JavaClassWrapper/AndroidRuntime 4.4+ mein aaye -- 4.3 APK par ye
## sirf band karega, dobara kholne par content_boot naya pack mount
## karega. Future engine (4.4+) par AlarmManager se khud relaunch
## schedule karke band hoga. Dono surat mein active.json pehle se
## verified pack par hai, update kabhi zaya nahi hota.
func _do_restart() -> void:
	if restart_attempted:
		return
	restart_attempted = true
	print("[UPDATE] restarting now (platform=", OS.get_name(), ")")
	if restart_hook.is_valid():
		restart_hook.call()
		return
	_try_android_relaunch()
	OS.set_restart_on_exit(true, OS.get_cmdline_user_args())
	get_tree().quit()


## 4.4+ only, fully guarded dynamic calls (4.3 parser/runtime ko ye
## singletons milte hi nahi, function khamoshi se false deta hai).
## UNTESTED on device -- engine upgrade wale APK par pehli dafa
## phone par confirm karna hai. AlarmManager.set() inexact hai
## (exact-alarm permission manifest mein nahi), relaunch kuch
## seconds late ho sakta hai; ye hadd doc mein likhi hai.
func _try_android_relaunch() -> bool:
	if OS.get_name() != "Android":
		return false
	if not Engine.has_singleton("AndroidRuntime") \
			or not Engine.has_singleton("JavaClassWrapper"):
		print("[UPDATE] Android auto-relaunch unavailable on this ",
			"engine (Godot 4.3: no JavaClassWrapper) -- game band ",
			"hogi, dobara kholne par update laga milega")
		return false
	var runtime = Engine.get_singleton("AndroidRuntime")
	var jcw = Engine.get_singleton("JavaClassWrapper")
	var activity = runtime.call("getActivity")
	if activity == null:
		return false
	var pkg = activity.call("getPackageName")
	var pm = activity.call("getPackageManager")
	var intent = pm.call("getLaunchIntentForPackage", pkg)
	if intent == null:
		return false
	# FLAG_ACTIVITY_NEW_TASK | CLEAR_TASK | CLEAR_TOP
	intent.call("addFlags", 0x10000000 | 0x00008000 | 0x04000000)
	var pending_cls = jcw.call("wrap", "android.app.PendingIntent")
	# FLAG_UPDATE_CURRENT | FLAG_IMMUTABLE
	var pi = pending_cls.call("getActivity", activity, 0, intent,
		0x08000000 | 0x04000000)
	var alarm = activity.call("getSystemService", "alarm")
	var clock_cls = jcw.call("wrap", "android.os.SystemClock")
	var trigger := int(clock_cls.call("elapsedRealtime")) + 800
	alarm.call("set", 2, trigger, pi)  # ELAPSED_REALTIME_WAKEUP
	if jcw.call("get_exception") != null:
		print("[UPDATE] Android relaunch scheduling threw, ",
			"falling back to close-only")
		return false
	print("[UPDATE] Android relaunch scheduled via AlarmManager")
	return true


# --------------------------------------------------------------- download

func _fmt_mb(bytes: int) -> String:
	return "%.1f MB" % (bytes / 1048576.0)


func _file_size(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var f := FileAccess.open(path, FileAccess.READ)
	var n := f.get_length() if f else 0
	if f:
		f.close()
	return n


## Consent point (Download tap, ya pending auto-resume, ya failed card
## se manual Download): descriptor pending.json mein save karo, pill
## dikhao, screen azad chhoro, attempt shuru karo. Bara card sirf
## pill tap par khulta hai.
func _start_download() -> void:
	if state in ["downloading", "retry_wait", "verifying"]:
		_close_overlay()
		_show_pill()
		return
	_retry_attempt = 0
	_sha_retries = 0
	_save_pending()
	_close_overlay()
	_show_pill()
	_begin_attempt()


## Ek network attempt. Failure par _schedule_retry khud dobara bulata
## hai (.part se Range resume); user ko kuch nahi karna.
func _begin_attempt() -> void:
	if _dl and is_instance_valid(_dl):
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Cfg.UPDATES_DIR))
	if _kind == "content" and _use_delta:
		_dl_url = String(_remote.get("contentDeltaUrl", ""))
		_dl_expected = int(_remote.get("contentDeltaSize", 0))
		_dl_sha = String(_remote.get("contentDeltaSha256", "")).to_lower()
		_dl_part = "%s/content_v%d_delta.pck.part" % [Cfg.UPDATES_DIR, int(_remote.get("contentVersion", 0))]
	elif _kind == "content":
		_dl_url = String(_remote.get("contentPckUrl", ""))
		_dl_expected = int(_remote.get("contentSize", 0))
		_dl_sha = String(_remote.get("contentSha256", "")).to_lower()
		_dl_part = "%s/content_v%d.pck.part" % [Cfg.UPDATES_DIR, int(_remote.get("contentVersion", 0))]
	else:
		_dl_url = String(_remote.get("apkUrl", ""))
		_dl_expected = int(_remote.get("apkSize", 0))
		_dl_sha = String(_remote.get("apkSha256", "")).to_lower()
		_dl_part = "user://tdm-arena-update.apk.part"
	_dl_seg = _dl_part + ".seg"
	_dl_existing = _file_size(_dl_part)
	if _dl_expected > 0 and _dl_existing > _dl_expected:
		_dl_existing = 0
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_part))
	_cancel_requested = false
	_abort_reason = ""
	_dl_speed = 0.0
	_dl_last_bytes = _dl_existing
	_dl_last_time = Time.get_ticks_msec() / 1000.0
	_dl_got = _dl_existing
	_dl_total = _dl_expected
	_dl_started_at = _dl_last_time
	_dl_file_check_at = 0.0
	_dl_text_at = 0.0
	_attempt_start_bytes = _dl_existing
	_stall_last_bytes = _dl_existing
	_stall_last_at = _dl_last_time
	_display_fraction = clampf(float(_dl_existing) / float(_dl_expected), 0.0, 1.0) \
		if _dl_expected > 0 else 0.0
	download_fraction = _display_fraction
	_logged_pct_step = -1
	state = "downloading"
	_refresh_pill()
	# App kill download complete honay ke baad / verify se pehle hua tha:
	# .part poora hai, network dobara nahi -- seedha verify.
	if _dl_expected > 0 and _dl_existing == _dl_expected:
		print("[UPDATE] .part already complete (", _dl_existing,
			" bytes), verifying without network")
		_on_download_done(HTTPRequest.RESULT_SUCCESS, 206,
			PackedStringArray(), PackedByteArray())
		return
	_dl = HTTPRequest.new()
	_dl.timeout = 30.0
	_dl.use_threads = true
	# Chhota chunk: slow link par bhi downloaded-bytes counter aur disk
	# file jaldi jaldi badlein, progress har 0.1s mein fresh mile.
	_dl.download_chunk_size = 16384
	_dl.download_file = _dl_seg if _dl_existing > 0 else _dl_part
	add_child(_dl)
	_dl.request_completed.connect(_on_download_done)
	var headers := PackedStringArray()
	if _dl_existing > 0:
		headers.append("Range: bytes=%d-" % _dl_existing)
		print("[UPDATE] resuming at ", _dl_existing, " bytes")
	var err := _dl.request(_dl_url, headers)
	if err != OK:
		if _dl and is_instance_valid(_dl):
			_dl.queue_free()
		_dl = null
		_schedule_retry("request error %d" % err)


func _on_download_secondary() -> void:
	if state in ["downloading", "retry_wait"]:
		_cancel_download()
	else:
		_close_overlay()
		_hide_pill()
		state = "idle"


## Sirf player ka explicit Cancel download rokta hai: pending saaf
## (agle launch par khud resume NAHI hoga), .part rakha rehta hai
## taake dobara Download wahi se resume kare.
func _cancel_download() -> void:
	_clear_pending()
	if state == "retry_wait":
		state = "cancelled"
		_hide_pill()
		_show_download_ui()
		return
	if state != "downloading" or _dl == null:
		return
	# HTTPRequest.cancel_request() does NOT emit request_completed in
	# Godot 4.3, so finalize the cancel ourselves: free the request (its
	# partial download_file stays on disk) and merge any resume segment.
	# The playable active pack is untouched either way.
	_cancel_requested = true
	_dl.cancel_request()
	_dl.queue_free()
	_dl = null
	_on_download_done(-1, 0, PackedStringArray(), PackedByteArray())  # -1 = canceled


## Stall watchdog ka abort: user cancel NAHI -- pending rehta hai aur
## backoff ke baad .part se khud resume hota hai.
func _abort_attempt(reason: String) -> void:
	if state != "downloading" or _dl == null:
		return
	_abort_reason = reason
	_dl.cancel_request()
	_dl.queue_free()
	_dl = null
	_on_download_done(-2, 0, PackedStringArray(), PackedByteArray())


## Child AX auto-retry: exponential backoff, cap ke saath, hamesha
## khud. Progress hua ho (256KB+) to backoff reset -- link zinda hai,
## sirf jhatka laga tha.
func _schedule_retry(why: String) -> void:
	if _dl_got - _attempt_start_bytes > 262144:
		_retry_attempt = 0
	_retry_attempt += 1
	var delay := minf(retry_base_s * pow(2.0, float(_retry_attempt - 1)),
		retry_cap_s)
	_retry_reason = why
	_retry_at = Time.get_ticks_msec() / 1000.0 + delay
	state = "retry_wait"
	_dl_speed = 0.0
	print("[UPDATE] auto-retry #", _retry_attempt, " in ",
		"%.0f" % delay, "s (", why, ") -- resume at ", _dl_got, " bytes")
	if _overlay and is_instance_valid(_overlay):
		if _status and is_instance_valid(_status):
			_status.text = "Connection ruk gaya — khud dobara try hoga…"
		if _speed_label and is_instance_valid(_speed_label):
			_speed_label.text = why
	else:
		_show_pill()
	_refresh_pill()


func _merge_segment(code: int) -> void:
	# Fold a resume segment into the .part file. 206 = server honoured the
	# Range header (segment is the tail). 200 = range ignored (segment is
	# the whole file again). On cancel we have no status code, so infer
	# from size; the final SHA-256 check catches any wrong guess.
	if _dl_existing <= 0 or not FileAccess.file_exists(_dl_seg):
		return
	var seg_size := _file_size(_dl_seg)
	var whole_file := code == 200 or (_dl_expected > 0 and seg_size > _dl_expected - _dl_existing)
	if whole_file:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_part))
		DirAccess.rename_absolute(ProjectSettings.globalize_path(_dl_seg),
			ProjectSettings.globalize_path(_dl_part))
	elif seg_size > 0:
		var src := FileAccess.open(_dl_seg, FileAccess.READ)
		var dst := FileAccess.open(_dl_part, FileAccess.READ_WRITE)
		if src and dst:
			dst.seek_end()
			while not src.eof_reached():
				var chunk := src.get_buffer(1048576)
				if chunk.size() > 0:
					dst.store_buffer(chunk)
		if src:
			src.close()
		if dst:
			dst.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_seg))


func _on_download_done(result: int, code: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
	var was_cancel := _cancel_requested
	var abort := _abort_reason
	_cancel_requested = false
	_abort_reason = ""
	if _dl and is_instance_valid(_dl):
		_dl.queue_free()
	_dl = null
	_merge_segment(code)
	var got := _file_size(_dl_part)
	_dl_got = got
	print("[UPDATE] download result=", result, " HTTP ", code, " bytes=", got,
		" expected=", _dl_expected, " cancel=", was_cancel,
		" abort=", abort)
	if was_cancel:
		state = "cancelled"
		_hide_pill()
		_show_download_ui()
		return
	if abort != "":
		_schedule_retry("connection stalled")
		return
	# Range ka jawab 416: .part pehle hi poora hai to verify, warna
	# part kharab hai -- phenk kar fresh, khud.
	if code == 416:
		if _dl_expected > 0 and got == _dl_expected:
			_verify_and_finish(got)
		else:
			_discard_and_redownload("range rejected (HTTP 416)")
		return
	if result != HTTPRequest.RESULT_SUCCESS or (code != 200 and code != 206):
		# Network drop / timeout / 5xx / redirect expiry: .part rakho,
		# backoff se khud resume. Player ko Retry nahi dabana.
		_schedule_retry("connection error (HTTP %d)" % code)
		return
	var cap := Cfg.MAX_CONTENT_BYTES if _kind == "content" else Cfg.MAX_APK_BYTES
	if got <= 0 or got > cap or (_dl_expected > 0 and got > _dl_expected):
		_discard_and_redownload("downloaded size %d out of bounds" % got)
		return
	if _dl_expected > 0 and got < _dl_expected:
		# Server ne aadha bhej kar band kar diya: resume khud hoga.
		_schedule_retry("connection closed early (%d/%d)" % [got, _dl_expected])
		return
	_verify_and_finish(got)


func _verify_and_finish(got: int) -> void:
	if _kind == "content" or Cfg.is_hex_sha256(_dl_sha):
		state = "verifying"
		_set_progress(got, got)
		_refresh_pill()
		if _status and is_instance_valid(_status):
			_status.text = "Download complete — verifying…"
		if Cfg.sha256_of_file(_dl_part) != _dl_sha:
			# Corrupt or tampered: throw the file away, never mount it,
			# aur fresh download khud shuru karo (limited dafa).
			_discard_and_redownload(
				"verification failed (SHA-256 mismatch)")
			return
	if _kind == "content":
		_finish_content_install(got)
	else:
		_finish_apk_install(got)


## Kharab bytes (SHA/size/range): .part phenko, shuru se khud download.
## 2 fresh koshishon ke baad ruk jao -- manifest ka SHA hi galat ho to
## hamesha retry karna bekaar hai; pending saaf taake agla launch
## fresh manifest se dobara offer kare.
func _discard_and_redownload(why: String) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_part))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_dl_seg))
	_dl_got = 0
	_dl_existing = 0
	download_fraction = 0.0
	_sha_retries += 1
	if _sha_retries > 2:
		_clear_pending()
		_download_failed(why + " — file discarded")
		return
	print("[UPDATE] ", why, " -- fresh re-download #", _sha_retries)
	_schedule_retry(why)


## Terminal failure (sirf SHA bar bar galat / save error). Network
## failures yahan kabhi nahi aate -- woh _schedule_retry se khud
## resume hote hain. Card khula ho to wahi dikhao, warna pill.
func _download_failed(why: String) -> void:
	print("[UPDATE] download failed: ", why)
	state = "failed"
	_retry_reason = why
	if _dl and is_instance_valid(_dl):
		_dl.queue_free()
	_dl = null
	if _overlay and is_instance_valid(_overlay):
		_show_download_ui()
	else:
		_show_pill()


func _finish_content_install(size: int) -> void:
	var version := int(_remote.get("contentVersion", 0))
	var file_name := ("content_v%d_delta.pck" % version) if _use_delta \
		else ("content_v%d.pck" % version)
	var dest := Cfg.UPDATES_DIR + "/" + file_name
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dest))
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(_dl_part),
		ProjectSettings.globalize_path(dest))
	if err != OK:
		_download_failed("could not save update pack (error %d)" % err)
		return
	# Switch the active pack only now, after verification. Write via temp +
	# rename so a crash mid-write cannot leave a half-written active.json.
	# Pack chain for content_boot: full pack = one link; delta = the
	# previous chain (or baked content, no link) + this delta. If the
	# previous chain vanished since the offer, refuse the switch --
	# the verified delta file stays on disk but active.json keeps
	# pointing at the playable old content.
	var chain: Array = []
	if _use_delta and _have_content > Cfg.BAKED_CONTENT_VERSION:
		chain = _active_chain(_have_content)
		if chain.is_empty():
			_download_failed("base content chain missing — reopen the game and retry")
			return
	chain.append({"pckFile": file_name, "sha256": _dl_sha,
		"version": version})
	var active := {
		"contentVersion": version,
		"pckFile": file_name,
		"sha256": _dl_sha,
		"size": size,
		"packs": chain,
		"apkVersionCode": Cfg.BAKED_VERSION_CODE,
		"installedAt": Time.get_datetime_string_from_system(),
	}
	var tmp := Cfg.ACTIVE_JSON + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		_download_failed("could not write update record")
		return
	f.store_string(JSON.stringify(active))
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Cfg.ACTIVE_JSON))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(Cfg.ACTIVE_JSON))
	# Drop packs that are not part of the active chain (a delta chain
	# must KEEP its base links -- deleting the base would brick the
	# overlay back to baked content).
	var keep := {}
	for link in chain:
		keep[String(link["pckFile"])] = true
	var dir := DirAccess.open(Cfg.UPDATES_DIR)
	if dir:
		for name in dir.get_files():
			if name.begins_with("content_v") and not keep.has(name):
				dir.remove(name)
	_clear_pending()
	print("[UPDATE] content v", version, " verified + saved, restart flow")
	_begin_restart_flow()


func _finish_apk_install(size: int) -> void:
	var dest := "user://tdm-arena-update.apk"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dest))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(_dl_part),
		ProjectSettings.globalize_path(dest))
	_clear_pending()
	state = "apk_done"
	_hide_pill()
	_set_progress(size, size)
	if _status and is_instance_valid(_status):
		_status.text = "Download complete — opening installer…"
	if _btn_secondary and is_instance_valid(_btn_secondary):
		_btn_secondary.visible = false
	print("[UPDATE] opening installer, bytes=", size)
	OS.shell_open(ProjectSettings.globalize_path(dest))


func _fmt_mb2(bytes: int) -> String:
	return "%.2f MB" % (bytes / 1048576.0)


func _fmt_speed(bytes_per_sec: float) -> String:
	if bytes_per_sec >= 1048576.0:
		return "%.2f MB/s" % (bytes_per_sec / 1048576.0)
	if bytes_per_sec >= 1024.0:
		return "%.0f KB/s" % (bytes_per_sec / 1024.0)
	return "0 KB/s"


func _fmt_eta(seconds: float) -> String:
	var s := int(ceil(seconds))
	if s >= 3600:
		return "%d:%02d:%02d left" % [s / 3600, (s % 3600) / 60, s % 60]
	return "%d:%02d left" % [s / 60, s % 60]


func _set_progress(got: int, total: int) -> void:
	_dl_got = got
	_dl_total = total
	download_fraction = clampf(float(got) / float(total), 0.0, 1.0) if total > 0 else 0.0
	# Cancel/fail jaisi static halat mein bar foran sahi jagah par ho.
	_display_fraction = download_fraction
	_refresh_bar_visual(0.0)
	_refresh_progress_text()


func _refresh_bar_visual(delta: float) -> void:
	if _bar_bg == null or not is_instance_valid(_bar_bg):
		return
	# Fill target ki taraf smooth lerp (har frame) — jumpy nahi, zinda lage.
	if delta > 0.0:
		_display_fraction = lerpf(_display_fraction, download_fraction,
			clampf(delta * 7.0, 0.0, 1.0))
		if absf(_display_fraction - download_fraction) < 0.0005:
			_display_fraction = download_fraction
	var w := maxf(_bar_bg.size.x - 6.0, 0.0)
	var fill_w := w * _display_fraction
	_bar_fill.size = Vector2(fill_w, 42)
	_bar_tip.position = Vector2(3.0 + maxf(fill_w - 5.0, 0.0), 3)
	_bar_tip.size = Vector2(5.0 if fill_w > 5.0 else 0.0, 42)
	# Shine sweep fill ke andar (connecting halat mein poori track par).
	_shine_t = fmod(_shine_t + delta * 0.55, 1.25)
	var track := fill_w if fill_w > 90.0 else w
	var shine_x := 3.0 + track * (_shine_t / 1.25) - 80.0
	_bar_shine.position = Vector2(shine_x, 3)
	_bar_shine.visible = state == "downloading"


func _refresh_progress_text() -> void:
	if _bar_pct and is_instance_valid(_bar_pct):
		# 1 decimal: 85 MB pack par 0.1% = ~85 KB, slow link par bhi
		# number badalta nazar aata hai (purana integer % dair tak ruka
		# lagta tha).
		_bar_pct.text = "%.1f%%" % (download_fraction * 100.0)
	if _status == null or not is_instance_valid(_status):
		return
	if state == "downloading" and _dl_got <= _dl_existing:
		var dots := ".".repeat(1 + int(Time.get_ticks_msec() / 400) % 3)
		_status.text = "Connecting to server" + dots
		if _speed_label:
			_speed_label.text = "Download shuru ho raha hai — %s total" % _fmt_mb(_dl_total)
		return
	_status.text = "%s / %s" % [
		_fmt_mb2(_dl_got), _fmt_mb(_dl_total) if _dl_total > 0 else "? MB"]
	if _speed_label and is_instance_valid(_speed_label):
		if state != "downloading":
			_speed_label.text = ""
		elif _dl_speed > 512.0 and _dl_total > _dl_got:
			_speed_label.text = "%s  •  %s" % [
				_fmt_speed(_dl_speed),
				_fmt_eta(float(_dl_total - _dl_got) / _dl_speed)]
		elif _dl_speed > 512.0:
			_speed_label.text = _fmt_speed(_dl_speed)
		else:
			_speed_label.text = "Speed naap raha hai…"


func _process(delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	# Child AX timers: auto-retry, restart countdown, match-end poll.
	if state == "retry_wait":
		if now - _dl_text_at >= 0.25:
			_dl_text_at = now
			_refresh_pill()
		if now >= _retry_at:
			print("[UPDATE] auto-retry firing (attempt ",
				_retry_attempt, ")")
			_begin_attempt()
		return
	if state == "restart":
		if not restart_attempted:
			_countdown_left -= delta
			_refresh_countdown()
			if _countdown_left <= 0.0:
				_do_restart()
		return
	if state == "restart_wait":
		if now - _poll_at >= 0.25:
			_poll_at = now
			_refresh_pill()
			if _in_match():
				# Match shuru/khel raha hai: Later wala postponement
				# khatam, match ke baad countdown khud aayega.
				_restart_postponed = false
			elif not _restart_postponed \
					and not (_overlay and is_instance_valid(_overlay)):
				print("[UPDATE] match khatam/lobby -- countdown shuru")
				_show_countdown()
		return
	if state != "downloading" or _dl == null or not is_instance_valid(_dl):
		return
	# Do zariye, jo zyada ho wahi sach: HTTPRequest counter + disk par
	# likhi .part/.seg file. GitHub redirect / Android par counter stall
	# ho jaye to bhi file size progress dikhata rahega.
	var got := _dl_existing + _dl.get_downloaded_bytes()
	if now - _dl_file_check_at >= 0.1:
		_dl_file_check_at = now
		var dl_file := _dl_seg if _dl_existing > 0 else _dl_part
		got = maxi(got, _dl_existing + _file_size(dl_file))
	got = maxi(got, _dl_got)  # progress kabhi peeche nahi
	var total := _dl_expected
	if total <= 0 and _dl.get_body_size() > 0:
		total = _dl_existing + _dl.get_body_size()
	if total > 0:
		got = mini(got, total)
	_dl_got = got
	_dl_total = total
	download_fraction = clampf(float(got) / float(total), 0.0, 1.0) if total > 0 else 0.0
	var dt := now - _dl_last_time
	if dt >= 0.5:
		var inst := float(got - _dl_last_bytes) / dt
		_dl_speed = inst if _dl_speed <= 0.0 else lerpf(_dl_speed, inst, 0.4)
		_dl_last_bytes = got
		_dl_last_time = now
	var step := int(download_fraction * 10.0)
	if step != _logged_pct_step and got > _dl_existing:
		_logged_pct_step = step
		print("[UPDATE] progress ", "%.1f" % (download_fraction * 100.0),
			"% ", got, "/", total, " ", _fmt_speed(_dl_speed))
	# Stall watchdog: bytes rukay hue hain aur link mara hua lagta hai
	# (network drop par HTTPRequest kabhi kabhi latka rehta hai) --
	# abort karke backoff resume, player ko kuch nahi karna.
	if got > _stall_last_bytes + 1024:
		_stall_last_bytes = got
		_stall_last_at = now
	elif now - _stall_last_at >= stall_timeout_s \
			and now - _dl_started_at >= stall_timeout_s:
		print("[UPDATE] stall watchdog: no bytes for ",
			"%.0f" % (now - _stall_last_at), "s at ", got, " bytes")
		_abort_attempt("stall")
		return
	_refresh_bar_visual(delta)
	if now - _dl_text_at >= 0.1:
		_dl_text_at = now
		_refresh_progress_text()
		_refresh_pill()
