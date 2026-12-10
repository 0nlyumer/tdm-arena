extends SceneTree
# Dev tool: verify each graphics tier actually changes renderer state.
#   tools/godot --headless --path project --script res://scripts/gfx_tier_test.gd

func _initialize() -> void:
    _run()

func _run() -> void:
    await process_frame
    await process_frame
    var gs := root.get_node_or_null("GS")
    if gs == null:
        print("[TIER] GS autoload missing")
        quit(1)
        return
    var world := Node3D.new()
    root.add_child(world)
    var gfx := EnvironmentSetup.install(world)
    for tier in ["Smooth", "Balanced", "HD", "HDR", "Ultra HD"]:
        gs.settings["graphics_tier"] = tier
        gs.settings["aa"] = ""  # tier AA default (explicit AA overrides, by design)
        gs.settings["shadows"] = true
        gfx.apply_settings()
        await process_frame
        print("[TIER] ", tier,
            " scale=", root.scaling_3d_scale,
            " msaa=", root.msaa_3d,
            " fxaa=", root.screen_space_aa,
            " shadows=", gfx.sun.shadow_enabled,
            " shadow_dist=", gfx.sun.directional_shadow_max_distance,
            " glow=", gfx.env.glow_enabled,
            " fog=", gfx.env.fog_density,
            " ambient=", gfx.env.ambient_light_energy)
    quit()
