class_name MapBuilder
extends RefCounted
# Original "Depot Yard" arena: 84 x 52 m, 3 lanes, spawn huts, central warehouse.
# Inspired by TDM pacing only; all geometry/art original or CC0.

const W := 84.0
const D := 52.0

static func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = rough
    return m

static func add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot_y := 0.0, collide := true) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh.material = _mat(color)
    mi.mesh = mesh
    mi.position = pos
    mi.rotation.y = rot_y
    parent.add_child(mi)
    if collide:
        var body := StaticBody3D.new()
        var shape := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = size
        shape.shape = box
        body.add_child(shape)
        body.position = pos
        body.rotation.y = rot_y
        parent.add_child(body)
    return mi

static func _combined_aabb(node: Node, xf: Transform3D) -> AABB:
    var result := AABB()
    var first := true
    var stack: Array = [[node, xf]]
    while not stack.is_empty():
        var item = stack.pop_back()
        var n: Node = item[0]
        var t: Transform3D = item[1]
        if n is MeshInstance3D:
            var a: AABB = t * (n as MeshInstance3D).get_aabb()
            if first:
                result = a
                first = false
            else:
                result = result.merge(a)
        for c in n.get_children():
            var ct := t
            if c is Node3D:
                ct = t * (c as Node3D).transform
            stack.append([c, ct])
    return result

static func add_model(parent: Node3D, path: String, pos: Vector3, target_size: Vector3, rot_y := 0.0, collide := true, tint := Color(0, 0, 0, 0)) -> Node3D:
    var packed = load(path)
    if packed == null:
        add_box(parent, pos + Vector3(0, target_size.y / 2.0, 0), target_size, Color(0.5, 0.35, 0.2), rot_y, collide)
        return null
    var inst: Node3D = packed.instantiate()
    parent.add_child(inst)
    var aabb := _combined_aabb(inst, Transform3D.IDENTITY)
    if aabb.size.length() > 0.01:
        inst.scale = Vector3(target_size.x / aabb.size.x, target_size.y / aabb.size.y, target_size.z / aabb.size.z)
        var base_offset := Vector3(
            -(aabb.position.x + aabb.size.x / 2.0) * inst.scale.x,
            -aabb.position.y * inst.scale.y,
            -(aabb.position.z + aabb.size.z / 2.0) * inst.scale.z)
        inst.position = pos + base_offset.rotated(Vector3.UP, rot_y)
    else:
        inst.position = pos
    inst.rotation.y = rot_y
    if tint.a > 0.0:
        _apply_tint(inst, tint)
    if collide:
        var body := StaticBody3D.new()
        var shape := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = target_size
        shape.shape = box
        body.add_child(shape)
        body.position = pos + Vector3(0, target_size.y / 2.0, 0)
        body.rotation.y = rot_y
        parent.add_child(body)
    return inst

static func _apply_tint(node: Node, tint: Color) -> void:
    if node is MeshInstance3D:
        (node as MeshInstance3D).material_override = _mat(tint, 0.75)
    for c in node.get_children():
        _apply_tint(c, tint)

static func _wall_with_gaps(parent: Node3D, from: Vector3, to: Vector3, height: float, gaps: Array, color: Color) -> void:
    # gaps: array of [centre_distance_along, width]
    var dir := (to - from)
    var length := dir.length()
    dir = dir / length
    var rot_y := atan2(dir.x, dir.z) + PI / 2.0
    var segments: Array = []
    var cursor := 0.0
    var sorted := gaps.duplicate()
    sorted.sort_custom(func(a, b): return a[0] < b[0])
    for g in sorted:
        var start: float = g[0] - g[1] / 2.0
        if start > cursor:
            segments.append([cursor, start])
        cursor = g[0] + g[1] / 2.0
    if cursor < length:
        segments.append([cursor, length])
    for s in segments:
        var seg_len: float = s[1] - s[0]
        if seg_len < 0.05:
            continue
        var mid: Vector3 = from + dir * ((s[0] + s[1]) / 2.0)
        add_box(parent, Vector3(mid.x, height / 2.0, mid.z), Vector3(seg_len, height, 0.35), color, rot_y)

