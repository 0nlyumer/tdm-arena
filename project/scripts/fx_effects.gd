class_name FxEffects
extends Node3D
# Reusable combat FX (original procedural sprites, see tools_src/gen_textures.py).
# All entry points are static, spawn short-lived nodes under `parent`, and
# clean up after themselves. No-ops when headless (bot sims stay fast).
#
#   FxEffects.muzzle_flash(parent, muzzle_pos, shot_dir)
#   FxEffects.tracer(parent, from, to, team)
#   FxEffects.impact(parent, hit_pos, hit_normal, "concrete"|"metal"|"wood"|"player")
#   FxEffects.blast(parent, pos)            # grenade explosion
#
# Hooked from match.gd resolve_shot/_spawn_tracer (marked FX-HOOK there).

static var _tex_cache := {}
static var _mat_cache := {}

static func _headless() -> bool:
    return DisplayServer.get_name() == "headless"

static func _tex(name: String) -> Texture2D:
    if not _tex_cache.has(name):
        _tex_cache[name] = load("res://assets/textures/" + name)
    return _tex_cache[name]

static func _sprite_mat(tex_name: String, additive: bool) -> StandardMaterial3D:
    var key := tex_name + ("_add" if additive else "_alpha")
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m := StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.albedo_texture = _tex(tex_name)
    m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
    m.no_depth_test = false
    m.vertex_color_use_as_albedo = true
    if additive:
        m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    _mat_cache[key] = m
    return m

static func _free_after(parent: Node, node: Node, seconds: float) -> void:
    var tw := parent.create_tween()
    tw.tween_interval(seconds)
    tw.tween_callback(node.queue_free)

# ---------------------------------------------------------------- muzzle
static func muzzle_flash(parent: Node, pos: Vector3, dir: Vector3, scale_f := 1.0) -> void:
    if _headless() or parent == null:
        return
    var root := Node3D.new()
    root.position = pos
    parent.add_child(root)
    if dir.length() > 0.01:
        root.look_at(pos + dir, Vector3.UP)

    var flash := MeshInstance3D.new()
    var quad := QuadMesh.new()
    var s := randf_range(0.42, 0.58) * scale_f
    quad.size = Vector2(s, s)
    quad.material = _sprite_mat("fx_flash.png", true)
    flash.mesh = quad
    flash.position = Vector3(0, 0, -0.12)
    flash.rotation.z = randf() * TAU
    flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(flash)

    var glow := MeshInstance3D.new()
    var gq := QuadMesh.new()
    gq.size = Vector2(s * 2.4, s * 2.4)
    gq.material = _sprite_mat("fx_soft.png", true)
    glow.mesh = gq
    glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(glow)

    var light := OmniLight3D.new()
    light.light_color = Color(1.0, 0.72, 0.38)
    light.light_energy = 2.4 * scale_f
    light.omni_range = 6.5
    light.omni_attenuation = 1.6
    light.shadow_enabled = false
    root.add_child(light)

    _sparks(root, Vector3.ZERO, dir, 3, Color(1.0, 0.75, 0.35), 3.2, 0.16, 0.035)
    var tw := root.create_tween()
    tw.tween_property(light, "light_energy", 0.0, 0.07)
    tw.tween_callback(root.queue_free)

# ---------------------------------------------------------------- tracer
static func tracer(parent: Node, from: Vector3, to: Vector3, team := 0) -> void:
    if _headless() or parent == null:
        return
    var dist := from.distance_to(to)
    if dist < 0.5:
        return
    # Start a little ahead of the eye so it reads as leaving the muzzle.
    var start := from.lerp(to, clampf(0.7 / dist, 0.0, 0.4))
    var length := start.distance_to(to)
    var colour := Color(1.0, 0.82, 0.38) if team == 0 else Color(1.0, 0.46, 0.30)

    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.022, 0.022, length)
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    mat.albedo_color = Color(colour.r, colour.g, colour.b, 0.85)
    mesh.material = mat
    mi.mesh = mesh
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(mi)
    mi.global_position = start.lerp(to, 0.5)
    mi.look_at(to, Vector3.UP)

    # Bright head travelling to the impact point.
    var head := MeshInstance3D.new()
    var hq := QuadMesh.new()
    hq.size = Vector2(0.16, 0.16)
    hq.material = _sprite_mat("fx_soft.png", true)
    head.mesh = hq
    head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(head)
    head.global_position = start

    var travel := clampf(length / 260.0, 0.03, 0.22)
    var tw := mi.create_tween()
    tw.set_parallel(true)
    tw.tween_property(head, "global_position", to, travel)
    tw.tween_property(mat, "albedo_color:a", 0.0, travel + 0.06)
    tw.chain().tween_callback(mi.queue_free)
    tw.tween_callback(head.queue_free)

