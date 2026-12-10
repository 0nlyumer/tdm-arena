extends RefCounted
# Inventory catalog — all names/designs original (no PUBG items).
# Categories: outfit | helmet | backpack | gun_skin | emote
# Rarity tiers (own names): aam (common) < khas (rare) < shahi (epic) < legend
# Item fields: id, name, category, rarity, price (coins; 0 = default owned),
#   color (preview tint), outfit (outfit items: key into GS.OUTFITS),
#   style (helmet/backpack/gun_skin/emote variant key for character_preview)

const RARITIES := {
	"aam":    {"label": "AAM",    "color": Color(0.62, 0.66, 0.72)},
	"khas":   {"label": "KHAS",   "color": Color(0.20, 0.80, 0.85)},
	"shahi":  {"label": "SHAHI",  "color": Color(0.72, 0.45, 1.00)},
	"legend": {"label": "LEGEND", "color": Color(1.00, 0.68, 0.15)},
}

const CATEGORIES := [
	{"id": "outfit", "label": "OUTFITS"},
	{"id": "helmet", "label": "HELMET"},
	{"id": "backpack", "label": "BACKPACK"},
	{"id": "gun_skin", "label": "GUN SKINS"},
	{"id": "emote", "label": "EMOTES"},
]

const ITEMS := [
	# --- outfits (colour tint on the character) ---
	{"id": "out_teal", "name": "Neeli Jhalak", "category": "outfit", "rarity": "aam", "price": 0, "outfit": "teal", "color": Color(0.38, 0.44, 0.32)},
	{"id": "out_sand", "name": "Registaan", "category": "outfit", "rarity": "aam", "price": 0, "outfit": "sand", "color": Color(0.62, 0.55, 0.40)},
	{"id": "out_orange", "name": "Aag Jacket", "category": "outfit", "rarity": "khas", "price": 1500, "outfit": "orange", "color": Color(0.55, 0.42, 0.28)},
	{"id": "out_crimson", "name": "Laal Sher", "category": "outfit", "rarity": "shahi", "price": 4500, "outfit": "crimson", "color": Color(0.48, 0.30, 0.26)},
	{"id": "out_violet", "name": "Baingani Raat", "category": "outfit", "rarity": "shahi", "price": 4500, "outfit": "violet", "color": Color(0.36, 0.38, 0.42)},
	{"id": "out_charcoal", "name": "Kaala Saaya", "category": "outfit", "rarity": "legend", "price": 9000, "outfit": "charcoal", "color": Color(0.28, 0.30, 0.32)},
	# --- helmets ---
	{"id": "helm_cap", "name": "Topi Cap", "category": "helmet", "rarity": "aam", "price": 0, "style": "cap", "color": Color(0.34, 0.38, 0.34)},
	{"id": "helm_steel", "name": "Loha Helmet", "category": "helmet", "rarity": "aam", "price": 0, "style": "dome", "color": Color(0.42, 0.46, 0.40)},
	{"id": "helm_visor", "name": "Sheesha Visor", "category": "helmet", "rarity": "khas", "price": 2000, "style": "visor", "color": Color(0.30, 0.36, 0.38)},
	{"id": "helm_gold", "name": "Sunehra Taj", "category": "helmet", "rarity": "legend", "price": 12000, "style": "dome", "color": Color(0.62, 0.52, 0.30)},
	# --- backpacks ---
	{"id": "bag_canvas", "name": "Canvas Thaila", "category": "backpack", "rarity": "aam", "price": 0, "style": "box", "color": Color(0.45, 0.50, 0.32)},
	{"id": "bag_trek", "name": "Pahari Bag", "category": "backpack", "rarity": "aam", "price": 0, "style": "box", "color": Color(0.36, 0.40, 0.34)},
	{"id": "bag_carbon", "name": "Carbon Pack", "category": "backpack", "rarity": "shahi", "price": 5000, "style": "box", "color": Color(0.16, 0.17, 0.20)},
	{"id": "bag_neon", "name": "Neon Jhalak Bag", "category": "backpack", "rarity": "legend", "price": 10000, "style": "box", "color": Color(0.34, 0.42, 0.30)},
	# --- gun skins (tint on preview gun; in-match hook documented) ---
	{"id": "skin_factory", "name": "Factory Finish", "category": "gun_skin", "rarity": "aam", "price": 0, "style": "tint", "color": Color(1, 1, 1)},
	{"id": "skin_desert", "name": "Registaan Camo", "category": "gun_skin", "rarity": "aam", "price": 0, "style": "tint", "color": Color(0.72, 0.64, 0.48)},
	{"id": "skin_jungle", "name": "Jungle Hara", "category": "gun_skin", "rarity": "khas", "price": 2500, "style": "tint", "color": Color(0.42, 0.52, 0.36)},
	{"id": "skin_royal", "name": "Shahi Baingani", "category": "gun_skin", "rarity": "shahi", "price": 6000, "style": "tint", "color": Color(0.44, 0.40, 0.46)},
	{"id": "skin_gold", "name": "Sunehri Banduq", "category": "gun_skin", "rarity": "legend", "price": 15000, "style": "tint", "color": Color(0.66, 0.56, 0.34)},
	# --- emotes (preview animation) ---
	{"id": "emote_wave", "name": "Salaam Wave", "category": "emote", "rarity": "aam", "price": 0, "style": "wave", "color": Color(0.9, 0.9, 0.9)},
	{"id": "emote_spin", "name": "Ghoom Chakkar", "category": "emote", "rarity": "khas", "price": 1800, "style": "spin", "color": Color(0.2, 0.8, 0.85)},
	{"id": "emote_jump", "name": "Jeet Jump", "category": "emote", "rarity": "shahi", "price": 4000, "style": "jump", "color": Color(0.72, 0.45, 1.0)},
	{"id": "emote_bow", "name": "Shahi Jhukao", "category": "emote", "rarity": "legend", "price": 8000, "style": "bow", "color": Color(1.0, 0.68, 0.15)},
]

static func get_item(item_id: String) -> Dictionary:
	for it in ITEMS:
		if String(it["id"]) == item_id:
			return it
	return {}

static func items_in(category: String) -> Array:
	var out: Array = []
	for it in ITEMS:
		if String(it["category"]) == category:
			out.append(it)
	return out

static func default_owned() -> Array:
	var out: Array = []
	for it in ITEMS:
		if int(it.get("price", 0)) == 0:
			out.append(String(it["id"]))
	return out

static func default_equipped(category: String) -> String:
	for it in ITEMS:
		if String(it["category"]) == category and int(it.get("price", 0)) == 0:
			return String(it["id"])
	return ""

static func rarity_color(rarity: String) -> Color:
	return RARITIES.get(rarity, RARITIES["aam"])["color"]

static func rarity_label(rarity: String) -> String:
	return String(RARITIES.get(rarity, RARITIES["aam"])["label"])
