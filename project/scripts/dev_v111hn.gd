extends Node3D
# HN gate round: cloth geometry chars + rewear + height + lobby grip.
# lobby grip (Char5 viper, CA parity). No sweep.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v111hn.tscn \
#   --resolution 1600x900 -- v111hn-before chars|lobby
const PreviewScript := preload("res://scripts/character_preview.gd")
var _cam: Camera3D
var _prefix := "v111hn-before"
var _mode := "chars"

func _wait(s: float) -> void: await get_tree().create_timer(s).timeout

func _shot(n: String) -> void:
	_cam.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[HN] shot ", n, " err=", img.save_png(
		"res://../screenshots/" + _prefix + "-" + n + ".png"))

func _stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.58, 0.63, 0.70)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.79, 0.85)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.03
	env.adjustment_contrast = 1.05
	we.environment = env
	add_child(we)
	for spec in [[Vector3(-42, -32, 0), 1.5, Color(1, 0.95, 0.87), true],
			[Vector3(-25, 130, 0), 0.55, Color(1, 0.86, 0.66), false],
			[Vector3(-15, 45, 0), 0.22, Color(0.74, 0.82, 0.94), false]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = spec[0]; l.light_energy = spec[1]
		l.light_color = spec[2]; l.shadow_enabled = spec[3]
		if spec[3]:
			# DH: game shadow settings parity (environment_setup.gd
			# sun bias 0.06/0.9) -- harness default bias tee par
			# shadow-acne rib banata tha, game mein nahi hai
			l.shadow_bias = 0.06
			l.shadow_normal_bias = 0.9
			l.directional_shadow_mode = \
				DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			l.directional_shadow_blend_splits = true
			l.directional_shadow_max_distance = 80.0
			l.directional_shadow_split_1 = 0.12
			l.directional_shadow_split_2 = 0.32
			l.directional_shadow_split_3 = 0.62
		add_child(l)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new(); plane.size = Vector2(40, 40)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.41, 0.39); gm.roughness = 0.95
	ground.material_override = gm
	add_child(ground)
	_cam = Camera3D.new(); _cam.fov = 40.0
	add_child(_cam)

func _spawn(ch: int, extra := {}) -> Node3D:
	var inst: Node3D = load(CharacterLook.model_path(ch)).instantiate()
	inst.scale = Vector3.ONE * CharacterLook.model_scale(ch)
	add_child(inst)
	var look := {"character": ch, "helmet_style": "none",
		"backpack_style": "none", "gloves_style": "none",
		"mask_style": "none", "cap_style": "none", "vest_style": "none"}
	for k in extra: look[k] = extra[k]
	CharacterLook.apply(inst, "woodland", Color(0.35, 0.4, 0.3),
		Color(0, 0, 0, 0), false, look)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).custom_aabb = AABB(
			Vector3(-400, -400, -400), Vector3(800, 800, 800))
	return inst

func _pose(inst: Node3D, clip: String, phase: float) -> void:
	CharacterLook.ensure_shared_anims(inst)
	for n in inst.find_children("*", "AnimationPlayer", true, false):
		var anim := n as AnimationPlayer
		if anim.has_animation(clip):
			anim.play(clip)
			anim.seek(anim.get_animation(clip).length * phase, true)
			anim.advance(0.0)
			return

func _skel_of(root: Node) -> Skeleton3D:
	for n in root.find_children("*", "Skeleton3D", true, false):
		return n
	return null

func _bone_w(skel: Skeleton3D, bn: String) -> Vector3:
	var b := skel.find_bone(bn)
	return (skel.global_transform * skel.get_bone_global_pose(b)).origin

func _cam_at(pos: Vector3, look: Vector3, fov: float) -> void:
	_cam.fov = fov
	_cam.position = pos
	_cam.look_at(look)

