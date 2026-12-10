class_name Player
extends CharacterBody3D
# Human / bot / remote-puppet player. Match (authority) resolves damage & score.

var team := 0
var pname := "Player"
var mode := "bot"  # human | bot | remote
var peer_id := 1
var match_ref: Node = null
var health := 100.0
var alive := true
var kills := 0
var deaths := 0
var weapon_id := "viper"
var ammo := {}
var invincible_until := 0.0
var last_damage_time := -99.0
var stance := "stand"  # stand | crouch | prone
var ads := false
var yaw := 0.0
var pitch := 0.0
var peek := 0.0  # -1 left, 1 right

# touch input (written by HUD)
var touch_move := Vector2.ZERO
var touch_fire := false
var touch_ads := false
var touch_jump := false
var touch_sprint := false
var grenades := 2

var _gravity := 14.0
var _shoot_cooldown := 0.0
var _reload_until := 0.0
var _recoil := 0.0
var _bob_time := 0.0
var _model: Node3D
var _anim: AnimationPlayer
var _anim_idle := ""
var _anim_run := ""
var _gun_mount: Node3D
var _gun_node: Node3D
var _cam_rig: Node3D
var _spring: SpringArm3D
var _camera: Camera3D
var _col_shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _label: Label3D

# bot state
var _bot_route: Array = []
var _bot_route_idx := 0
var _bot_target: Player = null
var _bot_seen_at := -99.0
var _bot_perceive_t := 0.0
var _bot_strafe := 1.0
var _bot_strafe_t := 0.0
var _bot_burst_left := 0
var _bot_pause_until := 0.0
var _bot_skill := 1.0
var _bot_stuck_t := 0.0
var _bot_last_pos := Vector3.ZERO

const MODEL_YAW := PI  # glb faces +Z; rotate to face -Z (verified by screenshot)
const TEAM_COLORS := [Color(0.20, 0.55, 1.0), Color(1.0, 0.35, 0.25)]

func setup(p_team: int, p_name: String, p_mode: String, p_peer: int, p_match: Node) -> void:
    team = p_team
    pname = p_name
    mode = p_mode
    peer_id = p_peer
    match_ref = p_match
    for id in Weapons.DATA:
        ammo[id] = int(Weapons.DATA[id]["mag"])

func _ready() -> void:
    collision_layer = 2
    collision_mask = 1 | 2
    _capsule = CapsuleShape3D.new()
    _capsule.radius = 0.35
    _capsule.height = 1.8
    _col_shape = CollisionShape3D.new()
    _col_shape.shape = _capsule
    _col_shape.position.y = 0.9
    add_child(_col_shape)

    _model = Node3D.new()
    add_child(_model)
    var packed = load("res://assets/soldier.glb")
    if packed:
        var inst: Node3D = packed.instantiate()
        inst.rotation.y = MODEL_YAW
        _model.add_child(inst)
        # NOTE: glb AABB is inflated by rig helper meshes; scale tuned visually.
        inst.scale = Vector3.ONE * 0.95
        _anim = _find_anim(inst)
        if _anim:
            for clip in _anim.get_animation_list():
                var low := clip.to_lower()
                if _anim_idle == "" and ("idle" in low):
                    _anim_idle = clip
                if _anim_run == "" and ("run" in low or "walk" in low or "jog" in low):
                    _anim_run = clip
    else:
        var mi := MeshInstance3D.new()
        var cap := CapsuleMesh.new()
        cap.radius = 0.35
        cap.height = 1.8
        cap.material = MapBuilder._mat(TEAM_COLORS[team])
        mi.mesh = cap
        mi.position.y = 0.9
        _model.add_child(mi)

    # team disc + name
    var disc := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.45
    cyl.bottom_radius = 0.45
    cyl.height = 0.04
    cyl.material = MapBuilder._mat(TEAM_COLORS[team])
    disc.mesh = cyl
    disc.position.y = 0.03
    add_child(disc)
    _label = Label3D.new()
    _label.text = pname
    _label.font_size = 64
    _label.pixel_size = 0.004
    _label.modulate = TEAM_COLORS[team].lightened(0.4)
    _label.outline_size = 12
    _label.position.y = 2.15
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _label.no_depth_test = true
    add_child(_label)

    _gun_mount = Node3D.new()
    _gun_mount.position = Vector3(0.30, 1.32, -0.30)
    add_child(_gun_mount)
    _equip_model()

    if mode == "human":
        _label.visible = false
        _cam_rig = Node3D.new()
        _cam_rig.position.y = 1.62
        add_child(_cam_rig)
        _spring = SpringArm3D.new()
        _spring.spring_length = 3.6
        _spring.margin = 0.25
        _spring.collision_mask = 1
        _cam_rig.add_child(_spring)
        _camera = Camera3D.new()
        _camera.fov = 72.0
        _camera.position.x = 0.55
        _spring.add_child(_camera)
        _camera.current = true

