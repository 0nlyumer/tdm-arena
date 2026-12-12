extends Node
# v4.9 child B: stance capsule glide + killfeed radio eviction.
# Numeric asserts + live physics (standalone player: transitions,
# reversal, headroom initiation + mid-glide hold, slide) + live HUD
# feed flood. Screenshots at 1920x1080.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v49_shots.tscn
const MatchScript := preload("res://scripts/match.gd")
var _fails := 0

func check(name: String, ok: bool, detail := "") -> void:
    if ok:
        print("[V49] PASS ", name, " ", detail)
    else:
        _fails += 1
        print("[V49] FAIL ", name, " ", detail)

func _wait(s: float) -> void:
    await get_tree().create_timer(s).timeout

func _frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _shot(fname: String) -> void:
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    print("[V49] shot ", fname, " ", img.get_size(), " err=", img.save_png(
        "res://../screenshots".path_join(fname)))

func _numbers() -> void:
    # capsule duration must equal eye duration for every transition
    var cases := [
        ["stand->crouch", "stand", "crouch", 0.192],
        ["stand->prone", "stand", "prone", 0.429],
        ["crouch->prone", "crouch", "prone", 0.238],
        ["prone->stand", "prone", "stand", 0.542],
        ["crouch->stand", "crouch", "stand", 0.242],
        ["prone->crouch", "prone", "crouch", 0.300],
    ]
    for c in cases:
        var fh := Player.stance_capsule_height(c[1])
        var th := Player.stance_capsule_height(c[2])
        var fe := Player.stance_eye_height(c[1])
        var te := Player.stance_eye_height(c[2])
        var rate := Player.capsule_glide_rate(fh, th, fe, te)
        var dur := absf(th - fh) / rate
        print("[V49] %s capsule %.2f->%.2f rate %.2f m/s dur %.3f s" % [
            c[0], fh, th, rate, dur])
        check(c[0] + " dur matches eye", absf(dur - float(c[3])) < 0.005,
            "dur=%.3f want=%.3f" % [dur, float(c[3])])
    print("[V49] slide eye dip dur=%.3f s (capsule uses it)" % (
        absf(0.92 - 1.58) / Player.EYE_RATE_DOWN))

## Sample capsule height each physics frame until it reaches target.
func _measure(p: Player, target_h: float, max_frames := 100) -> Dictionary:
    var frames := 0
    var first := -1.0
    var prev := p.capsule_height()
    var dir := signf(target_h - prev)
    var mono := true
    while frames < max_frames:
        await get_tree().physics_frame
        frames += 1
        var h := p.capsule_height()
        if first < 0.0:
            first = h
        if dir > 0.0 and h < prev - 0.001:
            mono = false
        if dir < 0.0 and h > prev + 0.001:
            mono = false
        prev = h
        if absf(h - target_h) < 0.002:
            break
    return {"frames": frames, "t": frames / 60.0, "first": first,
        "mono": mono, "h": prev}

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

