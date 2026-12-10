class_name CharacterLook
extends RefCounted
# Realistic soldier look for the CC0 Quaternius soldier model (v0.3.0).
# The base model is stylised with flat colours; this replaces its materials
# with original procedural camo/fabric textures, muted military colours,
# realistic skin tone and roughness, and shrinks the head/hands bones toward
# realistic proportions. Used by player.gd (match) and character_preview.gd
# (lobby/inventory) so both look the same.
#
# v0.4.0 (Omer feedback: PUBG-like, beard, heavier build, backpack):
# Blender was not available on the build box, so the edit is done in code:
#  - heavier build: bind-pose vertices widened by a smooth height band
#    (torso x1.17, hips x1.14, limbs x1.05-1.10, slight belly) on a cached
#    copy of the mesh; skin weights/UVs untouched, all 50 clips still play.
#  - face: the model's visor surface becomes skin (it IS the face geometry;
#    there is no head under it), plus original-geometry eyes/brows/nose and
#    a full beard + moustache + sideburns attached to the Head bone.
#  - backpack: original primitive build (main/flap/rear+side pouches,
#    bedroll, straps) attached to Spine2, always visible in lobby + match.
# Gear holders use scale x100: the rig node is 0.01 (cm), so holder-local
# units are metres at the model's 0.92 instance scale.

const CAMO := {
	"woodland": "res://assets/textures/camo_woodland.jpg",
	"desert": "res://assets/textures/camo_desert.jpg",
	"dark": "res://assets/textures/camo_dark.jpg",
}
static var _tex_cache := {}
static var _heavy_cache := {}

static func _tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path]