# ---------------------------------------------------------------- impact
static func impact(parent: Node, pos: Vector3, normal := Vector3.UP, kind := "concrete") -> void:
    if _headless() or parent == null:
        return
    var n := normal.normalized() if normal.length() > 0.01 else Vector3.UP
    var root := Node3D.new()
    root.position = pos + n * 0.03
    parent.add_child(root)
    match kind:
        "player":
            _puff(root, n, 7, Color(0.62, 0.10, 0.08, 0.75), 1.5, 0.34, 0.16)
            _sparks(root, Vector3.ZERO, n, 5, Color(0.75, 0.16, 0.12), 2.0, 0.30, 0.05)
        "metal":
            _sparks(root, Vector3.ZERO, n, 11, Color(1.0, 0.72, 0.30), 4.2, 0.38, 0.022)
            _puff(root, n, 4, Color(0.55, 0.53, 0.50, 0.38), 1.1, 0.42, 0.11)
        "wood":
            _puff(root, n, 8, Color(0.62, 0.48, 0.30, 0.65), 1.7, 0.45, 0.12)
            _sparks(root, Vector3.ZERO, n, 5, Color(0.80, 0.62, 0.36), 2.4, 0.4, 0.04)
        _:  # concrete / ground / default dust
            _puff(root, n, 9, Color(0.72, 0.68, 0.60, 0.60), 1.9, 0.55, 0.15)
            _sparks(root, Vector3.ZERO, n, 4, Color(0.95, 0.80, 0.55), 2.6, 0.3, 0.03)
    _free_after(parent, root, 1.1)
    if kind != "player":
        _bullet_hole(parent, pos, n)

static var _holes: Array = []
static func _bullet_hole(parent: Node, pos: Vector3, n: Vector3) -> void:
    # Decal node needs Forward+/Mobile; in Compatibility use a dark quad
    # hugging the surface (capped pool, fades by removal).
    var mi := MeshInstance3D.new()
    var quad := QuadMesh.new()
    quad.size = Vector2(0.14, 0.14)
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.05, 0.045, 0.04, 0.85)
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.no_depth_test = false
    quad.material = m
    mi.mesh = quad
    parent.add_child(mi)
    mi.global_position = pos + n * 0.015
    if absf(n.dot(Vector3.UP)) < 0.98:
        mi.look_at(pos + n, Vector3.UP)
    else:
        mi.rotation_degrees.x = -90.0 if n.y > 0.0 else 90.0
    mi.rotate_object_local(Vector3.FORWARD, randf() * TAU)
    _holes.append(mi)
    if _holes.size() > 90:
        var old = _holes.pop_front()
        if is_instance_valid(old):
            old.queue_free()
    _free_after(parent, mi, 25.0)

# ---------------------------------------------------------------- blast
static func blast(parent: Node, pos: Vector3, radius := 3.2) -> void:
    if _headless() or parent == null:
        return
    var root := Node3D.new()
    root.position = pos
    parent.add_child(root)
    var flash := MeshInstance3D.new()
    var quad := QuadMesh.new()
    quad.size = Vector2(radius * 1.7, radius * 1.7)
    quad.material = _sprite_mat("fx_flash.png", true)
    flash.mesh = quad
    flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(flash)
    var light := OmniLight3D.new()
    light.light_color = Color(1.0, 0.62, 0.30)
    light.light_energy = 5.0
    light.omni_range = radius * 4.5
    light.shadow_enabled = false
    root.add_child(light)
    _puff(root, Vector3.UP, 16, Color(0.45, 0.42, 0.38, 0.70), 3.4, 0.95, 0.55)
    _sparks(root, Vector3.ZERO, Vector3.UP, 22, Color(1.0, 0.70, 0.32), 6.5, 0.6, 0.05)
    var tw := root.create_tween()
    tw.set_parallel(true)
    tw.tween_property(light, "light_energy", 0.0, 0.32)
    tw.tween_property(flash, "scale", Vector3.ONE * 1.5, 0.18)
    _free_after(parent, root, 1.6)

# ---------------------------------------------------------------- helpers
static func _puff(parent: Node, dir: Vector3, amount: int, colour: Color,
        speed: float, lifetime: float, size: float) -> void:
    var p := CPUParticles3D.new()
    p.amount = amount
    p.lifetime = lifetime
    p.one_shot = true
    p.explosiveness = 0.92
    p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
    p.emission_sphere_radius = 0.05
    p.direction = dir
    p.spread = 58.0
    p.gravity = Vector3(0, -0.9, 0)
    p.initial_velocity_min = speed * 0.45
    p.initial_velocity_max = speed
    p.damping_min = 1.6
    p.damping_max = 2.6
    p.scale_amount_min = size * 0.7
    p.scale_amount_max = size * 1.5
    var grad := Gradient.new()
    grad.set_color(0, colour)
    grad.set_color(1, Color(colour.r, colour.g, colour.b, 0.0))
    p.color_ramp = grad
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE
    quad.material = _sprite_mat("fx_smoke.png", false)
    p.mesh = quad
    p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(p)
    p.emitting = true

static func _sparks(parent: Node, offset: Vector3, dir: Vector3, amount: int,
        colour: Color, speed: float, lifetime: float, size: float) -> void:
    var p := CPUParticles3D.new()
    p.position = offset
    p.amount = amount
    p.lifetime = lifetime
    p.one_shot = true
    p.explosiveness = 0.95
    p.direction = dir if dir.length() > 0.01 else Vector3.UP
    p.spread = 42.0
    p.gravity = Vector3(0, -9.5, 0)
    p.initial_velocity_min = speed * 0.5
    p.initial_velocity_max = speed
    p.scale_amount_min = size * 0.7
    p.scale_amount_max = size * 1.4
    var grad := Gradient.new()
    grad.set_color(0, Color(colour.r, colour.g, colour.b, 1.0))
    grad.set_color(1, Color(colour.r, colour.g, colour.b, 0.0))
    p.color_ramp = grad
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE
    quad.material = _sprite_mat("fx_soft.png", true)
    p.mesh = quad
    p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(p)
    p.emitting = true
