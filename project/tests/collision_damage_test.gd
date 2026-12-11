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
    _place(_a, Vector3(-8.9, 0.1, 4))   # just outside warehouse west wall
    _place(_b, Vector3(-9.1, 0.1, 4))
    await _frames(3)
    for i in range(30):
        Player.separate_pair(_a, _b)
        await get_tree().physics_frame
    check("separation respects wall", _a.global_position.x < -8.4,
        "a.x=%.3f" % _a.global_position.x)

    # 3) sprint into warehouse wall: solid, no clipping
    _place(_a, Vector3(-12, 0.1, 4))
    _place(_b, Vector3(30, 0.1, 20))
    await _frames(3)
    await _drive(_a, Vector3(6.6, 0, 0), 2.0)
    # v3.0 yard (78 m, opened gaps): the v2.6 sandbag stop is gone,
    # sprint reaches the warehouse west wall itself (face x=-8.65,
    # 17.3 m square) and stops outside it, capsule radius ~0.36.
    check("warehouse wall solid at sprint",
        _a.global_position.x < -8.9 and _a.global_position.x > -9.6,
        "x=%.3f" % _a.global_position.x)

    # 4) sprint + jump into indoor container side
    _place(_a, Vector3(-6, 0.1, -3.2))
    await _frames(3)
    _a.velocity.y = 5.0
    await _drive(_a, Vector3(6.6, 0, 0), 1.5)
    check("container solid (no enter)", _a.global_position.x < -3.2,
        "pos=%s" % str(_a.global_position.round()))

    # 5) barrel prop is solid (spawn-exit container barrel, v2.6 spot)
    _place(_a, Vector3(23.0, 0.1, -6.7))
    await _frames(3)
    await _drive(_a, Vector3(4.3, 0, 0), 1.5)
    check("PBR barrel prop solid",
        _a.global_position.x > 24.2 and _a.global_position.x < 25.1,
        "x=%.3f" % _a.global_position.x)

    # 6) boundary: sprint at the hexagon perimeter on the ground
    # (v3.0 edge (4,-21)-(24,-14.5): 6.5x-20z=446 on the line,
    # interior below it; capsule stop ~438 at radius 0.36)
    _place(_a, Vector3(14, 0.1, -14))
    await _frames(3)
    # drive into that edge (mostly outward normal (6.5,-20)/21;
    # exact-normal drive clips a yard prop short of the wall)
    await _drive(_a, Vector3(2.81, 0, -5.97), 2.0)
    var edge_val := 6.5 * _a.global_position.x - 20.0 * _a.global_position.z
    check("ground boundary holds",
        edge_val < 445.0 and edge_val > 425.0,
        "pos=%s edge=%.1f" % [str(_a.global_position.round()), edge_val])

    # 7) boundary from a roof: shed roof sprint-jump toward perimeter
    _place(_a, Vector3(0, 3.2, 17))
    await _frames(3)
    _a.velocity.y = 5.0
    await _drive(_a, Vector3(0, 0, 6.6), 3.0)
    check("roof boundary holds (no map exit)", _a.global_position.z < 23.1,
        "pos=%s" % str(_a.global_position.round()))

    # 8) floor: drop from height lands on slab, never falls through
    # v4.3: (-20,-14) now has a ~0.9 m crate (landed y=0.899, solid);
    # drop on the clear centre lane instead.
    _place(_a, Vector3(-20, 6, 0))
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
    ceil_body.position = Vector3(-24, 1.45, 0)  # underside at 1.30 m
    world.add_child(ceil_body)
    _place(_a, Vector3(-24, 0.1, 0))
    _a.stance = "crouch"
    _a._apply_stance()
    await _frames(3)
    _a.stance = "stand"
    _a._apply_stance()
    check("stand blocked without headroom", _a.stance == "crouch",
        "stance=" + _a.stance)
    _place(_a, Vector3(-19, 0.1, 0))
    await _frames(3)
    _a.stance = "stand"
    _a._apply_stance()
    check("stand allowed with headroom", _a.stance == "stand")
    ceil_body.queue_free()

    # 10) prone capsule valid + crawl into wall stays out
    _a.stance = "prone"
    _a._apply_stance()
    _place(_a, Vector3(-12, 0.1, 4))
    await _frames(3)
    await _drive(_a, Vector3(1.3, 0, 0), 3.0)
    check("prone wall solid", _a.global_position.x < -8.4,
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
            # v3.0 spawn strip: x=+-36.6 behind wall |x|=33.5,
            # back boundary |x|=39, strip z +-12.5
            if absf(pts[i].x) > 38.0 or absf(pts[i].x) < 33.5 \
                    or absf(pts[i].z) > 12.5:
                spawns_ok = false
            for j in range(i + 1, pts.size()):
                if pts[i].distance_to(pts[j]) < 1.4:
                    spawns_ok = false
    check("spawn points in-bounds + spaced", spawns_ok)

    print("[TEST] SUMMARY checks=", _checks, " failures=", _failures)
    get_tree().quit(_failures)
