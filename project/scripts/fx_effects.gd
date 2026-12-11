class_name FxEffects
extends Node3D
# Reusable combat FX (original procedural sprites, see tools_src/gen_textures.py).
# All entry points are static and no-op when headless (bot sims stay fast).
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
#   FxEffects.prewarm(parent)               # v2.3.0 hang fix, see below
#
# Hooked from match.gd resolve_shot/_spawn_tracer/_update_scope_glints.
#
# v2.3.0 PHONE-HANG FIX — everything is pooled. The old code allocated
# per shot: muzzle root + 2 quads + OmniLight3D + 2 CPUParticles3D +
# casing (new CylinderMesh), tracer 3 meshes + 2 new materials, impact
# root + 2 particles, blast omni + ring + scorch material. With 8 bots
# firing that is constant node/resource churn, a changing omni-light
# list (every lit shader re-evaluates its light set) and first-use
# shader-variant compiles mid-firefight on the phone GPU.
#
# Now: fixed pools built once under a single "FxPool" host node (this
# class instance) beneath the first FX parent (the match node). A shot
# only flips pooled nodes visible, sets transforms/colours and restarts
# pooled particles — zero node/mesh/material/gradient allocation, zero
# tweens. Animation is driven by the host's _process (off when idle).
# When a pool is exhausted the oldest active entry is stolen/restarted.
#
# Muzzle omni lights: max 2 simultaneous, nearest-to-camera wins, and
# NONE on Smooth/Balanced (tier read the same way environment_setup.gd
# does — effective tier incl. its slow-frame watchdog cap). The blast
# omni is a single pooled light (all tiers, grenades are rare).
#
# PREWARM HOOK (one line, coordinator/match owner): call
#     FxEffects.prewarm(self)
# once during match loading/countdown, after the camera exists and
# while the loading overlay still covers the screen. It builds the
# pools and renders every FX material variant (additive/alpha sprites,
# both tracer teams, brass, hole, scorch, particles, omni-lit) tiny
# in front of the camera for 3 frames, so no shader compiles on the
# first firefight. Without the hook the pools still build on the first
# shot — pooling alone removes the churn; prewarm removes the compile.

const TIERS := ["Smooth", "Balanced", "HD", "HDR", "Ultra HD"]
const MUZZLE_POOL := 10
const MUZZLE_LIGHTS := 2
const TRACER_POOL := 20
const SPARK_POOL := 32
const PUFF_POOL := 32
const CASING_POOL := 28
const HOLE_POOL := 48
const SCORCH_POOL := 24
const BLAST_POOL := 3
const GLINT_POOL := 4
const SPARK_MAX := 26  # blast spark count (pool entry max)
const PUFF_MAX := 16   # blast puff count

static var _tex_cache := {}
static var _mat_cache := {}
static var _grad_puff := {}   # Color -> Gradient (colour -> transparent)
static var _grad_spark := {}  # Color -> Gradient (opaque -> transparent)
static var _unit_quad: QuadMesh        # 1x1, material per-instance override
static var _unit_quad_y: QuadMesh      # 1x1 FACE_Y (ring/scorch)
static var _unit_box: BoxMesh          # 1x1x1, scaled per tracer
static var _spark_quad: QuadMesh       # unit quad, additive soft material
static var _puff_quad: QuadMesh        # unit quad, alpha smoke material
static var _casing_mesh: CylinderMesh
static var _brass_mat: StandardMaterial3D
static var _hole_mat: StandardMaterial3D
static var _scorch_tex: Texture2D

static var _host: FxEffects = null
static var _muzzles: Array = []
static var _muzzle_lights: Array = []
static var _tracers: Array = []
static var _sparks_pool: Array = []
static var _puffs_pool: Array = []
static var _casings_pool: Array = []
static var _holes_pool: Array = []
static var _scorches_pool: Array = []
static var _blasts: Array = []
static var _glints: Array = []
static var _blast_light: Dictionary = {}
static var _pool_nodes := 0  # nodes created at pool build (diagnostics)
static var _tier_cache := 1
static var _tier_cache_ms := -10000
var _prewarm_frames := 0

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

static func _gradient(colour: Color, spark: bool) -> Gradient:
    var cache := _grad_spark if spark else _grad_puff
    if cache.has(colour):
        return cache[colour]
    var g := Gradient.new()
    if spark:
        g.set_color(0, Color(colour.r, colour.g, colour.b, 1.0))
    else:
        g.set_color(0, colour)
    g.set_color(1, Color(colour.r, colour.g, colour.b, 0.0))
    cache[colour] = g
    return g

