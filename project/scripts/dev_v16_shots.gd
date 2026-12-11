extends Node
# Dev harness (not part of the game): v1.6.0 bot-roof + vault-polish round.
# 1) Dedicated sniper bot roof route: warehouse door -> step crate climb ->
#    container roof climb -> prone dwell -> descend to ground, all observed
#    live (no teleport after placement at the route start, log proof).
# 2) Sideways + forward vault frozen mid-mantle: screenshots + leg-bone
#    clip measurement against the barrier box.
# 3) Fore-grip IK visual check: close-up screenshot + left-hand distance
#    to the fore-grip target for every gun class.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v16_shots.tscn --resolution 960x540 -- --only=all
# Restores the original save byte-for-byte.

const MatchScript := preload("res://scripts/match.gd")

var _outdir := "res://../screenshots"
var _only := "all"
var _fails := 0
var _cam: Camera3D

func _check(name: String, ok: bool) -> void:
	print("[V16TEST] ", "PASS " if ok else "FAIL ", name)
	if not ok:
		_fails += 1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	seed(12345)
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
	print("[V16TEST] DONE fails=", _fails)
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

func _run() -> void:
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(3.8)  # countdown over
	_cam = Camera3D.new()
	_cam.far = 300.0
	m.add_child(_cam)
	if _only in ["all", "roof"]:
		await _roof(m)
	if _only in ["all", "vault"]:
		await _vault(m)
	if _only in ["all", "grip"]:
		await _grip(m)

# ---------------- 1) bot roof route ----------------
func _roof(m) -> void:
	# route-choice frequency: sniper _make_route should sometimes roof
	var roof_picks := 0
	for i in range(40):
		var r: Array = m._make_route(0, 1, "sniper")
		if (r[r.size() - 1] as Vector3).y > 1.5:
			roof_picks += 1
	print("[V16ROOF] sniper route picks roof=", roof_picks, "/40")
	_check("sniper sometimes picks roof route", roof_picks >= 8)

	var bot = null
	for p in m.players:
		if p.mode == "bot" and p.team == 0 and p.weapon_id in ["marksman", "longshot"]:
			bot = p
			break
	if bot == null:
		for p in m.players:
			if p.mode == "bot" and p.team == 0:
				bot = p
				break
		bot.switch_weapon("longshot")
	print("[V16ROOF] bot=", bot.pname, " weapon=", bot.weapon_id, " team=", bot.team)
	# park everyone else inside the spawn huts (walls block LOS/combat)
	var park := 0
	for p in m.players:
		if p == bot:
			continue
		p.frozen = true
		p.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
		# deep hut corners: no sightline from the centre lane (a parked
		# enemy near the door made the sniper prone-hold at route start)
		var hx := -34.0 if p.team == 0 else 34.0
		p.global_position = Vector3(hx, 0.1, 5.6 - float(park % 4) * 1.5)
		p.velocity = Vector3.ZERO
		park += 1
	bot.frozen = false
	bot.health = 100.0
	bot.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	var route: Array = m._make_roof_route(0, 2)
	print("[V16ROOF] route=", route)
	bot.global_position = Vector3(-24, 0.1, 0)
	bot.velocity = Vector3.ZERO
	bot.bot_init_route(route, bot._bot_skill, 2, "sniper")
	var climb0: int = bot.climb_count
	var vault0: int = bot.vault_count
	var max_y := 0.0
	var saw_crate := false
	var saw_roof := false
	var dwell_t := 0.0  # wall seconds prone on roof (hold uses wall clock)
	var dwell_start_msec := 0
	var dwell_done := false
	var descended := false
	var cycles := 0
	var forced := false
	var shot_taken := false
	var t := 0.0
	var log_t := 0.0
	while t < 90.0 and not descended:
		await _wait(0.25)
		t += 0.25
		log_t += 0.25
		var pos: Vector3 = bot.global_position
		max_y = maxf(max_y, pos.y)
		if pos.y > 1.05 and pos.y < 2.0:
			saw_crate = true
		if pos.y > 2.3:
			saw_roof = true
		var dwelling: bool = saw_roof and pos.y > 2.3 \
			and bot.stance == "prone" and bot._bot_hold_until > 0.0
		if dwelling:
			if dwell_start_msec == 0:
				dwell_start_msec = Time.get_ticks_msec()
			dwell_t = (Time.get_ticks_msec() - dwell_start_msec) / 1000.0
			if not shot_taken and dwell_t >= 0.5:
				shot_taken = true
				_cam.global_position = pos + Vector3(-3.4, 1.5, -2.8)  # inside warehouse, above container
				_cam.look_at(pos + Vector3(0, 0.4, 0), Vector3.UP)
				_cam.current = true
				await _shot("v16-bot-roof.png")
			if dwell_t >= 3.0 and not dwell_done:  # wall seconds
				# observed enough: shorten the 8-14 s dwell so the natural
				# expiry path (bot_new_route) runs inside the test window
				dwell_done = true
				bot._bot_hold_until = Time.get_ticks_msec() / 1000.0 + 0.5
				print("[V16ROOF] dwell observed ", dwell_t,
					"s, shortening hold to observe descend")
		if dwell_done and pos.y < 0.5:
			descended = true
		if saw_roof and dwell_t >= 3.0:
			dwell_done = true
		# if the fresh route is another roof route, dwell+shorten again;
		# after 3 cycles force a ground route so descend is still proven
		if dwell_done and not descended and bot._bot_route.size() > 0 \
				and (bot._bot_route[bot._bot_route.size() - 1] as Vector3).y > 1.5 \
				and bot._bot_route_idx >= bot._bot_route.size() - 1 \
				and bot._bot_hold_until <= 0.0 and pos.y > 2.3:
			cycles += 1
			if cycles >= 3 and not forced:
				forced = true
				bot.bot_init_route(m._make_route(0, 1, "rusher"),
					bot._bot_skill, 1, "rusher")
				print("[V16ROOF] forced ground route after roof cycles")
		if log_t >= 1.0:
			log_t = 0.0
			print("[V16ROOF] t=", snappedf(t, 0.1), " pos=", pos,
				" stance=", bot.stance, " wp=", bot._bot_route_idx,
				"/", bot._bot_route.size(), " climb=", bot.climb_count - climb0,
				" vault=", bot.vault_count - vault0, " hold=",
				snappedf(bot._bot_hold_until - Time.get_ticks_msec() / 1000.0, 0.1),
				" alive=", bot.alive)
	print("[V16ROOF] RESULT max_y=", snappedf(max_y, 0.01),
		" crate=", saw_crate, " roof=", saw_roof, " dwell_s=",
		snappedf(dwell_t, 0.1), " descended=", descended,
		" climbs=", bot.climb_count - climb0, " vaults=",
		bot.vault_count - vault0, " forced_ground=", forced,
		" end_pos=", bot.global_position)
	_check("bot climbed step crate (y 1.05..2.0)", saw_crate)
	_check("bot reached container roof (y>2.3)", saw_roof)
	_check("bot climbed twice (crate+roof)", bot.climb_count - climb0 >= 2)
	_check("bot dwelled prone on roof >=3s", dwell_t >= 3.0)
	_check("bot descended to ground after dwell", descended)

