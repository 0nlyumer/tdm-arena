extends Node
# Child BQ: guns finger visual proof rerun (post-AA char), Viper fore
# reach, melee grip pose, remaining detail (ridge/crossbow) + skins
# wear. Big 1920 shots: armory (factory + every finish on sample
# guns), match stand, handgrip/handfore closeups, lobby.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080
#   res://scenes/dev_v60af_guns.tscn -- --tag=before --only=viper,pan
#   --mode=stand|armory|skins|lobby|all
const PreviewScript := preload("res://scripts/character_preview.gd")
var _tag := "after"
var _mode := "all"
var _char := 4
var _finishes: Array = []
var _sweep := false
var _cam: Camera3D
var IDS := ["viper", "bear", "falcon", "wasp", "hornet", "marksman",
	"ridge", "longshot", "kite", "twin", "pump", "pistol",
	"crossbow", "pan", "machete", "crowbar", "sickle", "buzzsaw"]
const SKIN_GUNS := ["viper", "ridge", "crossbow", "pan", "bear",
	"machete"]
const FINISHES := ["desert", "jungle", "violet", "crimson",
	"midnight_gold", "glacier", "royal_gold", "dragon_flame"]

func _wait(s: float) -> void:
	for i in range(maxi(2, int(s * 24.0))):
		await get_tree().process_frame

func _shot(fname: String) -> void:
	if _cam:
		_cam.current = true  # human player camera steals current at setup
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[BQHAND] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != root:
			xf = xf * (n as Node3D).transform
		if n is MeshInstance3D and (n as MeshInstance3D).visible:
			var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
			result = ab if first else result.merge(ab)
			first = false
		for c in n.get_children():
			stack.append([c, xf])
	return result

func _bone_local(p: Player, bone_name: String) -> Vector3:
	var b := p._skel.find_bone(bone_name)
	if b < 0:
		return Vector3.INF
	return p._hand_local(b)