func _find_anim(n: Node) -> AnimationPlayer:
    if n is AnimationPlayer:
        return n
    for c in n.get_children():
        var r := _find_anim(c)
        if r:
            return r
    return null

func _equip_model() -> void:
    if _gun_node:
        _gun_node.queue_free()
        _gun_node = null
    var data := Weapons.get_data(weapon_id)
    var packed = load(String(data["model"]))
    if packed:
        _gun_node = packed.instantiate()
        _gun_node.rotation.y = PI  # barrel forward (-Z)
        _gun_node.scale = Vector3.ONE * (0.42 if weapon_id == "buzzsaw" else 0.32)
        _gun_mount.add_child(_gun_node)

func switch_weapon(id: String) -> void:
    if id == weapon_id or not Weapons.DATA.has(id):
        return
    weapon_id = id
    _reload_until = 0.0
    _equip_model()
    if mode == "human" and match_ref and match_ref.has_method("on_hud_weapon"):
        match_ref.on_hud_weapon()

func eye_pos() -> Vector3:
    var h := 1.62
    if stance == "crouch": h = 1.12
    elif stance == "prone": h = 0.55
    return global_position + Vector3(0, h, 0)

func is_invincible() -> bool:
    return Time.get_ticks_msec() / 1000.0 < invincible_until

func _physics_process(delta: float) -> void:
    if mode == "remote":
        return
    var now := Time.get_ticks_msec() / 1000.0
    _shoot_cooldown = maxf(0.0, _shoot_cooldown - delta)
    _recoil = lerpf(_recoil, 0.0, delta * 7.0)
    if not alive:
        velocity = Vector3.ZERO
        return
    # health regen (authority-side; offline/host)
    if match_ref and match_ref.is_authority() and health < 100.0 and now - last_damage_time > 5.0:
        health = minf(100.0, health + 22.0 * delta)
        if mode == "human":
            match_ref.on_hud_health()
    if mode == "human":
        _human_move(delta)
    elif mode == "bot":
        _bot_move(delta)
    _animate(delta)
    _update_camera(delta)

func _animate(delta: float) -> void:
    var speed := Vector2(velocity.x, velocity.z).length()
    if _anim:
        var clip := _anim_run if speed > 0.6 else _anim_idle
        if clip != "" and _anim.current_animation != clip:
            _anim.play(clip)
        if clip == _anim_run and speed > 0.6:
            _anim.speed_scale = clampf(speed / 4.5, 0.7, 1.6)
    _bob_time += delta * speed * 1.6
    var squash := 1.0
    if stance == "crouch": squash = 0.74
    elif stance == "prone": squash = 0.45
    _model.scale.y = lerpf(_model.scale.y, squash, delta * 10.0)
    _model.position.y = absf(sin(_bob_time)) * 0.05 * clampf(speed / 5.0, 0.0, 1.0)
    _model.rotation.z = lerpf(_model.rotation.z, -peek * 0.18, delta * 8.0)
    _gun_mount.rotation.x = pitch + _recoil * 0.6
    _gun_mount.position.y = lerpf(_gun_mount.position.y, 1.32 * squash, delta * 10.0)

func _update_camera(delta: float) -> void:
    if mode != "human" or _camera == null:
        return
    var target_h := 1.62
    if stance == "crouch": target_h = 1.12
    elif stance == "prone": target_h = 0.55
    _cam_rig.position.y = lerpf(_cam_rig.position.y, target_h, delta * 10.0)
    _cam_rig.rotation.y = 0.0
    rotation.y = yaw
    _spring.rotation.x = pitch + _recoil
    var data := Weapons.get_data(weapon_id)
    var fpp := bool(GS.settings.get("fpp", false))
    _model.visible = not fpp
    var target_len := 1.05 if ads else (0.05 if fpp else 3.6)
    var target_fov := float(data["zoom_fov"]) if ads else float(GS.settings.get("fov", 72.0))
    _spring.spring_length = lerpf(_spring.spring_length, target_len, delta * 12.0)
    _camera.fov = lerpf(_camera.fov, target_fov, delta * 12.0)
    _camera.position.x = lerpf(_camera.position.x, 0.55 + peek * 0.65, delta * 10.0)

