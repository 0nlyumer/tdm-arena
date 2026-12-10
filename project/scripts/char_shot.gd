extends SceneTree
# Character close-up QA: xvfb-run tools/godot --path project --resolution 1200x900 --script res://scripts/char_shot.gd
func _initialize() -> void:
    _run()
func _run() -> void:
    await process_frame
    var world := Node3D.new()
    root.add_child(world)
    MapBuilder.build(world)
    var PreviewScript := load("res://scripts/character_preview.gd")
    var preview := Node3D.new()
    preview.set_script(PreviewScript)
    preview.position = Vector3(-14, 0, 16)
    preview.rotation.y = 0.5
    world.add_child(preview)
    var cam := Camera3D.new()
    cam.fov = 42.0
    cam.position = Vector3(-12.9, 1.55, 19.0)
    world.add_child(cam)
    cam.current = true
    cam.look_at(Vector3(-14, 1.0, 16), Vector3.UP)
    for i in range(20):
        await process_frame
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    print("[CHAR-SHOT] err=", img.save_png("/home/hatch/workspace/game-tdm/screenshots/v03-character.png"))
    quit()
