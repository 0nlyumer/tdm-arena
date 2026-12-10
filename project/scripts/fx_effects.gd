class_name FxEffects
extends Node3D
# Reusable combat FX (original procedural sprites, see tools_src/gen_textures.py).
# All entry points are static, spawn short-lived nodes under `parent`, and
# clean up after themselves. No-ops when headless (bot sims stay fast).
#
#   FxEffects.muzzle_flash(parent, muzzle_pos, shot_dir)
#   FxEffects.tracer(parent, from, to, team)
#   FxEffects.impact(parent, hit_pos, hit_normal, kind)  # see surface_kind
#   FxEffects.surface_kind(hit) -> "metal"|"wood"|"dirt"|"grass"|"glass"|
#                                  "concrete"|"player"   (v0.7.0)
#   FxEffects.blast(parent, pos)            # grenade explosion
#   FxEffects.shell_casing(parent, pos, dir)  # also auto from muzzle_flash
#   FxEffects.scope_glint(parent, pos)      # sniper lens glint; match.gd
#                                           # fires it live (v0.7.0 hook)
#
# Hooked from match.gd resolve_shot/_spawn_tracer/_update_scope_glints.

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
    _puff(root, dir * 0.6 + Vector3.UP * 0.5, 2, Color(0.72, 0.70, 0.66, 0.28),
        0.9, 0.7, 0.10)  # lingering smoke wisp
    shell_casing(parent, pos, dir)  # v0.6.0 brass eject, no hook needed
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
    # v0.6.0 outer glow tube around the core (reads as bloom at range)
    var glow_mi := MeshInstance3D.new()
    var glow_mesh := BoxMesh.new()
    glow_mesh.size = Vector3(0.085, 0.085, length)
    var glow_mat := StandardMaterial3D.new()
    glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    glow_mat.albedo_color = Color(colour.r, colour.g, colour.b, 0.16)
    glow_mesh.material = glow_mat
    glow_mi.mesh = glow_mesh
    glow_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(glow_mi)
    glow_mi.global_position = mi.global_position
    glow_mi.global_rotation = mi.global_rotation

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
    tw.tween_property(glow_mat, "albedo_color:a", 0.0, travel + 0.06)
    tw.chain().tween_callback(mi.queue_free)
    tw.tween_callback(glow_mi.queue_free)
    tw.tween_callback(head.queue_free)