# ---------------- 2) vault polish / leg clip ----------------
func _leg_clip(p, box_min: Vector3, box_max: Vector3) -> float:
	# measure the rendered pose: re-apply hand/leg IK synchronously so a
	# timer callback landing between AnimationPlayer and frame_pre_draw
	# cannot read the raw clip pose instead
	p._apply_hand_ik()
	for side in ["Left", "Right"]:
		print("[V16VAULT] ", side, " hip=",
			_bone_world(p, "mixamorig_" + side + "UpLeg"),
			" footik_amount=", p._foot_ik.get(side, {}).get("amount", -1))
	# worst penetration: sample knee->foot segments, return min signed
	# clearance to the box (negative = inside the obstacle)
	var worst := 99.0
	for side in ["Left", "Right"]:
		var knee := _bone_world(p, "mixamorig_" + side + "Leg")
		var foot := _bone_world(p, "mixamorig_" + side + "Foot")
		var toe := _bone_world(p, "mixamorig_" + side + "ToeBase")
		print("[V16VAULT] ", side, " knee=", knee, " foot=", foot, " toe=", toe)
		for i in range(11):
			var f := float(i) / 10.0
			for pt in [knee.lerp(foot, f), foot.lerp(toe, f)]:
				var d := Vector3(
					maxf(box_min.x - pt.x, pt.x - box_max.x),
					maxf(box_min.y - pt.y, pt.y - box_max.y),
					maxf(box_min.z - pt.z, pt.z - box_max.z))
				# outside: max component; inside: negative depth
				var clear: float = maxf(d.x, maxf(d.y, d.z)) \
					if (d.x > 0.0 or d.y > 0.0 or d.z > 0.0) \
					else -minf(-d.x, minf(-d.y, -d.z))
				worst = minf(worst, clear)
	return worst

