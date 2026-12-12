extends Node
# v4.7 child B: polish fixes proof (nameplate/shirt/container/armory/bag).
# Character assets untouched. Save restored byte-for-byte.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v46_shots.tscn
const LobbyScript := preload("res://scripts/lobby.gd")
const MatchScript := preload("res://scripts/match.gd")
var _cam: Camera3D
var _stage: Node3D

func start_match(_m: String, _map: Node3D = null, _i: Dictionary = {}) -> void: pass
func show_lobby() -> void: pass

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[V47] shot ", fname, " ", img.get_size(), " err=", img.save_png(
		"res://../screenshots".path_join(fname)))

func _ready() -> void:
	seed(47)
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("[V47] WATCHDOG quit")
		get_tree().quit(9))
	var had_save := FileAccess.file_exists(GS.SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
		if had_save else PackedByteArray()
	GS.settings["tutorial_seen"] = true
	GS.settings["aa"] = "Off"
	_build_stage()
	await _lobby_shots()
	await _map_shots()
	await _hud_shots()
	if had_save:
		var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(original)
		f.close()
	elif FileAccess.file_exists(GS.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
	print("[V47] DONE")
	get_tree().quit(0)

func _build_stage() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.36, 0.42, 0.52)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.94)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)
	_cam = Camera3D.new()
	_cam.fov = 55.0
	add_child(_cam)
	_stage = Node3D.new()
	add_child(_stage)

func _lobby_shots() -> void:
	_stage.visible = false
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await _wait(1.8)
	lobby.show_screen("lobby")
	await _wait(1.0)
	await _shot("v47-lobby.png")
	lobby.show_screen("armory")
	await _wait(0.8)
	if lobby.has_method("_select_armory"):
		lobby._select_armory("viper")
	await _wait(0.8)
	await _shot("v47-armory.png")
	lobby.queue_free()
	await _wait(0.3)
	_stage.visible = true

func _map_shots() -> void:
	var world := Node3D.new()
	_stage.add_child(world)
	MapBuilder.build(world)
	await _wait(1.0)
	# fleet-number uniqueness proof (DY #### labels, both sides each)
	var fleet := {}
	var stack: Array = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label3D and (n as Label3D).text.begins_with("DY "):
			fleet[(n as Label3D).text] = int(fleet.get((n as Label3D).text, 0)) + 1
		for c in n.get_children():
			stack.append(c)
	var keys := fleet.keys()
	keys.sort()
	print("[V47] fleet unique=", keys.size(), " labels=", keys)
	var views := [
		["inside", Vector3(-4.5, 1.9, 5.2), Vector3(6, 1.1, -2)],
		["yard", Vector3(24, 4.2, 15), Vector3(17.5, 1.4, 6)],
		["containers", Vector3(12.5, 3.4, 13.5), Vector3(17.5, 1.2, 5.5)]]
	for v in views:
		_cam.position = v[1]
		_cam.look_at(v[2])
		await _wait(0.5)
		await _shot("v47-map-%s.png" % v[0])
	world.queue_free()
	await _wait(0.3)

func _hud_shots() -> void:
	_stage.visible = false
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await _wait(3.5)
	await _shot("v47-hud-match.png")
	if m.hud and m.hud.has_method("_toggle_bag"):
		m.hud._toggle_bag(true)
		await _wait(0.8)
		await _shot("v47-hud-bag.png")
		m.hud._toggle_bag(false)
	m.queue_free()
	await _wait(0.3)
	_stage.visible = true
