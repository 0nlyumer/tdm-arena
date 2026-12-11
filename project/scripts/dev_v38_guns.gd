extends Node
# v3.8 guns part 3 harness: Longshot/Buzzsaw + all-8 lineup silhouette acceptance +
# colour/fitted side shots + lobby + in-hand TPP + ADS + reload checks.
# Run: xvfb-run -a tools/godot --path project --resolution 854x480 \
#   res://scenes/dev_v38_guns.tscn
const MatchScript := preload("res://scripts/match.gd")
const GUNS := ["longshot", "buzzsaw"]
const DEFAULT_OPTIC := {"longshot": "attach_scope_8x", "buzzsaw": "attach_scope_2x"}
const BODY_LEN := {"longshot": [1.22, 1.29], "buzzsaw": [1.01, 1.07]}
const CAM_SIZE := {"longshot": 0.84, "buzzsaw": 0.72}
const RELOAD_FROM := {"longshot": 2, "buzzsaw": 50}
var _fails := 0
var _cam: Camera3D
var _cam_on := false
var _pin_model: Player

func check(nm: String, ok: bool, detail := "") -> void:
	print("[V38] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _process(_d: float) -> void:
	if _cam_on and _cam:
		_cam.current = true
	if _pin_model and _pin_model._model:
		_pin_model._model.visible = true

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V38] shot ", fname, " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _stage(bg: Color) -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.87, 0.9)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_energy = 1.6
	add_child(sun)
	_cam = Camera3D.new()
	add_child(_cam)
	_cam_on = true

func _gun_shots() -> void:
	for id in GUNS:
		var data := Weapons.get_data(id)
		var inst: Node3D = load(data["model"]).instantiate()
		add_child(inst)
		# centre body (muzzle +X right), bore line at y=0
		var ab := Player._model_aabb(inst)
		inst.position = Vector3(-ab.position.x - ab.size.x * 0.5, 0, 0)
		print("[V38] ", id, " aabb=", ab.size, " view_scale=", data["view_scale"])
		check(id + " metre scale", float(data["view_scale"]) == 1.0)
		_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		_cam.size = CAM_SIZE[id]
		_cam.position = Vector3(0, -0.03, 3)
		_cam.look_at(Vector3(0, -0.03, 0))
		# 1) black silhouette, zero attachments
		for n in inst.find_children("attach_*", "Node3D", true, false):
			n.visible = false
		var black := StandardMaterial3D.new()
		black.albedo_color = Color(0.02, 0.02, 0.02)
		black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			(n as MeshInstance3D).material_override = black
		await _wait(0.25)
		await _shot("v38-gun-%s-silhouette.png" % id)
		# body length with zero attachments (metre-scale identity check)
		# hidden attach nodes still count in _model_aabb: measure visible only
		var vis := AABB()
		var first := true
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or String(mi.name).begins_with("attach_"):
				continue
			var b: AABB = mi.global_transform * mi.get_aabb()
			vis = b if first else vis.merge(b)
			first = false
		print("[V38] ", id, " body_len=", vis.size.x, " body_h=", vis.size.y)
		check(id + " body length", vis.size.x >= BODY_LEN[id][0]
			and vis.size.x <= BODY_LEN[id][1], "len=%.3f" % vis.size.x)
		if id == "longshot":
			check("longshot scope+mag nodes", inst.find_child("attach_scope_8x", true, false) != null and inst.find_child("mag", true, false) != null)
			check("longshot slim body (no toy chunk)", vis.size.y < 0.30 and vis.size.z < 0.17, "h=%.3f w=%.3f" % [vis.size.y, vis.size.z])
		if id == "buzzsaw":
			check("buzzsaw belt-box mag node", inst.find_child("mag", true, false) != null)
			check("buzzsaw bipod folded (not tall)", vis.size.y < 0.42, "h=%.3f" % vis.size.y)
		# 2) colour, default loadout (fitted optic only; twin bead)
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			(n as MeshInstance3D).material_override = null
		if DEFAULT_OPTIC[id] != "":
			var rd = inst.find_child(DEFAULT_OPTIC[id], true, false)
			if rd:
				rd.visible = true
		await _wait(0.25)
		await _shot("v38-gun-%s-side.png" % id)
		# 3) all attachments fitted (re-proportion check)
		for n in inst.find_children("attach_*", "Node3D", true, false):
			n.visible = true
		await _wait(0.25)
		await _shot("v38-gun-%s-fitted.png" % id)
		inst.queue_free()
		await _wait(0.15)

