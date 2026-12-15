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
# v2.3.0 phone hang watchdog: sustained slow frames auto-drop the
# effective graphics tier one step at a time (session-only cap, the
# saved setting is untouched; a manual tier change clears the cap).
# A phone that cannot hold its tier otherwise spirals: long GPU frame
# -> physics catch-up steps -> longer frame -> movement lockup.
var _auto_tier_cap := 99
var _last_user_tier := ""
var _frame_ema_ms := 16.7
var _slow_t := 0.0
var _watch_age := 0.0
var _last_drop_age := -999.0
var _applied_ti := 1
var _decor_cache := {}  # Child AO: group arrays cached, size-change par refresh
var _gs_cache: Node = null  # Child AS: GS autoload node cache
const DUST_RATIO := [0.0, 0.55, 0.8, 1.0, 1.0]
const DECOR_GROUPS := ["gfx_tier_light", "gfx_decor"]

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
    # v4.1 realistic sky (Omer): generated panorama (gradient + sun glow
    # + fbm clouds) procedural flat sky ki jagah; fallback procedural.
    var pano_path := "res://assets/textures/sky_panorama.png"
    if ResourceLoader.exists(pano_path):
        var pano := PanoramaSkyMaterial.new()
        pano.panorama = load(pano_path)
        pano.energy_multiplier = 0.98  # Child R: sky was washed pale vs sunlit yard
        sky.sky_material = pano
    else:
        sky.sky_material = _sky_mat
    sky.process_mode = Sky.PROCESS_MODE_AUTOMATIC
    sky.radiance_size = Sky.RADIANCE_SIZE_256

    # ---- Environment -----------------------------------------------------
    env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.sky_rotation.y = deg_to_rad(38.0)  # sun glow sun direction se mila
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
    env.fog_sun_scatter = 0.35  # Child R: less horizon white-out
    env.fog_density = 0.0010
    env.fog_sky_affect = 0.12  # Child R: fog was bleaching the panorama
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
    # Child AS: _watchdog har frame ye call karta tha aur har dafa
    # get_node_or_null("/root/GS") path lookup hota tha. Node cache.
    if not is_inside_tree():
        return {}
    if not is_instance_valid(_gs_cache):
        _gs_cache = get_node_or_null("/root/GS")
    if _gs_cache and _gs_cache.get("settings") is Dictionary:
        return _gs_cache.settings
    return {}

func _process(delta: float) -> void:
    _watchdog(delta)
    _poll_t -= delta
    if _poll_t > 0.0:
        return
    _poll_t = 0.4
    var s := _settings()
    var key := "%s|%s|%s|%s|%s" % [s.get("graphics_tier", "Balanced"), s.get("aa", ""),
        s.get("shadows", true), s.get("brightness", 1.0), s.get("style", "Colorful")]
    if key != _applied_key:
        apply_settings()
    else:
        # Map detail/decor nodes are built AFTER install() first ran
        # apply_settings (detail stage + merge finish later), so a
        # settings-key check alone would leave them visible on tiers
        # that should hide them. Re-assert visibility each poll.
        _apply_decor_visibility(_applied_ti)

## Tier visibility for lights/decor/clouds (meta min_tier). Split out
## of apply_settings so the poll can re-assert it for nodes built
## after the last settings change (map detail stage).
func _apply_decor_visibility(ti: int) -> void:
    if not is_inside_tree():
        return
    # Child AO: har 0.4 s poll 3 group arrays allocate + har node par
    # visible set karta tha. Arrays cache (map detail baad mein banta
    # hai, is liye size badle to refresh), visible sirf change par.
    # Child AS: AO cache ke bawajood size check ke liye har poll
    # get_nodes_in_group array allocate karta tha. Count pehle
    # (get_node_count_in_group, alloc nahi), array sirf change par.
    for grp in DECOR_GROUPS:  # Child AW: array literal har poll tha
        if int(_decor_cache.get(grp + "_n", -1)) \
                != get_tree().get_node_count_in_group(grp):
            var nodes: Array = get_tree().get_nodes_in_group(grp)
            _decor_cache[grp] = nodes
            _decor_cache[grp + "_n"] = nodes.size()
        for n in _decor_cache[grp]:
            if is_instance_valid(n):
                var want: bool = ti >= int(n.get_meta("min_tier", 1))
                if (n as Node3D).visible != want:
                    (n as Node3D).visible = want
    # Cloud billboards are decoration: hide on Smooth.
    if int(_decor_cache.get("gfx_cloud_n", -1)) \
            != get_tree().get_node_count_in_group("gfx_cloud"):
        var clouds: Array = get_tree().get_nodes_in_group("gfx_cloud")
        _decor_cache["gfx_cloud"] = clouds
        _decor_cache["gfx_cloud_n"] = clouds.size()
    for n in _decor_cache["gfx_cloud"]:
        if not is_instance_valid(n):
            continue
        if (n as Node3D).visible != (ti > 0):
            (n as Node3D).visible = ti > 0
        # v5.7: ambient dust (260 GPU quads, alpha 0.16) thins out on
        # phone tiers; at that opacity the density step is unreadable.
        # Child AS: array literal har cloud har poll banta tha aur
        # amount_ratio bina change set hota tha.
        if n is GPUParticles3D \
                and (n as GPUParticles3D).amount_ratio != DUST_RATIO[ti]:
            (n as GPUParticles3D).amount_ratio = DUST_RATIO[ti]

