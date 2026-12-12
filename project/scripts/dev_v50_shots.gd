extends Node
# v5.0 child B: LAN stance sync (remote apply glide) + stance anim
# blend = capsule/eye glide duration. Numeric asserts + live remote
# puppets (crouch/prone/slide entry+exit) + lineup screenshot.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v50_shots.tscn
var _fails := 0

func check(name: String, ok: bool, detail := "") -> void:
    if ok:
        print("[V50] PASS ", name, " ", detail)
    else:
        _fails += 1
        print("[V50] FAIL ", name, " ", detail)

func _wait(s: float) -> void:
    await get_tree().create_timer(s).timeout

func _frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _shot(fname: String) -> void:
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    print("[V50] shot ", fname, " ", img.get_size(), " err=", img.save_png(
        "res://../screenshots".path_join(fname)))

func _numbers() -> void:
    # anim blend must equal the capsule/eye glide duration (v4.9 table)
    var cases := [
        ["stand->crouch", "stand", "crouch", false, false, 0.192],
        ["stand->prone", "stand", "prone", false, false, 0.429],
        ["crouch->prone", "crouch", "prone", false, false, 0.238],
        ["prone->stand", "prone", "stand", false, false, 0.542],
        ["crouch->stand", "crouch", "stand", false, false, 0.242],
        ["prone->crouch", "prone", "crouch", false, false, 0.300],
        ["slide entry", "stand", "crouch", false, true, 0.275],
        ["slide exit->stand", "crouch", "stand", true, false, 0.347],
        ["slide exit->crouch", "crouch", "crouch", true, false, 0.105],
    ]
    for c in cases:
        var t := Player.stance_anim_blend_time(c[1], c[2], c[3], c[4])
        print("[V50] blend %s = %.3f s" % [c[0], t])
        check("blend " + c[0], absf(t - float(c[5])) < 0.005,
            "t=%.3f want=%.3f" % [t, float(c[5])])

func _box(parent: Node, size: Vector3, pos: Vector3, color: Color,
        collide := true) -> Node3D:
    var body: Node3D
    if collide:
        var sb := StaticBody3D.new()
        sb.collision_layer = 1
        sb.collision_mask = 0
        var cs := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        cs.shape = shape
        sb.add_child(cs)
        body = sb
    else:
        body = Node3D.new()
    body.position = pos
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    if color.a < 1.0:
        mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mesh.material = mat
    mi.mesh = mesh
    body.add_child(mi)
    parent.add_child(body)
    return body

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
    var stand := _remote(world, "RemoteStand", -3.6)
    var crouch := _remote(world, "RemoteCrouch", -1.2)
    var prone := _remote(world, "RemoteProne", 1.2)
    var slide := _remote(world, "RemoteSlide", 3.6)
    await _frames(30)
    var feet := stand.global_position.y
    check("remote spawn stand capsule",
        absf(stand.capsule_height() - 1.80) < 0.01)

    # crouch apply: capsule+eye glide, first frame not instant
    check("apply crouch changed", crouch.apply_remote_stance("crouch", false))
    await _frames(1)
    var first := crouch.capsule_height()
    check("remote crouch first frame glides", first > 1.55,
        "first=%.3f" % first)
    await _frames(30)
    check("remote crouch capsule/eye arrived",
        absf(crouch.capsule_height() - 1.15) < 0.02
        and absf(crouch.eye_pos().y - feet - 1.12) < 0.03,
        "capsule=%.2f eye=%.2f" % [crouch.capsule_height(),
            crouch.eye_pos().y - feet])
    check("apply same stance no-op",
        not crouch.apply_remote_stance("crouch", false))
    check("apply invalid stance refused",
        not crouch.apply_remote_stance("fly", false)
        and crouch.stance == "crouch")

    # prone apply
    prone.apply_remote_stance("prone", false)
    await _frames(40)
    check("remote prone capsule/eye/head",
        absf(prone.capsule_height() - 0.70) < 0.02
        and absf(prone.eye_pos().y - feet - 0.55) < 0.03
        and absf(prone.head_height() - 0.45) < 0.02,
        "capsule=%.2f eye=%.2f" % [prone.capsule_height(),
            prone.eye_pos().y - feet])

    # slide apply: crouch capsule on slide-dip timing, pose weight up;
    # virtual eye stays crouch 1.12 like the owner's eye_pos()
    slide.apply_remote_stance("crouch", true)
    check("remote sliding flag", slide.sliding and slide.stance == "crouch")
    await _frames(30)
    check("remote slide capsule/eye",
        absf(slide.capsule_height() - 1.15) < 0.02
        and absf(slide.eye_pos().y - feet - 1.12) < 0.03,
        "capsule=%.2f eye=%.2f" % [slide.capsule_height(),
            slide.eye_pos().y - feet])

    # capsule-height boxes + labels, lineup screenshot
    var lineup := [[stand, "STAND 1.80"], [crouch, "CROUCH 1.15"],
        [prone, "PRONE 0.70"], [slide, "SLIDE 1.15"]]
    for entry in lineup:
        var p: Player = entry[0]
        var h := p.capsule_height()
        _box(world, Vector3(0.7, h, 0.7),
            Vector3(p.global_position.x + 0.85, feet + h / 2.0, 0),
            Color(1.0, 0.25, 0.20, 0.40), false)
        _label(world, entry[1],
            Vector3(p.global_position.x, feet + 2.15, 0))
    slide.rotation.y = PI / 2.0  # profile: slide lean-back reads
    slide.yaw = PI / 2.0
    await _wait(0.3)
    var cam := Camera3D.new()
    cam.position = Vector3(0, 1.45, 5.6)
    world.add_child(cam)
    cam.look_at(Vector3(0, 0.80, 0))
    cam.current = true
    await _wait(0.4)
    await _shot("v50-remote-stance-lineup.png")

    # slide exit -> stand glide (0.347 s timing), then prone -> stand
    slide.apply_remote_stance("stand", false)
    await _frames(1)
    check("slide exit first frame glides",
        slide.capsule_height() < 1.45,
        "first=%.3f" % slide.capsule_height())
    await _frames(40)
    check("slide exit stand capsule/eye",
        not slide.sliding and absf(slide.capsule_height() - 1.80) < 0.02
        and absf(slide.eye_pos().y - feet - 1.58) < 0.03)
    prone.apply_remote_stance("stand", false)
    await _frames(45)
    check("prone->stand remote arrived",
        absf(prone.capsule_height() - 1.80) < 0.02
        and absf(prone.eye_pos().y - feet - 1.58) < 0.03)
    world.queue_free()
    await _wait(0.3)

func _ready() -> void:
    seed(50)
    get_tree().create_timer(300.0).timeout.connect(func() -> void:
        print("[V50] WATCHDOG quit")
        get_tree().quit(9))
    var had_save := FileAccess.file_exists(GS.SAVE_PATH)
    var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
        if had_save else PackedByteArray()
    GS.settings["tutorial_seen"] = true
    GS.settings["aa"] = "Off"
    GS.settings["camera_height"] = 0.0
    _numbers()
    await _run()
    if had_save:
        var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
        f.store_buffer(original)
        f.close()
    elif FileAccess.file_exists(GS.SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
    print("[V50] DONE fails=", _fails)
    get_tree().quit(_fails)
