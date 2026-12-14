extends Node
# Boot-time content-pack mount. MUST stay the FIRST autoload so a downloaded
# content pack is mounted before GS/Net/main load any game resources.
# A pack is mounted only if: active.json parses, it was downloaded for THIS
# baked APK version, the file exists, size is within cap, and its SHA-256
# matches what updater.gd verified at download time. Any failure = play the
# APK-baked content (never brick the game over an update file).
#
# Child AC delta packs: active.json may carry an ordered "packs" chain
# (base full pack, then one or more delta overlays; a delta against the
# APK-baked content is a chain of one). Every link is verified BEFORE
# anything mounts; if a later link fails to mount, the earlier links
# stay mounted and the reported content version is the last one that
# actually mounted, so the updater re-offers the missing step instead
# of believing a version that is not really running. Legacy single-pack
# active.json (pckFile/sha256, no "packs") still works unchanged.

const Cfg := preload("res://scripts/update_config.gd")


func _init() -> void:
	Engine.set_meta("tdm_content_version", Cfg.BAKED_CONTENT_VERSION)
	Engine.set_meta("tdm_boot_error", "")
	var active := Cfg.read_active()
	if active.is_empty():
		return
	var version := int(active.get("contentVersion", 0))
	var apk_code := int(active.get("apkVersionCode", -1))
	# Pack downloaded under a different APK build: its resources may not
	# match this engine/native build. Ignore it; updater will fetch a
	# fresh pack for this APK if the manifest offers one.
	if version <= Cfg.BAKED_CONTENT_VERSION or apk_code != Cfg.BAKED_VERSION_CODE:
		print("[CONTENT] ignoring stale/invalid active pack v", version,
			" (apk ", apk_code, " vs baked ", Cfg.BAKED_VERSION_CODE, ")")
		_quarantine("stale", version)
		return
	var chain := _chain_of(active)
	if chain.is_empty():
		print("[CONTENT] active.json has no usable pack chain")
		_quarantine("chain", version)
		return
	# Verify the WHOLE chain first: mounting a base and then finding
	# its delta corrupt would silently run an older version than
	# active.json claims (the version meta below would still be
	# honest, but a clean all-or-nothing check is easier to reason
	# about -- a corrupt link means baked content + re-offer).
	var verified: Array = []  # [{path, version, size}]
	for link in chain:
		var checked := _verify_link(link)
		if checked.is_empty():
			# Child DU: never re-hash/re-fail the same bad pack every
			# boot, and never brick: quarantine the record, play baked,
			# updater forces a full re-download for this version.
			_quarantine("verify", version)
			return
		verified.append(checked)
	var mounted_version := Cfg.BAKED_CONTENT_VERSION
	for link in verified:
		if ProjectSettings.load_resource_pack(link["path"], true):
			mounted_version = int(link["version"])
			print("[CONTENT] mounted pack v", link["version"], " (",
				link["size"], " bytes) ", link["path"])
		else:
			print("[CONTENT] load_resource_pack failed: ", link["path"],
				" -- staying on content v", mounted_version)
			# SHA was fine but mount failed: retrying the same delta
			# would loop forever. Record it; updater forces FULL.
			# active.json stays (earlier links are mounted + playable).
			_record_boot_error("mount", version)
			break
	Engine.set_meta("tdm_content_version", mounted_version)
	if mounted_version == version:
		# Clean boot on the claimed version: clear any old error and
		# remember size+mtime per link so the next boot can skip the
		# full SHA-256 pass over a ~150 MB pack (child DU: that hash
		# froze every launch; size+mtime change re-triggers it).
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(Cfg.BOOT_ERROR_JSON))
		_stamp_link_mtimes(active, verified)


