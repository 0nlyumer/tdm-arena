extends Node3D
# Child BE Omer feedback proof: lobby grip both hands (metric +
# closeups), gun/torso clearance, sneeze gate + sequence frames,
# height lineup chars 1-9.
const PreviewScript := preload("res://scripts/character_preview.gd")
var _cam: Camera3D

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	if _cam:
		_cam.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[BELOB] shot ", fname, " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _skel_of(root: Node) -> Skeleton3D:
	for n in root.find_children("*", "Skeleton3D", true, false):
		return n
	return null

func _bone_w(skel: Skeleton3D, bn: String) -> Vector3:
	var b := skel.find_bone(bn)
	return (skel.global_transform * skel.get_bone_global_pose(b)).origin

var _mode := "all"
func _ready() -> void:
	seed(64017)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
	get_tree().create_timer(600.0).timeout.connect(func() -> void:
		print("[BELOB] WATCHDOG"); get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = 5
	GS.apply_graphics()
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.8
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 125, 0)
	fill.light_energy = 0.6
	add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.80, 0.84, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.78, 0.84)
	env.ambient_light_energy = 0.9
	we.environment = env
	add_child(we)
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(60, 60)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.88, 0.88, 0.86)
	gm.material = gmat
	ground.mesh = gm
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 32.0
	add_child(_cam)
	_cam.current = true

	# ---------- lobby grip / clearance (viper two-hand) ----------
	if _mode != "lineup":
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		GS.profile["loadout"] = {"primaries": ["viper"],
			"pistol": "pistol", "melee": "pan"}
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
		var grip_w: Vector3 = preview._gun.global_position
		var fore_w: Vector3 = preview._gun.global_transform \
			* Vector3(0, Weapons.fore_y_off("viper"), -preview._gun_fore)
		var gb: Basis = preview._gun.global_transform.basis.orthonormalized()
		var grip_pt: Vector3 = grip_w - gb.y * 0.045 - gb.z * 0.010
		for side in ["Right", "Left"]:
			var hb := (skel.global_transform.basis * skel.get_bone_global_pose(
				skel.find_bone("mixamorig_" + side + "Hand")).basis).orthonormalized()
			var wrist := _bone_w(skel, "mixamorig_" + side + "Hand")
			var palm: Vector3 = wrist + hb.y * 0.052 + hb.z * 0.010
			var apt: Vector3 = grip_pt if side == "Right" else fore_w
			var line := ""
			for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
				var pts: Array = []
				for j in range(1, 4):
					pts.append(_bone_w(skel, "mixamorig_" + side
						+ "Hand" + finger + str(j)))
				var tip: Vector3 = pts[2] + (pts[2] - pts[1]) * 0.85
				var rel: Vector3 = tip - apt
				var bend := rad_to_deg((pts[1] - pts[0]).normalized().angle_to((pts[2] - pts[1]).normalized()))
				line += " %s=%.3f/%.0f" % [finger.left(3),
					(rel - gb.y * rel.dot(gb.y)).length(), bend]
			var sh := _bone_w(skel, "mixamorig_" + side + "Arm")
			var el := _bone_w(skel, "mixamorig_" + side + "ForeArm")
			var fold := rad_to_deg((sh - el).normalized().angle_to(
				(wrist - el).normalized()))
			print("[BELOB] RIG grip_r=", preview._life_rig.get("grip_right") if preview._life_rig else -1, " grip_l=", preview._life_rig.get("grip_left") if preview._life_rig else -1, " grip_f=", preview._life_rig.get("_grip_f") if preview._life_rig else -1)
			print("[BELOB] GRIP ", side, " palm_axis=%.3f elbow_fold=%.0f tips"
					% [palm.distance_to(apt), fold], line)
		# gun/torso clearance: gun sample points vs hips->neck axis
		var hips := _bone_w(skel, "mixamorig_Hips")
		var neck := _bone_w(skel, "mixamorig_Neck")
		var min_clear := 99.0
		for k in range(9):
			var gp: Vector3 = preview._gun.global_transform \
				* Vector3(0, 0, lerpf(0.30, -preview._gun_fore - 0.15, k / 8.0))
			var ab := neck - hips
			var tt := clampf((gp - hips).dot(ab) / ab.length_squared(), 0.0, 1.0)
			min_clear = minf(min_clear, gp.distance_to(hips + ab * tt))
		print("[BELOB] CLEAR gun_axis_to_torso_axis=%.3f (torso r~0.16)" % min_clear)
		# child BA: clearance + palm grip har sway phase (full
		# 15s sway period, 0.5s steps) -- AU sirf ek phase tha
		var sw_min := 99.0; var sw_max := 0.0
		var rp_max := 0.0; var lp_max := 0.0; var lt_max := 0.0
		for k in range(31):
			preview._pose_t = k * 0.5
			await _wait(0.07)
			var h2 := _bone_w(skel, "mixamorig_Hips")
			var n2 := _bone_w(skel, "mixamorig_Neck")
			var mc := 99.0
			for q in range(9):
				var gp2: Vector3 = preview._gun.global_transform \
					* Vector3(0, 0, lerpf(0.30, -preview._gun_fore - 0.15, q / 8.0))
				var ab2 := n2 - h2
				var tt2 := clampf((gp2 - h2).dot(ab2) / ab2.length_squared(), 0.0, 1.0)
				mc = minf(mc, gp2.distance_to(h2 + ab2 * tt2))
			sw_min = minf(sw_min, mc); sw_max = maxf(sw_max, mc)
			var gb2: Basis = preview._gun.global_transform.basis.orthonormalized()
			var gp_pt: Vector3 = preview._gun.global_position - gb2.y * 0.045 - gb2.z * 0.010
			var fw: Vector3 = preview._gun.global_transform * Vector3(0, Weapons.fore_y_off("viper"), -preview._gun_fore)
			for side2 in ["Right", "Left"]:
				var hb2 := (skel.global_transform.basis * skel.get_bone_global_pose(skel.find_bone("mixamorig_" + side2 + "Hand")).basis).orthonormalized()
				var palm2: Vector3 = _bone_w(skel, "mixamorig_" + side2 + "Hand") + hb2.y * 0.052 + hb2.z * 0.010
				if side2 == "Right":
					rp_max = maxf(rp_max, palm2.distance_to(gp_pt))
				else:
					lp_max = maxf(lp_max, palm2.distance_to(fw))
					var tp: Array = []
					for j2 in range(1, 4):
						tp.append(_bone_w(skel, "mixamorig_LeftHandThumb" + str(j2)))
					var tip2: Vector3 = tp[2] + (tp[2] - tp[1]) * 0.85
					var rel2: Vector3 = tip2 - fw
					lt_max = maxf(lt_max, (rel2 - gb2.y * rel2.dot(gb2.y)).length())
			print("[BELOB] SWAY t=%.1f clear=%.3f" % [k * 0.5, mc])
		print("[BELOB] SWAYSUM clear_min=%.3f clear_max=%.3f rpalm_max=%.3f lpalm_max=%.3f lthumb_axis_max=%.3f" % [sw_min, sw_max, rp_max, lp_max, lt_max])
		preview._pose_t = 2.0
		await _wait(0.3)
		_cam.position = Vector3(0.50, 1.36, 3.05)
		_cam.look_at(Vector3(0, 1.02, 0))
		await _wait(0.2)
		await _shot("v66be-lobbygrip-full.png")
		_cam.fov = 28.0
		_cam.position = grip_w + Vector3(-0.42, 0.16, 0.62)
		_cam.look_at(grip_w)
		await _wait(0.2)
		await _shot("v66be-lobbygrip-right.png")
		_cam.position = fore_w + Vector3(-0.42, 0.16, 0.62)
		_cam.look_at(fore_w)
		await _wait(0.2)
		await _shot("v66be-lobbygrip-left.png")
		_cam.fov = 32.0
		_cam.position = Vector3(-2.6, 1.25, 1.15)
		_cam.look_at(Vector3(0, 1.05, 0))
		await _wait(0.2)
		await _shot("v66be-lobbygrip-side.png")

		# ---------- sneeze gate: two-hand viper must refuse ----------
		print("[BELOB] SNEEZE viper allowed=", preview.sneeze_allowed(),
			" debug=", preview.debug_sneeze())
		# pistol: allowed, sequence frames
		preview._build_gun("pistol")
		await _wait(0.7)
		print("[BELOB] SNEEZE pistol allowed=", preview.sneeze_allowed(),
			" debug=", preview.debug_sneeze())
		_cam.position = Vector3(0.35, 1.45, 2.15)
		_cam.look_at(Vector3(0, 1.25, 0))
		var marks := [0.10, 0.25, 0.45, 0.56, 0.70, 0.85]
		var elapsed := 0.0
		for i in range(marks.size()):
			var target: float = marks[i] * 3.6
			await _wait(maxf(0.05, target - elapsed))
			elapsed = target
			var lw := _bone_w(skel, "mixamorig_LeftHand")
			var pk: Vector3 = preview.to_global(preview.pocket_local())
			print("[BELOB] SNEEZE frame t=", marks[i], " beh=",
				preview._idle_beh, " tissue=",
				preview._tissue.visible if preview._tissue else false,
				" wrist_pocket=%.3f" % lw.distance_to(pk),
				" pocket_local=", preview.pocket_local().snapped(Vector3.ONE * 0.001))
			await _shot("v66be-sneeze-%d.png" % i)
		await _wait(1.2)
		print("[BELOB] SNEEZE done beh=", preview._idle_beh, " tissue=",
			preview._tissue.visible if preview._tissue else false)
		preview.queue_free()
		await _wait(0.3)

	# ---------- height lineup 1-9 ----------
	if _mode == "grip":
		print("[BELOB] DONE grip-only")
		get_tree().quit(0)
		return
	var tops := {}
	for ch in range(1, 10):
		var inst: Node3D = load(CharacterLook.model_path(ch)).instantiate()
		inst.scale = Vector3.ONE * CharacterLook.model_scale(ch)
		inst.position = Vector3((ch - 5) * 0.62, 0, 0)
		add_child(inst)
		var look := {"character": ch, "helmet_style": "none",
			"backpack_style": "none", "gloves_style": "none",
			"mask_style": "none", "cap_style": "none",
			"vest_style": "none"}
		CharacterLook.apply(inst, "woodland", Color(0.35, 0.4, 0.3),
			Color(0, 0, 0, 0), false, look)
		for n in inst.find_children("*", "AnimationPlayer", true, false):
			var anim := n as AnimationPlayer
			if anim.has_animation("idle"):
				anim.play("idle")
				anim.seek(0.4, true)
				anim.advance(0.0)
		await _wait(0.12)
		var top := -9.0
		var sole := 9.0
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or mi.mesh == null:
				continue
			var ab: AABB = mi.global_transform * mi.get_aabb()
			top = maxf(top, ab.position.y + ab.size.y)
			sole = minf(sole, ab.position.y)
		tops[ch] = top
		print("[BELOB] HEIGHT char%d scale=%.3f head_top=%.3f sole=%.3f"
			% [ch, CharacterLook.model_scale(ch), top, sole])
	_cam.fov = 34.0
	_cam.position = Vector3(0, 1.15, 6.4)
	_cam.look_at(Vector3(0, 0.95, 0))
	await _wait(0.25)
	await _shot("v66be-height-lineup.png")

	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[BELOB] DONE")
	get_tree().quit(0)
