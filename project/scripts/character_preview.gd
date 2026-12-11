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
var _idle_timer := 12.0
var _idle_alt := true  # v3.4: true = relaxed sheet stance (default)
var _relaxed_w := 1.0  # smoothed relaxed-pose weight (gun low carry)
var _pose_t := 0.0
var _roll_timer := 9.0
var _roll_phase := -1.0
var _pose_applied := {}
var _lfingers: Array = []
var _life_rig: Node = null  # v3.6 grip factors for relaxed fingers
# v2.5 procedural emotes (bone offsets over the idle clip; gun hidden
# while emoting, PUBG lobby style)
var _emote_style := ""
var _emote_t := 0.0
var _emote_dur := 0.0
var _emote_applied := {}  # bone -> [base_quat, applied_quat]
var _bones := {}
var _loaded_character := 0
# v4.1 idle zinda (Omer): look-around, haath hilana, chheenk + pocket
# tissue, weight shift thak kar, face/head micro movement.
var _idle_beh := ""
var _idle_beh_t := 0.0
var _idle_beh_dur := 1.0
var _idle_next := 5.0
var _tissue: MeshInstance3D  # Char5 ships its own GLB; reload on switch
# v4.2 dost preview: remote entry (Net lobby roster) — exact character/
# kapray/helmet/bag/weapon/skin, local GS settings is par NAHI lagte.
var remote_entry := {}
var _gun_weapon := ""
var _gun_attach_sig := ""

func _ready() -> void:
	process_priority = 110  # gun plants after LifeRig idle-life (100)
	_idle_timer = randf_range(7.0, 14.0)  # v3.5 lobby variety per visit
	_soldier = Node3D.new()
	add_child(_soldier)
	_load_model()
	_gun = Node3D.new()
	add_child(_gun)
	_build_gun(_preview_weapon())
	_build_stage()
	_helmet = Node3D.new()
	add_child(_helmet)
	_backpack = Node3D.new()
	add_child(_backpack)
	apply_equipment()

const OUTFIT_CAMO := {"teal": "woodland", "sand": "desert", "charcoal": "dark",
	"orange": "desert", "crimson": "woodland", "violet": "dark"}

## (Re)load the selected character's GLB (Char5 = Vitruvian own file,
## chars 1-4 share the soldier GLB) and refresh anim/skeleton refs.
func _load_model() -> void:
	for c in _soldier.get_children():
		_soldier.remove_child(c)
		c.free()
	_anim = null
	_skel = null
	_bones.clear()
	_lfingers.clear()
	_pose_applied.clear()
	_emote_applied.clear()
	_life_rig = null
	_loaded_character = _preview_character()
	var packed = load(CharacterLook.model_path(_loaded_character))
	if packed:
		var inst: Node3D = packed.instantiate()
		inst.scale = Vector3.ONE * 0.92
		_soldier.add_child(inst)
		_anim = _find_anim(inst)
		if _anim:
			for clip in ["ready_idle", "idle"]:
				if _anim.has_animation(clip):
					_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
			if _anim.has_animation("idle"):
				_anim.play("idle")
			elif _anim.has_animation("ready_idle"):
				_anim.play("ready_idle")
	for n in _soldier.find_children("*", "Skeleton3D", true, false):
		_skel = n
	if _skel:
		_bone_rh = _skel.find_bone("mixamorig_RightHand")
		_bone_lh = _skel.find_bone("mixamorig_LeftHand")
		for bn in ["mixamorig_RightArm", "mixamorig_LeftArm",
				"mixamorig_RightForeArm", "mixamorig_LeftForeArm",
				"mixamorig_RightShoulder", "mixamorig_LeftShoulder",
				"mixamorig_RightHand", "mixamorig_LeftHand",
				"mixamorig_Head", "mixamorig_Spine2", "mixamorig_Hips"]:
			_bones[bn] = _skel.find_bone(bn)
		for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
			for joint in range(1, 4):
				var fb := _skel.find_bone("mixamorig_LeftHand" + finger + str(joint))
				if fb >= 0:
					_lfingers.append(fb)

