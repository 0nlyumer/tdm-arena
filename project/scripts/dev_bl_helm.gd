extends Node
# BL diag: helmet front closeup head/body cull check (BJ gap).
const PreviewScript := preload("res://scripts/character_preview.gd")
var _cam: Camera3D

func _ready() -> void:
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["show_lobby_weapon"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	GS.profile["character"] = 1
	for iid in ["bag3_assault", "vest2_carbon", "helm2_olive"]:
		if not GS.inventory_owned().has(iid):
			GS.inventory_owned().append(iid)
		GS.equip_item(iid)
	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.8
	sun.shadow_enabled = false
	world.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.80, 0.84, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.78, 0.84)
	env.ambient_light_energy = 0.9
	we.environment = env
	world.add_child(we)
	_cam = Camera3D.new()
	_cam.fov = 32.0
	world.add_child(_cam)
	_cam.current = true
	var p := Node3D.new()
	p.set_script(PreviewScript)
	world.add_child(p)
	await get_tree().create_timer(0.8).timeout
	p.apply_equipment()
	await get_tree().create_timer(0.5).timeout
	for n in p.find_children("PerfMergedBody", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		print("[BLHELM] merged visible=", mi.visible,
			" custom_aabb=", mi.custom_aabb,
			" get_aabb=", mi.get_aabb(),
			" gscale=", mi.global_transform.basis.get_scale(),
			" gpos=", mi.global_position,
			" vr=", mi.visibility_range_begin, "-", mi.visibility_range_end)
		print("[BLHELM] gbasis=", mi.global_transform.basis)
		print("[BLHELM] global_custom_aabb=",
			mi.global_transform * mi.custom_aabb)
		print("[BLHELM] global_get_aabb=",
			mi.global_transform * mi.get_aabb())
	for z in [1.30, 1.60, 1.85, 2.60]:
		_cam.position = Vector3(0.18, 1.74, z)
		_cam.look_at(Vector3(0, 1.52, 0))
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var fname := "v67bl-helm-front-z%d.png" % int(z * 100)
		print("[BLHELM] shot ", fname, " err=", img.save_png(
			"res://../screenshots".path_join(fname)))
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	print("[BLHELM] DONE")
	get_tree().quit(0)