func _ready() -> void:
	seed(7506)
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[HN] WATCHDOG"); get_tree().quit(9))
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _prefix = args[0]
	if args.size() > 1: _mode = args[1]
	_stage()
	if _mode == "diaghi4":
		await _run_diaghi4()
	elif _mode == "diaghi3":
		await _run_diaghi3()
	elif _mode == "diaghi2":
		await _run_diaghi2()
	elif _mode == "diaghi":
		await _run_diaghi()
	elif _mode == "diag5":
		await _run_diag5()
	elif _mode == "diag4":
		await _run_diag4()
	elif _mode == "diag3":
		await _run_diag3()
	elif _mode == "diag2":
		await _run_diag2()
	elif _mode == "diag":
		await _run_diag()
	elif _mode == "flap":
		await _run_flap()
	elif _mode == "blink":
		await _run_blink()
	elif _mode == "chars":
		await _run_chars()
	else:
		await _run_lobby()
	print("[HN] DONE ", _mode)
	get_tree().quit(0)

func _run_chars() -> void:
	for ch in [1, 5, 7, 8, 9]:
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		var lo := Vector3(9, 9, 9); var hi := Vector3(-9, -9, -9)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or mi.mesh == null: continue
			var ab: AABB = mi.global_transform * mi.get_aabb()
			lo = lo.min(ab.position); hi = hi.max(ab.position + ab.size)
		print("[HN] AABB char%d lo=%s hi=%s height=%.3f scale=%.3f" % [ch,
			lo.snapped(Vector3.ONE * 0.001), hi.snapped(Vector3.ONE * 0.001),
			hi.y - lo.y, CharacterLook.model_scale(ch)])
		inst.rotation.y = -0.32
		_cam_at(Vector3(0, 1.02, 3.15), Vector3(0, 0.88, 0), 38.0)
		await _wait(0.10); await _shot("char%d-full" % ch)
		inst.rotation.y = 0.0
		await _wait(0.06); await _shot("char%d-front" % ch)
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("char%d-face" % ch)
		_cam_at(Vector3(0, 1.30, 1.45), Vector3(0, 1.18, 0), 28.0)
		await _wait(0.08); await _shot("char%d-chest" % ch)
		_cam_at(Vector3(0, 0.55, 1.80), Vector3(0, 0.45, 0), 30.0)
		await _wait(0.08); await _shot("char%d-legs" % ch)
		inst.rotation.y = PI / 2.0
		_cam_at(Vector3(0, 1.02, 3.15), Vector3(0, 0.88, 0), 38.0)
		await _wait(0.08); await _shot("char%d-side" % ch)
		inst.rotation.y = PI - 0.3
		await _wait(0.08); await _shot("char%d-back" % ch)
		inst.rotation.y = -0.25
		await _wait(0.06)
		var skel := _skel_of(inst)
		var hw := _bone_w(skel, "mixamorig_RightHand")
		_cam_at(hw + Vector3(-0.16, 0.10, 0.52), hw + Vector3(0, -0.05, 0), 26.0)
		await _wait(0.08); await _shot("char%d-handR" % ch)
		remove_child(inst); inst.free()
		await _wait(0.08)
		# rewearable proof per char (shirt/pants/boots recolours)
		var inst2 := _spawn(ch, {"shirt_color": Color(0.55, 0.10, 0.14),
			"pants_color": Color(0.08, 0.32, 0.34),
			"boots_color": Color(0.62, 0.48, 0.30)})
		await _wait(0.18)
		_pose(inst2, "idle", 0.25)
		inst2.rotation.y = -0.32
		_cam_at(Vector3(0, 1.02, 3.15), Vector3(0, 0.88, 0), 38.0)
		await _wait(0.10); await _shot("char%d-rewear" % ch)
		remove_child(inst2); inst2.free()
		await _wait(0.08)
	# height lineup 1-9
	for ch in range(1, 10):
		var inst: Node3D = load(CharacterLook.model_path(ch)).instantiate()
		inst.scale = Vector3.ONE * CharacterLook.model_scale(ch)
		inst.position = Vector3((ch - 5) * 0.62, 0, 0)
		add_child(inst)
		var look := {"character": ch, "helmet_style": "none",
			"backpack_style": "none", "gloves_style": "none",
			"mask_style": "none", "cap_style": "none", "vest_style": "none"}
		CharacterLook.apply(inst, "woodland", Color(0.35, 0.4, 0.3),
			Color(0, 0, 0, 0), false, look)
		_pose(inst, "idle", 0.2)
		await _wait(0.10)
		var top := -9.0; var sole := 9.0
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or mi.mesh == null: continue
			var ab: AABB = mi.global_transform * mi.get_aabb()
			top = maxf(top, ab.position.y + ab.size.y)
			sole = minf(sole, ab.position.y)
		print("[HN] HEIGHT char%d scale=%.3f head_top=%.3f sole=%.3f" % [ch,
			CharacterLook.model_scale(ch), top, sole])
	_cam_at(Vector3(0, 1.15, 6.4), Vector3(0, 0.95, 0), 34.0)
	await _wait(0.25)
	await _shot("height-lineup")