func _process(delta: float) -> void:
	_pose_t += delta
	# v3.4 lobby body language: relaxed sheet stance is the home pose
	# (arms hang, weight on one leg, gun low in the right hand only);
	# ready-idle shows briefly, then settles back. LifeRig layers
	# breathing / weight shift / head look-around / blink underneath.
	if _anim and _emote_style == "" and (_emote_tween == null
			or not _emote_tween.is_valid() or not _emote_tween.is_running()):
		_idle_timer -= delta
		if _idle_timer <= 0.0:
			_idle_alt = not _idle_alt
			_idle_timer = randf_range(10.0, 15.0) if _idle_alt else randf_range(3.5, 5.0)
			var clip := "idle" if _idle_alt else "ready_idle"
			if _anim.has_animation(clip) and _anim.current_animation != clip:
				_anim.play(clip, 0.55)
	var relaxed_target := 1.0 if (_idle_alt and _emote_style == "") else 0.0
	_relaxed_w = move_toward(_relaxed_w, relaxed_target, delta * 1.6)
	if _life_rig:
		# v3.6 relaxed: left hand hangs with natural slight curl (not
		# grip-claw, not forced straight), right low-carry loose grip
		_life_rig.set("grip_left", lerpf(1.0, 0.30, _relaxed_w))
		_life_rig.set("grip_right", lerpf(1.0, 0.66, _relaxed_w))
	if _emote_style != "":
		_process_emote(delta)
	elif _relaxed_w > 0.01:
		_apply_relaxed_pose(delta)
		_apply_idle_alive(delta)
	if _gun:
		_gun.visible = (not remote_entry.is_empty()
			or bool(GS.settings.get("show_lobby_weapon", true))) \
			and _emote_style == ""
	# gun: ready = both hands along the hand line; relaxed = right-hand
	# low carry, muzzle down-forward past the shin, blended by weight
	if _skel == null or _bone_rh < 0 or _gun == null:
		return
	var rh := to_local((_skel.global_transform
		* _skel.get_bone_global_pose(_bone_rh)).origin)
	var lh := to_local((_skel.global_transform
		* _skel.get_bone_global_pose(_bone_lh)).origin)
	var ready_dir := (lh - rh).normalized()
	if ready_dir.length() < 0.5:
		return
	var sway := sin(_pose_t * 1.35) * 0.02 + sin(_pose_t * 0.42) * 0.03
	# v4.0 PUBG lobby stance: gun diagonal across the torso, muzzle
	# up-left-forward, both hands on it (was one-hand low carry).
	var low_dir := Vector3(0.72 + sway, 0.38, 0.28).normalized()
	var dir := ready_dir.lerp(low_dir, _relaxed_w).normalized()
	var z_axis := -dir
	var x_axis := Vector3.UP.cross(z_axis).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	_gun.transform = Transform3D(Basis(x_axis, y_axis, z_axis),
		rh + dir * 0.015 + Vector3(0, 0.012, 0))

## Non-accumulating bone offset (same contract as LifeRig/emote).
func _pose_bone(bone_name: String, offset: Quaternion) -> void:
	if _skel == null:
		return
	var bone: int = int(_bones.get(bone_name, -1))
	if bone < 0:
		return
	var cur := _skel.get_bone_pose_rotation(bone)
	var base := cur
	if _pose_applied.has(bone):
		var rec: Array = _pose_applied[bone]
		if absf(cur.dot(rec[1])) > 0.99999:
			base = rec[0]
	var applied := base * offset
	_skel.set_bone_pose_rotation(bone, applied)
	_pose_applied[bone] = [base, applied]

