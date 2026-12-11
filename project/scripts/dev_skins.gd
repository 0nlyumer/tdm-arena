extends Node
# Weapon skins + gear levels harness: catalog/persist/apply checks,
# per-gun finish lineups, all-8 hero lineup, in-hand + ADS per gun,
# helmet/backpack Lv1-3 shots. Restores save byte-for-byte.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1200 \
#   res://scenes/dev_skins.tscn [-- --only=viper,bear] [-- --no-match]

const MatchScript := preload("res://scripts/match.gd")
const InventoryData := preload("res://scripts/inventory_data.gd")
const PreviewScript := preload("res://scripts/character_preview.gd")
const HERO := {"viper": "midnight_gold", "bear": "dragon_flame",
	"falcon": "jungle", "wasp": "crimson", "hornet": "glacier",
	"marksman": "violet", "ridge": "desert", "longshot": "glacier",
	"kite": "crimson", "twin": "desert", "pump": "jungle",
	"pistol": "royal_gold", "crossbow": "violet", "pan": "royal_gold",
	"machete": "dragon_flame", "buzzsaw": "royal_gold"}
var _fails := 0
var _cam: Camera3D
var _stage: Node3D

func check(nm: String, ok: bool, detail := "") -> void:
	print("[SKIN] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[SKIN] shot ", fname, " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _label(parent: Node3D, text: String, pos: Vector3, size := 64,
		col := Color.WHITE) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0016
	l.modulate = col
	l.outline_size = 10
	l.outline_modulate = Color(0, 0, 0, 0.85)
	l.position = pos
	parent.add_child(l)

func _gun_inst(wid: String, finish: String) -> Node3D:
	var data := Weapons.get_data(wid)
	var inst: Node3D = load(String(data["model"])).instantiate()
	var sel := {"scope": "none", "grip": "none", "mag": "standard",
		"muzzle": "none", "stock": "none", "laser": "none"}
	Player._apply_attachment_meshes(inst, data, wid, sel)
	WeaponSkins.apply(inst, finish)
	return inst

func _place_gun(parent: Node3D, wid: String, finish: String,
		left_x: float, y: float) -> float:
	var inst := _gun_inst(wid, finish)
	var ab := Player._model_aabb(inst)
	inst.position = Vector3(left_x - ab.position.x,
		y - ab.get_center().y, -ab.get_center().z)
	parent.add_child(inst)
	return ab.size.x