# ---------------------------------------------------------------- surfaces
## v0.7.0: classify a raycast hit into an impact-FX surface kind.
## Map colliders are anonymous StaticBody3D boxes (map_builder.gd is not
## tagged), so classification reads, in order: explicit meta/name tags if
## a future map pass adds them, then the collider's box dimensions +
## hit position against the known Depot Yard prop/building sizes
## (containers 6.06x2.6x2.44, carriages 12x2.9x2.6 with a glass window
## band, crates ~cube, barrels 0.9x1.1, sandbags, jersey barriers,
## warehouse painted-metal walls 4.6 high with a clerestory glass band,
## hut/shed wood-plank walls, boundary block wall, ground zones).
static func surface_kind(hit: Dictionary) -> String:
    var pos: Vector3 = hit.get("position", Vector3.ZERO)
    var normal: Vector3 = hit.get("normal", Vector3.UP)
    var collider: Object = hit.get("collider", null)
    if collider == null:
        return _ground_kind(pos)
    if collider is CharacterBody3D:
        return "player"
    if collider is Node:
        var node := collider as Node
        if node.has_meta("surface_kind"):
            return String(node.get_meta("surface_kind"))
        var nm := node.name.to_lower()
        for kw in ["glass", "window"]:
            if kw in nm: return "glass"
        for kw in ["container", "barrel", "carriage", "train", "forklift",
                "generator", "tank", "jerrycan", "ammo"]:
            if kw in nm: return "metal"
        for kw in ["crate", "pallet", "wood", "bench", "sleeper"]:
            if kw in nm: return "wood"
        if "grass" in nm: return "grass"
        if "sandbag" in nm: return "dirt"
        for kw in ["barrier", "concrete", "block", "pillar"]:
            if kw in nm: return "concrete"
    var size := Vector3.ZERO
    var centre := pos
    if collider is Node3D:
        centre = (collider as Node3D).global_position
        for c in (collider as Node).get_children():
            if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
                size = ((c as CollisionShape3D).shape as BoxShape3D).size
                centre = (c as CollisionShape3D).global_position
                break
    if size == Vector3.ZERO:
        return _ground_kind(pos) if pos.y < 0.25 else "concrete"
    var lo := minf(size.x, size.z)
    var hi := maxf(size.x, size.z)
    # ground slabs / track beds (flat, wide, at floor level; roofs are
    # flat and wide too but sit high and are handled below)
    if size.y <= 0.20 and hi > 8.0 and centre.y < 0.4:
        return "dirt"  # carriage track bed (gravel)
    if size.y <= 0.65 and hi > 8.0 and centre.y < 0.4:
        return _ground_kind(pos)
    # train carriage: glass window band on the sides, metal elsewhere
    if size.x > 10.0 and size.y > 2.5 and size.y < 3.3 and size.z < 3.0:
        var rel_y := pos.y - centre.y
        if absf(normal.z) > 0.6 and rel_y > 0.10 and rel_y < 1.10:
            return "glass"
        return "metal"
    # backdrop buildings outside the boundary: window band -> glass
    if size.z > 10.0 and size.y > 5.0:
        return "glass" if absf(pos.y - (centre.y + size.y * 0.18)) < 0.85 \
            else "concrete"
    # shipping container body + door panel
    if size.x > 5.4 and size.x < 6.8 and size.y > 2.2 and size.z > 2.0:
        return "metal"
    if size.x < 0.16 and size.y > 2.1 and size.z > 2.0:
        return "metal"
    # warehouse clerestory glass band (decoration over the wall collider)
    if pos.y > 3.22 and pos.y < 4.28 and ((absf(pos.x) > 7.7 and absf(pos.x) < 8.5)
            or (absf(pos.z) > 6.7 and absf(pos.z) < 7.5)):
        return "glass"
    # metal roofs (warehouse / hut / shed)
    if size.y <= 0.42 and hi > 8.0 and centre.y > 2.4:
        return "metal"
    # boundary block wall (very long, thin)
    if hi > 20.0 and lo < 0.6:
        return "concrete"
    # walls: warehouse painted metal (4.6), hut/shed wood plank (3.2/2.8)
    if lo < 0.5 and size.y > 2.4:
        return "metal" if size.y > 4.0 else "wood"
    # warehouse corner pillars / floodlight pole
    if size.y > 4.0 and hi < 0.75:
        return "metal" if hi < 0.3 else "concrete"
    # pallet (flat wood slats)
    if size.y <= 0.55 and size.x > 1.2 and size.x < 1.8 and size.z > 0.9:
        return "wood"
    # LMG plinth / concrete slabs
    if size.y <= 0.5 and hi > 2.6:
        return "concrete"
    # sandbag walls (long, low, canvas -> dirt puff)
    if size.y > 0.85 and size.y < 1.3 and lo > 0.45 and lo < 0.85 and hi > 1.8:
        return "dirt"
    # jersey barriers + concrete cover blocks
    if size.y <= 1.2 and hi > 1.9 and hi < 4.4 and lo > 0.25 and lo < 0.7:
        return "concrete"
    # hut bench / rack furniture
    if absf(pos.x) > 26.0 and pos.y < 1.3 and size.y <= 1.1:
        return "wood"
    # barrels (taller than wide, ~0.9 footprint) incl. PBR barrel props
    if size.y > 0.75 and size.y < 1.35 and lo > 0.45 and lo < 1.05 \
            and size.y > lo * 1.12:
        return "metal"
    # crates (near-cube) incl. military/wooden crate props
    if size.y < 1.9 and hi < 1.9 and hi / maxf(lo, 0.01) < 1.45 \
            and size.y / maxf(lo, 0.01) < 1.45:
        return "wood"
    # remaining substantial props (forklift, generator, tanks, tyres)
    if size.y > 0.55:
        return "metal"
    return _ground_kind(pos)

static func _ground_kind(pos: Vector3) -> String:
    # Depot Yard ground zones: asphalt lanes + warehouse/hut floors are
    # concrete, wall-edge strips grow grass, the open yard is dirt.
    if absf(pos.z) > 20.3 or absf(pos.x) > 35.4:
        return "grass"
    if absf(pos.x) < 8.4 and absf(pos.z) < 7.4:
        return "concrete"  # warehouse floor
    if absf(pos.x) > 26.0 and absf(pos.z) < 6.9:
        return "concrete"  # spawn hut floor
    for lane_z in [0.0, -14.0, 14.0]:
        if absf(pos.z - lane_z) < 2.4:
            return "concrete"  # asphalt lane
    return "dirt"