# ------------------------------------------------------------ pool build
## Ensure the pool host exists under `parent`. Returns false when FX
## must no-op (headless / parent not in tree yet).
static func _ensure_pool(parent: Node) -> bool:
    if _headless() or parent == null or not parent.is_inside_tree():
        return false
    if is_instance_valid(_host) and _host.get_parent() == parent:
        return true
    if is_instance_valid(_host):
        _host.queue_free()  # parent changed (new match/scene): rebuild
    _host = null
    _muzzles.clear(); _muzzle_lights.clear(); _tracers.clear()
    _sparks_pool.clear(); _puffs_pool.clear(); _casings_pool.clear()
    _holes_pool.clear(); _scorches_pool.clear(); _blasts.clear()
    _glints.clear(); _blast_light = {}
    _pool_nodes = 0
    _shared_resources()
    var host := FxEffects.new()
    host.name = "FxPool"
    parent.add_child(host)
    _host = host
    host.set_process(false)
    _build_pools(host)
    return true

static func _shared_resources() -> void:
    if _unit_quad == null:
        _unit_quad = QuadMesh.new()
        _unit_quad.size = Vector2.ONE
    if _unit_quad_y == null:
        _unit_quad_y = QuadMesh.new()
        _unit_quad_y.size = Vector2.ONE
        _unit_quad_y.orientation = PlaneMesh.FACE_Y
    if _unit_box == null:
        _unit_box = BoxMesh.new()
        _unit_box.size = Vector3.ONE
    if _brass_mat == null:
        _brass_mat = StandardMaterial3D.new()
        _brass_mat.albedo_color = Color(0.85, 0.64, 0.28)
        _brass_mat.metallic = 0.9
        _brass_mat.roughness = 0.32
    if _casing_mesh == null:
        _casing_mesh = CylinderMesh.new()
        _casing_mesh.top_radius = 0.011
        _casing_mesh.bottom_radius = 0.013
        _casing_mesh.height = 0.045
        _casing_mesh.radial_segments = 8
        _casing_mesh.material = _brass_mat
    if _hole_mat == null:
        _hole_mat = StandardMaterial3D.new()
        _hole_mat.albedo_color = Color(0.05, 0.045, 0.04, 0.85)
        _hole_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        _hole_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        _hole_mat.no_depth_test = false
    if _scorch_tex == null:
        _scorch_tex = _tex("scorch.png")
    # Warm the sprite-material cache so prewarm/first shot reuses them.
    _sprite_mat("fx_flash.png", true)
    _sprite_mat("fx_soft.png", true)
    _sprite_mat("fx_soft.png", false)
    _sprite_mat("fx_smoke.png", false)
    if _spark_quad == null:
        _spark_quad = QuadMesh.new()
        _spark_quad.size = Vector2.ONE
        _spark_quad.material = _sprite_mat("fx_soft.png", true)
    if _puff_quad == null:
        _puff_quad = QuadMesh.new()
        _puff_quad.size = Vector2.ONE
        _puff_quad.material = _sprite_mat("fx_smoke.png", false)

static func _mi(host: Node, mesh: Mesh, mat: Material = null) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    if mat != null:
        mi.material_override = mat
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.visible = false
    host.add_child(mi)
    _pool_nodes += 1
    return mi

static func _entry(node: Node) -> Dictionary:
    return {"node": node, "active": false, "t": 0.0, "life": 0.0}

