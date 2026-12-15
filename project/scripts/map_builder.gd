class_name MapBuilder
extends RefCounted
# "Depot Yard" arena -- GLB-measured rebuild (15 Dec 2026, Omer hukum:
# map mukammal hue baghair delivery nahi). True-metre size/placement/
# angle from map-measure-bu/MEASUREMENTS-GLB.md (measurement only, own
# geometry/shapes/colours): fence extent 97.88 x 73.79 m, spawn
# buildings x -50.1..+54.1 (east half ~4-5 m longer, asymmetry kept),
# warehouse walls 24.11 x 21.46, eaves y6.93, gable ridge y10.54,
# doors 5.59 m + rotational side doors + aprons, indoor blocks
# 7.9x2.6x2.93 tilted ~19 deg, trains 13.86 m, pergolas 8.33x6.53
# h5.67, containers 4 size families, ramps slope 36.85 deg.
# Standing Omer rules kept where they override the GLB: solid 3.5 m
# border wall on the measured fence polygon (climb/exit/view blocked;
# GLB fence is 2.28-2.49 m), spawn buildings get 3 exits each, centre
# LMG plinth stays. Proof table: MAP-REBUILD-GLB.md.
#
# v2.4.0 graphics: procedural PBR-ish textures (assets/textures/),
# detailed props, sky/lighting via EnvironmentSetup, MultiMesh
# batching for repeated props. DETAIL_MIN_TIER gates small dressing.

const W := 104.2  # x -50.1..+54.1 (spawn buildings included)
const D := 71.9   # z -36.3..+35.6 (fence polygon extent)
## Measured fence polygon (MEASUREMENTS-GLB.md section 3 corners,
## +-0.3 m interpretation) closed around the spawn buildings.
## Rotational hexagon: widest z+ point east (+14,+35.6), widest z-
## point west (-13,-36.3); east half longer -- do not symmetrise.
const BOUNDARY := [
    Vector2(-50.1, 9.4), Vector2(-50.1, -19.1), Vector2(-42.5, -21.5),
    Vector2(-30.6, -23.2), Vector2(-13.0, -36.3), Vector2(1.0, -30.9),
    Vector2(7.3, -31.0), Vector2(10.1, -29.1), Vector2(15.3, -25.5),
    Vector2(26.2, -19.2), Vector2(40.9, -12.9), Vector2(50.1, -12.8),
    Vector2(54.1, -12.5), Vector2(54.1, 16.0), Vector2(45.7, 17.2),
    Vector2(31.6, 18.3), Vector2(26.7, 25.8), Vector2(14.0, 35.6),
    Vector2(1.5, 28.8), Vector2(-7.6, 28.8), Vector2(-9.9, 26.9),
    Vector2(-17.6, 21.8), Vector2(-28.9, 17.2), Vector2(-31.4, 15.5),
    Vector2(-37.1, 13.4), Vector2(-42.9, 13.2), Vector2(-45.1, 11.1)]
## Spawn buildings (GLB 0280 x2): 28.48 wide (z) x 11.48 deep (x)
## x 6.29 high, 2-storey (upper floor y3.05), canopy porch front.
## West centre (-44.38,-4.89), east (+48.37,+1.74) -- asymmetry kept.
const SPAWN_BLDG := [
    {"cx": -44.38, "cz": -4.89, "front": -38.64, "back": -50.12,
        "z0": -19.13, "z1": 9.35, "dir": 1.0},
    {"cx": 48.37, "cz": 1.74, "front": 42.63, "back": 54.11,
        "z0": -12.50, "z1": 15.98, "dir": -1.0}]
const TEAM_COLOURS := [Color(0.30, 0.45, 0.62), Color(0.62, 0.36, 0.28)]
const TEX := "res://assets/textures/"

static var _mat_cache := {}
static var _mm: Dictionary = {}  # kind -> Array of [Transform3D, Color]

## v2.3.0 phone-perf tier gate: small detail (scars, barrel ribs/lids,
## crate bands, cables, signs, carriage/jersey clutter, the whole
## _stage_detail dressing) is HD-and-up only, so Smooth/Balanced frame
## cost stays at the v2.2 level Omer already tested on his phone.
## DETAIL_MIN_TIER is the single knob (0 Smooth, 1 Balanced, 2 HD).
## Primitives built while _ctx_min_tier > 0 are stamped with that meta;
## _merge_slice buckets them separately (shadow-off) and tags the
## merged surface gfx_decor/min_tier for EnvironmentSetup to toggle.
## Collision-bearing detail is never gated (no invisible blockers):
## add_* with collide=true stays visible on every tier, shadow-off.
const DETAIL_MIN_TIER := 2
static var _ctx_min_tier := 0
static var _ctx_shadow_off := false

static func _stamp_detail(mi: MeshInstance3D, collide: bool) -> void:
    if _ctx_min_tier > 0 and not collide:
        mi.set_meta("min_tier", _ctx_min_tier)
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    elif _ctx_shadow_off or _ctx_min_tier > 0:
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---------------------------------------------------------------- materials
static func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
    # v0.6.0: cached + shared (was a fresh material per call: 362 unique
    # materials in the built map, which also blocked geometry merging).
    var key := "flat|%s|%.3f" % [c, rough]
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = rough
    _mat_cache[key] = m
    return m

static func _tex_mat(tex_name: String, tint := Color.WHITE, rough := 0.85,
        metallic := 0.0, uv := Vector3.ONE, normal_scale := 0.85) -> StandardMaterial3D:
    var key := "%s|%s|%.2f|%.2f|%.2f,%.2f" % [tex_name, tint, rough, metallic, uv.x, uv.y]
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m := StandardMaterial3D.new()
    m.albedo_color = tint
    # v0.3.0: real CC0 PBR sets (Poly Haven/ambientCG, assets/pbr/) replace
    # the procedural textures for the main surfaces; names map old -> PBR.
    const PBR := {"asphalt": "asphalt", "concrete": "concrete", "dirt": "dirt",
        "container_side": "corrugated", "corrugated": "painted_metal",
        "roof_metal": "metal_roof", "block_wall": "brick",
        "wood_plank": "wood_planks", "wood_crate": "wood_planks",
        "sandbag": "canvas", "barrel": "rusted_metal",
        "warehouse_wall": "painted_metal", "gravel": "gravel", "grass": "grass"}
    if PBR.has(tex_name):
        var base: String = "res://assets/pbr/" + String(PBR[tex_name])
        # v1.8.0: source albedos carry a fixed hue every tint multiplied
        # through (corrugated=green, painted_metal=dark teal,
        # metal_roof=rust brown, asphalt=dark brown) so containers were
        # all green-cast, the warehouse a teal slab and every roof brown.
        # Neutralised variants (tools_src/gen_neutral_albedos_v18.py)
        # keep the luminance detail; tints now decide the colour.
        const NEUTRAL := {"corrugated": "container_neutral",
            "painted_metal": "painted_neutral",
            "metal_roof": "roof_neutral", "asphalt": "asphalt_neutral"}
        var albedo_base: String = "res://assets/pbr/" + \
            String(NEUTRAL.get(PBR[tex_name], PBR[tex_name]))
        m.albedo_texture = load(albedo_base + "_albedo.jpg")
        m.normal_enabled = true
        m.normal_texture = load(base + "_normal.jpg")
        m.normal_scale = normal_scale
        m.roughness_texture = load(base + "_rough.jpg")
        m.roughness = clampf(rough * 1.1, 0.05, 1.0)
    else:
        m.albedo_texture = load(TEX + tex_name + ".png")
        var npath := TEX + tex_name + "_n.png"
        if ResourceLoader.exists(npath):
            m.normal_enabled = true
            m.normal_texture = load(npath)
            m.normal_scale = normal_scale
        m.roughness = rough
    m.metallic = metallic
    m.uv1_scale = uv
    m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    _mat_cache[key] = m
    return m

static func _emit_mat(c: Color, energy := 1.6) -> StandardMaterial3D:
    var key := "emit|%s|%.2f" % [c, energy]
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.emission_enabled = true
    m.emission = c
    m.emission_energy_multiplier = energy
    m.roughness = 0.4
    _mat_cache[key] = m
    return m

static func _glass_mat() -> StandardMaterial3D:
    if _mat_cache.has("glass"):
        return _mat_cache["glass"]
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.35, 0.48, 0.60)
    m.metallic = 0.9
    m.roughness = 0.12
    _mat_cache["glass"] = m
    return m

# ---------------------------------------------------------------- primitives
static func _collide(parent: Node3D, pos: Vector3, size: Vector3, rot_y := 0.0) -> void:
    var body := StaticBody3D.new()
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    shape.shape = box
    body.add_child(shape)
    body.position = pos
    body.rotation.y = rot_y
    parent.add_child(body)

static func add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot_y := 0.0, collide := true) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh.material = _mat(color)
    mi.mesh = mesh
    mi.position = pos
    mi.rotation.y = rot_y
    _stamp_detail(mi, collide)
    parent.add_child(mi)
    if collide:
        _collide(parent, pos, size, rot_y)
    return mi

## Textured box. uv_per_m = texture repeats per metre (auto from size);
## pass uv_override to force exact repeats (ground slabs etc.).
static func add_tex_box(parent: Node3D, pos: Vector3, size: Vector3, tex_name: String,
        tint := Color.WHITE, rot_y := 0.0, collide := true, uv_per_m := 0.34,
        rough := 0.85, metallic := 0.0, uv_override := Vector3.ZERO) -> MeshInstance3D:
    var uv := uv_override
    if uv == Vector3.ZERO:
        uv = Vector3(maxf(size.x, size.z) * uv_per_m, maxf(size.y, 0.4) * uv_per_m, 1.0)
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh.material = _tex_mat(tex_name, tint, rough, metallic, uv)
    mi.mesh = mesh
    mi.position = pos
    mi.rotation.y = rot_y
    _stamp_detail(mi, collide)
    parent.add_child(mi)
    if collide:
        _collide(parent, pos, size, rot_y)
    return mi

static func add_cyl(parent: Node3D, pos: Vector3, radius: float, height: float,
        mat: Material, rot := Vector3.ZERO, collide := false, sides := 20,
        top_radius := -1.0) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius if top_radius < 0.0 else top_radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = sides
    mesh.material = mat
    mi.mesh = mesh
    mi.position = pos
    mi.rotation = rot
    _stamp_detail(mi, collide)
    parent.add_child(mi)
    if collide:
        _collide(parent, pos, Vector3(radius * 2, height, radius * 2))
    return mi

static func _label(parent: Node3D, text: String, pos: Vector3, rot_y: float,
        height_m: float, colour: Color, flat := false) -> Label3D:
    var l := Label3D.new()
    l.text = text
    l.font_size = 128
    l.pixel_size = height_m / 128.0
    l.modulate = colour
    l.outline_size = 10
    l.outline_modulate = Color(0.05, 0.06, 0.08, 0.85)
    l.position = pos
    l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    l.visibility_range_end = 32.0 if height_m >= 0.4 else 19.0  # v5.7: 0.2-0.34 m fleet text is sub-readable past ~19 m; 133 Label3D draws culled sooner
    l.double_sided = false  # no reversed text through doorways
    if flat:
        l.rotation_degrees = Vector3(-90, 0, rad_to_deg(rot_y))
    else:
        l.rotation.y = rot_y
    if _ctx_min_tier > 0:  # detail sign text hides with its plate
        l.add_to_group("gfx_decor")
        l.set_meta("min_tier", _ctx_min_tier)
    parent.add_child(l)
    return l

# ---------------------------------------------------------------- multimesh
static func _mm_add(kind: String, pos: Vector3, euler := Vector3.ZERO,
        scl := Vector3.ONE, colour := Color.WHITE) -> void:
    if not _mm.has(kind):
        _mm[kind] = []
    var xf := Transform3D(Basis.from_euler(euler).scaled(scl), pos)
    _mm[kind].append([xf, colour])

static func _mm_flush(parent: Node3D) -> void:
    var defs := {}
    var dash := BoxMesh.new(); dash.size = Vector3(2.2, 0.025, 0.24)
    dash.material = _mm_mat(_mat(Color.WHITE, 0.65))
    defs["dash"] = dash
    var sleeper := BoxMesh.new(); sleeper.size = Vector3(0.26, 0.10, 2.7)
    sleeper.material = _mm_mat(_tex_mat("wood_plank", Color(0.45, 0.38, 0.30)))
    defs["sleeper"] = sleeper
    var post := CylinderMesh.new(); post.top_radius = 0.045; post.bottom_radius = 0.045
    post.height = 1.25; post.radial_segments = 8
    post.material = _mm_mat(_mat(Color(0.42, 0.44, 0.46), 0.5))
    defs["fence_post"] = post
    var trunk := CylinderMesh.new(); trunk.top_radius = 0.16; trunk.bottom_radius = 0.24
    trunk.height = 1.6; trunk.radial_segments = 8
    trunk.material = _mm_mat(_mat(Color(0.36, 0.27, 0.19)))
    defs["tree_trunk"] = trunk
    # v1.3.0: cone is now only the dark inner core; the silhouette is
    # layered alpha-scissor foliage cards (crossed quads, see _backdrop)
    var crown := CylinderMesh.new(); crown.top_radius = 0.05; crown.bottom_radius = 1.7
    crown.height = 4.6; crown.radial_segments = 7
    crown.material = _mm_mat(_mat(Color(0.08, 0.14, 0.08)))
    defs["tree_crown"] = crown
    var branch := CylinderMesh.new(); branch.top_radius = 0.03
    branch.bottom_radius = 0.07; branch.height = 1.6; branch.radial_segments = 6
    branch.material = _mm_mat(_mat(Color(0.32, 0.24, 0.17)))
    defs["tree_branch"] = branch
    for kind in ["tree_card_pine", "tree_card_round"]:
        var card := QuadMesh.new(); card.size = Vector2.ONE
        card.material = _mm_foliage_mat(kind.trim_prefix("tree_card_"))
        defs[kind] = card
    var bag := SphereMesh.new(); bag.radius = 0.5; bag.height = 1.0
    bag.radial_segments = 10; bag.rings = 6
    bag.material = _mm_mat(_tex_mat("sandbag", Color(0.62, 0.64, 0.48), 0.95))
    defs["sandbag"] = bag
    var tire := TorusMesh.new(); tire.inner_radius = 0.20; tire.outer_radius = 0.40
    tire.rings = 16; tire.ring_segments = 8
    tire.material = _mm_mat(_mat(Color(0.09, 0.09, 0.10), 0.95))
    defs["tire"] = tire
    var barrel := CylinderMesh.new(); barrel.top_radius = 0.45; barrel.bottom_radius = 0.45
    barrel.height = 1.1; barrel.radial_segments = 14
    barrel.material = _mm_mat(_tex_mat("barrel", Color.WHITE, 0.55, 0.55))
    defs["barrel"] = barrel
    var crate := BoxMesh.new(); crate.size = Vector3.ONE
    # v0.6.0: original framed crate face (battens + diagonal brace + nails)
    # instead of plain planks - reads as a PUBG-style crate at distance.
    var crate_mat := StandardMaterial3D.new()
    crate_mat.albedo_texture = load(TEX + "crate_face.png")
    crate_mat.roughness = 0.9
    crate_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    crate.material = _mm_mat(crate_mat)
    defs["crate"] = crate
    var cone := CylinderMesh.new(); cone.top_radius = 0.035; cone.bottom_radius = 0.17
    cone.height = 0.56; cone.radial_segments = 10
    cone.material = _mm_mat(_tex_mat("cone", Color.WHITE, 0.7, 0.0, Vector3(2, 1, 1)))
    defs["cone"] = cone
    var cone_base := BoxMesh.new(); cone_base.size = Vector3(0.40, 0.045, 0.40)
    cone_base.material = _mm_mat(_mat(Color(0.72, 0.32, 0.12), 0.8))
    defs["cone_base"] = cone_base
    # v0.6.0 ground/wall detail decals, all batched (1 draw call per kind).
    var crack := BoxMesh.new(); crack.size = Vector3(1, 0.012, 1)
    crack.material = _mm_alpha_mat("crack.png")
    defs["crack"] = crack
    var splat := BoxMesh.new(); splat.size = Vector3(1, 0.012, 1)
    splat.material = _mm_alpha_mat("scorch.png")
    defs["splat"] = splat
    var joint := BoxMesh.new(); joint.size = Vector3(1, 0.012, 0.10)  # Child R: 0.07 read invisible at play distance
    joint.material = _mm_mat(_mat(Color(0.30, 0.30, 0.29), 0.95))
    defs["joint"] = joint
    var ao := QuadMesh.new(); ao.size = Vector2.ONE
    ao.material = _mm_alpha_mat("ao_gradient.png")
    defs["ao_strip"] = ao
    var streak := QuadMesh.new(); streak.size = Vector2.ONE
    streak.material = _mm_alpha_mat("rust_streak.png")
    defs["streak"] = streak
    var crown2 := CylinderMesh.new(); crown2.top_radius = 0.04; crown2.bottom_radius = 1.15
    crown2.height = 3.0; crown2.radial_segments = 7
    crown2.material = _mm_mat(_mat(Color(0.09, 0.16, 0.09)))
    defs["tree_crown2"] = crown2
    # v1.2 scrub bush core (v1.3.0: foliage cards over it, darker core)
    var bush := SphereMesh.new(); bush.radius = 0.5; bush.height = 1.0
    bush.radial_segments = 9; bush.rings = 6
    bush.material = _mm_mat(_mat(Color(0.11, 0.18, 0.10), 1.0))
    defs["bush"] = bush
    # v2.3.0 detail pass kinds (4 extra draws total, all instances):
    # barrel rolling ribs + lid (plain rust cylinders read as cans),
    # crate lid band, bullet-scar quads for cover faces.
    var rib := TorusMesh.new(); rib.inner_radius = 0.425; rib.outer_radius = 0.478
    rib.rings = 12; rib.ring_segments = 5
    rib.material = _mm_mat(_mat(Color.WHITE, 0.62))
    defs["barrel_rib"] = rib
    var lid := CylinderMesh.new(); lid.top_radius = 0.415; lid.bottom_radius = 0.415
    lid.height = 0.035; lid.radial_segments = 12
    lid.material = _mm_mat(_mat(Color.WHITE, 0.58))
    defs["barrel_lid"] = lid
    var band := BoxMesh.new(); band.size = Vector3(1.015, 0.07, 1.015)
    band.material = _mm_mat(_tex_mat("wood_plank", Color(0.52, 0.44, 0.34), 0.92))
    defs["crate_band"] = band
    var scar := QuadMesh.new(); scar.size = Vector2.ONE
    scar.material = _mm_alpha_mat("scorch.png")
    defs["scar"] = scar

    for kind in _mm:
        var items: Array = _mm[kind]
        if items.is_empty() or not defs.has(kind):
            continue
        var mm := MultiMesh.new()
        mm.transform_format = MultiMesh.TRANSFORM_3D
        mm.use_colors = true
        mm.mesh = defs[kind]
        mm.instance_count = items.size()
        for i in range(items.size()):
            mm.set_instance_transform(i, items[i][0])
            mm.set_instance_color(i, items[i][1])
        var mmi := MultiMeshInstance3D.new()
        mmi.name = "MM_" + kind
        mmi.multimesh = mm
        # v0.9.0 shadow audit: flat/small dressing out of the shadow pass
        if kind in ["crack", "splat", "joint", "ao_strip", "streak", "dash",
                "sleeper", "fence_post", "cone", "cone_base", "tree_trunk", "bush",
                "tree_branch", "tree_card_pine", "tree_card_round",
                "barrel_rib", "barrel_lid", "crate_band", "scar"]:
            mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        # v2.3.0 detail kinds: HD+ only (see DETAIL_MIN_TIER)
        if kind in ["barrel_rib", "barrel_lid", "crate_band", "scar"]:
            mmi.add_to_group("gfx_decor")
            mmi.set_meta("min_tier", DETAIL_MIN_TIER)
        parent.add_child(mmi)
    _mm.clear()

static func _mm_alpha_mat(tex_name: String) -> Material:
    var m := StandardMaterial3D.new()
    m.albedo_texture = load(TEX + tex_name)
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.vertex_color_use_as_albedo = true
    m.roughness = 0.95
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    return m