## Sustained-slow-frame tier drop. Conservative on purpose: 12 s
## grace after install (loading/countdown/shader-compile hitches),
## frame EMA must stay over threshold for 5 s, 25 s between drops,
## never below Smooth. Threshold respects the FPS cap setting so a
## deliberate 30 fps cap does not trigger it.
func _watchdog(delta: float) -> void:
    if delta <= 0.0 or delta > 0.25:
        return  # hitch/loading frame: not evidence of a slow tier
    _watch_age += delta
    _frame_ema_ms = lerpf(_frame_ema_ms, delta * 1000.0, 0.05)
    var s := _settings()
    var user_tier := String(s.get("graphics_tier", "Balanced"))
    if user_tier != _last_user_tier:
        _last_user_tier = user_tier
        _auto_tier_cap = 99  # manual choice wins over the watchdog
        _slow_t = 0.0
    var ti := maxi(0, TIERS.find(user_tier))
    var eff := mini(ti, _auto_tier_cap)
    if eff <= 0 or _watch_age < 12.0 or _watch_age - _last_drop_age < 25.0:
        _slow_t = 0.0
        return
    var cap_ms := 1000.0 / maxf(15.0, float(s.get("fps_cap", 60)))
    var threshold := maxf(26.0, cap_ms * 1.45)
    if _frame_ema_ms > threshold:
        _slow_t += delta
        if _slow_t >= 5.0:
            _slow_t = 0.0
            _last_drop_age = _watch_age
            _auto_tier_cap = eff - 1
            print("[GFX] watchdog: frame EMA ", snappedf(_frame_ema_ms, 0.1),
                " ms sustained, tier ", TIERS[eff], " -> ",
                TIERS[_auto_tier_cap], " (session only)")
            apply_settings()
    else:
        _slow_t = 0.0

## Apply graphics tier + explicit AA/shadows/brightness/style settings.
## Tier sets the defaults; the explicit AA and shadows settings then win,
## mirroring game_state.apply_graphics() (which also handles the FPS cap).
func apply_settings() -> void:
    if env == null:
        return
    var s := _settings()
    var tier := String(s.get("graphics_tier", "Balanced"))
    var ti := mini(maxi(0, TIERS.find(tier)), _auto_tier_cap)
    _applied_ti = ti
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
        [0.65, 1024, 48.0, false, 0.0020, Sky.RADIANCE_SIZE_64, 0.23, 1.16, 1.0, 0.25],
        [0.85, 2048, 56.0, false, 0.00115, Sky.RADIANCE_SIZE_128, 0.25, 1.26, 1.4, 0.22],  # v1.8 fog down: hills were fog-white cones
        [1.00, 4096, 76.0, true, 0.00095, Sky.RADIANCE_SIZE_256, 0.26, 1.34, 1.7, 0.15],  # v5.7 shadow dist 80->64: arena is 72 m, far casters were redrawn for unreadable shadows
        [1.00, 4096, 92.0, true, 0.00095, Sky.RADIANCE_SIZE_512, 0.27, 1.40, 2.0, 0.12],  # v5.7 shadow dist 100->80
        [1.00, 4096, 104.0, true, 0.00085, Sky.RADIANCE_SIZE_512, 0.28, 1.45, 2.2, 0.12],  # v5.7 atlas 8192->4096 (4x shadow VRAM/bandwidth, blur 2.2 hides texel step) + dist 120->90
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

    _apply_decor_visibility(ti)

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