func _standalone() -> void:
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
    var p := Player.new()
    p.setup(0, "V49", "human", 1, null)
    p.position = Vector3(0, 0.05, 0)
    world.add_child(p)
    await _frames(30)
    var feet := p.global_position.y
    print("[V49] settled feet_y=%.3f capsule=%.2f eye=%.2f" % [
        feet, p.capsule_height(), p.eye_pos().y - feet])
    check("spawn capsule stand", absf(p.capsule_height() - 1.80) < 0.01)

    # stand -> prone: the prone-dodge case. First frame must NOT be 0.70.
    p.press_prone()
    var m := await _measure(p, 0.70)
    print("[V49] stand->prone first=%.3f t=%.3f eye=%.2f head=%.2f" % [
        m["first"], m["t"], p.eye_pos().y - feet, p.head_height()])
    check("prone first frame not instant", float(m["first"]) > 1.65,
        "first=%.3f" % m["first"])
    check("prone glide dur ~0.43s", absf(float(m["t"]) - 0.429) < 0.07,
        "t=%.3f" % m["t"])
    check("prone monotonic", bool(m["mono"]))
    check("prone eye arrived with capsule",
        absf(p.eye_pos().y - feet - 0.55) < 0.03)
    check("prone stance_top/head follow capsule",
        absf(p.stance_top() - 0.70) < 0.01
        and absf(p.head_height() - 0.45) < 0.01)
    await _frames(6)

    # prone -> stand (rising slower)
    p.press_prone()
    m = await _measure(p, 1.80)
    print("[V49] prone->stand first=%.3f t=%.3f" % [m["first"], m["t"]])
    check("rise first frame not instant", float(m["first"]) < 0.85)
    check("rise glide dur ~0.54s", absf(float(m["t"]) - 0.542) < 0.07,
        "t=%.3f" % m["t"])
    await _frames(6)

    # crouch chain: stand->crouch->prone->crouch->stand
    p.press_crouch()
    m = await _measure(p, 1.15)
    check("crouch dur ~0.19s", absf(float(m["t"]) - 0.192) < 0.06,
        "t=%.3f" % m["t"])
    await _frames(6)
    p.press_prone()
    m = await _measure(p, 0.70)
    check("crouch->prone dur ~0.24s", absf(float(m["t"]) - 0.238) < 0.06,
        "t=%.3f" % m["t"])
    await _frames(6)
    p.press_crouch()  # prone -> crouch
    m = await _measure(p, 1.15)
    check("prone->crouch dur ~0.30s", absf(float(m["t"]) - 0.300) < 0.06,
        "t=%.3f" % m["t"])
    await _frames(6)
    p.press_crouch()  # crouch -> stand
    m = await _measure(p, 1.80)
    check("crouch->stand dur ~0.24s", absf(float(m["t"]) - 0.242) < 0.06,
        "t=%.3f" % m["t"])
    await _frames(6)

    # reversal mid-glide: prone press, 0.20 s later stand press
    p.press_prone()
    await _frames(12)
    var mid := p.capsule_height()
    p.press_prone()
    m = await _measure(p, 1.80)
    print("[V49] reversal mid=%.3f rise t=%.3f" % [mid, m["t"]])
    check("reversal was mid-glide", mid > 0.90 and mid < 1.60,
        "mid=%.3f" % mid)
    check("reversal monotonic up", bool(m["mono"]))
    check("reversal dur ~eye return 0.25s",
        absf(float(m["t"]) - 0.253) < 0.08, "t=%.3f" % m["t"])
    await _frames(6)

    # headroom initiation: crouch under 1.35 m ceiling, stand refused
    p.press_crouch()
    await _measure(p, 1.15)
    var ceil1 := _box(world, Vector3(4, 0.2, 4),
        Vector3(p.global_position.x, feet + 1.45, p.global_position.z),
        Color(0.55, 0.30, 0.20))
    await _frames(3)
    p.press_crouch()  # try stand
    await _frames(20)
    print("[V49] under ceiling stance=%s capsule=%.3f" % [
        p.stance, p.capsule_height()])
    check("stand refused under ceiling", p.stance == "crouch"
        and absf(p.capsule_height() - 1.15) < 0.02)
    ceil1.queue_free()
    await _frames(3)
    p.press_crouch()
    m = await _measure(p, 1.80)
    check("stand resumes after ceiling removed",
        absf(p.capsule_height() - 1.80) < 0.01)
    await _frames(6)

    # mid-glide hold: prone -> stand, ceiling appears at 0.10 s
    p.press_prone()
    await _measure(p, 0.70)
    await _frames(6)
    p.press_prone()
    await _frames(6)
    var ceil2 := _box(world, Vector3(4, 0.2, 4),
        Vector3(p.global_position.x, feet + 1.45, p.global_position.z),
        Color(0.55, 0.30, 0.20))
    var max_h := 0.0
    for i in range(60):  # 1.0 s: would have finished without ceiling
        await get_tree().physics_frame
        max_h = maxf(max_h, p.capsule_height())
    var held := p.capsule_height()
    print("[V49] mid-glide hold stance=%s capsule=%.3f max=%.3f" % [
        p.stance, held, max_h])
    check("capsule never clipped ceiling", max_h <= 1.32,
        "max=%.3f" % max_h)
    check("blocked rise cancels to crouch", p.stance == "crouch"
        and absf(held - 1.15) < 0.02, "held=%.3f" % held)
    # visual proof: translucent capsule-height box beside the player
    _box(world, Vector3(0.7, held, 0.7),
        Vector3(p.global_position.x + 1.1, feet + held / 2.0,
            p.global_position.z),
        Color(1.0, 0.25, 0.20, 0.45), false)
    var cam := Camera3D.new()
    cam.position = p.global_position + Vector3(3.4, 1.5, 3.4)
    world.add_child(cam)
    cam.look_at(p.global_position + Vector3(0, 0.75, 0))
    cam.current = true
    await _wait(0.15)
    await _shot("v49-capsule-headroom.png")
    ceil2.queue_free()
    await _frames(3)
    p.press_crouch()  # crouch -> stand, now clear
    m = await _measure(p, 1.80, 60)
    check("stand completes once clear",
        absf(p.capsule_height() - 1.80) < 0.01, "t=%.3f" % m["t"])
    await _frames(6)

    # slide: sprint, crouch-press slides, capsule to crouch on slide
    # eye-dip timing (~0.28 s), then stands back up on release
    p.touch_move = Vector2(0, -1)
    p.touch_sprint = true
    var guard := 0
    while Vector2(p.velocity.x, p.velocity.z).length() < 5.5 \
            and guard < 150:
        await get_tree().physics_frame
        guard += 1
    p.press_crouch()
    p.release_crouch()
    check("slide started", p.sliding)
    m = await _measure(p, 1.15, 60)
    print("[V49] slide capsule t=%.3f first=%.3f" % [m["t"], m["first"]])
    check("slide capsule dur ~0.28s eye dip",
        absf(float(m["t"]) - 0.275) < 0.10, "t=%.3f" % m["t"])
    p.touch_move = Vector2.ZERO
    p.touch_sprint = false
    guard = 0
    while (p.sliding or absf(p.capsule_height() - 1.80) > 0.01) \
            and guard < 240:
        await get_tree().physics_frame
        guard += 1
    print("[V49] slide exit stance=%s capsule=%.3f frames=%d" % [
        p.stance, p.capsule_height(), guard])
    check("slide exit stands capsule back up",
        p.stance == "stand" and absf(p.capsule_height() - 1.80) < 0.01)
    world.queue_free()
    await _wait(0.3)