## Normalise active.json into an ordered link list. New form:
## "packs": [{"pckFile","sha256","version"}...]; legacy form: the
## top-level pckFile/sha256/contentVersion as a one-link chain.
func _chain_of(active: Dictionary) -> Array:
	var packs = active.get("packs", [])
	if packs is Array and not packs.is_empty():
		var out: Array = []
		for p in packs:
			if not p is Dictionary:
				return []
			out.append({"pckFile": String(p.get("pckFile", "")),
				"sha256": String(p.get("sha256", "")).to_lower(),
				"version": int(p.get("version", 0)),
				"size": int(p.get("size", 0)),
				"mtime": int(p.get("mtime", 0))})
		# Chain must end at the claimed version and only move forward.
		if int(out[out.size() - 1]["version"]) != int(active.get("contentVersion", 0)):
			return []
		var prev := Cfg.BAKED_CONTENT_VERSION
		for link in out:
			if int(link["version"]) <= prev:
				return []
			prev = int(link["version"])
		return out
	return [{"pckFile": String(active.get("pckFile", "")),
		"sha256": String(active.get("sha256", "")).to_lower(),
		"version": int(active.get("contentVersion", 0)),
		"size": int(active.get("size", 0)),
		"mtime": int(active.get("mtime", 0))}]


## One link: bare file name inside user://updates, exists, size in
## bounds, SHA-256 matches. Returns {} on any failure.
func _verify_link(link: Dictionary) -> Dictionary:
	var file_name := String(link.get("pckFile", ""))
	var sha := String(link.get("sha256", "")).to_lower()
	if file_name.is_empty() or not Cfg.is_hex_sha256(sha):
		print("[CONTENT] rejecting pack link with bad name/sha: ", file_name)
		return {}
	# pckFile is a bare file name inside user://updates, never a path.
	if file_name.contains("/") or file_name.contains("\\") or file_name.contains(".."):
		print("[CONTENT] rejecting suspicious pckFile: ", file_name)
		return {}
	var path := Cfg.UPDATES_DIR + "/" + file_name
	if not FileAccess.file_exists(path):
		print("[CONTENT] active pack file missing: ", path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var size := f.get_length() if f else 0
	if f:
		f.close()
	if size <= 0 or size > Cfg.MAX_CONTENT_BYTES:
		print("[CONTENT] active pack size out of bounds: ", size)
		return {}
	var mtime := int(FileAccess.get_modified_time(path))
	var known_size := int(link.get("size", 0))
	var known_mtime := int(link.get("mtime", 0))
	if known_size == size and known_mtime == mtime and known_mtime > 0:
		# Same file that was SHA-verified at install / last boot.
		return {"path": path, "version": int(link.get("version", 0)),
			"size": size, "mtime": mtime}
	if Cfg.sha256_of_file(path) != sha:
		print("[CONTENT] active pack SHA-256 mismatch, not mounting: ", path)
		return {}
	return {"path": path, "version": int(link.get("version", 0)),
		"size": size, "mtime": mtime}


## Child DU: move a bad active.json aside (never delete evidence, never
## re-fail it every boot) and record why, for the updater/UI.
func _quarantine(reason: String, version: int) -> void:
	var bad := Cfg.UPDATES_DIR + "/active.bad.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bad))
	DirAccess.rename_absolute(
		ProjectSettings.globalize_path(Cfg.ACTIVE_JSON),
		ProjectSettings.globalize_path(bad))
	_record_boot_error(reason, version)


func _record_boot_error(reason: String, version: int) -> void:
	Engine.set_meta("tdm_boot_error", reason)
	Cfg.write_json_file(Cfg.BOOT_ERROR_JSON, {
		"reason": reason, "contentVersion": version,
		"apkVersionCode": Cfg.BAKED_VERSION_CODE,
		"at": Time.get_datetime_string_from_system()})


func _stamp_link_mtimes(active: Dictionary, verified: Array) -> void:
	var packs = active.get("packs", [])
	var changed := false
	if packs is Array and packs.size() == verified.size():
		for i in packs.size():
			if packs[i] is Dictionary and \
					(int(packs[i].get("size", 0)) != int(verified[i]["size"]) \
					or int(packs[i].get("mtime", 0)) != int(verified[i]["mtime"])):
				packs[i]["size"] = int(verified[i]["size"])
				packs[i]["mtime"] = int(verified[i]["mtime"])
				changed = true
		if changed:
			active["packs"] = packs
			Cfg.write_json_file(Cfg.ACTIVE_JSON, active)
