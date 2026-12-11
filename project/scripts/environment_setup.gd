class_name EnvironmentSetup
extends Node3D
# Sky / sun / fog / post-processing + graphics-tier application for Depot Yard.
#
# Renderer is GL Compatibility (see project.godot) for widest Android reach.
# What that means here (Godot 4.3):
#   WORKS:  ProceduralSkyMaterial + sun disc, directional shadows, standard
#           (exponential) fog, glow, ACES tonemapping, colour adjustment,
#           MSAA/FXAA, 3D render scale, sky ambient + reflections.
#   NOT AVAILABLE in Compatibility: volumetric fog, SSAO/SSIL/SSR, SDFGI,
#           TAA, soft (angular-distance) shadows. Those need Forward+/Mobile
#           (Vulkan); switching renderer is a coordinator decision, and this
#           script only uses APIs that also exist there, so it would carry over.
#
# Usage:
#   var gfx := EnvironmentSetup.install(match_node)   # MapBuilder does this
# Settings changes are picked up automatically (polled 2-3x/s, cheap), so the
# settings screen does not need a hook. Optional explicit hook after a change:
#   EnvironmentSetup.apply_current(get_tree().current_scene)

var sun: DirectionalLight3D
var world_env: WorldEnvironment
var env: Environment
var _sky_mat: ProceduralSkyMaterial
var _poll_t := 0.0
var _applied_key := ""

const TIERS := ["Smooth", "Balanced", "HD", "HDR", "Ultra HD"]

static func install(parent: Node) -> EnvironmentSetup:
    var node := EnvironmentSetup.new()
    node.name = "EnvironmentSetup"
    parent.add_child(node)
    node.build()
    return node

static func apply_current(root: Node) -> void:
    if root == null:
        return
    for n in root.get_tree().get_nodes_in_group("environment_setup"):
        (n as EnvironmentSetup).apply_settings()

func build() -> void:
    add_to_group("environment_setup")

    # ---- Sun -------------------------------------------------------------
    sun = DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-49.0, -38.0, 0.0)  # warm late afternoon
    sun.light_color = Color(1.0, 0.90, 0.76)  # v1.2 warm late-afternoon key
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.shadow_blur = 1.9  # v0.6.0 softer PCF edge (per-tier below)
    sun.shadow_bias = 0.06
    sun.shadow_normal_bias = 0.9
    sun.shadow_opacity = 0.98  # v1.5 contact darkness (PUBG shadows read near-black under cover)
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
    sun.directional_shadow_blend_splits = true
    sun.directional_shadow_max_distance = 80.0
    sun.directional_shadow_split_1 = 0.12
    sun.directional_shadow_split_2 = 0.32
    sun.directional_shadow_split_3 = 0.62
    sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
    add_child(sun)

    # ---- Sky -------------------------------------------------------------
    _sky_mat = ProceduralSkyMaterial.new()
    _sky_mat.sky_top_color = Color(0.15, 0.32, 0.56)  # v1.6 bright-blue zenith toned down
    _sky_mat.sky_horizon_color = Color(0.78, 0.83, 0.85)  # v1.8 pale horizon haze band
    _sky_mat.sky_curve = 0.13
    _sky_mat.sky_energy_multiplier = 1.0
    _sky_mat.ground_bottom_color = Color(0.70, 0.63, 0.52)
    _sky_mat.ground_horizon_color = Color(0.82, 0.76, 0.66)  # warm bounce, not blue
    _sky_mat.ground_curve = 0.06
    _sky_mat.ground_energy_multiplier = 0.85
    _sky_mat.sun_angle_max = 24.0
    _sky_mat.sun_curve = 0.08
    var sky := Sky.new()
    sky.sky_material = _sky_mat
    sky.process_mode = Sky.PROCESS_MODE_AUTOMATIC
    sky.radiance_size = Sky.RADIANCE_SIZE_256

    # ---- Environment -----------------------------------------------------
    env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.background_energy_multiplier = 1.0
    # Hemisphere-style ambient from the sky itself (blue above, warm ground).
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_sky_contribution = 0.38  # v1.6 eased: blue fill was tinting props cartoon
    env.ambient_light_color = Color(0.72, 0.76, 0.80)  # v1.5 neutral-cool fill (warm sun carries warmth)
    env.ambient_light_energy = 0.26  # v1.5 lower ambient = darker contact shadows
    env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
    # Aerial-perspective fog matched to the horizon colour.
    env.fog_enabled = true
    env.fog_light_color = Color(0.72, 0.78, 0.82)  # v1.5 blue aerial haze, not beige
    env.fog_light_energy = 1.0
    env.fog_sun_scatter = 0.5
    env.fog_density = 0.0010
    env.fog_sky_affect = 0.25
    # Film tonemap + gentle glow (both supported in Compatibility).
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.tonemap_exposure = 1.02
    env.tonemap_white = 1.18  # v1.1 highlight rolloff, roofs stop clipping
    env.glow_enabled = true
    env.glow_intensity = 0.45
    env.glow_strength = 0.85
    env.glow_bloom = 0.02
    env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
    env.adjustment_enabled = true
    world_env = WorldEnvironment.new()
    world_env.name = "WorldEnvironment"
    world_env.environment = env
    add_child(world_env)

    apply_settings()

