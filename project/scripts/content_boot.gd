extends Node
# Boot-time content-pack mount. MUST stay the FIRST autoload so a downloaded
# content pack is mounted before GS/Net/main load any game resources.
# A pack is mounted only if: active.json parses, it was downloaded for THIS
# baked APK version, the file exists, size is within cap, and its SHA-256
# matches what updater.gd verified at download time. Any failure = play the
# APK-baked content (never brick the game over an update file).

const Cfg := preload("res://scripts/update_config.gd")


func _init() -> void:
	Engine.set_meta("tdm_content_version", Cfg.BAKED_CONTENT_VERSION)
	var active := Cfg.read_active()
	if active.is_empty():
		return
	var version := int(active.get("contentVersion", 0))
	var file_name := String(active.get("pckFile", ""))
	var sha := String(active.get("sha256", "")).to_lower()
	var apk_code := int(active.get("apkVersionCode", -1))
	# Pack downloaded under a different APK build: its resources may not
	# match this engine/native build. Ignore it; updater will fetch a
	# fresh pack for this APK if the manifest offers one.
	if version <= Cfg.BAKED_CONTENT_VERSION or file_name.is_empty() \
			or not Cfg.is_hex_sha256(sha) or apk_code != Cfg.BAKED_VERSION_CODE:
		print("[CONTENT] ignoring stale/invalid active pack v", version,
			" (apk ", apk_code, " vs baked ", Cfg.BAKED_VERSION_CODE, ")")
		return
	# pckFile is a bare file name inside user://updates, never a path.
	if file_name.contains("/") or file_name.contains("\\") or file_name.contains(".."):
		print("[CONTENT] rejecting suspicious pckFile: ", file_name)
		return
	var path := Cfg.UPDATES_DIR + "/" + file_name
	if not FileAccess.file_exists(path):
		print("[CONTENT] active pack file missing: ", path)
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var size := f.get_length() if f else 0
	if f:
		f.close()
	if size <= 0 or size > Cfg.MAX_CONTENT_BYTES:
		print("[CONTENT] active pack size out of bounds: ", size)
		return
	if Cfg.sha256_of_file(path) != sha:
		print("[CONTENT] active pack SHA-256 mismatch, not mounting: ", path)
		return
	if ProjectSettings.load_resource_pack(path, true):
		Engine.set_meta("tdm_content_version", version)
		print("[CONTENT] mounted content pack v", version, " (", size, " bytes)")
	else:
		print("[CONTENT] load_resource_pack failed: ", path)
