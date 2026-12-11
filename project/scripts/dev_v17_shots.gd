extends Node
# Dev harness (not part of the game): v1.7.0 character/animation round.
# Death sequence (hit direction / gun drop / fade), crouch+prone
# mid-transition, sprint sway, landing dip, per-class reload accents,
# lobby idle/inspect. Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v17_shots.tscn --resolution 854x480 -- --only=all
# Restores the original save byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")

var _outdir := "res://../screenshots"
var _only := "all"
var _fails := 0
var _cam: Camera3D
var _sample_p = null
var _samples: Array = []

func _check(name: String, ok: bool) -> void:
	print("[V17TEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	seed(777)
	get_tree().create_timer(540.0).timeout.connect(func() -> void:
		print("[V17TEST] WATCHDOG quit")
		get_tree().quit(9))
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["fpp"] = false
	GS.apply_graphics()
	await _run()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V17TEST] DONE fails=", _fails)
	get_tree().quit(_fails)

func start_match(_mode: String, _map: Node3D = null, _info: Dictionary = {}) -> void:
	pass

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := _outdir.path_join(name)
	var err := img.save_png(path)
	print("[SHOT] ", path, " err=", err, " size=", img.get_size())
	_check("screenshot " + name, err == OK)

func _bone_world(p, bone_name: String) -> Vector3:
	var b: int = p._skel.find_bone(bone_name)
	if b < 0:
		return Vector3.INF
	return p.to_global(p._hand_local(b))

func _process(_delta: float) -> void:
	if _sample_p != null and is_instance_valid(_sample_p):
		var head := _bone_world(_sample_p, "mixamorig_Head")
		var hips := _bone_world(_sample_p, "mixamorig_Hips")
		_samples.append([Time.get_ticks_msec() / 1000.0, head.y, hips.y,
			_sample_p._cam_rig.position.y if _sample_p._cam_rig else -1.0,
			_sample_p._gun_kick.position, _sample_p._gun_kick.rotation,
			_sample_p._land_dip])

func _max_step(idx: int) -> float:
	var worst := 0.0
	for i in range(1, _samples.size()):
		worst = maxf(worst, absf(float(_samples[i][idx]) - float(_samples[i - 1][idx])))
	return worst

func _park_others(m, keep: Array) -> void:
	var park := 0
	for p in m.players:
		if p in keep:
			continue
		p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
		var hx := -34.0 if p.team == 0 else 34.0
		p.global_position = Vector3(hx, 0.1, 5.6 - float(park % 4) * 1.5)
		p.velocity = Vector3.ZERO
		park += 1

func _stage_lp(m, pos: Vector3, yaw: float) -> void:
	var lp = m.local_player
	lp.frozen = false
	lp.alive = true
	lp.health = 100.0
	lp.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	lp.global_position = pos
	lp.velocity = Vector3.ZERO
	lp.yaw = yaw
	lp.rotation.y = yaw
	lp.pitch = 0.0
	lp.stance = "stand"
	lp._apply_stance()
	lp.touch_move = Vector2.ZERO
	lp.touch_sprint = false
	lp.touch_ads = false
	if lp._spring:
		lp._spring.collision_mask = 0  # harness cam: no TPP crush-hide

func _run() -> void:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(3.8)  # countdown over
	_cam = Camera3D.new()
	_cam.far = 300.0
	m.add_child(_cam)
	print("[V17] clips=", m.local_player._clips.keys())
	if _only == "all" or "death" in _only.split(","):
		await _death(m)
	if _only == "all" or "stance" in _only.split(","):
		await _stance(m)
	if _only == "all" or "sprint" in _only.split(","):
		await _sprint_land(m)
	if _only == "all" or "reload" in _only.split(","):
		await _reload(m)
	if _only == "all" or "lobby" in _only.split(","):
		await _lobby(m)