func _ready() -> void:
	seed(777)
	process_priority = 1000
	get_tree().create_timer(420.0).timeout.connect(func() -> void:
		print("[SKIN] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	var only: Array = []
	var no_match := false
	var match_only := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
		if a == "--no-match":
			no_match = true
		if a == "--match-only":
			match_only = true
	GS.settings["tutorial_seen"] = true
	GS.settings["fpp"] = false
	GS.settings["aa"] = "Off"
	GS.settings["graphics_tier"] = "Smooth"
	GS.settings["shadows"] = false
	GS.settings["fps_cap"] = 30
	GS.apply_graphics()
	_checks()
	_build_stage()
	if not match_only:
		await _lineups(only)
		await _gear_shots()
	if not no_match:
		await _match_shots(only)
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[SKIN] DONE fails=", _fails)
	get_tree().quit(_fails)

func _checks() -> void:
	check("16 weapons x 9 finishes catalog",
		InventoryData.items_in("gun_skin").size() == 144,
		str(InventoryData.items_in("gun_skin").size()))
	check("parse item", WeaponSkins.parse_item("skin_longshot_dragon_flame")
		== ["longshot", "dragon_flame"])
	check("legacy item still resolves",
		not InventoryData.get_item("skin_gold").is_empty())
	for finish in WeaponSkins.FINISH_ORDER:
		if finish == "factory":
			continue
		for suffix in ["", "_accent", "_rough", "_normal"]:
			check("texture " + finish + suffix,
				WeaponSkins._texture(finish, suffix) != null)
		var m := WeaponSkins.material_for(finish, "main")
		check("material maps " + finish, m.albedo_texture != null
			and m.roughness_texture != null and m.normal_texture != null)
	# apply remaps furniture/metal, keeps lens
	for wid in WeaponSkins.GUNS:
		var inst := _gun_inst(wid, "dragon_flame")
		var lens_kept := true
		var skinned := 0
		for node in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			for s in range(mi.mesh.get_surface_count()):
				var ov := mi.get_surface_override_material(s)
				if ov and ov.resource_name.begins_with("Skin_"):
					skinned += 1
				var base := mi.mesh.surface_get_material(s)
				if base and "Lens" in base.resource_name and ov != null:
					lens_kept = false
		check(wid + " skin apply + lens kept", skinned > 0 and lens_kept,
			"skinned=%d" % skinned)
		inst.free()
	# buy/equip/persist per gun (independent finishes)
	GS.profile["coins"] = 50000
	GS.profile["weapon_skins"] = {"equipped": {}, "owned": [],
		"migrated": true}
	check("buy glacier viper", GS.buy_item("skin_viper_glacier") in ["", "ALREADY OWNED"])
	check("equip glacier viper", GS.equip_item("skin_viper_glacier"))
	check("equip desert bear (free)", GS.equip_weapon_skin("bear", "desert"))
	check("per-gun independent", GS.weapon_skin_equipped("viper") == "glacier"
		and GS.weapon_skin_equipped("bear") == "desert"
		and GS.weapon_skin_equipped("wasp") == "factory")
	var txt := FileAccess.get_file_as_string(GS.SAVE_PATH)
	check("persist in save file", txt.contains("skin_viper_glacier")
		and txt.contains("\"glacier\""))
	check("unowned equip blocked",
		not GS.equip_weapon_skin("wasp", "dragon_flame"))
	# legacy migration: owned gold + equipped royal -> all guns
	GS.profile["weapon_skins"] = {"equipped": {}, "owned": [],
		"migrated": false}
	if not GS.inventory_owned().has("skin_gold"):
		GS.inventory_owned().append("skin_gold")
	GS.profile["inventory"]["equipped"]["gun_skin"] = "skin_royal"
	check("legacy migration equipped", GS.weapon_skin_equipped("twin") == "violet")
	check("legacy migration owned all guns",
		GS.weapon_skin_owned("buzzsaw", "royal_gold"))
	# gear levels catalog + look resolution
	for iid in ["helm1_steel", "helm2_black", "helm3_dragon",
			"bag1_canvas", "bag2_jungle", "bag3_glacier"]:
		check("gear item " + iid,
			not InventoryData.get_item(iid).is_empty())
	var lk := CharacterLook.look_from_items(
		{"helmet": "helm3_dragon", "backpack": "bag3_glacier",
		"character": 1})
	check("gear look finish", String(lk.get("helmet_finish", "")) == "dragon_flame"
		and String(lk.get("backpack_finish", "")) == "glacier"
		and String(lk.get("helmet_style", "")) == "helm3")
	# hero skins owned+equipped for match shots
	for wid in HERO:
		var iid := WeaponSkins.item_id(wid, String(HERO[wid]))
		if not GS.inventory_owned().has(iid):
			GS.inventory_owned().append(iid)
		GS.equip_weapon_skin(wid, String(HERO[wid]))
	GS.save()

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.18, 0.22)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.80, 0.84, 0.92)
	env.ambient_light_energy = 0.85
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.48, 0.68)
	sky_mat.sky_horizon_color = Color(0.75, 0.78, 0.82)
	sky_mat.ground_bottom_color = Color(0.20, 0.19, 0.17)
	sky_mat.ground_horizon_color = Color(0.55, 0.53, 0.50)
	sky.sky_material = sky_mat
	env.sky = sky
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_energy = 1.6
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-12, 55, 0)
	fill.light_energy = 0.55
	add_child(fill)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(_cam)
	_stage = Node3D.new()
	add_child(_stage)

func _clear_stage() -> void:
	for c in _stage.get_children():
		c.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