## v1.3.0 foliage card material: alpha-scissor (no sort artefacts on
## crossed quads), double-sided, instance colour tints per tree.
static func _mm_foliage_mat(species: String) -> Material:
    var m := StandardMaterial3D.new()
    m.albedo_texture = load(TEX + "foliage_" + species + ".png")
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    m.alpha_scissor_threshold = 0.42
    m.vertex_color_use_as_albedo = true
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.roughness = 1.0
    m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    return m

static func _mm_mat(m: Material) -> Material:
    # Instance colours multiply through the COLOR channel.
    var dup := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
    dup.vertex_color_use_as_albedo = true
    return dup

# ---------------------------------------------------------------- models (kept API)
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

static func add_model(parent: Node3D, path: String, pos: Vector3, target_size: Vector3, rot_y := 0.0, collide := true, tint := Color(0, 0, 0, 0), vis_begin := 0.0, vis_end := 48.0) -> Node3D:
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
    # v0.6.0: display models live inside the huts - cull beyond 48 m and
    # keep them out of the shadow pass (they were ~100 draw calls).
    var mstack: Array = [inst]
    while not mstack.is_empty():
        var mn: Node = mstack.pop_back()
        if mn is MeshInstance3D:
            (mn as MeshInstance3D).visibility_range_begin = vis_begin
            (mn as MeshInstance3D).visibility_range_end = vis_end
            (mn as MeshInstance3D).cast_shadow = \
                GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for c in mn.get_children():
            mstack.append(c)
    if collide:
        _collide(parent, pos + Vector3(0, target_size.y / 2.0, 0), target_size, rot_y)
    return inst

## v1.1.0: point a decimated copy's surfaces at the original model's
## materials (matched by name). The LOD GLBs ship without textures
## (APK dedupe), so this is what keeps rack guns / props textured
## with the single LOD0 texture set. Cached per source path.
static var _src_mat_cache := {}
static func _remap_materials(inst: Node, src_path: String) -> void:
    if inst == null:
        return
    if not _src_mat_cache.has(src_path):
        var map := {}
        var packed = load(src_path)
        if packed:
            var src: Node = packed.instantiate()
            var stack: Array = [src]
            while not stack.is_empty():
                var n: Node = stack.pop_back()
                if n is MeshInstance3D and (n as MeshInstance3D).mesh:
                    var mi := n as MeshInstance3D
                    for s in range(mi.mesh.get_surface_count()):
                        var mat := mi.mesh.surface_get_material(s)
                        if mat is StandardMaterial3D \
                                and mat.resource_name != "" \
                                and not map.has(mat.resource_name):
                            map[mat.resource_name] = mat
                for c in n.get_children():
                    stack.append(c)
            src.free()
        _src_mat_cache[src_path] = map
    var mats: Dictionary = _src_mat_cache[src_path]
    if mats.is_empty():
        return
    var stack2: Array = [inst]
    while not stack2.is_empty():
        var n2: Node = stack2.pop_back()
        if n2 is MeshInstance3D and (n2 as MeshInstance3D).mesh:
            var mi2 := n2 as MeshInstance3D
            for s2 in range(mi2.mesh.get_surface_count()):
                var mat2 := mi2.mesh.surface_get_material(s2)
                if mat2 is StandardMaterial3D \
                        and mats.has(mat2.resource_name):
                    mi2.set_surface_override_material(s2,
                        mats[mat2.resource_name])
        for c2 in n2.get_children():
            stack2.append(c2)

## v1.1.0 rack display gun: LOD1 inside/near the hut, LOD2 beyond
## 15 m (merged buckets carry the ranges; see _merge_static). The
## full-detail rack set was 131k tris per hut (AK alone 82k) drawn
## in almost every view; LOD1 is 41k, LOD2 22k per hut.
static func _add_rack_gun(parent: Node3D, lod0_path: String,
        pos: Vector3, rot_y: float) -> void:
    for spec in [[1, 0.0, 15.0], [2, 15.0, 48.0]]:
        var lod_path := lod0_path.replace("models_v03/", "models_v10/") \
            .replace(".glb", "_lod%d.glb" % spec[0])
        var inst := add_model(parent, lod_path, pos,
            Vector3(1.55, 0.50, 0.24), rot_y, false,
            Color(0, 0, 0, 0), spec[1], spec[2])
        _remap_materials(inst, lod0_path)

## v1.1.0 loading-screen warm-up: source-material maps for rack
## guns + decimated props (first map build otherwise pays the
## LOD0/prop resource loads inside the match-start frame).
static func prewarm_materials() -> void:
    for tex in ["dirt", "gravel", "concrete", "asphalt", "block_wall",
            "wood_plank", "roof_metal", "warehouse_wall", "corrugated",
            "container_side", "sandbag", "barrel", "window", "hazard"]:
        _tex_mat(tex)
    var dummy := Node3D.new()
    for path in ["gun_m4a1_world", "gun_ak47_world", "gun_mp5_world",
            "gun_bolt_rifle_ph", "gun_shotgun_world", "gun_scarl_world",
            "prop_military_crate", "prop_wooden_crate",
            "prop_concrete_barrier", "prop_generator", "prop_forklift",
            "prop_barrel_rusty", "prop_barrel_03", "prop_jerrycan_green",
            "prop_propane_tank", "prop_tyre", "prop_ammo_box",
            "prop_traffic_cone", "prop_grass_tuft"]:
        _remap_materials(dummy, "res://assets/models_v03/" + path + ".glb")
    dummy.free()

static func _apply_tint(node: Node, tint: Color) -> void:
    if node is MeshInstance3D:
        (node as MeshInstance3D).material_override = _mat(tint, 0.75)
    for c in node.get_children():
        _apply_tint(c, tint)

## v1.6.0: desaturate/darken a GLB prop's materials. Textured surfaces
## take the warm-grey tint as an albedo multiplier (value down, texture
## detail survives); flat-colour surfaces also lerp toward luminance
## grey by `desat` — a multiplier alone cannot desaturate. Duplicates
## cached by source-material id + params so _merge_static bucketing
## (keyed by material) is unchanged.
static var _muted_mat_cache := {}
static func _mute_glb_prop(root: Node, tint: Color, desat: float,
        rough_min: float) -> void:
    var stack: Array = [root]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is MeshInstance3D and (n as MeshInstance3D).mesh:
            var mi := n as MeshInstance3D
            for s in range(mi.mesh.get_surface_count()):
                var mat := mi.get_surface_override_material(s)
                if mat == null:
                    mat = mi.mesh.surface_get_material(s)
                if not (mat is StandardMaterial3D):
                    continue
                var key := "%d|%s|%.2f|%.2f" % [mat.get_instance_id(),
                    tint, desat, rough_min]
                if not _muted_mat_cache.has(key):
                    var dup := (mat as StandardMaterial3D).duplicate() \
                        as StandardMaterial3D
                    var base := dup.albedo_color
                    if desat > 0.0 and dup.albedo_texture == null:
                        var lum := base.r * 0.299 + base.g * 0.587 \
                            + base.b * 0.114
                        base = base.lerp(Color(lum, lum, lum, base.a), desat)
                    dup.albedo_color = Color(base.r * tint.r,
                        base.g * tint.g, base.b * tint.b, base.a)
                    dup.roughness = maxf(dup.roughness, rough_min)
                    dup.metallic = minf(dup.metallic, 0.25)
                    _muted_mat_cache[key] = dup
                mi.set_surface_override_material(s, _muted_mat_cache[key])
        for c in n.get_children():
            stack.append(c)


# ---------------------------------------------------------------- merging
## v0.6.0 PERFORMANCE: bake every static opaque primitive (boxes/cylinders/
## quads the map is built from, ~490 MeshInstances) into one ArrayMesh per
## material, UV scale baked into the UVs so texture variants collapse too.
## Draw calls were ~1,315 in the overview (main + shadow pass); the merged
## map geometry is a few dozen surfaces. Labels, transparent decals and
## MultiMesh batches are left as they are. v0.9.0 also merges GLB props/
## rack guns/grass (zoned by map half). Visuals unchanged:
## same triangles, same materials, same transforms.
## v1.3.0: the merge is the single heaviest build step (~1 s), so it
## runs as a time-sliced state machine: collect -> add -> free ->
## emit, each slice capped at st["merge_budget_ms"] (default 20 ms).
## Returns true when finished. _merge_static is the synchronous
## wrapper (unlimited budget) for non-loading paths.
static func _merge_static(parent: Node3D) -> void:
    var st := {"merge_budget_ms": 1.0e9}
    var guard := 0  # v4.5 hang audit: no-progress slice must not spin forever
    while not _merge_slice(parent, st):
        guard += 1
        if guard > 100000:
            push_error("[MAP] merge slice made no progress, aborting merge")
            break

static func _merge_slice(parent: Node3D, st: Dictionary) -> bool:
    var budget := float(st.get("merge_budget_ms", 20.0)) * 1000.0
    var t0 := Time.get_ticks_usec()
    if not st.has("merge_phase"):
        var stack: Array = []
        for c in parent.get_children():
            stack.append([c, Transform3D.IDENTITY])
        st["merge_stack"] = stack
        st["merge_work"] = []
        st["merge_buckets"] = {}
        st["merge_originals"] = []
        st["merge_idx"] = 0
        st["merge_phase"] = 0
    var phase: int = st["merge_phase"]
    if phase == 0:  # collect mergeable meshes
        var stack: Array = st["merge_stack"]
        var work: Array = st["merge_work"]
        var n_done := 0
        while not stack.is_empty():
            var item = stack.pop_back()
            var n: Node = item[0]
            var xf: Transform3D = item[1]
            if n is Node3D:
                xf = xf * (n as Node3D).transform
            if n.name in ["Clouds", "AmbientDust"] or n.is_in_group("gfx_cloud") \
                    or n.is_in_group("gfx_decor"):
                continue
            var collected := false
            if n is MeshInstance3D:
                var mi := n as MeshInstance3D
                if mi.mesh != null and mi.skin == null and (mi.mesh is PrimitiveMesh
                        or (mi.mesh is ArrayMesh
                            and (mi.mesh as ArrayMesh).get_blend_shape_count() == 0)):
                    var ok := true
                    var mats: Array = []
                    for surf in range(mi.mesh.get_surface_count()):
                        var mat: Material = mi.material_override
                        if mat == null:
                            mat = mi.get_surface_override_material(surf)
                        if mat == null:
                            mat = mi.mesh.surface_get_material(surf)
                        if mat is StandardMaterial3D:
                            var sm := mat as StandardMaterial3D
                            if sm.transparency in [BaseMaterial3D.TRANSPARENCY_DISABLED,
                                    BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR] \
                                    and sm.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED:
                                mats.append(sm)
                                continue
                        ok = false
                        break
                    if ok and not mats.is_empty():
                        var group := "prim"
                        if int(mi.get_meta("min_tier", 0)) > 0:
                            # v2.3.0 tier-gated detail: own buckets so
                            # EnvironmentSetup can hide them per tier
                            group = "detail%d" % int(mi.get_meta("min_tier"))
                        elif mi.mesh is ArrayMesh:
                            if mi.visibility_range_end >= 55.0:
                                group = "glb|%.0f-%.0f" % [
                                    mi.visibility_range_begin,
                                    mi.visibility_range_end]
                            else:
                                group = "glb%d|%.0f-%.0f" % [
                                    0 if xf.origin.x < 0.0 else 1,
                                    mi.visibility_range_begin,
                                    mi.visibility_range_end]
                        work.append([mi, xf, mats, group])
                        collected = true
            if not collected:
                for c in n.get_children():
                    stack.append([c, xf])
            n_done += 1
            if n_done % 32 == 0 and Time.get_ticks_usec() - t0 > budget:
                return false
        st["merge_phase"] = 1
        st["merge_idx"] = 0
        return false
    if phase == 1:  # bake verts into buckets
        var work: Array = st["merge_work"]
        var buckets: Dictionary = st["merge_buckets"]
        var originals: Array = st["merge_originals"]
        var idx: int = st["merge_idx"]
        while idx < work.size():
            var item: Array = work[idx]
            var mats: Array = item[2]
            for surf in range(mats.size()):
                _merge_add(buckets, item[0], item[1], mats[surf], surf, item[3])
            originals.append(item[0])
            idx += 1
            if idx % 8 == 0 and Time.get_ticks_usec() - t0 > budget:
                st["merge_idx"] = idx
                _merge_progress(st, 0.15 + 0.6 * float(idx) / maxi(work.size(), 1))
                return false
        st["merge_idx"] = 0
        st["merge_phase"] = 2
        return false
    if phase == 2:  # free originals
        var originals: Array = st["merge_originals"]
        var idx: int = st["merge_idx"]
        while idx < originals.size():
            var mi: MeshInstance3D = originals[idx]
            mi.get_parent().remove_child(mi)
            mi.free()
            idx += 1
            if idx % 64 == 0 and Time.get_ticks_usec() - t0 > budget:
                st["merge_idx"] = idx
                return false
        st["merge_keys"] = (st["merge_buckets"] as Dictionary).keys()
        st["merge_idx"] = 0
        st["merge_phase"] = 3
        return false
    # phase 3: emit merged surfaces
    var buckets: Dictionary = st["merge_buckets"]
    var keys: Array = st["merge_keys"]
    var idx: int = st["merge_idx"]
    while idx < keys.size():
        var b: Dictionary = buckets[keys[idx]]
        var centre := Vector3.ZERO
        if b.has("mn"):
            centre = (b["mn"] + b["mx"]) * 0.5
            var shifted: Array = b["verts"]
            for vi in range(shifted.size()):
                shifted[vi] = shifted[vi] - centre
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(b["verts"])
        arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(b["normals"])
        arrays[Mesh.ARRAY_TANGENT] = PackedFloat32Array(b["tangents"])
        arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(b["uvs"])
        arrays[Mesh.ARRAY_COLOR] = PackedColorArray(b["colors"])
        arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(b["indices"])
        var mesh := ArrayMesh.new()
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        mesh.surface_set_material(0, b["mat"])
        var mi := MeshInstance3D.new()
        mi.name = "Merged_%02d" % idx
        mi.mesh = mesh
        mi.cast_shadow = b["shadow"]
        mi.position = centre
        mi.visibility_range_begin = b.get("vis_begin", 0.0)
        mi.visibility_range_end = b["vis_range"]
        if int(b.get("min_tier", 0)) > 0:
            mi.add_to_group("gfx_decor")
            mi.set_meta("min_tier", int(b["min_tier"]))
        parent.add_child(mi)
        idx += 1
        if idx % 4 == 0 and Time.get_ticks_usec() - t0 > budget:
            st["merge_idx"] = idx
            _merge_progress(st, 0.8 + 0.2 * float(idx) / maxi(keys.size(), 1))
            return false
    print("[MAP] merged ", (st["merge_originals"] as Array).size(),
        " static meshes into ", buckets.size(), " surfaces")
    st["merge_phase"] = 4
    return true

static func _merge_progress(st: Dictionary, frac: float) -> void:
    var cb: Callable = st.get("progress_cb", Callable())
    if cb.is_valid():
        var lo := float(st.get("progress_lo", 0.0))
        var hi := float(st.get("progress_hi", 1.0))
        cb.call(lo + (hi - lo) * frac, "Map finalize…")

static func _merge_add(buckets: Dictionary, mi: MeshInstance3D,
        xf: Transform3D, sm: StandardMaterial3D, surf := 0,
        group := "prim") -> void:
    # albedo colour is baked into vertex colours, so it is NOT in the key:
    # every flat-colour box shares one bucket, textured ones share per set.
    # v0.9.0 shadow audit: ground slabs/markings and far backdrop never
    # cast (they were drawn into every shadow cascade for nothing).
    var aabb: AABB = xf * mi.get_aabb()
    var shadow := mi.cast_shadow
    if group.begins_with("detail"):
        shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if aabb.size.y < 0.16 and aabb.position.y < 0.14:
        shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if Vector2(aabb.get_center().x, aabb.get_center().z).length() > 62.0:
        shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var key := "%s|%s|%s|%s|%.3f|%.3f|%s|%s|%d|%d|%d|%d" % [
        group,
        sm.albedo_texture.resource_path if sm.albedo_texture else "",
        sm.normal_texture.resource_path if sm.normal_texture else "",
        sm.roughness_texture.resource_path if sm.roughness_texture else "",
        # v2.0.0: coarser snap (was 0.15/0.2 + normal_scale, which is
        # a constant 0.85) - fewer buckets = fewer draws in both the
        # main and shadow passes; bucket material takes the snapped
        # value so max error stays half a step.
        snappedf(sm.roughness, 0.3), snappedf(sm.metallic, 0.25),
        sm.emission if sm.emission_enabled else Color.BLACK,
        sm.emission_energy_multiplier if sm.emission_enabled else 0.0,
        sm.cull_mode, sm.shading_mode, shadow, sm.transparency]
    if not buckets.has(key):
        var mat := sm.duplicate() as StandardMaterial3D
        mat.roughness = snappedf(sm.roughness, 0.3)
        mat.metallic = snappedf(sm.metallic, 0.25)
        mat.uv1_scale = Vector3.ONE  # scale baked into UVs below
        mat.uv1_offset = Vector3.ZERO
        mat.albedo_color = Color.WHITE  # tint baked into vertex colours
        mat.vertex_color_use_as_albedo = true
        buckets[key] = {"mat": mat, "shadow": shadow,
            "min_tier": int(mi.get_meta("min_tier", 0))
                if group.begins_with("detail") else 0,
            "vis_begin": mi.visibility_range_begin if group != "prim" else 0.0,
            "vis_range": mi.visibility_range_end if group != "prim" else 0.0,
            "verts": [], "normals": [], "tangents": [], "uvs": [],
            "colors": [], "indices": []}
        if group != "prim":
            buckets[key]["mn"] = Vector3.INF
            buckets[key]["mx"] = -Vector3.INF
    var b: Dictionary = buckets[key]
    var arrays: Array = (mi.mesh as PrimitiveMesh).get_mesh_arrays() \
        if mi.mesh is PrimitiveMesh else \
        (mi.mesh as ArrayMesh).surface_get_arrays(surf)
    var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
    var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] \
        if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
    var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] \
        if arrays[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
    var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] \
        if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
    var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] \
        if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
    var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] \
        if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
    var base: int = (b["verts"] as Array).size()
    var nmat := xf.basis.inverse().transposed()
    var uv_scale := Vector2(sm.uv1_scale.x, sm.uv1_scale.y)
    var uv_off := Vector2(sm.uv1_offset.x, sm.uv1_offset.y)
    if b.has("mn"):
        # bucket bounds from source AABBs (per surface, not per vert)
        b["mn"] = (b["mn"] as Vector3).min(aabb.position)
        b["mx"] = (b["mx"] as Vector3).max(aabb.position + aabb.size)
    for i in range(verts.size()):
        (b["verts"] as Array).append(xf * verts[i])
        (b["normals"] as Array).append(
            (nmat * normals[i]).normalized() if i < normals.size() else Vector3.UP)
        if tangents.size() >= (i + 1) * 4:
            var t := Vector3(tangents[i * 4], tangents[i * 4 + 1], tangents[i * 4 + 2])
            t = (xf.basis * t).normalized()
            (b["tangents"] as Array).append_array(
                [t.x, t.y, t.z, tangents[i * 4 + 3]])
        else:
            (b["tangents"] as Array).append_array([1, 0, 0, 1])
        (b["uvs"] as Array).append(
            uvs[i] * uv_scale + uv_off if i < uvs.size() else Vector2.ZERO)
        (b["colors"] as Array).append(
            colors[i] * sm.albedo_color if i < colors.size() else sm.albedo_color)
    if indices.is_empty():
        for i in range(verts.size()):
            (b["indices"] as Array).append(base + i)
    else:
        for ix in indices:
            (b["indices"] as Array).append(base + ix)

## Chamfer strip along a top edge (bevel look without resizing the block):
## a thin box rotated 45 degrees, sunk into the corner so only the angled
## face shows and catches the light like a rounded/chamfered edge.
static func _bevel(parent: Node3D, pos: Vector3, length: float, rot_y: float,
        colour: Color, axis_along_x := true) -> void:
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(length, 0.09, 0.09) if axis_along_x else Vector3(0.09, 0.09, length)
    mesh.material = _mat(colour, 0.8)
    mi.mesh = mesh
    mi.position = pos
    mi.rotation.y = rot_y
    if axis_along_x:
        mi.rotate_object_local(Vector3.RIGHT, PI / 4)
    else:
        mi.rotate_object_local(Vector3.FORWARD, PI / 4)
    parent.add_child(mi)