# ---------------------------------------------------------------- impact
static func impact(parent: Node, pos: Vector3, normal := Vector3.UP, kind := "concrete") -> void:
    if _headless() or parent == null:
        return
    var n := normal.normalized() if normal.length() > 0.01 else Vector3.UP
    var root := Node3D.new()
    root.position = pos + n * 0.03
    parent.add_child(root)
    match kind:
        "player":  # mild hit puff (kept tasteful, PUBG-like)
            _puff(root, n, 5, Color(0.58, 0.12, 0.10, 0.55), 1.3, 0.30, 0.13)
            _sparks(root, Vector3.ZERO, n, 3, Color(0.70, 0.18, 0.14), 1.7, 0.24, 0.04)
        "metal":
            _sparks(root, Vector3.ZERO, n, 13, Color(1.0, 0.74, 0.32), 4.6, 0.40, 0.022)
            _puff(root, n, 4, Color(0.55, 0.53, 0.50, 0.36), 1.1, 0.42, 0.11)
        "wood":
            _puff(root, n, 8, Color(0.62, 0.48, 0.30, 0.65), 1.7, 0.45, 0.12)
            _sparks(root, Vector3.ZERO, n, 7, Color(0.82, 0.64, 0.38), 2.6, 0.42, 0.035)
        "dirt", "sand":
            _puff(root, n + Vector3.UP * 0.6, 10, Color(0.58, 0.48, 0.34, 0.70), 2.1, 0.65, 0.16)
            _sparks(root, Vector3.ZERO, n + Vector3.UP, 6, Color(0.66, 0.55, 0.38), 2.8, 0.45, 0.04)
        "grass":
            _puff(root, n + Vector3.UP * 0.5, 7, Color(0.42, 0.52, 0.30, 0.60), 1.6, 0.5, 0.12)
            _sparks(root, Vector3.ZERO, n + Vector3.UP, 6, Color(0.50, 0.62, 0.34), 2.4, 0.4, 0.03)
        "glass":
            _sparks(root, Vector3.ZERO, n, 12, Color(0.85, 0.93, 1.0), 3.4, 0.45, 0.025)
            _puff(root, n, 3, Color(0.80, 0.88, 0.95, 0.30), 0.9, 0.35, 0.09)
        _:  # concrete / ground / default dust (ground hits read browner)
            var ground := pos.y < 0.18
            _puff(root, n, 9, Color(0.64, 0.56, 0.44, 0.62) if ground \
                else Color(0.72, 0.68, 0.60, 0.60), 1.9, 0.55, 0.15)
            _sparks(root, Vector3.ZERO, n, 5, Color(0.95, 0.80, 0.55), 2.8, 0.32, 0.028)
    _free_after(parent, root, 1.1)
    if kind != "player":
        _bullet_hole(parent, pos, n)

static var _holes: Array = []
static var _hole_quad: QuadMesh
static func _bullet_hole(parent: Node, pos: Vector3, n: Vector3) -> void:
    # Decal node needs Forward+/Mobile; in Compatibility use a dark quad
    # hugging the surface (capped pool, fades by removal).
    # v0.9.0: shared mesh/material, out of shadow pass, range-culled,
    # cap 90->48 (each hole is a draw call in a firefight).
    if _hole_quad == null:
        _hole_quad = QuadMesh.new()
        _hole_quad.size = Vector2(0.14, 0.14)
        var m := StandardMaterial3D.new()
        m.albedo_color = Color(0.05, 0.045, 0.04, 0.85)
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        m.no_depth_test = false
        _hole_quad.material = m
    var mi := MeshInstance3D.new()
    mi.mesh = _hole_quad
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.visibility_range_end = 35.0
    parent.add_child(mi)
    mi.global_position = pos + n * 0.015
    if absf(n.dot(Vector3.UP)) < 0.98:
        mi.look_at(pos + n, Vector3.UP)
    else:
        mi.rotation_degrees.x = -90.0 if n.y > 0.0 else 90.0
    mi.rotate_object_local(Vector3.FORWARD, randf() * TAU)
    _holes.append(mi)
    if _holes.size() > 48:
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
    _puff(root, Vector3.UP, 8, Color(0.30, 0.29, 0.27, 0.55), 1.6, 1.5, 0.70)
    _sparks(root, Vector3.ZERO, Vector3.UP, 26, Color(1.0, 0.70, 0.32), 7.0, 0.65, 0.05)
    _scorch(parent, pos, radius)
    # expanding dust shockwave ring hugging the ground
    var ring := MeshInstance3D.new()
    var rq := QuadMesh.new()
    rq.size = Vector2.ONE
    rq.orientation = PlaneMesh.FACE_Y
    rq.material = _sprite_mat("fx_soft.png", false)
    ring.mesh = rq
    ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(ring)
    ring.global_position = Vector3(pos.x, maxf(pos.y - 0.35, 0.06), pos.z)
    ring.scale = Vector3.ONE * radius * 0.8
    var rtw := ring.create_tween()
    rtw.set_parallel(true)
    rtw.tween_property(ring, "scale", Vector3.ONE * radius * 2.6, 0.45) \
        .set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    rtw.chain().tween_callback(ring.queue_free)
    var tw := root.create_tween()
    tw.set_parallel(true)
    tw.tween_property(light, "light_energy", 0.0, 0.32)
    tw.tween_property(flash, "scale", Vector3.ONE * 1.5, 0.18)
    _free_after(parent, root, 1.6)

