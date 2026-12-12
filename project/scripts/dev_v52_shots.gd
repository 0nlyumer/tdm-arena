extends Node
# v5.2 child B: LAN reload sync (remote apply: reload clip + mag
# prop, ADS dropped, switch cancels, stale/wrong-gun refused).
# Numeric asserts + live remote puppets (hip / reload start /
# reload mid / crouch reload / prone reload / switch-cancelled)
# + lineup screenshot.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v52_shots.tscn
var _fails := 0

func check(name: String, ok: bool, detail := "") -> void:
    if ok:
        print("[V52] PASS ", name, " ", detail)
    else:
        _fails += 1
        print("[V52] FAIL ", name, " ", detail)

func _wait(s: float) -> void:
    await get_tree().create_timer(s).timeout

func _frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _shot(fname: String) -> void:
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    print("[V52] shot ", fname, " ", img.get_size(), " err=", img.save_png(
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
    var r_start := _remote(world, "RemoteReloadStart", -3.0)
    var r_mid := _remote(world, "RemoteReloadMid", -1.0)
    var crouch := _remote(world, "RemoteCrouchReload", 1.0)
    var prone := _remote(world, "RemoteProneReload", 3.0)
    var switched := _remote(world, "RemoteSwitchCancel", 5.0)
    await _frames(30)

    # apply semantics on the hip puppet (ends back at hip for shot)
    hip.apply_remote_aim(true, 0.0)
    hip.ammo["viper"] = 10
    check("apply reload start changed + ads dropped",
        hip.apply_remote_reload(true, "viper", 2.4, 10)
        and hip.is_reloading() and not hip.ads
        and hip.reload_weapon_id() == "viper"
        and hip.reload_ammo_left() == 10)
    check("duplicate start no-op (no clip restart)",
        not hip.apply_remote_reload(true, "viper", 2.4, 10))
    check("wrong-gun start refused",
        not hip.apply_remote_reload(true, "bear", 2.3, 5)
        and hip.reload_weapon_id() == "viper")
    check("stale end for other gun refused",
        not hip.apply_remote_reload(false, "pistol")
        and hip.is_reloading())
    check("apply reload end = cancel, mag not refilled",
        hip.apply_remote_reload(false, "viper")
        and not hip.is_reloading()
        and int(hip.ammo["viper"]) == 10)
    check("second end no-op",
        not hip.apply_remote_reload(false, "viper"))
    check("unknown-gun start refused",
        not hip.apply_remote_reload(true, "railgun", 2.0, 1)
        and not hip.is_reloading())

    # lineup staging: phases spread via duration + backdated start
    r_start.apply_remote_reload(true, "viper", 8.0, 10)
    r_mid.apply_remote_reload(true, "viper", 4.0, 10)
    r_mid._reload_started -= 1.6  # phase ~0.6-0.75 at check/shot
    r_mid._reload_until -= 1.6
    crouch.apply_remote_stance("crouch", false)
    crouch.apply_remote_reload(true, "viper", 8.0, 10)
    prone.apply_remote_stance("prone", false)
    prone.apply_remote_reload(true, "viper", 8.0, 10)
    prone._reload_started -= 2.0
    prone._reload_until -= 2.0
    switched.apply_remote_reload(true, "viper", 8.0, 5)
    switched.switch_weapon("pistol")
    check("switch during reload cancels visual",
        not switched.is_reloading()
        and switched.weapon_id == "pistol")
    await _frames(45)
    check("reload mid clip + prop visible",
        r_mid.is_reloading()
        and r_mid._anim.current_animation == "reload"
        and r_mid.reload_prop_visible(),
        "clip=%s prop=%s phase=%.2f" % [
            r_mid._anim.current_animation,
            r_mid.reload_prop_visible(), r_mid.reload_phase()])
    check("phase ordering start < mid",
        r_start.reload_phase() < r_mid.reload_phase(),
        "start=%.2f mid=%.2f" % [r_start.reload_phase(),
            r_mid.reload_phase()])
    check("crouch/prone reloading, hip clear",
        crouch.is_reloading() and prone.is_reloading()
        and not hip.is_reloading()
        and crouch.stance == "crouch" and prone.stance == "prone")
    check("ads blend down while reloading",
        r_mid.ads_blend() < 0.05 and not r_mid.ads,
        "blend=%.2f" % r_mid.ads_blend())

    var lineup := [[hip, "HIP"], [r_start, "RELOAD START"],
        [r_mid, "RELOAD MID"], [crouch, "CROUCH"],
        [prone, "PRONE"], [switched, "SWITCH=CANCEL"]]
    for entry in lineup:
        var p: Player = entry[0]
        _label(world, entry[1],
            Vector3(p.global_position.x, 2.35, 0))
    await _wait(0.3)
    var cam := Camera3D.new()
    cam.position = Vector3(0, 1.55, 6.4)
    world.add_child(cam)
    cam.look_at(Vector3(0, 0.85, 0))
    cam.current = true
    await _wait(0.4)
    await _shot("v52-remote-reload-lineup.png")

    # natural expiry ends the visual without an end message
    r_mid._reload_until = Time.get_ticks_msec() / 1000.0 + 0.05
    await _frames(20)
    check("natural expiry ends reload visual",
        not r_mid.is_reloading()
        and not r_mid.reload_prop_visible())
    world.queue_free()
    await _wait(0.3)

func _ready() -> void:
    seed(52)
    get_tree().create_timer(300.0).timeout.connect(func() -> void:
        print("[V52] WATCHDOG quit")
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
    print("[V52] DONE fails=", _fails)
    get_tree().quit(_fails)
