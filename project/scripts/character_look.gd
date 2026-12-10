class_name CharacterLook
extends RefCounted
# Realistic soldier look for the CC0 Quaternius soldier model (v0.3.0).
# The base model is stylised with flat colours; this replaces its materials
# with original procedural camo/fabric textures, muted military colours,
# realistic skin tone and roughness, and shrinks the head/hands bones toward
# realistic proportions. Used by player.gd (match) and character_preview.gd
# (lobby/inventory) so both look the same.

const CAMO := {
	"woodland": "res://assets/textures/camo_woodland.jpg",
	"desert": "res://assets/textures/camo_desert.jpg",
	"dark": "res://assets/textures/camo_dark.jpg",
}
static var _tex_cache := {}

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
static func apply(inst: Node, variant := "woodland", accent := Color(0.35, 0.4, 0.3)) -> Array:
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
		"Soldier_Glass": _mat(Color(0.10, 0.16, 0.18), 0.15, null, 1.0, 0.4),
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
