class_name WeaponSkins
extends RefCounted
# Weapon skins (firearms): every gun x every finish, own names/designs,
# procedural textures (project/tools_src/gen_weapon_skins.py ->
# assets/textures/skins/). No ripped game art/names.
#
# A skin item id is "skin_<gun>_<finish>" (inventory_data.gd synthesizes
# the catalog entry). Equipped/owned state lives in GS profile
# "weapon_skins" (game_state.gd); the legacy global gun_skin items
# (skin_factory/desert/jungle/royal/gold) migrate onto all 8 guns.
#
# apply() remaps a gun instance's surface materials by ORIGINAL material
# name role before the held-gun merge (player.gd) / in the armory preview
# (lobby.gd): furniture -> main pattern, metal -> per-finish role
# (main/accent/dark), rubber -> dark grip, lens/brass/shell kept as-is.
# Gun UVs are box-mapped world coords x6, so patterns sit at a true
# metre scale on every gun; uv_scale per finish tunes tile size.

const GUNS := ["viper", "bear", "falcon", "wasp", "hornet", "marksman",
	"ridge", "longshot", "kite", "twin", "pump", "pistol", "crossbow",
	"pan", "machete", "crowbar", "sickle", "buzzsaw"]
# v5.7 P- display names (same as Weapons.DATA name; ids unchanged)
const GUN_SHORT := {"viper": "P-416", "bear": "P-47", "falcon": "P-SCAR",
	"wasp": "P-Uzi", "hornet": "P-UMP", "marksman": "P-98",
	"ridge": "P-24", "longshot": "P-AWM", "kite": "P-SKS",
	"twin": "P-686", "pump": "P-1897", "pistol": "P-92",
	"crossbow": "P-Crossbow", "pan": "P-Pan", "machete": "P-Machete",
	"crowbar": "P-Crowbar", "sickle": "P-Sickle",
	"buzzsaw": "P-249"}

