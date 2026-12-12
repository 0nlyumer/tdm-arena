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
var _pose_applied_pos := {}
var _stance_q := {}  # v5.7 lobby stance offsets, idle-alive composes on top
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
var _sneeze_next := 0.0  # child AU rare sneeze timer (set in _ready)
var _tissue: MeshInstance3D
var _pocket_slit: MeshInstance3D  # child BE pocket mouth visual  # Char5 ships its own GLB; reload on switch
# v4.2 dost preview: remote entry (Net lobby roster) — exact character/
# kapray/helmet/bag/weapon/skin, local GS settings is par NAHI lagte.
var remote_entry := {}
var _gun_weapon := ""
var _gun_attach_sig := ""
var _gun_kind := "AR"  # v5.7 hold pose: two-hand vs single-hand
var _gun_fore := 0.26  # grip->fore-grip distance, held metres

func _ready() -> void:
	process_priority = 110  # gun plants after LifeRig idle-life (100)
	_idle_timer = randf_range(7.0, 14.0)  # v3.5 lobby variety per visit
	_sneeze_next = randf_range(1500.0, 2100.0)  # child AU: ~30 min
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
		inst.scale = Vector3.ONE * CharacterLook.model_scale(_loaded_character)  # child AU sab 1.80m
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
				"mixamorig_Head", "mixamorig_Spine2", "mixamorig_Hips",
				"mixamorig_Spine", "mixamorig_Neck",
				"mixamorig_LeftFoot", "mixamorig_RightFoot",
				"mixamorig_LeftToeBase", "mixamorig_RightToeBase",
				"mixamorig_LeftUpLeg"]:  # child BA pocket anchor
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
		# v5.7 PUBG lobby hold (child H presets in Weapons): two-hand
		# classes wrap both grips; sniper shoulder / LMG stick /
		# pistol-up / melee are one-hand, left hangs natural curl.
		var two_hand := bool(Weapons.hold_preset(_gun_weapon)["two_hand"]) \
			and bool(GS.settings.get("show_lobby_weapon", true))
		# child AU lobby grip: the lobby idle clip keys fingers
		# STRAIGHT (ready clip is pre-curled), so the LifeRig offset
		# is the whole wrap -- 1.16 gave bend 42deg, fingers splayed
		# beside the handle (measured). 1.85/1.95 lands bend ~85deg
		# with tips on the far side of the grip, covering it.
		_life_rig.set("grip_left",
			lerpf(1.0, 1.85 if two_hand else 0.30, _relaxed_w))
		# child L: gun hidden -> right hand hangs loose too (was
		# grip-claw 1.25 with no gun: muday hue haath)
		var gun_on := bool(GS.settings.get("show_lobby_weapon", true))
		# child Q: pistol/melee single-hand wrap firmer (ungliyan
		# handle ke gird band, khuli nahi)
		var r_curl := 1.95  # child AU lobby wrap (see grip_left)
		if String(Weapons.get_data(_gun_weapon).get("kind", "")) \
				in ["Pistol", "Melee"]:
			r_curl = 2.05  # child AU
		_life_rig.set("grip_right",
			lerpf(1.0, r_curl if gun_on else 0.30, _relaxed_w))
		# child AQ: lobby melee index wraps the handle too
		_life_rig.set("grip_index_right", 1.45 if gun_on and
			String(Weapons.get_data(_gun_weapon).get("kind", ""))
			== "Melee" else 1.0)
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
	# child AU gun/body clipping: sway halved and the low-carry gun
	# sits 35mm forward of the torso (hands IK targets move with it
	# in _apply_relaxed_pose) so idle sway never sinks it into the vest
	var sway := sin(_pose_t * 1.35) * 0.006 + sin(_pose_t * 0.42) * 0.009
	# v5.7 lobby hold preset per weapon class (child H, Weapons.
	# hold_preset; char space x=right -> preview local x mirrored):
	# AR/shotgun horizontal waist, SMG chest ready, sniper on the
	# shoulder muzzle up-back one-hand on forestock, LMG stick-down
	# hand over the top, pistol muzzle-up by the head, melee down.
	var preset := Weapons.hold_preset(_gun_weapon)
	var ld: Vector3 = preset["lobby_dir"]
	var low_dir := Vector3(-ld.x + sway, ld.y, ld.z).normalized()
	var lu: Vector3 = preset["lobby_up"]
	var up_hint := Vector3.UP.lerp(
		Vector3(-lu.x, lu.y, lu.z).normalized(), _relaxed_w)
	var dir := ready_dir.lerp(low_dir, _relaxed_w).normalized()
	var z_axis := -dir
	var y_axis := up_hint - z_axis * up_hint.dot(z_axis)
	if y_axis.length() < 0.05:
		y_axis = Vector3.UP - z_axis * z_axis.y
	y_axis = y_axis.normalized()
	var x_axis := y_axis.cross(z_axis).normalized()
	# hand sits lobby_along along the gun (forestock/stock-top/grip)
	var along := float(preset["lobby_along"])
	if String(preset["lobby_mode"]) == "shoulder":
		along *= _gun_fore
	# child AM palm offset: gun grip point sits at the palm centre,
	# not the wrist bone (IK plants the wrist one palm length back)
	var rstyle0 := "grip"
	if String(preset["lobby_mode"]) == "shoulder":
		rstyle0 = "forestock"
	elif String(preset["lobby_mode"]) == "stick":
		rstyle0 = "top"
	elif String(preset["lobby_mode"]) == "melee":
		rstyle0 = "handle"
	var palm_local := CharacterLook.palm_offset("Right",
		Basis(x_axis, y_axis, z_axis), rstyle0)
	# child AU lobby grip root cause: gun origin is at receiver
	# height, the grip handle hangs ~90mm below it -- palm planted
	# at the origin sat inside the receiver/trigger guard with
	# fingers beside the handle (Omer: haath grip ke andar). Plant
	# the palm mid-handle: origin 45mm above the palm along gun-up.
	# Torso clearance lives in grip_local (IK targets), NOT here --
	# adding it both places pushed the gun 35mm off both palms.
	var ready_pos := rh + palm_local + ready_dir * 0.015 \
		+ y_axis * 0.045
	var low_pos := rh + palm_local - low_dir * along \
		+ y_axis * 0.045
	_gun.transform = Transform3D(Basis(x_axis, y_axis, z_axis),
		ready_pos.lerp(low_pos, _relaxed_w))
	# wrist wrap on the grips (haath muday/latkay na lagen)
	if _gun.visible and _emote_style == "":
		var gun_basis_w := (global_transform.basis
			* Basis(x_axis, y_axis, z_axis)).orthonormalized()
		var wrist_w := lerpf(0.40, 0.95, _relaxed_w)
		var rstyle := "grip"
		if String(preset["lobby_mode"]) == "shoulder":
			rstyle = "forestock"
		elif String(preset["lobby_mode"]) == "stick":
			rstyle = "top"
		elif String(preset["lobby_mode"]) == "melee":
			rstyle = "handle"
		CharacterLook.orient_hand_on_gun(_skel, "Right",
			gun_basis_w, wrist_w, rstyle)
		if bool(preset["two_hand"]) and _idle_beh == "":
			CharacterLook.orient_hand_on_gun(_skel, "Left",
				gun_basis_w, wrist_w)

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