# ---------------------------------------------------------------- props
static func _wall_with_gaps(parent: Node3D, from: Vector3, to: Vector3, height: float,
        gaps: Array, tex_name: String, tint := Color.WHITE, uv_per_m := 0.34,
        rough := 0.85, metallic := 0.0) -> void:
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
        # UV: one texture tile spans 1/uv_per_m metres along the wall and the
        # full wall height, so panel/grime detail lands correctly.
        add_tex_box(parent, Vector3(mid.x, height / 2.0, mid.z),
            Vector3(seg_len, height, 0.35), tex_name, tint, rot_y, true,
            uv_per_m, rough, metallic,
            Vector3(seg_len * uv_per_m, 1.0, 1.0))

## Wall with door openings: gaps = [[centre_offset, width, top_y], ...]
## measured along from->to. Lintel fills top_y..height over each door
## (warehouse/spawn doors are real openings with solid wall above).
static func _wall_doors(parent: Node3D, from: Vector3, to: Vector3,
        height: float, gaps: Array, tex_name: String,
        tint := Color.WHITE, uv_per_m := 0.34, rough := 0.85,
        metallic := 0.0, thick := 0.35) -> void:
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
        add_tex_box(parent, Vector3(mid.x, height / 2.0, mid.z),
            Vector3(seg_len, height, thick), tex_name, tint, rot_y, true,
            uv_per_m, rough, metallic,
            Vector3(seg_len * uv_per_m, height * uv_per_m, 1.0))
    for g in sorted:
        var top: float = g[2]
        if top >= height - 0.05:
            continue
        var mid2: Vector3 = from + dir * float(g[0])
        add_tex_box(parent,
            Vector3(mid2.x, (top + height) / 2.0, mid2.z),
            Vector3(float(g[1]), height - top, thick), tex_name, tint,
            rot_y, true, uv_per_m, rough, metallic,
            Vector3(float(g[1]) * uv_per_m, (height - top) * uv_per_m, 1.0))

## Textured slab with an arbitrary basis (roof slopes, aprons):
## visual + matching rotated collider, same transform.
static func _slab(parent: Node3D, centre: Vector3, size: Vector3,
        basis: Basis, tex_name: String, tint: Color,
        rough := 0.8, metallic := 0.1) -> MeshInstance3D:
    var mi := add_tex_box(parent, centre, size, tex_name, tint, 0, false,
        0.34, rough, metallic, Vector3(size.x * 0.34, size.z * 0.34, 1.0))
    mi.transform.basis = basis
    var body := StaticBody3D.new()
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    shape.shape = box
    body.add_child(shape)
    body.position = centre
    body.transform.basis = basis
    parent.add_child(body)
    return mi

## Gable triangle (warehouse end walls above the eaves): prism mesh
## across z at fixed x, stepped invisible colliders behind it.
static func _gable(parent: Node3D, x: float, half_z: float,
        eave_y: float, ridge_y: float, tint: Color) -> void:
    var t := 0.18
    var a := Vector3(x - t, eave_y, -half_z)
    var b := Vector3(x - t, eave_y, half_z)
    var c := Vector3(x - t, ridge_y, 0)
    var a2 := a + Vector3(2 * t, 0, 0)
    var b2 := b + Vector3(2 * t, 0, 0)
    var c2 := c + Vector3(2 * t, 0, 0)
    var tris := [a, b, c, b2, a2, c2, a, c, c2, a, c2, a2,
        c, b, b2, c, b2, c2, b, a, a2, b, a2, b2]
    var verts := PackedVector3Array()
    var norms := PackedVector3Array()
    var uvs := PackedVector2Array()
    for i in range(0, tris.size(), 3):
        var n: Vector3 = (tris[i + 1] - tris[i]).cross(
            tris[i + 2] - tris[i]).normalized()
        for k in range(3):
            verts.append(tris[i + k])
            norms.append(n)
            uvs.append(Vector2(tris[i + k].z, tris[i + k].y) * 0.34)
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = verts
    arrays[Mesh.ARRAY_NORMAL] = norms
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    var mat: StandardMaterial3D = _tex_mat("warehouse_wall", tint,
        0.6, 0.35, Vector3.ONE).duplicate()
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    mesh.surface_set_material(0, mat)
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    parent.add_child(mi)
    for i in range(5):
        var f := (float(i) + 0.5) / 5.0
        var hz := half_z * (1.0 - f)
        _collide(parent, Vector3(x, eave_y + (ridge_y - eave_y) * f, 0),
            Vector3(0.36, (ridge_y - eave_y) / 5.0 + 0.05, hz * 2.0))

## Door apron/ramp platform: top y0.38 at the wall, sloping out to
## ground over `depth` (GLB warehouse aprons, every door).
static func _apron(parent: Node3D, wall_pt: Vector3, out_dir: Vector2,
        width: float, depth: float) -> void:
    var d := out_dir.normalized()
    var pitch := atan2(0.36, depth)
    var yaw := atan2(d.x, d.y)
    var centre := wall_pt + Vector3(d.x * depth / 2.0, 0.20,
        d.y * depth / 2.0)
    var slope_len := sqrt(depth * depth + 0.36 * 0.36)
    _slab(parent, centre, Vector3(width, 0.16, slope_len),
        Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch),
        "concrete", Color(0.82, 0.80, 0.76), 0.92, 0.0)
    for sgn in [-1, 1]:
        var side: Vector2 = Vector2(-d.y, d.x) * float(sgn) * (width / 2.0 - 0.06)
        add_box(parent, centre + Vector3(side.x, 0.10, side.y),
            Vector3(0.12, 0.20, depth), Color(0.92, 0.72, 0.16),
            yaw, false)

## Big measured crate (GLB 0451 family 2.57x1.47, stacks to y4.18):
## textured box + lid band + corner battens, real collision.
static func _big_crate(parent: Node3D, pos: Vector3, size: Vector3,
        rot_y := 0.0) -> void:
    var root := Node3D.new()
    root.position = pos
    root.rotation.y = rot_y
    parent.add_child(root)
    add_tex_box(root, Vector3(0, size.y / 2.0, 0), size, "wood_crate",
        Color(0.74, 0.66, 0.54), 0, true, 0.5, 0.9)
    add_box(root, Vector3(0, size.y - 0.07, 0),
        Vector3(size.x + 0.04, 0.14, size.z + 0.04),
        Color(0.52, 0.44, 0.34), 0, false)
    for sx in [-1, 1]:
        for sz in [-1, 1]:
            add_box(root, Vector3(sx * (size.x / 2.0 - 0.07),
                size.y / 2.0, sz * (size.z / 2.0 - 0.07)),
                Vector3(0.14, size.y, 0.14), Color(0.48, 0.40, 0.30),
                0, false)

static func _crate(parent: Node3D, pos: Vector3, size: float, rot_y := 0.0,
        tint := Color(0.64, 0.60, 0.54), collide := true) -> void:  # v1.8 weathered wood, was hot orange
    # v2.3.0 variety: deterministic per-crate weathering shade (same
    # crate every build) + a lid band so stacks read as lidded boxes.
    var h := absf(sin(pos.x * 12.9898 + pos.z * 78.233 + pos.y * 37.7))
    var shade := 0.86 + h * 0.26
    _mm_add("crate", pos + Vector3(0, size / 2.0, 0), Vector3(0, rot_y, 0),
        Vector3.ONE * size, tint * shade)
    if size >= 0.8:
        _mm_add("crate_band", pos + Vector3(0, size - 0.045, 0),
            Vector3(0, rot_y, 0), Vector3(size, 1.0, size),
            Color(shade, shade * 0.97, shade * 0.92))
    if collide:
        _collide(parent, pos + Vector3(0, size / 2.0, 0), Vector3.ONE * size, rot_y)

static func _barrel(parent: Node3D, pos: Vector3, tint: Color, collide := true) -> void:
    _mm_add("barrel", pos + Vector3(0, 0.55, 0), Vector3(0, randf() * TAU, 0),
        Vector3.ONE, tint)
    # v2.3.0: rolling ribs + inset lid, tinted off the barrel colour
    var dark := tint.darkened(0.30)
    for ry in [0.30, 0.80]:
        _mm_add("barrel_rib", pos + Vector3(0, ry, 0), Vector3.ZERO,
            Vector3.ONE, dark)
    _mm_add("barrel_lid", pos + Vector3(0, 1.105, 0), Vector3.ZERO,
        Vector3.ONE, tint.darkened(0.16))
    if collide:
        _collide(parent, pos + Vector3(0, 0.55, 0), Vector3(0.9, 1.1, 0.9))

static func _cone(pos: Vector3) -> void:
    _mm_add("cone", pos + Vector3(0, 0.30, 0), Vector3(0, randf() * TAU, 0))
    _mm_add("cone_base", pos + Vector3(0, 0.025, 0), Vector3(0, randf() * TAU, 0), Vector3.ONE, Color(0.78, 0.36, 0.14))

static func _tire_stack(parent: Node3D, pos: Vector3, count: int) -> void:
    # v2.3.0: TorusMesh lies flat around Y - the old PI/2 pitch stood
    # every tyre upright inside the stack. Flat now, slight offsets,
    # per-tyre wear shade; collision footprint unchanged.
    for i in range(count):
        var wear := randf_range(0.8, 1.35)
        _mm_add("tire", pos + Vector3(randf_range(-0.035, 0.035), 0.115 + i * 0.215,
            randf_range(-0.035, 0.035)), Vector3(0, randf() * TAU, 0),
            Vector3.ONE, Color(0.10 * wear, 0.10 * wear, 0.11 * wear))
    _collide(parent, pos + Vector3(0, 0.15 + count * 0.15, 0),
        Vector3(0.8, 0.3 + count * 0.3, 0.8))

static func _sandbag_wall(parent: Node3D, centre: Vector3, length: float, rot_y: float) -> void:
    var rows := 4
    var per_row := int(length / 0.58)
    var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
    var side := Vector3(fwd.z, 0, -fwd.x)
    for r in range(rows):
        var n := per_row - (1 if r == rows - 1 else 0)
        for i in range(n):
            var t := (float(i) - float(n - 1) / 2.0) * 0.58 + (0.14 if r % 2 else 0.0)
            var p := centre + side * t + Vector3(0, 0.16 + r * 0.24, 0)
            p += fwd * randf_range(-0.03, 0.03)
            # v2.3.0 variation: wider shade spread, occasional damp/dark
            # bag, slight size + yaw jitter so walls stop looking stamped
            var shade := randf_range(0.72, 1.12)
            var bag_col := Color(0.50 * shade, 0.52 * shade, 0.40 * shade)  # v1.8 khaki canvas
            if randf() < 0.14:
                bag_col = Color(0.30, 0.33, 0.25)
            _mm_add("sandbag", p, Vector3(randf_range(-0.05, 0.05),
                rot_y + randf_range(-0.13, 0.13), randf_range(-0.05, 0.05)),
                Vector3(randf_range(1.16, 1.34), randf_range(0.48, 0.56),
                    randf_range(0.80, 0.90)), bag_col)
    _collide(parent, centre + Vector3(0, 0.55, 0), Vector3(length, 1.1, 0.65), rot_y)

## Shipping container: corrugated body + door end + corner posts/rails.
## Footprint/collision identical to the v0.1 model it replaces.
static func _container(parent: Node3D, pos: Vector3, size: Vector3, colour: Color,
        door_dir := 1.0, rot_y := 0.0) -> void:
    # v2.4.0: optional yaw (measured diagonal / across-lane containers).
    # Built in a rotated root at local origin; MultiMesh dressing below
    # is placed in world space, so it is rotated around pos manually.
    if rot_y != 0.0:
        var root := Node3D.new()
        root.position = pos
        root.rotation.y = rot_y
        parent.add_child(root)
        _container_local(root, Vector3.ZERO, size, colour, door_dir, pos, rot_y)
        return
    _container_local(parent, pos, size, colour, door_dir, pos, 0.0)

static func _container_local(parent: Node3D, pos: Vector3, size: Vector3,
        colour: Color, door_dir: float, world_pos: Vector3, rot_y: float) -> void:
    var centre := pos + Vector3(0, size.y / 2.0, 0)
    add_tex_box(parent, centre, size, "container_side", colour, 0, true, 0.30, 0.64, 0.16,
        Vector3(size.x * 0.30, 1.0, 1.0))
    var dark := colour.darkened(0.35)
    # v4.1 realistic container hardware (Omer: basic/cartoon shapes khatam):
    # corner castings, bottom rail, vertical corrugation ribs proud of the
    # side walls, door locking rods + hinges + data plate. Footprint same.
    for sx in [-1, 1]:
        for sz in [-1, 1]:
            for sy in [0.10, size.y - 0.10]:
                add_box(parent, Vector3(pos.x + sx * (size.x / 2 - 0.02),
                    pos.y + sy, pos.z + sz * (size.z / 2 - 0.02)),
                    Vector3(0.20, 0.20, 0.20), dark.darkened(0.25), 0, false)
    for sz in [-1, 1]:
        add_box(parent, Vector3(pos.x, pos.y + 0.11,
            pos.z + sz * (size.z / 2 - 0.03)),
            Vector3(size.x, 0.22, 0.10), dark, 0, false)
        var ribs := maxi(4, int(size.x / 0.55))
        for ri in range(ribs + 1):
            var rx := pos.x - size.x / 2 + 0.28 + ri * (size.x - 0.56) / ribs
            add_box(parent, Vector3(rx, centre.y,
                pos.z + sz * (size.z / 2 + 0.015)),
                Vector3(0.09, size.y - 0.30, 0.05),
                colour.darkened(0.22), 0, false)  # Child R: rib contrast
    var door_x := pos.x + door_dir * (size.x / 2 + 0.09)
    for rz in [-0.78, -0.27, 0.27, 0.78]:
        add_cyl(parent, Vector3(door_x, centre.y, pos.z + rz * size.z / 2),
            0.028, size.y - 0.24, _mat(Color(0.42, 0.44, 0.46), 0.45),
            Vector3.ZERO, false, 8)
        add_box(parent, Vector3(door_x + door_dir * 0.05,
            pos.y + size.y * 0.42, pos.z + rz * size.z / 2),
            Vector3(0.05, 0.30, 0.07), dark.darkened(0.3), 0, false)
    for hz in [-0.92, 0.92]:
        for hy in [0.35, 0.65]:
            add_box(parent, Vector3(door_x, pos.y + size.y * hy,
                pos.z + hz * size.z / 2), Vector3(0.07, 0.22, 0.12),
                dark.darkened(0.3), 0, false)
    add_box(parent, Vector3(pos.x - size.x / 2 + 0.55, pos.y + 1.05,
        pos.z + size.z / 2 + 0.035), Vector3(0.42, 0.55, 0.02),
        Color(0.78, 0.79, 0.76), 0, false)
    # door end (thin panel proud of the body)
    add_tex_box(parent, Vector3(pos.x + door_dir * (size.x / 2.0 + 0.03), centre.y, pos.z),
        Vector3(0.07, size.y - 0.12, size.z - 0.12), "container_door", colour, 0,
        true, 0.4, 0.62, 0.16, Vector3(1, 1, 1))
    # corner posts + top rails
    for sx in [-1, 1]:
        for sz in [-1, 1]:
            add_box(parent, Vector3(pos.x + sx * (size.x / 2.0 - 0.09), centre.y,
                pos.z + sz * (size.z / 2.0 - 0.09)), Vector3(0.18, size.y, 0.18), dark, 0, false)
    for sz in [-1, 1]:
        add_box(parent, Vector3(pos.x, pos.y + size.y - 0.07, pos.z + sz * (size.z / 2.0 - 0.06)),
            Vector3(size.x, 0.14, 0.12), dark, 0, false)
    # v1.1 roof panel: was darkened(0.12)+metallic 0.5 = cream blow-out
    # in sun; real container roofs are dull, darker than the walls
    add_tex_box(parent, Vector3(pos.x, pos.y + size.y + 0.03, pos.z),
        Vector3(size.x - 0.1, 0.07, size.z - 0.1), "corrugated", colour.darkened(0.34),
        0, false, 0.3, 0.74, 0.10)
    # v0.6.0: original fleet numbers, rust weep streaks, chamfered top
    # edges and a fake-AO grime strip grounding the box (footprint same).
    # v4.7: hash WORLD pos signed + size (local pos is ZERO for rotated
    # containers -> every yard box read DY 2100; abs() made the indoor
    # rotational pair both DY 2122). All 16 map containers unique.
    var fh := int(round(world_pos.x * 10.0)) * 73 \
        + int(round(world_pos.z * 10.0)) * 149 \
        + int(round(world_pos.x * 10.0)) * int(round(world_pos.z * 10.0)) * 7 \
        + int(round(size.x * 10.0)) * 37
    var fleet := "DY %d" % (2100 + ((fh % 800) + 800) % 800)
    var type_code: String = ["22G1", "42G1", "45R1", "22U1"][absi(fh) % 4]
    var gross := "MAX %d KG" % (24000 + absi(fh / 7) % 7 * 1000)
    for sz in [-1, 1]:
        _label(parent, fleet, Vector3(pos.x - size.x / 2 + 1.15,
            pos.y + size.y - 0.42, pos.z + sz * (size.z / 2 + 0.04)),
            0 if sz > 0 else PI, 0.34, Color(0.95, 0.94, 0.90, 0.88))
        # v4.7 varied markings: ISO type code + gross weight, far end
        # Child R: type+gross one 2-line Label3D (was 2) -- 20 fewer
        # Label3D draws across the 10 containers, same read.
        _label(parent, type_code + "\n" + gross,
            Vector3(pos.x + size.x / 2 - 0.85,
            pos.y + size.y - 0.60, pos.z + sz * (size.z / 2 + 0.04)),
            0 if sz > 0 else PI, 0.23, Color(0.95, 0.94, 0.90, 0.78))
        for k in range(3):
            var sx_off := -size.x / 2 + 0.9 + k * (size.x - 1.8) / 2.0 \
                + sin(pos.x + k * 2.7) * 0.4
            _mm_add("streak", world_pos + Vector3(sx_off, size.y - 0.75,
                sz * (size.z / 2 + 0.025)).rotated(Vector3.UP, rot_y),
                Vector3(0, rot_y + (0 if sz > 0 else PI), 0), Vector3(0.42, 1.5, 1),
                Color(1, 1, 1, 0.8))
        _bevel(parent, Vector3(pos.x, pos.y + size.y - 0.02, pos.z + sz * (size.z / 2 - 0.02)),
            size.x - 0.1, 0, colour.darkened(0.08))
        if pos.y < 0.1:
            # v1.8 contact darkening under the box (shadow alone left
            # containers floating on bright concrete at noon angles)
            if sz > 0:
                _mm_add("splat", world_pos + Vector3(0, 0.048, 0),
                    Vector3(0, rot_y, 0), Vector3(size.x + 0.9, 1, size.z + 0.9),
                    Color(0.07, 0.07, 0.07, 0.34))
            _mm_add("ao_strip", world_pos + Vector3(0, 0.30,
                sz * (size.z / 2 + 0.03)).rotated(Vector3.UP, rot_y),
                Vector3(0, rot_y + (0 if sz > 0 else PI), 0), Vector3(size.x, 0.6, 1),
                Color(1, 1, 1, 0.85))