func _grip_line(preview: Node3D, skel: Skeleton3D, tag: String) -> void:
	for side0 in ["Right", "Left"]:
		var sh := _bone_w(skel, "mixamorig_" + side0 + "Arm")
		var el := _bone_w(skel, "mixamorig_" + side0 + "ForeArm")
		var wr := _bone_w(skel, "mixamorig_" + side0 + "Hand")
		var mk := _bone_w(skel, "mixamorig_" + side0 + "HandMiddle1")
		print("[HN] RIG %s %s upper=%.0fmm fore=%.0fmm wrist_knuckle=%.0fmm" % [tag, side0, sh.distance_to(el)*1000.0, el.distance_to(wr)*1000.0, wr.distance_to(mk)*1000.0])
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
		var line := ""
		for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
			var pts: Array = []
			for j in range(1, 4):
				pts.append(_bone_w(skel, "mixamorig_" + side
					+ "Hand" + finger + str(j)))
			var tip: Vector3 = pts[2] + (pts[2] - pts[1]) * 0.85
			var rel: Vector3 = tip - apt
			var bend := rad_to_deg((pts[1] - pts[0]).normalized().angle_to(
				(pts[2] - pts[1]).normalized()))
			var axis_d: float = (rel - gb.y * rel.dot(gb.y)).length()
			line += " %s=%.0fmm/%.0fdeg" % [finger.left(3), axis_d * 1000.0, bend]
		print("[HN] GRIP %s %s palm=%.0fmm tips%s" % [tag, side,
			palm.distance_to(apt) * 1000.0, line])