static func _build_pools(host: Node) -> void:
    var flash_mat := _sprite_mat("fx_flash.png", true)
    var soft_add := _sprite_mat("fx_soft.png", true)
    var soft_alpha := _sprite_mat("fx_soft.png", false)
    for i in range(MUZZLE_POOL):
        var root := Node3D.new()
        root.visible = false
        host.add_child(root)
        _pool_nodes += 1
        var flash := _mi(root, _unit_quad, flash_mat)
        flash.position = Vector3(0, 0, -0.12)
        var glow := _mi(root, _unit_quad, soft_add)
        var e := _entry(root)
        e["flash"] = flash
        e["glow"] = glow
        _muzzles.append(e)
    for i in range(MUZZLE_LIGHTS):
        var light := OmniLight3D.new()
        light.light_color = Color(1.0, 0.72, 0.38)
        light.omni_range = 6.5
        light.omni_attenuation = 1.6
        light.shadow_enabled = false
        light.visible = false
        host.add_child(light)
        _pool_nodes += 1
        var e := _entry(light)
        e["energy"] = 0.0
        e["pos"] = Vector3.ZERO
        _muzzle_lights.append(e)
    for i in range(TRACER_POOL):
        # Per-entry materials (created once) so alpha can fade without
        # touching a shared material; colour set per shot (uniform only).
        var core_mat := StandardMaterial3D.new()
        core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        core_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        var glow_mat := core_mat.duplicate() as StandardMaterial3D
        var e := _entry(_mi(host, _unit_box, core_mat))
        e["glow"] = _mi(host, _unit_box, glow_mat)
        e["head"] = _mi(host, _unit_quad, soft_add)
        (e["head"] as MeshInstance3D).scale = Vector3(0.16, 0.16, 1.0)
        e["core_mat"] = core_mat
        e["glow_mat"] = glow_mat
        e["from"] = Vector3.ZERO
        e["to"] = Vector3.ZERO
        e["travel"] = 0.0
        e["colour"] = Color.WHITE
        _tracers.append(e)
    for i in range(SPARK_POOL):
        _sparks_pool.append(_particle_entry(host, true))
    for i in range(PUFF_POOL):
        _puffs_pool.append(_particle_entry(host, false))
    for i in range(CASING_POOL):
        var e := _entry(_mi(host, _casing_mesh))
        e["start"] = Vector3.ZERO; e["apex"] = Vector3.ZERO
        e["land"] = Vector3.ZERO; e["right"] = Vector3.RIGHT
        e["spin"] = Vector3.ZERO
        _casings_pool.append(e)
    for i in range(HOLE_POOL):
        var mi := _mi(host, _unit_quad, _hole_mat)
        mi.scale = Vector3(0.14, 0.14, 1.0)
        mi.visibility_range_end = 35.0
        _holes_pool.append(_entry(mi))
    for i in range(SCORCH_POOL):
        var m := StandardMaterial3D.new()
        m.albedo_texture = _scorch_tex
        m.albedo_color = Color(1, 1, 1, 0.92)
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        m.roughness = 1.0
        var e := _entry(_mi(host, _unit_quad_y, m))
        e["mat"] = m
        _scorches_pool.append(e)
    for i in range(BLAST_POOL):
        var root := Node3D.new()
        root.visible = false
        host.add_child(root)
        _pool_nodes += 1
        var e := _entry(root)
        e["flash"] = _mi(root, _unit_quad, flash_mat)
        e["ring"] = _mi(host, _unit_quad_y, soft_alpha)
        e["radius"] = 3.2
        _blasts.append(e)
    var bl := OmniLight3D.new()
    bl.light_color = Color(1.0, 0.62, 0.30)
    bl.shadow_enabled = false
    bl.visible = false
    host.add_child(bl)
    _pool_nodes += 1
    _blast_light = _entry(bl)
    _blast_light["energy"] = 5.0
    for i in range(GLINT_POOL):
        var root := Node3D.new()
        root.visible = false
        host.add_child(root)
        _pool_nodes += 1
        var a := _mi(root, _unit_quad, flash_mat)
        a.scale = Vector3(0.55, 0.55, 1.0)
        var b := _mi(root, _unit_quad, soft_add)
        b.scale = Vector3(0.30, 0.30, 1.0)
        var e := _entry(root)
        e["scale_f"] = 1.0
        _glints.append(e)

static func _particle_entry(host: Node, spark: bool) -> Dictionary:
    var p := CPUParticles3D.new()
    p.amount = SPARK_MAX if spark else PUFF_MAX
    p.one_shot = true
    p.explosiveness = 0.95 if spark else 0.92
    if not spark:
        p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
        p.emission_sphere_radius = 0.05
        p.damping_min = 1.6
        p.damping_max = 2.6
    p.spread = 42.0 if spark else 58.0
    p.gravity = Vector3(0, -9.5, 0) if spark else Vector3(0, -0.9, 0)
    p.mesh = _spark_quad if spark else _puff_quad
    p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    p.emitting = false
    p.visible = false
    host.add_child(p)
    _pool_nodes += 1
    var e := _entry(p)
    e["grad"] = null
    return e