## v4.1 L-container ramp/slide: steel wedge both arms — daud kar bhi
## chadho, slide kar ke bhi (slope ~29 deg, floor_max 50 deg ke andar).
## top_edge = container roof edge point; dir = horizontal downhill dir.
static func _ramp(parent: Node3D, top_edge: Vector3, dir: Vector2,
        width := 1.9, height := 2.6, run := 4.6) -> void:
    var d := dir.normalized()
    var side := Vector2(-d.y, d.x)
    var yaw := atan2(d.x, d.y)
    var slope_len := sqrt(run * run + height * height)
    var pitch := atan2(height, run)
    var centre := top_edge + Vector3(d.x * run / 2, -height / 2, d.y * run / 2)
    # sloped steel plate (visual + rotated collider, same transform)
    var plate := add_tex_box(parent, centre, Vector3(width, 0.14, slope_len),
        "corrugated", Color(0.32, 0.34, 0.36), 0, false, 0.5, 0.62, 0.35)  # Child R: darker steel, was pale
    plate.transform.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
    var body := StaticBody3D.new()
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(width, 0.30, slope_len)
    shape.shape = box
    body.add_child(shape)
    body.position = centre + Vector3(0, -0.06, 0)
    body.transform.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
    parent.add_child(body)
    # grip strips across the slope + side skirts (triangle cheeks as
    # stepped boxes, grounded look, no extra collision)
    for i in range(7):
        var t := (float(i) + 0.5) / 7.0
        var gp := top_edge + Vector3(d.x * run * t, -height * t + 0.10,  # Child R: strips were half-buried in the 0.14 plate
            d.y * run * t)
        var strip := add_box(parent, gp, Vector3(width - 0.12, 0.035, 0.16),
            Color(0.42, 0.36, 0.20), 0, false)  # Child R: muted grip paint (0.55 still read toy yellow in sun)
        strip.transform.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
    for sgn in [-1, 1]:
        for i in range(9):  # Child R: 5 steps read as sawtooth stairs; 9 = smoother cheek (merged, no extra draws)
            var t2 := (float(i) + 0.5) / 9.0
            var hh := height * (1.0 - t2)
            var cp: Vector3 = top_edge + Vector3(d.x * run * t2, -height / 2,
                d.y * run * t2) + Vector3(side.x, 0, side.y) * sgn * (width / 2)
            add_box(parent, Vector3(cp.x, hh / 2, cp.z),
                Vector3(0.08, hh, run / 9 + 0.04), Color(0.28, 0.30, 0.32),
                yaw, false)

## Train carriage on its track bed (same footprint as v0.1).
static func _carriage(parent: Node3D, pos: Vector3, colour: Color,
        rot_y := 0.0, length_scale := 1.0, width_scale := 1.0,
        height_scale := 1.0) -> void:
    # GLB train 13.86x3.43: yaw + axis scales on the 12x2.6 carriage.
    if rot_y != 0.0 or length_scale != 1.0:
        var root := Node3D.new()
        root.position = pos
        root.rotation.y = rot_y
        root.scale = Vector3(length_scale, height_scale, width_scale)
        parent.add_child(root)
        _carriage_local(root, Vector3.ZERO, colour, pos, rot_y,
            length_scale, width_scale)
        return
    _carriage_local(parent, pos, colour, pos, 0.0, 1.0, 1.0)

static func _carriage_local(parent: Node3D, pos: Vector3, colour: Color,
        world_pos: Vector3, rot_y: float, length_scale: float,
        width_scale := 1.0) -> void:
    var size := Vector3(12, 2.9, 2.6)
    var centre := pos + Vector3(0, size.y / 2.0, 0)
    # track: sleepers (batched) + steel rails
    for i in range(19):
        _mm_add("sleeper", world_pos + Vector3((-6.3 + i * 0.7) * length_scale,
            0.10 - pos.y, 0).rotated(Vector3.UP, rot_y),
            Vector3(0, rot_y, 0), Vector3.ONE, Color(0.44, 0.36, 0.28))
    for sz in [-0.75, 0.75]:
        add_box(parent, Vector3(pos.x, 0.19, pos.z + sz), Vector3(13.6, 0.09, 0.09),
            Color(0.55, 0.57, 0.60), 0, false)
    add_tex_box(parent, centre, size, "corrugated", colour, 0, true, 0.30, 0.5, 0.55,
        Vector3(size.x * 0.30, 1.0, 1.0))
    # window band both sides + livery stripe
    for sz in [-1, 1]:
        add_tex_box(parent, Vector3(pos.x, pos.y + 2.05, pos.z + sz * (size.z / 2.0 + 0.02)),
            Vector3(10.6, 0.85, 0.05), "window", Color(0.9, 0.95, 1.0), 0, false, 0.5, 0.25, 0.4,
            Vector3(9, 1, 1))
        add_box(parent, Vector3(pos.x, pos.y + 1.42, pos.z + sz * (size.z / 2.0 + 0.02)),
            Vector3(11.9, 0.20, 0.05), Color(0.92, 0.72, 0.16), 0, false)
    # curved roof (half-cylinder), underframe, bogies
    var roof := add_cyl(parent, Vector3(pos.x, pos.y + size.y - 0.28, pos.z), 1.32, 11.9,
        _tex_mat("roof_metal", Color(0.52, 0.54, 0.57), 0.72, 0.14, Vector3(4, 1, 1)),
        Vector3(0, 0, PI / 2), false, 24)
    roof.scale = Vector3(0.42, 1, 1)  # local X maps to world Y after rotZ
    add_box(parent, Vector3(pos.x, pos.y + 0.12, pos.z), Vector3(11.4, 0.28, 2.1),
        Color(0.16, 0.16, 0.18), 0, false)
    for sx in [-4.2, 4.2]:
        add_box(parent, Vector3(pos.x + sx, 0.28, pos.z), Vector3(2.4, 0.42, 1.9),
            Color(0.13, 0.13, 0.15), 0, false)
        for wx in [-0.75, 0.75]:
            for wz in [-0.78, 0.78]:
                add_cyl(parent, Vector3(pos.x + sx + wx, 0.34, pos.z + wz), 0.34, 0.12,
                    _mat(Color(0.20, 0.20, 0.22), 0.45), Vector3(PI / 2, 0, 0), false, 16)
    # v0.6.0 train detail: side ribs, sliding-door outline, couplers,
    # end handrails, fleet number + rust weep under the window band.
    var rib_col := colour.darkened(0.18)
    for sz in [-1, 1]:
        for i in range(10):
            add_box(parent, Vector3(pos.x - 5.4 + i * 1.2, pos.y + 1.05,
                pos.z + sz * (size.z / 2 + 0.02)), Vector3(0.10, 2.1, 0.05),
                rib_col, 0, false)
        add_box(parent, Vector3(pos.x + 3.4, pos.y + 1.35, pos.z + sz * (size.z / 2 + 0.03)),
            Vector3(1.7, 2.3, 0.05), colour.darkened(0.28), 0, false)  # door
        add_box(parent, Vector3(pos.x + 3.4, pos.y + 2.05, pos.z + sz * (size.z / 2 + 0.06)),
            Vector3(1.3, 0.7, 0.04), Color(0.16, 0.20, 0.24), 0, false)  # door window
        _label(parent, "DYF 118", Vector3(pos.x - 4.4, pos.y + 0.82,
            pos.z + sz * (size.z / 2 + 0.06)), 0 if sz > 0 else PI, 0.36,
            Color(1, 1, 1, 0.9))
        for k in range(4):
            _mm_add("streak", world_pos + Vector3((-4.5 + k * 3.0) * length_scale,
                1.15, sz * (size.z / 2 + 0.045)).rotated(Vector3.UP, rot_y),
                Vector3(0, rot_y + (0 if sz > 0 else PI), 0), Vector3(0.36, 1.1, 1),
                Color(1, 1, 1, 0.65))
        _mm_add("ao_strip", world_pos + Vector3(0, 0.30 - pos.y,
            sz * (size.z / 2 + 0.03)).rotated(Vector3.UP, rot_y),
            Vector3(0, rot_y + (0 if sz > 0 else PI), 0),
            Vector3((size.x - 0.4) * length_scale, 0.6, 1),
            Color(1, 1, 1, 0.8))
    for sx in [-1, 1]:
        add_box(parent, Vector3(pos.x + sx * (size.x / 2 + 0.35), pos.y + 0.55, pos.z),
            Vector3(0.7, 0.22, 0.3), Color(0.18, 0.18, 0.20), 0, false)  # coupler
        for rz in [-0.9, 0.9]:
            add_cyl(parent, Vector3(pos.x + sx * (size.x / 2 + 0.08), pos.y + 1.5,
                pos.z + rz), 0.03, 1.9, _mat(Color(0.62, 0.64, 0.66), 0.4),
                Vector3.ZERO, false, 8)  # handrail
    # v2.3.0 carriage detail (visual only, footprint/collision same):
    # bogie side frames + springs + axle boxes, underframe pipe run,
    # door track + step, end ladders to the roof, brake wheel, buffer
    # discs, tail lamps, roof walkway + vents, oil under the bogies.
    # Tier-gated HD+ / shadow-off (phone perf, see DETAIL_MIN_TIER).
    _ctx_min_tier = DETAIL_MIN_TIER
    var dark_steel := Color(0.15, 0.15, 0.17)
    for sx in [-4.2, 4.2]:
        for sz in [-1, 1]:
            add_box(parent, Vector3(pos.x + sx, 0.34, pos.z + sz * 0.98),
                Vector3(2.3, 0.34, 0.10), dark_steel, 0, false)  # bogie frame
            for wx in [-0.75, 0.75]:
                add_box(parent, Vector3(pos.x + sx + wx, 0.34, pos.z + sz * 1.02),
                    Vector3(0.34, 0.34, 0.12), Color(0.22, 0.22, 0.24), 0, false)
                add_cyl(parent, Vector3(pos.x + sx + wx, 0.52, pos.z + sz * 0.98),
                    0.09, 0.22, _mat(Color(0.34, 0.35, 0.37), 0.45),
                    Vector3.ZERO, false, 8)  # spring
        _mm_add("splat", world_pos + Vector3(sx * length_scale, 0.145 - pos.y,
            0).rotated(Vector3.UP, rot_y),
            Vector3(0, rot_y + sx, 0), Vector3(3.0, 1, 2.6), Color(0.07, 0.07, 0.08, 0.55))
    for sz in [-1, 1]:
        add_cyl(parent, Vector3(pos.x, pos.y + 0.30, pos.z + sz * (size.z / 2 + 0.05)),
            0.045, 11.2, _mat(Color(0.36, 0.37, 0.39), 0.45),
            Vector3(0, 0, PI / 2), false, 8)  # brake pipe
        add_box(parent, Vector3(pos.x + 3.4, pos.y + 2.62, pos.z + sz * (size.z / 2 + 0.05)),
            Vector3(3.4, 0.09, 0.07), dark_steel, 0, false)  # door track
        add_box(parent, Vector3(pos.x + 3.4, 0.30, pos.z + sz * (size.z / 2 + 0.15)),
            Vector3(1.5, 0.07, 0.28), Color(0.28, 0.29, 0.31), 0, false)  # door step
        _scar_cluster(world_pos + Vector3(-1.5 * length_scale, 1.0,
            sz * (size.z / 2 + 0.03)).rotated(Vector3.UP, rot_y),
            rot_y + (0.0 if sz > 0 else PI), 5.0 * length_scale, 1.2, 6)
    for sx in [-1, 1]:  # end ladder + brake wheel + buffers + tail lamp
        var ex: float = pos.x + sx * (size.x / 2 + 0.14)
        for rz in [-0.28, 0.28]:
            add_cyl(parent, Vector3(ex, pos.y + 1.55, pos.z - 0.85 + rz), 0.028, 3.1,
                _mat(Color(0.55, 0.57, 0.59), 0.4), Vector3.ZERO, false, 6)
        for i in range(8):
            add_cyl(parent, Vector3(ex, pos.y + 0.35 + i * 0.38, pos.z - 0.85),
                0.022, 0.56, _mat(Color(0.55, 0.57, 0.59), 0.4),
                Vector3(PI / 2, 0, 0), false, 6)
        var wheel := MeshInstance3D.new()
        var wm := TorusMesh.new()
        wm.inner_radius = 0.20; wm.outer_radius = 0.26
        wm.rings = 10; wm.ring_segments = 5
        wm.material = _mat(Color(0.58, 0.24, 0.18), 0.5)
        wheel.mesh = wm
        wheel.position = Vector3(ex, pos.y + 1.85, pos.z + 0.85)
        wheel.rotation.z = PI / 2
        _stamp_detail(wheel, false)
        parent.add_child(wheel)
        add_cyl(parent, Vector3(ex, pos.y + 1.85, pos.z + 0.85), 0.035, 0.30,
            _mat(dark_steel, 0.45), Vector3(0, 0, PI / 2), false, 8)
        for rz in [-0.85, 0.85]:
            add_cyl(parent, Vector3(pos.x + sx * (size.x / 2 + 0.30), pos.y + 0.62,
                pos.z + rz), 0.21, 0.10, _mat(Color(0.30, 0.31, 0.33), 0.4),
                Vector3(0, 0, PI / 2), false, 14)  # buffer disc
        var tail := add_box(parent, Vector3(ex, pos.y + 2.55, pos.z + 1.05),
            Vector3(0.08, 0.16, 0.16), Color(0.85, 0.20, 0.14), 0, false)
        tail.material_override = _emit_mat(Color(0.85, 0.20, 0.14), 0.8)
        tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for i in range(9):  # roof walkway planks
        add_box(parent, Vector3(pos.x - 4.8 + i * 1.2, pos.y + size.y + 0.30, pos.z),
            Vector3(1.05, 0.05, 0.62), Color(0.36, 0.30, 0.23), 0, false)
    for vx in [-3.2, 0.0, 3.2]:  # roof vents
        add_cyl(parent, Vector3(pos.x + vx, pos.y + size.y + 0.42, pos.z + 0.72),
            0.17, 0.30, _mat(Color(0.50, 0.52, 0.54), 0.5), Vector3.ZERO, false, 10)
    _ctx_min_tier = 0
    _label(parent, "DY FREIGHT", Vector3(pos.x, pos.y + 0.85, pos.z + size.z / 2.0 + 0.06),
        0, 0.42, Color(1, 1, 1, 0.9))

static func _jersey_barrier(parent: Node3D, pos: Vector3, rot_y: float) -> void:
    add_tex_box(parent, pos + Vector3(0, 0.28, 0), Vector3(2.2, 0.56, 0.62),
        "concrete", Color(0.95, 0.94, 0.92), rot_y, true, 0.5)
    add_tex_box(parent, pos + Vector3(0, 0.82, 0), Vector3(2.2, 0.52, 0.34),
        "hazard", Color.WHITE, rot_y, true, 0.5, 0.7, 0, Vector3(2.2, 0.55, 1))
    # v2.3.0: lifting loops, amber reflectors, base grime + scars
    # (tier-gated HD+ / shadow-off, see DETAIL_MIN_TIER)
    _ctx_min_tier = DETAIL_MIN_TIER
    var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
    var side := Vector3(fwd.z, 0, -fwd.x)
    for off in [-0.7, 0.7]:
        add_box(parent, pos + side * off + Vector3(0, 1.13, 0),
            Vector3(0.07, 0.12, 0.16), Color(0.30, 0.31, 0.33), rot_y, false)
    for s in [-1, 1]:
        for off in [-0.85, 0.85]:
            var refl := add_box(parent,
                pos + side * off + fwd * (s * 0.185) + Vector3(0, 0.95, 0),
                Vector3(0.16, 0.07, 0.03), Color(0.92, 0.48, 0.16), rot_y, false)
            refl.material_override = _emit_mat(Color(0.92, 0.48, 0.16), 0.35)
        _mm_add("ao_strip", pos + fwd * (s * 0.33) + Vector3(0, 0.20, 0),
            Vector3(0, rot_y + (0.0 if s > 0 else PI), 0), Vector3(2.2, 0.4, 1),
            Color(1, 1, 1, 0.8))
    _scar_cluster(pos + Vector3(0, 0.55, 0), rot_y, 1.7, 0.7, 5, 0.34)
    _ctx_min_tier = 0

static func _pallet(parent: Node3D, pos: Vector3, rot_y: float, stacked := 1) -> void:
    var prev_tier := _ctx_min_tier
    var prev_shadow := _ctx_shadow_off
    _ctx_min_tier = 0  # collision-bearing: never tier-hidden
    _ctx_shadow_off = true
    # v2.3.0: slatted deck (5 boards + 3 stringers) instead of a solid
    # slab; footprint/collision identical.
    var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
    var side := Vector3(fwd.z, 0, -fwd.x)
    for i in range(stacked):
        var y := 0.09 + i * 0.16
        var tone := 0.88 + 0.1 * float(i % 2)
        for b in range(5):
            var off := -0.48 + float(b) * 0.24
            add_tex_box(parent, pos + fwd * off + Vector3(0, y, 0),
                Vector3(1.5, 0.035, 0.17), "wood_plank",
                Color(0.92, 0.88, 0.82) * tone, rot_y, false, 0.7)
        for s_off in [-0.62, 0.0, 0.62]:
            add_box(parent, pos + side * s_off + Vector3(0, y - 0.055, 0),
                Vector3(0.14, 0.08, 1.14), Color(0.34, 0.27, 0.19), rot_y, false)
    _collide(parent, pos + Vector3(0, 0.08 * stacked, 0),
        Vector3(1.5, 0.16 * stacked, 1.2), rot_y)
    _ctx_min_tier = prev_tier
    _ctx_shadow_off = prev_shadow

## v2.3.0 bullet-scar / scuff cluster on a vertical face. `centre` is
## on the face plane, rot_y faces outward (+Z local); scars sit 1.5 cm
## proud of the surface, batched into the scar MultiMesh (1 draw).
static func _scar_cluster(centre: Vector3, rot_y: float, width: float,
        height: float, count: int, face_off := 0.015) -> void:
    var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
    var side := Vector3(fwd.z, 0, -fwd.x)
    var rng := RandomNumberGenerator.new()
    rng.seed = int(absf(centre.x * 131.0 + centre.z * 57.0 + centre.y * 911.0)) + 7
    for i in range(count):
        var p := centre + side * rng.randf_range(-width / 2.0, width / 2.0) \
            + fwd * face_off + Vector3(0, rng.randf_range(-height / 2.0, height / 2.0), 0)
        var s := rng.randf_range(0.10, 0.30)
        _mm_add("scar", p, Vector3(0, rot_y, rng.randf() * TAU),
            Vector3(s, s * rng.randf_range(0.7, 1.3), 1),
            Color(0.16, 0.15, 0.14, rng.randf_range(0.55, 0.95)))

## v2.3.0 original-text wall sign: steel plate + label (range-culled
## by _label), flat on an existing wall, no collision, no footprint.
static func _sign(parent: Node3D, text: String, pos: Vector3, rot_y: float,
        plate_w: float, plate_col := Color(0.16, 0.18, 0.20),
        text_col := Color(0.96, 0.90, 0.72), text_h := 0.30) -> void:
    var prev_tier := _ctx_min_tier
    _ctx_min_tier = DETAIL_MIN_TIER
    var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
    add_box(parent, pos, Vector3(plate_w, text_h * 1.9, 0.05), plate_col, rot_y, false)
    _label(parent, text, pos + fwd * 0.045, rot_y, text_h, text_col)
    _ctx_min_tier = prev_tier

## v2.3.0 sagging cable between two overhead points (segmented thin
## cylinders, merged; overhead only, never in a route).
static func _cable(parent: Node3D, a: Vector3, b: Vector3, sag := 0.35) -> void:
    var prev_tier := _ctx_min_tier
    _ctx_min_tier = DETAIL_MIN_TIER
    var segs := 6
    var prev := a
    for i in range(1, segs + 1):
        var t := float(i) / float(segs)
        var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
        var d := p - prev
        if d.length() > 0.01:
            var mid := (prev + p) / 2.0
            var cyl := add_cyl(parent, mid, 0.022, d.length(),
                _mat(Color(0.13, 0.13, 0.14), 0.7), Vector3.ZERO, false, 5)
            # manual basis (build may run on a detached subtree)
            var up := Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.FORWARD
            cyl.transform = Transform3D(
                Basis.looking_at(d.normalized(), up)
                    * Basis.from_euler(Vector3(PI / 2.0, 0, 0)), mid)
            cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        prev = p
    _ctx_min_tier = prev_tier

## v2.3.0 fire extinguisher against a wall (small collision box so it
## is not walk-through; placed clear of door corridors by callers).
static func _extinguisher(parent: Node3D, pos: Vector3, rot_y: float) -> void:
    var prev_tier := _ctx_min_tier
    var prev_shadow := _ctx_shadow_off
    _ctx_min_tier = 0  # collision-bearing: never tier-hidden
    _ctx_shadow_off = true
    add_cyl(parent, pos + Vector3(0, 0.30, 0), 0.085, 0.52,
        _mat(Color(0.62, 0.16, 0.12), 0.45), Vector3.ZERO, false, 12)
    add_cyl(parent, pos + Vector3(0, 0.60, 0), 0.030, 0.10,
        _mat(Color(0.20, 0.20, 0.22), 0.4), Vector3.ZERO, false, 8)
    var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
    add_box(parent, pos + fwd * 0.09 + Vector3(0, 0.34, 0),
        Vector3(0.10, 0.16, 0.02), Color(0.92, 0.90, 0.84), rot_y, false)
    _collide(parent, pos + Vector3(0, 0.32, 0), Vector3(0.22, 0.64, 0.22), rot_y)
    _ctx_min_tier = prev_tier
    _ctx_shadow_off = prev_shadow

