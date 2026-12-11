extends Node
# v4.0.0 child B: effects/sounds + crowbar/sickle verification.
# Staged FX shots (per-gun muzzle/tracer/shell, impacts/blood,
# grenades, smoke, stun white-out) + in-hand crowbar/sickle with
# skins + live match asserts (smoke blocks bot LOS, melee leaves no
# tracer and pan_hit path runs, stun white-out engages).
# Run: xvfb-run -a tools/godot --path project --resolution 1600x900 \
#   res://scenes/dev_v40_fx.tscn
const MatchScript := preload("res://scripts/match.gd")
var _fails := 0
var _cam: Camera3D
var _world: Node3D
var _stage_nodes: Array = []

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V40FX] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V40FX] shot ", fname, " ", img.get_size(),
		" err=", img.save_png("res://../screenshots".path_join(fname)))

func _box(pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.9
	bm.material = m
	mi.mesh = bm
	mi.position = pos
	_world.add_child(mi)
	return mi

func _label(text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = 0.004
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.modulate = Color(1, 1, 1)
	l.outline_size = 12
	l.position = pos
	_world.add_child(l)
	_stage_nodes.append(l)

func _clear_stage() -> void:
	for n in _stage_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_stage_nodes.clear()

func _ready() -> void:
	seed(40040)
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[V40FX] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "HD"
	GS.settings["shadows"] = false
	GS.settings["fps_cap"] = 60
	GS.apply_graphics()
	Engine.max_fps = 60

	# ---------- pure asserts: profiles / catalog / models / sounds
	var pan := FxEffects.weapon_fx("pan")
	var crow := FxEffects.weapon_fx("crowbar")
	var sick := FxEffects.weapon_fx("sickle")
	var xb := FxEffects.weapon_fx("crossbow")
	check("melee no flash/shell/tracer",
		float(pan["flash"]) == 0.0 and String(pan["shell"]) == "none"
		and float(crow["tracer_w"]) == 0.0
		and String(sick["shell"]) == "none")
	check("crossbow bolt slow, no shell",
		float(xb["tracer_speed"]) < 100.0
		and String(xb["shell"]) == "none")
	var f_sniper := float(FxEffects.weapon_fx("longshot")["flash"])
	var f_pump := float(FxEffects.weapon_fx("pump")["flash"])
	var f_ar := float(FxEffects.weapon_fx("viper")["flash"])
	var f_smg := float(FxEffects.weapon_fx("wasp")["flash"])
	check("flash ordering sniper>shotgun>AR>SMG",
		f_sniper > f_pump and f_pump > f_ar and f_ar > f_smg)
	check("shotgun red shell profile",
		String(FxEffects.weapon_fx("twin")["shell"]) == "shotgun")
	check("crowbar+sickle in loadout",
		"crowbar" in Weapons.LOADOUT and "sickle" in Weapons.LOADOUT,
		"loadout=%d" % Weapons.LOADOUT.size())
	check("crowbar+sickle skins catalog",
		"crowbar" in WeaponSkins.GUNS and "sickle" in WeaponSkins.GUNS
		and WeaponSkins.parse_item("skin_crowbar_dragon_flame").size() == 2
		and WeaponSkins.parse_item("skin_sickle_glacier").size() == 2
		and WeaponSkins.FINISH_ORDER.size() == 9)
	for wid in ["crowbar", "sickle"]:
		var inst: Node3D = load(Weapons.get_data(wid)["model"]).instantiate()
		var ab := Player._model_aabb(inst)
		inst.free()
		check(wid + " model metre length", ab.size.x > 0.45
			and ab.size.x < 0.70, "len=%.3f" % ab.size.x)
		check(wid + " lod models exist",
			ResourceLoader.exists(Weapons.model_path(wid, 1))
			and ResourceLoader.exists(Weapons.model_path(wid, 2)))
	for clip in ["pan_hit", "crowbar_hit", "sickle_hit", "melee_hit",
			"impact_metal", "impact_wood", "impact_concrete",
			"impact_dirt", "impact_glass", "stun_ring",
			"molotov_crackle"]:
		check("sfx " + clip, clip in Sfx.NAMES
			and ResourceLoader.exists("res://assets/audio/" + clip + ".wav"))

	var args := OS.get_cmdline_user_args()
	var staged_only := "--staged-only" in args
	var match_only := "--match-only" in args
	if match_only:
		await _match_part(had_save, original)
		return
	# ---------- staged FX world
	_world = Node3D.new()
	add_child(_world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 1.1
	_world.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.45, 0.55, 0.68)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.82)
	env.ambient_light_energy = 0.7
	we.environment = env
	_world.add_child(we)
	_box(Vector3(0, -0.05, 0), Vector3(30, 0.1, 20), Color(0.42, 0.38, 0.32))
	_box(Vector3(5.5, 2.2, 0), Vector3(0.4, 4.4, 13), Color(0.55, 0.53, 0.50))
	_cam = Camera3D.new()
	_cam.fov = 50.0
	_world.add_child(_cam)
	_cam.current = true

	# shot 1: per-gun muzzle + tracer + wall impact + casings, 5 rows
	var guns := ["longshot", "pump", "bear", "viper", "wasp"]
	for i in range(guns.size()):
		var y := 3.6 - float(i) * 0.78
		_label(guns[i], Vector3(-4.6, y + 0.28, 0))
		_stage_nodes.append(_box(Vector3(-3.9, y - 0.05, 0),
			Vector3(0.9, 0.09, 0.09), Color(0.12, 0.12, 0.13)))
	_cam.position = Vector3(-1.2, 2.1, 8.6)
	_cam.look_at(Vector3(0.8, 1.9, 0))
	await _frames(4)
	for i in range(guns.size()):
		var y := 3.6 - float(i) * 0.78
		var muzzle := Vector3(-3.4, y, 0)
		var hit := Vector3(5.28, y + randf_range(-0.08, 0.08),
			randf_range(-0.2, 0.2))
		FxEffects.muzzle_flash(_world, muzzle, Vector3.RIGHT, 1.0, guns[i])
		FxEffects.tracer(_world, muzzle, hit, i % 2, guns[i])
		FxEffects.impact(_world, hit, Vector3.LEFT,
			["metal", "concrete", "wood", "concrete", "metal"][i], 1.2)
	await _shot("v40-fx-muzzle-tracer.png")
	_clear_stage()
	await _wait(0.8)

	# shot 2: impacts row + blood centre (close)
	_cam.position = Vector3(1.4, 1.9, 5.2)
	_cam.look_at(Vector3(5.3, 1.8, 0))
	var kinds := ["metal", "wood", "glass", "dirt", "concrete"]
	for i in range(kinds.size()):
		var z := -2.6 + float(i) * 1.3
		_label(kinds[i], Vector3(5.1, 3.15, z))
		FxEffects.impact(_world, Vector3(5.28, 2.45, z), Vector3.LEFT,
			kinds[i], 1.5)
	_label("player hit", Vector3(5.1, 1.75, 0))
	FxEffects.impact(_world, Vector3(5.28, 1.15, 0), Vector3.LEFT,
		"player", 1.7)
	FxEffects.melee_impact(_world, Vector3(5.28, 1.15, -1.6),
		Vector3.LEFT, "pan")
	_label("pan clang", Vector3(5.1, 1.75, -1.6))
	await _frames(2)
	await _shot("v40-fx-impact-blood.png")
	_clear_stage()
	await _wait(0.8)

	# shot 3: grenades frag / molotov / stun
	_cam.position = Vector3(-0.5, 2.6, 9.5)
	_cam.look_at(Vector3(0.5, 1.2, 0))
	_label("frag", Vector3(-3.4, 3.4, 0))
	_label("molotov", Vector3(0.2, 3.4, 0))
	_label("stun", Vector3(3.6, 3.4, 0))
	FxEffects.blast(_world, Vector3(-3.4, 0.45, 0), 3.2, "frag")
	FxEffects.blast(_world, Vector3(0.2, 0.4, 0), 2.2, "molotov")
	FxEffects.blast(_world, Vector3(3.6, 0.5, 0), 1.9, "stun")
	await _frames(3)
	await _shot("v40-fx-grenades.png")
	_clear_stage()
	await _wait(1.2)

	# shot 4: smoke cloud hiding the wall + tracer into it
	var cloud := FxEffects.smoke_cloud(_world, Vector3(1.6, 0.9, 0), 2.6)
	_cam.position = Vector3(-3.5, 2.0, 6.8)
	_cam.look_at(Vector3(2.2, 1.3, 0))
	await _wait(1.25)  # bloom
	cloud.scale = Vector3.ONE
	FxEffects.tracer(_world, Vector3(-3.2, 1.7, 0.6),
		Vector3(5.28, 1.8, -0.4), 1, "bear")
	await _frames(2)
	await _shot("v40-fx-smoke.png")
	cloud.queue_free()
	await _wait(0.4)

	# shot 5: stun white-out over the scene (feedback overlay)
	var fb := CanvasLayer.new()
	fb.set_script(preload("res://scripts/feedback_overlay.gd"))
	add_child(fb)
	await _frames(2)
	fb.show_stun(2.4)
	check("stun white-out engages", fb.stun_frac() > 0.9,
		"frac=%.2f" % fb.stun_frac())
	await _wait(1.15)  # mid-fade: scene ghosting back through white
	await _shot("v40-fx-stun-whiteout.png")
	fb.queue_free()
	_world.queue_free()
	await _frames(3)

	if staged_only:
		_restore(had_save, original)
		print("[V40FX] DONE staged fails=", _fails)
		get_tree().quit(_fails)
		return
	await _match_part(had_save, original)

func _restore(had_save: bool, original: PackedByteArray) -> void:
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))