static func build(parent: Node3D) -> Dictionary:
    var concrete := Color(0.62, 0.60, 0.56)
    var dark := Color(0.30, 0.30, 0.32)
    var hut_col := Color(0.55, 0.48, 0.38)
    var ware_col := Color(0.48, 0.50, 0.52)
    var roof_col := Color(0.35, 0.33, 0.34)

    # Ground + painted lanes
    add_box(parent, Vector3(0, -0.25, 0), Vector3(W + 8, 0.5, D + 8), Color(0.42, 0.43, 0.40), 0, true)
    for z in [-16.0, 0.0, 16.0]:
        add_box(parent, Vector3(0, 0.02, z), Vector3(W - 4, 0.04, 3.2), Color(0.50, 0.49, 0.44), 0, false)
    add_box(parent, Vector3(0, 0.03, 0), Vector3(0.4, 0.05, D - 4), Color(0.85, 0.70, 0.20), 0, false)

    # Perimeter
    add_box(parent, Vector3(0, 1.6, -D / 2), Vector3(W, 3.2, 0.4), dark)
    add_box(parent, Vector3(0, 1.6, D / 2), Vector3(W, 3.2, 0.4), dark)
    add_box(parent, Vector3(-W / 2, 1.6, 0), Vector3(0.4, 3.2, D), dark)
    add_box(parent, Vector3(W / 2, 1.6, 0), Vector3(0.4, 3.2, D), dark)

    # Spawn huts (west team 0, east team 1)
    var spawns := {0: [], 1: []}
    var hut_bounds := {}
    for side in [-1, 1]:
        var cx: float = side * 36.0
        var team := 0 if side < 0 else 1
        var inner_x: float = cx - side * 6.0
        var outer_x: float = cx + side * 6.0
        # inner wall with 3 exits, outer wall solid, side walls with 1 exit each
        _wall_with_gaps(parent, Vector3(inner_x, 0, -7), Vector3(inner_x, 0, 7), 3.2,
            [[2.0, 1.8], [7.0, 2.0], [12.0, 1.8]], hut_col)
        _wall_with_gaps(parent, Vector3(outer_x, 0, -7), Vector3(outer_x, 0, 7), 3.2, [], hut_col)
        _wall_with_gaps(parent, Vector3(cx - 6, 0, -7), Vector3(cx + 6, 0, -7), 3.2, [[6.0, 1.8]], hut_col)
        _wall_with_gaps(parent, Vector3(cx - 6, 0, 7), Vector3(cx + 6, 0, 7), 3.2, [[6.0, 1.8]], hut_col)
        add_box(parent, Vector3(cx, 3.35, 0), Vector3(12.6, 0.3, 14.6), roof_col)
        # loadout racks + table (visual)
        add_box(parent, Vector3(outer_x - side * 0.8, 0.9, -3.5), Vector3(0.6, 1.8, 5.0), Color(0.25, 0.28, 0.30))
        add_box(parent, Vector3(outer_x - side * 0.8, 0.9, 3.5), Vector3(0.6, 1.8, 5.0), Color(0.25, 0.28, 0.30))
        add_box(parent, Vector3(cx, 0.5, 0), Vector3(3.0, 1.0, 1.6), Color(0.40, 0.32, 0.22))
        for i in range(4):
            spawns[team].append(Vector3(cx + side * 3.0, 0.1, -4.5 + i * 3.0))
        hut_bounds[team] = AABB(Vector3(cx - 6, 0, -7), Vector3(12, 3.2, 14))

    # Central warehouse 20 x 18
    _wall_with_gaps(parent, Vector3(-10, 0, -9), Vector3(-10, 0, 9), 4.6, [[4.5, 2.2], [13.5, 2.2]], ware_col)
    _wall_with_gaps(parent, Vector3(10, 0, -9), Vector3(10, 0, 9), 4.6, [[4.5, 2.2], [13.5, 2.2]], ware_col)
    _wall_with_gaps(parent, Vector3(-10, 0, -9), Vector3(10, 0, -9), 4.6, [[10.0, 2.4]], ware_col)
    _wall_with_gaps(parent, Vector3(-10, 0, 9), Vector3(10, 0, 9), 4.6, [[10.0, 2.4]], ware_col)
    add_box(parent, Vector3(0, 4.75, 0), Vector3(20.6, 0.3, 18.6), roof_col)
    # interior cover
    for p in [Vector3(-5, 0, -4), Vector3(5, 0, 4), Vector3(-5, 0, 4), Vector3(5, 0, -4)]:
        add_model(parent, "res://assets/crate.glb", p, Vector3(1.6, 1.6, 1.6), 0.3, true, Color(0.62, 0.48, 0.30))
    add_box(parent, Vector3(0, 0.55, -5.5), Vector3(6, 1.1, 0.5), concrete)
    add_box(parent, Vector3(0, 0.55, 5.5), Vector3(6, 1.1, 0.5), concrete)
    # centre platform + LMG
    add_box(parent, Vector3(0, 0.6, 0), Vector3(4.4, 1.2, 4.4), Color(0.45, 0.42, 0.36))
    add_box(parent, Vector3(-3.4, 0.3, 0), Vector3(2.4, 0.6, 2.0), concrete)
    add_box(parent, Vector3(3.4, 0.3, 0), Vector3(2.4, 0.6, 2.0), concrete)

    # Container yards + train carriages in flank lanes (symmetric)
    var cont_models := ["res://assets/container_red.glb", "res://assets/container_blue.glb", "res://assets/container_green.glb"]
    var ci := 0
    for sx in [-1, 1]:
        for sz in [-1, 1]:
            # long carriage along x in flank lane
            add_box(parent, Vector3(sx * 21, 0.06, sz * 16), Vector3(14, 0.12, 3.4), Color(0.22, 0.22, 0.24), 0, false)
            add_model(parent, cont_models[ci % 3], Vector3(sx * 21, 0.35, sz * 16), Vector3(12, 2.9, 2.6), 0, true, [Color(0.62, 0.25, 0.20), Color(0.20, 0.35, 0.62), Color(0.25, 0.52, 0.32)][ci % 3])
            ci += 1
            # container pair near warehouse corners
            add_model(parent, cont_models[ci % 3], Vector3(sx * 15.5, 0, sz * 11.5), Vector3(6, 2.6, 2.4), 0, true, [Color(0.62, 0.25, 0.20), Color(0.20, 0.35, 0.62), Color(0.25, 0.52, 0.32)][ci % 3])
            ci += 1
            add_model(parent, cont_models[ci % 3], Vector3(sx * 15.5, 2.6, sz * 11.5), Vector3(6, 2.6, 2.4), 0, true, [Color(0.20, 0.35, 0.62), Color(0.25, 0.52, 0.32), Color(0.62, 0.25, 0.20)][ci % 3])
            ci += 1
            # crate stack to climb
            add_model(parent, "res://assets/crate.glb", Vector3(sx * 11.8, 0, sz * 11.5), Vector3(1.4, 1.4, 1.4), 0.2, true, Color(0.62, 0.48, 0.30))
            add_model(parent, "res://assets/crate.glb", Vector3(sx * 11.8, 1.4, sz * 11.5), Vector3(1.4, 1.4, 1.4), -0.15, true, Color(0.58, 0.44, 0.28))
            # barrels + barrier cover in centre lane approaches
            add_model(parent, "res://assets/barrel.glb", Vector3(sx * 17, 0, sz * 4.5), Vector3(0.9, 1.1, 0.9), 0, true, Color(0.30, 0.42, 0.55))
            add_model(parent, "res://assets/barrel.glb", Vector3(sx * 17.9, 0, sz * 5.3), Vector3(0.9, 1.1, 0.9), 0, true, Color(0.30, 0.42, 0.55))
            add_box(parent, Vector3(sx * 20, 0.55, sz * 7.5), Vector3(3.4, 1.1, 0.5), concrete, sz * 0.35)
            add_model(parent, "res://assets/crate.glb", Vector3(sx * 26, 0, sz * 9), Vector3(1.5, 1.5, 1.5), 0.4, true, Color(0.62, 0.48, 0.30))
            add_model(parent, "res://assets/barrier.glb", Vector3(sx * 27, 0, sz * 16), Vector3(2.2, 1.1, 0.6), PI / 2, true, Color(0.90, 0.55, 0.20))

    # Flank sheds north/south centre
    for sz in [-1, 1]:
        var cz: float = sz * 20.5
        _wall_with_gaps(parent, Vector3(-5, 0, cz + sz * 2.5), Vector3(5, 0, cz + sz * 2.5), 2.8, [], hut_col)
        _wall_with_gaps(parent, Vector3(-5, 0, cz - sz * 2.5), Vector3(-5, 0, cz + sz * 2.5), 2.8, [], hut_col)
        _wall_with_gaps(parent, Vector3(5, 0, cz - sz * 2.5), Vector3(5, 0, cz + sz * 2.5), 2.8, [], hut_col)
        add_box(parent, Vector3(0, 2.95, cz), Vector3(10.6, 0.25, 5.6), roof_col)
        add_model(parent, "res://assets/crate.glb", Vector3(-2.5, 0, cz), Vector3(1.5, 1.5, 1.5), 0.1, true, Color(0.62, 0.48, 0.30))
        add_model(parent, "res://assets/crate.glb", Vector3(2.5, 0, cz), Vector3(1.5, 1.5, 1.5), -0.2, true, Color(0.58, 0.44, 0.28))
        add_box(parent, Vector3(0, 0.55, cz - sz * 2.5), Vector3(4.0, 1.1, 0.5), concrete)

    # Lighting + sky
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -35, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = bool(GS.settings.get("shadows", true))
    parent.add_child(sun)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color(0.45, 0.58, 0.72)
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.65, 0.70, 0.78)
    e.ambient_light_energy = 0.7
    e.fog_enabled = true
    e.fog_light_color = Color(0.55, 0.62, 0.72)
    e.fog_density = 0.004
    e.adjustment_enabled = true
    e.adjustment_brightness = float(GS.settings.get("brightness", 1.0))
    match String(GS.settings.get("style", "Colorful")):
        "Classic":
            e.adjustment_saturation = 0.92
        "Colorful":
            e.adjustment_saturation = 1.18
        "Realistic":
            e.adjustment_saturation = 0.82
            e.adjustment_contrast = 1.06
        "Movie":
            e.adjustment_saturation = 0.75
            e.adjustment_contrast = 1.14
    env.environment = e
    parent.add_child(env)

    return {
        "spawns": spawns,
        "hut_bounds": hut_bounds,
        "lmg_pos": Vector3(0, 1.2, 0),
        "lanes": [-16.0, 0.0, 16.0],
    }
