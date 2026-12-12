extends Node3D
const PreviewScript := preload("res://scripts/character_preview.gd")
var _cam: Camera3D

func _ready() -> void:
	GS.settings["show_lobby_weapon"] = true
	GS.settings["show_lobby_helmet"] = true
	GS.settings["show_lobby_vest_bag"] = true
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.8, 0.84, 0.9)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.74, 0.78, 0.84)
	env.ambient_light_energy = 0.9
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.8
	add_child(sun)
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(60, 60)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.88, 0.88, 0.86)
	gm.material = gmat
	ground.mesh = gm
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 32.0
	add_child(_cam)
	_cam.current = true
	for ch in [1, 8, 5]:
		GS.profile["character"] = ch
		var preview := Node3D.new()
		preview.set_script(PreviewScript)
		add_child(preview)
		await get_tree().create_timer(0.8).timeout
		var vis: Array = []
		for n in preview.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.is_visible_in_tree():
				vis.append("%s surf=%d vr=%.0f-%.0f aabb=%s" % [mi.name,
					mi.mesh.get_surface_count() if mi.mesh else -1,
					mi.visibility_range_begin, mi.visibility_range_end,
					str(mi.get_aabb()) + " gpos=" + str(mi.global_position) + " gscale=" + str(mi.global_transform.basis.get_scale())])
		print("[DIAG] char", ch, " loaded=", preview._loaded_character,
			" visible_meshes=", vis.size())
		for v in vis:
			print("[DIAG]   ", v)
		_cam.position = Vector3(0.50, 1.36, 3.05)
		_cam.look_at(Vector3(0, 1.02, 0))
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		for n in preview.find_children("PerfMergedBody", "MeshInstance3D", true, false):
			var mi2 := n as MeshInstance3D
			var arr := mi2.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var mn := Vector3(1e9,1e9,1e9); var mx := -mn
			for v in verts: mn = mn.min(v); mx = mx.max(v)
			print("[DIAG] merged verts ", verts.size(), " min=", mn, " max=", mx, " transform=", mi2.transform, " custom_aabb=", mi2.custom_aabb)
		print("[DIAG] shot char", ch, " err=", img.save_png(
			"res://../screenshots/contentv1-diag-char%d.png" % ch))
		preview.queue_free()
		await get_tree().create_timer(0.3).timeout
	print("[DIAG] DONE")
	get_tree().quit(0)
