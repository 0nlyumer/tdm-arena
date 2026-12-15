extends Node3D
# Headless v0.5.0 checks: damage math + collision solidity.
# Run: tools/godot --headless --path project res://tests/collision_damage_test.tscn
# Exit code = number of failures. Prints [TEST] PASS/FAIL lines + summary.

var _failures := 0
var _checks := 0
var _a: Player
var _b: Player

func check(name: String, ok: bool, detail := "") -> void:
    _checks += 1
    if ok:
        print("[TEST] PASS ", name, " ", detail)
    else:
        _failures += 1
        print("[TEST] FAIL ", name, " ", detail)

func _ready() -> void:
    _run()

func _frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

## Drive a player with a constant horizontal velocity for `seconds`.
func _drive(p: Player, vel: Vector3, seconds: float) -> void:
    var steps := int(seconds * 60.0)
    for i in range(steps):
        await get_tree().physics_frame
        p.velocity = Vector3(vel.x, p.velocity.y - 14.0 / 60.0, vel.z)
        if p.is_on_floor() and p.velocity.y < 0.0:
            p.velocity.y = -0.5
        p.move_and_slide()

func _place(p: Player, pos: Vector3) -> void:
    p.global_position = pos
    p.velocity = Vector3.ZERO

func _run() -> void:
    # ---------- damage math (pure) ----------
    check("viper chest dmg", absf(Weapons.damage_for("viper", "torso", 10) - 27.06) < 0.01,
        str(Weapons.damage_for("viper", "torso", 10)))
    check("viper chest STK 4", Weapons.shots_to_kill("viper", "torso") == 4)
    check("viper head STK 2", Weapons.shots_to_kill("viper", "head") == 2)
    check("bear chest STK 4", Weapons.shots_to_kill("bear", "torso") == 4)
    check("falcon chest STK 4", Weapons.shots_to_kill("falcon", "torso") == 4)
    check("wasp chest STK 6", Weapons.shots_to_kill("wasp", "torso") == 6)
    check("marksman head STK 1 vs Lv2", Weapons.shots_to_kill("marksman", "head") == 1)
    check("marksman head survives Lv3",
        Weapons.damage_for("marksman", "head", 10, 3, 2) < 100.0,
        str(Weapons.damage_for("marksman", "head", 10, 3, 2)))
    check("longshot head STK 1 vs Lv3", Weapons.shots_to_kill("longshot", "head", 10, 3, 2) == 1)
    check("marksman chest STK 2", Weapons.shots_to_kill("marksman", "torso") == 2)
    check("twin pellets chest 7", Weapons.shots_to_kill("twin", "torso") == 7)
    check("buzzsaw chest STK 4", Weapons.shots_to_kill("buzzsaw", "torso") == 4)
    check("limbs unarmoured", absf(Weapons.damage_for("viper", "limbs", 10) - 24.6) < 0.01)
    check("helmet does not protect torso",
        Weapons.damage_for("viper", "torso", 10, 3, 2)
        == Weapons.damage_for("viper", "torso", 10, 0, 2))
    check("vest does not protect head",
        Weapons.damage_for("viper", "head", 10, 2, 3)
        == Weapons.damage_for("viper", "head", 10, 2, 0))
    check("falloff viper 100m", absf(Weapons.falloff_mult("viper", 100) - 0.75) < 0.001)
    check("grenade lethal 3.5m", Weapons.grenade_damage(3.5) >= 100.0)
    check("grenade 8.5m moderate", absf(Weapons.grenade_damage(8.5) - 25.0) < 0.01)
    check("grenade 10m+ none", Weapons.grenade_damage(10.5) == 0.0)
    check("zone head/torso/limbs",
        Weapons.zone_for_height(1.6, 1.42, 1.8) == "head"
        and Weapons.zone_for_height(1.2, 1.42, 1.8) == "torso"
        and Weapons.zone_for_height(0.4, 1.42, 1.8) == "limbs")

    # ---------- world ----------
    var world: Node3D = self
    var info := MapBuilder.build(world)
    _a = Player.new()
    _a.setup(0, "TestA", "remote", 1, null)
    world.add_child(_a)
    _b = Player.new()
    _b.setup(1, "TestB", "remote", 1, null)
    world.add_child(_b)
    await _frames(5)

    # 1) overlapping spawn separation (no mixing)
    _a.mode = "bot"
    _b.mode = "bot"
    _a.set_physics_process(false)
    _b.set_physics_process(false)
    _place(_a, Vector3(-20, 0.1, 0))
    _place(_b, Vector3(-20, 0.1, 0))
    await _frames(3)
    for i in range(30):
        Player.separate_pair(_a, _b)
        await get_tree().physics_frame
    var sep := Vector2(_a.global_position.x - _b.global_position.x,
        _a.global_position.z - _b.global_position.z).length()
    check("overlap separation >=0.70m", sep >= 0.70, "dist=%.3f" % sep)

    # 2) separation cannot push a body through a wall
    _place(_a, Vector3(-12.3, 0.1, 4))  # outside warehouse west wall x=-12.06
    _place(_b, Vector3(-12.5, 0.1, 4))
    await _frames(3)
    for i in range(30):
        Player.separate_pair(_a, _b)
        await get_tree().physics_frame
    check("separation respects wall", _a.global_position.x < -12.1,
        "a.x=%.3f" % _a.global_position.x)

    # 3) sprint into warehouse wall: solid, no clipping
    _place(_a, Vector3(-15, 0.1, 4))
    _place(_b, Vector3(30, 0.1, 20))
    await _frames(3)
    await _drive(_a, Vector3(6.6, 0, 0), 2.0)
    # GLB warehouse: west wall outer face x=-12.06, sprint stops
    # outside it, capsule radius ~0.38.
    check("warehouse wall solid at sprint",
        _a.global_position.x < -12.2 and _a.global_position.x > -12.9,
        "x=%.3f" % _a.global_position.x)

    # 4) sprint + jump into indoor container side
    _place(_a, Vector3(1.62, 0.1, 7.5))
    await _frames(3)
    _a.velocity.y = 5.0
    await _drive(_a, Vector3(0, 0, -6.6), 1.5)
    check("container solid (no enter)", _a.global_position.z > 3.8,
        "pos=%s" % str(_a.global_position.round()))

    # 5) train solid (GLB west train east face, centre lane approach)
    _place(_a, Vector3(-19.0, 0.1, 11.0))
    await _frames(3)
    await _drive(_a, Vector3(-4.3, 0, 0), 1.5)
    check("train solid",
        _a.global_position.x < -19.4 and _a.global_position.x > -20.4,
        "x=%.3f" % _a.global_position.x)

    # 6) boundary: sprint at the measured fence polygon on the
    # ground (edge (26.2,-19.2)-(40.9,-12.9), outward drive)
    _place(_a, Vector3(30, 0.1, -13))
    await _frames(3)
    await _drive(_a, Vector3(2.6, 0, -6.05), 2.0)
    check("ground boundary holds",
        _a.global_position.z < -14.5 and _a.global_position.z > -20.0
        and _a.global_position.x < 41.0,
        "pos=%s" % str(_a.global_position.round()))

    # 7) boundary from a roof: shed roof sprint-jump toward perimeter
    _place(_a, Vector3(14, 5.8, 29.3))
    await _frames(3)
    _a.velocity.y = 5.0
    await _drive(_a, Vector3(0, 0, 6.6), 3.0)
    check("roof boundary holds (no map exit)",
        _a.global_position.z < 36.0 and _a.global_position.z > 33.0,
        "pos=%s" % str(_a.global_position.round()))

    # 8) floor: drop from height lands on slab, never falls through
    # v4.3: (-20,-14) now has a ~0.9 m crate (landed y=0.899, solid);
    # drop on the clear centre lane instead.
    _place(_a, Vector3(-21, 6, 4))
    await _frames(3)
    await _drive(_a, Vector3.ZERO, 2.0)
    check("floor landing", _a.global_position.y > -0.05 and _a.global_position.y < 0.2,
        "y=%.3f" % _a.global_position.y)

    # 9) stance headroom: cannot stand up inside low cover
    var ceil_body := StaticBody3D.new()
    var ceil_shape := CollisionShape3D.new()
    var ceil_box := BoxShape3D.new()
    ceil_box.size = Vector3(3, 0.3, 3)
    ceil_shape.shape = ceil_box
    ceil_body.add_child(ceil_shape)
    ceil_body.position = Vector3(-20, 1.45, -1)  # underside at 1.30 m
    world.add_child(ceil_body)
    _place(_a, Vector3(-20, 0.1, -1))
    _a.stance = "crouch"
    _a._apply_stance()
    await _frames(3)
    _a.stance = "stand"
    _a._apply_stance()
    check("stand blocked without headroom", _a.stance == "crouch",
        "stance=" + _a.stance)
    _place(_a, Vector3(-21, 0.1, 4))
    await _frames(3)
    _a.stance = "stand"
    _a._apply_stance()
    check("stand allowed with headroom", _a.stance == "stand")
    ceil_body.queue_free()

    # 10) prone capsule valid + crawl into wall stays out
    _a.stance = "prone"
    _a._apply_stance()
    _place(_a, Vector3(-15, 0.1, 4))
    await _frames(3)
    await _drive(_a, Vector3(1.3, 0, 0), 3.0)
    check("prone wall solid", _a.global_position.x < -12.1,
        "x=%.3f y=%.3f" % [_a.global_position.x, _a.global_position.y])
    _a.stance = "stand"
    _a._apply_stance()

    # 11) bullet ray: warehouse wall blocks shot to player behind it
    _place(_a, Vector3(30, 0.1, -20))
    _place(_b, Vector3(-6, 0.1, 4))  # inside warehouse
    await _frames(3)
    var space := world.get_world_3d().direct_space_state
    var q := PhysicsRayQueryParameters3D.create(Vector3(-14, 1.4, 4),
        Vector3(-6, 1.4, 4), 1 | 2)
    var hit := space.intersect_ray(q)
    check("wall blocks bullet (no penetration)",
        not hit.is_empty() and not (hit["collider"] is Player),
        "hit_x=%.2f" % (hit["position"].x if not hit.is_empty() else 999.0))

    # 12) spawn points are inside the arena and clear of each other
    var spawns_ok := true
    for team in [0, 1]:
        var pts: Array = info["spawns"][team]
        for i in range(pts.size()):
            # GLB spawn buildings: inside the measured shell
            if not info["hut_bounds"][team].has_point(pts[i]):
                spawns_ok = false
            for j in range(i + 1, pts.size()):
                if pts[i].distance_to(pts[j]) < 1.4:
                    spawns_ok = false
    check("spawn points in-bounds + spaced", spawns_ok)


    # 13) climb: step crates -> indoor block roof (y3.31). Arc
    # feet roof se neeche footprint ke andar kabhi na hon.
    _a.mode = "bot"
    _a.stance = "stand"
    _a._apply_stance(true)
    _a.set_physics_process(true)
    _place(_a, Vector3(-5.92, 2.35, -4.24))  # tall step crate top 2.28
    await _frames(10)
    var climb_started: bool = _a.try_vault(
        Vector3(0.946, 0, 0.326))
    var min_inside_y := 99.0
    var guard := 0
    while _a.is_vaulting() and guard < 120:
        await get_tree().physics_frame
        guard += 1
        var pp := _a.global_position
        var rel := pp - Vector3(-1.62, 0, -2.76)
        var ax := rel.x * 0.946 + rel.z * 0.326
        var perp := -rel.x * 0.326 + rel.z * 0.946
        if ax > -3.5 and ax < 3.95 and absf(perp) < 1.3:
            min_inside_y = minf(min_inside_y, pp.y)
    check("climb crate->block roof starts", climb_started)
    check("climb arc never inside block", min_inside_y >= 3.0,
        "min_inside_y=%.2f" % min_inside_y)
    check("climb lands on block roof",
        _a.global_position.y > 3.1 and _a.global_position.y < 3.6,
        "pos=%s" % str(_a.global_position.round()))

    # 14) ramp: west L ramp (36.85 deg) drive-up -- roof par pahunche, bar
    # footprint ke andar roof se neeche kabhi na ho
    _a.set_physics_process(false)
    _place(_a, Vector3(-34.5, 0.1, -6.14))
    await _frames(3)
    var ramp_max_y := 0.0
    var ramp_min_inside := 99.0
    for i in range(150):
        await get_tree().physics_frame
        _a.velocity = Vector3(5.5, _a.velocity.y - 14.0 / 60.0, 0)
        if _a.is_on_floor() and _a.velocity.y < 0.0:
            _a.velocity.y = -0.5
        _a.move_and_slide()
        ramp_max_y = maxf(ramp_max_y, _a.global_position.y)
        var rp := _a.global_position
        if rp.x > -29.28 and rp.x < -26.68 and rp.z > -7.14 and rp.z < -5.14:
            ramp_min_inside = minf(ramp_min_inside, rp.y)
    check("ramp drive reaches container roof", ramp_max_y > 3.0,
        "max_y=%.2f pos=%s" % [ramp_max_y, str(_a.global_position.round())])
    check("ramp never inside container bar", ramp_min_inside >= 3.0,
        "min_inside_y=%.2f" % ramp_min_inside)

    print("[TEST] SUMMARY checks=", _checks, " failures=", _failures)
    get_tree().quit(_failures)
