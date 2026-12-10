extends RefCounted
# Inventory catalog — all names/designs original (no PUBG items).
# Categories: outfit | helmet | backpack | beard | gun_skin | emote
# v0.8: outfit items may carry look fields (jacket/sleeves/pads/gloves/
# boots) and helmet/backpack/beard style keys drive real variant geometry
# in character_look.gd (lobby + match).
# Rarity tiers (own names): aam (common) < khas (rare) < shahi (epic) < legend
# Item fields: id, name, category, rarity, price (coins; 0 = default owned),
#   color (preview tint), outfit (outfit items: key into GS.OUTFITS),
#   style (helmet/backpack/gun_skin/emote variant key for character_preview)
#   display (bright card/preview colour), icon (card glyph), desc (short)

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
	{"id": "beard", "label": "BEARD"},
	{"id": "gun_skin", "label": "GUN SKINS"},
	{"id": "emote", "label": "EMOTES"},
]

const ITEMS := [
	# --- outfits (colour tint on the character) ---
	{"id": "out_teal", "name": "Neeli Jhalak", "category": "outfit", "rarity": "aam", "price": 0, "outfit": "teal", "color": Color(0.38, 0.44, 0.32), "display": Color(0.10, 0.62, 0.66), "icon": "◆", "desc": "Neeli uniform — depot ki pehchan"},
	{"id": "out_sand", "name": "Registaan", "category": "outfit", "rarity": "aam", "price": 0, "outfit": "sand", "sleeves": "rolled", "color": Color(0.62, 0.55, 0.40), "display": Color(0.85, 0.68, 0.38), "icon": "◆", "desc": "Registaan rang, garmi mein halki"},
	{"id": "out_orange", "name": "Aag Jacket", "category": "outfit", "rarity": "khas", "price": 1500, "outfit": "orange", "jacket": "open", "gloves": true, "color": Color(0.55, 0.42, 0.28), "display": Color(0.98, 0.48, 0.10), "icon": "◆", "desc": "Aag jaisi jacket, door se nazar aaye"},
	{"id": "out_crimson", "name": "Laal Sher", "category": "outfit", "rarity": "shahi", "price": 4500, "outfit": "crimson", "pads": true, "gloves": true, "color": Color(0.48, 0.30, 0.26), "display": Color(0.82, 0.12, 0.18), "icon": "◆", "desc": "Laal sher — maidan ka raja"},
	{"id": "out_violet", "name": "Baingani Raat", "category": "outfit", "rarity": "shahi", "price": 4500, "outfit": "violet", "jacket": "open", "sleeves": "rolled", "color": Color(0.36, 0.38, 0.42), "display": Color(0.52, 0.28, 0.92), "icon": "◆", "desc": "Baingani raat, khamosh shikari"},
	{"id": "out_charcoal", "name": "Kaala Saaya", "category": "outfit", "rarity": "legend", "price": 9000, "outfit": "charcoal", "jacket": "open", "pads": true, "gloves": true, "boots": true, "color": Color(0.28, 0.30, 0.32), "display": Color(0.16, 0.17, 0.20), "icon": "◆", "desc": "Kaala saaya — legend andhera"},
	{"id": "out_open", "name": "Khuli Jacket", "category": "outfit", "rarity": "khas", "price": 1800, "outfit": "teal", "jacket": "open", "gloves": true, "color": Color(0.38, 0.44, 0.32), "display": Color(0.20, 0.70, 0.55), "icon": "◆", "desc": "Khuli jacket, tee nazar aaye"},
	{"id": "out_rolled", "name": "Rolled Sleeves", "category": "outfit", "rarity": "khas", "price": 1800, "outfit": "sand", "sleeves": "rolled", "pads": true, "boots": true, "color": Color(0.62, 0.55, 0.40), "display": Color(0.90, 0.60, 0.25), "icon": "◆", "desc": "Aasteen upar, pads aur boot tayyar"},
	# --- helmets ---
	{"id": "helm_steel", "name": "Loha Helmet", "category": "helmet", "rarity": "aam", "price": 0, "style": "dome", "color": Color(0.42, 0.46, 0.40), "display": Color(0.55, 0.60, 0.62), "icon": "▲", "desc": "Loha helmet, mazboot hifazat"},
	{"id": "helm_cap", "name": "Topi Cap", "category": "helmet", "rarity": "aam", "price": 0, "style": "cap", "color": Color(0.34, 0.38, 0.34), "display": Color(0.35, 0.55, 0.30), "icon": "▲", "desc": "Halki topi, tez raftaar"},
	{"id": "helm_visor", "name": "Sheesha Visor", "category": "helmet", "rarity": "khas", "price": 2000, "style": "visor", "color": Color(0.22, 0.28, 0.30), "display": Color(0.15, 0.75, 0.85), "icon": "▲", "desc": "Sheesha visor, saaf nazar"},
	{"id": "helm_gold", "name": "Sunehra Taj", "category": "helmet", "rarity": "legend", "price": 12000, "style": "dome", "color": Color(0.62, 0.52, 0.30), "display": Color(1.00, 0.78, 0.20), "icon": "♛", "desc": "Sunehra taj — sirf legend ke liye"},
	{"id": "helm_boonie", "name": "Jungle Boonie", "category": "helmet", "rarity": "khas", "price": 1600, "style": "boonie", "color": Color(0.40, 0.44, 0.30), "display": Color(0.45, 0.65, 0.30), "icon": "▲", "desc": "Chaudhi topi, dhoop se bachao"},
	{"id": "helm_bare", "name": "Baal Style", "category": "helmet", "rarity": "aam", "price": 0, "style": "bare", "color": Color(0.30, 0.24, 0.18), "display": Color(0.55, 0.40, 0.28), "icon": "▲", "desc": "Bina helmet, sirf baal style"},
	# --- backpacks ---
	{"id": "bag_canvas", "name": "Canvas Thaila", "category": "backpack", "rarity": "aam", "price": 0, "style": "box", "color": Color(0.45, 0.50, 0.32), "display": Color(0.55, 0.62, 0.35), "icon": "▣", "desc": "Canvas thaila, roz ka saathi"},
	{"id": "bag_trek", "name": "Pahari Bag", "category": "backpack", "rarity": "aam", "price": 0, "style": "trek", "color": Color(0.36, 0.40, 0.34), "display": Color(0.30, 0.48, 0.42), "icon": "▣", "desc": "Pahari bag, lamba safar"},
	{"id": "bag_carbon", "name": "Carbon Pack", "category": "backpack", "rarity": "shahi", "price": 5000, "style": "carbon", "color": Color(0.16, 0.17, 0.20), "display": Color(0.20, 0.22, 0.28), "icon": "▣", "desc": "Carbon pack, halka aur sakht"},
	{"id": "bag_neon", "name": "Neon Jhalak Bag", "category": "backpack", "rarity": "legend", "price": 10000, "style": "neon", "color": Color(0.34, 0.42, 0.30), "display": Color(0.25, 0.95, 0.55), "icon": "▣", "desc": "Neon jhalak, raat mein chamke"},
	{"id": "bag_assault", "name": "Assault Pack", "category": "backpack", "rarity": "khas", "price": 2200, "style": "assault", "color": Color(0.32, 0.36, 0.28), "display": Color(0.65, 0.45, 0.20), "icon": "▣", "desc": "Chhota assault pack, mag pouches peeche"},
	# --- beard shapes (v0.8 geometry variants) ---
	{"id": "beard_full", "name": "Full Daadhi", "category": "beard", "rarity": "aam", "price": 0, "style": "full", "color": Color(0.16, 0.12, 0.09), "display": Color(0.35, 0.26, 0.18), "icon": "▼", "desc": "Bhari full daadhi, asal pehchan"},
	{"id": "beard_short", "name": "Short Boxed", "category": "beard", "rarity": "aam", "price": 0, "style": "short", "color": Color(0.16, 0.12, 0.09), "display": Color(0.45, 0.34, 0.22), "icon": "▼", "desc": "Chhoti saaf boxed daadhi"},
	{"id": "beard_goatee", "name": "Goatee", "category": "beard", "rarity": "khas", "price": 1200, "style": "goatee", "color": Color(0.16, 0.12, 0.09), "display": Color(0.60, 0.42, 0.25), "icon": "▼", "desc": "Goatee style, gaal saaf"},
	{"id": "beard_clean", "name": "Clean Shave", "category": "beard", "rarity": "aam", "price": 0, "style": "clean", "color": Color(0.72, 0.56, 0.44), "display": Color(0.85, 0.68, 0.52), "icon": "▼", "desc": "Clean shave, fresh chehra"},
	# --- gun skins (tint on preview gun; in-match hook documented) ---
	{"id": "skin_factory", "name": "Factory Finish", "category": "gun_skin", "rarity": "aam", "price": 0, "style": "tint", "color": Color(1, 1, 1), "display": Color(0.62, 0.65, 0.70), "icon": "✦", "desc": "Factory finish, asal rang"},
	{"id": "skin_desert", "name": "Registaan Camo", "category": "gun_skin", "rarity": "aam", "price": 0, "style": "tint", "color": Color(0.72, 0.64, 0.48), "display": Color(0.88, 0.70, 0.42), "icon": "✦", "desc": "Registaan camo banduq par"},
	{"id": "skin_jungle", "name": "Jungle Hara", "category": "gun_skin", "rarity": "khas", "price": 2500, "style": "tint", "color": Color(0.42, 0.52, 0.36), "display": Color(0.25, 0.72, 0.35), "icon": "✦", "desc": "Jungle hara camo"},
	{"id": "skin_royal", "name": "Shahi Baingani", "category": "gun_skin", "rarity": "shahi", "price": 6000, "style": "tint", "color": Color(0.44, 0.40, 0.46), "display": Color(0.60, 0.35, 0.95), "icon": "✦", "desc": "Shahi baingani chamak"},
	{"id": "skin_gold", "name": "Sunehri Banduq", "category": "gun_skin", "rarity": "legend", "price": 15000, "style": "tint", "color": Color(0.66, 0.56, 0.34), "display": Color(1.00, 0.80, 0.22), "icon": "✦", "desc": "Sunehri banduq — legend shaan"},
	# --- emotes (preview animation) ---
	{"id": "emote_wave", "name": "Salaam Wave", "category": "emote", "rarity": "aam", "price": 0, "style": "wave", "color": Color(0.9, 0.9, 0.9), "display": Color(0.95, 0.95, 0.95), "icon": "✋", "desc": "Salaam wave doston ke liye"},
	{"id": "emote_spin", "name": "Ghoom Chakkar", "category": "emote", "rarity": "khas", "price": 1800, "style": "spin", "color": Color(0.2, 0.8, 0.85), "display": Color(0.20, 0.80, 0.85), "icon": "↻", "desc": "Ghoom chakkar jeet par"},
	{"id": "emote_jump", "name": "Jeet Jump", "category": "emote", "rarity": "shahi", "price": 4000, "style": "jump", "color": Color(0.72, 0.45, 1.0), "display": Color(0.72, 0.45, 1.00), "icon": "⬆", "desc": "Jeet jump — hawa mein khushi"},
	{"id": "emote_bow", "name": "Shahi Jhukao", "category": "emote", "rarity": "legend", "price": 8000, "style": "bow", "color": Color(1.0, 0.68, 0.15), "display": Color(1.00, 0.68, 0.15), "icon": "♛", "desc": "Shahi jhukao, izzat ke saath"},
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

static func rarity_stars(rarity: String) -> String:
	match rarity:
		"legend": return "★★★★"
		"shahi": return "★★★"
		"khas": return "★★"
		_: return "★"

static func display_color(item: Dictionary) -> Color:
	return item.get("display", item.get("color", Color.GRAY))

# --- attachments (armory preview; in-match hook documented in game_state) ---
# Slot -> options. Effects are preview deltas shown on armory stat bars:
#   damage/range/control = fraction added to the bar, mag = rounds added,
#   reload = seconds added (negative = faster), note = short label.
const ATTACHMENT_SLOTS := ["scope", "grip", "mag", "muzzle", "stock"]
const ATTACHMENTS := {
	"scope": [
		{"id": "none", "name": "Iron / Red Dot", "effects": {}, "note": "default nazar"},
		{"id": "scope2", "name": "2x Scope", "effects": {"range": 0.08, "control": -0.03}, "note": "door ka nishana"},
		{"id": "scope4", "name": "4x Scope", "effects": {"range": 0.16, "control": -0.07}, "note": "sniper nazar"},
	],
	"grip": [
		{"id": "none", "name": "No Grip", "effects": {}, "note": "halki banduq"},
		{"id": "vertical", "name": "Vertical Grip", "effects": {"control": 0.12}, "note": "recoil kam"},
		{"id": "angled", "name": "Angled Grip", "effects": {"control": 0.06, "reload": -0.1}, "note": "tez ADS"},
	],
	"mag": [
		{"id": "standard", "name": "Standard Mag", "effects": {}, "note": "TDM size"},
		{"id": "extended", "name": "Extended Mag", "effects": {"mag": 10, "reload": 0.3}, "note": "+10 goliyan"},
		{"id": "quickdraw", "name": "Quickdraw Mag", "effects": {"reload": -0.5}, "note": "tez reload"},
	],
	"muzzle": [
		{"id": "none", "name": "No Muzzle", "effects": {}, "note": "asal awaz"},
		{"id": "compensator", "name": "Compensator", "effects": {"control": 0.10}, "note": "spray seedha"},
		{"id": "suppressor", "name": "Suppressor", "effects": {"range": -0.05, "control": 0.04}, "note": "khamosh fire"},
	],
	"stock": [
		{"id": "none", "name": "No Stock", "effects": {}, "note": "halka"},
		{"id": "tactical", "name": "Tactical Stock", "effects": {"control": 0.08}, "note": "stable nishana"},
	],
}

static func attachment_options(slot: String) -> Array:
	return ATTACHMENTS.get(slot, [])

static func default_attachment(slot: String) -> String:
	var opts: Array = ATTACHMENTS.get(slot, [])
	return String(opts[0]["id"]) if not opts.is_empty() else "none"

static func get_attachment_option(slot: String, option_id: String) -> Dictionary:
	for o in ATTACHMENTS.get(slot, []):
		if String(o["id"]) == option_id:
			return o
	var opts: Array = ATTACHMENTS.get(slot, [])
	return opts[0] if not opts.is_empty() else {}
