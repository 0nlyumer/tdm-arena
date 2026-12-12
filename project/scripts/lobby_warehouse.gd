extends RefCounted
# Lobby backdrop FINAL (Omer 12 Dec): option 1 warehouse yard golden
# hour, integrated from dev_v57_lobbybg harness. Shipping assets only:
# assets/lobby1/ (2K sky + downscaled option-1 PBR sets); options 2/3
# assets stay excluded in export_presets. ACES + hero key + vignette
# (vignette rect lives in lobby.gd UI layer).

const PBR := "res://assets/lobby1/"
const NEUTRAL := {"corrugated": "container_neutral", "asphalt": "asphalt_neutral",
	"metal_roof": "roof_neutral"}

var _world: Node3D
# Child Y phone tier: placement/design FINAL lock hai, sirf render cost
# tier se bandha hai. Default ti=2 (HD) = purana look bilkul waisa.
var _ti := 2
var _shadows := true

static func build(vp: SubViewport, ti := 2, shadows := true) -> void:
	var b = load("res://scripts/lobby_warehouse.gd").new()
	b._ti = ti
	b._shadows = shadows
	b._world = Node3D.new()
	b._world.name = "WarehouseBackdrop"
	vp.add_child(b._world)
	b._opt1_warehouse()

## Far/thin dressing shadow pass se bahar: fog mein 40 m+ ke saaye
## parhe nahi jate, lekin har caster shadow atlas mein dobara draw
## hota tha (crane/skyline/chimney/container rails).
func _cast_off(root: Node) -> void:
	if root is MeshInstance3D:
		(root as MeshInstance3D).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in root.get_children():
		_cast_off(c)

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
	# Child Y: Smooth par shadow band (match tier jaisa), shadows
	# setting bhi lobby mein lage (pehle lobby hamesha shadow on tha).
	sun.shadow_enabled = _ti > 0 and _shadows
	sun.shadow_blur = 2.2
	sun.shadow_bias = 0.05
	sun.shadow_normal_bias = 0.8
	sun.shadow_opacity = 0.96
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits = true
	# Hero 3 m par hai, yard fog 38 m se; 160 m shadow far skyline ko
	# bhi atlas mein kheenchta tha. Balanced 55 / HD 80 / HDR+ purana.
	sun.directional_shadow_max_distance = [40.0, 55.0, 80.0, 160.0, 160.0][_ti]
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
	pano.panorama = _tex("res://assets/lobby1/" + sky_file)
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
	env.glow_enabled = _ti > 0  # Smooth: bloom mip passes band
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
	key.light_energy = 2.0
	key.spot_range = 12.0
	key.spot_angle = 26.0
	key.spot_attenuation = 1.1
	_world.add_child(key)
	key.look_at(Vector3(0.0, 1.0, 0))
	var rim := SpotLight3D.new()
	rim.position = Vector3(2.8, 2.6, -3.4)
	rim.light_color = Color(1.0, 0.72, 0.45)
	rim.light_energy = 1.5
	rim.spot_range = 12.0
	rim.spot_angle = 24.0
	rim.spot_attenuation = 1.1
	_world.add_child(rim)
	rim.look_at(Vector3(0.0, 1.15, 0))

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
uniform vec4 tint : source_color = vec4(1.18, 1.16, 1.22, 1.0);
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
	alb = mix(vec3(0.34, 0.35, 0.37), alb, 0.30 + 0.70 * detail);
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
			_box(c, Vector3(sx, 0, sz), Vector3(0.16, 2.62, 0.16), rail,
				Vector3.ZERO, false)
	for sy in [-1.24, 1.24]:
		_box(c, Vector3(0, sy, 1.18), Vector3(12.2, 0.14, 0.1), rail,
			Vector3.ZERO, false)
		_box(c, Vector3(0, sy, -1.18), Vector3(12.2, 0.14, 0.1), rail,
			Vector3.ZERO, false)
	# door end (+x) with existing door texture
	var dm := StandardMaterial3D.new()
	dm.albedo_texture = _tex("res://assets/textures/container_door.png")
	dm.albedo_color = tint * 1.25
	dm.roughness = 0.85
	_box(c, Vector3(6.12, 0, 0), Vector3(0.06, 2.5, 2.34), dm,
		Vector3.ZERO, false)
	_blob(parent, Vector3(pos.x, 0.0, pos.z), Vector2(13.4, 3.6), 0.55, -rot_y)

func _opt1_warehouse() -> void:
	_setup_env("industrial_sunset_2k.hdr", deg_to_rad(-163.0),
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
		_box(wh, Vector3(dx, 2.6, 7.06), Vector3(5.4, 5.2, 0.12), door_mat,
			Vector3.ZERO, false)
		_box(wh, Vector3(dx, 5.45, 7.3), Vector3(5.8, 0.18, 0.7),
			_mat("rusted_metal", Color(0.4, 0.36, 0.33), Vector3(3, 1, 1)),
			Vector3.ZERO, false)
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
	_cast_off(cr)  # 88 m door silhouette: shadow kabhi nahi parha gaya

	# ---- distant industrial skyline silhouettes in fog
	for spec in [[-52, -105, 26, 15], [-24, -118, 34, 11], [18, -112, 28, 17],
			[48, -100, 24, 12], [72, -118, 36, 19], [-78, -95, 22, 10]]:
		_building(w, Vector3(spec[0], spec[3] / 2.0, spec[1]),
			Vector3(spec[2], spec[3], 12), 0.0, Color(0.52, 0.48, 0.46), 0.55)
	# chimneys with warning lights
	for cx in [-38.0, 34.0]:
		var chim := _cyl(w, Vector3(cx, 17, -108), 1.3, 34,
			_mat("brick", Color(0.55, 0.46, 0.42), Vector3(3, 10, 1)),
			Vector3.ZERO, 14)
		chim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var warn := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.45
		sph.height = 0.9
		warn.mesh = sph
		warn.position = Vector3(cx, 34.6, -108)
		warn.material_override = _emissive(Color(1, 0.16, 0.1), 3.0)
		warn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(warn)

	# ---- light poles (emissive heads + 2 real omnis)
	var pole_mat := _mat("rusted_metal", Color(0.34, 0.35, 0.36), Vector3(1, 3, 1))
	for spec in [[-6.8, -9.0, true], [7.2, -17.0, true], [-9.5, -30.0, false],
			[11.0, -44.0, false]]:
		var pole := _cyl(w, Vector3(spec[0], 3.6, spec[1]), 0.09, 7.2, pole_mat)
		pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_box(w, Vector3(spec[0] + (0.7 if spec[0] < 0 else -0.7), 7.15, spec[1]),
			Vector3(1.5, 0.1, 0.1), pole_mat, Vector3.ZERO, false)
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
		var post := _cyl(w, Vector3(fx, 1.3, -21 - (fx + 13) * 0.32),
			0.045, 2.6, pole_mat)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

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
	_box(parent, pos, size, m, Vector3(0, rot_y, 0), false)
	# roof slab + parapet cap so tops don't read as flat boxes
	_box(parent, pos + Vector3(0, size.y / 2.0 + 0.25, 0),
		Vector3(size.x + 0.5, 0.5, size.z + 0.5),
		_mat("concrete", tint * 0.8, Vector3(4, 1, 1)), Vector3(0, rot_y, 0),
		false)

