extends Node
# Dev harness (not part of the game): v1.3.0 movement comparison round 4
# shots + numeric probes (switch times, grenade range, jump height,
# reload-cancel, switch fire-block).
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v13_shots.tscn --resolution 1280x720

const MatchScript := preload("res://scripts/match.gd")

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://../screenshots/v13-movement-%s.png" % name)
	print("[V13] shot=", name)

func _probes(p) -> void:
	for id in ["wasp", "viper", "twin", "marksman", "buzzsaw"]:
		print("[V13] switch_time ", id, "=", Weapons.switch_time(id))
	# grenade flat-aim range at 20 m/s, +0.35 up bias, g=14, eye 1.62
	var d := (Vector3(0, 0, -1) + Vector3.UP * 0.35).normalized()
	var v := d * Weapons.GRENADE_THROW_SPEED
	var t := (v.y + sqrt(v.y * v.y + 2.0 * 14.0 * 1.62)) / 14.0
	print("[V13] grenade speed=", Weapons.GRENADE_THROW_SPEED,
		" range=", snappedf(absf(v.z) * t, 0.1), "m apex=",
		snappedf(1.62 + v.y * v.y / 28.0, 0.1), "m flight=", snappedf(t, 0.01))
	print("[V13] jump height=", snappedf(5.3 * 5.3 / 28.0, 0.01),
		"m airtime=", snappedf(2.0 * 5.3 / 14.0, 0.01), "s")
	# reload sprint-cancel: mag must NOT refill
	p.ammo[p.weapon_id] = 7
	p.start_reload()
	var was: bool = p.is_reloading()
	p.cancel_reload()
	print("[V13] reload_cancel was=", was, " now=", p.is_reloading(),
		" ammo=", p.ammo[p.weapon_id])
	# weapon switch blocks fire during raise
	p.switch_weapon("bear")
	# equip_model can take >raise time on this slow VM; re-arm the lock
	# so the probe tests the fire-block logic itself
	p._switch_until = Time.get_ticks_msec() / 1000.0 + 5.0
	var ammo_before: int = p.ammo[p.weapon_id]
	p.try_shoot()
	print("[V13] switch_block ammo ", ammo_before, "->", p.ammo[p.weapon_id],
		" equip_total=", p._equip_total)
	p.switch_weapon("viper")
	p._switch_until = 0.0
	p._equip_t = 0.0

func _pose(p, cam: Camera3D, name: String, speed: float,
		cam_pos: Vector3, look: Vector3) -> void:
	cam.position = cam_pos
	cam.look_at(look, Vector3.UP)
	cam.current = true
	for i in range(26):  # let blends/clips settle at ~30 Hz staging
		p._animate(1.0 / 30.0, speed)
		if p._anim:
			p._anim.advance(1.0 / 30.0)
		await get_tree().process_frame
	print("[V13] pose=", name, " clip=", p._anim.current_animation if p._anim else "?",
		" stance=", p.stance, " ads=", p.ads, " peek=", p.peek)
	await _shot(name)

func _ready() -> void:
	GS.settings["graphics_tier"] = "Smooth"
	GS.apply_graphics()
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(0.8)
	var stack: Array = [get_tree().root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CanvasLayer:
			(n as CanvasLayer).visible = false
		for c in n.get_children():
			stack.append(c)
	m.countdown_active = false
	for p in m.players:
		p.frozen = false
	var p = m.local_player
	_probes(p)
	# stage the local player alone on the centre lane, physics off,
	# poses driven by manual _animate calls
	for q in m.players:
		if q != p:
			q.visible = false
			q.set_physics_process(false)
	p.set_physics_process(false)
	p.mode = "remote"  # staging: skip is_on_floor airborne branch
	p.global_position = Vector3(-14, 0.05, 0)
	p.yaw = -PI / 2.0  # face +X (down the lane)
	p.rotation.y = p.yaw
	p.pitch = 0.0
	var cam := Camera3D.new()
	cam.far = 300.0
	cam.fov = 42.0
	add_child(cam)
	var base := Vector3(-14, 0, 0)
	if "--mode=hands" in OS.get_cmdline_user_args():
		p.set_stance("stand")
		p.ads = true
		p.sprinting = false
		p.peek = 0.0
		for i in range(26):
			p._animate(1.0 / 30.0, 0.0)
			if p._anim:
				p._anim.advance(1.0 / 30.0)
			await get_tree().process_frame
		var gp: Vector3 = p._gun_mount.global_position
		print("[V13] gun_pos=", gp, " clip=", p._anim.current_animation)
		await _pose(p, cam, "hands", 0.0, gp + Vector3(0.30, 0.34, -1.05),
			gp + Vector3(0.10, -0.02, 0))
		print("[V13] DONE hands")
		get_tree().quit()
		return
	# sprint: gun lowered
	p.set_stance("stand")
	p.sprinting = true
	p.ads = false
	p.peek = 0.0
	await _pose(p, cam, "sprint", 6.2, base + Vector3(1.6, 1.5, 3.4),
		base + Vector3(0.2, 1.0, 0))
	print("[V13] sprint_lower=", snappedf(p._sprint_lower, 0.01))
	# ADS walk
	p.sprinting = false
	p.ads = true
	await _pose(p, cam, "ads-walk", 2.35, base + Vector3(2.2, 1.6, 2.6),
		base + Vector3(0.2, 1.15, 0))
	# hands/fingers close-up on the grip
	var gun_pos: Vector3 = p._gun_mount.global_position
	await _pose(p, cam, "hands", 0.0, gun_pos + Vector3(0.30, 0.34, -1.05),
		gun_pos + Vector3(0.12, -0.02, 0))
	# peek lean (16 deg) toward camera side
	p.peek = 1.0
	await _pose(p, cam, "peek", 0.0, base + Vector3(3.2, 1.55, 0.9),
		base + Vector3(0, 1.2, 0))
	p.peek = 0.0
	p.ads = false
	# crouch walk
	p.set_stance("crouch")
	await _pose(p, cam, "crouch", 2.6, base + Vector3(1.6, 1.15, 3.2),
		base + Vector3(0.2, 0.65, 0))
	# prone crawl
	p.set_stance("prone")
	await _pose(p, cam, "prone", 1.1, base + Vector3(1.8, 0.95, 3.0),
		base + Vector3(0.2, 0.3, 0))
	# airborne / landing pose
	p.set_stance("stand")
	p.mode = "human"
	p.global_position = base + Vector3(0, 0.85, 0)
	p.velocity.y = -2.5
	await _pose(p, cam, "jump", 4.7, base + Vector3(1.6, 1.7, 3.6),
		base + Vector3(0.2, 1.3, 0))
	print("[V13] DONE")
	get_tree().quit()
