extends Node
# v5.7 child D: lobby background REALISM options (standalone harness,
# lobby.gd untouched — Omer selects first).
#   1 Warehouse yard golden hour   2 Rooftop city dusk   3 Mountain camp dawn
# Real CC0 photo HDRI skies (Poly Haven puresky) + 2K PBR sets
# (assets/pbr2k) + layered 3D depth to ~140 m, ACES, sky ambient/
# reflections, depth fog, soft shadows, DOF, vignette.
# Run: xvfb-run -a tools/godot --path project --resolution 1920x1080 \
#   res://scenes/dev_v57_lobbybg.tscn [-- --opt=1]

const CharacterPreviewScript := preload("res://scripts/character_preview.gd")
const PBR := "res://assets/pbr2k/"
const NEUTRAL := {"corrugated": "container_neutral", "asphalt": "asphalt_neutral",
	"metal_roof": "roof_neutral"}

var _rng := RandomNumberGenerator.new()
var _world: Node3D
var _char: Node3D

# ---------------------------------------------------------------- helpers
func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D

func _mat(tex: String, tint: Color, uv := Vector3.ONE, rough := 0.92,
		metallic := 0.0, nscale := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(PBR + String(NEUTRAL.get(tex, tex)) + "_albedo.jpg")
	m.albedo_color = tint
	if ResourceLoader.exists(PBR + tex + "_normal.jpg"):
		m.normal_enabled = true
		m.normal_texture = _tex(PBR + tex + "_normal.jpg")
		m.normal_scale = nscale
	if ResourceLoader.exists(PBR + tex + "_rough.jpg"):
		m.roughness_texture = _tex(PBR + tex + "_rough.jpg")
	m.roughness = rough
	m.metallic = metallic
	m.metallic_specular = 0.22
	m.uv1_scale = uv
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

func _flat(tint: Color, rough := 0.9, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metallic
	return m

func _box(parent: Node, pos: Vector3, size: Vector3, mat: Material,
		rot := Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _tex_box(parent: Node, pos: Vector3, size: Vector3, tex: String,
		tint: Color, rot_y := 0.0, tile := 2.4, nscale := 1.0) -> MeshInstance3D:
	var uv := Vector3(maxf(size.x, size.z) / tile, maxf(size.y, 0.6) / tile, 1)
	return _box(parent, pos, size, _mat(tex, tint, uv, 0.92, 0.0, nscale),
		Vector3(0, rot_y, 0))

func _cyl(parent: Node, pos: Vector3, r: float, h: float, mat: Material,
		rot := Vector3.ZERO, sides := 20) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = sides
	mi.mesh = c
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _plane(parent: Node, pos: Vector3, size: Vector2, mat: Material,
		rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = size
	mi.mesh = p
	mi.position = pos
	mi.rotation.y = rot_y
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _blob(parent: Node, pos: Vector3, size: Vector2, alpha := 0.85, rot_y := 0.0) -> void:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _tex(PBR + "contact_shadow.png")
	m.albedo_color = Color(1, 1, 1, alpha)
	m.roughness = 1.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.no_depth_test = false
	_plane(parent, pos + Vector3(0, 0.02, 0), size, m, rot_y)

func _prop(parent: Node, path: String, pos: Vector3, rot_y: float,
		scale := 1.0, tint := Color(0.58, 0.55, 0.50)) -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("missing prop " + path)
		return null
	var inst := packed.instantiate() as Node3D
	inst.position = pos
	inst.rotation.y = rot_y
	inst.scale = Vector3.ONE * scale
	parent.add_child(inst)
	for node in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			if mat is StandardMaterial3D:
				var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var base := dup.albedo_color
				if dup.albedo_texture == null:
					var lum := base.r * 0.299 + base.g * 0.587 + base.b * 0.114
					base = base.lerp(Color(lum, lum, lum, base.a), 0.72)
				dup.albedo_color = Color(base.r * tint.r, base.g * tint.g,
					base.b * tint.b, base.a)
				dup.roughness = maxf(dup.roughness, 0.88)
				dup.metallic = 0.0
				mi.set_surface_override_material(s, dup)
	return inst

func _beam(parent: Node, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var mid := (a + b) * 0.5
	var len := a.distance_to(b)
	var mi := _cyl(parent, mid, r, len, mat, Vector3.ZERO, 6)
	mi.quaternion = Quaternion(Vector3.UP, (b - a).normalized())

func _emissive(col: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	m.roughness = 0.6
	return m

# ------------------------------------------------------------ environment
func _setup_env(sky_file: String, sky_rot_y: float, sun_rot: Vector3,
		sun_col: Color, sun_energy: float, fog_col: Color,
		fog_begin: float, fog_end: float, ambient_energy: float,
		saturation: float, exposure: float, sky_energy := 0.5,
		ambient_sky := 0.55) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = sun_rot
	sun.light_color = sun_col
	sun.light_energy = sun_energy
	sun.shadow_enabled = true
	sun.shadow_blur = 2.2
	sun.shadow_bias = 0.05
	sun.shadow_normal_bias = 0.8
	sun.shadow_opacity = 0.96
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_max_distance = 160.0
	sun.directional_shadow_split_1 = 0.06
	sun.directional_shadow_split_2 = 0.18
	sun.directional_shadow_split_3 = 0.45
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_world.add_child(sun)
	# cool sky fill from camera-right, very low (hemisphere bounce fake)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-24, 48, 0)
	fill.light_color = Color(0.62, 0.72, 0.88)
	fill.light_energy = 0.38
	_world.add_child(fill)

	var pano := PanoramaSkyMaterial.new()
	pano.panorama = _tex("res://assets/sky_hdri/" + sky_file)
	pano.energy_multiplier = sky_energy
	var sky := Sky.new()
	sky.sky_material = pano
	sky.process_mode = Sky.PROCESS_MODE_AUTOMATIC
	sky.radiance_size = Sky.RADIANCE_SIZE_128

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.sky_rotation.y = sky_rot_y
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = ambient_sky
	env.ambient_light_energy = ambient_energy
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = exposure
	env.tonemap_white = 1.15
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.7
	env.glow_bloom = 0.03
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = fog_col
	env.fog_depth_begin = fog_begin
	env.fog_depth_end = fog_end
	env.fog_sky_affect = 0.12
	env.adjustment_enabled = true
	env.adjustment_saturation = saturation
	env.adjustment_contrast = 1.06
	var we := WorldEnvironment.new()
	we.environment = env
	_world.add_child(we)

	# lobby hero key: warm spot from camera-left-top so the character
	# never reads as a backlit silhouette against the sunset
	var key := SpotLight3D.new()
	key.position = Vector3(-2.6, 3.1, 4.6)
	key.light_color = Color(1.0, 0.88, 0.74)
	key.light_energy = 1.7
	key.spot_range = 12.0
	key.spot_angle = 26.0
	key.spot_attenuation = 1.1
	_world.add_child(key)
	key.look_at(Vector3(-0.15, 1.0, 0))
	var cam := Camera3D.new()
	cam.position = Vector3(0.55, 1.38, 3.85)
	cam.fov = 40.0
	cam.far = 600.0
	# NOTE: DOF blur NOT available in GL Compatibility (engine warning
	# verified 2026-12-12) — depth separation comes from fog + glow +
	# vignette instead. Forward+/Mobile would unlock real DOF.
	_world.add_child(cam)
	cam.look_at(Vector3(-0.05, 0.95, -6.0))
	cam.current = true

func _vignette() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	vec2 d = UV - vec2(0.5, 0.46);
	float v = smoothstep(0.95, 0.42, length(d * vec2(1.15, 1.35)));
	COLOR = vec4(0.02, 0.015, 0.01, (1.0 - v) * 0.34);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	rect.material = sm
	layer.add_child(rect)

# ------------------------------------------------------------- option 1
func _ground_shader() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D asphalt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.02, 1.05, 1.10, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv_a = wp.xz / 4.6;
	vec2 uv_d = wp.xz / 2.6;
	float n1 = texture(noise_tex, wp.xz / 23.0).r;
	float n2 = texture(noise_tex, wp.xz / 5.5 + 0.37).g;
	float dirt_m = smoothstep(0.68, 0.88, n1 * 0.65 + n2 * 0.45);
	vec3 alb = mix(texture(asphalt_alb, uv_a).rgb,
		texture(dirt_alb, uv_d).rgb * vec3(0.60, 0.56, 0.50), dirt_m);
	float pud = smoothstep(0.90, 0.965, texture(noise_tex, wp.xz / 9.0 + 0.71).b);
	alb = mix(alb, alb * 0.32, pud);
	float dist = length(wp - CAMERA_POSITION_WORLD);
	float detail = exp(-dist * 0.10);
	alb = mix(vec3(0.265, 0.275, 0.29), alb, 0.30 + 0.70 * detail);
	alb *= 0.82 + 0.36 * texture(noise_tex, wp.xz / 1.15).g;
	ALBEDO = alb * tint.rgb;
	NORMAL_MAP = texture(asphalt_nor, uv_a).rgb;
	NORMAL_MAP_DEPTH = 0.38 * detail * (1.0 - pud);
	ROUGHNESS = mix(0.96, 0.10, pud);
	SPECULAR = mix(0.14, 0.38, pud);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("asphalt_alb", _tex(PBR + "asphalt_neutral_soft_albedo.jpg"))
	sm.set_shader_parameter("asphalt_nor", _tex(PBR + "asphalt_normal.jpg"))
	sm.set_shader_parameter("dirt_alb", _tex(PBR + "dirt_soft_albedo.jpg"))
	sm.set_shader_parameter("noise_tex", _tex(PBR + "gravel_rough.jpg"))
	return sm

func _container(parent: Node, pos: Vector3, rot_y: float, tint: Color) -> void:
	var c := Node3D.new()
	c.position = pos
	c.rotation.y = rot_y
	parent.add_child(c)
	# 40ft container 12.2 x 2.6 x 2.44, corrugated sides
	_tex_box(c, Vector3.ZERO, Vector3(12.2, 2.6, 2.44), "corrugated", tint, 0.0, 1.15, 0.45)
	# corner posts + top/bottom rails (real container reads from edges)
	var rail := _mat("rusted_metal", tint * 0.72, Vector3(4, 1, 1))
	for sx in [-6.02, 6.02]:
		for sz in [-1.16, 1.16]:
			_box(c, Vector3(sx, 0, sz), Vector3(0.16, 2.62, 0.16), rail)
	for sy in [-1.24, 1.24]:
		_box(c, Vector3(0, sy, 1.18), Vector3(12.2, 0.14, 0.1), rail)
		_box(c, Vector3(0, sy, -1.18), Vector3(12.2, 0.14, 0.1), rail)
	# door end (+x) with existing door texture
	var dm := StandardMaterial3D.new()
	dm.albedo_texture = _tex("res://assets/textures/container_door.png")
	dm.albedo_color = tint * 1.25
	dm.roughness = 0.85
	_box(c, Vector3(6.12, 0, 0), Vector3(0.06, 2.5, 2.34), dm)
	_blob(parent, Vector3(pos.x, 0.0, pos.z), Vector2(13.4, 3.6), 0.55, -rot_y)

func _opt1_warehouse() -> void:
	_setup_env("industrial_sunset_02_puresky_4k.hdr", deg_to_rad(-163.0),
		Vector3(-21, -128, 0), Color(1.0, 0.74, 0.48), 1.7,
		Color(0.45, 0.39, 0.35), 38.0, 235.0, 0.58, 0.94, 0.94, 0.5)
	var w := _world
	# yard ground to horizon
	var ground := _plane(w, Vector3(0, 0, -55), Vector2(340, 260), _ground_shader())
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# worn painted yard lines (leading lines into depth)
	var stripe := StandardMaterial3D.new()
	stripe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stripe.albedo_texture = _tex(PBR + "worn_stripe.png")
	stripe.albedo_color = Color(0.85, 0.72, 0.38, 0.8)
	stripe.roughness = 0.95
	stripe.uv1_scale = Vector3(1, 14, 1)
	_plane(w, Vector3(-2.6, 0.015, -16), Vector2(0.16, 34), stripe)
	_plane(w, Vector3(3.4, 0.015, -18), Vector2(0.16, 38), stripe)

	# ---- warehouse left-rear, big roller doors, roof, window strip
	var wh := Node3D.new()
	wh.position = Vector3(-24, 0, -38)
	wh.rotation.y = deg_to_rad(14)
	w.add_child(wh)
	_tex_box(wh, Vector3(0, 4.5, 0), Vector3(34, 9, 14), "corrugated",
		Color(0.80, 0.84, 0.86), 0.0, 1.15)
	var roof := _tex_box(wh, Vector3(0, 9.35, 0), Vector3(35, 0.5, 15), "metal_roof",
		Color(0.30, 0.29, 0.28), 0.0, 2.0)
	roof.rotation.z = 0.035
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_texture = _tex(PBR + "roller_door_albedo.jpg")
	door_mat.albedo_color = Color(0.72, 0.74, 0.76)
	door_mat.roughness = 0.8
	door_mat.metallic = 0.25
	for dx in [-11.0, -3.6, 3.8, 11.2]:
		_box(wh, Vector3(dx, 2.6, 7.06), Vector3(5.4, 5.2, 0.12), door_mat)
		_box(wh, Vector3(dx, 5.45, 7.3), Vector3(5.8, 0.18, 0.7),
			_mat("rusted_metal", Color(0.4, 0.36, 0.33), Vector3(3, 1, 1)))
	# lit office windows strip high on facade
	var win := _emissive(Color(0.92, 0.68, 0.42), 0.5)
	for i in range(9):
		if i % 3 == 2:
			continue
		_box(wh, Vector3(-14 + i * 3.5, 7.6, 7.04), Vector3(2.45, 1.35, 0.08),
			_flat(Color(0.14, 0.15, 0.16), 0.8, 0.3), Vector3.ZERO, false)
		_box(wh, Vector3(-14 + i * 3.5, 7.6, 7.09), Vector3(2.2, 1.1, 0.1), win, Vector3.ZERO, false)
		_box(wh, Vector3(-14 + i * 3.5, 7.6, 7.15), Vector3(0.08, 1.1, 0.04),
			_flat(Color(0.14, 0.15, 0.16), 0.8, 0.3), Vector3.ZERO, false)
	_blob(w, Vector3(-24, 0, -31), Vector2(38, 10), 0.5)

	# ---- container rows: right diagonal receding (leading line), left stack
	var tints := [Color(0.84, 0.76, 0.70), Color(0.66, 0.76, 0.84),
		Color(0.74, 0.82, 0.72), Color(0.92, 0.74, 0.60), Color(0.72, 0.78, 0.88)]
	_container(w, Vector3(10.5, 1.3, -13), deg_to_rad(-78), tints[1])
	_container(w, Vector3(10.8, 3.92, -13.4), deg_to_rad(-78), tints[3])
	_container(w, Vector3(13.5, 1.3, -26), deg_to_rad(-80), tints[0])
	_container(w, Vector3(13.8, 3.92, -26.4), deg_to_rad(-80), tints[2])
	_container(w, Vector3(16.5, 1.3, -40), deg_to_rad(-82), tints[4])
	_container(w, Vector3(16.8, 3.92, -40.4), deg_to_rad(-82), tints[1])
	_container(w, Vector3(-11.5, 1.3, -16), deg_to_rad(68), tints[2])
	_container(w, Vector3(-11.8, 3.92, -16.4), deg_to_rad(68), tints[0])
	_container(w, Vector3(-15, 1.3, -30), deg_to_rad(74), tints[4])
	# far stacks in haze
	_container(w, Vector3(24, 1.3, -62), deg_to_rad(-84), tints[0])
	_container(w, Vector3(24, 3.92, -62), deg_to_rad(-84), tints[3])
	_container(w, Vector3(-6, 1.3, -68), deg_to_rad(6), tints[1])
	_container(w, Vector3(7, 1.3, -74), deg_to_rad(-4), tints[2])

	# ---- gantry crane silhouette far centre-left
	var crane_mat := _flat(Color(0.23, 0.24, 0.26), 0.85, 0.3)
	var cr := Node3D.new()
	cr.position = Vector3(-4, 0, -88)
	w.add_child(cr)
	for sx in [-13.0, 13.0]:
		_box(cr, Vector3(sx, 11, 0), Vector3(1.5, 22, 1.5), crane_mat)
		_box(cr, Vector3(sx, 11, 3.2), Vector3(1.5, 22, 1.5), crane_mat)
		_beam(cr, Vector3(sx, 2, 0), Vector3(sx, 20, 3.2), 0.16, crane_mat)
		_beam(cr, Vector3(sx, 2, 3.2), Vector3(sx, 20, 0), 0.16, crane_mat)
	_box(cr, Vector3(0, 22.6, 1.6), Vector3(34, 2.4, 1.8), crane_mat)
	_box(cr, Vector3(4, 21.2, 1.6), Vector3(3.2, 1.4, 2.6), crane_mat)
	_beam(cr, Vector3(4, 20.5, 1.6), Vector3(4, 13.5, 1.6), 0.05, crane_mat)
	_box(cr, Vector3(4, 12.2, 1.6), Vector3(6.1, 2.6, 2.44),
		_mat("corrugated", Color(0.66, 0.56, 0.50), Vector3(3, 1.3, 1)))

	# ---- distant industrial skyline silhouettes in fog
	for spec in [[-52, -105, 26, 15], [-24, -118, 34, 11], [18, -112, 28, 17],
			[48, -100, 24, 12], [72, -118, 36, 19], [-78, -95, 22, 10]]:
		_building(w, Vector3(spec[0], spec[3] / 2.0, spec[1]),
			Vector3(spec[2], spec[3], 12), 0.0, Color(0.52, 0.48, 0.46), 0.55)
	# chimneys with warning lights
	for cx in [-38.0, 34.0]:
		_cyl(w, Vector3(cx, 17, -108), 1.3, 34, _mat("brick", Color(0.55, 0.46, 0.42),
			Vector3(3, 10, 1)), Vector3.ZERO, 14)
		var warn := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.45
		sph.height = 0.9
		warn.mesh = sph
		warn.position = Vector3(cx, 34.6, -108)
		warn.material_override = _emissive(Color(1, 0.16, 0.1), 3.0)
		w.add_child(warn)

	# ---- light poles (emissive heads + 2 real omnis)
	var pole_mat := _mat("rusted_metal", Color(0.34, 0.35, 0.36), Vector3(1, 3, 1))
	for spec in [[-6.8, -9.0, true], [7.2, -17.0, true], [-9.5, -30.0, false],
			[11.0, -44.0, false]]:
		_cyl(w, Vector3(spec[0], 3.6, spec[1]), 0.09, 7.2, pole_mat)
		_box(w, Vector3(spec[0] + (0.7 if spec[0] < 0 else -0.7), 7.15, spec[1]),
			Vector3(1.5, 0.1, 0.1), pole_mat)
		var hx: float = spec[0] + (1.35 if spec[0] < 0 else -1.35)
		_box(w, Vector3(hx, 7.05, spec[1]), Vector3(0.62, 0.14, 0.3),
			_emissive(Color(1.0, 0.8, 0.52), 2.6), Vector3.ZERO, false)
		if spec[2]:
			var omni := OmniLight3D.new()
			omni.position = Vector3(hx, 6.8, spec[1])
			omni.light_color = Color(1.0, 0.78, 0.5)
			omni.light_energy = 0.55
			omni.omni_range = 15.0
			omni.omni_attenuation = 1.4
			w.add_child(omni)

	# ---- mid/foreground props (real GLB, muted)
	_prop(w, "res://assets/models_v11/prop_forklift_lod.glb", Vector3(-5.6, 0, -7.5), deg_to_rad(-18), 1.0)
	_blob(w, Vector3(-5.6, 0, -7.5), Vector2(3.6, 2.2), 0.6)
	_prop(w, "res://assets/models_v11/prop_wooden_crate_lod.glb", Vector3(4.4, 0, -4.6), 0.4)
	_prop(w, "res://assets/models_v11/prop_wooden_crate_lod.glb", Vector3(4.5, 0.78, -4.7), 0.15)
	_prop(w, "res://assets/models_v11/prop_military_crate_lod.glb", Vector3(5.3, 0, -4.2), -0.3)
	_blob(w, Vector3(4.7, 0, -4.5), Vector2(2.6, 1.8), 0.6)
	_prop(w, "res://assets/models_v11/prop_barrel_rusty_lod.glb", Vector3(-4.2, 0, -3.4), 0.0)
	_prop(w, "res://assets/models_v11/prop_barrel_rusty_lod.glb", Vector3(-4.85, 0, -3.9), 1.2)
	_prop(w, "res://assets/models_v11/prop_barrel_rusty_lod.glb", Vector3(-4.5, 0, -2.75), 2.4)
	_blob(w, Vector3(-4.5, 0, -3.4), Vector2(2.0, 1.6), 0.6)
	_prop(w, "res://assets/models_v11/prop_tyre_lod.glb", Vector3(3.6, 0, -2.2), 0.5)
	_prop(w, "res://assets/models_v11/prop_traffic_cone_lod.glb", Vector3(-3.1, 0, -1.6), 0.0, 1.0, Color(0.52, 0.47, 0.42))
	_prop(w, "res://assets/models_v11/prop_concrete_barrier_lod.glb", Vector3(-7.5, 0, -12), deg_to_rad(12))
	_prop(w, "res://assets/models_v11/prop_concrete_barrier_lod.glb", Vector3(6.4, 0, -10.5), deg_to_rad(-70))
	_prop(w, "res://assets/models_v11/prop_generator_lod.glb", Vector3(7.8, 0, -6.5), deg_to_rad(-24))
	_blob(w, Vector3(7.8, 0, -6.5), Vector2(2.6, 1.8), 0.55)
	# foreground edge prop (near camera, frame depth)
	_prop(w, "res://assets/models_v11/prop_barrel_rusty_lod.glb", Vector3(-2.9, 0, 1.9), 0.7, 1.0)
	_blob(w, Vector3(-2.9, 0, 1.9), Vector2(1.1, 1.1), 0.65)

	# chainlink fence run behind hero-left
	var fence := StandardMaterial3D.new()
	fence.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	fence.alpha_scissor_threshold = 0.4
	fence.albedo_texture = _tex("res://assets/textures/chainlink.png")
	fence.albedo_color = Color(0.55, 0.57, 0.58)
	fence.roughness = 0.6
	fence.metallic = 0.5
	fence.uv1_scale = Vector3(26, 2.2, 1)
	fence.cull_mode = BaseMaterial3D.CULL_DISABLED
	var fp := _plane(w, Vector3(-13, 1.25, -21), Vector2(20, 2.5), fence)
	fp.rotation.x = -PI / 2.0
	fp.rotation.y = deg_to_rad(18)
	for i in range(6):
		var fx := -22.0 + i * 3.8
		_cyl(w, Vector3(fx, 1.3, -21 - (fx + 13) * 0.32), 0.045, 2.6, pole_mat)

# ------------------------------------------------------------- option 2
func _building(parent: Node, pos: Vector3, size: Vector3, rot_y: float,
		tint: Color, emit_energy: float) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(PBR + "facade_albedo.jpg")
	m.albedo_color = tint * 0.52
	m.emission_enabled = true
	m.emission_texture = _tex(PBR + "facade_emission.jpg")
	m.emission = Color(1, 1, 1)
	m.emission_energy_multiplier = emit_energy * 0.55
	m.roughness = 0.96
	m.metallic_specular = 0.0
	m.uv1_scale = Vector3(maxf(size.x, size.z) / 11.0, size.y / 20.0, 1)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_box(parent, pos, size, m, Vector3(0, rot_y, 0))
	# roof slab + parapet cap so tops don't read as flat boxes
	_box(parent, pos + Vector3(0, size.y / 2.0 + 0.25, 0),
		Vector3(size.x + 0.5, 0.5, size.z + 0.5),
		_mat("concrete", tint * 0.8, Vector3(4, 1, 1)), Vector3(0, rot_y, 0))

func _opt2_rooftop() -> void:
	_setup_env("qwantani_dusk_2_puresky_4k.hdr", deg_to_rad(-186.0),
		Vector3(-7, -112, 0), Color(1.0, 0.62, 0.42), 0.65,
		Color(0.24, 0.22, 0.30), 34.0, 215.0, 0.30, 0.98, 0.92, 0.30, 0.18)
	var w := _world
	# our rooftop slab (hero stands ~38 m up; city below/around)
	_tex_box(w, Vector3(0, -0.35, -4), Vector3(46, 0.7, 34), "concrete",
		Color(0.62, 0.60, 0.58), 0.0, 3.0)
	_plane(w, Vector3(0, 0.012, -4), Vector2(46, 34),
		_mat("gravel", Color(0.74, 0.71, 0.68), Vector3(15, 11, 1), 0.98, 0.0, 0.4))
	# gravel patches + puddle sheen discs on roof
	var pud := _flat(Color(0.07, 0.09, 0.14), 0.16, 0.05)
	for spec in [[-5.6, -4.2, 1.7, 1.0], [8.6, -3.4, 1.5, 0.9], [1.8, 2.0, 1.1, 0.65]]:
		var d := _cyl(w, Vector3(spec[0], 0.012, spec[1]), 1.0, 0.024, pud, Vector3.ZERO, 28)
		d.scale = Vector3(spec[2], 1, spec[3])
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# worn helipad ring + H marking right of hero
	var stripe := StandardMaterial3D.new()
	stripe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stripe.albedo_texture = _tex(PBR + "worn_stripe.png")
	stripe.albedo_color = Color(0.92, 0.90, 0.84, 0.92)
	stripe.roughness = 0.95
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 3.1
	torus.outer_radius = 3.42
	ring.mesh = torus
	ring.position = Vector3(6.8, 0.055, -7.5)
	ring.scale.y = 0.06
	ring.material_override = stripe
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(ring)
	_plane(w, Vector3(6.1, 0.02, -7.5), Vector2(0.42, 2.6), stripe)
	_plane(w, Vector3(7.5, 0.02, -7.5), Vector2(0.42, 2.6), stripe)
	_plane(w, Vector3(6.8, 0.02, -7.5), Vector2(1.8, 0.42), stripe)
	# parapet walls (front edge low in frame bottom, sides receding)
	var par := _flat(Color(0.30, 0.28, 0.27), 0.95)
	_box(w, Vector3(0, 0.42, -19.5), Vector3(46, 0.85, 0.45), par)
	_box(w, Vector3(-15.5, 0.55, -4), Vector3(0.45, 1.1, 31), par)
	_box(w, Vector3(15.5, 0.55, -4), Vector3(0.45, 1.1, 31), par)
	_box(w, Vector3(0, 0.91, -19.5), Vector3(46, 0.12, 0.62),
		_mat("concrete", Color(0.52, 0.51, 0.49), Vector3(12, 1, 1)))
	# safety railing posts+rails on parapet (silhouette detail)
	var rail_mat := _flat(Color(0.22, 0.23, 0.25), 0.55, 0.6)
	for i in range(17):
		_cyl(w, Vector3(-16 + i * 2.0, 1.4, -19.5), 0.03, 1.0, rail_mat, Vector3.ZERO, 8)
	_beam(w, Vector3(-16, 1.89, -19.5), Vector3(16, 1.89, -19.5), 0.035, rail_mat)
	_beam(w, Vector3(-16, 1.45, -19.5), Vector3(16, 1.45, -19.5), 0.025, rail_mat)

	# rooftop plant: AC units w/ fan discs, vents, duct, water tank, mast
	var ac_mat := _mat("rusted_metal", Color(0.56, 0.54, 0.52), Vector3(2, 1, 1), 0.85, 0.1)
	for spec in [[-6.4, -8.5, 0.3], [-8.6, -11.5, -0.15], [10.5, -13.5, 0.9]]:
		var ac := Node3D.new()
		ac.position = Vector3(spec[0], 0, spec[1])
		ac.rotation.y = spec[2]
		w.add_child(ac)
		_box(ac, Vector3(0, 0.75, 0), Vector3(2.6, 1.5, 1.7), ac_mat)
		_cyl(ac, Vector3(-0.6, 1.54, 0), 0.52, 0.1, _flat(Color(0.10, 0.10, 0.11), 0.7, 0.4))
		_cyl(ac, Vector3(0.65, 1.54, 0), 0.52, 0.1, _flat(Color(0.10, 0.10, 0.11), 0.7, 0.4))
		for gx in range(5):
			_box(ac, Vector3(-1.05 + gx * 0.52, 0.75, 0.87), Vector3(0.06, 1.3, 0.04),
				_flat(Color(0.16, 0.16, 0.17), 0.8, 0.3))
		_blob(w, Vector3(spec[0], 0, spec[1]), Vector2(3.6, 2.6), 0.6)
	for spec in [[-4.6, -13.0], [12.8, -8.0], [-12.5, -5.5]]:
		_cyl(w, Vector3(spec[0], 0.7, spec[1]), 0.34, 1.4, ac_mat)
		_cyl(w, Vector3(spec[0], 1.5, spec[1]), 0.46, 0.22, ac_mat)
		_blob(w, Vector3(spec[0], 0, spec[1]), Vector2(1.3, 1.3), 0.55)
	# water tank on legs, right-rear silhouette
	var tank := Node3D.new()
	tank.position = Vector3(13.5, 0, -16.5)
	w.add_child(tank)
	for lx in [-1.3, 1.3]:
		for lz in [-1.3, 1.3]:
			_beam(tank, Vector3(lx, 0, lz), Vector3(lx * 0.8, 2.6, lz * 0.8), 0.09, rail_mat)
	_cyl(tank, Vector3(0, 4.1, 0), 1.9, 3.0,
		_mat("wood_planks", Color(0.40, 0.32, 0.26), Vector3(6, 2, 1)))
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.15
	cm.bottom_radius = 2.15
	cm.height = 1.1
	cone.mesh = cm
	cone.position = Vector3(0, 6.15, 0)
	cone.material_override = _mat("metal_roof", Color(0.30, 0.28, 0.27), Vector3(4, 1, 1))
	tank.add_child(cone)
	# antenna mast + guy wires + red beacon, left-rear
	var mast_top := Vector3(-13.5, 11.5, -17)
	_beam(w, Vector3(-13.5, 0, -17), mast_top, 0.07, rail_mat)
	for gy in [4.0, 7.0, 10.0]:
		_box(w, Vector3(-13.5, gy, -17), Vector3(1.7 - gy * 0.08, 0.06, 0.06), rail_mat)
	_beam(w, mast_top, Vector3(-17.5, 0.4, -12.5), 0.018, rail_mat)
	_beam(w, mast_top, Vector3(-10.0, 0.4, -19.2), 0.018, rail_mat)
	var beacon := MeshInstance3D.new()
	var bs := SphereMesh.new()
	bs.radius = 0.14
	bs.height = 0.28
	beacon.mesh = bs
	beacon.position = mast_top + Vector3(0, 0.25, 0)
	beacon.material_override = _emissive(Color(1, 0.14, 0.1), 4.0)
	w.add_child(beacon)
	# stair bulkhead hut behind-left with warm door light
	_tex_box(w, Vector3(-9.5, 1.35, -3.5), Vector3(3.4, 2.7, 2.8), "brick",
		Color(0.44, 0.38, 0.35), 0.12, 3.0)
	_box(w, Vector3(-9.5, 2.85, -3.5), Vector3(3.7, 0.3, 3.1),
		_mat("concrete", Color(0.48, 0.47, 0.45), Vector3(2, 1, 1)), Vector3(0, 0.12, 0))
	_box(w, Vector3(-8.15, 1.05, -2.55), Vector3(0.08, 2.1, 0.95),
		_flat(Color(0.20, 0.22, 0.24), 0.6, 0.5), Vector3(0, 0.12, 0))
	_box(w, Vector3(-8.1, 2.35, -2.55), Vector3(0.1, 0.16, 0.4),
		_emissive(Color(1.0, 0.8, 0.52), 3.0), Vector3.ZERO, false)
	var door_omni := OmniLight3D.new()
	door_omni.position = Vector3(-7.8, 2.3, -2.5)
	door_omni.light_color = Color(1.0, 0.78, 0.5)
	door_omni.light_energy = 0.7
	door_omni.omni_range = 7.0
	w.add_child(door_omni)
	_blob(w, Vector3(-9.5, 0, -3.5), Vector2(4.6, 3.8), 0.55)
	# props near hero
	_prop(w, "res://assets/models_v11/prop_military_crate_lod.glb", Vector3(-3.4, 0, -2.6), 0.5)
	_prop(w, "res://assets/models_v11/prop_ammo_box_lod.glb", Vector3(-3.3, 0.62, -2.7), 0.2)
	_prop(w, "res://assets/models_v11/prop_generator_lod.glb", Vector3(4.9, 0, -1.8), deg_to_rad(-30))
	_blob(w, Vector3(4.9, 0, -1.8), Vector2(2.4, 1.7), 0.6)
	_prop(w, "res://assets/models_v11/prop_barrel_03_lod.glb", Vector3(-2.8, 0, 1.7), 0.3)

	# ---- city: near lower rooftops, mid towers, far skyline in haze
	# ground far below (dark city floor w/ street glow speckle via facade emissive plane)
	var city_floor := StandardMaterial3D.new()
	city_floor.albedo_color = Color(0.16, 0.15, 0.17)
	city_floor.roughness = 1.0
	_plane(w, Vector3(0, -38, -120), Vector2(700, 420), city_floor)
	var tints := [Color(0.27, 0.26, 0.30), Color(0.24, 0.25, 0.30),
		Color(0.31, 0.27, 0.24), Color(0.23, 0.26, 0.32)]
	# near neighbours (tops below our roofline = height sense)
	_building(w, Vector3(-30, -16, -34), Vector3(22, 44, 20), 0.06, tints[0], 1.15)
	_building(w, Vector3(31, -19, -38), Vector3(24, 38, 22), -0.05, tints[2], 1.15)
	_building(w, Vector3(-26, -22, -58), Vector3(20, 32, 18), -0.1, tints[1], 1.0)
	_building(w, Vector3(27, -20, -64), Vector3(21, 36, 19), 0.08, tints[3], 1.0)
	_building(w, Vector3(0, -26, -72), Vector3(26, 24, 20), 0.0, tints[1], 0.95)
	# mid towers rising past roofline
	_building(w, Vector3(-48, -6, -86), Vector3(24, 64, 22), 0.12, tints[3], 1.05)
	_building(w, Vector3(50, -9, -92), Vector3(26, 58, 24), -0.09, tints[0], 1.05)
	_building(w, Vector3(-18, -12, -104), Vector3(22, 52, 20), 0.04, tints[2], 0.95)
	_building(w, Vector3(20, -14, -112), Vector3(24, 48, 22), -0.04, tints[1], 0.95)
	# far skyline silhouettes
	for spec in [[-85, -150, 30, 84], [-45, -165, 26, 68], [-8, -158, 30, 92],
			[34, -168, 28, 74], [74, -152, 32, 88], [112, -170, 30, 66],
			[-122, -160, 34, 72]]:
		_building(w, Vector3(spec[0], spec[3] / 2.0 - 38, spec[1]),
			Vector3(spec[2], spec[3], 24), _rng.randf_range(-0.08, 0.08),
			tints[_rng.randi_range(0, 3)] * 0.9, 0.8)
	# tower beacons
	for spec in [[-48, 26.5, -86], [50, 20.5, -92], [-8, 54.5, -158]]:
		var b2 := MeshInstance3D.new()
		var s2 := SphereMesh.new()
		s2.radius = 0.5
		s2.height = 1.0
		b2.mesh = s2
		b2.position = Vector3(spec[0], spec[1], spec[2])
		b2.material_override = _emissive(Color(1, 0.14, 0.1), 3.5)
		w.add_child(b2)

# ------------------------------------------------------------- option 3
func _terrain() -> MeshInstance3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.016
	noise.fractal_octaves = 4
	var size := 300.0
	var seg := 110
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var heights := {}
	for iz in range(seg + 1):
		for ix in range(seg + 1):
			var x := -size / 2 + size * ix / seg
			var z := -size / 2 + size * iz / seg - 60.0
			var d := Vector2(x, z + 4).length()
			var flat_m := smoothstep(7.0, 34.0, d)
			var h := noise.get_noise_2d(x, z) * 7.5 * flat_m
			h += smoothstep(60.0, 150.0, -z) * 16.0  # rises to rear ridges
			h += smoothstep(45.0, 130.0, absf(x)) * 9.0
			heights[Vector2i(ix, iz)] = Vector3(x, h - 0.04, z)
	for iz in range(seg):
		for ix in range(seg):
			var a: Vector3 = heights[Vector2i(ix, iz)]
			var b: Vector3 = heights[Vector2i(ix + 1, iz)]
			var c: Vector3 = heights[Vector2i(ix, iz + 1)]
			var e: Vector3 = heights[Vector2i(ix + 1, iz + 1)]
			for v in [a, c, b, b, c, e]:
				st.set_uv(Vector2(v.x, v.z) / 3.0)
				st.add_vertex(v)
	st.generate_normals()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D dirt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	float n = texture(noise_tex, wp.xz / 31.0).r;
	float n2 = texture(noise_tex, wp.xz / 7.0 + 0.53).g;
	vec3 dirt = texture(dirt_alb, wp.xz / 2.8).rgb * vec3(0.68, 0.57, 0.44);
	vec3 grass = texture(grass_alb, wp.xz / 2.4).rgb * vec3(0.40, 0.47, 0.33);
	vec3 gravel = texture(gravel_alb, wp.xz / 3.4).rgb * vec3(0.52, 0.49, 0.45);
	float gm = smoothstep(0.42, 0.72, n * 0.7 + n2 * 0.45);
	vec3 alb = mix(dirt, grass, gm);
	float slope = 1.0 - wn.y;
	alb = mix(alb, gravel, smoothstep(0.16, 0.42, slope));
	float camp = 1.0 - smoothstep(6.0, 13.0, length(wp.xz - vec2(0.0, -2.0)));
	alb = mix(alb, dirt * 0.92, camp * 0.75);
	alb *= 0.78 + 0.44 * texture(noise_tex, wp.xz / 1.35).g;
	alb *= 0.88 + 0.24 * texture(noise_tex, wp.xz / 0.37).r;
	ALBEDO = alb;
	ROUGHNESS = 0.97;
	SPECULAR = 0.22;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("dirt_alb", _tex(PBR + "dirt_soft_albedo.jpg"))
	sm.set_shader_parameter("grass_alb", _tex(PBR + "grass_soft_albedo.jpg"))
	sm.set_shader_parameter("gravel_alb", _tex(PBR + "gravel_soft_albedo.jpg"))
	sm.set_shader_parameter("noise_tex", _tex(PBR + "gravel_rough.jpg"))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _rock(parent: Node, pos: Vector3, s: float) -> void:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = s
	sph.height = s * 1.7
	sph.radial_segments = 9
	sph.rings = 6
	mi.mesh = sph
	mi.position = pos + Vector3(0, s * 0.32, 0)
	mi.scale = Vector3(_rng.randf_range(0.8, 1.5), _rng.randf_range(0.55, 0.85),
		_rng.randf_range(0.8, 1.3))
	mi.rotation = Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf() * TAU,
		_rng.randf_range(-0.3, 0.3))
	mi.material_override = _mat("gravel", Color(0.68, 0.65, 0.60),
		Vector3(s, s, 1), 0.98, 0.0, 1.4)
	parent.add_child(mi)
	_blob(parent, pos, Vector2(s * 2.6, s * 2.2), 0.5)

func _pine(parent: Node, pos: Vector3, h: float) -> void:
	var t := Node3D.new()
	t.position = pos
	t.rotation.y = _rng.randf() * TAU
	parent.add_child(t)
	_cyl(t, Vector3(0, h * 0.22, 0), h * 0.035, h * 0.45,
		_mat("wood_planks", Color(0.30, 0.24, 0.20), Vector3(1, 3, 1)), Vector3.ZERO, 8)
	var fm := StandardMaterial3D.new()
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	fm.alpha_scissor_threshold = 0.42
	fm.albedo_texture = _tex(PBR + "foliage_pine_tint.png")
	fm.albedo_color = Color(0.21, 0.29, 0.22)
	fm.roughness = 1.0
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in range(3):
		var card := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(h * 0.48, h * 0.82)
		card.mesh = q
		card.position.y = h * 0.58
		card.rotation.y = i * PI / 3.0
		card.material_override = fm
		t.add_child(card)

func _tent(parent: Node, pos: Vector3, rot_y: float, tint: Color) -> void:
	var t := Node3D.new()
	t.position = pos
	t.rotation.y = rot_y
	parent.add_child(t)
	var prism := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(3.4, 2.1, 4.6)
	pm.left_to_right = 0.5
	prism.mesh = pm
	prism.position.y = 1.05
	prism.material_override = _mat("canvas", tint, Vector3(4, 3, 1), 0.96)
	# canvas set lives in old pbr folder (ambientCG Fabric019)
	(prism.material_override as StandardMaterial3D).albedo_texture = \
		_tex("res://assets/pbr/canvas_albedo.jpg")
	(prism.material_override as StandardMaterial3D).normal_texture = \
		_tex("res://assets/pbr/canvas_normal.jpg")
	t.add_child(prism)
	# dark doorway triangle flap + ridge pole + guy ropes
	_box(t, Vector3(0, 0.72, 2.32), Vector3(0.85, 1.45, 0.06),
		_flat(Color(0.10, 0.10, 0.09), 1.0))
	_beam(t, Vector3(0, 2.18, -2.6), Vector3(0, 2.18, 2.6), 0.035,
		_flat(Color(0.32, 0.28, 0.24), 0.9))
	var rope := _flat(Color(0.55, 0.52, 0.46), 1.0)
	for sx in [-1.7, 1.7]:
		for sz in [-2.2, 2.2]:
			_beam(t, Vector3(sx * 0.55, 1.55, sz), Vector3(sx * 1.55, 0.02, sz * 1.25),
				0.014, rope)
	_blob(parent, pos, Vector2(5.2, 6.2), 0.5, -rot_y)

func _opt3_camp() -> void:
	_setup_env("qwantani_dawn_puresky_4k.hdr", deg_to_rad(-218.0),
		Vector3(-19, -118, 0), Color(1.0, 0.76, 0.54), 1.45,
		Color(0.40, 0.39, 0.42), 22.0, 155.0, 0.42, 0.95, 0.90, 0.34, 0.34)
	var w := _world
	w.add_child(_terrain())
	# worn path to tents
	_blob(w, Vector3(-1.5, 0.01, -6), Vector2(2.2, 9), 0.16, 0.18)
	_blob(w, Vector3(2.5, 0.01, -7), Vector2(2.0, 10), 0.14, -0.22)

	_tent(w, Vector3(-10.5, 0, -16.5), deg_to_rad(55), Color(0.34, 0.36, 0.27))
	_tent(w, Vector3(7.6, 0, -12.5), deg_to_rad(-32), Color(0.46, 0.42, 0.33))
	_tent(w, Vector3(-13.5, 0.4, -22), deg_to_rad(48), Color(0.40, 0.42, 0.33))
	_tent(w, Vector3(15, 0.6, -26), deg_to_rad(-55), Color(0.44, 0.40, 0.32))

	# sandbag wall arc right-mid
	var bag_mat := StandardMaterial3D.new()
	bag_mat.albedo_texture = _tex("res://assets/pbr/canvas_albedo.jpg")
	bag_mat.albedo_color = Color(0.66, 0.59, 0.45)
	bag_mat.roughness = 1.0
	bag_mat.uv1_scale = Vector3(2, 1, 1)
	for row in range(4):
		for i in range(9):
			var ang := deg_to_rad(-38 + i * 9.5)
			var bp := Vector3(6.2 + sin(ang) * 3.4, 0.16 + row * 0.27,
				-6.5 - cos(ang) * 1.2 + row * 0.05)
			var bag := MeshInstance3D.new()
			var sph := SphereMesh.new()
			sph.radius = 0.34
			sph.height = 0.5
			sph.radial_segments = 10
			sph.rings = 6
			bag.mesh = sph
			bag.position = bp + Vector3(_rng.randf_range(-0.04, 0.04), 0,
				_rng.randf_range(-0.04, 0.04))
			bag.scale = Vector3(1.35, 0.62, 0.85)
			bag.rotation.y = -ang + _rng.randf_range(-0.12, 0.12)
			bag.material_override = bag_mat
			w.add_child(bag)
	_blob(w, Vector3(6.2, 0, -7.2), Vector2(6.4, 2.6), 0.5)

	# campfire left-mid: stone ring, logs, emissive coals, warm omni
	var fire_pos := Vector3(-4.6, 0, -5.2)
	for i in range(11):
		var ang := i / 11.0 * TAU
		_rock(w, fire_pos + Vector3(cos(ang) * 0.72, 0, sin(ang) * 0.72), 0.17)
	var log_mat := _mat("wood_planks", Color(0.26, 0.20, 0.16), Vector3(1, 1, 1))
	for i in range(5):
		var ang := i / 5.0 * TAU + 0.4
		_beam(w, fire_pos + Vector3(cos(ang) * 0.55, 0.06, sin(ang) * 0.55),
			fire_pos + Vector3(0, 0.34, 0), 0.07, log_mat)
	var coals := MeshInstance3D.new()
	var cs := SphereMesh.new()
	cs.radius = 0.34
	cs.height = 0.4
	coals.mesh = cs
	coals.position = fire_pos + Vector3(0, 0.12, 0)
	coals.scale.y = 0.55
	coals.material_override = _emissive(Color(1.0, 0.42, 0.12), 2.6)
	w.add_child(coals)
	var fire := OmniLight3D.new()
	fire.position = fire_pos + Vector3(0, 0.7, 0)
	fire.light_color = Color(1.0, 0.55, 0.25)
	fire.light_energy = 1.15
	fire.omni_range = 8.5
	fire.omni_attenuation = 1.5
	w.add_child(fire)
	_blob(w, fire_pos, Vector2(2.2, 2.2), 0.55)
	# log benches
	_beam(w, Vector3(-6.1, 0.24, -4.4), Vector3(-5.2, 0.24, -6.3), 0.17, log_mat)
	_beam(w, Vector3(-3.2, 0.24, -6.2), Vector3(-4.0, 0.24, -4.2), 0.17, log_mat)

	# crates / barrels / jerrycans cluster
	_prop(w, "res://assets/models_v11/prop_military_crate_lod.glb", Vector3(3.9, 0, -3.6), -0.4)
	_prop(w, "res://assets/models_v11/prop_wooden_crate_lod.glb", Vector3(4.7, 0, -4.3), 0.3)
	_prop(w, "res://assets/models_v11/prop_jerrycan_green_lod.glb", Vector3(3.3, 0, -3.0), 0.8)
	_prop(w, "res://assets/models_v11/prop_barrel_rusty_lod.glb", Vector3(-3.6, 0, -8.8), 0.0, 1.0, Color(0.55, 0.50, 0.45))
	_prop(w, "res://assets/models_v11/prop_barrel_rusty_lod.glb", Vector3(-4.3, 0, -9.3), 1.0, 1.0, Color(0.55, 0.50, 0.45))
	_blob(w, Vector3(4.2, 0, -3.9), Vector2(2.6, 1.9), 0.55)
	# foreground rocks framing bottom corners
	_rock(w, Vector3(-3.1, 0, 1.8), 0.55)
	_rock(w, Vector3(3.4, 0, 1.2), 0.42)
	_rock(w, Vector3(5.8, 0, -1.5), 0.7)
	_rock(w, Vector3(-6.2, 0, -2.0), 0.85)
	for i in range(26):
		var rx := _rng.randf_range(-34, 34)
		var rz := _rng.randf_range(-46, -6)
		if Vector2(rx, rz).length() < 9.0:
			continue
		_rock(w, Vector3(rx, _rng.randf_range(0, 1.2), rz), _rng.randf_range(0.3, 1.5))
	# grass tufts near hero
	for i in range(42):
		var gx := _rng.randf_range(-11, 11)
		var gz := _rng.randf_range(-14, 2.5)
		if Vector2(gx, gz).length() < 2.6:
			continue
		_prop(w, "res://assets/models_v11/prop_grass_tuft_lod.glb",
			Vector3(gx, 0, gz), _rng.randf() * TAU, _rng.randf_range(0.3, 0.55),
			Color(0.50, 0.54, 0.44))
	# pine clusters mid + far (fog silhouettes)
	for spec in [[-21, -36, 6.5], [-25, -42, 7.5], [22.5, -38, 7.0], [26, -46, 8],
			[-15, -48, 7.5], [16, -52, 8], [-31, -54, 8.5], [33, -58, 8.5],
			[-8, -62, 8.5], [9, -68, 9], [-42, -68, 9], [44, -72, 9],
			[-23, -78, 10], [28, -84, 10], [-35, -44, 6.0], [37, -50, 6.5],
			[-18, -58, 7.0], [20, -64, 7.5]]:
		_pine(w, Vector3(spec[0], _rng.randf_range(0.2, 2.2), spec[1]), spec[2])
	# watchtower silhouette rear-right
	var tw := Node3D.new()
	tw.position = Vector3(25, 1.6, -60)
	w.add_child(tw)
	var tw_mat := _mat("wood_planks", Color(0.34, 0.29, 0.24), Vector3(2, 2, 1))
	for lx in [-1.5, 1.5]:
		for lz in [-1.5, 1.5]:
			_beam(tw, Vector3(lx, 0, lz), Vector3(lx * 0.72, 6.4, lz * 0.72), 0.13, tw_mat)
	_box(tw, Vector3(0, 6.6, 0), Vector3(3.4, 0.25, 3.4), tw_mat)
	_box(tw, Vector3(0, 7.7, -1.55), Vector3(3.4, 2.0, 0.14), tw_mat)
	_box(tw, Vector3(-1.55, 7.7, 0), Vector3(0.14, 2.0, 3.4), tw_mat)
	_box(tw, Vector3(1.55, 7.7, 0), Vector3(0.14, 2.0, 3.4), tw_mat)
	var tw_roof := _box(tw, Vector3(0, 9.15, 0), Vector3(4.1, 0.16, 4.1),
		_mat("metal_roof", Color(0.32, 0.30, 0.28), Vector3(3, 1, 1)))
	tw_roof.rotation.z = 0.1
	_box(tw, Vector3(0, 7.9, 1.62), Vector3(0.5, 0.5, 0.12),
		_emissive(Color(1.0, 0.78, 0.48), 2.2), Vector3.ZERO, false)
	# layered mountain ridges (displaced cones, fog does the aerial work)
	var ridge_mat := _mat("gravel", Color(0.23, 0.26, 0.31), Vector3(18, 6, 1), 1.0, 0.0, 0.4)
	for spec in [[-70, -150, 95, 34], [10, -175, 120, 44], [85, -155, 100, 37],
			[-130, -120, 90, 30], [140, -125, 95, 32], [-28, -160, 80, 38],
			[48, -165, 85, 40]]:
		var m := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = spec[2] * 0.06
		cm.bottom_radius = spec[2] * 0.62
		cm.height = spec[3]
		cm.radial_segments = 23
		m.mesh = cm
		m.position = Vector3(spec[0], spec[3] / 2.0 - 4, spec[1])
		m.scale = Vector3(1.5, 1, 0.62)
		m.rotation.y = _rng.randf() * TAU
		m.material_override = ridge_mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(m)

# ------------------------------------------------------------------- run
func _shot(fname: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png("res://../screenshots".path_join(fname))
	print("[LOBBYBG] shot ", fname, " ", img.get_size(), " err=", err)

func _ready() -> void:
	_rng.seed = 57
	var only := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--opt="):
			only = int(a.trim_prefix("--opt="))
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	RenderingServer.directional_shadow_atlas_set_size(2048, false)
	_vignette()
	var builders := {1: _opt1_warehouse, 2: _opt2_rooftop, 3: _opt3_camp}
	var names := {1: "v57-lobbybg1-warehouse", 2: "v57-lobbybg2-rooftop",
		3: "v57-lobbybg3-camp"}
	for opt in [1, 2, 3]:
		if only != 0 and opt != only:
			continue
		_world = Node3D.new()
		add_child(_world)
		print('[LOBBYBG] building opt ', opt)
		builders[opt].call()
		print('[LOBBYBG] built, settling')
		_char = Node3D.new()
		_char.set_script(CharacterPreviewScript)
		_char.position = Vector3(-0.15, 0.0, 0)
		_char.rotation.y = deg_to_rad(-8)
		_world.add_child(_char)
		for n in _char.get_children():
			if n is MeshInstance3D and (n as MeshInstance3D).mesh is CylinderMesh:
				(n as MeshInstance3D).visible = false
		_blob(_world, Vector3(-0.15, 0.0, 0), Vector2(1.5, 1.5), 0.8)
		await get_tree().create_timer(0.9).timeout
		await _shot(names[opt] + "-char.png")
		_char.visible = false
		await get_tree().create_timer(0.25).timeout
		await _shot(names[opt] + "-empty.png")
		remove_child(_world)
		_world.queue_free()
		await get_tree().create_timer(0.3).timeout
	print("[LOBBYBG] DONE")
	get_tree().quit()
