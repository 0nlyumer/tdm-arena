extends Node
# v5.7 child H: per-weapon hold postures (Omer 12 Dec: haath exact
# grip par, latkay/muday na lagen; sniper kandha, LMG stick-down,
# pistol/melee apni grip). Stages every weapon class in lobby
# preview + match stand/run, measures hand-bone distance to the
# measured grip / fore-grip points, 1920 closeups.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v57_hold.tscn [-- --tag=before] [-- --only=bear,pan]
const PreviewScript := preload("res://scripts/character_preview.gd")
var _fails := 0
var _tag := "after"
var _only: Array = []
var _lobby_only := false
var _cam: Camera3D

const LOBBY_IDS := ["bear", "viper", "marksman", "longshot", "buzzsaw",
	"pistol", "pan", "machete", "crowbar", "sickle", "twin", "pump",
	"wasp", "hornet", "kite", "crossbow", "falcon", "ridge"]
const MATCH_IDS := ["bear", "viper", "marksman", "buzzsaw", "pistol",
	"pan", "machete", "twin", "wasp", "kite", "crossbow"]

func check(nm: String, ok: bool, detail := "") -> void:
	print("[HOLD] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func _wait(s: float) -> void:
	# frame-based wait (xvfb software render: wall-clock waits crawl)
	for i in range(maxi(2, int(s * 24.0))):
		await get_tree().process_frame

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[HOLD] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))


func _hand_world(skel: Skeleton3D, bone: int) -> Vector3:
	return (skel.global_transform
		* skel.get_bone_global_pose(bone)).origin