func _run_lobby() -> void:
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = int(_mode.substr(5)) if _mode.length() > 5 else 5
	GS.apply_graphics()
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
	_grip_line(preview, skel, "base")
	# GV deterministic sweep: _process adds real delta to _pose_t, so
	# timer-based sampling phase drifted with frame load (clear_min
	# variance .177-.214, grip geometry untouched). Freeze auto
	# process, step _process(0) manually at exact _pose_t values.
	preview.set_process(false)
	preview._relaxed_w = 1.0
	preview._roll_phase = 0.0
	preview._roll_timer = 999.0
	if preview._anim:
		preview._anim.play("idle")
		preview._anim.seek(1.0, true)
		preview._anim.pause()
	var sw_min := 99.0; var rp_max := 0.0
	var lp_max := 0.0; var lt_max := 0.0
	for k in range(31):
		preview._pose_t = k * 0.5
		preview._process(0.0)
		await RenderingServer.frame_post_draw
		var h2 := _bone_w(skel, "mixamorig_Hips")
		var n2 := _bone_w(skel, "mixamorig_Neck")
		var mc := 99.0
		for q in range(9):
			var gp2: Vector3 = preview._gun.global_transform \
				* Vector3(0, 0, lerpf(0.30, -preview._gun_fore - 0.15, q / 8.0))
			var ab2 := n2 - h2
			var tt2 := clampf((gp2 - h2).dot(ab2) / ab2.length_squared(), 0.0, 1.0)
			mc = minf(mc, gp2.distance_to(h2 + ab2 * tt2))
		sw_min = minf(sw_min, mc)
		print("[HN] SWAYSTEP k=%d t=%.1f clear=%.3f relaxed=%.3f" % [k, preview._pose_t, mc, preview._relaxed_w])
		var gb2: Basis = preview._gun.global_transform.basis.orthonormalized()
		var gp_pt: Vector3 = preview._gun.global_position \
			- gb2.y * 0.045 - gb2.z * 0.010
		var fw: Vector3 = preview._gun.global_transform \
			* Vector3(0, Weapons.fore_y_off("viper"), -preview._gun_fore)
		for side2 in ["Right", "Left"]:
			var hb2 := (skel.global_transform.basis * skel.get_bone_global_pose(
				skel.find_bone("mixamorig_" + side2 + "Hand")).basis).orthonormalized()
			var palm2: Vector3 = _bone_w(skel, "mixamorig_" + side2 + "Hand") \
				+ hb2.y * 0.052 + hb2.z * 0.010
			if side2 == "Right":
				rp_max = maxf(rp_max, palm2.distance_to(gp_pt))
			else:
				lp_max = maxf(lp_max, palm2.distance_to(fw))
				var tp: Array = []
				for j2 in range(1, 4):
					tp.append(_bone_w(skel, "mixamorig_LeftHandThumb" + str(j2)))
				var tip2: Vector3 = tp[2] + (tp[2] - tp[1]) * 0.85
				var rel2: Vector3 = tip2 - fw
				lt_max = maxf(lt_max,
					(rel2 - gb2.y * rel2.dot(gb2.y)).length())
	print("[HN] SWAYSUM clear_min=%.3f rpalm_max=%.0fmm lpalm_max=%.0fmm lthumb_axis_max=%.0fmm"
		% [sw_min, rp_max * 1000.0, lp_max * 1000.0, lt_max * 1000.0])
	preview._pose_t = 2.0
	preview._process(0.0)
	await RenderingServer.frame_post_draw
	if preview._anim: preview._anim.play()
	preview.set_process(true)
	await _wait(0.3)
	_grip_line(preview, skel, "final")
	var grip_w: Vector3 = preview._gun.global_position
	var fore_w: Vector3 = preview._gun.global_transform \
		* Vector3(0, Weapons.fore_y_off("viper"), -preview._gun_fore)
	_cam_at(Vector3(0.50, 1.36, 3.05), Vector3(0, 1.02, 0), 32.0)
	await _wait(0.2); await _shot("lobby-full")
	_cam_at(grip_w + Vector3(-0.42, 0.16, 0.62), grip_w, 28.0)
	await _wait(0.2); await _shot("lobby-right")
	_cam_at(fore_w + Vector3(-0.42, 0.16, 0.62), fore_w, 28.0)
	await _wait(0.2); await _shot("lobby-left")
	preview.queue_free()
	await _wait(0.3)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))

func _run_diag() -> void:
	# HG slit/tab source hunt: hide prim groups, face cam identical
	var sets := [
		[5, "none", []], [5, "noeye", ["Char5EyeL","Char5EyeR","Char5PupilL","Char5PupilR"]],
		[5, "nolid", ["Char5LidL","Char5LidR","Char5LashL","Char5LashR","Char5BrowL","Char5BrowR"]],
		[5, "nocards", ["Char5Cards"]], [5, "noscalp", ["Char5Scalp"]],
		[5, "nohair", ["Char5Hair"]], [5, "nohead", ["Char5Head"]],
		[7, "none", []], [7, "nocards", ["Char7Cards"]],
		[7, "noscalp", ["Char7Scalp"]], [7, "nohair", ["Char7Hair"]],
		[1, "none", []]]
	for spec in sets:
		var ch: int = spec[0]
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		var cnt := 0
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			if (n as Node).name in spec[2]:
				(n as MeshInstance3D).visible = false; cnt += 1
		print("[HN] diag char%d hide %s matched=%d" % [ch, spec[1], cnt])
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diag-char%d-%s" % [ch, spec[1]])
		remove_child(inst); inst.free()
		await _wait(0.08)
	# shadow-off variant char7 + char5 (tab/slit = shadow?)
	for ch in [7, 5]:
		for n in get_children():
			if n is DirectionalLight3D:
				(n as DirectionalLight3D).shadow_enabled = false
		var inst2 := _spawn(ch)
		await _wait(0.18)
		_pose(inst2, "idle", 0.25)
		await _wait(0.12)
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diag-char%d-noshadow" % ch)
		remove_child(inst2); inst2.free()
		await _wait(0.08)