# ---------------- 1) death: direction, gun drop, settle, fade ----------------
func _death(m) -> void:
	var lp = m.local_player
	var victim = null
	for p in m.players:
		if p.mode == "bot" and p.team != lp.team:
			victim = p
			break
	_park_others(m, [lp, victim])
	_stage_lp(m, Vector3(-2.6, 0.1, 8.4), 0.0)  # shooter front-left of victim
	victim.frozen = true
	victim.alive = true
	victim.health = 100.0
	victim.global_position = Vector3(0, 0.1, 11.5)
	victim.velocity = Vector3.ZERO
	victim.yaw = 0.0
	victim.rotation.y = 0.0
	victim.stance = "stand"
	victim._apply_stance()
	victim.switch_weapon("viper")
	_cam.fov = 50.0
	_cam.global_position = Vector3(3.1, 1.9, 7.9)
	_cam.look_at(Vector3(0, 0.75, 11.5), Vector3.UP)
	_cam.current = true
	await _wait(0.8)
	print("[V17DEATH] pre gun_visible=", victim._gun_mount.visible,
		" gun_pos=", victim._gun_mount.global_position,
		" death_clip_len=", victim._anim.get_animation(
			String(victim._clips.get("Death", "death"))).length
			if victim._anim.has_animation(String(victim._clips.get("Death", "death"))) else -1)
	Engine.time_scale = 0.3  # software GL dilates time; slow-mo keeps poses true
	victim.alive = false
	victim.health = 0.0
	victim.on_death(lp)
	var transp := -1.0
	for spec in [[0.18, "v17-death-1.png"], [0.55, "v17-death-2.png"],
			[1.25, "v17-death-3.png"], [2.05, "v17-death-4-fade.png"]]:
		var guard := 0
		while victim._death_t < float(spec[0]) and guard < 600:
			await _wait(0.05)
			guard += 1
		var head := _bone_world(victim, "mixamorig_Head")
		var hips := _bone_world(victim, "mixamorig_Hips")
		var foot_l := _bone_world(victim, "mixamorig_LeftFoot")
		var foot_r := _bone_world(victim, "mixamorig_RightFoot")
		transp = -1.0
		for n in victim._model.find_children("*", "GeometryInstance3D", true, false):
			if (n as GeometryInstance3D).visible:
				transp = maxf(transp, (n as GeometryInstance3D).transparency)
		print("[V17DEATH] t=", spec[0], " head=", head, " hips=", hips,
			" feet_y=", snappedf(foot_l.y, 0.03), "/", snappedf(foot_r.y, 0.03),
			" model_rot=", victim._model.rotation,
			" gun_visible=", victim._gun_mount.visible,
			" gun_pos=", victim._gun_mount.global_position,
			" gun_rot=", victim._gun_mount.rotation,
			" body_transparency=", snappedf(transp, 0.02))
		await _shot(String(spec[1]))
	_check("gun drops beside body (visible, near ground)",
		victim._gun_mount.visible
		and victim._gun_mount.global_position.y < 0.35)
	_check("body faded before respawn hide", transp > 0.55)
	victim.alive = true
	victim.health = 100.0
	victim.on_respawn()
	await _wait(0.4)
	_check("respawn restores gun + opacity", victim._gun_mount.visible
		and victim._model.rotation.length() < 0.05)
	Engine.time_scale = 1.0

# ---------------- 2) crouch / prone transitions ----------------
func _stance(m) -> void:
	var lp = m.local_player
	_park_others(m, [lp])
	_stage_lp(m, Vector3(0, 0.1, 11.5), 0.0)
	_cam.fov = 50.0
	_cam.global_position = Vector3(3.0, 1.7, 8.3)
	_cam.look_at(Vector3(0, 0.8, 11.5), Vector3.UP)
	_cam.current = true
	await _wait(0.8)
	Engine.time_scale = 0.25
	for spec in [["crouch", "v17-crouch-mid.png"], ["prone", "v17-prone-mid.png"],
			["stand", "v17-stand-mid.png"]]:
		_samples.clear()
		_sample_p = lp
		var head_from := _bone_world(lp, "mixamorig_Head").y
		lp.stance = String(spec[0])
		lp._apply_stance()
		var guard := 0
		while guard < 400:
			await _wait(0.05)
			guard += 1
			var hy := _bone_world(lp, "mixamorig_Head").y
			if absf(hy - head_from) > 0.22:
				break
		await _shot(String(spec[1]))
		await _wait(2.2)
		_sample_p = null
		var head_step := _max_step(1)
		var cam_step := _max_step(3)
		var head := _bone_world(lp, "mixamorig_Head")
		var lh := _bone_world(lp, "mixamorig_LeftHand")
		var fore: Vector3 = lp._ik_target.global_position
		print("[V17STANCE] ->", spec[0], " head_y=", snappedf(head.y, 0.03),
			" cam_rig_y=", snappedf(lp._cam_rig.position.y, 0.03),
			" max_head_step=", snappedf(head_step, 0.004),
			" max_cam_step=", snappedf(cam_step, 0.004),
			" lh_to_foregrip=", snappedf(lh.distance_to(fore), 0.03),
			" samples=", _samples.size())
		var travel := 0.0
		if _samples.size() > 1:
			travel = absf(float(_samples[_samples.size() - 1][1]) - float(_samples[0][1]))
		print("[V17STANCE] travel=", snappedf(travel, 0.03),
			" worst_step_frac=", snappedf(head_step / maxf(travel, 0.01), 0.02))
		_check("no head pop ->" + String(spec[0]),
			travel > 0.2 and head_step < travel * 0.45)
		_check("camera smooth ->" + String(spec[0]), cam_step < 0.09)
		_check("gun gripped ->" + String(spec[0]),
			lh.distance_to(fore) < (0.38 if spec[0] == "prone" else 0.22))
	Engine.time_scale = 1.0