func _human_move(delta: float) -> void:
    var input_vec := Vector2(
        Input.get_axis("move_left", "move_right"),
        Input.get_axis("move_forward", "move_back"))
    if touch_move.length() > 0.05:
        input_vec = Vector2(touch_move.x, touch_move.y)
    var sprinting := (Input.is_action_pressed("sprint") or touch_sprint or touch_move.y < -0.92) and input_vec.y < -0.3 and stance == "stand"
    ads = (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or touch_ads) and not sprinting
    if Input.is_action_just_pressed("crouch"):
        stance = "stand" if stance == "crouch" else "crouch"
        _apply_stance()
    if Input.is_action_just_pressed("prone"):
        stance = "stand" if stance == "prone" else "prone"
        _apply_stance()
    peek = 0.0
    if Input.is_action_pressed("peek_left"): peek = -1.0
    if Input.is_action_pressed("peek_right"): peek = 1.0
    if Input.is_action_just_pressed("weapon_1"): switch_weapon(Weapons.LOADOUT[0])
    if Input.is_action_just_pressed("weapon_2"): switch_weapon(Weapons.LOADOUT[1])
    if Input.is_action_just_pressed("weapon_3"): switch_weapon(Weapons.LOADOUT[2])
    if Input.is_action_just_pressed("weapon_4"): switch_weapon(Weapons.LOADOUT[3])
    if Input.is_action_just_pressed("weapon_5"): switch_weapon(Weapons.LOADOUT[4])
    if Input.is_action_just_pressed("weapon_6"): switch_weapon(Weapons.LOADOUT[5])
    if Input.is_action_just_pressed("weapon_7"): switch_weapon(Weapons.LOADOUT[6])
    if Input.is_action_just_pressed("grenade"):
        throw_grenade()
    if Input.is_action_just_pressed("reload"):
        start_reload()
    var speed := 4.3
    if sprinting: speed = 6.6
    elif ads: speed = 2.6
    elif stance == "crouch": speed = 2.3
    elif stance == "prone": speed = 1.3
    var basis_y := Basis(Vector3.UP, yaw)
    var dir := (basis_y * Vector3(input_vec.x, 0, input_vec.y))
    if dir.length() > 1.0:
        dir = dir.normalized()
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if not is_on_floor():
        velocity.y -= _gravity * delta
    elif Input.is_action_just_pressed("jump") or touch_jump:
        velocity.y = 5.0
        touch_jump = false
        if stance != "stand":
            stance = "stand"
            _apply_stance()
    else:
        velocity.y = -0.5
    move_and_slide()
    # firing
    var firing := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or touch_fire
    if firing:
        try_shoot()

func _apply_stance() -> void:
    match stance:
        "stand":
            _capsule.height = 1.8
            _col_shape.position.y = 0.9
        "crouch":
            _capsule.height = 1.15
            _col_shape.position.y = 0.58
        "prone":
            _capsule.height = 0.65
            _col_shape.position.y = 0.33

func throw_grenade() -> void:
    if not alive or grenades <= 0:
        return
    grenades -= 1
    var origin := eye_pos()
    var dir := -global_transform.basis.z
    if mode == "human" and _camera:
        dir = -_camera.global_transform.basis.z
    dir = (dir + Vector3.UP * 0.35).normalized()
    if match_ref:
        match_ref.spawn_grenade(self, origin, dir)
        if mode == "human":
            match_ref.on_hud_weapon()

func set_stance(s: String) -> void:
    stance = s
    _apply_stance()

func start_reload() -> void:
    var data := Weapons.get_data(weapon_id)
    if int(ammo[weapon_id]) >= int(data["mag"]):
        return
    var now := Time.get_ticks_msec() / 1000.0
    if now < _reload_until:
        return
    _reload_until = now + float(data["reload"])
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()

func is_reloading() -> bool:
    return Time.get_ticks_msec() / 1000.0 < _reload_until

func try_shoot() -> void:
    if not alive or _shoot_cooldown > 0.0:
        return
    var now := Time.get_ticks_msec() / 1000.0
    if now < _reload_until:
        return
    if _reload_until > 0.0 and now >= _reload_until:
        ammo[weapon_id] = int(Weapons.get_data(weapon_id)["mag"])
        _reload_until = 0.0
    var data := Weapons.get_data(weapon_id)
    if int(ammo[weapon_id]) <= 0:
        start_reload()
        _shoot_cooldown = 0.3
        return
    ammo[weapon_id] = int(ammo[weapon_id]) - 1
    _shoot_cooldown = float(data["interval"])
    _recoil += float(data["recoil"]) * 0.012
    var origin: Vector3
    var dir: Vector3
    if mode == "human" and _camera:
        origin = _camera.global_position
        dir = -_camera.global_transform.basis.z
    elif mode == "bot" and _bot_target and is_instance_valid(_bot_target):
        origin = eye_pos()
        var aim_at := _bot_target.global_position + Vector3(0, 1.25, 0)
        if randf() < 0.18:
            aim_at.y = _bot_target.global_position.y + 1.62  # headshot attempts
        dir = (aim_at - origin).normalized()
        var err := 0.030 / _bot_skill
        dir = dir.rotated(Vector3.UP, randf_range(-err, err))
        dir = dir.rotated(Vector3.RIGHT, randf_range(-err, err) * 0.7)
    else:
        origin = eye_pos()
        dir = -global_transform.basis.z
    if match_ref:
        match_ref.resolve_shot(self, origin, dir, weapon_id)
    if int(ammo[weapon_id]) <= 0:
        start_reload()
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()