func _run_diag2() -> void:
	# HG2: slit = hole vs shading; only-hair-layer + unshaded override
	var sets := [
		[5, "onlyhair", ["Char5Hair"], false],
		[5, "onlyscalp", ["Char5Scalp"], false],
		[5, "onlycards", ["Char5Cards"], false],
		[5, "hairlayers-unshaded", ["Char5Hair","Char5Scalp","Char5Cards"], true],
		[7, "nocards", [], false],
		[7, "onlycards", ["Char7Cards"], false]]
	for spec in sets:
		var ch: int = spec[0]
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if spec[1] == "nocards":
				if (n as Node).name == "Char7Cards": mi.visible = false
			elif not ((n as Node).name in spec[2]):
				mi.visible = false
			elif spec[3]:
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.albedo_color = Color(0.8, 0.1, 0.1)
				mi.material_override = m
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diag2-char%d-%s" % [ch, spec[1]])
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_diag3() -> void:
	for ch in [5, 7]:
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.visible:
				print("[HN] diag3 char%d visible %s" % [ch, (n as Node).name])
		# keep only hair-ish by substring, unshaded red
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi2 := n as MeshInstance3D
			var nm := String((n as Node).name)
			if nm.contains("Hair") or nm.contains("Scalp") or nm.contains("Cards"):
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.albedo_color = Color(0.8, 0.1, 0.1)
				mi2.material_override = m
				mi2.visible = true
			else:
				mi2.visible = false
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diag3-char%d-haironly-unshaded" % ch)
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_diag4() -> void:
	# raw GLB (no CharacterLook merge): prim hide asal mein kaam kare
	var sets := [
		[5, "raw-none", []], [5, "raw-noeye", ["Char5EyeL","Char5EyeR","Char5PupilL","Char5PupilR"]],
		[5, "raw-nolidbrow", ["Char5LidL","Char5LidR","Char5LashL","Char5LashR","Char5BrowL","Char5BrowR"]],
		[5, "raw-nohairlayers", ["Char5Hair","Char5Scalp","Char5Cards"]],
		[5, "raw-onlyhair", ["ONLY:Char5Hair"]],
		[7, "raw-none", []], [7, "raw-nocards", ["Char7Cards"]],
		[7, "raw-nohairlayers", ["Char7Hair","Char7Scalp","Char7Cards"]]]
	for spec in sets:
		var ch: int = spec[0]
		var inst: Node3D = load(CharacterLook.model_path(ch)).instantiate()
		inst.scale = Vector3.ONE * CharacterLook.model_scale(ch)
		add_child(inst)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			(n as MeshInstance3D).custom_aabb = AABB(Vector3(-400,-400,-400), Vector3(800,800,800))
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		var only := ""
		for h in spec[2]:
			if String(h).begins_with("ONLY:"): only = String(h).substr(5)
		var cnt := 0
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var nm := String((n as Node).name)
			if only != "":
				(n as MeshInstance3D).visible = (nm == only)
				if nm == only: cnt += 1
			elif nm in spec[2]:
				(n as MeshInstance3D).visible = false; cnt += 1
		print("[HN] diag4 char%d %s matched=%d" % [ch, spec[1], cnt])
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diag4-char%d-%s" % [ch, spec[1]])
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_diag5() -> void:
	# merged-body surface hunt: hide one surface at a time (Char5 slit, Char7 X)
	for ch in [5, 7]:
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		var merged: MeshInstance3D = null
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			if String((n as Node).name) == "PerfMergedBody":
				merged = n as MeshInstance3D
		var mesh := merged.mesh as ArrayMesh
		var ns := mesh.get_surface_count()
		print("[HN] diag5 char%d surfaces=%d" % [ch, ns])
		for si in range(ns):
			var mat := mesh.surface_get_material(si) as StandardMaterial3D
			var tex := ""
			if mat and mat.albedo_texture:
				tex = mat.albedo_texture.resource_path.get_file()
			var arrays := mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var lo := Vector3(9,9,9); var hi := Vector3(-9,-9,-9)
			for v in verts:
				lo = lo.min(v); hi = hi.max(v)
			print("[HN] diag5 char%d surf%d tex=%s rough=%.2f spec=%.2f trans=%d v=%d y[%.3f,%.3f] z[%.3f,%.3f]" % [ch, si, tex, mat.roughness if mat else -1.0, mat.metallic_specular if mat else -1.0, mat.transparency if mat else -1, verts.size(), lo.y, hi.y, lo.z, hi.z])
		for hide in range(-1, ns):
			var nm := ArrayMesh.new()
			for si in range(ns):
				if si == hide: continue
				nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.surface_get_arrays(si))
				nm.surface_set_material(nm.get_surface_count() - 1, mesh.surface_get_material(si))
			merged.mesh = nm
			_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
			await _wait(0.06); await _shot("diag5-char%d-hide%d" % [ch, hide])
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_flap() -> void:
	for hide in ["colorcode"]:
		var inst: Node3D = load(CharacterLook.model_path(1)).instantiate()
		inst.scale = Vector3.ONE * CharacterLook.model_scale(1)
		add_child(inst)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			(n as MeshInstance3D).custom_aabb = AABB(Vector3(-400,-400,-400), Vector3(800,800,800))
			(n as MeshInstance3D).visible = (n as Node).name.begins_with("Char1")
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		var cols := {"Char1Body": Color(0.8,0.2,0.2), "Char1Detail_TeeWhite": Color(0.2,0.8,0.2), "Char1Collar": Color(0.2,0.2,0.9), "Char1Detail_Black": Color(0.9,0.8,0.1), "Char1Detail_DenimDark": Color(0.9,0.2,0.9)}
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			if cols.has((n as Node).name):
				var m := StandardMaterial3D.new()
				m.albedo_color = cols[(n as Node).name]
				(n as MeshInstance3D).material_override = m
		if hide != "none" and hide != "colorcode":
			var cnt := 0
			for n in inst.find_children("*", "MeshInstance3D", true, false):
				if hide == "LIST" and (n as MeshInstance3D).visible:
					print("[HN] visible ", (n as Node).name)
				if (n as Node).name in hide.split("+"):
					(n as MeshInstance3D).visible = false
					cnt += 1
			print("[HN] flap hide ", hide, " matched=", cnt)
		_cam_at(Vector3(0, 1.30, 1.45), Vector3(0, 1.18, 0), 28.0)
		await _wait(0.08); await _shot("flap-hide-" + hide)
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_diaghi() -> void:
	# HI slit source: unshaded merged / shadow off / sun moved / raw
	for variant in ["base", "noshadow", "sunmove", "unshaded"]:
		for ch in [5, 7]:
			for n in get_children():
				if n is DirectionalLight3D:
					var l := n as DirectionalLight3D
					l.shadow_enabled = variant != "noshadow"
					if variant == "sunmove":
						l.rotation_degrees = Vector3(-42, 60, 0)
			var inst := _spawn(ch)
			await _wait(0.18)
			_pose(inst, "idle", 0.25)
			await _wait(0.12)
			if variant == "unshaded":
				for n in inst.find_children("*", "MeshInstance3D", true, false):
					var mi := n as MeshInstance3D
					if mi.mesh == null: continue
					for si in range(mi.mesh.get_surface_count()):
						var m := StandardMaterial3D.new()
						m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
						m.albedo_color = Color(0.45, 0.3, 0.2)
						mi.set_surface_override_material(si, m)
			_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
			await _wait(0.08); await _shot("diaghi-char%d-%s" % [ch, variant])
			remove_child(inst); inst.free()
			await _wait(0.08)

