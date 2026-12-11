extends Node3D
# Lobby/inventory character preview: selected approved character (v2.4,
# GS.profile["character"] 1-4) + gun in HAND only (no back gun, no soldier
# helmet/backpack), gun-skin tint, emote tweens.
# Reads equipment from GS (inventory_data.gd catalog). Rotate via rotation.y
# from the owning screen (drag / auto-rotate).

const InventoryData := preload("res://scripts/inventory_data.gd")

var _soldier: Node3D
var _gun: Node3D
var _helmet: Node3D
var _backpack: Node3D
var _base_albedo := {}  # "instanceid:surface" -> Color (untinted)
var _emote_tween: Tween
var _skel: Skeleton3D
var _bone_rh := -1
var _bone_lh := -1
var _anim: AnimationPlayer
var _idle_timer := 7.0
var _idle_alt := false
# v2.5 procedural emotes (bone offsets over the idle clip; gun hidden
# while emoting, PUBG lobby style)
var _emote_style := ""
var _emote_t := 0.0
var _emote_dur := 0.0
var _emote_applied := {}  # bone -> [base_quat, applied_quat]
var _bones := {}

func _ready() -> void:
	process_priority = 110  # gun plants after LifeRig idle-life (100)
	_soldier = Node3D.new()
	add_child(_soldier)
	var packed = load("res://assets/models_v03/soldier_realistic.glb")
	if packed:
		var inst: Node3D = packed.instantiate()
		inst.scale = Vector3.ONE * 0.92
		_soldier.add_child(inst)
		_anim = _find_anim(inst)
		if _anim:
			for clip in ["ready_idle", "idle"]:
				if _anim.has_animation(clip):
					_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
			if _anim.has_animation("ready_idle"):
				_anim.play("ready_idle")
	_gun = Node3D.new()
	add_child(_gun)
	# gun built grip-at-origin, barrel -Z (same convention as player.gd);
	# _process then plants the grip in the right hand along the hand line
	var gun_packed = load("res://assets/models_v03/gun_m4a1_world.glb")
	if gun_packed:
		var gun: Node3D = gun_packed.instantiate()
		var data := Weapons.get_data("viper")
		var aabb := _model_aabb(gun)
		var grip := aabb.position + Vector3(aabb.size.x * float(data["grip_frac"]),
			aabb.size.y * 0.45, aabb.size.z * 0.5)
		var offset := Node3D.new()
		offset.position = -grip
		offset.add_child(gun)
		var orient := Node3D.new()
		orient.rotation.y = float(data["view_rot_y"])
		orient.scale = Vector3.ONE * float(data["view_scale"])
		orient.add_child(offset)
		_gun.add_child(orient)
	for n in _soldier.find_children("*", "Skeleton3D", true, false):
		_skel = n
	if _skel:
		_bone_rh = _skel.find_bone("mixamorig_RightHand")
		_bone_lh = _skel.find_bone("mixamorig_LeftHand")
		for bn in ["mixamorig_RightArm", "mixamorig_LeftArm",
				"mixamorig_RightForeArm", "mixamorig_LeftForeArm",
				"mixamorig_Head", "mixamorig_Spine2", "mixamorig_Hips"]:
			_bones[bn] = _skel.find_bone(bn)
	_build_stage()
	_helmet = Node3D.new()
	add_child(_helmet)
	_backpack = Node3D.new()
	add_child(_backpack)
	apply_equipment()

const OUTFIT_CAMO := {"teal": "woodland", "sand": "desert", "charcoal": "dark",
	"orange": "desert", "crimson": "woodland", "violet": "dark"}

func _process(delta: float) -> void:
	# lobby idle variants: alternate ready-idle with the longer relaxed
	# idle clip; LifeRig layers breathing/head-look/blink/inspect on top
	if _anim and _emote_style == "" and (_emote_tween == null
			or not _emote_tween.is_valid() or not _emote_tween.is_running()):
		_idle_timer -= delta
		if _idle_timer <= 0.0:
			_idle_timer = randf_range(6.0, 10.0)
			_idle_alt = not _idle_alt
			var clip := "idle" if _idle_alt else "ready_idle"
			if _anim.has_animation(clip) and _anim.current_animation != clip:
				_anim.play(clip, 0.45)
	if _emote_style != "":
		_process_emote(delta)
	# both hands on the gun: grip in right hand, barrel along hand line
	if _skel == null or _bone_rh < 0 or _gun == null:
		return
	var rh := to_local((_skel.global_transform
		* _skel.get_bone_global_pose(_bone_rh)).origin)
	var lh := to_local((_skel.global_transform
		* _skel.get_bone_global_pose(_bone_lh)).origin)
	var dir := (lh - rh).normalized()
	if dir.length() < 0.5:
		return
	var z_axis := -dir
	var x_axis := Vector3.UP.cross(z_axis).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	_gun.transform = Transform3D(Basis(x_axis, y_axis, z_axis),
		rh + dir * 0.015 + Vector3(0, 0.012, 0))

