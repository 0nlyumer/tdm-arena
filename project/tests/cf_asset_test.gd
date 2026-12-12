extends Node3D
# Child CF asset regression: naye character (BY-CE) + gun (BZ/CB/CC)
# assets ke saath load/attach/LOD/shared_tex + lobby grip/height.
# Run: xvfb-run -a tools/godot --path project --resolution 1280x720 \
#   res://tests/cf_asset_test.tscn
# Exit code = failures. Save backed up/restored byte-for-byte.
const PreviewScript := preload("res://scripts/character_preview.gd")
var _fails := 0
var _checks := 0

func check(nm: String, ok: bool, detail := "") -> void:
	_checks += 1
	print("[CF] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _aabb(root: Node) -> AABB:
	var lo := Vector3(9, 9, 9)
	var hi := Vector3(-9, -9, -9)
	var found := false
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var ab: AABB = mi.global_transform * mi.get_aabb()
		lo = lo.min(ab.position)
		hi = hi.max(ab.position + ab.size)
		found = true
	if not found:
		return AABB()
	return AABB(lo, hi - lo)

func _tex_surfaces(root: Node) -> Array:
	var total := 0
	var textured := 0
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			total += 1
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
				textured += 1
	return [total, textured]

func _ready() -> void:
	seed(73013)
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[CF] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	await _guns()
	await _chars()
	await _lobby_grip(5)
	await _lobby_grip(9)
	await _lobby_grip(1)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[CF] SUMMARY checks=", _checks, " failures=", _fails)
	get_tree().quit(_fails)

func _guns() -> void:
	for id in Weapons.DATA.keys():
		var base_size := Vector3.ZERO
		for lod in [0, 1, 2]:
			var path := Weapons.model_path(id, lod)
			var res: Resource = load(path)
			check("gun %s lod%d load" % [id, lod], res != null, path)
			if res == null:
				continue
			var inst: Node3D = res.instantiate()
			add_child(inst)
			await _wait(0.03)
			var ab := _aabb(inst)
			var ts := _tex_surfaces(inst)
			var max_dim := maxf(ab.size.x, maxf(ab.size.y, ab.size.z))
			check("gun %s lod%d mesh+aabb" % [id, lod],
				ts[0] > 0 and max_dim > 0.15 and max_dim < 1.5,
				"size=%s surfaces=%d textured=%d" % [
					ab.size.snapped(Vector3.ONE * 0.001), ts[0], ts[1]])
			# har gun GLB mein image hai (CF python audit) — Godot mein
			# kam az kam aik albedo texture resolve hona chahiye,
			# warna shared_tex URI/import toota hai
			check("gun %s lod%d texture resolves" % [id, lod], ts[1] > 0,
				"textured=%d/%d" % [ts[1], ts[0]])
			if lod == 0:
				base_size = ab.size
			else:
				var d := (ab.size - base_size).abs()
				check("gun %s lod%d aabb parity" % [id, lod],
					d.x < 0.02 and d.y < 0.02 and d.z < 0.02,
					"d=%s" % d.snapped(Vector3.ONE * 0.001))
			remove_child(inst)
			inst.free()

func _chars() -> void:
	for ch in range(0, 10):
		var path := CharacterLook.model_path(ch)
		var res: Resource = load(path)
		check("char%d load" % ch, res != null, path)
		if res == null:
			continue
		var inst: Node3D = res.instantiate()
		inst.scale = Vector3.ONE * CharacterLook.model_scale(ch)
		add_child(inst)
		var look := {"character": ch, "helmet_style": "none",
			"backpack_style": "none", "gloves_style": "none",
			"mask_style": "none", "cap_style": "none", "vest_style": "none"}
		CharacterLook.apply(inst, "woodland", Color(0.35, 0.4, 0.3),
			Color(0, 0, 0, 0), false, look)
		for n in inst.find_children("*", "AnimationPlayer", true, false):
			var anim := n as AnimationPlayer
			if anim.has_animation("idle"):
				anim.play("idle")
				anim.seek(anim.get_animation("idle").length * 0.2, true)
				anim.advance(0.0)
				break
		await _wait(0.08)
		var top := -9.0
		var sole := 9.0
		var meshes := 0
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or mi.mesh == null:
				continue
			meshes += 1
			var ab: AABB = mi.global_transform * mi.get_aabb()
			top = maxf(top, ab.position.y + ab.size.y)
			sole = minf(sole, ab.position.y)
		print("[CF] HEIGHT char%d scale=%.3f head_top=%.3f sole=%.3f meshes=%d"
			% [ch, CharacterLook.model_scale(ch), top, sole, meshes])
		check("char%d height sane" % ch,
			meshes > 0 and top > 1.5 and top < 2.0 and sole > -0.2,
			"top=%.3f sole=%.3f" % [top, sole])
		remove_child(inst)
		inst.free()
		for lod in [1, 2]:
			var lp: String = ("res://assets/models_v10/vitruvian_char%d_lod%d.glb"
				% [ch, lod]) if ch >= 5 else \
				"res://assets/models_v10/soldier_realistic_lod%d.glb" % lod
			var lr: Resource = load(lp)
			check("char%d lod%d load" % [ch, lod], lr != null, lp)
			if lr != null:
				var li: Node3D = lr.instantiate()
				add_child(li)
				await _wait(0.03)
				var ts := _tex_surfaces(li)
				check("char%d lod%d mesh" % [ch, lod], ts[0] > 0,
					"surfaces=%d" % ts[0])
				remove_child(li)
				li.free()

func _skel_of(root: Node) -> Skeleton3D:
	for n in root.find_children("*", "Skeleton3D", true, false):
		return n
	return null

func _bone_w(skel: Skeleton3D, bn: String) -> Vector3:
	var b := skel.find_bone(bn)
	return (skel.global_transform * skel.get_bone_global_pose(b)).origin

func _lobby_grip(ch: int) -> void:
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = ch
	GS.profile["loadout"] = {"primaries": ["viper"],
		"pistol": "pistol", "melee": "pan"}
	GS.apply_graphics()
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	add_child(preview)
	await _wait(0.9)
	preview._build_gun("viper")
	preview._idle_alt = true
	preview._idle_timer = 999.0
	preview._idle_next = 999.0
	preview._idle_beh = ""
	preview._sneeze_next = 99999.0
	preview._relaxed_w = 1.0
	await _wait(0.8)
	var skel := _skel_of(preview)
	check("lobby char%d preview+gun" % ch,
		skel != null and preview._gun != null)
	if skel == null or preview._gun == null:
		preview.queue_free()
		await _wait(0.1)
		return
	# CA grip metric (dev_v71ca _grip_line) — thresholds CA final se
	# margin ke saath: R palm 6mm, L palm 9mm, L thumb axis 25mm
	var gb: Basis = preview._gun.global_transform.basis.orthonormalized()
	var grip_pt: Vector3 = preview._gun.global_position \
		- gb.y * 0.045 - gb.z * 0.010
	var fore_w: Vector3 = preview._gun.global_transform \
		* Vector3(0, Weapons.fore_y_off("viper"), -preview._gun_fore)
	for side in ["Right", "Left"]:
		var hb := (skel.global_transform.basis * skel.get_bone_global_pose(
			skel.find_bone("mixamorig_" + side + "Hand")).basis).orthonormalized()
		var wrist := _bone_w(skel, "mixamorig_" + side + "Hand")
		var palm: Vector3 = wrist + hb.y * 0.052 + hb.z * 0.010
		var apt: Vector3 = grip_pt if side == "Right" else fore_w
		var palm_mm := palm.distance_to(apt) * 1000.0
		print("[CF] GRIP char%d %s palm=%.0fmm" % [ch, side, palm_mm])
		check("lobby char%d %s palm grip" % [ch, side],
			palm_mm < (25.0 if side == "Right" else 35.0),
			"%.0fmm" % palm_mm)
		if side == "Left":
			var pts: Array = []
			for j in range(1, 4):
				pts.append(_bone_w(skel, "mixamorig_LeftHandThumb" + str(j)))
			var tip: Vector3 = pts[2] + (pts[2] - pts[1]) * 0.85
			var rel: Vector3 = tip - apt
			var axis_mm: float = (rel - gb.y * rel.dot(gb.y)).length() * 1000.0
			print("[CF] GRIP char%d Left thumb_axis=%.0fmm" % [ch, axis_mm])
			check("lobby char%d left thumb axis" % ch, axis_mm < 50.0,
				"%.0fmm" % axis_mm)
	# sway gun-body clearance (CA SWAYSUM clear_min 0.219)
	var sw_min := 99.0
	for k in range(16):
		preview._pose_t = k * 1.0
		await _wait(0.05)
		var h2 := _bone_w(skel, "mixamorig_Hips")
		var n2 := _bone_w(skel, "mixamorig_Neck")
		for q in range(9):
			var gp2: Vector3 = preview._gun.global_transform \
				* Vector3(0, 0, lerpf(0.30, -preview._gun_fore - 0.15, q / 8.0))
			var ab2 := n2 - h2
			var tt2 := clampf((gp2 - h2).dot(ab2) / ab2.length_squared(), 0.0, 1.0)
			sw_min = minf(sw_min, gp2.distance_to(h2 + ab2 * tt2))
	print("[CF] SWAY char%d clear_min=%.3f" % [ch, sw_min])
	check("lobby char%d sway clearance" % ch, sw_min > 0.12,
		"%.3fm" % sw_min)
	preview.queue_free()
	await _wait(0.15)