# finish fields: name/rarity/price/display/desc (catalog), color (legacy
# preview tint), metallic/roughness (main), accent_metallic/
# accent_roughness, metal_role main|accent|dark, dark (grip/metal-dark
# colour), uv_scale, emission (energy; 0 = none, needs _emissive tex),
# legacy (old global item id this finish maps to for preview tint).
const FINISHES := {
	"factory": {"name": "Factory Finish", "rarity": "aam", "price": 0,
		"display": Color(0.62, 0.65, 0.70), "color": Color(1, 1, 1),
		"desc": "Factory finish, asal rang", "legacy": "skin_factory"},
	"desert": {"name": "Registaan Camo", "rarity": "aam", "price": 0,
		"display": Color(0.88, 0.70, 0.42), "color": Color(0.80, 0.68, 0.48),
		"desc": "Registaan camo, ret mein ghul jaye", "legacy": "skin_desert",
		"metallic": 0.25, "roughness": 0.62, "accent_metallic": 0.35,
		"accent_roughness": 0.55, "metal_role": "accent",
		"dark": Color(0.16, 0.13, 0.09), "uv_scale": 0.8, "emission": 0.0},
	"jungle": {"name": "Jungle Camo", "rarity": "khas", "price": 900,
		"display": Color(0.25, 0.72, 0.35), "color": Color(0.42, 0.58, 0.36),
		"desc": "Jungle hara camo, jhaadiyon ka saathi", "legacy": "skin_jungle",
		"metallic": 0.25, "roughness": 0.62, "accent_metallic": 0.35,
		"accent_roughness": 0.55, "metal_role": "accent",
		"dark": Color(0.07, 0.10, 0.06), "uv_scale": 0.8, "emission": 0.0},
	"violet": {"name": "Baingani Sitaaray", "rarity": "shahi", "price": 1800,
		"display": Color(0.60, 0.35, 0.95), "color": Color(0.52, 0.36, 0.78),
		"desc": "Baingani raat, sitaaron ki chamak", "legacy": "skin_royal",
		"metallic": 0.55, "roughness": 0.38, "accent_metallic": 0.75,
		"accent_roughness": 0.30, "metal_role": "accent",
		"dark": Color(0.08, 0.05, 0.14), "uv_scale": 0.55, "emission": 0.22},
	"crimson": {"name": "Laal Carbon", "rarity": "shahi", "price": 2200,
		"display": Color(0.92, 0.16, 0.20), "color": Color(0.72, 0.16, 0.18),
		"desc": "Gehra laal carbon, kaalay hisay", "legacy": "skin_royal",
		"metallic": 0.60, "roughness": 0.34, "accent_metallic": 0.65,
		"accent_roughness": 0.36, "metal_role": "accent",
		"dark": Color(0.05, 0.04, 0.05), "uv_scale": 0.7, "emission": 0.0},
	"midnight_gold": {"name": "Kaala Sunehra", "rarity": "shahi", "price": 2600,
		"display": Color(0.95, 0.75, 0.25), "color": Color(0.30, 0.26, 0.18),
		"desc": "Kaali banduq, sunehri lakeerain", "legacy": "skin_gold",
		"metallic": 0.70, "roughness": 0.32, "accent_metallic": 0.88,
		"accent_roughness": 0.26, "metal_role": "dark",
		"dark": Color(0.04, 0.04, 0.05), "uv_scale": 0.6, "emission": 0.0},
	"glacier": {"name": "Barf Neela", "rarity": "legend", "price": 3500,
		"display": Color(0.45, 0.80, 1.00), "color": Color(0.55, 0.78, 0.95),
		"desc": "Neeli barf, chamakti daraarain", "legacy": "skin_royal",
		"metallic": 0.35, "roughness": 0.26, "accent_metallic": 0.55,
		"accent_roughness": 0.28, "metal_role": "accent",
		"dark": Color(0.05, 0.10, 0.18), "uv_scale": 0.55, "emission": 0.32},
	"royal_gold": {"name": "Shahi Sona", "rarity": "legend", "price": 5000,
		"display": Color(1.00, 0.80, 0.22), "color": Color(0.90, 0.70, 0.30),
		"desc": "Poori sunehri banduq — legend shaan", "legacy": "skin_gold",
		"metallic": 0.78, "roughness": 0.30, "accent_metallic": 0.85,
		"accent_roughness": 0.24, "metal_role": "accent",
		"dark": Color(0.30, 0.20, 0.06), "uv_scale": 0.6, "emission": 0.0},
	"dragon_flame": {"name": "Azdaha Aag", "rarity": "legend", "price": 6000,
		"display": Color(1.00, 0.42, 0.10), "color": Color(0.62, 0.24, 0.10),
		"desc": "Kaali khaal par jalti aag ki lapatain", "legacy": "skin_gold",
		"metallic": 0.45, "roughness": 0.40, "accent_metallic": 0.55,
		"accent_roughness": 0.38, "metal_role": "accent",
		"dark": Color(0.05, 0.03, 0.03), "uv_scale": 0.45, "emission": 0.38},
}
const FINISH_ORDER := ["factory", "desert", "jungle", "violet", "crimson",
	"midnight_gold", "glacier", "royal_gold", "dragon_flame"]
# legacy global item id -> finish (migration + preview tint sync)
const LEGACY_FINISH := {"skin_factory": "factory", "skin_desert": "desert",
	"skin_jungle": "jungle", "skin_royal": "violet", "skin_gold": "royal_gold"}

static var _mat_cache := {}

static func item_id(gun: String, finish: String) -> String:
	return "skin_" + gun + "_" + finish

## "skin_<gun>_<finish>" -> [gun, finish] or [] when not a per-gun skin.
static func parse_item(item: String) -> Array:
	var parts := item.split("_")
	if parts.size() < 3 or parts[0] != "skin":
		return []
	var gun := parts[1]
	var finish := "_".join(parts.slice(2))
	if gun in GUNS and FINISHES.has(finish):
		return [gun, finish]
	return []

static func finish_data(finish: String) -> Dictionary:
	return FINISHES.get(finish, FINISHES["factory"])

## Catalog entry for one gun+finish (inventory_data shape + weapon/finish).
static func catalog_item(gun: String, finish: String) -> Dictionary:
	var f := finish_data(finish)
	return {"id": item_id(gun, finish),
		"name": String(GUN_SHORT.get(gun, gun)) + " · " + String(f["name"]),
		"category": "gun_skin", "rarity": String(f["rarity"]),
		"price": int(f["price"]), "style": "skin", "weapon": gun,
		"finish": finish, "color": f["color"], "display": f["display"],
		"icon": "✦", "desc": String(f["desc"])}