## First inactive entry, else steal the oldest active one.
static func _borrow(pool: Array) -> Dictionary:
    var oldest: Dictionary = pool[0]
    for e in pool:
        if not e["active"]:
            return e
        if float(e["t"]) > float(oldest["t"]):
            oldest = e
    return oldest

static func _activate(e: Dictionary, life: float) -> void:
    e["active"] = true
    e["t"] = 0.0
    e["life"] = life
    (e["node"] as Node3D).visible = true
    _host.set_process(true)

static func _deactivate(e: Dictionary) -> void:
    e["active"] = false
    var n := e["node"] as Node3D
    n.visible = false
    if n is CPUParticles3D:
        (n as CPUParticles3D).emitting = false

## Diagnostics for tests/coordinator: pool sizes + live counts.
static func pool_stats() -> Dictionary:
    var s := {"pool_nodes": _pool_nodes, "host_valid": is_instance_valid(_host)}
    var pools := {"muzzles": _muzzles, "muzzle_lights": _muzzle_lights,
        "tracers": _tracers, "sparks": _sparks_pool, "puffs": _puffs_pool,
        "casings": _casings_pool, "holes": _holes_pool,
        "scorches": _scorches_pool, "blasts": _blasts, "glints": _glints}
    for k in pools:
        var live := 0
        for e in pools[k]:
            if e["active"]:
                live += 1
        s[k] = live
        s[k + "_pool"] = (pools[k] as Array).size()
    s["blast_light"] = 1 if _blast_light.get("active", false) else 0
    return s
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


# ------------------------------------------------------------ tier/camera
## Effective graphics tier index, read the same way environment_setup.gd
## does: its applied tier (user setting capped by the slow-frame
## watchdog) when present, else GS settings. Cached 0.5 s.
static func _tier_index(parent: Node) -> int:
    var now := Time.get_ticks_msec()
    if now - _tier_cache_ms < 500:
        return _tier_cache
    _tier_cache_ms = now
    var tree := parent.get_tree()
    if tree != null:
        for n in tree.get_nodes_in_group("environment_setup"):
            _tier_cache = clampi(int(n.get("_applied_ti")), 0, TIERS.size() - 1)
            return _tier_cache
        var gs := tree.root.get_node_or_null("GS")
        if gs != null and gs.get("settings") is Dictionary:
            var tier := String((gs.settings as Dictionary).get("graphics_tier", "HD"))
            _tier_cache = maxi(0, TIERS.find(tier))
            return _tier_cache
    _tier_cache = 1  # Balanced: safe default, no muzzle omni
    return _tier_cache

static func _camera_pos(parent: Node) -> Vector3:
    var vp := parent.get_viewport()
    if vp != null:
        var cam := vp.get_camera_3d()
        if cam != null:
            return cam.global_position
    return Vector3(0, -9999, 0)  # no camera: distances all huge/equal