## v3.4 relaxed arms/hands: IK-plant both hands beside the thighs
## (per-sheet width/height), shoulders dropped, left fingers uncurl
## (free hand), breathing + weight-shift sway, occasional shoulder
## roll. Runs at priority 110, after LifeRig (100), before gun plant.
func _apply_relaxed_pose(delta: float) -> void:
	var w := _relaxed_w
	var ch := _preview_character()
	# [hand half-width, hand height, left-hand raise, shoulder drop]
	var prm: Array = {1: [0.33, 0.80, 0.0, 0.05], 2: [0.38, 0.78, 0.0, 0.09],
		3: [0.31, 0.82, 0.13, 0.06], 4: [0.32, 0.79, 0.04, 0.10]}.get(
		ch, [0.33, 0.80, 0.0, 0.05])
	var breath := sin(_pose_t * 1.35)
	var shift := sin(_pose_t * 0.42)
	# occasional shoulder roll (loosen up, ~every 9-14 s, 1.6 s)
	_roll_timer -= delta
	if _roll_timer <= 0.0 and _roll_phase < 0.0:
		_roll_phase = 0.0
	var roll_env := 0.0
	if _roll_phase >= 0.0:
		_roll_phase += delta / 1.6
		roll_env = sin(clampf(_roll_phase, 0.0, 1.0) * PI)
		if _roll_phase >= 1.0:
			_roll_phase = -1.0
			_roll_timer = randf_range(9.0, 14.0)
	var drop := float(prm[3]) * w + breath * 0.012 * w
	_pose_bone("mixamorig_LeftShoulder",
		Quaternion(Vector3.FORWARD, drop + roll_env * 0.10 * w)
		* Quaternion(Vector3.RIGHT, roll_env * 0.14 * w))
	_pose_bone("mixamorig_RightShoulder",
		Quaternion(Vector3.FORWARD, -drop - roll_env * 0.10 * w)
		* Quaternion(Vector3.RIGHT, roll_env * 0.14 * w))
	var hw := float(prm[0])
	var hh := float(prm[1]) + breath * 0.008 + shift * 0.006
	var fwd := global_transform.basis.z.normalized()  # character faces +Z local
	var right := global_transform.basis.x.normalized()
	# v4.0 PUBG lobby stance: right hand on grip at hip, left hand
	# forward on handguard, gun diagonal across torso, hip turn.
	var grip_local := Vector3(-hw * 0.82, hh + 0.10, 0.16 + breath * 0.01)
	if not bool(GS.settings.get("show_lobby_weapon", true)):
		grip_local = Vector3(-hw, hh, 0.02)  # simple character, haath latke
	var r_target := to_global(grip_local)
	var gun_dir := Vector3(0.72, 0.38, 0.28).normalized()
	var l_target := to_global(grip_local + gun_dir * 0.38 + Vector3(0, float(prm[2]) * 0.3, 0))
	if not bool(GS.settings.get("show_lobby_weapon", true)):
		l_target = to_global(Vector3(hw, hh + float(prm[2]) * 0.3, 0.02))
	_pose_bone("mixamorig_Hips", Quaternion(Vector3.UP, -0.10 * w + shift * 0.02 * w) * Quaternion(Vector3.FORWARD, 0.03 * w))
	_pose_bone("mixamorig_Head", Quaternion(Vector3.UP, 0.12 * w + sin(_pose_t * 0.31) * 0.05 * w) * Quaternion(Vector3.RIGHT, -0.04 * w))
	CharacterLook.solve_arm_ik(_skel, "Right", r_target, w * 0.85,
		-fwd * 0.6 - right * 0.5 + Vector3.DOWN)
	CharacterLook.solve_arm_ik(_skel, "Left", l_target, w * 0.85,
		-fwd * 0.6 + right * 0.5 + Vector3.DOWN)
	# loose wrists + free left hand opens (LifeRig grip curl countered)
	_pose_bone("mixamorig_LeftHand",
		Quaternion(Vector3.RIGHT, -0.10 * w + breath * 0.03 * w))
	_pose_bone("mixamorig_RightHand",
		Quaternion(Vector3.RIGHT, -0.05 * w))
	# v3.6: finger curl handled by LifeRig grip factors (see _process)

