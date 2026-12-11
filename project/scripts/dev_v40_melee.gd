extends Node
# v4.0 crowbar/sickle model close-ups with skins (staged, no match:
# in-hand shot blocked by parallel character WIP, see dev_v40_fx).
func _ready() -> void:
	GS.settings["aa"] = "Off"
	GS.apply_graphics()
	var world := Node3D.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.light_energy = 1.2
	world.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.40, 0.48, 0.60)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.82, 0.85)
	env.ambient_light_energy = 0.8
	we.environment = env
	world.add_child(we)
	var cam := Camera3D.new()
	cam.fov = 40.0
	world.add_child(cam)
	cam.current = true
	var specs := [["crowbar", "factory", 0.82], ["crowbar", "dragon_flame", 0.28],
		["sickle", "factory", -0.42], ["sickle", "glacier", -1.12]]
	for i in range(specs.size()):
		var wid: String = specs[i][0]
		var inst: Node3D = load(Weapons.get_data(wid)["model"]).instantiate()
		WeaponSkins.apply(inst, specs[i][1])
		inst.position = Vector3(-0.30, specs[i][2], 0)
		inst.rotation_degrees = Vector3(0, -18, 8)
		world.add_child(inst)
		var l := Label3D.new()
		l.text = wid + " · " + specs[i][1]
		l.font_size = 48
		l.pixel_size = 0.0035
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.outline_size = 10
		l.position = Vector3(0.85, specs[i][2] + 0.05, 0)
		world.add_child(l)
	cam.position = Vector3(0.15, -0.15, 3.4)
	cam.look_at(Vector3(0.05, -0.18, 0))
	for i in range(6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V40MELEE] shot err=", img.save_png(
		"res://../screenshots/v40-fx-melee-skins.png"))
	get_tree().quit(0)