func _model_aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != root:
			xf = xf * (n as Node3D).transform
		if n is MeshInstance3D:
			var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
			result = ab if first else result.merge(ab)
			first = false
		for c in n.get_children():
			stack.append([c, xf])
	return result

func apply_equipment() -> void:
	var variant: String = OUTFIT_CAMO.get(String(GS.profile.get("outfit", "teal")), "woodland")
	# v2.5: same equipped-items resolution as the match human, so lobby
	# preview == in-match look (shirt/pants/boots colours, gloves/mask/
	# cap/helmet/backpack geometry).
	var look := CharacterLook.look_from_items(CharacterLook.equipped_items())
	var pack_color: Color = look.get("backpack_color", Color(0, 0, 0, 0))
	CharacterLook.apply(_soldier, variant, GS.outfit_color(), pack_color, true, look)
	var skin := InventoryData.get_item(GS.inventory_equipped("gun_skin"))
	_tint(_gun, skin.get("color", Color.WHITE))

func _tint(root: Node, tint: Color) -> void:
	if root == null:
		return
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var key := str(mi.get_instance_id()) + ":" + str(s)
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			if not (mat is StandardMaterial3D):
				continue
			if not _base_albedo.has(key):
				_base_albedo[key] = (mat as StandardMaterial3D).albedo_color
			var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			var base: Color = _base_albedo[key]
			dup.albedo_color = Color(base.r * tint.r, base.g * tint.g, base.b * tint.b, base.a)
			mi.set_surface_override_material(s, dup)