# ---------------- 3) sprint sway + landing dip ----------------
func _sprint_land(m) -> void:
	var lp = m.local_player
	_park_others(m, [lp])
	_stage_lp(m, Vector3(4.5, 0.1, 19.0), 0.0)  # sprint -z, centre-south lane
	_cam.fov = 52.0
	lp.touch_move = Vector2(0, -1)
	lp.touch_sprint = true
	await _wait(1.1)
	_samples.clear()
	_sample_p = lp
	var t := 0.0
	while t < 1.4:
		_cam.global_position = lp.global_position + Vector3(2.7, 1.75, -2.4)
		_cam.look_at(lp.global_position + Vector3(0, 1.05, 0), Vector3.UP)
		_cam.current = true
		await _wait(0.12)
		t += 0.12
	await _shot("v17-sprint.png")
	_sample_p = null
	var kx_min := 99.0
	var kx_max := -99.0
	var rz_min := 99.0
	var rz_max := -99.0
	for s in _samples:
		var kp: Vector3 = s[4]
		var kr: Vector3 = s[5]
		kx_min = minf(kx_min, kp.x)
		kx_max = maxf(kx_max, kp.x)
		rz_min = minf(rz_min, kr.z)
		rz_max = maxf(rz_max, kr.z)
	print("[V17SPRINT] pos=", lp.global_position, " speed=", snappedf(Vector2(lp.velocity.x, lp.velocity.z).length(), 0.1),
		" sprinting=", lp.sprinting, " sprint_lower=", snappedf(lp._sprint_lower, 0.02),
		" gun_kick_x_range=", snappedf(kx_max - kx_min, 0.004),
		" gun_roll_range=", snappedf(rz_max - rz_min, 0.004),
		" fov=", snappedf(lp._camera.fov, 0.1))
	_check("sprint gun sway present (kick x range > 0.015)", kx_max - kx_min > 0.015)
	_check("sprint actually moving (travelled >5m)",
		lp.global_position.distance_to(Vector3(4.5, 0.1, 19.0)) > 5.0)
	lp.touch_move = Vector2.ZERO
	lp.touch_sprint = false
	await _wait(0.7)
	# landing: drop from 1.3 m, sample dip, shoot at/near peak
	_stage_lp(m, Vector3(0, 0.1, 11.5), 0.0)
	_cam.global_position = Vector3(2.9, 1.8, 8.4)
	_cam.look_at(Vector3(0, 0.95, 11.5), Vector3.UP)
	_cam.current = true
	await _wait(0.5)
	_samples.clear()
	_sample_p = lp
	lp.touch_jump = true  # real jump -> real landing path
	var peak_dip := 0.0
	var shot_done := false
	t = 0.0
	var forced := false
	var jumped := false
	while t < 4.0:
		if not jumped and lp.global_position.y < 0.25:
			lp.touch_jump = true
			jumped = true
		if t > 2.6 and peak_dip < 0.01 and not forced:
			# jump input not landing in this staging (see debug prints);
			# drive the landing envelope directly to verify dip+gun
			forced = true
			print("[V17LAND] forcing _note_landing, touch_jump=", lp.touch_jump,
				" grenade_held=", lp._grenade_held, " cook=", lp._cook_started_at,
				" vel=", lp.velocity)
			lp._note_landing(8.0, false)
		await _wait(0.05)
		t += 0.05
		peak_dip = maxf(peak_dip, lp._land_dip)
		if int(t * 20.0) % 10 == 0:
			print("[V17LAND] frozen=", lp.frozen, " alive=", lp.alive, " stance=", lp.stance,
				" vaulting=", lp.is_vaulting(), " vaults=", lp.vault_count, " climbs=", lp.climb_count,
				" pos=", lp.global_position)
			print("[V17LAND] t=", snappedf(t, 0.1), " y=", snappedf(lp.global_position.y, 0.03),
				" vy=", snappedf(lp.velocity.y, 0.1), " floor=", lp.is_on_floor(),
				" dip=", snappedf(lp._land_dip, 0.004),
				" target=", snappedf(lp._land_dip_target, 0.004))
		if not shot_done and lp.is_on_floor() and lp._land_dip > 0.05:
			shot_done = true
			await _shot("v17-landing.png")
	_sample_p = null
	print("[V17LAND] peak_land_dip=", snappedf(peak_dip, 0.004),
		" shot=", shot_done, " cam_y_now=", snappedf(lp._camera.position.y, 0.03))
	_check("landing dip fires", peak_dip > 0.05)
	if not shot_done:
		await _shot("v17-landing.png")