func _ready() -> void:
	seed(57058)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a == "--lobby-only":
			_lobby_only = true
		if a.begins_with("--only="):
			_only = a.trim_prefix("--only=").split(",")
	get_tree().create_timer(600.0).timeout.connect(func() -> void:
		print("[HOLD] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Balanced"  # Smooth merged-body LOD invisible in tree 12 Dec
	GS.settings["shadows"] = true
	GS.settings["fps_cap"] = 240
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = 6
	GS.apply_graphics()

	pass # full-res staging (resize culled the body mesh)
	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.7
	sun.shadow_enabled = false
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 130, 0)
	fill.light_energy = 0.55
	world.add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.78, 0.83, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.82)
	env.ambient_light_energy = 0.85
	we.environment = env
	world.add_child(we)
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(60, 60)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.88, 0.88, 0.86)
	gm.material = gmat
	ground.mesh = gm
	world.add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 34.0
	world.add_child(_cam)
	_cam.current = true

	# ---------- lobby preview, every weapon ----------
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	GS.profile["loadout"] = {"primaries": ["bear"],
		"pistol": "pistol", "melee": "pan"}
	world.add_child(preview)
	await _wait(0.8)
	for wid in LOBBY_IDS:
		if not _only.is_empty() and wid not in _only:
			continue
		preview._build_gun(wid)
		preview._idle_alt = true
		preview._idle_timer = 999.0
		preview._idle_next = 999.0
		preview._idle_beh = ""
		preview._relaxed_w = 1.0
		await _wait(0.55)
		var data := Weapons.get_data(wid)
		var dir: Vector3 = -preview._gun.global_transform.basis.z.normalized()
		var rh := _hand_world(preview._skel, preview._bone_rh)
		var lh := _hand_world(preview._skel, preview._bone_lh)
		var preset := Weapons.hold_preset(wid)
		var along := float(preset["lobby_along"])
		if String(preset["lobby_mode"]) == "shoulder":
			along *= preview._gun_fore
		var grip_w: Vector3 = preview._gun.global_position + dir * along
		var fore_y := Weapons.fore_y_off(wid)
		var fore_w: Vector3 = preview._gun.global_transform \
			* Vector3(0, fore_y, -preview._gun_fore)
		print("[HOLD] LOBBY ", wid, " ", data["name"], " kind=", data["kind"],
			" dir=", dir.snapped(Vector3.ONE * 0.001),
			" rh_grip=%.3f lh_fore=%.3f fore_dist=%.3f" % [
				rh.distance_to(grip_w), lh.distance_to(fore_w),
				preview._gun_fore],
			" rh=", preview.to_local(rh).snapped(Vector3.ONE * 0.001),
			" lh=", preview.to_local(lh).snapped(Vector3.ONE * 0.001))
		if wid == "bear":
			for side in ["Right", "Left"]:
				var pts: Array = []
				for j in range(1, 4):
					var fb2: int = preview._skel.find_bone("mixamorig_" + side + "HandMiddle" + str(j))
					pts.append(_hand_world(preview._skel, fb2))
				print("[HOLD] FINGER ", side, " seg1=", (pts[1]-pts[0]).normalized().snapped(Vector3.ONE*0.001),
					" seg2=", (pts[2]-pts[1]).normalized().snapped(Vector3.ONE*0.001),
					" life=", preview._life_rig, " grip_r=", preview._life_rig.get("grip_right") if preview._life_rig else -1)
			for side in ["Right", "Left"]:
				var hb: int = preview._skel.find_bone("mixamorig_" + side + "Hand")
				var fb: int = preview._skel.find_bone("mixamorig_" + side + "ForeArm")
				var mb: int = preview._skel.find_bone("mixamorig_" + side + "HandMiddle1")
				var tb: int = preview._skel.find_bone("mixamorig_" + side + "HandThumb1")
				var gp: Transform3D = preview._skel.global_transform * preview._skel.get_bone_global_pose(hb)
				print("[HOLD] AXES ", side, " basis_x=", gp.basis.x.normalized().snapped(Vector3.ONE*0.001),
					" y=", gp.basis.y.normalized().snapped(Vector3.ONE*0.001),
					" z=", gp.basis.z.normalized().snapped(Vector3.ONE*0.001),
					" fore_dir=", (_hand_world(preview._skel, hb) - _hand_world(preview._skel, fb)).normalized().snapped(Vector3.ONE*0.001),
					" middle_dir=", (_hand_world(preview._skel, mb) - _hand_world(preview._skel, hb)).normalized().snapped(Vector3.ONE*0.001),
					" thumb_dir=", (_hand_world(preview._skel, tb) - _hand_world(preview._skel, hb)).normalized().snapped(Vector3.ONE*0.001))
		_cam.position = Vector3(0.55, 1.34, 3.35)
		_cam.look_at(Vector3(0, 0.95, 0))
		await _wait(0.22)
		await _shot("v57hold-%s-lobby-%s.png" % [_tag, wid])
		_cam.position = Vector3(3.35, 1.26, 0.85)
		_cam.look_at(Vector3(0, 0.95, 0))
		await _wait(0.22)
		await _shot("v57hold-%s-lobby-%s-side.png" % [_tag, wid])
	preview.queue_free()
	await _wait(0.3)

	if _lobby_only:
		_restore_save(had_save, original)
		print("[HOLD] DONE lobby-only")
		get_tree().quit(0)
		return
	# ---------- match stand / run ----------
	var p := Player.new()
	p.setup(1, "HoldTest", "remote", 2, null)
	p.position = Vector3(0, 0.05, 0)
	p.rotation.y = PI  # face +Z toward camera
	p.yaw = PI
	p.pitch = 0.0
	world.add_child(p)
	await _wait(0.7)
	p.carried = ["bear", "pistol"]
	if p._label:
		p._label.visible = false
	for wid in MATCH_IDS:
		if not _only.is_empty() and wid not in _only:
			continue
		p.switch_weapon(wid)
		await _wait(0.45)
		p.set_physics_process(false)
		var data := Weapons.get_data(wid)
		for stage in [["stand", 0.0], ["run", 4.5]]:
			var sname: String = stage[0]
			var speed: float = stage[1]
			p.sprinting = false
			p.velocity = Vector3(0, 0, speed)
			p.stance = "stand"
			p.ads = false
			for i in range(38):
				p._animate(1.0 / 30.0, speed)
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var dir2: Vector3 = -p._gun_mount.global_transform.basis.z.normalized()
			# gun dir in player-local (forward = -Z)
			var ldir: Vector3 = p.global_transform.basis.inverse() * dir2
			var rh := _hand_world(p._skel, p._bone_rh)
			var lh := _hand_world(p._skel, p._bone_lh)
			var grip_w: Vector3 = p._gun_mount.global_position
			var fore_y := Weapons.fore_y_off(wid)
			var fore_w: Vector3 = p._gun_mount.global_transform \
				* Vector3(0, fore_y, -p._fore_dist)
			print("[HOLD] MATCH ", sname, " ", wid, " ", data["name"],
				" ldir=", ldir.snapped(Vector3.ONE * 0.001),
				" rh_grip=%.3f lh_fore=%.3f ik=%.2f carry=%.2f" % [
					rh.distance_to(grip_w), lh.distance_to(fore_w),
					p._ik_amount, p._carry_w],
				" rh_local=", p._hand_local(p._bone_rh).snapped(Vector3.ONE * 0.001),
				" lh_local=", p._hand_local(p._bone_lh).snapped(Vector3.ONE * 0.001),
				" gun_local=", p._gun_mount.position.snapped(Vector3.ONE * 0.001))
			_cam.position = Vector3(0.75, 1.46, 3.35)
			_cam.look_at(Vector3(0, 1.02, 0))
			await _wait(0.22)
			await _shot("v57hold-%s-%s-%s.png" % [_tag, sname, wid])
			_cam.position = Vector3(3.35, 1.36, 0.75)
			_cam.look_at(Vector3(0, 1.02, 0))
			await _wait(0.22)
			await _shot("v57hold-%s-%s-%s-side.png" % [_tag, sname, wid])
	p.queue_free()
	await _wait(0.3)

	_restore_save(had_save, original)
	print("[HOLD] DONE fails=", _fails)
	get_tree().quit(_fails)

func _restore_save(had_save: bool, original: PackedByteArray) -> void:
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