func _run_diaghi2() -> void:
	for variant in ["hairred", "hairmatte", "onlyhair"]:
		var inst := _spawn(5)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null: continue
			for si in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(si) as StandardMaterial3D
				var tex := ""
				if mat and mat.albedo_texture:
					tex = mat.albedo_texture.resource_path.get_file()
				var is_hair := tex.begins_with("vit_hair")
				if variant == "onlyhair" and not is_hair:
					var m0 := StandardMaterial3D.new()
					m0.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					m0.albedo_color = Color(0.1, 0.1, 0.9)
					mi.set_surface_override_material(si, m0)
				elif is_hair and variant == "hairred":
					var m := StandardMaterial3D.new()
					m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					m.albedo_color = Color(0.8, 0.1, 0.1)
					m.cull_mode = BaseMaterial3D.CULL_DISABLED
					mi.set_surface_override_material(si, m)
				elif is_hair and variant == "hairmatte":
					var m2 := StandardMaterial3D.new()
					m2.albedo_color = Color(0.2, 0.12, 0.08)
					m2.roughness = 1.0
					m2.metallic_specular = 0.0
					m2.cull_mode = BaseMaterial3D.CULL_DISABLED
					mi.set_surface_override_material(si, m2)
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diaghi2-char5-%s" % variant)
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_diaghi3() -> void:
	var inst0 := _spawn(5)
	await _wait(0.18)
	for n in inst0.find_children("*", "MeshInstance3D", true, false):
		var mi0 := n as MeshInstance3D
		print("[HN] diaghi3 node ", mi0.name, " visible=", mi0.visible,
			" surfaces=", mi0.mesh.get_surface_count() if mi0.mesh else -1)
	remove_child(inst0); inst0.free()
	await _wait(0.08)
	for hide in ["none", "NailMeshL", "NailMeshR", "Nails", "HandMeshL", "HandMeshR", "ForearmTubeL"]:
		var inst := _spawn(5)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		var cnt := 0
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var nm := String((n as Node).name)
			if hide == "Nails" and nm.begins_with("Nail"):
				(n as MeshInstance3D).visible = false; cnt += 1
			elif nm == hide:
				(n as MeshInstance3D).visible = false; cnt += 1
		print("[HN] diaghi3 hide ", hide, " matched=", cnt)
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diaghi3-char5-%s" % hide)
		remove_child(inst); inst.free()
		await _wait(0.08)