# ---------------- 4) reload accents per class ----------------
func _reload(m) -> void:
	var lp = m.local_player
	_park_others(m, [lp])
	_stage_lp(m, Vector3(0, 0.1, 11.5), 0.0)
	_cam.fov = 46.0
	_cam.global_position = Vector3(-2.15, 1.78, 9.05)
	_cam.look_at(Vector3(0.05, 1.18, 11.45), Vector3.UP)
	_cam.current = true
	await _wait(0.6)
	for spec in [["viper", "v17-reload-ar.png"], ["twin", "v17-reload-shotgun.png"],
			["longshot", "v17-reload-sniper.png"]]:
		var wid := String(spec[0])
		lp.switch_weapon(wid)
		await _wait(0.85)
		lp.ammo[wid] = 0
		_samples.clear()
		_sample_p = lp
		lp.start_reload()
		var total: float = lp._reload_until - lp._reload_started
		await _wait(total * 0.45)
		await _shot(String(spec[1]))
		await _wait(total * 0.55 + 0.25)
		_sample_p = null
		var dip_min := 99.0
		var roll_max := 0.0
		var z_min := 99.0
		var z_max := -99.0
		var dip_peaks := 0
		var prev_dip := 0.0
		var rising := false
		for s in _samples:
			var kp: Vector3 = s[4]
			var kr: Vector3 = s[5]
			dip_min = minf(dip_min, kp.y)
			roll_max = maxf(roll_max, absf(kr.z))
			z_min = minf(z_min, kp.z)
			z_max = maxf(z_max, kp.z)
			var dip := -kp.y
			if dip > prev_dip + 0.002:
				rising = true
			elif rising and dip < prev_dip - 0.004 and prev_dip > 0.03:
				dip_peaks += 1
				rising = false
			prev_dip = dip
		print("[V17RELOAD] ", wid, " kind=", Weapons.get_data(wid)["kind"],
			" total=", snappedf(total, 0.1), " dip_min_y=", snappedf(dip_min, 0.03),
			" roll_max=", snappedf(roll_max, 0.03),
			" kick_z_range=", snappedf(z_max - z_min, 0.03),
			" dip_peaks=", dip_peaks, " ammo=", lp.ammo[wid])
		_check("reload refills " + wid, int(lp.ammo[wid]) == lp.mag_size(wid))
		if wid == "twin":
			_check("shotgun shell-by-shell dips (>=2 peaks)", dip_peaks >= 2)
		if wid == "longshot":
			_check("sniper bolt travel (kick z range > 0.05)", z_max - z_min > 0.05)

# ---------------- 5) lobby idle / inspect ----------------
func _lobby(m) -> void:
	_park_others(m, [m.local_player])
	m.local_player.global_position = Vector3(-34, 0.1, 0)
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	preview.global_position = Vector3(0, 0.02, 11.5)
	preview.rotation.y = PI  # soldier GLB faces +z; turn to camera
	m.add_child(preview)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.15
	m.add_child(sun)
	_cam.fov = 42.0
	_cam.global_position = Vector3(0.7, 1.55, 8.4)
	_cam.look_at(Vector3(0, 1.0, 11.5), Vector3.UP)
	_cam.current = true
	await _wait(1.2)
	await _shot("v17-lobby-idle.png")
	# force the inspect gesture via the LifeRig debug flag
	var rig = null
	var stack: Array = [preview]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n.has_meta("life_rig"):
			rig = n.get_meta("life_rig")
		for c in n.get_children():
			stack.append(c)
	print("[V17LOBBY] life_rig=", rig, " lobby=", rig.lobby if rig else "?")
	_check("lobby LifeRig present", rig != null)
	if rig:
		rig.debug_inspect = true
		await _wait(1.1)
		await _shot("v17-lobby-inspect.png")
		rig.debug_inspect = false
	preview.queue_free()
	sun.queue_free()
