extends Node
# v5.1 child B: LAN ADS/peek sync (remote apply: gun raise + lean,
# scope-glint eligibility from real ADS). Numeric asserts + live
# remote puppets (hip / ADS / peek R / peek L+ADS / crouch peek /
# prone ADS) + lineup screenshot.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v51_shots.tscn
var _fails := 0

func check(name: String, ok: bool, detail := "") -> void:
    if ok:
        print("[V51] PASS ", name, " ", detail)
    else:
        _fails += 1
        print("[V51] FAIL ", name, " ", detail)

func _wait(s: float) -> void:
    await get_tree().create_timer(s).timeout

func _frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _shot(fname: String) -> void:
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    print("[V51] shot ", fname, " ", img.get_size(), " err=", img.save_png(
        "res://../screenshots".path_join(fname)))

func _box(parent: Node, size: Vector3, pos: Vector3, color: Color) -> void:
    var body := Node3D.new()
    body.position = pos
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material = mat
    mi.mesh = mesh
    body.add_child(mi)
    parent.add_child(body)

func _label(parent: Node, text: String, pos: Vector3) -> void:
    var l := Label3D.new()
    l.text = text
    l.font_size = 96
    l.pixel_size = 0.0028
    l.modulate = Color(1, 1, 1)
    l.outline_size = 12
    l.outline_modulate = Color(0, 0, 0)
    l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    l.position = pos
    parent.add_child(l)

func _remote(world: Node3D, pname: String, x: float) -> Player:
    var p := Player.new()
    p.setup(1, pname, "remote", 2, null)
    p.position = Vector3(x, 0.05, 0)
    p.rotation.y = PI  # face camera at +z
    p.yaw = PI
    world.add_child(p)
    return p

