extends Node3D
# Dev harness (not part of the game): v2.2.0 LOD0 decimate check.
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v22_shots.tscn \
#   --resolution 854x480 -- --tag=before|after
# Studio shots of the AK-7 Bear LOD0 (side + 3/4, red-dot fitted like
# the bot default) + tris/material census of AK + soldier GLBs.

var _tag := "run"
var _cam: Camera3D


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
	get_tree().create_timer(120.0).timeout.connect(func() -> void:
		print("[V22] WATCHDOG quit")
		get_tree().quit(9))
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.32, 0.36, 0.40)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.82)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, 28.0, 0.0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30.0, 30.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.30, 0.31, 0.30)
	ground.material_override = gm
	ground.position.y = -0.55
	add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 40.0
	add_child(_cam)
	_cam.current = true

	var ak: Node3D = load("res://assets/models_v03/gun_ak47_world.glb").instantiate()
	add_child(ak)
	# bot-default fit: red dot only
	for n in ak.find_children("*", "Node3D", true, false):
		if String(n.name).begins_with("attach_") and n.name != "attach_red_dot":
			(n as Node3D).visible = false
	var ab := _aabb(ak)
	var centre := ab.get_center()
	print("[V22] ak aabb pos=", ab.position, " size=", ab.size,
		" tris_visible=", _tris(ak, true), " tris_all=", _tris(ak, false))
	_print_mats("ak", ak)

	var soldier: Node3D = load(
		"res://assets/models_v03/soldier_realistic.glb").instantiate()
	add_child(soldier)
	soldier.visible = false
	print("[V22] soldier tris_all=", _tris(soldier, false))
	_print_mats("soldier", soldier)
	var anim := soldier.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim:
		var names := anim.get_animation_list()
		print("[V22] soldier anims=", names.size(), " ", names)
	else:
		print("[V22] soldier NO AnimationPlayer")
	var skel := soldier.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel:
		print("[V22] soldier bones=", skel.get_bone_count())
	else:
		print("[V22] soldier NO Skeleton3D")
	soldier.queue_free()

	var span := maxf(ab.size.x, ab.size.z)
	# side view (model length along X, camera +Z)
	_cam.global_position = centre + Vector3(0.0, 0.12, span * 1.05)
	_cam.look_at(centre, Vector3.UP)
	await _shot("ak-side")
	# 3/4 view from front-right, slightly above
	_cam.global_position = centre + Vector3(span * 0.62, span * 0.38, span * 0.78)
	_cam.look_at(centre, Vector3.UP)
	await _shot("ak-34")
	# receiver/mag close-up
	var close := centre + Vector3(-span * 0.08, 0.0, 0.0)
	_cam.global_position = close + Vector3(span * 0.10, span * 0.16, span * 0.42)
	_cam.look_at(close, Vector3.UP)
	await _shot("ak-close")
	print("[V22] DONE tag=", _tag)
	get_tree().quit(0)


func _shot(name: String) -> void:
	await get_tree().create_timer(0.3).timeout
	_cam.current = true
	await RenderingServer.frame_post_draw
	_cam.current = true
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots/v22-%s-%s.png" % [_tag, name]
	var err := img.save_png(path)
	var prims := RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("[V22SHOT] ", path, " err=", err, " prims=", prims)


func _aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != root:
			xf = xf * (n as Node3D).transform
			if not (n as Node3D).visible:
				continue
		if n is MeshInstance3D:
			var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
			if first:
				result = ab
				first = false
			else:
				result = result.merge(ab)
		for c in n.get_children():
			stack.append([c, xf])
	return result


func _tris(root: Node, visible_only: bool) -> int:
	var tris := 0
	var stack: Array = [[root, true]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var vis: bool = item[1]
		if n is Node3D and n != root and not (n as Node3D).visible:
			vis = false
		if n is MeshInstance3D and (n as MeshInstance3D).mesh \
				and (vis or not visible_only):
			var mi := n as MeshInstance3D
			for sf in range(mi.mesh.get_surface_count()):
				var arr: Array = (mi.mesh as ArrayMesh).surface_get_arrays(sf) \
					if mi.mesh is ArrayMesh else []
				if arr.is_empty():
					continue
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] \
					if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				tris += (idx.size() if not idx.is_empty() else verts.size()) / 3
		for c in n.get_children():
			stack.append([c, vis])
	return tris


func _print_mats(label: String, root: Node) -> void:
	var seen := {}
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh:
			var mi := n as MeshInstance3D
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(s)
				if mat is StandardMaterial3D and not seen.has(mat.resource_name):
					var sm := mat as StandardMaterial3D
					seen[mat.resource_name] = true
					print("[V22] ", label, " mat=", mat.resource_name,
						" albedo_tex=", sm.albedo_texture != null,
						" rough_tex=", sm.roughness_texture != null,
						" normal_tex=", sm.normal_texture != null,
						" albedo=", sm.albedo_color)
		for c in n.get_children():
			stack.append(c)