static func _floodlight_pole(parent: Node3D, pos: Vector3, face_centre: bool) -> void:
    add_cyl(parent, pos + Vector3(0, 3.4, 0), 0.09, 6.8,
        _mat(Color(0.36, 0.38, 0.40), 0.45), Vector3.ZERO, true, 10)
    add_box(parent, pos + Vector3(0, 0.25, 0), Vector3(0.7, 0.5, 0.7),
        Color(0.45, 0.44, 0.42), 0, true)
    var dir := (Vector3.ZERO - pos).normalized() if face_centre else Vector3.FORWARD
    var head_pos := pos + Vector3(0, 6.9, 0) + dir * 0.35
    var head := add_box(parent, head_pos, Vector3(1.15, 0.34, 0.22),
        Color(0.18, 0.19, 0.21), atan2(dir.x, dir.z), false)
    head.rotation.x = -0.35
    for off in [-0.36, 0.0, 0.36]:
        var side := Vector3(dir.z, 0, -dir.x)
        var lamp := add_box(parent, head_pos + side * off + dir * 0.13 + Vector3(0, -0.03, 0),
            Vector3(0.30, 0.24, 0.04), Color(1, 0.95, 0.82), atan2(dir.x, dir.z), false)
        lamp.material_override = _emit_mat(Color(1.0, 0.93, 0.76), 1.1)
        lamp.rotation.x = -0.35

static var _shaft_mat: StandardMaterial3D
static func _light_shaft(parent: Node3D, pos: Vector3, tilt: float) -> void:
    # Fake volumetric shaft from the window band (Compatibility has no
    # volumetrics): one additive quad, tier-gated via gfx_decor.
    if _shaft_mat == null:
        _shaft_mat = StandardMaterial3D.new()
        _shaft_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        _shaft_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        _shaft_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        _shaft_mat.albedo_texture = load(TEX + "fx_soft.png")
        _shaft_mat.albedo_color = Color(1.0, 0.92, 0.74, 0.20)  # v1.8 shafts read against darker interior
        _shaft_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
        _shaft_mat.disable_fog = true
    var mi := MeshInstance3D.new()
    var quad := QuadMesh.new()
    quad.size = Vector2(11.0, 3.6)
    quad.material = _shaft_mat
    mi.mesh = quad
    mi.position = pos
    mi.rotation.x = tilt
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.add_to_group("gfx_decor")
    mi.set_meta("min_tier", 1)
    parent.add_child(mi)

static func _floor_glow(parent: Node3D, pos: Vector3, size: Vector2, alpha: float) -> void:
    var mi := MeshInstance3D.new()
    var quad := QuadMesh.new()
    quad.size = size
    quad.orientation = PlaneMesh.FACE_Y
    var m := StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    m.albedo_texture = load(TEX + "fx_soft.png")
    m.albedo_color = Color(1.0, 0.94, 0.78, alpha)
    m.disable_fog = true
    quad.material = m
    mi.mesh = quad
    mi.position = pos
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.add_to_group("gfx_decor")
    mi.set_meta("min_tier", 1)
    parent.add_child(mi)

static func _hanging_lamp(parent: Node3D, pos: Vector3, with_light: bool, min_tier := 1) -> void:
    add_cyl(parent, pos + Vector3(0, 0.35, 0), 0.02, 0.7, _mat(Color(0.15, 0.15, 0.16)),
        Vector3.ZERO, false, 6)
    add_cyl(parent, pos, 0.34, 0.26, _mat(Color(0.20, 0.34, 0.30), 0.4),
        Vector3.ZERO, false, 18, 0.10)
    var bulb := add_cyl(parent, pos + Vector3(0, -0.10, 0), 0.11, 0.10,
        _emit_mat(Color(1.0, 0.88, 0.66), 2.2), Vector3.ZERO, false, 12)
    bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if with_light:
        var omni := OmniLight3D.new()
        omni.position = pos + Vector3(0, -0.25, 0)
        omni.light_color = Color(1.0, 0.87, 0.68)
        omni.light_energy = 1.7
        omni.omni_range = 11.0
        omni.omni_attenuation = 1.25
        omni.shadow_enabled = false
        omni.add_to_group("gfx_tier_light")
        omni.set_meta("min_tier", min_tier)
        parent.add_child(omni)

# ---------------------------------------------------------------- build
## v1.3.0: build is split into stages so the loading screen can run
## one stage per frame (build_chunked) instead of paying the whole
## ~1.8 s map build inside the match-start frame. build() keeps the
## old synchronous behaviour for sim/dev/LAN-direct paths; both run
## the identical stage list, so geometry is unchanged.
static func _build_begin() -> Dictionary:
    _mm.clear()
    _mat_cache.clear()
    _ctx_min_tier = 0
    _ctx_shadow_off = false
    return {"concrete_tint": Color(1.05, 1.05, 1.0),  # v1.5 less yellow, PUBG warm-grey concrete
        "spawns": {0: [], 1: []}, "hut_bounds": {}, "cont_colours": []}

static func _stages() -> Array:
    return [_stage_ground, _stage_perimeter, _stage_backdrop, _stage_props,
        _stage_huts, _stage_rack_guns, _stage_warehouse, _stage_yards,
        _stage_sheds, _stage_detail, _stage_finish]

static func stage_labels() -> Array:
    return ["Zameen taiyaar…", "Deewaren khari…", "Background saj raha hai…",
        "Props lag rahe hain…", "Spawn building…", "Spawn taiyaar…",
        "Warehouse…",
        "Container yard…", "Sheds aur props…", "Detail saj raha hai…",
        "Map finalize…"]

## Stages may return false to be re-run next frame (time-sliced
## merge, one hut per call); void/true means the stage is done.
static func build(parent: Node3D) -> Dictionary:
    var st := _build_begin()
    st["merge_budget_ms"] = 1.0e9
    for stage in _stages():
        var guard := 0  # v4.5 hang audit: bounded, see _merge_static
        while stage.call(parent, st) == false:
            guard += 1
            if guard > 100000:
                push_error("[MAP] build stage made no progress, aborting stage")
                break
    return _build_result(st)

## Chunked build for the loading screen: one stage slice per frame,
## with progress(fraction, label) after each slice so the bar/tips
## keep moving. Caller awaits this; the built subtree can then be
## handed to the match as-is (no rebuild at match start).
static func build_chunked(parent: Node3D, progress := Callable()) -> Dictionary:
    var st := _build_begin()
    var stages := _stages()
    var labels := stage_labels()
    var tree := Engine.get_main_loop() as SceneTree
    var t0 := Time.get_ticks_usec()
    var worst := 0.0
    var slices := 0
    for i in range(stages.size()):
        st["progress_cb"] = progress
        st["progress_lo"] = float(i) / float(stages.size())
        st["progress_hi"] = float(i + 1) / float(stages.size())
        var done := false
        var stage_t0 := Time.get_ticks_usec()
        var stage_worst := 0.0
        while not done:
            var s0 := Time.get_ticks_usec()
            done = stages[i].call(parent, st) != false
            var ms := (Time.get_ticks_usec() - s0) / 1000.0
            worst = maxf(worst, ms)
            stage_worst = maxf(stage_worst, ms)
            slices += 1
            if progress.is_valid() and done:
                progress.call(float(i + 1) / float(stages.size()), labels[i])
            if tree:
                await tree.process_frame
        print("[MAP] stage ", i, " ", labels[i], " ms=",
            snappedf((Time.get_ticks_usec() - stage_t0) / 1000.0, 0.1),
            " worst_slice_ms=", snappedf(stage_worst, 0.1))
    print("[MAP] chunked build ms=",
        snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1),
        " slices=", slices, " worst_slice_ms=", snappedf(worst, 0.1))
    return _build_result(st)

static func _build_result(st: Dictionary) -> Dictionary:
    return {
        "spawns": st["spawns"],
        "hut_bounds": st["hut_bounds"],
        "lmg_pos": Vector3(0, 0.73, 0),
        "lanes": [-19.0, 0.0, 19.0],
    }

## v2.3.0 MAP DETAIL PASS (PUBG-Warehouse density comparison).
## Visual layer only: no gameplay geometry moved/resized, no lane or
## route blockage. Everything is merged primitives / MultiMesh /
## range-culled labels; new floor props sit against walls/corners
## with real collision, the rest is flat on existing surfaces or
## overhead. Original text/art throughout.
static func _stage_detail(parent: Node3D, st: Dictionary) -> void:
    # Light detail only: door lamps, exit signs, wall-base AO.
    _ctx_min_tier = DETAIL_MIN_TIER
    _ctx_shadow_off = true
    for s in [-1, 1]:
        var lamp := add_box(parent, Vector3(s * 12.35, 3.85, -3.4),
            Vector3(0.10, 0.16, 0.34), Color(1.0, 0.90, 0.68), 0, false)
        lamp.material_override = _emit_mat(Color(1.0, 0.88, 0.62), 0.9)
        lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        _sign(parent, "EXIT", Vector3(s * 11.55, 4.35, 0), -s * PI / 2,
            1.3, Color(0.14, 0.38, 0.20), Color(0.92, 0.98, 0.92), 0.34)
        _extinguisher(parent, Vector3(s * 11.35, 0.38, 3.6), -s * PI / 2)
        _mm_add("ao_strip", Vector3(0, 0.34, s * 10.92),
            Vector3(0, 0 if s > 0 else PI, 0), Vector3(23.8, 0.68, 1),
            Color(1, 1, 1, 0.8))
        _mm_add("ao_strip", Vector3(s * 12.25, 0.34, 0),
            Vector3(0, s * PI / 2, 0), Vector3(21.2, 0.68, 1),
            Color(1, 1, 1, 0.8))
    _ctx_min_tier = 0
    _ctx_shadow_off = false

static func _stage_finish(parent: Node3D, st: Dictionary) -> bool:
    if not st.has("merge_phase"):
        _mm_flush(parent)
    return _merge_slice(parent, st)


static func _stage_ground(parent: Node3D, st: Dictionary) -> void:
    var concrete_tint: Color = st["concrete_tint"]
    EnvironmentSetup.install(parent)
    # outer grass/dirt apron (reference: green surround), then the
    # concrete yard as a flat polygon fan matching BOUNDARY exactly.
    add_tex_box(parent, Vector3(0, -0.55, 0), Vector3(900, 0.5, 900), "grass",
        Color(0.38, 0.52, 0.34), 0, false, 0.1, 1.0, 0, Vector3(90, 90, 1))  # Child R: cooler green, was brown-olive
    var verts := PackedVector3Array()
    var norms := PackedVector3Array()
    var uvs := PackedVector2Array()
    var idx := PackedInt32Array()
    verts.append(Vector3(0, 0.0, 0)); norms.append(Vector3.UP); uvs.append(Vector2.ZERO)
    for v in BOUNDARY:
        verts.append(Vector3(v.x, 0.0, v.y)); norms.append(Vector3.UP)
        uvs.append(Vector2(v.x, v.y) * 0.2)
    for i in range(BOUNDARY.size()):
        idx.append_array([0, 1 + i, 1 + (i + 1) % BOUNDARY.size()])  # Child M: upward winding (was down: slab culled + dark)
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = verts
    arrays[Mesh.ARRAY_NORMAL] = norms
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = idx
    var slab := MeshInstance3D.new()
    var slab_mesh := ArrayMesh.new()
    slab_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    # Child M: fan winding faces down in Godot -- without cull-off
    # the slab was invisible and the yard read as dark grass apron.
    var slab_mat: StandardMaterial3D = _tex_mat("concrete", concrete_tint, 0.92, 0, Vector3.ONE).duplicate()
    slab_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    slab_mat.albedo_color = Color(1.16, 1.14, 1.08)  # Child R: was 1.38 blown near-white, texture/joints washed out; still light open concrete
    slab_mesh.surface_set_material(0, slab_mat)
    slab.mesh = slab_mesh
    slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(slab)
    _collide(parent, Vector3(0, -0.25, 0), Vector3(W + 8, 0.5, D + 8))
    # Child M: reference ground is one clean open slab -- no lane
    # bands, grass tongues, splats, puddles, cracks or tyre marks
    # (they made the yard read bhara/rush). Only faint slab joints.
    for i in range(13):
        var jx := -48.0 + i * 8.0
        _mm_add("joint", Vector3(jx, 0.012, 0), Vector3(0, PI / 2, 0),
            Vector3(58, 1, 1), Color(0.34, 0.33, 0.31))
    for i in range(9):
        var jz := -32.0 + i * 8.0
        _mm_add("joint", Vector3(0, 0.012, jz), Vector3.ZERO,
            Vector3(92, 1, 1), Color(0.34, 0.33, 0.31))

static func _stage_perimeter(parent: Node3D, st: Dictionary) -> void:
    var concrete_tint: Color = st["concrete_tint"]
    # v2.4.0 hexagonal boundary: low block wall + coping + chain-link on
    # every polygon segment; tall invisible collision on the same line
    # so no roof jump can leave the map.
    var wall_tint := Color(0.74, 0.70, 0.65)
    var fence_mat := StandardMaterial3D.new()
    fence_mat.albedo_texture = load(TEX + "chainlink.png")
    fence_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    fence_mat.alpha_scissor_threshold = 0.4
    fence_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    fence_mat.metallic = 0.6
    fence_mat.roughness = 0.45
    for i in range(BOUNDARY.size()):
        var a: Vector2 = BOUNDARY[i]
        var b: Vector2 = BOUNDARY[(i + 1) % BOUNDARY.size()]
        var mid := (a + b) / 2.0
        var seg := b - a
        var seg_len := seg.length()
        var rot_y := atan2(seg.x, seg.y) + PI / 2.0
        # Omer border rule on the measured fence polygon: solid 3.5 m
        # wall -- chadha na sakay, bahir na jaye, view blocked (GLB
        # fence 2.28-2.49 m overridden). Segments on the spawn
        # building back walls skip the visible wall (building shell
        # is the border there); invisible tall collider stays.
        if absf(a.x) > 49.5 and absf(b.x) > 49.5:
            var out2 := Vector2(seg.y, -seg.x).normalized()
            if out2.dot(mid) < 0.0:
                out2 = -out2
            var om2 := mid + out2 * 0.45
            _collide(parent, Vector3(om2.x, 7, om2.y),
                Vector3(seg_len + 1.0, 14, 0.5), rot_y)
            continue
        add_tex_box(parent, Vector3(mid.x, 1.75, mid.y), Vector3(seg_len + 0.3, 3.5, 0.45),
            "concrete", wall_tint.darkened(0.22), rot_y, true, 0.3, 0.95, 0,
            Vector3(seg_len * 0.3, 1.75, 1))
        add_tex_box(parent, Vector3(mid.x, 3.58, mid.y), Vector3(seg_len + 0.35, 0.16, 0.68),
            "concrete", concrete_tint, rot_y, false, 0.4)
        var lip_out := Vector2(seg.y, -seg.x).normalized()
        if lip_out.dot(mid) < 0.0:
            lip_out = -lip_out
        var lip := add_tex_box(parent,
            Vector3(mid.x - lip_out.x * 0.38, 3.78, mid.y - lip_out.y * 0.38),
            Vector3(seg_len + 0.3, 0.10, 0.85), "corrugated",
            Color(0.34, 0.36, 0.38), 0, true, 0.4, 0.7, 0.2)
        lip.transform.basis = Basis(Vector3.UP, rot_y) * Basis(Vector3.RIGHT, 0.62)
        # invisible tall boundary just outside the segment
        var out := Vector2(seg.y, -seg.x).normalized()
        if out.dot(mid) < 0.0:
            out = -out
        var om := mid + out * 0.45
        _collide(parent, Vector3(om.x, 7, om.y), Vector3(seg_len + 1.0, 14, 0.5), rot_y)
    _collide(parent, Vector3(0, -0.52, 0), Vector3(240, 1.0, 240))

static func _stage_backdrop(parent: Node3D, st: Dictionary) -> void:
    _backdrop(parent)
    _clouds(parent)
    _dust(parent)

static func _stage_props(parent: Node3D, st: Dictionary) -> bool:
    # GLB instantiate is the cold cost: a few props per frame slice
    if not st.has("prop_jobs"):
        st["prop_jobs"] = _prop_jobs()
        st["prop_idx"] = 0
    var jobs: Array = st["prop_jobs"]
    var idx: int = st["prop_idx"]
    var budget := float(st.get("merge_budget_ms", 20.0)) * 1000.0
    var t0 := Time.get_ticks_usec()
    while idx < jobs.size():
        var job: Array = jobs[idx]
        _prop(parent, job[0], job[1],
            job[2] if job.size() > 2 else 0.0,
            job[3] if job.size() > 3 else 1.0)
        idx += 1
        if Time.get_ticks_usec() - t0 > budget:
            break
    st["prop_idx"] = idx
    return idx >= jobs.size()