## v4.1 idle zinda behaviours, har 6-13 s mein aik: idhar-udhar /
## upar-neeche dekhna, haath hilana, chheenk (pocket tissue munh par),
## taangon par weight shift thak kar, sar/face micro movement.
func _apply_idle_alive(delta: float) -> void:
	if _skel == null:
		return
	# face/head micro: halki saans ke saath sar hilta rahe
	_pose_bone("mixamorig_Head",
		Quaternion(Vector3.UP, sin(_pose_t * 0.53) * 0.045)
		* Quaternion(Vector3.RIGHT, sin(_pose_t * 0.91) * 0.022))
	if _idle_beh == "":
		_idle_next -= delta
		if _idle_next <= 0.0:
			var opts := ["look", "wave", "sneeze", "shift", "look"]
			_idle_beh = opts[randi() % opts.size()]
			_idle_beh_t = 0.0
			_idle_beh_dur = {"look": 3.2, "wave": 2.4, "sneeze": 2.6,
				"shift": 3.6}[_idle_beh]
		return
	_idle_beh_t += delta
	var t := clampf(_idle_beh_t / _idle_beh_dur, 0.0, 1.0)
	var env := sin(t * PI)
	match _idle_beh:
		"look":  # left -> right -> upar -> neeche
			var yaw := sin(t * TAU * 1.5) * 0.55 * env
			var pitch := sin(t * TAU * 2.0 + 1.2) * 0.20 * env
			_pose_bone("mixamorig_Head", Quaternion(Vector3.UP, yaw)
				* Quaternion(Vector3.RIGHT, pitch))
			_pose_bone("mixamorig_Spine2",
				Quaternion(Vector3.UP, yaw * 0.35))
		"wave":  # left haath utha kar hilana
			var raise := env
			_pose_bone("mixamorig_LeftArm",
				Quaternion(Vector3.FORWARD, -2.25 * raise))
			_pose_bone("mixamorig_LeftForeArm",
				Quaternion(Vector3.FORWARD, sin(_idle_beh_t * 9.0) * 0.45 * raise))
			_pose_bone("mixamorig_LeftHand",
				Quaternion(Vector3.FORWARD, sin(_idle_beh_t * 9.0 + 0.6) * 0.5 * raise))
			_pose_bone("mixamorig_Head",
				Quaternion(Vector3.FORWARD, 0.10 * env))
		"sneeze":  # pocket se tissue, munh par, chheenk jhatka
			if _tissue == null:
				_tissue = MeshInstance3D.new()
				var quad := QuadMesh.new()
				quad.size = Vector2(0.13, 0.15)
				quad.material = _mat(Color(0.96, 0.96, 0.94))
				_tissue.mesh = quad
				_tissue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(_tissue)
			var jerk := 0.0
			if t > 0.42 and t < 0.62:
				jerk = sin((t - 0.42) / 0.20 * PI)  # chheenk ka jhatka
			_pose_bone("mixamorig_Head",
				Quaternion(Vector3.RIGHT, -0.16 * env + 0.42 * jerk))
			_pose_bone("mixamorig_Spine2",
				Quaternion(Vector3.RIGHT, 0.20 * jerk))
			# left haath pocket -> munh (IK target munh ke saamne)
			var face := to_global(Vector3(0.05, 1.52 - 0.10 * jerk, 0.24))
			var pocket := to_global(Vector3(0.30, 0.92, 0.10))
			var hand_t := pocket.lerp(face, env)
			CharacterLook.solve_arm_ik(_skel, "Left", hand_t, 0.9,
				global_transform.basis.z * -0.5 + Vector3.DOWN)
			if _bone_lh >= 0:
				_tissue.global_position = (_skel.global_transform
					* _skel.get_bone_global_pose(_bone_lh)).origin \
					+ global_transform.basis.z * 0.05
				_tissue.global_rotation = global_rotation
			_tissue.visible = env > 0.25
		"shift":  # thak kar weight aik taang se doosri par
			var sway := sin(t * TAU) * env
			_pose_bone("mixamorig_Hips",
				Quaternion(Vector3.FORWARD, sway * 0.085)
				* Quaternion(Vector3.UP, sway * 0.05))
			_pose_bone("mixamorig_Spine2",
				Quaternion(Vector3.FORWARD, -sway * 0.05))
			_pose_bone("mixamorig_Head",
				Quaternion(Vector3.RIGHT, 0.14 * env))  # thakan, sar jhuka
	if t >= 1.0:
		_idle_beh = ""
		_idle_next = randf_range(6.0, 13.0)
		if _tissue:
			_tissue.visible = false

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

func _preview_character() -> int:
	if not remote_entry.is_empty():
		var look: Dictionary = remote_entry.get("look", {})
		return clampi(int(look.get("character", 1)), 1, 9)
	return clampi(int(GS.profile.get("character", 1)), 1, 9)

func _preview_weapon() -> String:
	if not remote_entry.is_empty():
		var w := String(remote_entry.get("weapon", "viper"))
		return w if Weapons.DATA.has(w) else "viper"
	var prims := GS.loadout_primaries()
	return String(prims[0]) if not prims.is_empty() else "viper"

## Dost ka entry lagao (lobby roster se). Khali = wapas local.
func set_remote_entry(entry: Dictionary) -> void:
	remote_entry = entry.duplicate(true)
	if _soldier:
		apply_equipment()

## Selected weapon ka model grip-at-origin (player.gd convention);
## attachments selection ke hisaab se fitted meshes on/off.
func _build_gun(wid: String) -> void:
	if _gun == null:
		return
	var attach: Dictionary = {}
	if not remote_entry.is_empty():
		attach = remote_entry.get("attach", {})
	else:
		for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
			attach[slot] = GS.get_attachment(wid, slot)
	var sig := wid + "|" + JSON.stringify(attach)
	if sig == _gun_attach_sig and _gun_weapon == wid:
		return
	_gun_weapon = wid
	_gun_attach_sig = sig
	_base_albedo.clear()
	for c in _gun.get_children():
		_gun.remove_child(c)
		c.queue_free()
	var data := Weapons.get_data(wid)
	var packed = load(String(data["model"]))
	if packed == null:
		return
	var gun: Node3D = packed.instantiate()
	var aabb := _model_aabb(gun)
	var grip := aabb.position + Vector3(aabb.size.x * float(data["grip_frac"]),
		aabb.size.y * float(data.get("grip_y_frac", 0.45)), aabb.size.z * 0.5)
	var offset := Node3D.new()
	offset.position = -grip
	offset.add_child(gun)
	var orient := Node3D.new()
	orient.rotation.y = float(data["view_rot_y"])
	orient.scale = Vector3.ONE * float(data["view_scale"])
	orient.add_child(offset)
	_gun.add_child(orient)
	# match wala hi attachment logic: optic swap samait exact meshes
	Player._apply_attachment_meshes(gun, data, wid, attach)