func _lineup_shot() -> void:
	# all 8 black silhouettes, zero attachments, left-aligned, true
	# relative metre scale, longest first
	var order := ["longshot", "marksman", "twin", "buzzsaw", "viper", "falcon", "bear", "wasp"]
	var bands := {"viper": [0.87, 0.93], "bear": [0.85, 0.91], "wasp": [0.61, 0.67], "falcon": [0.86, 0.92], "marksman": [1.08, 1.14], "twin": [1.04, 1.11], "longshot": [1.22, 1.29], "buzzsaw": [1.01, 1.07]}
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.02, 0.02, 0.02)
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var row := 0
	for id in order:
		var data := Weapons.get_data(id)
		check(id + " view_scale=1 (all8)", float(data["view_scale"]) == 1.0)
		var inst: Node3D = load(data["model"]).instantiate()
		add_child(inst)
		for n in inst.find_children("attach_*", "Node3D", true, false):
			n.visible = false
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			(n as MeshInstance3D).material_override = black
		var vis := AABB()
		var first := true
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.visible or String(mi.name).begins_with("attach_"):
				continue
			var b: AABB = mi.global_transform * mi.get_aabb()
			vis = b if first else vis.merge(b)
			first = false
		check(id + " body length (all8)", vis.size.x >= bands[id][0] and vis.size.x <= bands[id][1], "len=%.3f" % vis.size.x)
		inst.position = Vector3(-0.62 - vis.position.x, 0.875 - row * 0.25 - vis.position.y - vis.size.y * 0.5, 0)
		var lab := Label3D.new()
		lab.text = String(data["name"])
		lab.font_size = 64
		lab.pixel_size = 0.0016
		lab.modulate = Color(0.15, 0.15, 0.18)
		lab.position = Vector3(-1.12, 0.875 - row * 0.25, 0)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(lab)
		row += 1
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.size = 2.15
	_cam.position = Vector3(-0.18, 0, 3)
	_cam.look_at(Vector3(-0.18, 0, 0))
	await _wait(0.4)
	await _shot("v38-gun-all8-silhouette-lineup.png")

func _ready() -> void:
	seed(36036)
	process_priority = 1000
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("[V38] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	_stage(Color(0.93, 0.93, 0.94))
	var quick := "--buzzsaw-only" in OS.get_cmdline_user_args()
	if not quick:
		await _gun_shots()
		await _lineup_shot()
	# in-hand: match, TPP side cam + ADS + reload per gun
	var m := Node3D.new()
	m.name = "Match"
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(1.0)
	m._countdown_left = 0.01
	await _wait(0.6)
	for p in m.players:
		p.frozen = true
	var me: Player = m.local_player
	_pin_model = me
	me.frozen = false
	me.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	me.global_position = Vector3(0.0, 0.1, 14.0)
	me.yaw = -PI / 2.0
	me.pitch = 0.0
	me.velocity = Vector3.ZERO
	await _wait(1.0)
	for id in (["buzzsaw"] if quick else GUNS):
		me.switch_weapon(id)
		await _wait(1.1)
		print("[V38] ", id, " fore_dist=", me._fore_dist,
			" muzzle=", me.muzzle_global())
		_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		_cam.fov = 40.0
		_cam.position = me.global_position + Vector3(0.25, 1.35, 3.0)
		_cam.look_at(me.global_position + Vector3(0.25, 1.15, 0))
		_cam_on = true
		await _wait(0.4)
		await _shot("v38-gun-%s-inhand.png" % id)
		# ADS through player camera
		_cam_on = false
		me.get_camera().current = true
		me.touch_ads = true
		var frames := 0
		while me.ads_blend() < 0.99 and frames < 600:
			await get_tree().physics_frame
			frames += 1
		check(id + " ADS blend", me.ads_blend() >= 0.99,
			"blend=%.2f frames=%d" % [me.ads_blend(), frames])
		await _wait(0.35)
		await _shot("v38-gun-%s-ads.png" % id)
		me.touch_ads = false
		await _wait(0.5)
		# reload: half mag -> refill, ext-mag group hide/show path
		me.ammo[id] = RELOAD_FROM[id]
		me.start_reload()
		await _wait(0.4)
		check(id + " reload started", me.is_reloading() or int(me.ammo[id]) >= me.mag_size(id))
		var t := 0.0
		while me.is_reloading() and t < 14.0:
			await _wait(0.25)
			t += 0.25
		check(id + " reload refills", int(me.ammo[id]) >= me.mag_size(id),
			"ammo=%d mag=%d" % [int(me.ammo[id]), me.mag_size(id)])
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V38] DONE fails=", _fails)
	get_tree().quit(_fails)
