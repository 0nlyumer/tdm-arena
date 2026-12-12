extends Node3D
# Dev harness (child M, map reference rebuild): map-only screenshots.
# Run: xvfb-run -a tools/godot --path project --resolution 1600x900 \
#   res://scenes/dev_v58_mapref.tscn -- --prefix=v58map-after
var _prefix := "v58map"

func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://../screenshots/%s-%s.png" % [_prefix, shot_name])
	print("[MAPREF] shot=", shot_name)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prefix="):
			_prefix = a.trim_prefix("--prefix=")
	GS.settings["graphics_tier"] = "HD"
	GS.apply_graphics()
	var world := Node3D.new()
	add_child(world)
	var t0 := Time.get_ticks_usec()
	MapBuilder.build(world)
	print("[MAPREF] build_ms=", snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1))
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	var views := [
		["topdown", Vector3(-30, 52, 54), Vector3(3, 0, -2), 42.0],
		["overview", Vector3(0, 62, 30), Vector3(0, 0, 0), 46.0],
		["spawn", Vector3(-24, 7, 13), Vector3(-37, 1.5, -2), 55.0],
		["warehouse", Vector3(-7.5, 2.6, 4.2), Vector3(6, 1.2, -2), 60.0],
		["slides", Vector3(-27, 6, 8), Vector3(-17, 1.2, -2), 55.0],
		["pergola-logs", Vector3(2, 9, 30), Vector3(11, 0.8, 16), 55.0],
	]
	for v in views:
		cam.fov = v[3]
		cam.position = v[1]
		cam.look_at(v[2], Vector3.UP)
		await get_tree().create_timer(0.2).timeout
		await _shot(v[0])
	print("[MAPREF] DONE")
	get_tree().quit()