func apply_equipment() -> void:
	if _preview_character() != _loaded_character:
		_load_model()
	if not remote_entry.is_empty():
		# dost exact: us ke items, us ka outfit rang, helmet/bag hamesha
		# show (local hide toggles sirf apne character par)
		var rlook := CharacterLook.look_from_items(
			remote_entry.get("look", {}))
		var outfit_key := String(remote_entry.get("outfit", "teal"))
		var rvariant: String = OUTFIT_CAMO.get(outfit_key, "woodland")
		var rpack: Color = rlook.get("backpack_color", Color(0, 0, 0, 0))
		CharacterLook.apply(_soldier, rvariant,
			GS.OUTFITS.get(outfit_key, GS.OUTFITS["teal"]),
			rpack, true, rlook)
		_build_gun(_preview_weapon())
		var rskin := InventoryData.get_item(
			String(remote_entry.get("gun_skin", "skin_factory")))
		_tint(_gun, rskin.get("color", Color.WHITE))
		for n in find_children("LifeRig", "", true, false):
			_life_rig = n
		return
	var variant: String = OUTFIT_CAMO.get(String(GS.profile.get("outfit", "teal")), "woodland")
	# v2.5: same equipped-items resolution as the match human, so lobby
	# preview == in-match look (shirt/pants/boots colours, gloves/mask/
	# cap/helmet/backpack geometry).
	var look := CharacterLook.look_from_items(CharacterLook.equipped_items())
	if bool(GS.settings.get("hide_own_helmet", false)) \
			or not bool(GS.settings.get("show_lobby_helmet", true)):
		look["helmet_style"] = "none"  # v4.1 toggle; enemy hamesha show
	if not bool(GS.settings.get("show_lobby_vest_bag", true)):
		look["backpack_style"] = "none"  # vest chars par kit nahi, bag off
	var pack_color: Color = look.get("backpack_color", Color(0, 0, 0, 0))
	CharacterLook.apply(_soldier, variant, GS.outfit_color(), pack_color, true, look)
	_build_gun(_preview_weapon())
	var skin := InventoryData.get_item(GS.inventory_equipped("gun_skin"))
	_tint(_gun, skin.get("color", Color.WHITE))
	for n in find_children("LifeRig", "", true, false):
		_life_rig = n  # v3.6: rig is replaced on every apply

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
			# v3.4: free hand plants on the hip, hips sway into it
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(0, 0, 1), -0.55 * env))
			_emote_bone("mixamorig_LeftForeArm",
				Quaternion(Vector3(1, 0, 0), 0.85 * env))
			_emote_bone("mixamorig_Hips",
				Quaternion(Vector3(0, 0, 1), 0.06 * env))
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
			# v3.4 shoulder shimmy against the hip sway
			_emote_bone("mixamorig_RightShoulder",
				Quaternion(Vector3(0, 0, 1), -sway * 0.10 * env))
			_emote_bone("mixamorig_LeftShoulder",
				Quaternion(Vector3(0, 0, 1), sway * 0.10 * env))
		"spin", "jump":
			_emote_bone("mixamorig_RightArm",
				Quaternion(Vector3(0, 0, 1), -1.45 * env))
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(0, 0, 1), 1.45 * env))
			# v3.4 slight back arch + chin up sells the lift
			_emote_bone("mixamorig_Spine2",
				Quaternion(Vector3(1, 0, 0), -0.12 * env))
			_emote_bone("mixamorig_Head",
				Quaternion(Vector3(1, 0, 0), -0.18 * env))
		"bow":
			# v3.4 arms sweep back, head drops with the torso
			_emote_bone("mixamorig_RightArm",
				Quaternion(Vector3(1, 0, 0), 0.5 * env)
				* Quaternion(Vector3(0, 0, 1), 0.30 * env))
			_emote_bone("mixamorig_LeftArm",
				Quaternion(Vector3(1, 0, 0), 0.5 * env)
				* Quaternion(Vector3(0, 0, 1), -0.30 * env))
			_emote_bone("mixamorig_Head",
				Quaternion(Vector3(1, 0, 0), 0.28 * env))

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim(c)
		if r:
			return r
	return null

func _build_stage() -> void:
	# Clean lobby stage: concrete platform only (v4.0, no props).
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
	# v4.0 (Omer): crate/barrel/ammo stage props khatam — saaf disc.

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