static func _texture(finish: String, suffix: String) -> Texture2D:
	var ext := ".png" if suffix == "_normal" else ".jpg"
	var path := "res://assets/textures/skins/skin_" + finish + suffix + ext
	return load(path) if ResourceLoader.exists(path) else null

## Shared material for one finish+role (main|accent|dark). Cached: the
## held-gun merge buckets by texture/roughness/metallic, and the LOD
## remap matches by resource_name, so names must stay stable/distinct.
static func material_for(finish: String, role: String) -> StandardMaterial3D:
	var key := finish + "|" + role
	if _mat_cache.has(key):
		return _mat_cache[key]
	var f := finish_data(finish)
	var m := StandardMaterial3D.new()
	m.resource_name = "Skin_" + finish + "_" + role
	m.set("texture_repeat", 1)  # Enabled (repeat wrap)
	var uv := float(f.get("uv_scale", 0.7))
	m.uv1_scale = Vector3(uv, uv, uv)
	# realistic finish maps: wear/scratches/engraving (gen_weapon_skins)
	m.roughness_texture = _texture(finish, "_rough")
	var ntex := _texture(finish, "_normal")
	if ntex:
		m.normal_enabled = true
		m.normal_texture = ntex
		m.normal_scale = 0.85
	if finish in ["royal_gold", "midnight_gold", "glacier", "crimson",
			"violet"]:
		m.clearcoat_enabled = true  # lacquered / polished top coat
		m.clearcoat = 0.55
		m.clearcoat_roughness = 0.28
	if role == "dark":
		m.albedo_color = f.get("dark", Color(0.06, 0.06, 0.07))
		m.metallic = 0.45
		m.roughness = 0.52
	else:
		m.albedo_color = Color.WHITE
		m.albedo_texture = _texture(finish, "_accent" if role == "accent" else "")
		m.metallic = float(f.get("accent_metallic" if role == "accent"
			else "metallic", 0.5))
		m.roughness = float(f.get("accent_roughness" if role == "accent"
			else "roughness", 0.4))
		m.metallic_specular = 0.7
		var emis := float(f.get("emission", 0.0))
		if emis > 0.0:
			var etex := _texture(finish, "_emissive")
			if etex:
				m.emission_enabled = true
				m.emission = Color.WHITE
				m.emission_texture = etex
				m.emission_energy_multiplier = emis \
					* (0.75 if role == "accent" else 1.0)
	_mat_cache[key] = m
	return m

## Role for an original GLB material name; "" = keep original material.
static func role_for(mat_name: String, finish: String) -> String:
	if "Lens" in mat_name or "Brass" in mat_name or "Shell" in mat_name:
		return ""  # optic glass + ammo stay themselves on every skin
	if "Rubber" in mat_name or "DetailDark" in mat_name \
			or "Seasoned" in mat_name:
		# grip + panel-line/screw detail + pan cooking floor stay dark;
		# child AF: DetailDark used to fall through to "main", so the
		# v4.1 detail pass lit up in full skin pattern (wear read lost)
		return "dark"
	if "MagSteel" in mat_name or "SteelBright" in mat_name \
			or "Nickel" in mat_name or "BladeSteel" in mat_name:
		# magazine + bright bolt/bayonet + P-686 nickel receiver +
		# melee blade carry the accent colour (child AF: these also
		# fell through to "main" and drowned in the pattern)
		return "accent"
	if "Metal" in mat_name:
		return String(finish_data(finish).get("metal_role", "accent"))
	return "main"  # wood/polymer/tan/green/bakelite/belt-box/cast-iron/
	# crowbar-red/walnut/receiver-grey furniture carries the pattern

## Apply a finish to every mesh surface under root. Factory = no-op
## (original materials untouched). Returns surfaces remapped.
static func apply(root: Node, finish: String) -> int:
	if finish == "factory" or not FINISHES.has(finish) or root == null:
		return 0
	var count := 0
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh:
			var mi := n as MeshInstance3D
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_surface_override_material(s)
				if mat == null:
					mat = mi.mesh.surface_get_material(s)
				var role := role_for(
					mat.resource_name if mat else "", finish)
				if role != "":
					mi.set_surface_override_material(s,
						material_for(finish, role))
					count += 1
		for c in n.get_children():
			stack.append(c)
	return count