static func _stage_huts(parent: Node3D, st: Dictionary) -> bool:
    var spawns: Dictionary = st["spawns"]
    var hut_bounds: Dictionary = st["hut_bounds"]
    var hut_idx: int = st.get("hut_idx", 0)
    st["hut_idx"] = hut_idx + 1
    # ---- GLB spawn buildings (0280 x2): 28.48 wide x 11.48 deep x
    # 6.29 high, main body 8.9 deep + canopy porch to the measured
    # front line, upper floor y3.05 at the back. Three exits each
    # (Omer rule) in the front wall; exits/interior of the GLB mesh
    # were not resolved, so door layout is ours inside the exact
    # measured shell (flagged in MAP-REBUILD-GLB.md).
    for team in [hut_idx]:
        var b: Dictionary = SPAWN_BLDG[team]
        var cx: float = b["cx"]
        var cz: float = b["cz"]
        var front: float = b["front"]
        var back: float = b["back"]
        var z0: float = b["z0"]
        var z1: float = b["z1"]
        var dir: float = b["dir"]
        var wall_x: float = cx + dir * 3.18  # main-body front wall
        var height := 6.29
        var tint := Color(0.86, 0.82, 0.74)
        var team_col: Color = TEAM_COLOURS[team]
        # front wall with 3 exits (3.2 wide, top y3.4)
        var gaps: Array = []
        for dz in [-9.0, 0.0, 9.0]:
            gaps.append([cz + dz - z0, 3.2, 3.4])
        _wall_doors(parent, Vector3(wall_x, 0, z0),
            Vector3(wall_x, 0, z1), height, gaps, "warehouse_wall",
            tint, 0.34, 0.7, 0.15)
        # back + side walls solid
        _wall_doors(parent, Vector3(back, 0, z0), Vector3(back, 0, z1),
            height, [], "warehouse_wall", tint.darkened(0.06), 0.34,
            0.7, 0.15)
        for zz in [z0, z1]:
            _wall_doors(parent, Vector3(back, 0, zz),
                Vector3(wall_x, 0, zz), height, [], "warehouse_wall",
                tint.darkened(0.03), 0.34, 0.7, 0.15)
        # roof slab + parapet + team stripe
        add_tex_box(parent, Vector3((back + wall_x) / 2.0, height + 0.15,
            cz), Vector3(absf(wall_x - back) + 0.5, 0.3, z1 - z0 + 0.5),
            "roof_metal", Color(0.32, 0.34, 0.37), 0, true, 0.34, 0.8,
            0.1, Vector3(4, 10, 1))
        add_box(parent, Vector3(wall_x + dir * 0.22, 3.62, cz),
            Vector3(0.08, 0.34, z1 - z0 - 1.0), team_col, 0, false)
        # window band on the front upper floor
        add_tex_box(parent, Vector3(wall_x + dir * 0.20, 5.05, cz),
            Vector3(0.08, 1.05, z1 - z0 - 3.0), "window",
            Color(0.42, 0.50, 0.56), 0, false, 0.5, 0.16, 0.55,
            Vector3(18, 1, 1))
        for i in range(13):
            var mz := z0 + 2.0 + float(i) * ((z1 - z0 - 4.0) / 12.0)
            add_box(parent, Vector3(wall_x + dir * 0.26, 5.05, mz),
                Vector3(0.06, 1.12, 0.10), Color(0.16, 0.18, 0.20),
                0, false)
        # canopy porch: slab + posts clear of the 3 exits
        var porch_cx := (wall_x + front) / 2.0
        add_tex_box(parent, Vector3(porch_cx, 3.62, cz),
            Vector3(absf(front - wall_x) + 0.3, 0.16, z1 - z0 - 0.6),
            "roof_metal", Color(0.36, 0.38, 0.41), 0, true, 0.34, 0.8,
            0.08, Vector3(2, 10, 1))
        for pz in [z0 + 0.5, cz - 4.5, cz + 4.5, z1 - 0.5]:
            add_box(parent, Vector3(front - dir * 0.25, 1.78, pz),
                Vector3(0.30, 3.56, 0.30), Color(0.30, 0.31, 0.33),
                0, true)
        # door frames + exit signs
        for dz in [-9.0, 0.0, 9.0]:
            for off in [-1.68, 1.68]:
                add_box(parent, Vector3(wall_x, 1.7, cz + dz + off),
                    Vector3(0.5, 3.4, 0.24), Color(0.30, 0.32, 0.35),
                    0, false)
            add_box(parent, Vector3(wall_x, 3.52, cz + dz),
                Vector3(0.5, 0.26, 3.6), Color(0.30, 0.32, 0.35),
                0, false)
        _label(parent, ("ALPHA SPAWN" if team == 0 else "BRAVO SPAWN"),
            Vector3(wall_x + dir * 0.30, 4.15, cz),
            dir * PI / 2.0, 0.62, Color.WHITE)
        # interior: floor, upper slab at the back (y3.05), stairs,
        # railing, cover crates, hanging lamps
        var floor_slab := add_tex_box(parent,
            Vector3((back + front) / 2.0, 0.03, cz),
            Vector3(absf(front - back), 0.06, z1 - z0), "concrete",
            Color(0.78, 0.75, 0.69), 0, false, 0.34, 0.92, 0,
            Vector3(5, 12, 1))
        floor_slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var slab_x0 := back
        var slab_x1 := back + dir * 3.9  # upper floor depth 3.9 m
        add_tex_box(parent, Vector3((slab_x0 + slab_x1) / 2.0, 2.93, cz),
            Vector3(3.9, 0.24, z1 - z0 - 0.4), "concrete",
            Color(0.70, 0.68, 0.63), 0, true, 0.34, 0.9)
        for pz in [z0 + 2.2, cz - 4.5, cz + 4.5, z1 - 2.2]:
            add_box(parent, Vector3(slab_x1, 1.45, pz),
                Vector3(0.34, 2.9, 0.34), Color(0.42, 0.43, 0.45),
                0, true)
        # railing along the upper-slab edge (gap at the stairs)
        var stair_z := (z0 + 1.15) if team == 0 else (z1 - 1.15)
        var rail_a := z0 + 0.3
        var rail_b := z1 - 0.3
        var rail_segs := [[rail_a, stair_z - 0.85],
            [stair_z + 0.85, rail_b]]
        for rs in rail_segs:
            var rlen: float = rs[1] - rs[0]
            if rlen < 0.4:
                continue
            var rmid: float = (rs[0] + rs[1]) / 2.0
            add_box(parent, Vector3(slab_x1, 4.02, rmid),
                Vector3(0.07, 0.07, rlen), Color(0.45, 0.47, 0.50),
                0, true)
            add_box(parent, Vector3(slab_x1, 3.55, rmid),
                Vector3(0.05, 0.05, rlen), Color(0.45, 0.47, 0.50),
                0, false)
            var npost := maxi(2, int(rlen / 2.2))
            for i in range(npost + 1):
                add_box(parent, Vector3(slab_x1, 3.55,
                    rs[0] + rlen * float(i) / float(npost)),
                    Vector3(0.06, 1.0, 0.06), Color(0.45, 0.47, 0.50),
                    0, false)
        # stairs: 12 steps from floor up to the slab edge
        for i in range(12):
            var f := float(i) / 12.0
            var sx := slab_x1 + dir * (0.32 * float(i) + 0.16)
            add_tex_box(parent, Vector3(sx, 3.05 * (1.0 - f) - 0.13,
                stair_z), Vector3(0.34, 0.26, 1.5), "concrete",
                Color(0.66, 0.64, 0.60), 0, true, 0.5, 0.9)
        # interior cover + lamps (clear of spawn points and exits)
        _big_crate(parent, Vector3(cx + dir * 1.4, 0, cz - 11.5),
            Vector3(2.11, 1.72, 2.06), 0.1)
        _big_crate(parent, Vector3(cx + dir * 1.4, 0, cz + 11.5),
            Vector3(2.11, 1.72, 2.06), -0.08)
        _barrel(parent, Vector3(wall_x - dir * 0.8, 0, cz - 13.2),
            team_col.lightened(0.15))
        _barrel(parent, Vector3(wall_x - dir * 0.8, 0, cz + 13.2),
            team_col.lightened(0.15))
        for lz in [cz - 8.0, cz, cz + 8.0]:
            _hanging_lamp(parent, Vector3(cx, 5.55, lz), false, 1)
        # spawn points inside the hall, protection = building shell
        var spawn_z := [-11.0, -6.5, -2.0, 2.5] if team == 0 \
            else [-4.5, 0.5, 5.5, 10.0]
        for sz2 in spawn_z:
            spawns[team].append(Vector3(cx - dir * 0.2, 0.1, sz2))
        hut_bounds[team] = AABB(
            Vector3(minf(back, front), 0, z0),
            Vector3(absf(front - back), height, z1 - z0))
    return hut_idx >= 1

static func _stage_rack_guns(parent: Node3D, st: Dictionary) -> bool:
    var jobs: Array = st.get("rack_jobs", [])
    var idx: int = st.get("rack_idx", 0)
    var budget := float(st.get("merge_budget_ms", 20.0)) * 1000.0
    var t0 := Time.get_ticks_usec()
    while idx < jobs.size():
        var job: Array = jobs[idx]
        _add_rack_gun(parent, job[0], job[1], job[2])
        idx += 1
        if Time.get_ticks_usec() - t0 > budget:
            break
    st["rack_idx"] = idx
    return idx >= jobs.size()

static func _stage_warehouse(parent: Node3D, st: Dictionary) -> void:
    var concrete_tint: Color = st["concrete_tint"]
    # ---- GLB centre warehouse: floor 25.10x22.20 top y0.38, walls
    # 24.11x21.46 (outer faces x+-12.06, z+-10.73) to eaves y6.93,
    # gable roof ridge y10.54 along x, slope ~17.9 deg, 4 bays,
    # skylights both slopes (rotational), window band y3.65..4.45,
    # doors every face 5.59 wide top y3.22 + end side doors 4.02
    # (rotational) + apron outside every door. Inside: two tilted
    # blocks, corner crate stacks, columns z=+-4.50, trusses.
    var cont_colours := [Color(0.50, 0.20, 0.14), Color(0.16, 0.28, 0.46), Color(0.30, 0.38, 0.22), Color(0.42, 0.30, 0.18)]
    st["cont_colours"] = cont_colours
    var ware_tint := Color(0.58, 0.59, 0.57)
    var eave := 6.93
    var ridge := 10.54
    # floor slab (top y0.38) + edge stripe
    add_tex_box(parent, Vector3(0, 0.19, 0), Vector3(25.10, 0.38, 22.20),
        "concrete", Color(0.80, 0.76, 0.68), 0, true, 0.34, 0.92, 0,
        Vector3(8, 7, 1))
    # perimeter skirt ramps: floor top y0.38 walkable from every
    # side, not only at the door aprons
    _apron(parent, Vector3(12.55, 0, 0), Vector2(1, 0), 22.20, 0.85)
    _apron(parent, Vector3(-12.55, 0, 0), Vector2(-1, 0), 22.20, 0.85)
    _apron(parent, Vector3(0, 0, 11.10), Vector2(0, 1), 25.10, 0.85)
    _apron(parent, Vector3(0, 0, -11.10), Vector2(0, -1), 25.10, 0.85)
    for s in [-1, 1]:
        add_box(parent, Vector3(0, 0.40, s * 11.02),
            Vector3(25.10, 0.05, 0.16), Color(0.92, 0.72, 0.16), 0, false)
        add_box(parent, Vector3(s * 12.47, 0.40, 0),
            Vector3(0.16, 0.05, 22.20), Color(0.92, 0.72, 0.16), 0, false)
    # walls: centre lines inset so outer faces land on the measured
    # x+-12.06 / z+-10.73 (thickness 0.35)
    var wx := 11.885
    var wz := 10.555
    for s in [-1, 1]:
        _wall_doors(parent, Vector3(-wx, 0, s * wz), Vector3(wx, 0, s * wz),
            eave, [[wx, 5.59, 3.22]], "warehouse_wall", ware_tint,
            0.34, 0.6, 0.35)
    # west end: main door z0 + side door z-7.49; east end rotational
    _wall_doors(parent, Vector3(-wx, 0, -wz), Vector3(-wx, 0, wz),
        eave, [[wz - 7.49, 4.02, 3.22], [wz, 5.59, 3.22]],
        "warehouse_wall", ware_tint, 0.34, 0.6, 0.35)
    _wall_doors(parent, Vector3(wx, 0, -wz), Vector3(wx, 0, wz),
        eave, [[wz, 5.59, 3.22], [wz + 7.48, 4.02, 3.22]],
        "warehouse_wall", ware_tint, 0.34, 0.6, 0.35)
    for px in [-wx, wx]:
        for pz in [-wz, wz]:
            add_tex_box(parent, Vector3(px, eave / 2.0, pz),
                Vector3(0.55, eave, 0.55), "concrete", concrete_tint,
                0, true, 0.5)
    # gable triangles + roof slopes (overhang x+-12.72, z+-12.02)
    for s in [-1, 1]:
        _gable(parent, s * wx, wz, eave, ridge, ware_tint)
    var slope_ang := atan2(ridge - 6.70, 12.02)
    var slope_len := sqrt(12.02 * 12.02 + (ridge - 6.70) * (ridge - 6.70))
    for s in [-1, 1]:
        var centre := Vector3(0, (ridge + 6.70) / 2.0, s * 6.01)
        _slab(parent, centre, Vector3(25.44, 0.18, slope_len),
            Basis(Vector3.RIGHT, s * slope_ang), "roof_metal",
            Color(0.34, 0.36, 0.39), 0.78, 0.12)
        # bay seams + eave gutter
        for bx in [-6.27, 0.0, 6.27]:
            var seam := add_box(parent, Vector3(bx, centre.y + 0.13,
                centre.z), Vector3(0.14, 0.07, slope_len - 0.3),
                Color(0.26, 0.28, 0.31), 0, false)
            seam.transform.basis = Basis(Vector3.RIGHT, s * slope_ang)
        add_cyl(parent, Vector3(0, 6.58, s * 12.10), 0.11, 25.44,
            _mat(Color(0.40, 0.42, 0.45), 0.5), Vector3(0, 0, PI / 2),
            false, 10)
        # skylight glass panes (measured x ranges, rotational):
        # z+ slope x[-8.8,-6.8]+[-2.8,-0.8]; z- slope mirrored pair
        var sky_x := [-7.8, -1.8] if s > 0 else [-1.8, 4.2]
        for sx in sky_x:
            var pane := add_box(parent, Vector3(sx, 8.86, s * 5.5),
                Vector3(2.0, 0.08, 3.5), Color(0.16, 0.24, 0.32),
                0, false)
            pane.material_override = _glass_mat()
            pane.transform.basis = Basis(Vector3.RIGHT, s * slope_ang)
            for k in range(4):
                var bar := add_box(parent, Vector3(
                    sx - 0.75 + float(k) * 0.5, 8.92, s * 5.5),
                    Vector3(0.07, 0.06, 3.5), Color(0.22, 0.24, 0.27),
                    0, false)
                bar.transform.basis = Basis(Vector3.RIGHT, s * slope_ang)
    add_box(parent, Vector3(0, ridge + 0.06, 0), Vector3(25.44, 0.16, 0.5),
        Color(0.28, 0.30, 0.33), 0, true)
    # window band all 4 walls y3.65..4.45 + mullions at bay joints
    for s in [-1, 1]:
        add_tex_box(parent, Vector3(0, 4.05, s * (wz + 0.20)),
            Vector3(23.0, 0.80, 0.08), "window", Color(0.42, 0.50, 0.56),
            0, false, 0.5, 0.16, 0.55, Vector3(20, 1, 1))
        add_tex_box(parent, Vector3(s * (wx + 0.20), 4.05, 0),
            Vector3(0.08, 0.80, 20.0), "window", Color(0.42, 0.50, 0.56),
            0, false, 0.5, 0.16, 0.55, Vector3(18, 1, 1))
        for bx in [-9.41, -6.27, -3.14, 0.0, 3.14, 6.27, 9.41]:
            add_box(parent, Vector3(bx, 4.05, s * (wz + 0.26)),
                Vector3(0.10, 0.88, 0.06), Color(0.16, 0.18, 0.20),
                0, false)
        add_box(parent, Vector3(0, 5.35, s * (wz + 0.22)),
            Vector3(6.4, 0.95, 0.08), Color(0.15, 0.17, 0.19), 0, false)
        _label(parent, "WAREHOUSE 01", Vector3(0, 5.35, s * (wz + 0.30)),
            0 if s > 0 else PI, 0.68, Color(0.96, 0.89, 0.70))
    # door frames + rolled shutters (6 doors) + aprons outside
    var doors := [
        [Vector3(-wx, 0, 0), PI / 2, 5.59, Vector2(-1, 0), 3.20, 4.45],
        [Vector3(wx, 0, 0), PI / 2, 5.59, Vector2(1, 0), 3.20, 4.45],
        [Vector3(-wx, 0, -7.49), PI / 2, 4.02, Vector2(-1, 0), 3.20, 3.06],
        [Vector3(wx, 0, 7.48), PI / 2, 4.02, Vector2(1, 0), 3.20, 3.06],
        [Vector3(0, 0, -wz), 0.0, 5.59, Vector2(0, -1), 3.14, 4.45],
        [Vector3(0, 0, wz), 0.0, 5.59, Vector2(0, 1), 3.14, 4.45]]
    for d in doors:
        var dp: Vector3 = d[0]
        var ry: float = d[1]
        var dw: float = d[2]
        var side := Vector3(cos(ry), 0, -sin(ry))
        for off in [-dw / 2.0 - 0.14, dw / 2.0 + 0.14]:
            add_box(parent, dp + side * off + Vector3(0, 1.61, 0),
                Vector3(0.26, 3.22, 0.55), Color(0.30, 0.32, 0.35),
                ry, false)
        add_box(parent, dp + Vector3(0, 3.34, 0),
            Vector3(dw + 0.5, 0.26, 0.55), Color(0.30, 0.32, 0.35),
            ry, false)
        add_cyl(parent, dp + Vector3(0, 3.62, 0), 0.26, dw - 0.2,
            _tex_mat("corrugated", Color(0.62, 0.65, 0.68), 0.5, 0.6,
                Vector3(4, 1, 1)), Vector3(0, ry, PI / 2), false, 16)
        _apron(parent, dp + Vector3(d[3].x, 0, d[3].y) * 0.18, d[3],
            float(d[5]), float(d[4]))
    # interior columns z=+-4.50 at bay joints + trusses
    var steel := Color(0.24, 0.26, 0.29)
    for px in [-11.4, -5.95, 0.0, 5.98, 11.4]:
        for pz in [-4.50, 4.50]:
            add_tex_box(parent, Vector3(px, 0.38 + eave / 2.0 - 0.19, pz),
                Vector3(0.45, eave - 0.38, 0.45), "concrete",
                concrete_tint, 0, true, 0.5)
            add_box(parent, Vector3(px, 0.85, pz),
                Vector3(0.51, 0.95, 0.51), Color(0.92, 0.72, 0.16),
                0, false)
    for tx in [-5.95, 0.0, 5.98]:
        add_box(parent, Vector3(tx, 6.55, 0), Vector3(0.22, 0.30, 21.1),
            steel, 0, true)
        for s in [-1, 1]:
            var diag := add_box(parent, Vector3(tx, 8.55, s * 5.27),
                Vector3(0.16, 0.20, 11.3), steel, 0, false)
            diag.transform.basis = Basis(Vector3.RIGHT, s * slope_ang)
        add_box(parent, Vector3(tx, 8.55, 0), Vector3(0.18, 3.9, 0.18),
            steel, 0, false)
    for lx in [-6.0, 0.0, 6.0]:
        _hanging_lamp(parent, Vector3(lx, 6.05, 0), true, 1)
    _light_shaft(parent, Vector3(-4.8, 4.6, 3.4), 0.35)
    _light_shaft(parent, Vector3(1.2, 4.6, -3.4), -0.35)
    _floor_glow(parent, Vector3(-4.8, 0.44, 4.6), Vector2(3.4, 5.2), 0.26)
    _floor_glow(parent, Vector3(1.2, 0.44, -4.6), Vector2(3.4, 5.2), 0.26)
    # two indoor blocks 7.9x2.6x2.93 tilted ~19 deg (interpretation
    # of the measured AABB 8.74x5.05, centres (+-1.62,-+2.76))
    var tilt := deg_to_rad(-19.0)
    _container(parent, Vector3(1.62, 0.38, 2.76),
        Vector3(7.9, 2.93, 2.6), cont_colours[1], 1.0, tilt)
    _container(parent, Vector3(-1.62, 0.38, -2.76),
        Vector3(7.9, 2.93, 2.6), cont_colours[2], -1.0, tilt)
    # step crates at block ends (gameplay climb, not in GLB -- flagged)
    var axis := Vector3(cos(deg_to_rad(19.0)), 0, sin(deg_to_rad(19.0)))
    for bc in [Vector3(1.62, 0.38, 2.76), Vector3(-1.62, 0.38, -2.76)]:
        for sgn in [-1, 1]:
            # two steps: 1.3 then 1.9 (climb max 1.45 per mantle,
            # block roof y3.31 from floor y0.38)
            var cp: Vector3 = bc + axis * (sgn * 5.75)
            _crate(parent, Vector3(cp.x, 0.38, cp.z), 1.3, -tilt)
            var cp2: Vector3 = bc + axis * (sgn * 4.55)
            _crate(parent, Vector3(cp2.x, 0.38, cp2.z), 1.9, -tilt)
    # corner crate stacks inside (1.73x1.46, top y3.82)
    for cp2 in [Vector3(-10.70, 0.38, 9.00), Vector3(10.58, 0.38, -9.00)]:
        _big_crate(parent, cp2, Vector3(1.73, 1.72, 1.46), 0.05)
        _big_crate(parent, cp2 + Vector3(0, 1.72, 0),
            Vector3(1.73, 1.72, 1.46), -0.04)
    # outside: corner crate stacks (7 crates, top y4.18), end-face
    # walls x4, side fins x2 -- annex canopy/south fin/planks removed
    for sc in [Vector3(-13.50, 0, 8.25), Vector3(13.35, 0, -7.85)]:
        for ox in [-1.31, 1.31]:
            for oz in [-0.76, 0.76]:
                _big_crate(parent, sc + Vector3(ox, 0, oz),
                    Vector3(2.57, 1.39, 1.47), 0.03)
        for ox in [-1.31, 1.31]:
            _big_crate(parent, sc + Vector3(ox, 1.39, 0),
                Vector3(2.57, 1.39, 1.47), -0.02)
        _big_crate(parent, sc + Vector3(0, 2.78, 0),
            Vector3(2.57, 1.40, 1.47), 0.06)
    for wp in [Vector3(-13.82, 0, -10.06), Vector3(-13.72, 0, -5.16),
            Vector3(14.12, 0, 10.10), Vector3(14.16, 0, 5.06)]:
        add_tex_box(parent, wp + Vector3(0, 1.155, 0),
            Vector3(0.50, 2.31, 3.96), "concrete", concrete_tint,
            0, true, 0.5)
        add_tex_box(parent, wp + Vector3(0, 2.38, 0),
            Vector3(0.66, 0.14, 4.10), "concrete",
            concrete_tint.darkened(0.15), 0, false, 0.5)
    for fp in [Vector3(-5.20, 0, -13.64), Vector3(5.79, 0, 13.62)]:
        add_tex_box(parent, fp + Vector3(0, 2.30, 0),
            Vector3(1.10, 4.60, 6.24), "concrete",
            concrete_tint.darkened(0.05), 0, true, 0.5)
        add_tex_box(parent, fp + Vector3(0, 4.68, 0),
            Vector3(1.30, 0.16, 6.44), "concrete",
            concrete_tint.darkened(0.20), 0, false, 0.5)
    # centre LMG plinth (gameplay, GLB centre is open floor)
    add_tex_box(parent, Vector3(0, 0.555, 0), Vector3(3.2, 0.35, 3.2),
        "concrete", Color(0.92, 0.90, 0.86), 0, true, 0.4)
    _label(parent, "LMG", Vector3(0, 0.45, 2.6), 0, 0.8,
        Color(0.96, 0.80, 0.28, 0.9), true)