func _settings() -> Dictionary:
    # GS is the game_state autoload; guard so this also works in isolated tests.
    if not is_inside_tree():
        return {}
    var gs := get_node_or_null("/root/GS")
    if gs and gs.get("settings") is Dictionary:
        return gs.settings
    return {}

func _process(delta: float) -> void:
    _poll_t -= delta
    if _poll_t > 0.0:
        return
    _poll_t = 0.4
    var s := _settings()
    var key := "%s|%s|%s|%s|%s" % [s.get("graphics_tier", "HD"), s.get("aa", ""),
        s.get("shadows", true), s.get("brightness", 1.0), s.get("style", "Colorful")]
    if key != _applied_key:
        apply_settings()

## Apply graphics tier + explicit AA/shadows/brightness/style settings.
## Tier sets the defaults; the explicit AA and shadows settings then win,
## mirroring game_state.apply_graphics() (which also handles the FPS cap).
func apply_settings() -> void:
    if env == null:
        return
    var s := _settings()
    var tier := String(s.get("graphics_tier", "HD"))
    var ti := maxi(0, TIERS.find(tier))
    _applied_key = "%s|%s|%s|%s|%s" % [tier, s.get("aa", ""), s.get("shadows", true),
        s.get("brightness", 1.0), s.get("style", "Colorful")]

    var vp := get_viewport()
    # tier: [render_scale, shadow_atlas, shadow_distance, glow, fog_density,
    #        sky_radiance, ambient_energy, sun_energy, shadow_blur, split_1]
    # v0.9.0: Balanced glow off (bloom mip passes; HD+ keep it),
    # shadow distance 58->45 m (far-spawn casters culled
    # from the shadow pass; warehouse/containers still shadowed from
    # either spawn) and split_1 widened so cascade 1 is not a 7 m sliver.
    # v0.6.0: fog raised on every tier - PUBG-style aerial perspective so
    # the backdrop skyline/hills sit in haze instead of reading as flat
    # cut-outs; far end of the 72 m arena gets only a light veil.
    var cfg: Array = [
        [0.65, 1024, 40.0, false, 0.0024, Sky.RADIANCE_SIZE_64, 0.23, 1.16, 1.0, 0.25],
        [0.85, 2048, 45.0, false, 0.00135, Sky.RADIANCE_SIZE_128, 0.25, 1.26, 1.4, 0.22],  # v1.8 fog down: hills were fog-white cones
        [1.00, 4096, 80.0, true, 0.0011, Sky.RADIANCE_SIZE_256, 0.26, 1.34, 1.7, 0.15],
        [1.00, 4096, 100.0, true, 0.0011, Sky.RADIANCE_SIZE_512, 0.27, 1.40, 2.0, 0.12],
        [1.00, 8192, 120.0, true, 0.00095, Sky.RADIANCE_SIZE_512, 0.28, 1.45, 2.2, 0.12],  # v1.5 blur down: soft blur was washing contact shadows
    ][ti]

    if vp:
        vp.scaling_3d_scale = cfg[0]
        vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
        # Tier AA default...
        match ti:
            0:
                vp.msaa_3d = Viewport.MSAA_DISABLED
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
            1:
                vp.msaa_3d = Viewport.MSAA_DISABLED
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
            2:
                vp.msaa_3d = Viewport.MSAA_2X
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
            3:
                vp.msaa_3d = Viewport.MSAA_4X
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
            4:
                vp.msaa_3d = Viewport.MSAA_8X
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
        # ...explicit AA setting overrides it (same contract as GS).
        match String(s.get("aa", "")):
            "Off":
                vp.msaa_3d = Viewport.MSAA_DISABLED
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
            "FXAA":
                vp.msaa_3d = Viewport.MSAA_DISABLED
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
            "MSAA2":
                vp.msaa_3d = Viewport.MSAA_2X
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
            "MSAA4":
                vp.msaa_3d = Viewport.MSAA_4X
            "MSAA8":
                vp.msaa_3d = Viewport.MSAA_8X
                vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED

    # Shadows: Smooth forces them off (biggest single mobile saving);
    # the explicit shadows toggle can also turn them off on any tier.
    sun.shadow_enabled = ti > 0 and bool(s.get("shadows", true))
    # v0.9.0: Balanced single orthogonal cascade - casters drawn once
    # (2-split redraws everything crossing the split boundary)
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if ti >= 3 \
        else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if ti >= 2
            else DirectionalLight3D.SHADOW_ORTHOGONAL)
    # v0.9.0: blended splits redraw casters in the overlap band
    sun.directional_shadow_blend_splits = ti >= 2
    sun.directional_shadow_max_distance = cfg[2]
    sun.directional_shadow_split_1 = cfg[9]
    sun.light_energy = cfg[7]
    sun.shadow_blur = cfg[8]
    RenderingServer.directional_shadow_atlas_set_size(int(cfg[1]), false)

    env.glow_enabled = bool(cfg[3])
    env.glow_intensity = 0.5 if ti >= 3 else 0.32
    env.fog_density = cfg[4]
    env.ambient_light_energy = cfg[6]
    if env.sky:
        env.sky.radiance_size = cfg[5]
    env.tonemap_exposure = 1.01 if ti >= 3 else 1.0

    # Interior / accent lights declare the minimum tier they need via meta.
    for n in (get_tree().get_nodes_in_group("gfx_tier_light") if is_inside_tree() else []):
        var min_tier := int(n.get_meta("min_tier", 1))
        (n as Node3D).visible = ti >= min_tier
    for n in (get_tree().get_nodes_in_group("gfx_decor") if is_inside_tree() else []):
        (n as Node3D).visible = ti >= int(n.get_meta("min_tier", 1))
    # Cloud billboards are decoration: hide on Smooth.
    for n in (get_tree().get_nodes_in_group("gfx_cloud") if is_inside_tree() else []):
        (n as Node3D).visible = ti > 0

    # ---- Colour style + brightness ---------------------------------------
    env.adjustment_brightness = clampf(float(s.get("brightness", 1.0)), 0.5, 1.6)
    match String(s.get("style", "Colorful")):
        "Classic":
            env.adjustment_saturation = 1.00
            env.adjustment_contrast = 1.04
            _sky_mat.sky_top_color = Color(0.17, 0.35, 0.58)  # v1.6 toned down
            _sky_mat.sky_horizon_color = Color(0.74, 0.79, 0.80)
        "Colorful":
            env.adjustment_saturation = 1.08  # v1.6 was 1.16: props clipped cartoon
            env.adjustment_contrast = 1.05
            _sky_mat.sky_top_color = Color(0.17, 0.38, 0.66)  # v1.6 toned down
            _sky_mat.sky_horizon_color = Color(0.74, 0.81, 0.83)
        "Realistic":
            env.adjustment_saturation = 1.00  # v1.6 was 1.02, with prop tints now carrying the mute
            env.adjustment_contrast = 1.08
            _sky_mat.sky_top_color = Color(0.18, 0.36, 0.60)  # v1.8 brighter zenith, haze does the muting
            _sky_mat.sky_horizon_color = Color(0.78, 0.83, 0.85)
        "Movie":
            env.adjustment_saturation = 0.74
            env.adjustment_contrast = 1.13
            _sky_mat.sky_top_color = Color(0.16, 0.30, 0.48)
            _sky_mat.sky_horizon_color = Color(0.82, 0.76, 0.68)  # warm haze
    env.fog_light_color = _sky_mat.sky_horizon_color.lerp(Color(0.84, 0.80, 0.70), 0.35)  # v1.6 dustier haze, less blue wash
