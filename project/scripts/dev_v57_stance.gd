extends Node
# v5.7 child G: lobby stance/posture (Omer: seedha stand theek nahi).
# Stages chars 1/6/9 in lobby preview, prints stance bone numbers,
# front + 3/4 screenshots 1920. --tag=before|after
const PreviewScript := preload("res://scripts/character_preview.gd")
var _fails := 0
var _tag := "after"
var _cam: Camera3D

func check(nm: String, ok: bool, detail := "") -> void:
	print("[STANCE] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[STANCE] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _bone_local(p: Node3D, bn: String) -> Vector3:
	var b: int = p._skel.find_bone(bn)
	if b < 0:
		return Vector3.INF
	return p.to_local((p._skel.global_transform
		* p._skel.get_bone_global_pose(b)).origin)

func _ready() -> void:
	seed(57057)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[STANCE] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Smooth"
	GS.settings["shadows"] = true
	GS.settings["fps_cap"] = 30
	GS.settings["show_lobby_weapon"] = true
	GS.apply_graphics()

	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.7
	sun.shadow_enabled = true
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
	_cam.fov = 36.0
	world.add_child(_cam)
	_cam.current = true

	var previews: Array = []
	var chars := [1, 6, 9]
	for i in range(chars.size()):
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		preview.remote_entry = {"weapon": "bear", "outfit": "teal",
			"look": {"character": chars[i]}}
		preview.position = Vector3((i - 1) * 1.15, 0, 0)
		world.add_child(preview)
		previews.append(preview)
	await _wait(1.2)
	for preview in previews:
		preview._idle_alt = true
		preview._idle_timer = 999.0
		preview._idle_next = 999.0
		preview._relaxed_w = 1.0
	await _wait(0.9)

	for i in range(previews.size()):
		var p: Node3D = previews[i]
		var hips := _bone_local(p, "mixamorig_Hips")
		var lf := _bone_local(p, "mixamorig_LeftFoot")
		var rf := _bone_local(p, "mixamorig_RightFoot")
		var lk := _bone_local(p, "mixamorig_LeftLeg")
		var rk := _bone_local(p, "mixamorig_RightLeg")
		var ls := _bone_local(p, "mixamorig_LeftArm")
		var rs := _bone_local(p, "mixamorig_RightArm")
		var lh := _bone_local(p, "mixamorig_LeftUpLeg")
		var rh := _bone_local(p, "mixamorig_RightUpLeg")
		var head := _bone_local(p, "mixamorig_Head")
		var hip_roll := rad_to_deg(atan2(lh.y - rh.y, absf(lh.x - rh.x)))
		var sh_roll := rad_to_deg(atan2(ls.y - rs.y, absf(ls.x - rs.x)))
		var hip_yaw := rad_to_deg(atan2(lh.z - rh.z, absf(lh.x - rh.x)))
		var sh_yaw := rad_to_deg(atan2(ls.z - rs.z, absf(ls.x - rs.x)))
		print("[STANCE] char", chars[i],
			" hips=", hips.snapped(Vector3.ONE * 0.001),
			" head=", head.snapped(Vector3.ONE * 0.001),
			" Lfoot=", lf.snapped(Vector3.ONE * 0.001),
			" Rfoot=", rf.snapped(Vector3.ONE * 0.001),
			" Lknee=", lk.snapped(Vector3.ONE * 0.001),
			" Rknee=", rk.snapped(Vector3.ONE * 0.001))
		print("[STANCE] char", chars[i],
			" hip_roll=%.1f sh_roll=%.1f hip_yaw=%.1f sh_yaw=%.1f" % [
				hip_roll, sh_roll, hip_yaw, sh_yaw],
			" feet_width=%.3f stagger_z=%.3f" % [
				absf(lf.x - rf.x), lf.z - rf.z],
			" Ltoe_yaw=%.0f Rtoe_yaw=%.0f" % [
				rad_to_deg(atan2(_bone_local(p, "mixamorig_LeftToeBase").x - lf.x,
					_bone_local(p, "mixamorig_LeftToeBase").z - lf.z)),
				rad_to_deg(atan2(_bone_local(p, "mixamorig_RightToeBase").x - rf.x,
					_bone_local(p, "mixamorig_RightToeBase").z - rf.z))],
			" gun_dir=", (-p._gun.transform.basis.z.normalized()).snapped(
				Vector3.ONE * 0.001))
		if _tag == "after":
			check("char%d feet planted stagger" % chars[i],
				lf.z - rf.z > 0.10 and absf(lf.x - rf.x) > 0.30,
				"stagger=%.3f width=%.3f" % [lf.z - rf.z, absf(lf.x - rf.x)])
			check("char%d hip/shoulder counter-roll" % chars[i],
				hip_roll * sh_roll < 0.0 and absf(hip_roll) > 2.0
				and absf(sh_roll) > 1.5,
				"hip=%.1f sh=%.1f" % [hip_roll, sh_roll])
			check("char%d hip/shoulder counter-yaw" % chars[i],
				absf(hip_yaw - sh_yaw) > 4.0,
				"hip=%.1f sh=%.1f" % [hip_yaw, sh_yaw])
			check("char%d gun not up" % chars[i],
				-p._gun.transform.basis.z.normalized().y < 0.02)

	await _wait(1.2)
	print("[STANCE] drift-check hips char6=",
		_bone_local(previews[1], "mixamorig_Hips").snapped(Vector3.ONE * 0.001),
		" Lfoot=", _bone_local(previews[1], "mixamorig_LeftFoot").snapped(Vector3.ONE * 0.001))
	_cam.position = Vector3(0, 1.22, 4.7)
	_cam.look_at(Vector3(0, 0.90, 0))
	await _wait(0.3)
	await _shot("v57-%s-stance-front.png" % _tag)
	_cam.position = Vector3(2.7, 1.42, 3.7)
	_cam.look_at(Vector3(0, 0.90, 0))
	await _wait(0.3)
	await _shot("v57-%s-stance-34.png" % _tag)
	# single char6 large front (centre preview)
	previews[0].visible = false
	previews[2].visible = false
	_cam.position = Vector3(0.55, 1.28, 3.05)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.3)
	await _shot("v57-%s-stance-char6.png" % _tag)

	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[STANCE] DONE fails=", _fails)
	get_tree().quit(_fails)
