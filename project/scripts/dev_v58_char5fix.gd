extends Node3D
# Child L (12 Dec): char5 hands/chest/feet/hair + collision proof.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v58_char5fix.tscn --resolution 1920x1080 -- v58l
const PreviewScript := preload("res://scripts/character_preview.gd")
var _cam: Camera3D
var _prefix := "v58l"

func _ready() -> void:
	seed(5805)
	get_tree().create_timer(300.0).timeout.connect(func() -> void: get_tree().quit(9))
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _prefix = args[0]
	var had := FileAccess.file_exists(GS.SAVE_PATH)
	var orig := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["style"] = "Realistic"
	GS.apply_graphics()
	GS.profile["character"] = 5
	GS.profile["inventory"]["equipped"] = {"helmet": "helm_none", "backpack": "bag_none",
		"gloves": "gloves_none", "mask": "mask_none", "cap": "cap_none",
		"shirt": "shirt_orig", "pants": "pants_orig", "boots": "boots_orig"}
	_stage()
	var mode: String = args[1] if args.size() > 1 else "all"
	if mode != "collide":
		await _preview_shots()
	if mode != "shots":
		await _collision()
	if had:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(orig); f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[L] DONE")
	get_tree().quit(0)

func _stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.15, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.73, 0.78, 0.84)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.04
	env.adjustment_contrast = 1.06
	we.environment = env
	add_child(we)
	for spec in [[Vector3(-40, -30, 0), 1.55, Color(1, 0.95, 0.87), true],
			[Vector3(-28, 138, 0), 0.85, Color(1, 0.84, 0.62), false],
			[Vector3(-18, 42, 0), 0.24, Color(0.74, 0.82, 0.94), false]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = spec[0]; l.light_energy = spec[1]
		l.light_color = spec[2]; l.shadow_enabled = spec[3]
		add_child(l)
	# TRUE floor y=0 (lobby yard plane sits at -0.10; sole must read here)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new(); plane.size = Vector2(40, 40)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.32, 0.30, 0.28); gm.roughness = 0.95
	ground.material_override = gm
	add_child(ground)
	_cam = Camera3D.new(); _cam.fov = 42.0
	add_child(_cam)

func _wait(s: float) -> void: await get_tree().create_timer(s).timeout

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[L] shot ", n, " err=", img.save_png("res://../screenshots/" + _prefix + "-" + n + ".png"))

func _skel_of(root: Node) -> Skeleton3D:
	for n in root.find_children("*", "Skeleton3D", true, false):
		return n
	return null

func _bone(skel: Skeleton3D, bn: String) -> Vector3:
	var b := skel.find_bone(bn)
	if b < 0: return Vector3(0, -99, 0)
	return (skel.global_transform * skel.get_bone_global_pose(b)).origin

func _measure(skel: Skeleton3D, tag: String) -> void:
	var lf := _bone(skel, "mixamorig_LeftFoot")
	var rf := _bone(skel, "mixamorig_RightFoot")
	var lt := _bone(skel, "mixamorig_LeftToeBase")
	var rt := _bone(skel, "mixamorig_RightToeBase")
	for bn in ["mixamorig_LeftArm", "mixamorig_LeftForeArm", "mixamorig_LeftHand", "mixamorig_RightArm", "mixamorig_RightForeArm"]:
		print("[L] BONE ", tag, " ", bn, " ", _bone(skel, bn))
	print("[L] MEASURE ", tag, " ankleL_y=%.3f ankleR_y=%.3f toeL_y=%.3f toeR_y=%.3f" % [lf.y, rf.y, lt.y, rt.y])
	for side in ["Left", "Right"]:
		var fa := _bone(skel, "mixamorig_" + side + "ForeArm")
		var ha := _bone(skel, "mixamorig_" + side + "Hand")
		var mid := _bone(skel, "mixamorig_" + side + "HandMiddle1")
		var v1 := (ha - fa).normalized()
		var v2 := (mid - ha).normalized()
		print("[L] WRIST ", tag, " ", side, " bend_deg=%.1f hand=%s mid=%s" % [
			rad_to_deg(v1.angle_to(v2)), str(ha.round()), str(mid.round())])

func _preview_shots() -> void:
	GS.settings["show_lobby_weapon"] = false
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	add_child(preview)
	await _wait(1.0)
	for n in preview.find_children("LifeRig", "", true, false):
		n.set("debug_look", Vector2.ZERO)
	# force relaxed lobby stance (idle alt), no gun: free hands natural
	preview.set("_idle_alt", true)
	preview.set("_relaxed_w", 1.0)
	preview.set("_idle_timer", 999.0)
	var anim: AnimationPlayer = null
	for n in preview.find_children("*", "AnimationPlayer", true, false):
		anim = n
	if anim and anim.has_animation("idle"):
		anim.play("idle")
	await _wait(1.2)
	var stack: Array = [preview]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			(n as MeshInstance3D).custom_aabb = AABB(Vector3(-400, -400, -400), Vector3(800, 800, 800))
			var mi := n as MeshInstance3D
			if mi.mesh:
				for si in range(mi.mesh.get_surface_count()):
					var m := mi.get_surface_override_material(si)
					if m == null: m = mi.mesh.surface_get_material(si)
					if m is StandardMaterial3D and (m as StandardMaterial3D).transparency != 0:
						print("[L] MAT ", mi.name, " surf", si, " ", m.resource_name,
							" transp=", (m as StandardMaterial3D).transparency,
							" thresh=", (m as StandardMaterial3D).alpha_scissor_threshold,
							" tex=", (m as StandardMaterial3D).albedo_texture.resource_path if (m as StandardMaterial3D).albedo_texture else "none",
							" vcol=", (m as StandardMaterial3D).vertex_color_use_as_albedo)
		for c in n.get_children(): stack.append(c)
	for n in preview.find_children("*", "MeshInstance3D", true, false):
		var mi2 := n as MeshInstance3D
		if mi2.mesh and mi2.skin:
			for si in range(mi2.mesh.get_surface_count()):
				var arr := mi2.mesh.surface_get_arrays(si)
				var nv: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() if arr[Mesh.ARRAY_VERTEX] else 0
				var nb: int = (arr[Mesh.ARRAY_BONES] as PackedInt32Array).size() if arr[Mesh.ARRAY_BONES] else 0
				if nb != nv * 4:
					print("[L] NOBONES ", mi2.name, " surf", si, " verts=", nv, " bones=", nb, " visible=", mi2.visible)
	var skel := _skel_of(preview)
	_measure(skel, "lobby-relaxed-nogun")
	_cam.fov = 42.0
	preview.rotation.y = -0.35
	_cam.position = Vector3(0, 1.05, 3.2); _cam.look_at(Vector3(0, 0.88, 0))
	await _wait(0.5); await _shot("char5-lobby-front")
	preview.rotation.y = PI / 2.0
	_cam.position = Vector3(0, 0.95, 3.2); _cam.look_at(Vector3(0, 0.85, 0))
	await _wait(0.5); await _shot("char5-lobby-side")
	_measure(skel, "lobby-side")
	# hands close (both, front)
	preview.rotation.y = 0.0
	_cam.fov = 30.0
	_cam.position = Vector3(0.0, 0.92, 2.1); _cam.look_at(Vector3(0.0, 0.80, 0))
	await _wait(0.5); await _shot("char5-hands")
	# chest close
	_cam.position = Vector3(0, 1.38, 1.35); _cam.look_at(Vector3(0, 1.28, 0))
	await _wait(0.5); await _shot("char5-chest")
	# face/hair close
	_cam.fov = 18.0
	preview.rotation.y = -0.3
	_cam.position = Vector3(0, 1.62, 1.7); _cam.look_at(Vector3(0, 1.58, 0))
	await _wait(0.5); await _shot("char5-face")
	# feet side close, floor y=0 visible
	preview.rotation.y = PI / 2.0
	_cam.fov = 32.0
	_cam.position = Vector3(0, 0.32, 1.7); _cam.look_at(Vector3(0, 0.14, 0))
	await _wait(0.5); await _shot("char5-feet-side")
	# clip foot-plant audit: toe/ankle min over each clip (model at origin)
	preview.rotation.y = PI / 2.0
	preview.set("_relaxed_w", 0.0)
	preview.set("_idle_alt", false)
	_cam.fov = 40.0
	_cam.position = Vector3(0, 0.95, 3.4); _cam.look_at(Vector3(0, 0.82, 0))
	for clip in ["walk", "run", "crouch_idle", "prone_idle"]:
		if not anim or not anim.has_animation(clip):
			print("[L] CLIP missing ", clip); continue
		anim.play(clip)
		var length: float = anim.get_animation(clip).length
		var min_toe := 99.0; var min_ankle := 99.0
		for k in range(9):
			anim.seek(length * k / 8.0, true)
			anim.advance(0.0)
			min_toe = minf(min_toe, minf(_bone(skel, "mixamorig_LeftToeBase").y,
				_bone(skel, "mixamorig_RightToeBase").y))
			min_ankle = minf(min_ankle, minf(_bone(skel, "mixamorig_LeftFoot").y,
				_bone(skel, "mixamorig_RightFoot").y))
		print("[L] CLIP ", clip, " min_toe_y=%.3f min_ankle_y=%.3f" % [min_toe, min_ankle])
		anim.seek(length * 0.35, true)
		await _wait(0.25)
		if clip in ["walk", "crouch_idle", "prone_idle"]:
			await _shot("char5-" + clip + "-side")
	remove_child(preview); preview.free()

func _box(pos: Vector3, size: Vector3, col: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1; body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = size
	cs.shape = bs; body.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm
	var m := StandardMaterial3D.new(); m.albedo_color = col; m.roughness = 0.85
	mi.material_override = m; body.add_child(mi)
	body.position = pos
	add_child(body)
	return body

func _drive(p: Player, vel: Vector3, seconds: float) -> float:
	# returns min gap between capsule surface and wall face x=2.0
	var min_gap := 99.0
	var steps := int(seconds * 60.0)
	for i in range(steps):
		await get_tree().physics_frame
		p.velocity = Vector3(vel.x, p.velocity.y - 14.0 / 60.0, vel.z)
		if p.is_on_floor() and p.velocity.y < 0.0:
			p.velocity.y = -0.5
		p.move_and_slide()
		min_gap = minf(min_gap, 2.0 - (p.global_position.x + 0.35))
	return min_gap

func _collision() -> void:
	# floor body + wall (face x=2) + container block + low crate
	_box(Vector3(0, -0.25, 0), Vector3(40, 0.5, 40), Color(0.3, 0.3, 0.3))
	_box(Vector3(2.25, 1.5, 0), Vector3(0.5, 3, 8), Color(0.45, 0.35, 0.3))
	_box(Vector3(2.6, 1.3, 6), Vector3(1.2, 2.6, 6), Color(0.3, 0.4, 0.45))
	var p := Player.new()
	p.setup(0, "TestL", "remote", 5, null)
	add_child(p)
	p.mode = "bot"
	p.set_physics_process(false)
	await _wait(0.3)
	for spec in [["walk", 2.2], ["run", 4.3], ["sprint", 6.6], ["slide-speed", 8.5]]:
		p.global_position = Vector3(-2, 0.1, 0)
		p.velocity = Vector3.ZERO
		p.stance = "stand"; p._apply_stance(true)
		await _wait(0.15)
		var gap := await _drive(p, Vector3(spec[1], 0, 0), 2.0)
		print("[L] COLLIDE ", spec[0], " x=%.3f min_gap=%.3f y=%.3f" % [
			p.global_position.x, gap, p.global_position.y])
	# diagonal into wall (corner slide, no tunnel)
	p.global_position = Vector3(-2, 0.1, -3)
	p.velocity = Vector3.ZERO
	await _wait(0.15)
	var gap2 := await _drive(p, Vector3(4.7, 0, 4.7), 2.0)
	print("[L] COLLIDE diagonal x=%.3f z=%.3f min_gap=%.3f" % [
		p.global_position.x, p.global_position.z, gap2])
	# crouch + prone into wall
	for stance in ["crouch", "prone"]:
		p.global_position = Vector3(-2, 0.1, 0)
		p.velocity = Vector3.ZERO
		p.stance = stance; p._apply_stance(true)
		await _wait(0.15)
		var g := await _drive(p, Vector3(3.0, 0, 0), 2.0)
		print("[L] COLLIDE ", stance, " x=%.3f min_gap=%.3f" % [p.global_position.x, g])
	p.stance = "stand"; p._apply_stance(true)
	# walk-near-wall screenshot: player beside wall, camera side
	p.global_position = Vector3(1.55, 0.02, 0)
	p.rotation.y = -PI / 2.0
	await _wait(0.4)
	_cam.fov = 40.0
	_cam.position = Vector3(0.4, 1.1, 3.6); _cam.look_at(Vector3(1.2, 0.85, 0))
	await _wait(0.4); await _shot("walk-near-wall")
	# container face drive (face x=2.0 at z=6)
	p.global_position = Vector3(-2, 0.1, 6)
	p.velocity = Vector3.ZERO
	await _wait(0.15)
	var g3 := await _drive(p, Vector3(6.6, 0, 0), 2.0)
	print("[L] COLLIDE container x=%.3f min_gap=%.3f" % [p.global_position.x, g3])
	p.queue_free()