func _sq(bone_name: String) -> Quaternion:
	return _stance_q.get(bone_name, Quaternion.IDENTITY)

## Non-accumulating bone position offset (hips weight shift, cm units).
func _pose_bone_pos(bone_name: String, offset: Vector3) -> void:
	if _skel == null:
		return
	var bone: int = int(_bones.get(bone_name, -1))
	if bone < 0:
		return
	var cur := _skel.get_bone_pose_position(bone)
	var base := cur
	if _pose_applied_pos.has(bone):
		var rec: Array = _pose_applied_pos[bone]
		if cur.distance_to(rec[1]) < 0.0001:
			base = rec[0]
	var applied := base + offset
	_skel.set_bone_pose_position(bone, applied)
	_pose_applied_pos[bone] = [base, applied]

func _bone_local_pos(bone_name: String) -> Vector3:
	var bone: int = int(_bones.get(bone_name, -1))
	if bone < 0 or _skel == null:
		return Vector3.ZERO
	return to_local((_skel.global_transform
		* _skel.get_bone_global_pose(bone)).origin)

## v3.4 relaxed arms/hands: IK-plant both hands beside the thighs
## (per-sheet width/height), shoulders dropped, left fingers uncurl
## (free hand), breathing + weight-shift sway, occasional shoulder
## roll. Runs at priority 110, after LifeRig (100), before gun plant.
func _apply_relaxed_pose(delta: float) -> void:
	var w := _relaxed_w
	var ch := _preview_character()
	# [hand half-width, hand height, left-hand raise, shoulder drop]
	var prm: Array = {1: [0.33, 0.80, 0.0, 0.05], 2: [0.38, 0.78, 0.0, 0.09],
		3: [0.31, 0.82, 0.13, 0.06], 4: [0.32, 0.79, 0.04, 0.10],
		5: [0.32, 0.84, 0.02, 0.06], 6: [0.31, 0.83, 0.02, 0.06],
		7: [0.33, 0.82, 0.02, 0.07], 8: [0.31, 0.83, 0.02, 0.06],
		9: [0.30, 0.84, 0.02, 0.06]}.get(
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
	# v5.7 stance: right (weight/gun) shoulder sits lower than left
	_pose_bone("mixamorig_LeftShoulder",
		Quaternion(Vector3.FORWARD, drop * 0.15 + roll_env * 0.10 * w)
		* Quaternion(Vector3.RIGHT, roll_env * 0.14 * w))
	_pose_bone("mixamorig_RightShoulder",
		Quaternion(Vector3.FORWARD, -drop * 2.05 - roll_env * 0.10 * w)
		* Quaternion(Vector3.RIGHT, roll_env * 0.14 * w))
	var hw := float(prm[0])
	var hh := float(prm[1]) + breath * 0.008 + shift * 0.006
	var fwd := global_transform.basis.z.normalized()  # character faces +Z local
	var right := global_transform.basis.x.normalized()
	# v5.7 lobby hold preset (child H): right hand exact on its grip
	# point (pistol grip / forestock / stick top / pistol / melee
	# handle), left hand exact on the measured fore-grip point
	# (fore distance + fore_y_off) for two-hand classes, else hangs.
	var preset := Weapons.hold_preset(_gun_weapon)
	var two_hand := bool(preset["two_hand"])
	var lh_hand: Vector3 = preset["lobby_hand"]
	var grip_local := Vector3(-lh_hand.x,
		lh_hand.y + (hh - 0.80) + breath * 0.006,
		lh_hand.z + 0.035)  # child AU gun torso clearance (see _process)
	if not bool(GS.settings.get("show_lobby_weapon", true)):
		grip_local = Vector3(-hw, hh, 0.02)  # simple character, haath latke
	var r_target := to_global(grip_local)
	var ld2: Vector3 = preset["lobby_dir"]
	# child AU: same sway the gun plant uses, so the left palm target
	# tracks the handguard instead of drifting off it (was 58mm)
	var sway2 := sin(_pose_t * 1.35) * 0.006 + sin(_pose_t * 0.42) * 0.009
	var gun_dir := Vector3(-ld2.x + sway2, ld2.y, ld2.z).normalized()
	# child AU left palm: fore point in GUN space (origin is 45mm
	# above the right palm along gun-up, fore_y_off is measured
	# from the origin) -- world-up offset left the palm 48mm off
	# the handguard on the diagonal low carry.
	var lu0: Vector3 = preset["lobby_up"]
	var gz0 := -gun_dir
	var gy0 := Vector3(-lu0.x, lu0.y, lu0.z).normalized()
	gy0 = (gy0 - gz0 * gy0.dot(gz0)).normalized()
	var l_target := to_global(grip_local + gun_dir * _gun_fore
		+ gy0 * (0.045 + Weapons.fore_y_off(_gun_weapon)))
	# child AM palm offset (see _process): wrist back, palm on grip
	if bool(GS.settings.get("show_lobby_weapon", true)):
		var lu2: Vector3 = preset["lobby_up"]
		var gz2 := -gun_dir
		var gy2 := Vector3(-lu2.x, lu2.y, lu2.z).normalized()
		gy2 = (gy2 - gz2 * gy2.dot(gz2)).normalized()
		var gx2 := gy2.cross(gz2).normalized()
		var gun_basis2 := (global_transform.basis
			* Basis(gx2, gy2, gz2)).orthonormalized()
		var rstyle2 := "grip"
		if String(preset["lobby_mode"]) == "shoulder":
			rstyle2 = "forestock"
		elif String(preset["lobby_mode"]) == "stick":
			rstyle2 = "top"
		elif String(preset["lobby_mode"]) == "melee":
			rstyle2 = "handle"
		r_target -= CharacterLook.palm_offset("Right",
			gun_basis2, rstyle2)
		if two_hand:
			l_target -= CharacterLook.palm_offset("Left",
				gun_basis2)
	if not two_hand or not bool(GS.settings.get("show_lobby_weapon", true)):
		l_target = to_global(Vector3(hw, hh + float(prm[2]) * 0.3, 0.02))
	_apply_stance(w, breath, shift, fwd, right)
	CharacterLook.solve_arm_ik(_skel, "Right", r_target, w * 0.98,
		-fwd * 0.25 - right * 0.65 + Vector3.DOWN)
	CharacterLook.solve_arm_ik(_skel, "Left", l_target, w * 0.98,
		-fwd * 0.25 + right * 0.65 + Vector3.DOWN)
	# wrist wrap is orient_hand_on_gun in _process (gun-basis exact);
	# free left hand keeps a loose natural wrist
	if not two_hand:
		_pose_bone("mixamorig_LeftHand",
			Quaternion(Vector3.RIGHT, -0.10 * w + breath * 0.03 * w))
	if not bool(GS.settings.get("show_lobby_weapon", true)):
		_pose_bone("mixamorig_RightHand",
			Quaternion(Vector3.RIGHT, -0.10 * w + breath * 0.03 * w))
	# v3.6: finger curl handled by LifeRig grip factors (see _process)

## v5.7 lobby hero stance (Omer: seedha stand nahi, PUBG se behtar).
## Contrapposto: weight right leg (gun/stock side, straight column,
## foot back toe-out 10deg), left leg free forward, knee soft bent,
## toe-out 23deg, feet planted by leg IK so weight shift never
## slides them. Hips yaw -8deg (left hip fwd) + roll (left hip
## drops ~4.5deg), pelvis shifted 3.5cm over the weight foot and
## settled 1.8cm; spine/spine2 counter-yaw +9deg total and
## counter-roll so shoulders tilt against hips, chest open;
## head counter-turned back to viewer, chin level, slight tilt.
## Slow sway transfers weight a little side to side (alive, not
## frozen); breathing rides on spine2. Per-char magnitude table:
## [hip_yaw, hip_roll, spine_counter, foot_half_width, stagger]
func _apply_stance(w: float, breath: float, shift: float,
		fwd: Vector3, right: Vector3) -> void:
	var ch := _preview_character()
	var st: Array = {
		1: [-0.14, 0.065, 0.36, 0.175, 0.115],
		2: [-0.15, 0.085, 0.33, 0.195, 0.120],
		3: [-0.18, 0.100, 0.36, 0.170, 0.130],
		4: [-0.15, 0.075, 0.33, 0.175, 0.120],
		5: [-0.16, 0.080, 0.34, 0.185, 0.125],
		6: [-0.16, 0.080, 0.34, 0.185, 0.125],
		7: [-0.17, 0.085, 0.34, 0.180, 0.130],
		8: [-0.15, 0.075, 0.33, 0.190, 0.120],
		9: [-0.16, 0.080, 0.34, 0.185, 0.125],
	}.get(ch, [-0.16, 0.080, 0.34, 0.185, 0.125])
	var hip_yaw := float(st[0]) * w + shift * 0.016 * w
	var hip_roll := float(st[1]) * w + shift * 0.020 * w
	var counter := float(st[2]) * w
	var hip_q := Quaternion(Vector3.UP, hip_yaw) \
		* Quaternion(Vector3.FORWARD, hip_roll) \
		* Quaternion(Vector3.RIGHT, 0.020 * w)
	_stance_q["mixamorig_Hips"] = hip_q
	_pose_bone("mixamorig_Hips", hip_q)
	# pelvis over weight foot (right = -X local, cm units), settled
	_pose_bone_pos("mixamorig_Hips",
		Vector3(-3.4 * w + shift * 1.1 * w, -2.4 * w, 0.8 * w))
	var spine_q := Quaternion(Vector3.UP, counter * 0.62) \
		* Quaternion(Vector3.FORWARD, -hip_roll * 0.90) \
		* Quaternion(Vector3.RIGHT, -0.032 * w)
	_stance_q["mixamorig_Spine"] = spine_q
	_pose_bone("mixamorig_Spine", spine_q)
	var spine2_q := Quaternion(Vector3.UP, counter * 0.38) \
		* Quaternion(Vector3.FORWARD, -hip_roll * 0.62) \
		* Quaternion(Vector3.RIGHT, -0.020 * w + breath * 0.011 * w)
	_stance_q["mixamorig_Spine2"] = spine2_q
	_pose_bone("mixamorig_Spine2", spine2_q)
	var head_yaw := 0.055 * w + sin(_pose_t * 0.31) * 0.040 * w
	_stance_q["mixamorig_Neck"] = Quaternion(Vector3.UP, head_yaw * 0.4)
	_pose_bone("mixamorig_Neck", _stance_q["mixamorig_Neck"])
	var head_q := Quaternion(Vector3.UP, head_yaw) \
		* Quaternion(Vector3.RIGHT, -0.045 * w) \
		* Quaternion(Vector3.FORWARD, 0.034 * w + shift * 0.010 * w)
	_stance_q["mixamorig_Head"] = head_q
	_pose_bone("mixamorig_Head", head_q)
	# feet planted: weight foot back, free foot forward (stagger),
	# ankle height kept from clip so soles stay on the disc
	var hw2 := float(st[3])
	var stag := float(st[4])
	var ankle_floor := 0.092 if ch < 5 else 0.054
	# child L: vitruvian sole sits 3.9cm under ankle; clip ankle
	# height + toe-down pitch sank toes 1.5cm into the disc.
	# Plant ankle exact, toe levelled in _aim_toe -> sole ~y=0.01.
	var rf_y := maxf(_bone_local_pos("mixamorig_RightFoot").y, ankle_floor) \
		if ch < 5 else ankle_floor
	var lf_y := maxf(_bone_local_pos("mixamorig_LeftFoot").y, ankle_floor) \
		if ch < 5 else ankle_floor
	CharacterLook.solve_leg_ik(_skel, "Right",
		to_global(Vector3(-hw2, rf_y, -stag * 0.82)), w * 0.96,
		fwd - right * 0.22)
	CharacterLook.solve_leg_ik(_skel, "Left",
		to_global(Vector3(hw2 - 0.008, lf_y, stag * 0.96)), w * 0.96,
		fwd * 1.25 + right * 0.30)
	# toe-out aimed in world yaw (bone-local Y is along the shin on
	# this rig, a local offset barely turns the toe): weight foot
	# 12deg out, free foot 24deg out
	_aim_toe("Right", -0.21, w)
	_aim_toe("Left", 0.42, w)

## Rotate a foot bone so its toe direction takes the given yaw in
## preview-local space (0 = straight forward +Z), blended by w.
func _aim_toe(side: String, yaw: float, w: float) -> void:
	var foot: int = int(_bones.get("mixamorig_" + side + "Foot", -1))
	var toe: int = int(_bones.get("mixamorig_" + side + "ToeBase", -1))
	if foot < 0 or toe < 0 or _skel == null:
		return
	var inv := _skel.global_transform.affine_inverse()
	var f_pos := _skel.get_bone_global_pose(foot).origin
	var t_pos := _skel.get_bone_global_pose(toe).origin
	var from_dir := (t_pos - f_pos).normalized()
	# desired toe dir in world: preview-local yaw, current pitch kept
	var cur_world := (_skel.global_transform.basis * from_dir).normalized()
	var want_world := global_transform.basis \
		* Vector3(sin(yaw), 0.0, cos(yaw))
	# child L: vitruvian foot level (sole flat on disc), soldier
	# keeps clip pitch
	want_world.y = cur_world.y if _preview_character() < 5 else -0.16
	var want := (inv.basis * want_world.normalized()).normalized()
	if from_dir.length() < 0.01 or want.length() < 0.01:
		return
	var q := Quaternion(from_dir, want)
	var axis := q.get_axis()
	if axis.length() < 0.01:
		return
	q = Quaternion(axis.normalized(), q.get_angle() * clampf(w, 0.0, 1.0))
	var gp := _skel.get_bone_global_pose(foot)
	var parent := _skel.get_bone_parent(foot)
	var parent_global := _skel.get_bone_global_pose(parent) \
		if parent >= 0 else Transform3D.IDENTITY
	var local := parent_global.affine_inverse() \
		* Transform3D(Basis(q) * gp.basis, gp.origin)
	_skel.set_bone_pose_rotation(foot,
		local.basis.orthonormalized().get_rotation_quaternion())

## v4.1 idle zinda behaviours, har 6-13 s mein aik: idhar-udhar /
## upar-neeche dekhna, haath hilana, chheenk (pocket tissue munh par),
## taangon par weight shift thak kar, sar/face micro movement.
## Child AU: sneeze/wave sirf tab jab left haath khaali ho --
## gun band, ya ek haath mein pistol. Two-hand weapon = kabhi nahi.
## Child BA pocket anchor: front of the left thigh from the actual
## LeftUpLeg bone (AU fixed point sat off-pocket per character/
## stance). Wrist target; fingers dip in during the grab phase.
func pocket_local() -> Vector3:
	var thigh := _bone_local_pos("mixamorig_LeftUpLeg")
	if thigh == Vector3.ZERO:
		return Vector3(0.27, 0.94, 0.13)
	return Vector3(thigh.x + 0.055, thigh.y + 0.045, 0.145)

## Child BA crumpled tissue (AU saada quad): 8x8 grid, deterministic
## crumple folds + curled edges, flat-shaded double-sided. Still a
## held prop, not cloth sim -- folds catch light like crumpled paper.
func _tissue_mesh() -> ArrayMesh:
	# child BE: 12x12 (BA 8x8), asymmetric crumple, one corner
	# flap folded over, vertex-colour fold shading (not flat blob)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 12
	var pts := {}
	for j in range(n + 1):
		for i in range(n + 1):
			var u := float(i) / n
			var v := float(j) / n
			var x := (u - 0.5) * 0.105
			var y := (v - 0.5) * 0.115
			var z := 0.010 * sin(u * 23.0 + v * 9.0) \
				+ 0.008 * sin(v * 27.0 - u * 7.0) \
				+ 0.005 * sin((u + v) * 31.0) \
				+ 0.018 * pow(absf(u - 0.5) * 2.0, 3.0) \
				+ 0.013 * pow(absf(v - 0.5) * 2.0, 3.0) \
				- 0.011 * exp(-pow((u - 0.45) / 0.18, 2.0))
			# corner flap: top-right folds back over the sheet
			var flap := _ss(0.72, 1.0, u) * _ss(0.70, 1.0, v)
			x -= 0.030 * flap
			y -= 0.026 * flap
			z += 0.020 * flap
			pts[Vector2i(i, j)] = Vector3(x, y, z)
	for j in range(n):
		for i in range(n):
			var a: Vector3 = pts[Vector2i(i, j)]
			var b: Vector3 = pts[Vector2i(i + 1, j)]
			var c: Vector3 = pts[Vector2i(i, j + 1)]
			var d: Vector3 = pts[Vector2i(i + 1, j + 1)]
			for pt in [a, b, c, b, d, c]:
				var shade := clampf(0.82 + pt.z * 6.0, 0.72, 1.0)
				st.set_color(Color(shade, shade, shade * 0.99))
				st.add_vertex(pt)
	st.generate_normals()
	return st.commit()

func sneeze_allowed() -> bool:
	if _emote_style != "" or _relaxed_w < 0.5:
		return false
	if not bool(GS.settings.get("show_lobby_weapon", true)) \
			and remote_entry.is_empty():
		return true
	return _gun_kind == "Pistol"

## QA/debug: sneeze foran chalao (gate phir bhi laagu).
func debug_sneeze() -> bool:
	if not sneeze_allowed() or _idle_beh != "":
		return false
	_idle_beh = "sneeze"
	_idle_beh_t = 0.0
	_idle_beh_dur = 3.6
	return true

func _ss(a: float, b: float, x: float) -> float:
	var u := clampf((x - a) / (b - a), 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)

func _apply_idle_alive(delta: float) -> void:
	if _skel == null:
		return
	# face/head micro: halki saans ke saath sar hilta rahe
	_pose_bone("mixamorig_Head", _sq("mixamorig_Head")
		* Quaternion(Vector3.UP, sin(_pose_t * 0.53) * 0.045)
		* Quaternion(Vector3.RIGHT, sin(_pose_t * 0.91) * 0.022))
	if _idle_beh == "":
		# child AU sneeze (Omer): rare event, taqreeban 30 min baad
		# kabhi kabhi -- pehle har ~1 min mein 1/5 chance se hoti thi,
		# two-hand gun par bhi (left haath handguard chhor deta tha).
		# Ab: sirf jab gun na ho YA ek haath mein pistol + doosra
		# khaali; two-hand weapon par kabhi trigger nahi. Waqt aa
		# jaye aur haath busy hon to 1-3 min baad dobara dekho.
		_sneeze_next -= delta
		if _sneeze_next <= 0.0:
			if sneeze_allowed():
				_idle_beh = "sneeze"
				_idle_beh_t = 0.0
				_idle_beh_dur = 3.6
				_sneeze_next = randf_range(1500.0, 2100.0)
				return
			_sneeze_next = randf_range(60.0, 180.0)
		_idle_next -= delta
		if _idle_next <= 0.0:
			var opts := ["look", "shift", "look"]
			if sneeze_allowed():
				opts.append("wave")  # left haath sirf khaali ho to
			_idle_beh = opts[randi() % opts.size()]
			_idle_beh_t = 0.0
			_idle_beh_dur = {"look": 3.2, "wave": 2.4,
				"shift": 3.6}[_idle_beh]
		return
	_idle_beh_t += delta
	var t := clampf(_idle_beh_t / _idle_beh_dur, 0.0, 1.0)
	var env := sin(t * PI)
	match _idle_beh:
		"look":  # left -> right -> upar -> neeche
			var yaw := sin(t * TAU * 1.5) * 0.55 * env
			var pitch := sin(t * TAU * 2.0 + 1.2) * 0.20 * env
			_pose_bone("mixamorig_Head", _sq("mixamorig_Head")
				* Quaternion(Vector3.UP, yaw)
				* Quaternion(Vector3.RIGHT, pitch))
			_pose_bone("mixamorig_Spine2", _sq("mixamorig_Spine2")
				* Quaternion(Vector3.UP, yaw * 0.35))
		"wave":  # left haath utha kar hilana
			var raise := env
			_pose_bone("mixamorig_LeftArm",
				Quaternion(Vector3.FORWARD, -2.25 * raise))
			_pose_bone("mixamorig_LeftForeArm",
				Quaternion(Vector3.FORWARD, sin(_idle_beh_t * 9.0) * 0.45 * raise))
			_pose_bone("mixamorig_LeftHand",
				Quaternion(Vector3.FORWARD, sin(_idle_beh_t * 9.0 + 0.6) * 0.5 * raise))
			_pose_bone("mixamorig_Head", _sq("mixamorig_Head")
				* Quaternion(Vector3.FORWARD, 0.10 * env))
		"sneeze":  # child AU poori: pocket -> tissue -> naak -> shake -> wapas
			if _tissue == null:
				_tissue = MeshInstance3D.new()
				var tm := _mat(Color(0.96, 0.96, 0.94))  # child BA crumple
				tm.cull_mode = BaseMaterial3D.CULL_DISABLED
				tm.roughness = 0.92
				tm.vertex_color_use_as_albedo = true  # child BE fold shading
				_tissue.material_override = tm
				_tissue.mesh = _tissue_mesh()
				_tissue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(_tissue)
			# phases: 0-.18 pocket tak, .18-.30 tissue bahar,
			# .30-.48 naak tak, .48-.64 sneeze shake (3 jhatke),
			# .64-.78 hold, .78-.92 wapas pocket, .92-1 settle
			var raise := _ss(0.16, 0.48, t) * (1.0 - _ss(0.78, 0.94, t))
			var shake := 0.0
			if t > 0.48 and t < 0.64:
				shake = sin((t - 0.48) / 0.16 * PI * 3.0) \
					* sin((t - 0.48) / 0.16 * PI)
			var windup := _ss(0.38, 0.48, t) * (1.0 - _ss(0.48, 0.56, t))
			_pose_bone("mixamorig_Head", _sq("mixamorig_Head")
				* Quaternion(Vector3.RIGHT,
					-0.14 * raise - 0.20 * windup + 0.34 * shake)
				* Quaternion(Vector3.FORWARD, 0.05 * shake))
			_pose_bone("mixamorig_Spine2", _sq("mixamorig_Spine2")
				* Quaternion(Vector3.RIGHT, 0.16 * shake - 0.05 * windup))
			_pose_bone("mixamorig_Spine", _sq("mixamorig_Spine")
				* Quaternion(Vector3.RIGHT, 0.08 * shake))
			# left haath: latka -> pocket -> naak -> pocket -> latka
			var hang := to_global(Vector3(0.32, 0.84, 0.05))
			var pocket := to_global(pocket_local())  # child BA
			var dip := to_global(pocket_local()
				+ Vector3(-0.01, -0.045, -0.025))  # grab dip in
			var nose := to_global(Vector3(0.04, 1.50 + 0.05 * windup
				- 0.07 * shake, 0.23))
			var hand_t := hang.lerp(pocket, _ss(0.0, 0.18, t))
			hand_t = hand_t.lerp(dip, _ss(0.18, 0.24, t)
				* (1.0 - _ss(0.24, 0.32, t)))  # child BA pocket grab
			hand_t = hand_t.lerp(nose, _ss(0.30, 0.48, t))
			hand_t = hand_t.lerp(pocket, _ss(0.78, 0.92, t))
			hand_t = hand_t.lerp(hang, _ss(0.92, 1.0, t))
			CharacterLook.solve_arm_ik(_skel, "Left", hand_t, 0.92,
				global_transform.basis.z * -0.5 + Vector3.DOWN)
			if _bone_lh >= 0:
				var lh_xf := _skel.global_transform \
					* _skel.get_bone_global_pose(_bone_lh)
				_tissue.global_position = lh_xf.origin \
					+ lh_xf.basis.y.normalized() * 0.075 \
					+ global_transform.basis.z * 0.030
				_tissue.global_rotation = global_rotation \
					+ Vector3(-0.5 * raise, 0.15 * shake, 0.25 * raise)
				var tscale := 0.55 + 0.45 * _ss(0.18, 0.34, t) \
					* (1.0 - 0.45 * _ss(0.84, 0.92, t))
				_tissue.scale = Vector3.ONE * tscale
			_tissue.visible = t > 0.18 and t < 0.92
			# child BE: pocket mouth slit on the thigh front while
			# the hand grabs/returns (anchor = pocket_local())
			if _pocket_slit == null:
				_pocket_slit = MeshInstance3D.new()
				var sb := BoxMesh.new()
				sb.size = Vector3(0.085, 0.014, 0.006)
				_pocket_slit.mesh = sb
				var sm := _mat(Color(0.16, 0.15, 0.14))
				sm.roughness = 0.95
				_pocket_slit.material_override = sm
				_pocket_slit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(_pocket_slit)
			_pocket_slit.global_position = to_global(pocket_local() + Vector3(0, 0.01, 0.012))
			_pocket_slit.global_rotation = global_rotation + Vector3(-0.35, 0, 0.18)
			_pocket_slit.visible = t > 0.04 and t < 0.96
		"shift":  # thak kar weight aik taang se doosri par
			var sway := sin(t * TAU) * env
			_pose_bone("mixamorig_Hips", _sq("mixamorig_Hips")
				* Quaternion(Vector3.FORWARD, sway * 0.085)
				* Quaternion(Vector3.UP, sway * 0.05))
			_pose_bone("mixamorig_Spine2", _sq("mixamorig_Spine2")
				* Quaternion(Vector3.FORWARD, -sway * 0.05))
			_pose_bone("mixamorig_Head", _sq("mixamorig_Head")
				* Quaternion(Vector3.RIGHT, 0.14 * env))  # thakan, sar jhuka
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
	# child AJ: lobby preview par bhi poora weapon skin (pehle sirf
	# legacy rang tint tha, armory/match se alag dikhta tha)
	var finish := "factory"
	if not remote_entry.is_empty():
		var parsed := WeaponSkins.parse_item(
			String(remote_entry.get("gun_skin", "")))
		if parsed.size() == 2:
			finish = String(parsed[1])
		else:
			finish = String(WeaponSkins.LEGACY_FINISH.get(
				String(remote_entry.get("gun_skin", "")), "factory"))
	else:
		finish = GS.weapon_skin_equipped(wid)
	var sig := wid + "|" + JSON.stringify(attach) + "|" + finish
	if sig == _gun_attach_sig and _gun_weapon == wid:
		return
	_gun_weapon = wid
	_gun_attach_sig = sig
	_base_albedo.clear()
	for c in _gun.get_children():
		_gun.remove_child(c)
		c.queue_free()
	var data := Weapons.get_data(wid)
	_gun_kind = String(data.get("kind", "AR"))
	var packed = load(String(data["model"]))
	if packed == null:
		return
	var gun: Node3D = packed.instantiate()
	var aabb := _model_aabb(gun)
	var grip := aabb.position + Vector3(aabb.size.x * float(data["grip_frac"]),
		aabb.size.y * float(data.get("grip_y_frac", 0.45)), aabb.size.z * 0.5)
	_gun_fore = clampf(aabb.size.x * float(data["view_scale"])
		* (float(data.get("fore_frac", 0.58)) - float(data["grip_frac"])),
		0.12, 0.40)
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
	WeaponSkins.apply(gun, finish)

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
		look["vest_style"] = "none"  # child AR: toggle vest item bhi band
	var pack_color: Color = look.get("backpack_color", Color(0, 0, 0, 0))
	CharacterLook.apply(_soldier, variant, GS.outfit_color(), pack_color, true, look)
	_build_gun(_preview_weapon())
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