func _lineups(only: Array) -> void:
	for wid in WeaponSkins.GUNS:
		if not only.is_empty() and wid not in only:
			continue
		await _clear_stage()
		_label(_stage, String(Weapons.get_data(wid)["name"]) + " — SKINS",
			Vector3(0, 1.32, 0), 92, Color(1, 0.85, 0.45))
		var y := 1.02
		for finish in WeaponSkins.FINISH_ORDER:
			_label(_stage, String(WeaponSkins.finish_data(finish)["name"]),
				Vector3(-1.28, y, 0), 54,
				WeaponSkins.finish_data(finish)["display"])
			_place_gun(_stage, wid, finish, -0.62, y)
			y -= 0.245
		_cam.size = 2.85
		_cam.position = Vector3(0, 0.05, 4)
		_cam.look_at(Vector3(0, 0.05, 0))
		_cam.current = true
		await _wait(0.35)
		await _shot("skin-%s-lineup.png" % wid)
	# all-8 hero lineup, true relative scale, left aligned
	await _clear_stage()
	_label(_stage, "TDM ARENA — WEAPON SKINS", Vector3(0, 1.32, 0), 92,
		Color(1, 0.85, 0.45))
	var y2 := 1.02
	for wid in ["viper", "bear", "falcon", "wasp", "marksman", "twin",
			"longshot", "buzzsaw"]:
		_label(_stage, String(Weapons.get_data(wid)["name"]) + " · "
			+ String(WeaponSkins.finish_data(String(HERO[wid]))["name"]),
			Vector3(-1.42, y2, 0), 50,
			WeaponSkins.finish_data(String(HERO[wid]))["display"])
		_place_gun(_stage, wid, String(HERO[wid]), -0.55, y2)
		y2 -= 0.245
	_cam.size = 2.85
	_cam.position = Vector3(0, 0.05, 4)
	_cam.look_at(Vector3(0, 0.05, 0))
	_cam.current = true
	await _wait(0.35)
	await _shot("skin-lineup-all8.png")

func _gear_shots() -> void:
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.fov = 38.0
	var combos := [
		["helm1_desert", "bag1_desert", "gear-lv1", 0.0],
		["helm2_black", "bag2_jungle", "gear-lv2", 0.0],
		["helm3_dragon", "bag3_glacier", "gear-lv3", 0.0],
		["helm3_dragon", "bag3_dragon", "gear-lv3-back", PI],
		["helm2_crimson", "bag2_crimson", "gear-lv2-back", PI],
		["helm3_gold", "bag3_blackgold", "gear-lv3-gold", 0.6],
	]
	for combo in combos:
		await _clear_stage()
		GS.profile["inventory"]["equipped"] = {
			"helmet": combo[0], "backpack": combo[1],
			"gloves": "gloves_black", "mask": "mask_none",
			"cap": "cap_none", "shirt": "shirt_orig",
			"pants": "pants_orig", "boots": "boots_orig"}
		GS.profile["character"] = 1
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		_stage.add_child(preview)
		preview.rotation.y = float(combo[3])
		_label(_stage, String(combo[2]).to_upper().replace("-", " "),
			Vector3(0, 2.05, 0), 72, Color(1, 0.85, 0.45))
		_cam.position = Vector3(0.15, 1.25, 3.1)
		_cam.look_at(Vector3(0, 0.95, 0))
		_cam.current = true
		await _wait(0.7)
		await _shot("skin-%s.png" % String(combo[2]))

func _match_shots(only: Array) -> void:
	await _clear_stage()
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
	me.frozen = false
	me.invincible_until = Time.get_ticks_msec() / 1000.0 + 999.0
	me.global_position = Vector3(0.0, 0.1, 14.0)
	me.yaw = -PI / 2.0
	me.pitch = 0.0
	me.velocity = Vector3.ZERO
	for p in m.players:
		if p != me:
			p.visible = false
			p.set_physics_process(false)
			p.set_process(false)
		if p._label:
			p._label.visible = false
	if m.hud:
		m.hud.visible = false
	await _wait(0.8)
	for wid in WeaponSkins.GUNS:
		if not only.is_empty() and wid not in only:
			continue
		me.switch_weapon(wid)
		await _wait(1.1)
		me.velocity = Vector3.ZERO
		me.global_position = Vector3(0.0, 0.1, 14.0)
		# merged held gun carries the skin material
		var skin_mat := false
		for node in me._gun_kick.find_children("*", "MeshInstance3D",
				true, false):
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(s)
				if mat and mat.resource_name.begins_with("Skin_"):
					skin_mat = true
		check(wid + " in-hand skin material", skin_mat,
			String(HERO[wid]))
		_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		_cam.fov = 38.0
		_cam.position = me.global_position + Vector3(0.30, 1.38, 2.35)
		_cam.look_at(me.global_position + Vector3(0.30, 1.12, 0))
		_cam.current = true
		await _wait(0.35)
		await _shot("skin-%s-inhand.png" % wid)
		if m.hud:
			m.hud.visible = true
		me.get_camera().current = true
		me.touch_ads = true
		var frames := 0
		while me.ads_blend() < 0.99 and frames < 600:
			await get_tree().physics_frame
			frames += 1
		check(wid + " ADS blend", me.ads_blend() >= 0.99)
		await _wait(0.3)
		await _shot("skin-%s-ads.png" % wid)
		me.touch_ads = false
		await _wait(0.45)
		if m.hud:
			m.hud.visible = false