func _ready() -> void:
	seed(63017)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--only="):
			IDS = a.trim_prefix("--only=").split(",")
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
		if a.begins_with("--char="):
			_char = int(a.trim_prefix("--char="))
		if a == "--sweep":
			_sweep = true
		if a.begins_with("--finishes="):
			_finishes = a.trim_prefix("--finishes=").split(",")
	get_tree().create_timer(900.0).timeout.connect(func() -> void:
		print("[BQHAND] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["shadows"] = true
	GS.settings["fps_cap"] = 240
	GS.settings["show_lobby_weapon"] = true
	GS.profile["character"] = _char
	if GS.profile.has("inventory"):
		GS.profile["inventory"]["equipped"]["gun_skin"] = "skin_factory"
	GS.apply_graphics()
	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.8
	sun.shadow_enabled = false
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 125, 0)
	fill.light_energy = 0.6
	world.add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.80, 0.84, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.78, 0.84)
	env.ambient_light_energy = 0.9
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
	_cam.fov = 32.0
	world.add_child(_cam)
	_cam.current = true

	# ---------- armory big profile (factory) ----------
	if _mode in ["all", "armory", "skins"]:
		for wid in IDS:
			if _mode == "skins" and wid not in SKIN_GUNS:
				continue
			var data := Weapons.get_data(wid)
			var packed = load(String(data["model"]))
			var gun: Node3D = packed.instantiate()
			var holder := Node3D.new()
			holder.position = Vector3(0, 1.15, 0)
			holder.add_child(gun)
			world.add_child(holder)
			var attach: Dictionary = {}
			for slot in ["scope", "grip", "mag", "muzzle", "stock",
					"laser"]:
				attach[slot] = GS.get_attachment(wid, slot)
			Player._apply_attachment_meshes(gun, data, wid, attach)
			await _wait(0.25)
			var ab := _aabb(gun)
			print("[BQHAND] ARMORY ", wid, " ", data["name"],
				" aabb=", ab.size.snapped(Vector3.ONE * 0.001),
				" grip_frac=", data["grip_frac"],
				" fore_frac=", data["fore_frac"])
			var c := ab.get_center()
			gun.position = -c
			var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.55
			_cam.position = Vector3(0, 1.15, dist)
			_cam.look_at(Vector3(0, 1.15, 0))
			await _wait(0.2)
			if _mode != "skins":
				await _shot("v69bq-%s-armory-%s.png" % [_tag, wid])
			# skins wear: every finish on the sample guns, same framing
			if wid in SKIN_GUNS and _mode in ["all", "skins"]:
				for fin in (_finishes if not _finishes.is_empty() else FINISHES):
					var n := WeaponSkins.apply(gun, fin)
					await _wait(0.15)
					print("[BQHAND] SKIN ", wid, " ", fin,
						" surfaces=", n)
					await _shot("v69bq-%s-skin-%s-%s.png"
						% [_tag, wid, fin])
			holder.queue_free()
			await _wait(0.15)

	# ---------- lobby closeup ----------
	if _mode in ["all", "lobby"]:
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		GS.profile["loadout"] = {"primaries": ["bear"],
			"pistol": "pistol", "melee": "pan"}
		world.add_child(preview)
		await _wait(0.7)
		for wid in IDS:
			preview._build_gun(wid)
			preview._idle_alt = true
			preview._idle_timer = 999.0
			preview._idle_next = 999.0
			preview._idle_beh = ""
			preview._relaxed_w = 1.0
			await _wait(0.45)
			# child AU lobby palm render-verify metric (AM/AQ pending)
			var lskel: Skeleton3D = null
			for n in preview.find_children("*", "Skeleton3D", true, false):
				lskel = n
			if lskel and preview._gun:
				var lgrip: Vector3 = preview._gun.global_position
				var lfore: Vector3 = preview._gun.global_transform * Vector3(0, Weapons.fore_y_off(wid), -preview._gun_fore)
				var lgb: Basis = preview._gun.global_transform.basis.orthonormalized()
				var lgrip_pt: Vector3 = lgrip - lgb.z * 0.018 - Vector3(0, 0.004, 0)
				var palms := {}
				for sd in ["Right", "Left"]:
					var bi := lskel.find_bone("mixamorig_" + sd + "Hand")
					var gp := lskel.global_transform * lskel.get_bone_global_pose(bi)
					var hb := gp.basis.orthonormalized()
					palms[sd] = gp.origin + hb.y * 0.052 + hb.z * 0.010
					var tpts: Array = []
					for j in range(1, 4):
						var ti := lskel.find_bone("mixamorig_" + sd + "HandThumb" + str(j))
						tpts.append((lskel.global_transform * lskel.get_bone_global_pose(ti)).origin)
					var ttip: Vector3 = tpts[2] + (tpts[2] - tpts[1]) * 0.85
					var apt: Vector3 = lgrip_pt if sd == "Right" else lfore
					var rel2: Vector3 = ttip - apt
					print("[BQHAND] LOBBYTHUMB ", wid, " ", sd, " tip_axis=%.3f" % (rel2 - lgb.y * rel2.dot(lgb.y)).length())
				print("[BQHAND] LOBBYPALM ", wid, " rpalm_grip=%.3f lpalm_fore=%.3f" % [(palms["Right"] as Vector3).distance_to(lgrip_pt), (palms["Left"] as Vector3).distance_to(lfore)])
			_cam.position = Vector3(0.50, 1.36, 3.05)
			_cam.look_at(Vector3(0, 1.02, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-lobby-%s.png" % [_tag, wid])
		preview.queue_free()
		await _wait(0.25)

	# ---------- preview finger closeups (Vitruvian char via profile) --
	if _mode == "preview":
		GS.profile["character"] = _char
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		GS.profile["loadout"] = {"primaries": ["bear"],
			"pistol": "pistol", "melee": "pan"}
		world.add_child(preview)
		await _wait(0.9)
		for wid in IDS:
			preview._build_gun(wid)
			preview._idle_alt = false
			preview._idle_timer = 999.0
			preview._idle_next = 999.0
			preview._idle_beh = ""
			preview._relaxed_w = 0.0
			await _wait(0.8)
			var gun_node: Node3D = preview._gun
			var grip_w: Vector3 = gun_node.global_position
			var fore_w: Vector3 = gun_node.global_transform \
				* Vector3(0, Weapons.fore_y_off(wid), -preview._gun_fore)
			print("[BQHAND] PREVIEW ", wid, " char=",
				preview._preview_character(), " grip=", grip_w,
				" fore=", fore_w)
			for pair in [["handgrip", grip_w], ["handfore", fore_w]]:
				var target: Vector3 = pair[1]
				_cam.fov = 30.0
				_cam.position = target + Vector3(-0.55, 0.22, 0.52)
				_cam.look_at(target)
				await _wait(0.25)
				await _shot("v69bq-%s-%s-%s.png" % [_tag, pair[0], wid])
			_cam.fov = 32.0
			_cam.position = Vector3(0.50, 1.36, 3.05)
			_cam.look_at(Vector3(0, 1.02, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-stand-%s.png" % [_tag, wid])
		preview.queue_free()
		await _wait(0.25)

	# ---------- match stand + finger closeups ----------
	if _mode in ["all", "stand"]:
		var p := Player.new()
		p.setup(1, "GunsQ", "human" if _char >= 5 else "remote", 1, null)
		p.position = Vector3(0, 0.05, 0)
		p.rotation.y = PI
		p.yaw = PI
		p.pitch = 0.0
		world.add_child(p)
		await _wait(0.6)
		p.carried = ["bear", "pistol"]
		if p._label:
			p._label.visible = false
		print("[BQHAND] CHAR id=", p._char_id)
		for c in p._skel.get_children():
			if c is MeshInstance3D:
				var mi := c as MeshInstance3D
				print("[BQHAND] MESH ", mi.name, " vis=", mi.visible,
					" surf=", mi.mesh.get_surface_count() if mi.mesh else -1,
					" aabb=", mi.get_aabb().size.snapped(Vector3.ONE * 0.01),
					" vr=", mi.visibility_range_begin, "/",
					mi.visibility_range_end)
		for wid in IDS:
			p.switch_weapon(wid)
			await _wait(0.35)
			p.set_physics_process(false)
			p.sprinting = false
			p.velocity = Vector3.ZERO
			p.stance = "stand"
			p.ads = false
			for i in range(38):
				p._animate(1.0 / 30.0, 0.0)
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var rh: Vector3 = (p._skel.global_transform
				* p._skel.get_bone_global_pose(p._bone_rh)).origin
			var lh: Vector3 = (p._skel.global_transform
				* p._skel.get_bone_global_pose(p._bone_lh)).origin
			var grip_w: Vector3 = p._gun_mount.global_position
			var fore_w: Vector3 = p._gun_mount.global_transform \
				* Vector3(0, Weapons.fore_y_off(wid), -p._fore_dist)
			# child AM palm-centre metric: palm = wrist + Y*52mm
			# (wrist->knuckle/2) + Z*10mm (palm hollow); grip point
			# is mount origin back along +z 18mm (player.gd offset)
			var gb0 := p._gun_mount.global_transform.basis.orthonormalized()
			var hb_r0 := (p._skel.global_transform.basis
				* p._skel.get_bone_global_pose(p._bone_rh).basis).orthonormalized()
			var hb_l0 := (p._skel.global_transform.basis
				* p._skel.get_bone_global_pose(p._bone_lh).basis).orthonormalized()
			var rpalm: Vector3 = rh + hb_r0.y * 0.052 + hb_r0.z * 0.010
			var lpalm: Vector3 = lh + hb_l0.y * 0.052 + hb_l0.z * 0.010
			var grip_pt: Vector3 = grip_w - gb0.z * 0.018 \
				- Vector3(0, 0.004, 0)
			print("[BQHAND] STAND ", wid,
				" rh_grip=%.3f lh_fore=%.3f rpalm_grip=%.3f lpalm_fore=%.3f fore_dist=%.3f ik=%.2f carry=%.2f wrist_r=%.2f wrist_l=%.2f" % [
				rh.distance_to(grip_w), lh.distance_to(fore_w),
				rpalm.distance_to(grip_pt), lpalm.distance_to(fore_w),
				p._fore_dist, p._ik_amount, p._carry_w,
				p._wrist_r_w, p._wrist_l_w],
				" rh_local=", p._hand_local(p._bone_rh).snapped(
					Vector3.ONE * 0.001),
				" lh_local=", p._hand_local(p._bone_lh).snapped(
					Vector3.ONE * 0.001),
				" grip_local=", p.to_local(grip_w).snapped(
					Vector3.ONE * 0.001),
				" fore_local=", p.to_local(fore_w).snapped(
					Vector3.ONE * 0.001),
				" r_sh=", _bone_local(p, "mixamorig_RightArm").snapped(
					Vector3.ONE * 0.001),
				" r_el=", _bone_local(p,
					"mixamorig_RightForeArm").snapped(
					Vector3.ONE * 0.001),
				" l_sh=", _bone_local(p, "mixamorig_LeftArm").snapped(
					Vector3.ONE * 0.001),
				" l_el=", _bone_local(p,
					"mixamorig_LeftForeArm").snapped(
					Vector3.ONE * 0.001))
			var gb := p._gun_mount.global_transform.basis.orthonormalized()
			var hb_r := (p._skel.global_transform.basis
				* p._skel.get_bone_global_pose(p._bone_rh).basis).orthonormalized()
			var hb_l := (p._skel.global_transform.basis
				* p._skel.get_bone_global_pose(p._bone_lh).basis).orthonormalized()
			print("[BQHAND] AXES ", wid, " gun_x=", gb.x.snapped(Vector3.ONE * 0.01),
				" gun_y=", gb.y.snapped(Vector3.ONE * 0.01),
				" gun_z=", gb.z.snapped(Vector3.ONE * 0.01),
				" rh_y=", hb_r.y.snapped(Vector3.ONE * 0.01),
				" rh_z=", hb_r.z.snapped(Vector3.ONE * 0.01),
				" lh_y=", hb_l.y.snapped(Vector3.ONE * 0.01),
				" lh_z=", hb_l.z.snapped(Vector3.ONE * 0.01))
			# child AQ diagnostics: left IK target error / reach and
			# right fingertip distance to the grip/handle axis
			# (axis = gun_y through grip_pt; fingers should curl
			# around it, tips ~25-45mm from the axis, not dangling)
			var ltgt: Vector3 = p._ik_target.global_position \
				if p._ik_target else Vector3.INF
			var lsh_w: Vector3 = (p._skel.global_transform \
				* p._skel.get_bone_global_pose( \
				p._skel.find_bone("mixamorig_LeftArm"))).origin
			var lel_w: Vector3 = (p._skel.global_transform \
				* p._skel.get_bone_global_pose( \
				p._skel.find_bone("mixamorig_LeftForeArm"))).origin
			print("[BQHAND] LEFT ", wid,
				" wrist_tgt_err=%.3f sh_tgt=%.3f arm_len=%.3f tgt_local=" % [
				lh.distance_to(ltgt), lsh_w.distance_to(ltgt),
				lsh_w.distance_to(lel_w) + lel_w.distance_to(lh)],
				p.to_local(ltgt).snapped(Vector3.ONE * 0.001))
			for side in ["Right", "Left"]:
				var axis_pt: Vector3 = grip_pt if side == "Right" else fore_w
				var line := ""
				for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
					var pts: Array = []
					for j in range(1, 4):
						var bn: String = "mixamorig_" + side + "Hand" + finger + str(j)
						var bi := p._skel.find_bone(bn)
						pts.append((p._skel.global_transform \
							* p._skel.get_bone_global_pose(bi)).origin)
					var tip: Vector3 = pts[2] + (pts[2] - pts[1]) * 0.85
					var rel: Vector3 = tip - axis_pt
					var axis_d: float = (rel - gb.y * rel.dot(gb.y)).length()
					var seg1: Vector3 = (pts[1] - pts[0]).normalized()
					var seg2: Vector3 = (pts[2] - pts[1]).normalized()
					var bend := rad_to_deg(seg1.angle_to(seg2))
					line += " %s_tip=%.3f_bend=%.0f" % [finger.left(3), axis_d, bend]
				print("[BQHAND] FINGERS ", wid, " ", side, line)
			if _sweep and p._life_rig:
				var rig = p._life_rig
				var orig: Array = []
				for spec in rig._fingers:
					orig.append([spec[1], spec[2]])
				var variants := [["b-035r_c12", 1.2, Vector3(-0.35,0,1).normalized()], ["b-035r_c14", 1.4, Vector3(-0.35,0,1).normalized()], ["b-035r_c16", 1.6, Vector3(-0.35,0,1).normalized()], ["b-05r_c12", 1.2, Vector3(-0.5,0,1).normalized()], ["b-05r_c16", 1.6, Vector3(-0.5,0,1).normalized()], ["b-05r_c18", 1.8, Vector3(-0.5,0,1).normalized()], ["b-065r_c14", 1.4, Vector3(-0.65,0,1).normalized()], ["b-065r_c16", 1.6, Vector3(-0.65,0,1).normalized()], ["b-05r-025u_c14", 1.4, Vector3(-0.5,-0.25,1).normalized()], ["b-05r-025u_c16", 1.6, Vector3(-0.5,-0.25,1).normalized()]]
				for varr in variants:
					for i in range(rig._fingers.size()):
						var spec: Array = rig._fingers[i]
						if String(spec[3]) == "Right" and String(spec[4]) == "Thumb":
							spec[1] = float(orig[i][0]) * float(varr[1])
							spec[2] = varr[2]
					await _wait(0.22)
					var tpts2: Array = []
					for j in range(1, 4):
						var ti2 := p._skel.find_bone("mixamorig_RightHandThumb" + str(j))
						tpts2.append((p._skel.global_transform * p._skel.get_bone_global_pose(ti2)).origin)
					var tip2: Vector3 = tpts2[2] + (tpts2[2] - tpts2[1]) * 0.85
					var rel3: Vector3 = tip2 - grip_pt
					var bend2 := rad_to_deg((tpts2[1]-tpts2[0]).normalized().angle_to((tpts2[2]-tpts2[1]).normalized()))
					print("[BQHAND] SWEEP ", wid, " ", varr[0], " tip_axis=%.3f bend=%.0f tip_local=" % [(rel3 - gb.y * rel3.dot(gb.y)).length(), bend2], p.to_local(tip2).snapped(Vector3.ONE*0.001), " grip_local=", p.to_local(grip_pt).snapped(Vector3.ONE*0.001))
				for i in range(rig._fingers.size()):
					rig._fingers[i][1] = orig[i][0]
					rig._fingers[i][2] = orig[i][1]
				await _wait(0.2)
			_cam.fov = 32.0
			_cam.position = Vector3(0.62, 1.44, 3.15)
			_cam.look_at(Vector3(0, 1.05, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-stand-%s.png" % [_tag, wid])
			# finger-proof closeups: character faces +z, gun on world
			# -x side; front-right offset sees the wrap, body peeche.
			_cam.fov = 30.0
			_cam.position = grip_w + Vector3(-0.30, 0.10, 0.68)
			_cam.look_at(grip_w + Vector3(0, -0.03, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-handgrip-%s.png" % [_tag, wid])
			_cam.position = fore_w + Vector3(-0.30, 0.10, 0.68)
			_cam.look_at(fore_w + Vector3(0, -0.03, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-handfore-%s.png" % [_tag, wid])
			# child AQ: lateral profile (wrap read, gear kam occlude)
			_cam.position = grip_w + Vector3(-0.78, 0.14, 0.30)
			_cam.look_at(grip_w + Vector3(0, -0.02, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-handside-%s.png" % [_tag, wid])
			_cam.position = fore_w + Vector3(-0.78, 0.14, 0.30)
			_cam.look_at(fore_w + Vector3(0, -0.02, 0))
			await _wait(0.2)
			await _shot("v69bq-%s-foreside-%s.png" % [_tag, wid])
			_cam.fov = 32.0
		p.queue_free()
		await _wait(0.25)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[BQHAND] DONE tag=", _tag, " mode=", _mode)
	get_tree().quit(0)