func _run() -> void:
    var world := Node3D.new()
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, -30, 0)
    world.add_child(sun)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color(0.45, 0.62, 0.80)
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.7, 0.75, 0.8)
    env.environment = e
    world.add_child(env)
    _box(world, Vector3(80, 1, 80), Vector3(0, -0.5, 0),
        Color(0.32, 0.34, 0.36))
    var hip := _remote(world, "RemoteHip", -5.0)
    var ads_p := _remote(world, "RemoteAds", -3.0)
    var peek_r := _remote(world, "RemotePeekR", -1.0)
    var peek_l := _remote(world, "RemotePeekLAds", 1.0)
    var crouch := _remote(world, "RemoteCrouchPeek", 3.0)
    var prone := _remote(world, "RemoteProneAds", 5.0)
    await _frames(30)

    # apply semantics: changed / no-op / NaN refused / peek clamped
    check("apply ads changed", ads_p.apply_remote_aim(true, 0.0))
    check("apply same aim no-op",
        not ads_p.apply_remote_aim(true, 0.0))
    check("apply NaN peek refused",
        not ads_p.apply_remote_aim(false, NAN) and ads_p.ads)
    check("apply peek clamped", peek_r.apply_remote_aim(false, 2.5)
        and peek_r.peek == 1.0)
    peek_l.apply_remote_aim(true, -1.0)
    crouch.apply_remote_stance("crouch", false)
    crouch.apply_remote_aim(false, 1.0)
    prone.apply_remote_stance("prone", false)
    prone.apply_remote_aim(true, 0.0)

    # gun raise: blend glides at ads_time, not instant; arrives ~1
    await _frames(2)
    var early := ads_p.ads_blend()
    check("remote ads blend glides (not instant)",
        early > 0.0 and early < 0.9, "early=%.2f" % early)
    await _frames(40)
    check("remote ads blend arrived", ads_p.ads_blend() > 0.95,
        "blend=%.2f" % ads_p.ads_blend())
    check("hip blend stays 0", hip.ads_blend() < 0.01)
    # peek lean: smooth weight + model roll sign/magnitude per stance
    check("peekR lean", peek_r.peek_smooth() > 0.85
        and peek_r._model.rotation.z < -0.18,
        "smooth=%.2f lean=%.2f" % [peek_r.peek_smooth(),
            peek_r._model.rotation.z])
    check("peekL+ads lean", peek_l.peek_smooth() < -0.85
        and peek_l._model.rotation.z > 0.18 and peek_l.ads_blend() > 0.95,
        "smooth=%.2f lean=%.2f blend=%.2f" % [peek_l.peek_smooth(),
            peek_l._model.rotation.z, peek_l.ads_blend()])
    check("crouch peek lean", crouch.peek_smooth() > 0.85
        and crouch._model.rotation.z < -0.18
        and crouch.stance == "crouch",
        "smooth=%.2f lean=%.2f" % [crouch.peek_smooth(),
            crouch._model.rotation.z])
    check("prone ads blend", prone.ads_blend() > 0.95
        and prone.stance == "prone", "blend=%.2f" % prone.ads_blend())

    # scope glint: real ADS + host-derived bucket only
    ads_p.set_net_attachments({"viper": {"scope": "scope4"}})
    check("scoped remote in ADS glints-eligible", ads_p.is_scoped(),
        "bucket=%s" % Weapons.scope_bucket(ads_p.weapon_id,
            ads_p.attach_selection(ads_p.weapon_id)))
    ads_p.apply_remote_aim(false, 0.0)
    check("scoped remote hip: no glint", not ads_p.is_scoped())
    ads_p.apply_remote_aim(true, 0.0)
    hip.set_net_attachments({"viper": {"scope": "scope4"}})
    check("stationary scoped hip remote: no glint (old heuristic gone)",
        not hip.is_scoped())
    peek_l.set_net_attachments({"viper": {"scope": "red_dot"}})
    check("red-dot ADS remote: no glint", not peek_l.is_scoped(),
        "bucket=%s" % Weapons.scope_bucket(peek_l.weapon_id,
            peek_l.attach_selection(peek_l.weapon_id)))
    await _frames(40)  # blends/leans settle for the shot

    var lineup := [[hip, "HIP"], [ads_p, "ADS 4x"],
        [peek_r, "PEEK R"], [peek_l, "PEEK L + ADS"],
        [crouch, "CROUCH PEEK"], [prone, "PRONE ADS"]]
    for entry in lineup:
        var p: Player = entry[0]
        _label(world, entry[1],
            Vector3(p.global_position.x, 2.35, 0))
    await _wait(0.3)
    var cam := Camera3D.new()
    cam.position = Vector3(0, 1.55, 7.2)
    world.add_child(cam)
    cam.look_at(Vector3(0, 0.85, 0))
    cam.current = true
    await _wait(0.4)
    await _shot("v51-remote-ads-peek-lineup.png")

    # ADS-out is faster than ADS-in (1.5x): blend drops quickly
    ads_p.apply_remote_aim(false, 0.0)
    await _frames(20)
    check("remote ads-out blend fell", ads_p.ads_blend() < 0.35,
        "blend=%.2f" % ads_p.ads_blend())
    peek_r.apply_remote_aim(false, 0.0)
    await _frames(30)
    check("peek lean returns to centre",
        absf(peek_r.peek_smooth()) < 0.1
        and absf(peek_r._model.rotation.z) < 0.05,
        "smooth=%.2f lean=%.2f" % [peek_r.peek_smooth(),
            peek_r._model.rotation.z])
    world.queue_free()
    await _wait(0.3)

func _ready() -> void:
    seed(51)
    get_tree().create_timer(300.0).timeout.connect(func() -> void:
        print("[V51] WATCHDOG quit")
        get_tree().quit(9))
    var had_save := FileAccess.file_exists(GS.SAVE_PATH)
    var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
        if had_save else PackedByteArray()
    GS.settings["tutorial_seen"] = true
    GS.settings["aa"] = "Off"
    GS.settings["camera_height"] = 0.0
    await _run()
    if had_save:
        var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
        f.store_buffer(original)
        f.close()
    elif FileAccess.file_exists(GS.SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
    print("[V51] DONE fails=", _fails)
    get_tree().quit(_fails)