static func _basis_looking(dir: Vector3) -> Basis:
    var d := dir.normalized()
    var up := Vector3.UP if absf(d.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
    return Basis.looking_at(d, up)

# ---------------------------------------------------------------- muzzle
static func muzzle_flash(parent: Node, pos: Vector3, dir: Vector3, scale_f := 1.0) -> void:
    if not _ensure_pool(parent):
        return
    var e := _borrow(_muzzles)
    var root := e["node"] as Node3D
    var basis := _basis_looking(dir) if dir.length() > 0.01 else Basis.IDENTITY
    root.global_transform = Transform3D(basis, pos)
    var s := randf_range(0.42, 0.58) * scale_f
    var flash := e["flash"] as MeshInstance3D
    flash.visible = true
    flash.scale = Vector3(s, s, 1.0)
    flash.rotation = Vector3(0, 0, randf() * TAU)
    var glow := e["glow"] as MeshInstance3D
    glow.visible = true
    glow.scale = Vector3(s * 2.4, s * 2.4, 1.0)
    _activate(e, 0.07)
    # Omni light: HD+ only, max 2, nearest-to-camera wins. On
    # Smooth/Balanced the additive quads carry the flash alone.
    if _tier_index(parent) >= 2:
        _muzzle_light(parent, pos, scale_f)
    # Sparks/smoke were children of the 0.07 s root before pooling, so
    # cap their visible life at 0.07 s to keep the same look.
    _particles(true, pos, dir, 3, Color(1.0, 0.75, 0.35), 3.2, 0.16, 0.035, 0.07)
    _particles(false, pos, dir * 0.6 + Vector3.UP * 0.5, 2,
        Color(0.72, 0.70, 0.66, 0.28), 0.9, 0.7, 0.10, 0.07)
    shell_casing(parent, pos, dir)  # v0.6.0 brass eject, no hook needed

static func _muzzle_light(parent: Node, pos: Vector3, scale_f: float) -> void:
    var cam := _camera_pos(parent)
    var dist := cam.distance_squared_to(pos)
    var slot: Dictionary = {}
    var farthest: Dictionary = {}
    var far_dist := -1.0
    for e in _muzzle_lights:
        if not e["active"]:
            slot = e
            break
        var d := cam.distance_squared_to(e["pos"])
        if d > far_dist:
            far_dist = d
            farthest = e
    if slot.is_empty():
        if dist >= far_dist:
            return  # both busy with nearer flashes: skip this light
        slot = farthest  # steal from the farther flash
    var light := slot["node"] as OmniLight3D
    light.global_position = pos
    slot["pos"] = pos
    slot["energy"] = 2.4 * scale_f
    light.light_energy = slot["energy"]
    _activate(slot, 0.07)

# ---------------------------------------------------------------- tracer
static func tracer(parent: Node, from: Vector3, to: Vector3, team := 0) -> void:
    if not _ensure_pool(parent):
        return
    var dist := from.distance_to(to)
    if dist < 0.5:
        return
    # Start a little ahead of the eye so it reads as leaving the muzzle.
    var start := from.lerp(to, clampf(0.7 / dist, 0.0, 0.4))
    var length := start.distance_to(to)
    var colour := Color(1.0, 0.82, 0.38) if team == 0 else Color(1.0, 0.46, 0.30)
    var e := _borrow(_tracers)
    var basis := _basis_looking(to - start)
    var mid := start.lerp(to, 0.5)
    var core := e["node"] as MeshInstance3D
    core.global_transform = Transform3D(
        basis.scaled(Vector3(0.022, 0.022, length)), mid)
    var glow := e["glow"] as MeshInstance3D
    glow.visible = true
    glow.global_transform = Transform3D(
        basis.scaled(Vector3(0.085, 0.085, length)), mid)
    var head := e["head"] as MeshInstance3D
    head.visible = true
    head.global_position = start
    (e["core_mat"] as StandardMaterial3D).albedo_color = \
        Color(colour.r, colour.g, colour.b, 0.85)
    (e["glow_mat"] as StandardMaterial3D).albedo_color = \
        Color(colour.r, colour.g, colour.b, 0.16)
    e["from"] = start
    e["to"] = to
    e["colour"] = colour
    e["travel"] = clampf(length / 260.0, 0.03, 0.22)
    _activate(e, float(e["travel"]) + 0.06)

# ------------------------------------------------------------- particles
## Borrow a pooled CPUParticles3D. `cap` truncates visible life (muzzle
## parity); the particle lifetime/fade curve itself is unchanged.
static func _particles(spark: bool, pos: Vector3, dir: Vector3, amount: int,
        colour: Color, speed: float, lifetime: float, size: float,
        cap := 999.0) -> void:
    var e := _borrow(_sparks_pool if spark else _puffs_pool)
    var p := e["node"] as CPUParticles3D
    p.global_transform = Transform3D(Basis.IDENTITY, pos)
    # CPUParticles3D has no amount_ratio (GPU only): set amount only
    # when it differs from this entry's last use.
    if int(e.get("amount", -1)) != amount:
        e["amount"] = amount
        p.amount = amount
    p.lifetime = lifetime
    p.direction = dir
    p.initial_velocity_min = speed * 0.5 if spark else speed * 0.45
    p.initial_velocity_max = speed
    p.scale_amount_min = size * 0.7
    p.scale_amount_max = size * (1.4 if spark else 1.5)
    var grad := _gradient(colour, spark)
    if e["grad"] != grad:
        e["grad"] = grad
        p.color_ramp = grad
    _activate(e, minf(lifetime, cap) + 0.03)
    p.restart()

# ---------------------------------------------------------------- impact
static func impact(parent: Node, pos: Vector3, normal := Vector3.UP, kind := "concrete") -> void:
    if not _ensure_pool(parent):
        return
    var n := normal.normalized() if normal.length() > 0.01 else Vector3.UP
    var at := pos + n * 0.03
    match kind:
        "player":  # mild hit puff (kept tasteful, PUBG-like)
            _particles(false, at, n, 5, Color(0.58, 0.12, 0.10, 0.55), 1.3, 0.30, 0.13)
            _particles(true, at, n, 3, Color(0.70, 0.18, 0.14), 1.7, 0.24, 0.04)
        "metal":
            _particles(true, at, n, 13, Color(1.0, 0.74, 0.32), 4.6, 0.40, 0.022)
            _particles(false, at, n, 4, Color(0.55, 0.53, 0.50, 0.36), 1.1, 0.42, 0.11)
        "wood":
            _particles(false, at, n, 8, Color(0.62, 0.48, 0.30, 0.65), 1.7, 0.45, 0.12)
            _particles(true, at, n, 7, Color(0.82, 0.64, 0.38), 2.6, 0.42, 0.035)
        "dirt", "sand":
            _particles(false, at, n + Vector3.UP * 0.6, 10,
                Color(0.58, 0.48, 0.34, 0.70), 2.1, 0.65, 0.16)
            _particles(true, at, n + Vector3.UP, 6, Color(0.66, 0.55, 0.38), 2.8, 0.45, 0.04)
        "grass":
            _particles(false, at, n + Vector3.UP * 0.5, 7,
                Color(0.42, 0.52, 0.30, 0.60), 1.6, 0.5, 0.12)
            _particles(true, at, n + Vector3.UP, 6, Color(0.50, 0.62, 0.34), 2.4, 0.4, 0.03)
        "glass":
            _particles(true, at, n, 12, Color(0.85, 0.93, 1.0), 3.4, 0.45, 0.025)
            _particles(false, at, n, 3, Color(0.80, 0.88, 0.95, 0.30), 0.9, 0.35, 0.09)
        _:  # concrete / ground / default dust (ground hits read browner)
            var ground := pos.y < 0.18
            _particles(false, at, n, 9, Color(0.64, 0.56, 0.44, 0.62) if ground \
                else Color(0.72, 0.68, 0.60, 0.60), 1.9, 0.55, 0.15)
            _particles(true, at, n, 5, Color(0.95, 0.80, 0.55), 2.8, 0.32, 0.028)
    if kind != "player":
        _bullet_hole(pos, n)

static func _bullet_hole(pos: Vector3, n: Vector3) -> void:
    # Decal node needs Forward+/Mobile; in Compatibility use a dark quad
    # hugging the surface. Pooled (cap 48, each hole is a draw call).
    # Front face (+Z) along the surface normal so it faces the shooter.
    var e := _borrow(_holes_pool)
    var mi := e["node"] as MeshInstance3D
    var basis := Basis(n, randf() * TAU) * _basis_looking(-n)
    mi.global_transform = Transform3D(
        basis.scaled(Vector3(0.14, 0.14, 1.0)), pos + n * 0.015)
    _activate(e, 25.0)

# ---------------------------------------------------------------- blast
static func blast(parent: Node, pos: Vector3, radius := 3.2) -> void:
    if not _ensure_pool(parent):
        return
    var e := _borrow(_blasts)
    var root := e["node"] as Node3D
    root.global_transform = Transform3D(Basis.IDENTITY, pos)
    e["radius"] = radius
    var flash := e["flash"] as MeshInstance3D
    flash.visible = true
    flash.scale = Vector3(radius * 1.7, radius * 1.7, 1.0)
    # expanding dust shockwave ring hugging the ground
    var ring := e["ring"] as MeshInstance3D
    ring.visible = true
    ring.global_position = Vector3(pos.x, maxf(pos.y - 0.35, 0.06), pos.z)
    ring.scale = Vector3.ONE * radius * 0.8
    _activate(e, 1.6)
    # Single pooled blast omni (stolen/restarted if a second grenade
    # goes off within 0.32 s — the newer blast wins the light).
    var light := _blast_light["node"] as OmniLight3D
    light.global_position = pos
    light.omni_range = radius * 4.5
    light.light_energy = 5.0
    _blast_light["energy"] = 5.0
    _activate(_blast_light, 0.32)
    _particles(false, pos, Vector3.UP, 16, Color(0.45, 0.42, 0.38, 0.70), 3.4, 0.95, 0.55)
    _particles(false, pos, Vector3.UP, 8, Color(0.30, 0.29, 0.27, 0.55), 1.6, 1.5, 0.70)
    _particles(true, pos, Vector3.UP, 26, Color(1.0, 0.70, 0.32), 7.0, 0.65, 0.05)
    _scorch(pos, radius)

static func _scorch(pos: Vector3, radius: float) -> void:
    # Blast scorch mark on the ground (quad decal, pooled, long fade).
    var e := _borrow(_scorches_pool)
    var mi := e["node"] as MeshInstance3D
    var d := radius * randf_range(1.5, 1.9)
    mi.global_position = Vector3(pos.x, maxf(pos.y - 0.38, 0.045), pos.z)
    mi.rotation = Vector3(0, randf() * TAU, 0)
    mi.scale = Vector3(d, 1.0, d)
    (e["mat"] as StandardMaterial3D).albedo_color = Color(1, 1, 1, 0.92)
    _activate(e, 26.0)  # 22 s hold + 4 s fade, as before

# ---------------------------------------------------------------- casing
static func shell_casing(parent: Node, pos: Vector3, dir: Vector3) -> void:
    if not _ensure_pool(parent):
        return
    var flat := Vector3(dir.x, 0, dir.z)
    var right := flat.cross(Vector3.UP).normalized() if flat.length() > 0.01 \
        else Vector3.RIGHT
    var e := _borrow(_casings_pool)
    var mi := e["node"] as MeshInstance3D
    var start := pos - dir.normalized() * 0.25 + right * 0.06
    var land := start + right * randf_range(0.55, 0.95) \
        - flat.normalized() * randf_range(0.05, 0.3)
    land.y = 0.035
    e["start"] = start
    e["land"] = land
    e["apex"] = start.lerp(land, 0.45) + Vector3(0, randf_range(0.22, 0.34), 0)
    e["right"] = right
    e["spin"] = Vector3(randf() * 9.0, randf() * 9.0, 0)
    mi.global_position = start
    mi.rotation = Vector3.ZERO
    _activate(e, 2.26)

# ---------------------------------------------------------------- glint
static func scope_glint(parent: Node, pos: Vector3, seconds := 1.4) -> void:
    if not _ensure_pool(parent):
        return
    var e := _borrow(_glints)
    var root := e["node"] as Node3D
    root.global_position = pos
    root.scale = Vector3.ONE
    for c in root.get_children():
        (c as Node3D).visible = true
    e["scale_f"] = 1.0
    _activate(e, seconds)

# --------------------------------------------------------------- prewarm
## Build pools + render every FX material variant once, tiny, in front
## of the camera, for 3 frames. Call during loading (see header).
static func prewarm(parent: Node) -> void:
    if not _ensure_pool(parent):
        return
    var vp := parent.get_viewport()
    var cam := vp.get_camera_3d() if vp != null else null
    var base := Vector3(0, 1.0, 0)
    var fwd := Vector3(0, 0, -1)
    if cam != null:
        fwd = -cam.global_basis.z
        base = cam.global_position + fwd * 2.5 + Vector3(0, -0.6, 0)
    # Tiny scale: draws (compiles shaders incl. omni-lit variants via
    # the blast light) but is effectively invisible under the overlay.
    muzzle_flash(parent, base, fwd, 0.02)
    tracer(parent, base, base + fwd * 0.6 + Vector3(0.05, 0, 0), 0)
    tracer(parent, base, base + fwd * 0.6 - Vector3(0.05, 0, 0), 1)
    impact(parent, base, Vector3.UP, "metal")
    impact(parent, base, Vector3.UP, "dirt")
    impact(parent, base, Vector3.UP, "player")
    blast(parent, base, 0.06)
    scope_glint(parent, base, 0.2)
    _host._prewarm_frames = 3
    _host.set_process(true)

# ------------------------------------------------------------ host update
func _process(delta: float) -> void:
    if _prewarm_frames > 0:
        _prewarm_frames -= 1
        if _prewarm_frames == 0:
            for pool in [_muzzles, _muzzle_lights, _tracers, _sparks_pool,
                    _puffs_pool, _casings_pool, _holes_pool, _scorches_pool,
                    _blasts, _glints]:
                for e in pool:
                    if e["active"]:
                        _deactivate(e)
            if _blast_light.get("active", false):
                _deactivate(_blast_light)
            set_process(false)
            return
    var any_active := false
    for e in _muzzles:
        any_active = _tick(e, delta) or any_active
    for e in _muzzle_lights:
        if _tick(e, delta):
            any_active = true
            var k := 1.0 - float(e["t"]) / float(e["life"])
            (e["node"] as OmniLight3D).light_energy = float(e["energy"]) * k
    if _tick(_blast_light, delta):
        any_active = true
        var k := 1.0 - float(_blast_light["t"]) / float(_blast_light["life"])
        (_blast_light["node"] as OmniLight3D).light_energy = 5.0 * k
    for e in _tracers:
        if _tick(e, delta):
            any_active = true
            var travel := float(e["travel"])
            var head := e["head"] as MeshInstance3D
            if float(e["t"]) < travel:
                head.global_position = (e["from"] as Vector3).lerp(
                    e["to"], float(e["t"]) / travel)
            else:
                head.visible = false
            var a := clampf(1.0 - float(e["t"]) / float(e["life"]), 0.0, 1.0)
            var c := e["colour"] as Color
            (e["core_mat"] as StandardMaterial3D).albedo_color = \
                Color(c.r, c.g, c.b, 0.85 * a)
            (e["glow_mat"] as StandardMaterial3D).albedo_color = \
                Color(c.r, c.g, c.b, 0.16 * a)
    for pool in [_sparks_pool, _puffs_pool, _holes_pool]:
        for e in pool:
            any_active = _tick(e, delta) or any_active
    for e in _casings_pool:
        if _tick(e, delta):
            any_active = true
            _update_casing(e)
    for e in _scorches_pool:
        if _tick(e, delta):
            any_active = true
            if float(e["t"]) > 22.0:
                var a := clampf(1.0 - (float(e["t"]) - 22.0) / 4.0, 0.0, 1.0)
                (e["mat"] as StandardMaterial3D).albedo_color = Color(1, 1, 1, 0.92 * a)
    for e in _blasts:
        if _tick(e, delta):
            any_active = true
            var radius := float(e["radius"])
            var t := float(e["t"])
            var flash := e["flash"] as MeshInstance3D
            var fs := radius * 1.7 * (1.0 + 0.5 * clampf(t / 0.18, 0.0, 1.0))
            flash.scale = Vector3(fs, fs, 1.0)
            var ring := e["ring"] as MeshInstance3D
            if t < 0.45:
                var rk := t / 0.45
                var rs := radius * lerpf(0.8, 2.6, 1.0 - (1.0 - rk) * (1.0 - rk))
                ring.scale = Vector3(rs, 1.0, rs)
            else:
                ring.visible = false
    for e in _glints:
        if _tick(e, delta):
            any_active = true
            var life := float(e["life"])
            var t := float(e["t"])
            var s: float
            if t < life * 0.4:
                s = lerpf(1.0, 1.5, sin(t / (life * 0.4) * PI * 0.5))
            else:
                s = lerpf(1.5, 0.25, (t - life * 0.4) / (life * 0.6))
            (e["node"] as Node3D).scale = Vector3.ONE * s * float(e["scale_f"])
    if not any_active:
        set_process(false)

## Advance one entry; returns true while still active.
static func _tick(e: Dictionary, delta: float) -> bool:
    if e.is_empty() or not e["active"]:
        return false
    e["t"] = float(e["t"]) + delta
    if float(e["t"]) >= float(e["life"]):
        _deactivate(e)
        return false
    return true

static func _update_casing(e: Dictionary) -> void:
    var mi := e["node"] as MeshInstance3D
    var t := float(e["t"])
    var start := e["start"] as Vector3
    var apex := e["apex"] as Vector3
    var land := e["land"] as Vector3
    var right := e["right"] as Vector3
    if t < 0.16:  # quad ease-out up to apex
        var k := t / 0.16
        mi.global_position = start.lerp(apex, 1.0 - (1.0 - k) * (1.0 - k))
    elif t < 0.46:  # quad ease-in down to ground
        var k := (t - 0.16) / 0.30
        mi.global_position = apex.lerp(land, k * k)
    elif t < 0.56:  # small bounce sideways/up
        mi.global_position = land.lerp(
            land + right * 0.12 + Vector3(0, 0.05, 0), (t - 0.46) / 0.10)
    elif t < 0.66:  # settle
        var p := land + right * 0.12
        p.y = lerpf(land.y + 0.05, 0.03, (t - 0.56) / 0.10)
        mi.global_position = p
    if t < 0.55:
        mi.rotation = (e["spin"] as Vector3) * (t / 0.55)