static func _pergola(parent: Node3D, pos: Vector3, rot_y: float,
        w: float, d: float, h := 4.70) -> void:
    # GLB pergola: 4 posts to y4.7 + slatted roof band 4.72..5.66.
    var root := Node3D.new()
    root.position = pos
    root.rotation.y = rot_y
    parent.add_child(root)
    var wood := Color(0.40, 0.33, 0.25)  # Child R: pergola wood less orange
    for px in [-w / 2 + 0.3, w / 2 - 0.3]:
        for pz in [-d / 2 + 0.3, d / 2 - 0.3]:
            add_box(root, Vector3(px, h / 2.0, pz), Vector3(0.30, h, 0.30),
                wood.darkened(0.15), 0, true)
    for pz in [-d / 2 + 0.3, d / 2 - 0.3]:
        add_box(root, Vector3(0, h + 0.02, pz), Vector3(w, 0.22, 0.28), wood, 0, true)
    var slats := int(w / 0.55)
    for i in range(slats + 1):
        var sx := -w / 2 + float(i) * (w / float(slats))
        add_box(root, Vector3(sx, h + 0.34, 0), Vector3(0.16, 0.10, d + 0.3),
            wood.lightened(0.08), 0, false)
    for pz in [-d / 2 + 0.3, d / 2 - 0.3]:
        add_box(root, Vector3(0, h + 0.92, pz), Vector3(w, 0.14, 0.20),
            wood.darkened(0.05), 0, false)
    var cross := int(d / 0.55)
    for i in range(cross + 1):
        var sz := -d / 2 + float(i) * (d / float(cross))
        add_box(root, Vector3(0, h + 0.58, sz), Vector3(w + 0.3, 0.08, 0.14),
            wood, 0, false)

static func _log_pile(parent: Node3D, pos: Vector3, rot_y: float,
        count: int, length: float) -> void:
    # Pictured lumber/log pile: parallel logs, second layer on top.
    var root := Node3D.new()
    root.position = pos
    root.rotation.y = rot_y
    parent.add_child(root)
    var log_mat := _tex_mat("wood_plank", Color(0.62, 0.52, 0.40), 0.9)  # Child R: logs read orange in sun
    var end_mat := _mat(Color(0.82, 0.72, 0.55), 0.95)
    for i in range(count):
        var lx := (float(i) - float(count - 1) / 2.0) * 0.88
        add_cyl(root, Vector3(lx, 0.44, 0), 0.44, length, log_mat,
            Vector3(PI / 2, 0, 0), false, 14)
        for ez in [-length / 2, length / 2]:
            add_cyl(root, Vector3(lx, 0.44, ez), 0.40, 0.06, end_mat,
                Vector3(PI / 2, 0, 0), false, 14)
    for i in range(count - 1):
        var lx2 := (float(i) - float(count - 2) / 2.0) * 0.88
        add_cyl(root, Vector3(lx2, 1.18, 0), 0.42, length - 0.4, log_mat,
            Vector3(PI / 2, 0, 0), false, 14)
    _collide(root, Vector3(0, 0.8, 0),
        Vector3(float(count) * 0.88, 1.6, length))

static func _stage_yards(parent: Node3D, st: Dictionary) -> void:
    # GLB grouped objects at measured centre/size/rotY
    # (MEASUREMENTS-GLB.md section 5). Own colours/models. Removed:
    # square block NW, shed NE, open frame SE, log piles as built,
    # blue spawn boxes, road -- no GLB counterpart.
    var navy := Color(0.20, 0.30, 0.42)
    var olive := Color(0.34, 0.40, 0.27)
    var rust := Color(0.46, 0.24, 0.18)
    var slate := Color(0.28, 0.34, 0.40)
    var cream := Color(0.72, 0.68, 0.58)
    # trains 13.86x3.43x3.94 (body+roof; AABB height approx)
    _carriage(parent, Vector3(-22.86, 0.18, 6.76), slate,
        deg_to_rad(102.7), 13.86 / 12.0, 3.43 / 2.6, 1.10)
    _carriage(parent, Vector3(25.34, 0.18, -8.03), rust,
        deg_to_rad(103.9), 13.86 / 12.0, 3.43 / 2.6, 1.10)
    # long containers 10.24x2.60x3.20, axis z (L bars + flank)
    _container(parent, Vector3(-27.98, 0, -10.05),
        Vector3(10.24, 3.20, 2.60), olive, 1.0, PI / 2)
    _container(parent, Vector3(28.49, 0, 7.53),
        Vector3(10.24, 3.20, 2.60), olive, -1.0, PI / 2)
    _container(parent, Vector3(-17.61, 0, -19.18),
        Vector3(10.24, 3.20, 2.60), slate, 1.0, PI / 2)
    _container(parent, Vector3(19.90, 0, 18.14),
        Vector3(10.24, 3.20, 2.60), slate, -1.0, PI / 2)
    # short L legs 5.17x2.60x3.20, axis x
    _container(parent, Vector3(-24.27, 0, -6.25),
        Vector3(5.17, 3.20, 2.60), rust, 1.0, 0.0)
    _container(parent, Vector3(24.64, 0, 3.85),
        Vector3(5.17, 3.20, 2.60), rust, -1.0, 0.0)
    # spawn-exit containers 8.78x3.00x2.71, axis z
    _container(parent, Vector3(-32.63, 0, 6.18),
        Vector3(8.78, 2.71, 3.00), navy, 1.0, PI / 2)
    _container(parent, Vector3(36.57, 0, -7.13),
        Vector3(8.78, 2.71, 3.00), navy, -1.0, PI / 2)
    # diagonal containers 0267 8.78x3.00x2.71 + roof crates (top 3.78)
    var diag0267 := [[Vector3(-11.78, 0, -25.73), -30.2, olive],
        [Vector3(14.51, 0, 25.10), -37.1, rust]]
    for dg in diag0267:
        var dp: Vector3 = dg[0]
        var dry := deg_to_rad(float(dg[1]))
        _container(parent, dp, Vector3(8.78, 2.71, 3.00), dg[2], 1.0, dry)
        var ax := Vector3(cos(dry), 0, -sin(dry))
        for sgn in [-1, 1]:
            _big_crate(parent, dp + ax * (sgn * 1.45) + Vector3(0, 2.71, 0),
                Vector3(2.57, 1.07, 1.34), dry)
    # diagonal containers 0616 6.14x2.49x2.54, same angle both
    _container(parent, Vector3(-5.73, 0, 18.92),
        Vector3(6.14, 2.54, 2.49), slate.darkened(0.05), 1.0,
        deg_to_rad(22.9))
    _container(parent, Vector3(8.09, 0, -19.27),
        Vector3(6.14, 2.54, 2.49), olive.darkened(0.08), -1.0,
        deg_to_rad(22.9))
    # pergolas 8.33x6.53, posts to 4.7, slat roof to 5.66
    _pergola(parent, Vector3(-9.30, 0, -30.24), deg_to_rad(61.0),
        8.33, 6.53, 4.70)
    _pergola(parent, Vector3(11.57, 0, 29.31), deg_to_rad(54.2),
        8.33, 6.53, 4.70)
    # ramps slope 36.85 deg: run 4.28, rise 3.20, width 2.0
    _ramp(parent, Vector3(-29.28, 3.20, -6.14), Vector2(-1, 0),
        2.0, 3.20, 4.28)
    _ramp(parent, Vector3(-18.91, 3.20, -21.02), Vector2(-1, 0),
        2.0, 3.20, 4.28)
    _ramp(parent, Vector3(21.20, 3.20, 20.45), Vector2(1, 0),
        2.0, 3.20, 4.28)
    _ramp(parent, Vector3(29.79, 3.20, 3.83), Vector2(1, 0),
        2.0, 3.20, 4.28)
    # vertical ramp panel against L bar W (GLB plane vertical)
    add_tex_box(parent, Vector3(-26.57, 3.03, -12.89),
        Vector3(0.18, 5.34, 2.0), "corrugated", Color(0.34, 0.36, 0.38),
        0, true, 0.5, 0.62, 0.35)
    for rz in [-13.80, -11.98]:
        add_box(parent, Vector3(-26.57, 2.85, rz),
            Vector3(0.24, 5.70, 0.16), Color(0.28, 0.30, 0.32), 0, false)
    # barrel/crate piles x2 (4 units each, pile ~2.6x2.6, h1.15)
    for pc in [Vector3(-18.82, 0, 20.35), Vector3(23.72, 0, -18.62)]:
        _big_crate(parent, pc + Vector3(-0.66, 0, -0.62),
            Vector3(1.27, 1.15, 1.21), 0.35)
        _big_crate(parent, pc + Vector3(0.66, 0, 0.62),
            Vector3(1.27, 1.15, 1.21), 0.15)
        _barrel(parent, pc + Vector3(0.68, 0, -0.64), slate)
        _barrel(parent, pc + Vector3(-0.68, 0, 0.64), rust)
    # single raised box (y0.93..2.39) on a support stack
    _big_crate(parent, Vector3(-19.57, 0, 26.00),
        Vector3(2.20, 0.93, 1.30), deg_to_rad(67.0))
    _big_crate(parent, Vector3(-19.57, 0.93, 26.00),
        Vector3(2.56, 1.46, 1.45), deg_to_rad(67.0))
    # crate boxes near L clusters 2.11x2.06x1.72
    _big_crate(parent, Vector3(-27.70, 0, -4.22),
        Vector3(2.11, 1.72, 2.06), 0.0)
    _big_crate(parent, Vector3(28.38, 0, 1.50),
        Vector3(2.11, 1.72, 2.06), 0.0)
    # flank fins 3.96x0.50x2.31, long axis x (see doc flag)
    for fp in [Vector3(-1.34, 0, 26.74), Vector3(3.05, 0, -28.80)]:
        add_tex_box(parent, fp + Vector3(0, 1.155, 0),
            Vector3(3.96, 2.31, 0.50), "concrete", cream, 0, true, 0.5)
        add_tex_box(parent, fp + Vector3(0, 2.38, 0),
            Vector3(4.10, 0.14, 0.66), "concrete", cream.darkened(0.15),
            0, false, 0.5)
    # sign/billboard: panel above y3.05 to 5.79
    for sx in [-1.35, 1.35]:
        add_box(parent, Vector3(26.98 + sx, 1.55, 10.59),
            Vector3(0.22, 3.10, 0.22), Color(0.30, 0.31, 0.33), 0, true)
    add_tex_box(parent, Vector3(26.98, 4.42, 10.59),
        Vector3(3.21, 2.74, 0.60), "concrete", Color(0.20, 0.26, 0.34),
        0, true, 0.5, 0.7)
    _label(parent, "DEPOT YARD", Vector3(26.98, 4.42, 10.92), 0, 0.72,
        Color(0.96, 0.80, 0.28))
    _label(parent, "DEPOT YARD", Vector3(26.98, 4.42, 10.26), PI, 0.72,
        Color(0.96, 0.80, 0.28))
    # block/shed east 3.35x2.23x3.73
    add_tex_box(parent, Vector3(37.22, 1.865, 16.02),
        Vector3(3.35, 3.73, 2.23), "warehouse_wall", cream, 0, true,
        0.34, 0.8)
    add_tex_box(parent, Vector3(37.22, 3.85, 16.02),
        Vector3(3.65, 0.24, 2.53), "roof_metal", Color(0.34, 0.33, 0.32),
        0, true, 0.4, 0.8, 0.08)
    add_box(parent, Vector3(37.22, 1.15, 14.86),
        Vector3(1.10, 2.30, 0.08), Color(0.16, 0.17, 0.19), 0, false)

static func _stage_sheds(parent: Node3D, st: Dictionary) -> void:
    # Child M: the old flank lumber sheds are gone -- the pictured
    # flank structures are the pergolas + log piles in _stage_yards.
    pass

static func _forklift(parent: Node3D, pos: Vector3, rot_y: float) -> void:
    var root := Node3D.new()
    root.position = pos
    root.rotation.y = rot_y
    parent.add_child(root)
    var body_col := Color(0.60, 0.43, 0.19)  # v1.6 industrial ochre, was cartoon orange
    add_tex_box(root, Vector3(0, 0.62, 0), Vector3(2.3, 0.85, 1.15), "corrugated",
        body_col, 0, false, 0.6, 0.45, 0.4)
    add_box(root, Vector3(-0.55, 1.55, 0), Vector3(1.15, 0.1, 1.1),
        Color(0.16, 0.17, 0.19), 0, false)  # cab roof
    for px in [-1.05, -0.05]:
        for pz in [-0.5, 0.5]:
            add_box(root, Vector3(px, 1.28, pz), Vector3(0.09, 0.65, 0.09),
                Color(0.16, 0.17, 0.19), 0, false)
    add_box(root, Vector3(-0.55, 1.12, 0), Vector3(0.55, 0.14, 0.6),
        Color(0.20, 0.20, 0.22), 0, false)  # seat
    for pz in [-0.48, 0.48]:  # mast + forks
        add_box(root, Vector3(1.28, 1.35, pz), Vector3(0.12, 2.7, 0.12),
            Color(0.22, 0.23, 0.25), 0, false)
        add_box(root, Vector3(1.85, 0.07, pz * 0.7), Vector3(1.25, 0.06, 0.14),
            Color(0.45, 0.47, 0.50), 0, false)
    add_box(root, Vector3(1.28, 2.62, 0), Vector3(0.12, 0.14, 1.05),
        Color(0.22, 0.23, 0.25), 0, false)
    add_box(root, Vector3(1.34, 0.85, 0), Vector3(0.08, 1.1, 1.0),
        Color(0.30, 0.31, 0.34), 0, false)  # carriage plate
    for px in [-0.78, 0.78]:
        for pz in [-0.58, 0.58]:
            add_cyl(root, Vector3(px, 0.34, pz), 0.34, 0.22,
                _mat(Color(0.10, 0.10, 0.11), 0.9), Vector3(PI / 2, 0, 0), false, 16)
    var beacon := add_cyl(root, Vector3(-0.55, 1.68, 0), 0.09, 0.14,
        _emit_mat(Color(0.92, 0.48, 0.16), 1.1), Vector3.ZERO, false, 12)  # v1.6 beacon eased
    beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _collide(parent, pos + Vector3(0, 0.8, 0), Vector3(3.2, 1.6, 1.3), rot_y)

static func _spool(parent: Node3D, pos: Vector3) -> void:
    for off in [-0.55, 0.55]:
        add_cyl(parent, pos + Vector3(off, 0.85, 0), 0.85, 0.14,
            _tex_mat("wood_crate", Color(0.9, 0.86, 0.8), 0.9),
            Vector3(0, 0, PI / 2), false, 22)
    add_cyl(parent, pos + Vector3(0, 0.85, 0), 0.42, 1.0,
        _mat(Color(0.14, 0.14, 0.16), 0.7), Vector3(0, 0, PI / 2), false, 18)
    _collide(parent, pos + Vector3(0, 0.85, 0), Vector3(1.3, 1.7, 1.7))

