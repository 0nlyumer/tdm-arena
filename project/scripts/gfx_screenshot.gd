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
        ["map-overview", Vector3(40, 31, 44), Vector3(-4, 0, -2)],
        ["warehouse-inside", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6)],
        ["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1)],
        ["spawn", Vector3(-30.6, 2.2, -5.6), Vector3(-41, 1.1, 2.5)],
        ["effects", Vector3(-18.2, 2.2, 3.2), Vector3(-10.0, 1.25, 2.6)],
    ]
    for v in views:
        if only != "" and v[0] != only:
            continue
        cam.position = v[1]
        cam.look_at(v[2], Vector3.UP)
        for i in range(8):
            await process_frame
        if v[0] == "effects":
            # Stage the v0.6.0 FX set: blast+scorch first (needs a beat to
            # develop), then freeze for muzzle/tracer/impacts/glint/casings.
            FxEffects.blast(world, Vector3(-12.2, 0.5, 6.8), 2.6)
            for i in range(3):
                await process_frame
            Engine.time_scale = 0.05  # freeze FX for the capture (software GL is slow)
            FxEffects.muzzle_flash(world, Vector3(-15.4, 1.55, 2.9),
                Vector3(1, -0.02, -0.18).normalized(), 1.6)
            FxEffects.tracer(world, Vector3(-15.4, 1.55, 2.9), Vector3(-9.2, 1.7, 1.9), 0)
            FxEffects.tracer(world, Vector3(-9.0, 1.9, 0.6), Vector3(-15.0, 1.6, 4.6), 1)
            FxEffects.impact(world, Vector3(-9.15, 1.7, 1.9), Vector3(-1, 0.2, 0.1), "metal")
            FxEffects.impact(world, Vector3(-11.2, 0.12, 2.2), Vector3.UP, "dirt")
            FxEffects.impact(world, Vector3(-10.4, 1.45, 3.6), Vector3(-0.6, 0.1, 0.7), "player")
            FxEffects.scope_glint(world, Vector3(-9.3, 2.5, -0.4), 2.5)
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
