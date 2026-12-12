extends Node
# AY proof harness (Omer 12 Dec points 5,6,7,10,11): aim/crosshair
# alignment hip+ADS (centre-ray impact unproject vs screen centre),
# touch indicator hidden, FX visibility shots, reload button cases,
# killfeed editor drag + save + apply. Screenshots v64ay-*.
# Run: xvfb-run tools/godot --path project --resolution 1280x720 \
#   res://scenes/dev_v64ay_shots.tscn -- --outdir=<abs screenshots dir>
const MatchScript := preload("res://scripts/match.gd")
const HudEditorScript := preload("res://scripts/hud_editor.gd")
const UiLayout := preload("res://scripts/ui_layout.gd")

var _outdir := ""
var _fails := 0
var _only := ""
var _checks := 0

func check(name: String, ok: bool, detail := "") -> void:
    _checks += 1
    if ok:
        print("[AY] PASS ", name, " ", detail)
    else:
        _fails += 1
        print("[AY] FAIL ", name, " ", detail)

func _wait(sec: float) -> void:
    await get_tree().create_timer(sec).timeout

func _shot(fname: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    print("[AY] SHOT ", fname, " err=", img.save_png(_outdir.path_join(fname)))

func _ready() -> void:
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--outdir="):
            _outdir = a.trim_prefix("--outdir=")
        if a.begins_with("--only="):
            _only = a.trim_prefix("--only=")
    var orig_layouts: Dictionary = (GS.settings["hud_layouts"] as Dictionary).duplicate(true)
    var orig_style := String(GS.settings.get("crosshair_style", "cross"))
    GS.settings["crosshair_style"] = "cross"
    var m := Node3D.new()
    m.set_script(MatchScript)
    add_child(m)
    m.start("bots")
    for i in range(80):
        if not m.countdown_active:
            break
        await _wait(0.25)
    var p = m.local_player
    p.frozen = false
    var enemy = null
    for q in m.players:
        if q != p:
            q.frozen = true
            if q.team != p.team and enemy == null:
                enemy = q
    var vp := get_viewport().get_visible_rect().size
    if _only != "rest":
        # --- point 5: hip aim. Local lane par, enemy centre ray par.
        p.global_position = Vector3(-18, 0.05, 14)
        p.velocity = Vector3.ZERO
        p.yaw = -PI / 2.0  # +X ki taraf
        p.pitch = -0.035
        p.touch_ads = false
        await _wait(0.5)
        var cam: Camera3D = p.get_camera()
        var centre := vp * 0.5
        # shoulder offset asal mein laga? camera player axis se side par
        var right := cam.global_transform.basis.x
        var lateral: float = (cam.global_position - p.global_position).dot(right)
        check("hip_shoulder_offset", lateral > 0.35, "lateral=%.3f" % lateral)
        var head_px := cam.unproject_position(p.global_position + Vector3(0, 1.62, 0))
        check("hip_character_off_centre", absf(head_px.x - centre.x) > vp.x * 0.05,
            "head_x=%.0f centre_x=%.0f" % [head_px.x, centre.x])
        _place_enemy_on_ray(p, enemy, 11.0)
        await _wait(0.25)
        var diff := _centre_ray_diff(m, p)
        check("hip_crosshair_impact_align", diff < 3.0, "diff_px=%.2f" % diff)
        Engine.time_scale = 0.05
        await _fire_burst(p, 3)
        await _shot("v64ay-aim-hip-firing.png")
        Engine.time_scale = 1.0
        # --- point 5: ADS aim
        p.touch_ads = true
        await _wait(0.6)
        _place_enemy_on_ray(p, enemy, 11.0)
        await _wait(0.25)
        lateral = (cam.global_position - p.global_position).dot(cam.global_transform.basis.x)
        check("ads_shoulder_offset", lateral > 0.20, "lateral=%.3f" % lateral)
        head_px = cam.unproject_position(p.global_position + Vector3(0, 1.62, 0))
        check("ads_character_off_centre", absf(head_px.x - centre.x) > vp.x * 0.06,
            "head_x=%.0f centre_x=%.0f" % [head_px.x, centre.x])
        diff = _centre_ray_diff(m, p)
        check("ads_crosshair_impact_align", diff < 3.0, "diff_px=%.2f" % diff)
        Engine.time_scale = 0.05
        await _fire_burst(p, 2)
        await _shot("v64ay-aim-ads-firing.png")
        Engine.time_scale = 1.0
        p.touch_ads = false
        await _wait(0.5)
    # --- point 7: FX close (flash/tracer/shell/blood) + damage indication
    _place_enemy_on_ray(p, enemy, 7.0)
    await _wait(0.2)
    Engine.time_scale = 0.05
    await _fire_burst(p, 4)
    await _shot("v64ay-fx-firing-blood.png")
    Engine.time_scale = 1.0
    m.feedback.show_damage(0.8)
    m.feedback.show_hit(false, false)
    await _wait(0.12)
    await _shot("v64ay-fx-damage-indication.png")
    var stats: Dictionary = FxEffects.pool_stats()
    check("fx_pooled_active", int(stats["pool_nodes"]) > 0,
        "pool_nodes=%d muzzles=%d tracers=%d" % [int(stats["pool_nodes"]),
        int(stats["muzzles"]), int(stats["tracers"])])
    # --- point 6: touch indicator kabhi show nahi
    m.hud.set_look_circles(vp * Vector2(0.3, 0.5), vp * Vector2(0.36, 0.44),
        vp * Vector2(0.7, 0.5), vp * Vector2(0.64, 0.44))
    await _wait(0.1)
    check("look_circles_hidden", not m.hud._look_circles.visible)
    await _shot("v64ay-touch-no-indicator.png")
    # --- point 10: reload button wazeh + cases
    var rb: Button = m.hud._elements["reload"]
    check("reload_button_size", rb.size.x >= 80.0 and rb.size.y >= 80.0,
        "size=%s" % str(rb.size))
    check("reload_caption", m.hud._reload_cap != null
        and m.hud._reload_cap.text == "RELOAD")
    p.ammo[p.weapon_id] = p.mag_size(p.weapon_id)
    p._reload_until = 0.0
    p.press_reload()
    await _wait(0.1)
    check("reload_full_no_trigger", not p.is_reloading())
    p.ammo[p.weapon_id] = 5
    p.frozen = false
    p.sprinting = false
    p.sliding = false
    p._switch_until = 0.0
    p._vault_t = -1.0
    print("[AY] pre-reload vault=", p.is_vaulting(), " slide=", p.sliding,
        " sprint=", p.sprinting, " ammo=", p.ammo[p.weapon_id],
        " mag=", p.mag_size(p.weapon_id))
    p.press_reload()
    var started_now: bool = p.is_reloading()
    print("[AY] post-reload reloading=", started_now,
        " buf=", p._buf_reload_until)
    await _wait(0.1)
    print("[AY] after-wait reloading=", p.is_reloading(),
        " health=", p.health, " weapon=", p.weapon_id)
    check("reload_button_starts", started_now,
        "alive=%s frozen=%s gun=%s sound=%s" % [p.alive, p.frozen, p.weapon_id,
        String(Weapons.get_data(p.weapon_id)["reload_sound"])])
    await _shot("v64ay-reload-button.png")
    # har gun ki reload sound bank mein hai
    var sounds_ok := true
    for wid in Weapons.DATA:
        var snd := String(Weapons.get_data(wid).get("reload_sound", ""))
        if snd == "" or snd not in Sfx.NAMES:
            sounds_ok = false
            print("[AY] reload sound missing: ", wid, " ", snd)
    check("reload_sound_per_gun", sounds_ok)
    # auto-reload empty par
    p._reload_until = 0.0
    p.ammo[p.weapon_id] = 1
    p._shoot_cooldown = 0.0
    p.try_shoot()
    await _wait(0.1)
    check("reload_auto_on_empty", p.is_reloading())
    # --- point 11: killfeed entry + editor drag + save + apply
    check("killfeed_in_layout", UiLayout.ELEMENTS.has("killfeed")
        and "killfeed" in UiLayout.ORDER)
    m.hud.add_kill_entry(p.pname, p.team, "AR-4 Viper", enemy.pname,
        enemy.team, true, true, false)
    m.hud.add_kill_entry(enemy.pname, enemy.team, "AK-7 Bear", p.pname,
        p.team, false, false, true)
    await _wait(0.35)
    await _shot("v64ay-killfeed-default.png")
    var ed := Control.new()
    ed.set_script(HudEditorScript)
    m.hud.add_child(ed)
    ed.open()
    await _wait(0.3)
    check("killfeed_editor_proxy", ed._proxies.has("killfeed"))
    await _shot("v64ay-hud-editor-killfeed.png")
    # drag: proxy press centre par, phir left-upar drag, release
    var size: Vector2 = ed.size
    var start := Vector2(float(ed._layout["killfeed"]["x"]) * size.x,
        float(ed._layout["killfeed"]["y"]) * size.y)
    var target := Vector2(size.x * 0.26, size.y * 0.38)
    _mouse(ed, "killfeed", start, true)
    _mouse_motion(ed, "killfeed", target)
    _mouse(ed, "killfeed", target, false)
    await _wait(0.1)
    var saved: Dictionary = GS.hud_layout()["killfeed"]
    check("killfeed_drag_saved", absf(float(saved["x"]) - 0.26) < 0.03
        and absf(float(saved["y"]) - 0.38) < 0.03,
        "saved x=%.3f y=%.3f" % [float(saved["x"]), float(saved["y"])])
    ed.queue_free()
    m.hud._apply_layout()
    await _wait(0.2)
    var kf: Control = m.hud._killfeed
    var kf_centre := kf.global_position + kf.size * 0.5
    check("killfeed_applied_position",
        absf(kf_centre.x - vp.x * 0.26) < vp.x * 0.04
        and absf(kf_centre.y - vp.y * 0.38) < vp.y * 0.05,
        "centre=%s vp=%s" % [str(kf_centre), str(vp)])
    m.hud.add_kill_entry(p.pname, p.team, "AR-4 Viper", enemy.pname,
        enemy.team, false, true, false)
    await _wait(0.35)
    await _shot("v64ay-killfeed-moved.png")
    # restore save/settings
    GS.settings["hud_layouts"] = orig_layouts
    GS.settings["crosshair_style"] = orig_style
    GS.save()
    print("[AY] DONE checks=%d fails=%d" % [_checks, _fails])
    get_tree().quit(_fails)

func _place_enemy_on_ray(p, enemy, dist: float) -> void:
    var cam: Camera3D = p.get_camera()
    var dir := -cam.global_transform.basis.z
    var at: Vector3 = cam.global_position + dir * dist
    enemy.global_position = Vector3(at.x, 0.05, at.z)
    enemy.velocity = Vector3.ZERO
    enemy.alive = true
    enemy.health = 10000.0

func _centre_ray_diff(m, p) -> float:
    var cam: Camera3D = p.get_camera()
    var origin := cam.global_position
    var dir := -cam.global_transform.basis.z
    var hit: Dictionary = m._raycast(origin, dir, 120.0, p)
    var end: Vector3 = hit["position"] if not hit.is_empty() else origin + dir * 60.0
    var px := cam.unproject_position(end)
    var centre := get_viewport().get_visible_rect().size * 0.5
    print("[AY] centre ray hit=", hit.get("collider", null), " px=", px,
        " centre=", centre)
    return px.distance_to(centre)

func _fire_burst(p, n: int) -> void:
    for i in range(n):
        p._shoot_cooldown = 0.0
        p.try_shoot()
        await get_tree().process_frame
        await get_tree().process_frame

func _mouse(ed, id: String, pos: Vector2, pressed: bool) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.position = pos
    ev.global_position = pos
    ev.pressed = pressed
    ed._on_proxy_input(id, ev)

func _mouse_motion(ed, id: String, pos: Vector2) -> void:
    var ev := InputEventMouseMotion.new()
    ev.position = pos
    ev.global_position = pos
    ev.button_mask = MOUSE_BUTTON_MASK_LEFT
    ed._on_proxy_input(id, ev)