# ---------------- BOT AI ----------------
func bot_init_route(route: Array, skill: float) -> void:
    _bot_route = route
    _bot_route_idx = 0
    _bot_skill = skill

func _bot_move(delta: float) -> void:
    var now := Time.get_ticks_msec() / 1000.0
    _bot_perceive_t -= delta
    if _bot_perceive_t <= 0.0:
        _bot_perceive_t = 0.15
        _bot_perceive(now)
    var move_dir := Vector3.ZERO
    var speed := 5.2
    if _bot_target and is_instance_valid(_bot_target) and _bot_target.alive:
        var to_t := _bot_target.global_position - global_position
        to_t.y = 0
        var dist := to_t.length()
        var desired := 15.0
        if weapon_id == "marksman": desired = 28.0
        elif weapon_id == "twin": desired = 7.0
        yaw = atan2(-to_t.x, -to_t.z)
        _bot_strafe_t -= delta
        if _bot_strafe_t <= 0.0:
            _bot_strafe_t = randf_range(0.7, 1.6)
            _bot_strafe = 1.0 if randf() < 0.5 else -1.0
            if randf() < 0.25 and is_on_floor():
                velocity.y = 5.0
        var fwd := to_t.normalized()
        var side := Vector3(-fwd.z, 0, fwd.x) * _bot_strafe
        if dist > desired + 3.0:
            move_dir = (fwd + side * 0.4).normalized()
        elif dist < desired - 4.0:
            move_dir = (-fwd * 0.7 + side * 0.6).normalized()
        else:
            move_dir = side
            speed = 3.4
        # fire control: bursts with reaction delay
        if now - _bot_seen_at > 0.38 / _bot_skill and dist < 52.0:
            if _bot_burst_left > 0:
                var before := _shoot_cooldown
                try_shoot()
                if _shoot_cooldown > before:
                    _bot_burst_left -= 1
                    if _bot_burst_left <= 0:
                        _bot_pause_until = now + randf_range(0.35, 0.9)
            elif now >= _bot_pause_until:
                _bot_burst_left = randi_range(3, 7) if weapon_id != "marksman" else 1
    else:
        if _bot_route.is_empty():
            move_dir = Vector3.ZERO
        else:
            var wp: Vector3 = _bot_route[_bot_route_idx]
            var to_wp := wp - global_position
            to_wp.y = 0
            if to_wp.length() < 1.6:
                _bot_route_idx += 1
                if _bot_route_idx >= _bot_route.size():
                    match_ref.bot_new_route(self)
            else:
                move_dir = to_wp.normalized()
                yaw = lerpf(yaw, atan2(-move_dir.x, -move_dir.z), delta * 6.0)
    rotation.y = yaw
    velocity.x = move_dir.x * speed
    velocity.z = move_dir.z * speed
    if not is_on_floor():
        velocity.y -= _gravity * delta
    elif velocity.y < 0.0:
        velocity.y = -0.5
    var prev_pos := global_position
    move_and_slide()
    # stuck? jump; stuck long? sidestep + fresh route
    if move_dir.length() > 0.1 and is_on_floor():
        var moved := Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z).length()
        if moved < speed * delta * 0.25:
            velocity.y = 5.0
            _bot_stuck_t += delta
            if _bot_stuck_t > 1.2:
                _bot_stuck_t = 0.0
                global_position += Vector3(randf_range(-1.5, 1.5), 0.3, randf_range(-1.5, 1.5))
                if match_ref:
                    match_ref.bot_new_route(self)
        else:
            _bot_stuck_t = 0.0

func _bot_perceive(now: float) -> void:
    var best: Player = null
    var best_dist := 55.0
    for p in match_ref.players:
        if p.team == team or not p.alive:
            continue
        var dist := global_position.distance_to(p.global_position)
        if dist > best_dist:
            continue
        if match_ref.has_los(eye_pos(), p.global_position + Vector3(0, 1.25, 0), self):
            best = p
            best_dist = dist
    if best != _bot_target:
        _bot_target = best
        if best:
            _bot_seen_at = now
