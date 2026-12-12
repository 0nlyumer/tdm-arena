extends Node
# Child AN: baqi guns attachment verify + vest boxy / chars5-9 / vest skins.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v62an_guns.tscn -- --tag=before|after --mode=guns|vest|all
const PreviewScript := preload("res://scripts/character_preview.gd")
var _tag := "after"
var _mode := "all"
var _only: Array = []
var _cam: Camera3D
var _stage: Node3D
var _fails := 0

func check(nm: String, ok: bool, detail := "") -> void:
	print("[AN] ", "PASS " if ok else "FAIL ", nm, " ", detail)
	if not ok:
		_fails += 1

func _wait(s: float) -> void:
	await get_tree().create_timer(s * 0.55).timeout
	for i in range(3):
		await get_tree().process_frame

func _shot(fname: String) -> void:
	_cam.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[AN] shot ", fname, " ", img.get_size(), " err=",
		img.save_png("res://../screenshots".path_join(fname)))

func _clear() -> void:
	for c in _stage.get_children():
		_stage.remove_child(c)
		c.queue_free()
	await _wait(0.2)

func _equip(iid: String) -> void:
	if not GS.inventory_owned().has(iid):
		GS.inventory_owned().append(iid)
	GS.equip_item(iid)

func _aabb(root: Node3D, only_prefix := "") -> AABB:
	var result := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != root:
			xf = xf * (n as Node3D).transform
		if n is MeshInstance3D and (n as MeshInstance3D).visible \
				and (only_prefix == "" \
				or String(n.name).begins_with(only_prefix)):
			var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
			result = ab if first else result.merge(ab)
			first = false
		for c in n.get_children():
			stack.append([c, xf])
	return result

func _ready() -> void:
	seed(62017)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
		if a.begins_with("--mode="):
			_mode = a.trim_prefix("--mode=")
		if a.begins_with("--only="):
			_only = a.trim_prefix("--only=").split(",")
	get_tree().create_timer(900.0).timeout.connect(func() -> void:
		print("[AN] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	GS.settings["hide_own_helmet"] = false
	GS.profile["character"] = 1
	GS.profile["coins"] = 99999
	GS.profile["loadout"] = {"primaries": ["viper"],
		"pistol": "pistol", "melee": "pan"}
	_build_stage()
	if _mode in ["all", "guns"]:
		await _gun_shots()
	if _mode in ["all", "vest"]:
		await _vest_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[AN] DONE tag=", _tag, " fails=", _fails)
	get_tree().quit(_fails)

func _build_stage() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 140, 0)
	fill.light_energy = 0.35
	fill.light_color = Color(1.0, 0.85, 0.7)
	add_child(fill)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.36, 0.40, 0.46)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.70, 0.74, 0.80)
	env.ambient_light_energy = 0.50
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.7
	we.environment = env
	add_child(we)
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(40, 40)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.55, 0.55, 0.53)
	gm.material = gmat
	ground.mesh = gm
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 34.0
	add_child(_cam)
	_cam.current = true
	_stage = Node3D.new()
	add_child(_stage)

func _preview(rot_y: float) -> Node3D:
	var p := Node3D.new()
	p.set_script(PreviewScript)
	p.rotation.y = rot_y
	_stage.add_child(p)
	return p

# ---------- guns: har firearm par dono kit (armory har slot deta hai) --
func _gun_shot(wid: String, sel: Dictionary, label: String) -> void:
	if not _only.is_empty() and wid not in _only \
			and label not in _only:
		return
	await _clear()
	var data := Weapons.get_data(wid)
	var gun: Node3D = load(String(data["model"])).instantiate()
	var holder := Node3D.new()
	holder.position = Vector3(0, 1.15, 0)
	holder.add_child(gun)
	_stage.add_child(holder)
	Player._apply_attachment_meshes(gun, data, wid, sel)
	await _wait(0.3)
	var ab := _aabb(gun)
	var oab := _aabb(gun, "attach_aj_")
	var overlays: Array = []
	for n in gun.find_children("attach_aj_*", "", true, false):
		overlays.append(String(n.name))
	var fitted: Array = []
	for a in Weapons.attachments(wid):
		fitted.append(String(a["mesh"]))
	print("[AN] GUN ", wid, " ", label, " aabb=",
		ab.size.snapped(Vector3.ONE * 0.001), " overlay_aabb_pos=",
		oab.position.snapped(Vector3.ONE * 0.001), " size=",
		oab.size.snapped(Vector3.ONE * 0.001),
		" overlays=", overlays.size(), " fitted=", fitted)
	var min_overlays := 5 if wid in ["twin", "pump"] and label == "kitb" \
		else 8
	check(wid + " " + label + " overlays",
		overlays.size() >= min_overlays, str(overlays.size()))
	# overlay gun ke gird hi rahe: muzzle tip se 9cm, oopar/neeche 7cm
	# se zyada bahar = anchor float (stock pad peeche ja sakta hai)
	var grown := AABB(ab.position - Vector3(0.09, 0.07, 0.06),
		ab.size + Vector3(0.18, 0.14, 0.12))
	check(wid + " " + label + " overlay-inside",
		grown.encloses(oab),
		"grown=" + str(grown) + " oab=" + str(oab))
	gun.position = -ab.get_center()
	var dist := maxf(ab.size.x, ab.size.y * 1.78) * 1.42
	_cam.position = Vector3(0, 1.15, dist)
	_cam.look_at(Vector3(0, 1.15, 0))
	await _wait(0.2)
	await _shot("v62an-%s-gun-%s-%s.png" % [_tag, wid, label])