func _match_part(had_save: bool, original: PackedByteArray) -> void:
	# software-GL + parallel children: render small for asserts,
	# resize up only for the in-hand shots
	GS.settings["graphics_tier"] = "Smooth"
	GS.apply_graphics()
	get_window().size = Vector2i(960, 540)
	# ---------- live match: smoke LOS, melee, stun, in-hand skins
	if not GS.profile.has("weapon_skins"):
		GS.profile["weapon_skins"] = {"equipped": {}, "owned": []}
	GS.profile["weapon_skins"]["equipped"]["crowbar"] = "dragon_flame"
	GS.profile["weapon_skins"]["equipped"]["sickle"] = "glacier"
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	m._countdown_left = 0.01
	await _frames(3)
	for p in m.players:
		p.frozen = true
	var me: Player = m.local_player
	me.frozen = false
	me.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	me.global_position = Vector3(0.0, 0.1, 14.0)
	me.yaw = -PI / 2.0
	me.pitch = 0.0
	me.velocity = Vector3.ZERO
	var bot: Player = null
	for p in m.players:
		if p != me:
			if bot == null and p.team != me.team:
				bot = p
			else:
				p.visible = false
				p.set_physics_process(false)
				p.set_process(false)
		if p._label:
			p._label.visible = false
	if m.hud:
		m.hud.visible = false
	await _frames(2)

	if not "--inhand-only" in OS.get_cmdline_user_args():
		# smoke blocks LOS across cloud, not beside it
		m._explode(Vector3(4.0, 0.2, 14.0), me, "smoke")
		# backdate bloom (software-GL frames are seconds long; a real
		# 0.7 s wait can outlive the 14 s cloud under CPU contention)
		if m._smoke_clouds.size() > 0:
			m._smoke_clouds[0]["born"] -= 1.0
			m._smoke_clouds[0]["until"] += 60.0
		check("smoke blocks LOS through cloud",
			not m.has_los(Vector3(0, 1.4, 14), Vector3(8, 1.4, 14), me))
		check("LOS beside smoke stays clear",
			m.has_los(Vector3(0, 1.4, 9.5), Vector3(8, 1.4, 9.5), me))
		check("ignore_smoke sees through (blast exposure)",
			m.smoke_blocks(Vector3(0, 1.4, 14), Vector3(8, 1.4, 14)))
		if m._smoke_clouds.size() > 0:
			m._smoke_clouds[0]["node"].queue_free()
		m._smoke_clouds.clear()

		# melee: pan hit damages, leaves no tracer
		bot.global_position = Vector3(1.6, 0.1, 14.0)
		bot.yaw = PI / 2.0
		bot.health = 100.0
		bot.invincible_until = 0.0
		await _frames(3)
		var hp0: float = bot.health
		m.resolve_shot(me, me.eye_pos(), Vector3.RIGHT, "pan")
		check("pan melee damages", bot.health < hp0,
			"hp %.0f->%.0f" % [hp0, bot.health])
		check("melee leaves no tracer",
			int(FxEffects.pool_stats().get("tracers", -1)) == 0,
			str(FxEffects.pool_stats()))
		bot.health = 100.0
		m.resolve_shot(me, me.eye_pos(), Vector3.RIGHT, "crowbar")
		check("crowbar melee damages", bot.health < 100.0,
			"hp=%.0f" % bot.health)
		bot.health = 100.0
		m.resolve_shot(me, me.eye_pos(), Vector3.RIGHT, "sickle")
		check("sickle melee damages", bot.health < 100.0,
			"hp=%.0f" % bot.health)
		bot.visible = false
		bot.set_physics_process(false)
		bot.set_process(false)

		# stun on local: white-out + blind_until
		m._explode(me.global_position + Vector3(1.5, 0.2, 0), bot, "stun")
		await _frames(3)
		check("stun blinds local + white-out",
			me.blind_until > Time.get_ticks_msec() / 1000.0
			and m.feedback.stun_frac() > 0.5,
			"frac=%.2f" % m.feedback.stun_frac())
		m.feedback._stun_t = 0.0  # clear white-out before in-hand shots
		me.blind_until = 0.0
		await _frames(2)

	if "--asserts-only" in OS.get_cmdline_user_args():
		_restore(had_save, original)
		print("[V40FX] DONE asserts fails=", _fails)
		get_tree().quit(_fails)
		return
	# in-hand crowbar (dragon_flame) + sickle (glacier), TPP side
	get_window().size = Vector2i(1600, 900)
	_cam = Camera3D.new()
	_cam.fov = 38.0
	add_child(_cam)
	for wid in ["crowbar", "sickle"]:
		me.switch_weapon(wid)
		await _wait(0.6)
		me.velocity = Vector3.ZERO
		me.global_position = Vector3(0.0, 0.1, 14.0)
		me.yaw = -PI / 2.0
		me.rotation.y = -PI / 2.0
		if me._model:
			me._model.visible = true
		_cam.position = me.global_position + Vector3(0.30, 1.38, 2.35)
		_cam.look_at(me.global_position + Vector3(0.30, 1.12, 0))
		_cam.current = true
		await _wait(0.25)
		_cam.current = true
		await _shot("v40-fx-%s-inhand.png" % wid)
		check(wid + " equipped in hand", me.weapon_id == wid)

	_restore(had_save, original)
	print("[V40FX] DONE fails=", _fails)
	get_tree().quit(_fails)
