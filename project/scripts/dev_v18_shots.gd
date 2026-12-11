extends Node
# Dev harness (not part of the game): v1.8.0 visual comparison loop.
# Fixed cameras, 854x480: overview / lane / warehouse interior / backdrop /
# character face + lobby distance. Prefix via --prefix=v18-before|v18-after
# Run: xvfb-run -a tools/godot --path project res://scenes/dev_v18_shots.tscn \
#   --resolution 854x480 -- --prefix=v18-before
# Restores the original save byte-for-byte.

var _prefix := "v18-before"
var _cam: Camera3D

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prefix="):
			_prefix = a.trim_prefix("--prefix=")
	seed(12345)
	var save_path := ProjectSettings.globalize_path(GS.SAVE_PATH)
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) if had_save else PackedByteArray()
	GS.settings["graphics_tier"] = "Balanced"
	GS.settings["style"] = "Realistic"
	GS.apply_graphics()
	await _run()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(save_path)
	print("[V18] DONE prefix=", _prefix)
	get_tree().quit(0)

func _shot(name: String, pos: Vector3, look: Vector3, fov := 55.0) -> void:
	_cam.fov = fov
	_cam.global_position = pos
	_cam.look_at(look, Vector3.UP)
	for i in range(6):
		await RenderingServer.frame_post_draw
	var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var img := get_viewport().get_texture().get_image()
	var path := "res://../screenshots".path_join(_prefix + "-" + name + ".png")
	var err := img.save_png(path)
	print("[V18SHOT] ", path, " err=", err, " size=", img.get_size(),
		" draws=", int(draws), " prims=", int(prims))

func _run() -> void:
	var world := Node3D.new()
	add_child(world)
	MapBuilder.build(world)
	var preview := Node3D.new()
	preview.set_script(load("res://scripts/character_preview.gd"))
	preview.position = Vector3(0, 0, 11)
	preview.rotation.y = 0.5
	world.add_child(preview)
	# freeze idle/inspect immediately: software frames have huge deltas,
	# so the LifeRig inspect timer fires within a few frames otherwise
	preview.set_process(false)
	var anim = preview.get("_anim")
	if anim:
		anim.seek(0.4, true)
		anim.speed_scale = 0.0
	for n in preview.find_children("*", "Node", true, false):
		if n.name == "LifeRig":
			n.set_process(false)
	_cam = Camera3D.new()
	_cam.far = 600.0
	world.add_child(_cam)
	_cam.current = true
	for i in range(3):
		await RenderingServer.frame_post_draw
	await _shot("overview", Vector3(48, 42, 48), Vector3(0, 0, 0))
	await _shot("lane", Vector3(-25, 2.0, 0), Vector3(10, 2.2, 0))
	await _shot("interior", Vector3(-6.8, 2.1, 0), Vector3(8, 1.0, 0))
	await _shot("backdrop", Vector3(-24, 2.2, 8), Vector3(40, 6, -8))
	await _shot("character", Vector3(1.5, 1.55, 13.8), Vector3(0, 1.0, 11), 42.0)
	await _shot("face", Vector3(0.55, 1.66, 12.05), Vector3(0, 1.52, 11), 35.0)