static func _mat(albedo: Color, rough: float, tex: Texture2D = null,
		uv_scale := 2.2, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	if tex:
		m.albedo_texture = tex
		m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	m.roughness = rough
	m.metallic = metallic
	return m

## variant: woodland | desert | dark. accent: muted team/outfit colour used
## only on small parts (shoulder pads / helmet band), never the whole uniform.
static func apply(inst: Node, variant := "woodland", accent := Color(0.35, 0.4, 0.3),
		backpack_color := Color(0, 0, 0, 0)) -> Array:
	var camo := _tex(CAMO.get(variant, CAMO["woodland"]))
	var skin_tex := _tex("res://assets/textures/skin.jpg")
	var mats := {
		# uniform jacket + trousers: camo fabric
		"Character_Main": _mat(Color(0.92, 0.92, 0.88), 0.92, camo),
		"Pants": _mat(Color(0.78, 0.78, 0.74), 0.94, camo),
		# skin: warm realistic tone, slight sheen
		"Skin": _mat(Color(1.0, 0.96, 0.92), 0.62, skin_tex, 1.0),
		# helmet / vest / gear: matte olive-grey polymer & webbing
		"DarkGrey": _mat(Color(0.23, 0.25, 0.22), 0.85),
		"Grey": _mat(accent.darkened(0.25), 0.8),
		"Grey2": _mat(Color(0.32, 0.34, 0.30), 0.88),
		"LightGrey": _mat(Color(0.45, 0.46, 0.42), 0.85),
		"Black": _mat(Color(0.08, 0.08, 0.09), 0.7),
		# boots / leather parts
		"Wood": _mat(Color(0.30, 0.22, 0.15), 0.8),
		"DarkWood": _mat(Color(0.20, 0.15, 0.10), 0.82),
		"Red": _mat(accent.darkened(0.35), 0.8),
		# realistic soldier (CC-BY BAMEN) material names
		"Soldier_Clothes": _mat(Color(0.95, 0.95, 0.90), 0.92, camo),
		"Soldier_Fabric": _mat(Color(0.80, 0.80, 0.76), 0.94, camo),
		"Soldier_Armor": _mat(Color(0.30, 0.33, 0.27), 0.85, camo, 3.0),
		"Soldier_Flesh": _mat(Color(1.05, 0.98, 0.92), 0.60, skin_tex, 1.0),
		"Soldier_Skin": _mat(Color(0.16, 0.17, 0.16), 0.7),
		"Soldier_Iron": _mat(Color(0.22, 0.24, 0.23), 0.45, null, 1.0, 0.6),
		"Soldier_Metal": _mat(Color(0.35, 0.37, 0.36), 0.38, null, 1.0, 0.7),
		"Soldier_Elements": _mat(accent.darkened(0.2), 0.8),
		"Soldier_Shoes": _mat(Color(0.16, 0.13, 0.10), 0.85),
		"Soldier_Boots": _mat(Color(0.13, 0.11, 0.09), 0.85),
		# visor surface is the face itself -> skin, beard/eyes added below
		"Soldier_Glass": _mat(Color(1.02, 0.90, 0.80), 0.58, skin_tex, 1.0),
	}
	var applied: Array = []
	var baked := ["AK", "GrenadeLauncher", "Knife_1", "Knife_2", "Pistol",
		"Revolver", "Revolver_Small", "RocketLauncher", "ShortCannon",
		"Shotgun", "Shovel", "SMG", "Sniper", "Sniper_2"]
	var stack: Array = [inst]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is BoneAttachment3D and String(n.name) in baked:
			(n as Node3D).visible = false
			continue
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh and mi.skin and mi.mesh.get_surface_count() > 5:
				mi.mesh = _heavier(mi.mesh)
			if mi.mesh:
				for s in range(mi.mesh.get_surface_count()):
					var src := mi.mesh.surface_get_material(s)
					if src is StandardMaterial3D and mats.has(src.resource_name):
						var dup: StandardMaterial3D = mats[src.resource_name].duplicate()
						dup.resource_name = src.resource_name
						dup.emission_enabled = true
						dup.emission = Color(1.0, 0.25, 0.15)
						dup.emission_energy_multiplier = 0.0
						mi.set_surface_override_material(s, dup)
						applied.append(dup)
		if n is Skeleton3D:
			_fix_proportions(n as Skeleton3D)
		for c in n.get_children():
			stack.append(c)
	_attach_gear(inst, camo, accent, backpack_color)
	return applied

static func _fix_proportions(skel: Skeleton3D) -> void:
	# Stylised model has an oversized head/hands; scale bones toward
	# realistic proportions. Animation clips key position/rotation, so
	# pose scale persists while playing.
	for bone_name in skel.get_bone_count():
		var nm := skel.get_bone_name(bone_name)
		if nm == "Head":  # toon model only; realistic head is mixamorig:Head
			skel.set_bone_pose_scale(bone_name, Vector3.ONE * 0.72)
		elif nm.begins_with("Index") or nm.begins_with("Middle") \
				or nm.begins_with("Pinky") or nm.begins_with("Thumb"):
			skel.set_bone_pose_scale(bone_name, Vector3.ONE * 0.85)

# ---------------- heavier build (bind-pose vertex widen) ----------------
static func _width_factor(y: float) -> float:
	# smooth height band: legs -> hips/belly -> torso -> chest -> head
	var keys := [[0.0, 1.05], [0.6, 1.10], [0.95, 1.145], [1.25, 1.175],
		[1.55, 1.13], [1.75, 1.03], [2.15, 1.02]]
	if y <= keys[0][0]:
		return keys[0][1]
	for i in range(1, keys.size()):
		if y <= keys[i][0]:
			var t: float = (y - keys[i - 1][0]) / (keys[i][0] - keys[i - 1][0])
			return lerpf(keys[i - 1][1], keys[i][1], t * t * (3.0 - 2.0 * t))
	return keys[-1][1]

static func _heavier(src: Mesh) -> Mesh:
	var key := src.get_instance_id()
	if _heavy_cache.has(key):
		return _heavy_cache[key]
	var out := ArrayMesh.new()
	for s in range(src.get_surface_count()):
		var arrays := src.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in range(verts.size()):
			var v := verts[i]
			var f := _width_factor(v.y)
			var belly := 0.0
			if v.z > 0.04 and v.y > 0.92 and v.y < 1.38:
				belly = 0.028 * sin((v.y - 0.92) / 0.46 * PI)
			verts[i] = Vector3(v.x * f, v.y,
				0.01 + (v.z - 0.01) * (1.0 + (f - 1.0) * 1.15) + belly)
			if normals.size() == verts.size():
				var nrm := normals[i]
				normals[i] = Vector3(nrm.x / f, nrm.y,
					nrm.z / (1.0 + (f - 1.0) * 1.15)).normalized()
		arrays[Mesh.ARRAY_VERTEX] = verts
		if normals.size() == verts.size():
			arrays[Mesh.ARRAY_NORMAL] = normals
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var m := src.surface_get_material(s)
		if m:
			out.surface_set_material(s, m)
	_heavy_cache[key] = out
	return out

# ---------------- beard / face / backpack (original geometry) ----------------
static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material,
		scale := Vector3.ONE, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.scale = scale
	mi.rotation = rot
	mesh.material = mat
	parent.add_child(mi)
	return mi

static func _sphere() -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 20
	m.rings = 12
	return m

static func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

static func _attach(skel: Skeleton3D, bone: String, gear_name: String) -> Node3D:
	for c in skel.get_children():
		if c.name == gear_name:
			skel.remove_child(c)
			c.free()
	var att := BoneAttachment3D.new()
	att.name = gear_name
	att.bone_name = bone
	skel.add_child(att)
	var holder := Node3D.new()
	holder.scale = Vector3.ONE * 100.0  # rig node is 0.01 -> holder metres
	att.add_child(holder)
	return holder

static func _attach_gear(inst: Node, camo: Texture2D, accent: Color,
		backpack_color: Color) -> void:
	var skel: Skeleton3D = null
	var stack: Array = [inst]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Skeleton3D:
			skel = n
			break
		for c in n.get_children():
			stack.append(c)
	if skel == null or skel.find_bone("mixamorig_Head") < 0:
		return
	# --- beard + face details on Head bone (holder +z = forward, +y = up)
	var hair := _mat(Color(0.075, 0.055, 0.045), 1.0)
	var head := _attach(skel, "mixamorig_Head", "GearBeard")
	_part(head, _sphere(), Vector3(0, 0.045, 0.100), hair, Vector3(0.185, 0.21, 0.09))
	_part(head, _sphere(), Vector3(0, -0.015, 0.110), hair, Vector3(0.115, 0.13, 0.07))
	_part(head, _sphere(), Vector3(0, 0.080, 0.130), hair, Vector3(0.115, 0.038, 0.04))
	for side in [-1.0, 1.0]:
		_part(head, _box(Vector3(0.032, 0.14, 0.065)),
			Vector3(side * 0.088, 0.090, 0.065), hair, Vector3.ONE, Vector3(0.08, 0, side * 0.06))
		var eye_mat := _mat(Color(0.10, 0.06, 0.04), 0.25)
		_part(head, _sphere(), Vector3(side * 0.037, 0.128, 0.120), eye_mat,
			Vector3(0.023, 0.017, 0.014))
		_part(head, _box(Vector3(0.040, 0.010, 0.014)),
			Vector3(side * 0.038, 0.150, 0.120), hair, Vector3.ONE, Vector3(0, 0, -side * 0.14))
	var nose_mat := _mat(Color(0.72, 0.52, 0.40), 0.6)
	_part(head, _box(Vector3(0.027, 0.052, 0.038)), Vector3(0, 0.100, 0.130),
		nose_mat, Vector3.ONE, Vector3(0.38, 0, 0))
	# --- backpack on Spine2 (holder +z = forward, so rear parts sit at -z)
	var pack_base := backpack_color if backpack_color.a > 0.0 else accent.darkened(0.30)
	var pack_mat := _mat(pack_base.lightened(0.95), 0.92, camo, 2.6)
	var flap_mat := _mat(pack_base.lightened(0.45), 0.9, camo, 2.6)
	var pouch_mat := _mat(pack_base.lightened(0.70), 0.92, camo, 3.2)
	var strap_mat := _mat(Color(0.16, 0.17, 0.15), 0.9)
	var roll_mat := _mat(Color(0.34, 0.38, 0.28), 0.95, camo, 2.0)
	var pack := _attach(skel, "mixamorig_Spine2", "GearBackpack")
	pack.position = Vector3(0, -20.0, -16.0)  # attachment space is cm
	_part(pack, _sphere(), Vector3.ZERO, pack_mat, Vector3(0.345, 0.46, 0.20))
	_part(pack, _box(Vector3(0.35, 0.14, 0.22)), Vector3(0, 0.185, -0.01), flap_mat)
	_part(pack, _box(Vector3(0.25, 0.24, 0.08)), Vector3(0, -0.06, -0.13), pouch_mat)
	_part(pack, _box(Vector3(0.18, 0.09, 0.05)), Vector3(0, 0.11, -0.145), pouch_mat)
	for side in [-1.0, 1.0]:
		_part(pack, _box(Vector3(0.095, 0.26, 0.17)), Vector3(side * 0.20, -0.08, 0), pouch_mat)
		_part(pack, _box(Vector3(0.055, 0.42, 0.025)), Vector3(side * 0.12, 0.13, 0.345), strap_mat)
		_part(pack, _box(Vector3(0.05, 0.07, 0.03)), Vector3(side * 0.11, 0.16, -0.145),
			_mat(Color(0.30, 0.31, 0.30), 0.45, null, 1.0, 0.6))
	var roll := CylinderMesh.new()
	roll.top_radius = 0.078
	roll.bottom_radius = 0.078
	roll.height = 0.37
	roll.radial_segments = 14
	_part(pack, roll, Vector3(0, 0.27, -0.035), roll_mat, Vector3.ONE, Vector3(0, 0, PI / 2.0))
