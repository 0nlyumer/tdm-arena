extends Node
# v5.7 child C: gun hold pose (lobby horizontal / stand low-ready /
# run carry) + held scale + P- display names. Stages P-47 (bear) in
# lobby preview, standing ready and running; prints measured gun
# direction elevation/yaw + hand positions before/after; armory shot.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v57_guns.tscn [-- --tag=before]
const PreviewScript := preload("res://scripts/character_preview.gd")
const LobbyScript := preload("res://scripts/lobby.gd")
var _fails := 0
var _tag := "after"
var _cam: Camera3D

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V57] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V57] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

# elevation deg (+ = muzzle up), yaw deg from character forward
# (preview forward +Z, player forward -Z: pass fwd sign via dir local)
func _angles(dir: Vector3, fwd: Vector3) -> String:
	var elev := rad_to_deg(asin(clampf(dir.y, -1.0, 1.0)))
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	var yaw := rad_to_deg(acos(clampf(flat.dot(fwd), -1.0, 1.0)))
	return "elev=%.1fdeg yaw_from_fwd=%.1fdeg dir=%s" % [elev, yaw, str(dir.snapped(Vector3.ONE * 0.001))]

func _ready() -> void:
	seed(57057)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("[V57] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Smooth"
	GS.settings["shadows"] = true
	GS.settings["fps_cap"] = 30
	GS.settings["show_lobby_weapon"] = true
	GS.apply_graphics()

	# ---- display names table ----
	for id in Weapons.DATA:
		print("[V57] NAME ", id, " = ", Weapons.get_data(id)["name"],
			" short=", WeaponSkins.GUN_SHORT.get(id, "?"),
			" view_scale=", Weapons.get_data(id)["view_scale"])
	var expect := {"viper": "P-416", "bear": "P-47", "falcon": "P-SCAR",
		"wasp": "P-Uzi", "hornet": "P-UMP", "marksman": "P-98",
		"ridge": "P-24", "longshot": "P-AWM", "kite": "P-SKS",
		"twin": "P-686", "pump": "P-1897", "pistol": "P-92",
		"crossbow": "P-Crossbow", "buzzsaw": "P-249", "pan": "P-Pan",
		"machete": "P-Machete", "crowbar": "P-Crowbar",
		"sickle": "P-Sickle"}
	for id in expect:
		check("name " + id,
			String(Weapons.get_data(id)["name"]) == expect[id]
			and String(WeaponSkins.GUN_SHORT.get(id, "")) == expect[id],
			String(Weapons.get_data(id)["name"]))
	check("held scale 0.90 all",
		Weapons.DATA.values().all(func(d): return absf(float(d["view_scale"]) - 0.90) < 0.001))

	# ---- stage ----
	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.7
	sun.shadow_enabled = true
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 130, 0)
	fill.light_energy = 0.55
	world.add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.78, 0.83, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.82)
	env.ambient_light_energy = 0.85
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
	_cam.fov = 36.0
	world.add_child(_cam)
	_cam.current = true

	# ---- lobby preview, bear in hands, relaxed home pose ----
	var preview := Node3D.new()
	preview.set_script(PreviewScript)
	preview.remote_entry = {"weapon": "bear", "outfit": "teal",
		"look": {"character": 6}}
	world.add_child(preview)
	await _wait(1.6)
	preview._idle_alt = true
	preview._idle_timer = 999.0
	preview._idle_next = 999.0
	preview._relaxed_w = 1.0
	await _wait(0.8)
	var ldir: Vector3 = -preview._gun.transform.basis.z.normalized()
	var lrh: Vector3 = preview.to_local((preview._skel.global_transform
		* preview._skel.get_bone_global_pose(preview._bone_rh)).origin)
	var llh: Vector3 = preview.to_local((preview._skel.global_transform
		* preview._skel.get_bone_global_pose(preview._bone_lh)).origin)
	print("[V57] LOBBY ", _angles(ldir, Vector3(0, 0, 1)),
		" rh=", lrh.snapped(Vector3.ONE * 0.001),
		" lh=", llh.snapped(Vector3.ONE * 0.001),
		" hand_sep=%.3f" % lrh.distance_to(llh),
		" gun_pos=", preview._gun.position.snapped(Vector3.ONE * 0.001))
	check("lobby muzzle near-horizontal (not up)",
		ldir.y > -0.22 and ldir.y < 0.02, "dir.y=%.3f" % ldir.y)
	check("lobby both hands on gun (sep 0.18-0.34)",
		lrh.distance_to(llh) > 0.18 and lrh.distance_to(llh) < 0.34,
		"sep=%.3f" % lrh.distance_to(llh))
	_cam.position = Vector3(1.15, 1.35, 3.1)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.3)
	await _shot("v57-%s-lobby-p47.png" % _tag)
	_cam.position = Vector3(2.6, 1.25, 1.15)
	_cam.look_at(Vector3(0, 0.92, 0))
	await _wait(0.3)
	await _shot("v57-%s-lobby-p47-side.png" % _tag)
	preview.queue_free()
	await _wait(0.3)

	# ---- in-match stand / run / sprint (remote puppet, bear) ----
	var p := Player.new()
	p.setup(1, "HoldTest", "remote", 2, null)
	p.position = Vector3(0, 0.05, 0)
	p.rotation.y = PI  # face +Z toward camera
	p.yaw = PI
	p.pitch = 0.0
	world.add_child(p)
	await _wait(1.2)
	p.carried = ["bear", "pistol"]
	p.switch_weapon("bear")
	await _wait(1.2)
	p.set_physics_process(false)
	if p._label:
		p._label.visible = false
	for stage in [["stand", 0.0, false], ["run", 4.5, false],
			["sprint", 6.2, true]]:
		var sname: String = stage[0]
		var speed: float = stage[1]
		p.sprinting = bool(stage[2])
		p.velocity = Vector3(0, 0, speed)  # facing +Z
		p.stance = "stand"
		p.ads = false
		for i in range(50):
			p._animate(1.0 / 30.0, speed)
			await get_tree().process_frame
		var dir: Vector3 = -p._gun_mount.transform.basis.z.normalized()
		var rh: Vector3 = p._hand_local(p._bone_rh)
		var lh: Vector3 = p._hand_local(p._bone_lh)
		print("[V57] ", sname.to_upper(), " ",
			_angles(dir, Vector3(0, 0, -1)),
			" rh=", rh.snapped(Vector3.ONE * 0.001),
			" lh=", lh.snapped(Vector3.ONE * 0.001),
			" gun_pos=", p._gun_mount.position.snapped(Vector3.ONE * 0.001),
			" ik=%.2f" % p._ik_amount,
			" fore_dist=%.3f" % p._fore_dist)
		if sname == "stand":
			check("stand muzzle not up (elev -25..+2)",
				dir.y > -0.42 and dir.y < 0.04, "dir.y=%.3f" % dir.y)
			check("stand two-hand IK", p._ik_amount > 0.6,
				"ik=%.2f" % p._ik_amount)
		if sname == "run":
			check("run muzzle not up (elev -35..+2)",
				dir.y > -0.57 and dir.y < 0.04, "dir.y=%.3f" % dir.y)
			check("run two-hand IK", p._ik_amount > 0.6,
				"ik=%.2f" % p._ik_amount)
		if sname in ["stand", "run"]:
			_cam.position = Vector3(1.5, 1.45, 3.0)
			_cam.look_at(Vector3(0, 0.95, 0))
			await _wait(0.25)
			await _shot("v57-%s-%s-p47.png" % [_tag, sname])
			_cam.position = Vector3(3.1, 1.3, 0.7)
			_cam.look_at(Vector3(0, 0.95, 0))
			await _wait(0.25)
			await _shot("v57-%s-%s-p47-side.png" % [_tag, sname])
	# pistol single-hand still
	p.sprinting = false
	p.velocity = Vector3.ZERO
	p.switch_weapon("pistol")
	await _wait(1.0)
	for i in range(40):
		p._animate(1.0 / 30.0, 0.0)
		await get_tree().process_frame
	print("[V57] PISTOL ik=%.2f dir=" % p._ik_amount,
		(-p._gun_mount.transform.basis.z.normalized()).snapped(Vector3.ONE * 0.001))
	check("pistol single-hand (left IK off)", p._ik_amount < 0.08,
		"ik=%.2f" % p._ik_amount)
	p.queue_free()
	await _wait(0.3)

	# ---- armory names (real lobby UI) ----
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(1.0)
	lobby.show_screen("armory")
	await _wait(0.5)
	lobby._select_armory("bear")
	await _wait(0.6)
	await _shot("v57-%s-armory-names.png" % _tag)
	lobby.queue_free()

	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V57] DONE fails=", _fails)
	get_tree().quit(_fails)
