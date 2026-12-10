extends SceneTree
# Dev tool: renders fixed map viewpoints to PNGs (graphics QA).
#   xvfb-run -a tools/godot --path project --resolution 1600x900 \
#       --script res://scripts/gfx_screenshot.gd -- --out=screenshots/v02-graphics
# Writes <out>-overview.png, <out>-lane.png, <out>-spawn.png and prints
# draw-call / object counts for the overview frame.

func _initialize() -> void:
    _run()

func _run() -> void:
    var out := "screenshots/v02-graphics"
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--out="):
            out = a.trim_prefix("--out=")
    await process_frame
    await process_frame
    var world := Node3D.new()
    world.name = "ShotWorld"
    root.add_child(world)
    MapBuilder.build(world)
    var cam := Camera3D.new()
    cam.fov = 58.0
    cam.far = 600.0
    world.add_child(cam)
    cam.current = true

    var only := ""
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--only="):
            only = a.trim_prefix("--only=")
    var views := [
        ["overview", Vector3(40, 31, 44), Vector3(-4, 0, -2)],
        ["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1)],
        ["spawn", Vector3(-30.6, 2.2, -5.6), Vector3(-41, 1.1, 2.5)],
        ["fx", Vector3(-15.5, 2.0, 8.5), Vector3(-11, 1.4, 2.5)],
    ]
    for v in views:
        if only != "" and v[0] != only:
            continue
        cam.position = v[1]
        cam.look_at(v[2], Vector3.UP)
        for i in range(8):
            await process_frame
        if v[0] == "lane" or v[0] == "fx":
            Engine.time_scale = 0.04  # freeze FX for the capture (software GL is slow)
            # Show combat FX in-frame: muzzle flash, tracer, wall impact.
            FxEffects.muzzle_flash(world, Vector3(-19.5, 1.55, 4.2),
                Vector3(1, -0.02, -0.25).normalized(), 1.6)
            FxEffects.tracer(world, Vector3(-19.5, 1.55, 4.2), Vector3(-10.1, 1.7, 1.9), 0)
            FxEffects.impact(world, Vector3(-10.15, 1.7, 1.9), Vector3(-1, 0.2, 0.1), "metal")
        for i in range(2):
            await process_frame
        await RenderingServer.frame_post_draw
        Engine.time_scale = 1.0
        var img := root.get_texture().get_image()
        var path: String = out + "-" + v[0] + ".png"
        var err := img.save_png(path)
        print("[GFX-SHOT] ", path, " err=", err, " size=", img.get_size(),
            " draw_calls=", RenderingServer.get_rendering_info(
                RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
            " objects=", RenderingServer.get_rendering_info(
                RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
            " primitives=", RenderingServer.get_rendering_info(
                RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
    quit()