func _run_diaghi4() -> void:
	for ch in [5, 7]:
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		for n in inst.find_children("*", "AnimationPlayer", true, false):
			(n as AnimationPlayer).pause()
		await _wait(0.12)
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("diaghi4-char%d-base" % ch)
		for hide in ["Nails", "LOD1", "LOD2", "Merged", "Gear"]:
			for n in inst.find_children("*", "MeshInstance3D", true, false):
				var nm := String((n as Node).name)
				var mi := n as MeshInstance3D
				if hide == "Nails" and nm.begins_with("Nail"):
					mi.visible = false
				elif hide == "LOD1" and nm == "PerfMergedBodyLOD1":
					mi.visible = false
				elif hide == "LOD2" and nm == "PerfMergedBodyLOD2":
					mi.visible = false
				elif hide == "Merged" and nm == "PerfMergedBody":
					mi.visible = false
				elif hide == "Gear" and nm.begins_with("@"):
					mi.visible = false
			await _wait(0.08); await _shot("diaghi4-char%d-no%s" % [ch, hide])
		remove_child(inst); inst.free()
		await _wait(0.08)


func _run_blink() -> void:
	# HJ blink lid verify sab chars: open + debug_blink closed, idle pose
	for ch in range(1, 10):
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		_cam_at(Vector3(0.06, 1.62, 1.02), Vector3(0, 1.55, 0), 26.0)
		await _wait(0.08); await _shot("blink-char%d-open" % ch)
		for n in inst.find_children("LifeRig", "", true, false):
			n.set("debug_blink", true)
		await _wait(0.35); await _shot("blink-char%d-closed" % ch)
		remove_child(inst); inst.free()
		await _wait(0.08)