func _vault(m) -> void:
	var lp = m.local_player
	for p in m.players:
		if p != lp:
			p.frozen = true
			p.global_position = Vector3(31 if p.team == 1 else -31, 0.1,
				-5.0 + float(p.get_index() % 4) * 1.6)
	lp.frozen = false
	lp.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	lp.health = 100.0
	MapBuilder.add_tex_box(m, Vector3(0, 0.55, 11.0), Vector3(3.6, 1.1, 0.5),
		"concrete", Color(0.72, 0.70, 0.66))
	await _wait(0.2)
	var box_min := Vector3(-1.8, 0.0, 10.75)
	var box_max := Vector3(1.8, 1.1, 11.25)

	# sideways vault: facing +x, travel -z, freeze mid-mantle
	lp.global_position = Vector3(0, 0.1, 12.0)
	lp.velocity = Vector3.ZERO
	lp.yaw = -PI / 2.0
	lp.rotation.y = lp.yaw
	lp.pitch = 0.0
	await _wait(0.25)
	Engine.time_scale = 0.3
	_check("sideways vault starts", lp.try_vault(Vector3(0, 0, -1))
		and lp._vault_sideways)
	var t := 0.0
	while lp._vault_t < 0.5 and t < 1.5:
		await _wait(0.02)
		t += 0.02
	lp.frozen = true
	Engine.time_scale = 1.0
	_cam.global_position = Vector3(3.4, 1.8, 13.6)
	_cam.look_at(Vector3(0, 0.9, 11.2), Vector3.UP)
	_cam.current = true
	await _wait(1.6)  # software GL: let plant/tuck IK settle
	print("[V16VAULT] sideways t=", lp._vault_t, " pos=", lp.global_position,
		" ledge=", lp._vault_ledge, " plant_w=", lp._plant_weight,
		" side_sign=", lp._vault_side_sign)
	var clear_side := _leg_clip(lp, box_min, box_max)
	print("[V16VAULT] sideways leg clearance=", snappedf(clear_side, 0.001))
	_check("sideways legs clear barrier (>-0.04)", clear_side > -0.04)
	await _shot("v16-vault-sideways.png")
	lp.frozen = false
	t = 0.0
	while lp.is_vaulting() and t < 2.0:
		await _wait(0.1)
		t += 0.1
	_check("sideways landed beyond, facing kept",
		lp.global_position.z < 10.6 and absf(lp.yaw + PI / 2.0) < 0.01)

	# forward vault: same barrier, facing travel
	lp.global_position = Vector3(0, 0.1, 12.0)
	lp.velocity = Vector3.ZERO
	lp.yaw = 0.0
	lp.rotation.y = 0.0
	await _wait(0.25)
	Engine.time_scale = 0.3
	_check("forward vault starts", lp.try_vault(Vector3(0, 0, -1)))
	t = 0.0
	while lp._vault_t < 0.5 and t < 1.5:
		await _wait(0.02)
		t += 0.02
	lp.frozen = true
	Engine.time_scale = 1.0
	_cam.global_position = Vector3(3.2, 1.9, 13.8)
	_cam.look_at(Vector3(0, 0.9, 11.2), Vector3.UP)
	_cam.current = true
	await _wait(1.6)
	print("[V16VAULT] forward t=", lp._vault_t, " pos=", lp.global_position,
		" ledge=", lp._vault_ledge, " plant_w=", lp._plant_weight)
	var clear_fwd := _leg_clip(lp, box_min, box_max)
	print("[V16VAULT] forward leg clearance=", snappedf(clear_fwd, 0.001))
	_check("forward legs clear barrier (>-0.04)", clear_fwd > -0.04)
	await _shot("v16-vault-forward.png")
	lp.frozen = false
	t = 0.0
	while lp.is_vaulting() and t < 2.0:
		await _wait(0.1)
		t += 0.1
	_check("forward landed beyond", lp.global_position.z < 10.6)

# ---------------- 3) fore-grip IK, all gun classes ----------------
func _grip(m) -> void:
	var lp = m.local_player
	for p in m.players:
		if p != lp:
			p.frozen = true
			p.global_position = Vector3(31 if p.team == 1 else -31, 0.1,
				-5.0 + float(p.get_index() % 4) * 1.6)
	lp.frozen = false
	lp.invincible_until = Time.get_ticks_msec() / 1000.0 + 300.0
	lp.health = 100.0
	lp.global_position = Vector3(0, 0.1, 8.0)
	lp.velocity = Vector3.ZERO
	lp.yaw = 0.0
	lp.rotation.y = 0.0
	lp.pitch = 0.0
	lp.touch_ads = true  # human input overwrites lp.ads every frame
	_cam.fov = 48.0
	_cam.global_position = Vector3(-1.65, 1.72, 5.85)
	_cam.look_at(Vector3(0.02, 1.24, 7.92), Vector3.UP)
	_cam.current = true
	await _wait(0.3)
	# one per class + both snipers (fore_frac differs most there)
	for wid in ["viper", "wasp", "twin", "marksman", "longshot", "buzzsaw"]:
		lp.switch_weapon(wid)
		lp.touch_ads = true
		await _wait(1.4)  # equip raise + IK amount settle (software GL)
		lp._apply_hand_ik()  # measure rendered pose, not raw clip pose
		var lh := _bone_world(lp, "mixamorig_LeftHand")
		var rh := _bone_world(lp, "mixamorig_RightHand")
		var target: Vector3 = lp._ik_target.global_position
		var dist := lh.distance_to(target)
		print("[V16GRIP] ", wid, " kind=", Weapons.get_data(wid)["kind"],
			" fore_dist=", snappedf(lp._fore_dist, 0.001),
			" ik_amount=", snappedf(lp._ik_amount, 0.01),
			" lh=", lh, " target=", target, " rh=", rh,
			" lh_to_target=", snappedf(dist, 0.001))
		_check("fore-grip hand on target " + wid, dist < 0.16)
		await _shot("v16-grip-" + wid + ".png")
	lp.touch_ads = false