func _feed() -> void:
    var m := Node3D.new()
    m.set_script(MatchScript)
    add_child(m)
    m.start("bots")
    await _wait(4.2)  # countdown + GO
    var hud = m.hud
    check("hud built", hud != null and hud.has_method("feed_counts"))
    if hud == null:
        return
    for c in hud._killfeed.get_children():
        hud._killfeed.remove_child(c)
        c.queue_free()
    # 3 kills, then a 6-bark radio flood
    hud.add_kill_entry("Omer", 0, "AR-4 Viper", "Raptor", 1, true, true, false)
    hud.add_kill_entry("Viper", 1, "AK-7 Bear", "Ghost", 0, false, false, false)
    hud.add_kill_entry("Ghost", 0, "Frag Grenade", "Viper", 1, false, false, false)
    var accepted := 0
    for i in range(6):
        if hud.add_killfeed("[radio] Mate%d: Contact!" % i,
                Color(0.65, 0.85, 1.0), "note"):
            accepted += 1
    var counts: Dictionary = hud.feed_counts()
    print("[V49] after bark flood counts=", counts, " accepted=", accepted)
    check("barks capped at 2 notes", int(counts["note"]) == 2)
    check("no kill evicted by barks", int(counts["kill"]) == 3)
    check("feed total capped 5", int(counts["total"]) == 5)
    var texts := []
    for c in hud._killfeed.get_children():
        texts.append(String(c.get_meta("feed_text", "")))
    print("[V49] note texts=", texts)
    check("freshest barks kept", texts.has("[radio] Mate5: Contact!")
        and texts.has("[radio] Mate4: Contact!")
        and not texts.has("[radio] Mate0: Contact!"))
    await _wait(0.25)
    await _shot("v49-killfeed-radio.png")
    # 2 more kills: notes evict before kills
    hud.add_kill_entry("Raptor", 1, "AR-4 Viper", "Omer", 0, false, false, true)
    hud.add_kill_entry("Omer", 0, "AK-7 Bear", "Viper", 1, true, true, false)
    counts = hud.feed_counts()
    print("[V49] after +2 kills counts=", counts)
    check("kills evict notes first", int(counts["kill"]) == 5
        and int(counts["note"]) == 0 and int(counts["total"]) == 5)
    # bark at an all-kill feed is dropped, kills untouched
    var ok: bool = hud.add_killfeed("[radio] Mate: Reloading!",
        Color(0.65, 0.85, 1.0), "note")
    counts = hud.feed_counts()
    check("bark dropped at all-kill feed", not ok
        and int(counts["kill"]) == 5 and int(counts["total"]) == 5)
    # 6th kill evicts oldest kill, cap holds
    hud.add_kill_entry("Ghost", 0, "AR-4 Viper", "Raptor", 1, false, false, false)
    counts = hud.feed_counts()
    check("kill cap still 5", int(counts["kill"]) == 5
        and int(counts["total"]) == 5)
    await _wait(0.25)
    await _shot("v49-killfeed-kills.png")
    m.queue_free()
    await _wait(0.3)

func _ready() -> void:
    seed(49)
    get_tree().create_timer(300.0).timeout.connect(func() -> void:
        print("[V49] WATCHDOG quit")
        get_tree().quit(9))
    var had_save := FileAccess.file_exists(GS.SAVE_PATH)
    var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
        if had_save else PackedByteArray()
    GS.settings["tutorial_seen"] = true
    GS.settings["aa"] = "Off"
    GS.settings["camera_height"] = 0.0
    _numbers()
    if not OS.get_cmdline_user_args().has("--feed-only"):
        await _standalone()
    if not OS.get_cmdline_user_args().has("--standalone-only"):
        await _feed()
    if had_save:
        var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
        f.store_buffer(original)
        f.close()
    elif FileAccess.file_exists(GS.SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.SAVE_PATH))
    print("[V49] DONE fails=", _fails)
    get_tree().quit(_fails)
