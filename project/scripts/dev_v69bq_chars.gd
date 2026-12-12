extends Node3D
# Child BQ character gate round (after v5.8): chars 5-9 big proof shots + clip
# foot-plant audit + rewearable-slot proof. No save writes (direct
# CharacterLook.apply with explicit look dicts).
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v69bq_chars.tscn --resolution 1920x1080 -- v69bq
var _cam: Camera3D
var _prefix := "v69bq"

func _ready() -> void:
	seed(6317)
	get_tree().create_timer(280.0).timeout.connect(func() -> void:
		print("[BQ] WATCHDOG"); get_tree().quit(9))
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _prefix = args[0]
	_stage()
	await _run()
	print("[BQ] DONE")
	get_tree().quit(0)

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
		add_child(l)
	# TRUE floor y=0 with a red datum line at sole level
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new(); plane.size = Vector2(40, 40)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.41, 0.39); gm.roughness = 0.95
	ground.material_override = gm
	add_child(ground)
	var datum := MeshInstance3D.new()
	var db := BoxMesh.new(); db.size = Vector3(3.0, 0.004, 0.012)
	datum.mesh = db
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.85, 0.12, 0.10); dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	datum.material_override = dm
	datum.position = Vector3(0, 0.002, 0.55)
	add_child(datum)
	_cam = Camera3D.new(); _cam.fov = 40.0
	add_child(_cam)

func _wait(s: float) -> void: await get_tree().create_timer(s).timeout

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[BQ] shot ", n, " err=", img.save_png(
		"res://../screenshots/" + _prefix + "-" + n + ".png"))

func _spawn(ch: int, extra := {}) -> Node3D:
	var inst: Node3D = load(CharacterLook.model_path(ch)).instantiate()
	add_child(inst)
	var look := {"character": ch, "helmet_style": "none",
		"backpack_style": "none", "gloves_style": "none",
		"mask_style": "none", "cap_style": "none"}
	for k in extra: look[k] = extra[k]
	CharacterLook.apply(inst, "woodland", Color(0.35, 0.4, 0.3),
		Color(0, 0, 0, 0), false, look)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).custom_aabb = AABB(
			Vector3(-400, -400, -400), Vector3(800, 800, 800))
	return inst

func _anim_of(inst: Node) -> AnimationPlayer:
	for n in inst.find_children("*", "AnimationPlayer", true, false):
		return n
	return null

func _skel_of(inst: Node) -> Skeleton3D:
	for n in inst.find_children("*", "Skeleton3D", true, false):
		return n
	return null

func _bone_y(skel: Skeleton3D, bn: String) -> float:
	var b := skel.find_bone(bn)
	if b < 0: return -99.0
	return (skel.global_transform * skel.get_bone_global_pose(b)).origin.y

func _pose(inst: Node3D, clip: String, phase: float) -> void:
	var anim := _anim_of(inst)
	if anim and anim.has_animation(clip):
		anim.play(clip)
		anim.seek(anim.get_animation(clip).length * phase, true)
		anim.advance(0.0)

func _audit(inst: Node3D, ch: int) -> void:
	var anim := _anim_of(inst)
	var skel := _skel_of(inst)
	for clip in ["idle", "ready_idle", "walk", "ready_walk", "run",
			"ready_run", "sprint", "ready_sprint", "crouch_idle",
			"ready_crouch_idle", "crouch_walk", "ready_crouch_walk",
			"prone_idle"]:
		if not anim or not anim.has_animation(clip):
			print("[BQ] CLIP char", ch, " ", clip, " MISSING")
			continue
		anim.play(clip)
		var length: float = anim.get_animation(clip).length
		var min_toe := 99.0; var min_ankle := 99.0; var min_hips := 99.0
		for k in range(25):
			anim.seek(length * k / 24.0, true)
			anim.advance(0.0)
			min_toe = minf(min_toe, minf(
				_bone_y(skel, "mixamorig_LeftToeBase"),
				_bone_y(skel, "mixamorig_RightToeBase")))
			min_ankle = minf(min_ankle, minf(
				_bone_y(skel, "mixamorig_LeftFoot"),
				_bone_y(skel, "mixamorig_RightFoot")))
			min_hips = minf(min_hips, _bone_y(skel, "mixamorig_Hips"))
		print("[BQ] CLIP char%d %s min_toe_y=%.3f min_ankle_y=%.3f min_hips_y=%.3f"
			% [ch, clip, min_toe, min_ankle, min_hips])


