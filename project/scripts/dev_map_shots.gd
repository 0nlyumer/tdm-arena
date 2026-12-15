extends SceneTree
# GLB map rebuild proof shots (15 Dec). Own geometry only.
# xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   --script res://scripts/dev_map_shots.gd
func _initialize() -> void:
	_run()

func _run() -> void:
	await process_frame
	await process_frame
	var world := Node3D.new()
	world.name = "ShotWorld"
	root.add_child(world)
	MapBuilder.build(world)
	var cam := Camera3D.new()
	cam.fov = 55.0
	cam.far = 700.0
	world.add_child(cam)
	cam.current = true
	var views := [
		["topdown", Vector3(2, 130, 0.01), Vector3(2, 0, 0), 82.0],
		["overview", Vector3(58, 46, 64), Vector3(-2, 0, -2), 0.0],
		["spawn-west", Vector3(-23, 7, 15), Vector3(-42, 2, -5), 0.0],
		["spawn-east", Vector3(27, 7, -17), Vector3(46, 2, 2), 0.0],
		["warehouse-outside", Vector3(-27, 10, 25), Vector3(0, 4, 0), 0.0],
		["warehouse-inside", Vector3(9.5, 5.6, 8.6), Vector3(-6, 1, -3), 0.0],
		["centre-roof", Vector3(21, 17, -27), Vector3(0, 5, 0), 0.0],
		["flank-north", Vector3(2, 11, -46), Vector3(-8, 1, -24), 0.0],
		["flank-south", Vector3(27, 10, 40), Vector3(11, 1, 24), 0.0],
		["train-yard", Vector3(-35, 6, 21), Vector3(-21, 1, 3), 0.0],
	]
	for v in views:
		if float(v[3]) > 0.0:
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = float(v[3])
		else:
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.position = v[1]
		cam.look_at(v[2], Vector3.UP)
		for i in range(8):
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var path: String = "/home/hatch/workspace/game-tdm/screenshots/mapglb-" + v[0] + ".png"
		var err := img.save_png(path)
		print("[MAPSHOT] ", path, " err=", err, " size=", img.get_size(),
			" draw_calls=", RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" objects=", RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
			" primitives=", RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