func _gun_shots() -> void:
	var guns := ["viper", "bear", "falcon", "wasp", "hornet", "marksman",
		"ridge", "longshot", "kite", "twin", "pump", "pistol",
		"crossbow", "buzzsaw"]
	var kit_a := {"scope": "holo", "grip": "angled",
		"mag": "ext_quickdraw", "muzzle": "compensator",
		"stock": "tactical", "laser": "laser"}
	var kit_b := {"scope": "scope3", "grip": "thumb",
		"mag": "quickdraw", "muzzle": "muzzle_brake",
		"stock": "cheek_pad", "laser": "laser"}
	for wid in guns:
		await _gun_shot(wid, kit_a, "kita")
	for wid in guns:
		var kb := kit_b.duplicate()
		if wid in ["marksman", "ridge", "longshot", "kite", "crossbow"]:
			kb["scope"] = "scope6"
		if wid in ["twin", "pump"]:
			kb = {"scope": "red_dot", "grip": "half",
				"mag": "standard", "muzzle": "choke",
				"stock": "bullet_loops", "laser": "none"}
		await _gun_shot(wid, kb, "kitb")
	# viper holo + angled closeup (chunky read ka saboot)
	if _only.is_empty() or "closeup" in _only:
		await _clear()
		var data := Weapons.get_data("viper")
		var gun: Node3D = load(String(data["model"])).instantiate()
		var holder := Node3D.new()
		holder.position = Vector3(0, 1.15, 0)
		holder.rotation.y = -0.55
		holder.add_child(gun)
		_stage.add_child(holder)
		Player._apply_attachment_meshes(gun, data, "viper", kit_a)
		await _wait(0.3)
		var ab := _aabb(gun)
		gun.position = -ab.get_center() + Vector3(-0.10, -0.02, 0)
		_cam.position = Vector3(0.10, 1.32, 0.85)
		_cam.look_at(Vector3(0, 1.18, 0))
		await _wait(0.2)
		await _shot("v62an-%s-closeup-viper-holo-angled.png" % _tag)

# ---------- vest: chars 5-9 + char1, front chest / side / full ------
func _vest_one(character: int, helm: String, bag: String,
		label: String, views: Array) -> void:
	if not _only.is_empty() and label not in _only \
			and ("char%d" % character) not in _only:
		return
	GS.profile["character"] = character
	_equip(helm)
	_equip(bag)
	for view in views:
		await _clear()
		var rot: float = {"front": 0.0, "side": PI / 2.0,
			"threeq": 0.65, "back": PI}[view]
		var p := _preview(rot)
		await _wait(0.8)
		p.apply_equipment()
		await _wait(0.5)
		if view in ["front", "side", "threeq"]:
			_cam.position = Vector3(0.12, 1.38, 1.55)
			_cam.look_at(Vector3(0, 1.18, 0))
		else:
			_cam.position = Vector3(0.25, 1.32, 2.60)
			_cam.look_at(Vector3(0, 1.00, 0))
		await _shot("v62an-%s-vest-%s-%s.png" % [_tag, label, view])
		print("[AN] VEST char=", character, " ", label, " ", view)

func _vest_shots() -> void:
	for character in [1, 5, 6, 7, 8, 9]:
		await _vest_one(character, "helm2_olive", "bag3_assault",
			"char%d" % character, ["front", "side"])
	await _vest_one(5, "helm2_olive", "bag3_assault", "char5full",
		["threeq", "back"])
	# vest skins: helmet finish + bag LED family dono badal kar
	await _vest_one(5, "helm3_dragon", "bag3_dragon", "skin-dragon",
		["front", "threeq"])
	await _vest_one(8, "helm3_glacier", "bag3_glacier", "skin-glacier",
		["front", "threeq"])
	await _vest_one(6, "helm2_crimson", "bag2_jungle", "skin-crimson",
		["front"])
	await _vest_one(9, "helm3_gold", "bag3_blackgold", "skin-gold",
		["front"])
	await _vest_one(7, "helm1_desert", "bag1_desert", "skin-desert",
		["front"])