func _diag(ch: int) -> void:
	var inst := _spawn(ch)
	await _wait(0.2)
	_pose(inst, "idle", 0.25)
	await _wait(0.1)
	var skel := _skel_of(inst)
	print("[BQ] DIAG char", ch, " skel=", skel.name if skel else "none")
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		print("[BQ] MESH ", mi.name, " vis=", mi.visible, " surf=",
			mi.mesh.get_surface_count() if mi.mesh else -1,
			" aabb=", mi.get_aabb().position.snapped(Vector3.ONE*0.001),
			" size=", mi.get_aabb().size.snapped(Vector3.ONE*0.001))
		if ch == 5 and ("Strap" in mi.name or "Pauldron" in mi.name):
			var arrs := mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrs[Mesh.ARRAY_BONES]
			var wts: PackedFloat32Array = arrs[Mesh.ARRAY_WEIGHTS]
			var lo := Vector3(9,9,9); var hi := Vector3(-9,-9,-9)
			for v in verts: lo = lo.min(v); hi = hi.max(v)
			print("[BQ] PART ", mi.name, " verts=", verts.size(),
				" lo=", lo.snapped(Vector3.ONE*0.001),
				" hi=", hi.snapped(Vector3.ONE*0.001))
			if mi.skin and bones.size() >= 4:
				var tally := {}
				for i in range(verts.size()):
					for k in range(4):
						var bn: String = mi.skin.get_bind_name(bones[i*4+k])
						tally[bn] = float(tally.get(bn, 0.0)) + wts[i*4+k]
				for bn in tally:
					print("[BQ] WGT ", mi.name, " ", bn, " ",
						"%.2f" % (float(tally[bn]) / verts.size()))
	for side in ["Left", "Right"]:
		for bn in ["Hand", "HandIndex1", "HandIndex2", "HandMiddle1",
				"HandThumb1", "ForeArm"]:
			var full: String = "mixamorig_" + side + bn
			var b := skel.find_bone(full)
			if b < 0: continue
			var gp := skel.get_bone_global_pose(b)
			print("[BQ] BONE ", full, " pos=",
				gp.origin.snapped(Vector3.ONE*0.001),
				" x=", gp.basis.x.normalized().snapped(Vector3.ONE*0.01),
				" y=", gp.basis.y.normalized().snapped(Vector3.ONE*0.01),
				" z=", gp.basis.z.normalized().snapped(Vector3.ONE*0.01),
				" rest_pos=", skel.get_bone_rest(b).origin.snapped(Vector3.ONE*0.001))
	remove_child(inst); inst.free()
	await _wait(0.05)