# ---------------------------------------------------------------- casing
static var _casings: Array = []
static var _brass_mat: StandardMaterial3D
static func shell_casing(parent: Node, pos: Vector3, dir: Vector3) -> void:
    if _headless() or parent == null:
        return
    if _brass_mat == null:
        _brass_mat = StandardMaterial3D.new()
        _brass_mat.albedo_color = Color(0.85, 0.64, 0.28)
        _brass_mat.metallic = 0.9
        _brass_mat.roughness = 0.32
    var flat := Vector3(dir.x, 0, dir.z)
    var right := flat.cross(Vector3.UP).normalized() if flat.length() > 0.01 \
        else Vector3.RIGHT
    var mi := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.011
    cyl.bottom_radius = 0.013
    cyl.height = 0.045
    cyl.radial_segments = 8
    cyl.material = _brass_mat
    mi.mesh = cyl
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(mi)
    var start := pos - dir.normalized() * 0.25 + right * 0.06
    mi.global_position = start
    var land := start + right * randf_range(0.55, 0.95) \
        + Vector3(0, 0, 0) - flat.normalized() * randf_range(0.05, 0.3)
    land.y = 0.035
    var apex := start.lerp(land, 0.45) + Vector3(0, randf_range(0.22, 0.34), 0)
    var tw := mi.create_tween()
    tw.set_parallel(true)
    tw.tween_property(mi, "global_position", apex, 0.16) \
        .set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tw.chain().tween_property(mi, "global_position", land, 0.30) \
        .set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    tw.tween_property(mi, "global_position",
        land + right * 0.12 + Vector3(0, 0.05, 0), 0.10)
    tw.tween_property(mi, "global_position:y", 0.03, 0.10)
    tw.tween_interval(1.6)
    tw.tween_callback(mi.queue_free)
    var spin := mi.create_tween()
    spin.tween_property(mi, "rotation", Vector3(randf() * 9.0, randf() * 9.0, 0), 0.55)
    _casings.append(mi)
    if _casings.size() > 28:
        var old = _casings.pop_front()
        if is_instance_valid(old):
            old.queue_free()

# ---------------------------------------------------------------- glint
static func scope_glint(parent: Node, pos: Vector3, seconds := 1.4) -> void:
    if _headless() or parent == null:
        return
    var root := Node3D.new()
    root.position = pos
    parent.add_child(root)
    for spec in [[0.55, "fx_flash.png"], [0.30, "fx_soft.png"]]:
        var mi := MeshInstance3D.new()
        var quad := QuadMesh.new()
        quad.size = Vector2.ONE * float(spec[0])
        quad.material = _sprite_mat(String(spec[1]), true)
        mi.mesh = quad
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        root.add_child(mi)
    var tw := root.create_tween()
    tw.set_parallel(true)
    tw.tween_property(root, "scale", Vector3.ONE * 1.5, seconds * 0.4) \
        .set_trans(Tween.TRANS_SINE)
    tw.chain().tween_property(root, "scale", Vector3.ONE * 0.25, seconds * 0.6)
    tw.tween_callback(root.queue_free)

static var _scorches: Array = []
static func _scorch(parent: Node, pos: Vector3, radius: float) -> void:
    # Blast scorch mark on the ground (quad decal, capped pool, long fade).
    var mi := MeshInstance3D.new()
    var quad := QuadMesh.new()
    var d := radius * randf_range(1.5, 1.9)
    quad.size = Vector2(d, d)
    quad.orientation = PlaneMesh.FACE_Y
    var m := StandardMaterial3D.new()
    m.albedo_texture = _tex("scorch.png")
    m.albedo_color = Color(1, 1, 1, 0.92)
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.roughness = 1.0
    quad.material = m
    mi.mesh = quad
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(mi)
    mi.global_position = Vector3(pos.x, maxf(pos.y - 0.38, 0.045), pos.z)
    mi.rotation.y = randf() * TAU
    _scorches.append(mi)
    if _scorches.size() > 24:
        var old = _scorches.pop_front()
        if is_instance_valid(old):
            old.queue_free()
    var tw := mi.create_tween()
    tw.tween_interval(22.0)
    tw.tween_property(m, "albedo_color:a", 0.0, 4.0)
    tw.tween_callback(mi.queue_free)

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