func _mat(color: Color, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	m.roughness = 0.65
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, alpha := 1.0, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = _mat(color, alpha)
	parent.add_child(mi)
	return mi

func _clear(node: Node3D) -> void:
	for c in node.get_children():
		c.queue_free()

func _build_helmet(_item: Dictionary) -> void:
	# v0.8: helmet variants (dome/cap/boonie/bare/visor plate) are real
	# geometry toggled by CharacterLook.apply via the look dict above
	_clear(_helmet)

func _build_backpack(_item: Dictionary) -> void:
	# v0.4.0: backpack is bone-attached in CharacterLook (always on the
	# back, follows animation); equipped colour passed in apply_equipment.
	_clear(_backpack)

const EMOTE_DUR := {"wave": 2.2, "dance": 2.8, "spin": 1.3,
	"jump": 1.5, "bow": 1.7}

func play_emote(style: String) -> void:
	if _emote_tween and _emote_tween.is_valid():
		_emote_tween.kill()
	position.y = 0.0
	rotation.x = 0.0
	rotation.z = 0.0
	_emote_style = style if EMOTE_DUR.has(style) else "wave"
	_emote_t = 0.0
	_emote_dur = float(EMOTE_DUR[_emote_style])
	_emote_applied.clear()
	if _gun:
		_gun.visible = false  # hands free for the gesture
	if _emote_style != "wave":
		_emote_tween = create_tween()
	match _emote_style:
		"spin":
			_emote_tween.tween_property(self, "rotation:y", rotation.y + TAU, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		"jump":
			for i in range(2):
				_emote_tween.tween_property(self, "position:y", 0.34, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				_emote_tween.tween_property(self, "position:y", 0.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"bow":
			_emote_tween.tween_property(self, "rotation:x", 0.42, 0.5)
			_emote_tween.tween_interval(0.3)
			_emote_tween.tween_property(self, "rotation:x", 0.0, 0.5)
		"dance":
			_emote_tween.tween_property(self, "rotation:y", rotation.y + TAU, 2.6).set_trans(Tween.TRANS_SINE)

func _emote_bone(bone_name: String, offset: Quaternion) -> void:
	if _skel == null:
		return
	var bone: int = int(_bones.get(bone_name, -1))
	if bone < 0:
		return
	var cur := _skel.get_bone_pose_rotation(bone)
	var base := cur
	if _emote_applied.has(bone):
		var rec: Array = _emote_applied[bone]
		if absf(cur.dot(rec[1])) > 0.99999:
			base = rec[0]
	var applied := base * offset
	_skel.set_bone_pose_rotation(bone, applied)
	_emote_applied[bone] = [base, applied]

func _process_emote(delta: float) -> void:
	_emote_t += delta
	var t := _emote_t
	if t >= _emote_dur:
		_emote_style = ""
		_emote_applied.clear()
		position.y = 0.0
		if _gun:
			_gun.visible = true
		return
	# smooth in/out envelope so gestures blend with the idle clip
	var env := clampf(minf(t / 0.28, (_emote_dur - t) / 0.35), 0.0, 1.0)
	env = env * env * (3.0 - 2.0 * env)
	match _emote_style:
		"wave":
			# right arm up beside the head, forearm waving side to side
			_emote_bone("mixamorig_RightArm",
				Quaternion(Vector3(0, 0, 1), -2.35 * env))
			_emote_bone("mixamorig_RightForeArm",
				Quaternion(Vector3(1, 0, 0), (-0.35 + sin(t * 9.0) * 0.55) * env))
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(0, 0, 1), 0.35 * env))
			_emote_bone("mixamorig_Head",
				Quaternion(Vector3(0, 0, 1), 0.14 * env))
		"dance":
			# bhangra-ish: bounce, hip sway, both arms up alternating
			position.y = absf(sin(t * 7.0)) * 0.07 * env
			var sway := sin(t * 7.0)
			_emote_bone("mixamorig_RightArm",
				Quaternion(Vector3(0, 0, 1), (-2.5 + sway * 0.45) * env))
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(0, 0, 1), (2.5 + sway * 0.45) * env))
			_emote_bone("mixamorig_RightForeArm",
				Quaternion(Vector3(1, 0, 0), (-0.5 - sway * 0.4) * env))
			_emote_bone("mixamorig_LeftForeArm",
				Quaternion(Vector3(1, 0, 0), (-0.5 + sway * 0.4) * env))
			_emote_bone("mixamorig_Spine2",
				Quaternion(Vector3(0, 0, 1), sway * 0.13 * env))
			_emote_bone("mixamorig_Head",
				Quaternion(Vector3(0, 0, 1), -sway * 0.16 * env))
		"spin", "jump":
			_emote_bone("mixamorig_RightArm",
				Quaternion(Vector3(0, 0, 1), -1.45 * env))
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(0, 0, 1), 1.45 * env))
		"bow":
			_emote_bone("mixamorig_RightArm",
				Quaternion(Vector3(1, 0, 0), 0.5 * env))
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(1, 0, 0), 0.5 * env))

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _build_stage() -> void:
	# Realistic lobby stage: concrete platform, military crate + barrel.
	var disc := CylinderMesh.new()
	disc.top_radius = 1.05
	disc.bottom_radius = 1.12
	disc.height = 0.09
	var dm := StandardMaterial3D.new()
	dm.albedo_texture = load("res://assets/pbr/concrete_albedo.jpg")
	dm.normal_enabled = true
	dm.normal_texture = load("res://assets/pbr/concrete_normal.jpg")
	dm.roughness_texture = load("res://assets/pbr/concrete_rough.jpg")
	dm.uv1_scale = Vector3(2, 2, 2)
	disc.material = dm
	var mi := MeshInstance3D.new()
	mi.mesh = disc
	mi.position.y = -0.045
	add_child(mi)
	# v1.6.0: stage props muted (red barrel read cartoon-pure-red under
	# lobby sun+saturation; crate/ammo likewise a touch hot). Textured
	# GLBs: warm-grey albedo multiplier + roughness floor kills the
	# clipping/sheen while the rust/wood texture detail survives.
	for spec in [["res://assets/models_v03/prop_military_crate.glb", Vector3(-0.85, 0, -0.55), 0.5, Color(0.78, 0.74, 0.68)],
			["res://assets/models_v03/prop_barrel_rusty.glb", Vector3(0.92, 0, -0.62), 0.0, Color(0.54, 0.51, 0.48)],
			["res://assets/models_v03/prop_ammo_box.glb", Vector3(0.72, 0, 0.42), -0.4, Color(0.84, 0.81, 0.76)]]:
		var ps = load(spec[0])
		if ps:
			var n: Node3D = ps.instantiate()
			n.position = spec[1]
			n.rotation.y = spec[2]
			add_child(n)
			_mute_prop(n, spec[3])

func _mute_prop(root: Node, tint: Color) -> void:
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			if not (mat is StandardMaterial3D):
				continue
			var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			var base := dup.albedo_color
			dup.albedo_color = Color(base.r * tint.r, base.g * tint.g,
				base.b * tint.b, base.a)
			dup.roughness = maxf(dup.roughness, 0.74)
			dup.metallic = minf(dup.metallic, 0.25)
			mi.set_surface_override_material(s, dup)
