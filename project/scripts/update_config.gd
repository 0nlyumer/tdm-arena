extends RefCounted
# Shared update-system constants + helpers (content_boot.gd + updater.gd).
# COORDINATOR: bump BAKED_VERSION_CODE / BAKED_VERSION_NAME here ONLY at
# release time (keep in sync with export_presets.cfg version/code+name and
# version.json). BAKED_CONTENT_VERSION is the content version shipped inside
# the APK; downloaded content packs must have a HIGHER contentVersion.
# NEVER include this file, content_boot.gd or updater.gd in a content pack:
# the boot/updater code must stay APK-baked so a bad pack can never brick
# the update path itself.

const BAKED_VERSION_CODE := 61
const BAKED_VERSION_NAME := "5.11.0"
const BAKED_CONTENT_VERSION := 15  # v5.11 APK mein content v15 + DU update fix (timeout 0, cloud icon, stamp, notification, self-relaunch plugin) baked hai; content v15 dobara download NA ho, agla content v16 delta-from-15 hoga

const VERSION_URL := "https://raw.githubusercontent.com/0nlyumer/tdm-arena/main/version.json"
# Downloads are accepted ONLY from our own GitHub releases over HTTPS,
# whatever version.json claims.
const ALLOWED_DOWNLOAD_PREFIX := "https://github.com/0nlyumer/tdm-arena/releases/"
const MAX_CONTENT_BYTES := 314572800  # 300 MB hard cap for a content pack
const MAX_APK_BYTES := 524288000      # 500 MB hard cap for an APK update
const UPDATES_DIR := "user://updates"
const ACTIVE_JSON := "user://updates/active.json"
# Child AX (background download): descriptor of a consented download that
# is still in flight. Written when the player taps Download, cleared on
# verified finish or explicit Cancel. If the app is killed / network
# drops / phone restarts mid-download, the next launch finds this file
# and resumes the .part automatically -- no tap, no Retry button.
const PENDING_JSON := "user://updates/pending.json"
# Child DU: boot mount/verify failure record. content_boot writes it when
# a saved pack cannot mount; updater reads it to force a FULL pack for
# that version (never retry the same delta forever) and to show a short
# reason. Cleared after a verified install.
const BOOT_ERROR_JSON := "user://updates/boot_error.json"
# Child DU: mandatory-offer seen record (popup once per version only;
# normal updates are silent behind the lobby cloud icon).
const SEEN_JSON := "user://updates/seen.json"
# Visible proof marker shipped inside APK + every content pack. The
# coordinator bumps this file per content release; the lobby stamp shows
# it, so a mounted pack is visible at a glance.
const MARKER_PATH := "res://update_marker.txt"


static func effective_content_version() -> int:
	# content_boot.gd sets this meta when it mounts a downloaded pack.
	if Engine.has_meta("tdm_content_version"):
		return int(Engine.get_meta("tdm_content_version"))
	return BAKED_CONTENT_VERSION


static func read_active() -> Dictionary:
	if not FileAccess.file_exists(ACTIVE_JSON):
		return {}
	var f := FileAccess.open(ACTIVE_JSON, FileAccess.READ)
	if f == null:
		return {}
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	return data if data is Dictionary else {}


static func sha256_of_file(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var ctx := HashingContext.new()
	if ctx.start(HashingContext.HASH_SHA256) != OK:
		f.close()
		return ""
	while not f.eof_reached():
		var chunk := f.get_buffer(1048576)
		if chunk.size() > 0:
			ctx.update(chunk)
	f.close()
	return ctx.finish().hex_encode()


static func is_hex_sha256(s: String) -> bool:
	if s.length() != 64:
		return false
	for c in s.to_lower():
		if not (c in "0123456789abcdef"):
			return false
	return true


static func read_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	return data if data is Dictionary else {}


static func write_json_file(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(UPDATES_DIR))
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(path))


static func marker_text() -> String:
	# Read fresh every call: after a hot-apply mount this returns the NEW
	# pack's marker (FileAccess bypasses the resource cache).
	if not FileAccess.file_exists(MARKER_PATH):
		return ""
	var f := FileAccess.open(MARKER_PATH, FileAccess.READ)
	if f == null:
		return ""
	var t := f.get_as_text().strip_edges().split("\n")[0].strip_edges()
	f.close()
	return t.left(48)


## Manifest restart mode (child DU). "none" = minor, hot-apply without
## restart. Anything else (including absent, for old manifests) = major:
## safe default, because a pack may change autoload/script behaviour
## that only a fresh boot loads correctly.
static func restart_mode(remote: Dictionary) -> String:
	return "none" if String(remote.get("contentRestart", "")) == "none" \
		else "major"