# ---------------------------------------------------------------- backdrop
static func _backdrop(parent: Node3D) -> void:
    # Distant industrial skyline + hills + trees outside the walls (no collision).
    var muted := [Color(0.46, 0.50, 0.55), Color(0.55, 0.48, 0.40),
        Color(0.42, 0.50, 0.54), Color(0.52, 0.46, 0.39)]  # v1.5 deeper skyline tones
    var rng := RandomNumberGenerator.new()
    rng.seed = 4242
    for i in range(16):
        var ang := i / 16.0 * TAU + rng.randf_range(-0.08, 0.08)
        var dist := rng.randf_range(125, 175)
        var p := Vector3(cos(ang) * dist, 0, sin(ang) * dist * 0.78)
        var w := rng.randf_range(18, 34)
        var h := rng.randf_range(8, 20)
        var dep := rng.randf_range(12, 19)  # v1.2 depth variety
        var b := add_tex_box(parent, Vector3(p.x, h / 2 - 0.3, p.z), Vector3(w, h, dep),
            "warehouse_wall", muted[i % 4], -ang + PI / 2, false, 0.12, 0.8, 0.2)
        b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var roof := add_tex_box(parent, Vector3(p.x, h + 0.4, p.z), Vector3(w + 1, 1.2, dep + 1),
            "roof_metal", muted[(i + 1) % 4].darkened(0.42), -ang + PI / 2, false, 0.12, 0.78, 0.10)
        roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var band := add_tex_box(parent, Vector3(p.x, h * 0.68, p.z) \
                + Vector3(-cos(ang), 0, -sin(ang)) * (dep / 2 + 0.1),
            Vector3(w * 0.82, 1.6, 0.15), "window", Color(0.52, 0.60, 0.66),  # v1.8 was near-white stripe
            -ang + PI / 2, false, 0.5, 0.3, 0.3, Vector3(10, 1, 1))
        band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        # v1.1 backdrop detail: lower window row, pilasters, parapet and
        # rooftop plant so the skyline is buildings, not blank slabs
        var face := Vector3(-cos(ang), 0, -sin(ang))
        var side_v := Vector3(-sin(ang), 0, cos(ang))
        var band2 := add_tex_box(parent, Vector3(p.x, h * 0.38, p.z) + face * (dep / 2 + 0.1),
            Vector3(w * 0.82, 1.3, 0.15), "window", Color(0.44, 0.50, 0.55),
            -ang + PI / 2, false, 0.5, 0.3, 0.3, Vector3(10, 1, 1))
        band2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for k in range(-2, 3):
            var pil := add_box(parent,
                Vector3(p.x, h * 0.5 - 0.3, p.z) + face * (dep / 2 + 0.15) + side_v * (float(k) * w * 0.19),
                Vector3(0.55, h, 0.3), muted[i % 4].darkened(0.28), -ang + PI / 2, false)
            pil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var par := add_box(parent, Vector3(p.x, h + 1.05, p.z) + face * (dep / 2 + 0.3),
            Vector3(w + 1, 0.5, 0.4), muted[i % 4].darkened(0.35), -ang + PI / 2, false)
        par.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for k in range(2):
            var plant := add_tex_box(parent,
                Vector3(p.x, h + 1.6, p.z) + side_v * (float(k) - 0.5) * w * 0.45,
                Vector3(3.2, 1.6, 2.6), "corrugated", muted[(i + 2) % 4].darkened(0.2),
                -ang + PI / 2, false, 0.3, 0.7, 0.15)
            plant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        # v1.2 loading doors + annex + roof vents (overview reads as a
        # working industrial estate, not a ring of slabs)
        for k in range(3):
            var door := add_box(parent,
                Vector3(p.x, 2.1, p.z) + face * (dep / 2 + 0.12)
                    + side_v * (float(k) - 1.0) * w * 0.27,
                Vector3(3.6, 4.2, 0.24), Color(0.24, 0.26, 0.28), -ang + PI / 2, false)
            door.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if i % 2 == 0:
            var annex := add_tex_box(parent,
                Vector3(p.x, h * 0.26, p.z) + side_v * (w / 2 + 3.4),
                Vector3(6.8, h * 0.52, dep * 0.8), "corrugated",
                muted[(i + 3) % 4].darkened(0.12), -ang + PI / 2, false, 0.3, 0.75, 0.15)
            annex.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for k in range(2):
            var vent := add_cyl(parent,
                Vector3(p.x, h + 1.7, p.z) + side_v * (float(k) - 0.5) * w * 0.6,
                0.55, 1.8, _mat(Color(0.45, 0.46, 0.47), 0.55), Vector3.ZERO, false, 10)
            vent.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if i % 3 == 0:  # a few lit windows
            var lw := add_box(parent, Vector3(p.x, h * 0.68, p.z) + face * (dep / 2 + 0.22)
                + side_v * w * 0.22, Vector3(1.6, 1.2, 0.1),
                Color(1.0, 0.82, 0.52), -ang + PI / 2, false)
            lw.material_override = _emit_mat(Color(0.82, 0.52, 0.24), 0.14)
            lw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    # water tower NE, gantry crane NW
    var tower := Vector3(96, 0, -76)
    for off in [Vector3(-3, 0, -3), Vector3(3, 0, -3), Vector3(-3, 0, 3), Vector3(3, 0, 3)]:
        add_cyl(parent, tower + off + Vector3(0, 7, 0), 0.28, 14,
            _mat(Color(0.40, 0.42, 0.45), 0.6), Vector3.ZERO, false, 8)
    add_cyl(parent, tower + Vector3(0, 17.5, 0), 5.2, 6.5,
        _tex_mat("corrugated", Color(0.48, 0.54, 0.60), 0.55, 0.5, Vector3(6, 1, 1)),
        Vector3.ZERO, false, 16)
    add_cyl(parent, tower + Vector3(0, 22.2, 0), 5.6, 2.8,
        _mat(Color(0.42, 0.36, 0.32), 0.8), Vector3.ZERO, false, 16, 0.4)
    var crane := Vector3(-104, 0, -70)
    for off in [-7, 7]:
        add_box(parent, crane + Vector3(off, 11, 0), Vector3(1.4, 22, 1.4),
            Color(0.42, 0.33, 0.22), 0, false)  # Child R: weathered crane (flat mat + sun still read cream at 0.55)
    add_box(parent, crane + Vector3(0, 22.6, 0), Vector3(34, 1.6, 1.8),
        Color(0.46, 0.36, 0.24), 0, false)
    add_box(parent, crane + Vector3(6, 18.5, 0), Vector3(0.18, 7, 0.18),
        Color(0.25, 0.25, 0.27), 0, false)
    add_tex_box(parent, crane + Vector3(6, 13.6, 0), Vector3(6, 2.6, 2.4),
        "container_side", Color(0.50, 0.55, 0.62), 0, false, 0.3, 0.6, 0.4)
    # hills: v1.9.0 darker + nearer + full height above ground (were
    # half-buried pale mounds at 215 m that fog washed to beige).
    # Two rings: far ridge in haze, nearer darker ridge in the gaps
    # between backdrop buildings.
    for i in range(7):
        var ang := i / 7.0 * TAU + 0.35
        var hh := randf_range(30, 46)
        var hill := add_cyl(parent,
            Vector3(cos(ang) * 195, hh / 2 - 3.0, sin(ang) * 165),
            randf_range(58, 88), hh,
            _tex_mat("grass", Color(0.20, 0.28, 0.17), 1.0, 0.0, Vector3(26, 6, 1)),
            Vector3.ZERO, false, 16, 12.0)
        hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for i in range(6):
        var ang2 := i / 6.0 * TAU + 0.85
        var hh2 := randf_range(16, 26)
        var ridge := add_cyl(parent,
            Vector3(cos(ang2) * 158, hh2 / 2 - 2.0, sin(ang2) * 134),
            randf_range(42, 64), hh2,
            _tex_mat("grass", Color(0.17, 0.25, 0.15), 1.0, 0.0, Vector3(20, 5, 1)),
            Vector3.ZERO, false, 14, 9.0)
        ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    # Tree line just outside the walls. v1.3.0: smooth cones replaced by
    # layered alpha-card foliage - 3 crossed quads per tier over a dark
    # core cone/sphere, pine + broadleaf mix, per-tree hue/lean/scale.
    # All instanced: 2 extra draw calls for the whole tree line.
    for i in range(22):
        var side := i % 4
        var t := rng.randf_range(-1, 1)
        var p := Vector3.ZERO
        match side:
            0: p = Vector3(t * 44, 0, -29 - rng.randf_range(0, 7))
            1: p = Vector3(t * 44, 0, 29 + rng.randf_range(0, 7))
            2: p = Vector3(-46 - rng.randf_range(0, 7), 0, t * 28)
            3: p = Vector3(46 + rng.randf_range(0, 7), 0, t * 28)
        var s := rng.randf_range(0.85, 1.5)
        var shade := rng.randf_range(0.72, 1.08)
        var dry := rng.randf() < 0.22  # a few sun-dried olive trees
        var tint := Color(shade * (0.82 if dry else 0.66),
            shade * (0.72 if dry else 0.74), shade * (0.45 if dry else 0.60))
        var lean := Vector3(rng.randf_range(-0.035, 0.035), 0,
            rng.randf_range(-0.035, 0.035))
        var yaw0 := rng.randf() * TAU
        _mm_add("tree_trunk", p + Vector3(0, 0.95 * s, 0), lean,
            Vector3(s, s * 1.25, s), Color(0.36 * shade, 0.27 * shade, 0.19 * shade))
        for b in range(3):  # angled branches into the canopy
            var ba := yaw0 + b * TAU / 3.0 + rng.randf_range(-0.4, 0.4)
            _mm_add("tree_branch",
                p + Vector3(cos(ba) * 0.55 * s, 1.85 * s, sin(ba) * 0.55 * s),
                Vector3(sin(ba) * 0.85, 0, -cos(ba) * 0.85),
                Vector3.ONE * s, Color(0.34 * shade, 0.26 * shade, 0.18 * shade))
        if rng.randf() < 0.58:  # pine: 3 narrowing tiers of crossed cards
            _mm_add("tree_crown", p + Vector3(0, 3.35 * s, 0), lean,
                Vector3(s * 0.30, s * 0.68, s * 0.30),
                Color(0.5 * shade, 0.58 * shade, 0.46 * shade))
            var tiers := [[2.55, 4.3, 3.2], [3.95, 3.3, 3.0], [5.25, 2.3, 2.7]]
            for ti in range(tiers.size()):
                var tier: Array = tiers[ti]
                for k in range(3):
                    _mm_add("tree_card_pine",
                        p + Vector3(rng.randf_range(-0.12, 0.12) * s,
                            tier[0] * s, rng.randf_range(-0.12, 0.12) * s),
                        lean + Vector3(0, yaw0 + k * PI / 3.0 + ti * 0.35, 0),
                        Vector3(tier[1] * s, tier[2] * s, 1),
                        tint * (0.82 + 0.13 * ti))
            # horizontal cap so top-down views read as canopy, not cards
            _mm_add("tree_card_round", p + Vector3(0, 3.1 * s, 0),
                Vector3(-PI / 2, yaw0, 0), Vector3(3.4 * s, 3.4 * s, 1),
                tint * 0.8)
        else:  # broadleaf: offset canopy lobes of round cards
            _mm_add("tree_crown2", p + Vector3(0, 3.15 * s, 0), lean,
                Vector3(s * 0.58, s * 0.58, s * 0.58),
                Color(0.5 * shade, 0.58 * shade, 0.46 * shade))
            var lobes := [[0.0, 3.55, 0.0, 3.9, 3.3], [0.85, 2.85, 0.4, 2.7, 2.4],
                [-0.8, 3.0, -0.45, 2.5, 2.3], [0.1, 4.45, -0.2, 2.6, 2.4]]
            for li in range(lobes.size()):
                var lobe: Array = lobes[li]
                for k in range(2):
                    _mm_add("tree_card_round",
                        p + Vector3(lobe[0] * s, lobe[1] * s, lobe[2] * s),
                        lean + Vector3(0, yaw0 + k * PI / 2.0 + li * 0.5, 0),
                        Vector3(lobe[3] * s, lobe[4] * s, 1),
                        tint * (0.85 + 0.09 * li))
            _mm_add("tree_card_round", p + Vector3(0, 4.1 * s, 0),
                Vector3(-PI / 2, yaw0, 0), Vector3(3.6 * s, 3.6 * s, 1),
                tint * 0.88)
    # v1.2 scrub bushes scattered on the apron + outer service road ring,
    # floodlight masts, power poles and outside container stacks: the
    # overview / high views get a lived-in depot surround.
    for i in range(28):
        var bang := rng.randf() * TAU
        var bdist := rng.randf_range(30, 78)
        var bp := Vector3(cos(bang) * bdist, 0, sin(bang) * bdist * 0.72)
        if absf(bp.x) < W / 2 + 3 and absf(bp.z) < D / 2 + 3:
            continue  # never inside the arena
        var bs := rng.randf_range(0.7, 2.0)
        var btint := Color(rng.randf_range(0.62, 0.95), rng.randf_range(0.72, 0.98),
            rng.randf_range(0.5, 0.78))
        _mm_add("bush", bp + Vector3(0, bs * 0.26, 0),
            Vector3(0, rng.randf() * TAU, 0),
            Vector3(bs * rng.randf_range(0.8, 1.2), bs * 0.42, bs * 0.8), btint)
        # v1.3.0 crossed foliage cards over the scrub core
        for k in range(2):
            _mm_add("tree_card_round", bp + Vector3(0, bs * 0.42, 0),
                Vector3(0, rng.randf() * TAU + k * PI / 2.0, 0),
                Vector3(bs * 1.8, bs * 1.1, 1), btint * 1.08)
    # Child M: outside service roads + container stacks removed
    # (pictured surround is empty; containers read bhara/rush).
    for mx in [-1, 1]:  # floodlight masts at the four outer corners
        for mz in [-1, 1]:
            var mp := Vector3(mx * (W / 2 + 9), 0, mz * (D / 2 + 9))
            add_cyl(parent, mp + Vector3(0, 5.5, 0), 0.14, 11,
                _mat(Color(0.42, 0.43, 0.44), 0.5), Vector3.ZERO, false, 8)
            var head := add_box(parent, mp + Vector3(-mx * 0.7, 11.1, -mz * 0.7),
                Vector3(1.7, 0.5, 0.35), Color(0.20, 0.21, 0.22),
                atan2(float(mx), float(mz)), false)
            head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            for lx in [-0.5, 0.0, 0.5]:
                var lamp := add_box(parent,
                    mp + Vector3(-mx * 0.95, 11.05, -mz * 0.95)
                        + Vector3(mz * lx, 0, -mx * lx),
                    Vector3(0.34, 0.3, 0.1), Color(1, 0.9, 0.7),
                    atan2(float(mx), float(mz)), false)
                lamp.material_override = _emit_mat(Color(0.95, 0.82, 0.55), 0.35)
                lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for ps in [-1, 1]:  # power poles + sagging spans along N/S roads
        var prev_top := Vector3.INF
        for i in range(7):
            var pp := Vector3(-54.0 + float(i) * 18.0, 0, ps * (D / 2 + 18.5))
            add_cyl(parent, pp + Vector3(0, 4.0, 0), 0.13, 8.0,
                _mat(Color(0.34, 0.27, 0.20), 0.9), Vector3.ZERO, false, 8)
            add_box(parent, pp + Vector3(0, 7.6, 0), Vector3(0.14, 0.14, 2.4),
                Color(0.30, 0.24, 0.18), 0, false)
            var top := pp + Vector3(0, 7.75, 0)
            if prev_top != Vector3.INF:
                for zo in [-1.05, 1.05]:
                    var a := prev_top + Vector3(0, 0, zo)
                    var b2 := top + Vector3(0, 0, zo)
                    var mid := (a + b2) / 2.0 - Vector3(0, 0.55, 0)
                    for seg in [[a, mid], [mid, b2]]:
                        var d: Vector3 = seg[1] - seg[0]
                        var wire := add_cyl(parent, (seg[0] + seg[1]) / 2.0,
                            0.022, d.length(), _mat(Color(0.12, 0.12, 0.13), 0.7),
                            Vector3(0, 0, PI / 2.0 + atan2(d.y, absf(d.x))),
                            false, 5)
                        wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            prev_top = top

static func _clouds(parent: Node3D) -> void:
    var root := Node3D.new()
    root.name = "Clouds"
    root.set_script(load("res://scripts/cloud_drift.gd"))
    parent.add_child(root)
    # v1.9.0 cloud material: custom billboard shader. The built-in
    # material billboard discards MultiMesh instance scale (clouds
    # rendered as 1 m specks, and the texture alpha was max 35/255
    # on top of that); centre-facing quads go edge-on as vertical
    # slivers at the sides of the ring. This shader billboards each
    # instance while preserving its scale: still 1 draw call.
    var sh := Shader.new()
    sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0, 0.99, 0.96, 0.85);
void vertex() {
    float sx = length(MODEL_MATRIX[0].xyz);
    float sy = length(MODEL_MATRIX[1].xyz);
    vec3 centre = MODEL_MATRIX[3].xyz;
    vec3 right = vec3(VIEW_MATRIX[0][0], VIEW_MATRIX[1][0], VIEW_MATRIX[2][0]);
    vec3 up = vec3(VIEW_MATRIX[0][1], VIEW_MATRIX[1][1], VIEW_MATRIX[2][1]);
    VERTEX = centre + right * VERTEX.x * sx + up * VERTEX.y * sy;
    MODELVIEW_MATRIX = VIEW_MATRIX;
}
void fragment() {
    vec4 c = texture(tex, UV) * tint;
    ALBEDO = c.rgb;
    ALPHA = c.a;
}
"""
    var mat := ShaderMaterial.new()
    mat.shader = sh
    mat.set_shader_parameter("tex", load(TEX + "cloud.png"))
    var rng := RandomNumberGenerator.new()
    rng.seed = 777
    # v0.9.0: 12 cloud billboards -> 1 MultiMesh draw call (per-instance
    # billboarding; orbit drift on the root is preserved, per-cloud bob
    # becomes a whole-layer bob - invisible at 120-190 m).
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE
    quad.material = mat
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.mesh = quad
    # v1.9.0: 16 high clouds + 14 horizon-band clouds. Lane cameras
    # look near-horizontal (top of frame ~27 deg), so the band sits
    # at 8-16 deg elevation: always some cloud in frame over the
    # warehouse roofline, bigger/nearer than the high layer.
    mm.instance_count = 30
    for i in range(30):
        var horizon := i >= 16
        var ang := (i - 16) / 14.0 * TAU + rng.randf_range(-0.16, 0.16) \
            if horizon else i / 16.0 * TAU + rng.randf_range(-0.2, 0.2)
        var dist := rng.randf_range(125, 175) if horizon \
            else rng.randf_range(105, 165)
        var w := rng.randf_range(120, 185) if horizon \
            else rng.randf_range(90, 150)
        var y := rng.randf_range(20, 34) if horizon \
            else rng.randf_range(38, 60)
        var pos := Vector3(cos(ang) * dist, y, sin(ang) * dist)
        var basis := Basis.from_scale(
            Vector3(w, w * (0.30 if horizon else 0.42), 1))
        mm.set_instance_transform(i, Transform3D(basis, pos))
    var mmi := MultiMeshInstance3D.new()
    mmi.multimesh = mm
    mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mmi.add_to_group("gfx_cloud")
    mmi.custom_aabb = AABB(Vector3(-280, 0, -280), Vector3(560, 110, 560))
    root.add_child(mmi)

static func _dust(parent: Node3D) -> void:
    # Ambient airborne dust motes drifting over the yard (atmosphere).
    var p := GPUParticles3D.new()
    p.name = "AmbientDust"
    p.amount = 260
    p.lifetime = 9.0
    p.preprocess = 9.0
    p.visibility_aabb = AABB(Vector3(-40, 0, -27), Vector3(80, 14, 54))
    var pm := ParticleProcessMaterial.new()
    pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    pm.emission_box_extents = Vector3(36, 5, 23)
    pm.direction = Vector3(1, 0.12, 0.35)
    pm.spread = 24.0
    pm.initial_velocity_min = 0.25
    pm.initial_velocity_max = 0.8
    pm.gravity = Vector3.ZERO
    pm.scale_min = 0.5
    pm.scale_max = 1.3
    pm.color = Color(0.92, 0.88, 0.78, 0.16)
    p.process_material = pm
    var quad := QuadMesh.new()
    quad.size = Vector2(0.045, 0.045)
    var m := StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.albedo_texture = load(TEX + "fx_soft.png")
    m.albedo_color = Color(0.92, 0.88, 0.78, 0.16)
    m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
    quad.material = m
    p.draw_pass_1 = quad
    p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    p.position = Vector3(0, 3.2, 0)
    p.add_to_group("gfx_cloud")  # hidden on Smooth tier
    parent.add_child(p)


static func _prop(parent: Node3D, path: String, pos: Vector3, rot_y := 0.0,
        scale_f := 1.0) -> void:
    # v1.1.0: map uses the decimated models_v11 copy when one exists
    # (heavy PBR props were 1-6.9k tris each, ~145k placed); materials
    # remap by name onto the v03 originals (LOD copies carry no
    # textures). Lobby stage keeps the full-detail originals.
    var lod_path := path.replace("models_v03/", "models_v11/") \
        .replace(".glb", "_lod.glb")
    var use_lod := ResourceLoader.exists(lod_path)
    var ps = load(lod_path if use_lod else path)
    if not ps:
        return
    var n: Node3D = ps.instantiate()
    n.position = pos
    n.rotation.y = rot_y
    n.scale = Vector3.ONE * scale_f
    parent.add_child(n)
    if use_lod:
        _remap_materials(n, path)
    # v1.6.0: cartoon-saturation fix for the worst GLB props. Red barrel
    # clipped pure-red, forklift flat yellow/orange read toy-like, crates
    # ran hot orange. Muted duplicates are cached per source material so
    # static merging still collapses to one surface per material.
    if "barrel" in path:
        _mute_glb_prop(n, Color(0.54, 0.51, 0.48), 0.0, 0.74)
    elif "forklift" in path:
        _mute_glb_prop(n, Color(0.52, 0.52, 0.52), 0.60, 0.66)  # v1.6b sun clipped lighter passes to cream
    elif "crate" in path:
        _mute_glb_prop(n, Color(0.68, 0.65, 0.60), 0.0, 0.85)
    # v0.6.0 prop culling: tiny dressing culled at range + out of the
    # shadow pass; substantial cover props always drawn (gameplay reads).
    var small := "grass" in path or "traffic_cone" in path \
        or "ammo_box" in path or "jerrycan" in path
    var pstack: Array = [n]
    while not pstack.is_empty():
        var pn: Node = pstack.pop_back()
        if pn is MeshInstance3D:
            var pmi := pn as MeshInstance3D
            if "grass" in path:
                # v1.1.0: 34 m + zoned merge (was 55 m global bucket,
                # drawn in every view); tufts sit on the far walls
                pmi.visibility_range_end = 34.0
            elif small:
                pmi.visibility_range_end = 40.0
            if small:
                pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for c in pn.get_children():
            pstack.append(c)
    # v0.5.0: PBR dressing props were visual-only - players/bots/bullets
    # passed straight through barrels, crates, forklifts and barriers.
    # Give every substantial prop a collision box from its real AABB
    # (tiny dressing - grass, cones, ammo boxes on crates - stays walk-over).
    if "grass" in path or "traffic_cone" in path or "ammo_box" in path:
        return
    var aabb := _combined_aabb(n, Transform3D.IDENTITY)
    var size := aabb.size * scale_f
    if size.y < 0.28 or size.x < 0.15 or size.z < 0.15:
        return
    size.x = minf(size.x, 4.5)
    size.z = minf(size.z, 4.5)
    size.y = minf(size.y, 3.2)
    # AABB centre offset (models are not always centred on their origin,
    # and stacked props like tyres are placed by their centre height)
    var off := (aabb.position + aabb.size / 2.0) * scale_f
    var centre := pos + Vector3(off.x, off.y, off.z).rotated(Vector3.UP, rot_y)
    centre.y = pos.y + off.y
    _collide(parent, centre, size, rot_y)

static func _prop_jobs() -> Array:
    var jobs: Array = []
    # v3.0.0: GLB yard props (crates/barrels/tyres/forklift/...)
    # removed -- extra elements beyond the reference count, several
    # sitting joined against containers/walls. The measured yard
    # elements in _stage_yards/_stage_sheds are the full set; the
    # ground between them stays open. Grass tufts inside the
    # boundary stay (reference edges read grassy).
    var M := "res://assets/models_v03/"
    var rng := RandomNumberGenerator.new()
    rng.seed = 777
    for i in range(10):
        var a: Vector2 = BOUNDARY[i % BOUNDARY.size()]
        var b: Vector2 = BOUNDARY[(i + 1) % BOUNDARY.size()]
        var gp := a.lerp(b, rng.randf_range(0.1, 0.9)) * 0.96
        jobs.append([M + "prop_grass_tuft.glb", Vector3(gp.x, 0, gp.y),
            rng.randf() * TAU, rng.randf_range(0.22, 0.4)])
    return jobs