func _run() -> void:
	var chars := [5, 6, 7, 8, 9]
	var cargs := OS.get_cmdline_user_args()
	var quick := cargs.size() > 2 and cargs[2] == "quick"  # AM subset proof
	if cargs.size() > 1:
		chars = []
		for a in cargs[1].split(","):
			chars.append(int(a))
	for ch in chars:
		if ch <= 4 or _prefix.ends_with("diag"):
			await _diag(ch)
			continue
		var inst := _spawn(ch)
		await _wait(0.18)
		_pose(inst, "idle", 0.25)
		await _wait(0.12)
		# full front 3/4
		inst.rotation.y = -0.32
		_cam.fov = 38.0
		_cam.position = Vector3(0, 1.08, 3.35)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.10); await _shot("char%d-full" % ch)
		# side
		inst.rotation.y = PI / 2.0
		_cam.position = Vector3(0, 1.02, 3.35)
		_cam.look_at(Vector3(0, 0.90, 0))
		if not quick:
			await _wait(0.10); await _shot("char%d-side" % ch)
		# face big
		inst.rotation.y = -0.30
		_cam.fov = 15.0
		_cam.position = Vector3(0, 1.70, 1.85)
		_cam.look_at(Vector3(0, 1.66, 0))
		if not quick:
			await _wait(0.10); await _shot("char%d-face" % ch)
		# child AI: straight front face (identity composite row)
		inst.rotation.y = 0.0
		_cam.fov = 15.0
		_cam.position = Vector3(0, 1.70, 1.85)
		_cam.look_at(Vector3(0, 1.66, 0))
		await _wait(0.10); await _shot("char%d-facefront" % ch)
		if ch == 9:
			_cam.fov = 13.0
			_cam.position = Vector3(0, 1.80, 1.35)
			_cam.look_at(Vector3(0, 1.76, 0))
			await _wait(0.10); await _shot("char9-fringe")
			# child AM: fringe -x side close (teeth side)
			inst.rotation.y = 0.38
			_cam.position = Vector3(-0.16, 1.82, 1.15)
			_cam.look_at(Vector3(-0.04, 1.77, 0))
			await _wait(0.10); await _shot("char9-fringeleft")
			inst.rotation.y = 0.0
		# side hairline closeup (bald patch / icicle proof)
		inst.rotation.y = PI / 2.0 - 0.35
		_cam.fov = 16.0
		_cam.position = Vector3(0, 1.74, 1.55)
		_cam.look_at(Vector3(0, 1.70, 0))
		if not quick:
			await _wait(0.10); await _shot("char%d-hairline" % ch)
		# feet side big, datum line visible
		inst.rotation.y = PI / 2.0
		_cam.fov = 30.0
		_cam.position = Vector3(0, 0.30, 1.55)
		_cam.look_at(Vector3(0, 0.13, 0))
		if not quick:
			await _wait(0.10); await _shot("char%d-feet" % ch)
		# child AA: chest + hands closeups every char
		inst.rotation.y = -0.25
		_cam.fov = 26.0
		_cam.position = Vector3(0, 1.36, 1.65)
		_cam.look_at(Vector3(0, 1.26, 0))
		await _wait(0.10); await _shot("char%d-chest" % ch)
		_cam.fov = 24.0
		_cam.position = Vector3(0.35, 1.05, 1.35)
		_cam.look_at(Vector3(0.30, 1.02, 0))
		if not quick:
			await _wait(0.10); await _shot("char%d-hands" % ch)
		inst.rotation.y = -0.45
		_cam.fov = 26.0
		_cam.position = Vector3(0, 0.72, 1.90)
		_cam.look_at(Vector3(0, 0.62, 0))
		if not quick:
			await _wait(0.10); await _shot("char%d-joints" % ch)
		if ch == 5:
			inst.rotation.y = -0.25
			_cam.fov = 26.0
			_cam.position = Vector3(0, 1.36, 1.65)
			_cam.look_at(Vector3(0, 1.26, 0))
			await _wait(0.10); await _shot("char5-chest")
			_cam.fov = 30.0
			_cam.position = Vector3(0, 0.95, 2.0)
			_cam.look_at(Vector3(0, 0.84, 0))
			if not quick:
				await _wait(0.10); await _shot("char5-hands")
			inst.rotation.y = PI - 0.3
			_cam.fov = 38.0
			_cam.position = Vector3(0, 1.08, 3.35)
			_cam.look_at(Vector3(0, 0.92, 0))
			if not quick:
				await _wait(0.10); await _shot("char5-back")
			inst.rotation.y = -0.55
			_cam.fov = 22.0
			_cam.position = Vector3(0.15, 1.48, 1.45)
			_cam.look_at(Vector3(0.12, 1.42, 0))
			if not quick:
				await _wait(0.10); await _shot("char5-arm")
			inst.rotation.y = -0.85
			_cam.fov = 20.0
			_cam.position = Vector3(0.25, 1.58, 1.25)
			_cam.look_at(Vector3(0.14, 1.50, 0))
			await _wait(0.10); await _shot("char5-shoulder")
			inst.rotation.y = -0.35
			_cam.fov = 20.0
			_cam.position = Vector3(0.20, 1.56, 1.30)
			_cam.look_at(Vector3(0.10, 1.48, 0))
			await _wait(0.10); await _shot("char5-shoulderfront")
		if ch == 5:
			inst.rotation.y = 0.0
			_cam.fov = 20.0
			_cam.position = Vector3(0, 1.58, 1.25)
			_cam.look_at(Vector3(0, 1.52, 0))
			await _wait(0.10); await _shot("char5-neckfront")
		if ch == 5:
			inst.rotation.y = 0.85
			_cam.fov = 16.0
			_cam.position = Vector3(0, 1.66, 1.30)
			_cam.look_at(Vector3(0, 1.60, 0))
			await _wait(0.10); await _shot("char5-jawside")
		if ch == 9:
			inst.rotation.y = -0.5
			_cam.fov = 18.0
			_cam.position = Vector3(0, 2.45, 1.05)
			_cam.look_at(Vector3(0, 1.78, 0))
			await _wait(0.10); await _shot("char9-crown")
			inst.rotation.y = PI / 2.0
			_cam.fov = 16.0
			_cam.position = Vector3(0, 1.78, 1.45)
			_cam.look_at(Vector3(0, 1.74, 0))
			await _wait(0.10); await _shot("char9-hairside")
			inst.rotation.y = PI
			await _wait(0.10); await _shot("char9-hairback")
			inst.rotation.y = -0.35
			_cam.fov = 22.0
			_cam.position = Vector3(0, 1.52, 1.35)
			_cam.look_at(Vector3(0, 1.47, 0))
			if not quick:
				await _wait(0.10); await _shot("char9-mask")
		# clip audit + action side shots (char5 + one sheet4)
		if ch in [5, 6] and not quick:
			_audit(inst, ch)
			inst.rotation.y = PI / 2.0
			_cam.fov = 40.0
			_cam.position = Vector3(0, 0.95, 3.5)
			_cam.look_at(Vector3(0, 0.82, 0))
			for clip in ["ready_walk", "ready_run", "ready_crouch_idle"]:
				_pose(inst, clip, 0.35)
				await _wait(0.12)
				await _shot("char%d-%s-side" % [ch, clip])
		remove_child(inst); inst.free()
		await _wait(0.08)
	# rewearable slots: same geometry, recoloured shirt/pants/boots
	for spec in [[5, Color(0.55, 0.10, 0.14), Color(0.08, 0.32, 0.34),
			Color(0.62, 0.48, 0.30)],
			[8, Color(0.10, 0.16, 0.45), Color(0.30, 0.30, 0.32),
			Color(0.12, 0.12, 0.13)]]:
		var inst2 := _spawn(spec[0], {"shirt_color": spec[1],
			"pants_color": spec[2], "boots_color": spec[3]})
		await _wait(0.18)
		_pose(inst2, "idle", 0.25)
		inst2.rotation.y = -0.32
		_cam.fov = 38.0
		_cam.position = Vector3(0, 1.08, 3.35)
		_cam.look_at(Vector3(0, 0.92, 0))
		await _wait(0.12)
		await _shot("char%d-rewear" % spec[0])
		remove_child(inst2); inst2.free()
