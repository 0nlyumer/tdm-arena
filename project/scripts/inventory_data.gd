extends RefCounted
# Inventory catalog — all names/designs original (no PUBG items).
# Categories (v2.5 PUBG-style tabs): shirt | pants | boots | gloves |
# mask | cap | helmet | backpack | vest | gun_skin (FIREARMS) | emote.
# Child AR: vest alag inventory item hai (pehle bag pehne par auto
# aata tha, utarna/rang badalna mumkin nahi tha).
# Legacy outfit/beard items stay in the catalog for save compat but
# have no tab; clothing slots retint/replace character materials in
# character_look.gd (style "orig"/"none" = approved sheet look).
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
	{"id": "shirt", "label": "SHIRTS"},
	{"id": "pants", "label": "PANTS"},
	{"id": "boots", "label": "BOOTS"},
	{"id": "gloves", "label": "GLOVES"},
	{"id": "mask", "label": "MASK"},
	{"id": "cap", "label": "CAPS"},
	{"id": "helmet", "label": "HELMETS"},
	{"id": "backpack", "label": "BACKPACKS"},
	{"id": "vest", "label": "VESTS"},
	{"id": "gun_skin", "label": "FIREARMS"},
	{"id": "grenade", "label": "GRENADES"},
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
	# --- v2.5 clothing slots (painted variants; color = worn colour) ---
	{"id": "shirt_orig", "name": "Asal Shirt", "category": "shirt", "rarity": "aam", "price": 0, "style": "orig", "color": Color(0.94, 0.94, 0.92), "display": Color(0.92, 0.92, 0.90), "icon": "◆", "desc": "Asal shirt"},
	{"id": "shirt_white", "name": "Safed Tee", "category": "shirt", "rarity": "aam", "price": 0, "style": "paint", "color": Color(0.96, 0.96, 0.94), "display": Color(0.96, 0.96, 0.94), "icon": "◆", "desc": "Safed tee"},
	{"id": "shirt_crimson", "name": "Laal Shirt", "category": "shirt", "rarity": "khas", "price": 1200, "style": "paint", "color": Color(0.72, 0.10, 0.14), "display": Color(0.85, 0.14, 0.18), "icon": "◆", "desc": "Laal shirt"},
	{"id": "shirt_teal", "name": "Neeli Shirt", "category": "shirt", "rarity": "khas", "price": 1200, "style": "paint", "color": Color(0.05, 0.48, 0.52), "display": Color(0.08, 0.62, 0.66), "icon": "◆", "desc": "Neeli shirt"},
	{"id": "shirt_orange", "name": "Narangi Shirt", "category": "shirt", "rarity": "shahi", "price": 3000, "style": "paint", "color": Color(0.92, 0.42, 0.06), "display": Color(0.98, 0.50, 0.10), "icon": "◆", "desc": "Narangi shirt"},
	{"id": "shirt_violet", "name": "Baingani Shirt", "category": "shirt", "rarity": "shahi", "price": 3000, "style": "paint", "color": Color(0.40, 0.20, 0.72), "display": Color(0.52, 0.30, 0.92), "icon": "◆", "desc": "Baingani shirt"},
	{"id": "shirt_black", "name": "Kaali Shirt", "category": "shirt", "rarity": "legend", "price": 6000, "style": "paint", "color": Color(0.08, 0.08, 0.10), "display": Color(0.16, 0.17, 0.20), "icon": "◆", "desc": "Kaali shirt"},
	{"id": "pants_orig", "name": "Asal Pants", "category": "pants", "rarity": "aam", "price": 0, "style": "orig", "color": Color(0.30, 0.37, 0.60), "display": Color(0.32, 0.42, 0.68), "icon": "▽", "desc": "Asal pants"},
	{"id": "pants_denim", "name": "Neeli Jeans", "category": "pants", "rarity": "aam", "price": 0, "style": "paint", "color": Color(0.16, 0.28, 0.62), "display": Color(0.20, 0.36, 0.78), "icon": "▽", "desc": "Neeli jeans"},
	{"id": "pants_teal", "name": "Neeli Sabz Pants", "category": "pants", "rarity": "khas", "price": 1200, "style": "paint", "color": Color(0.04, 0.42, 0.44), "display": Color(0.06, 0.58, 0.60), "icon": "▽", "desc": "Neeli sabz pants"},
	{"id": "pants_crimson", "name": "Laal Pants", "category": "pants", "rarity": "shahi", "price": 3000, "style": "paint", "color": Color(0.62, 0.08, 0.12), "display": Color(0.80, 0.12, 0.16), "icon": "▽", "desc": "Laal pants"},
	{"id": "pants_khaki", "name": "Khaki Cargo", "category": "pants", "rarity": "khas", "price": 1200, "style": "paint", "color": Color(0.52, 0.46, 0.32), "display": Color(0.68, 0.60, 0.42), "icon": "▽", "desc": "Khaki cargo"},
	{"id": "pants_black", "name": "Kaali Pants", "category": "pants", "rarity": "legend", "price": 6000, "style": "paint", "color": Color(0.07, 0.07, 0.09), "display": Color(0.15, 0.16, 0.19), "icon": "▽", "desc": "Kaali pants"},
	{"id": "boots_orig", "name": "Asal Boots", "category": "boots", "rarity": "aam", "price": 0, "style": "orig", "color": Color(0.42, 0.30, 0.20), "display": Color(0.55, 0.40, 0.28), "icon": "▲", "desc": "Asal boots"},
	{"id": "boots_brown", "name": "Bhooray Boots", "category": "boots", "rarity": "aam", "price": 0, "style": "paint", "color": Color(0.40, 0.26, 0.15), "display": Color(0.56, 0.38, 0.22), "icon": "▲", "desc": "Bhooray boots"},
	{"id": "boots_black", "name": "Kaalay Boots", "category": "boots", "rarity": "khas", "price": 1400, "style": "paint", "color": Color(0.08, 0.08, 0.09), "display": Color(0.16, 0.17, 0.20), "icon": "▲", "desc": "Kaalay boots"},
	{"id": "boots_red", "name": "Laal Sneakers", "category": "boots", "rarity": "shahi", "price": 3200, "style": "paint", "color": Color(0.78, 0.10, 0.14), "display": Color(0.92, 0.16, 0.20), "icon": "▲", "desc": "Laal sneakers"},
	{"id": "boots_white", "name": "Safed Sneakers", "category": "boots", "rarity": "khas", "price": 1400, "style": "paint", "color": Color(0.94, 0.94, 0.92), "display": Color(0.96, 0.96, 0.94), "icon": "▲", "desc": "Safed sneakers"},
	{"id": "boots_gold", "name": "Sunehray Boots", "category": "boots", "rarity": "legend", "price": 7000, "style": "paint", "color": Color(0.85, 0.62, 0.16), "display": Color(1.00, 0.78, 0.22), "icon": "♛", "desc": "Sunehray boots"},
	{"id": "gloves_none", "name": "No Gloves", "category": "gloves", "rarity": "aam", "price": 0, "style": "none", "color": Color(0.80, 0.62, 0.48), "display": Color(0.85, 0.68, 0.52), "icon": "✋", "desc": "No gloves"},
	{"id": "gloves_black", "name": "Kaalay Gloves", "category": "gloves", "rarity": "aam", "price": 0, "style": "paint", "color": Color(0.09, 0.09, 0.10), "display": Color(0.18, 0.19, 0.22), "icon": "✋", "desc": "Kaalay gloves"},
	{"id": "gloves_red", "name": "Laal Gloves", "category": "gloves", "rarity": "khas", "price": 1000, "style": "paint", "color": Color(0.74, 0.10, 0.14), "display": Color(0.90, 0.16, 0.20), "icon": "✋", "desc": "Laal gloves"},
	{"id": "gloves_teal", "name": "Neelay Gloves", "category": "gloves", "rarity": "khas", "price": 1000, "style": "paint", "color": Color(0.05, 0.48, 0.52), "display": Color(0.08, 0.62, 0.66), "icon": "✋", "desc": "Neelay gloves"},
	{"id": "gloves_gold", "name": "Sunehray Gloves", "category": "gloves", "rarity": "legend", "price": 5000, "style": "paint", "color": Color(0.85, 0.62, 0.16), "display": Color(1.00, 0.78, 0.22), "icon": "♛", "desc": "Sunehray gloves"},
	{"id": "mask_none", "name": "No Mask", "category": "mask", "rarity": "aam", "price": 0, "style": "none", "color": Color(0.80, 0.62, 0.48), "display": Color(0.85, 0.68, 0.52), "icon": "◐", "desc": "No mask"},
	{"id": "mask_black", "name": "Kaala Mask", "category": "mask", "rarity": "aam", "price": 0, "style": "paint", "color": Color(0.08, 0.08, 0.10), "display": Color(0.16, 0.17, 0.20), "icon": "◐", "desc": "Kaala mask"},
	{"id": "mask_crimson", "name": "Laal Mask", "category": "mask", "rarity": "khas", "price": 1100, "style": "paint", "color": Color(0.70, 0.10, 0.14), "display": Color(0.86, 0.14, 0.18), "icon": "◐", "desc": "Laal mask"},
	{"id": "mask_teal", "name": "Neela Mask", "category": "mask", "rarity": "khas", "price": 1100, "style": "paint", "color": Color(0.05, 0.46, 0.50), "display": Color(0.08, 0.62, 0.66), "icon": "◐", "desc": "Neela mask"},
	{"id": "mask_skull", "name": "Safed Mask", "category": "mask", "rarity": "legend", "price": 5500, "style": "paint", "color": Color(0.90, 0.88, 0.82), "display": Color(0.94, 0.92, 0.86), "icon": "♛", "desc": "Safed mask"},
	{"id": "cap_none", "name": "No Cap", "category": "cap", "rarity": "aam", "price": 0, "style": "none", "color": Color(0.30, 0.24, 0.18), "display": Color(0.55, 0.40, 0.28), "icon": "▲", "desc": "No cap"},
	{"id": "cap_orange", "name": "Narangi Cap", "category": "cap", "rarity": "aam", "price": 0, "style": "paint", "color": Color(0.92, 0.42, 0.06), "display": Color(0.98, 0.50, 0.10), "icon": "▲", "desc": "Narangi cap"},
	{"id": "cap_teal", "name": "Neeli Cap", "category": "cap", "rarity": "khas", "price": 1000, "style": "paint", "color": Color(0.05, 0.48, 0.52), "display": Color(0.08, 0.62, 0.66), "icon": "▲", "desc": "Neeli cap"},
	{"id": "cap_crimson", "name": "Laal Cap", "category": "cap", "rarity": "khas", "price": 1000, "style": "paint", "color": Color(0.72, 0.10, 0.14), "display": Color(0.86, 0.14, 0.18), "icon": "▲", "desc": "Laal cap"},
	{"id": "cap_black", "name": "Kaali Cap", "category": "cap", "rarity": "shahi", "price": 2600, "style": "paint", "color": Color(0.08, 0.08, 0.10), "display": Color(0.16, 0.17, 0.20), "icon": "▲", "desc": "Kaali cap"},
	{"id": "cap_gold", "name": "Sunehri Cap", "category": "cap", "rarity": "legend", "price": 5000, "style": "paint", "color": Color(0.85, 0.62, 0.16), "display": Color(1.00, 0.78, 0.22), "icon": "♛", "desc": "Sunehri cap"},
	# --- helmets ---
	{"id": "helm_none", "name": "No Helmet", "category": "helmet", "rarity": "aam", "price": 0, "style": "none", "color": Color(0.30, 0.24, 0.18), "display": Color(0.55, 0.40, 0.28), "icon": "▲", "desc": "No helmet"},
	{"id": "helm_steel", "name": "Loha Helmet", "category": "helmet", "rarity": "aam", "price": 0, "style": "dome", "color": Color(0.42, 0.46, 0.40), "display": Color(0.55, 0.60, 0.62), "icon": "▲", "desc": "Loha helmet, mazboot hifazat"},
	{"id": "helm_cap", "name": "Topi Cap", "category": "helmet", "rarity": "aam", "price": 0, "style": "cap", "color": Color(0.34, 0.38, 0.34), "display": Color(0.35, 0.55, 0.30), "icon": "▲", "desc": "Halki topi, tez raftaar"},
	{"id": "helm_visor", "name": "Sheesha Visor", "category": "helmet", "rarity": "khas", "price": 2000, "style": "visor", "color": Color(0.22, 0.28, 0.30), "display": Color(0.15, 0.75, 0.85), "icon": "▲", "desc": "Sheesha visor, saaf nazar"},
	{"id": "helm_gold", "name": "Sunehra Taj", "category": "helmet", "rarity": "legend", "price": 12000, "style": "dome", "color": Color(0.62, 0.52, 0.30), "display": Color(1.00, 0.78, 0.20), "icon": "♛", "desc": "Sunehra taj — sirf legend ke liye"},
	{"id": "helm_boonie", "name": "Jungle Boonie", "category": "helmet", "rarity": "khas", "price": 1600, "style": "boonie", "color": Color(0.40, 0.44, 0.30), "display": Color(0.45, 0.65, 0.30), "icon": "▲", "desc": "Chaudhi topi, dhoop se bachao"},
	{"id": "helm_bare", "name": "Baal Style", "category": "helmet", "rarity": "aam", "price": 0, "style": "bare", "color": Color(0.30, 0.24, 0.18), "display": Color(0.55, 0.40, 0.28), "icon": "▲", "desc": "Bina helmet, sirf baal style"},
	# --- helmets Lv1/Lv2/Lv3 shapes x finishes (own names/designs) ---
	{"id": "helm1_steel", "name": "Loha Topi Lv1", "category": "helmet", "rarity": "aam", "price": 0, "style": "helm1", "finish": "factory", "color": Color(0.42, 0.46, 0.40), "display": Color(0.55, 0.60, 0.62), "icon": "▲", "desc": "Lv1 halki loha topi, khula chehra"},
	{"id": "helm1_desert", "name": "Registaan Topi Lv1", "category": "helmet", "rarity": "khas", "price": 800, "style": "helm1", "finish": "desert", "color": Color(0.72, 0.62, 0.44), "display": Color(0.88, 0.70, 0.42), "icon": "▲", "desc": "Lv1 registaan camo topi"},
	{"id": "helm1_jungle", "name": "Jungle Topi Lv1", "category": "helmet", "rarity": "khas", "price": 800, "style": "helm1", "finish": "jungle", "color": Color(0.36, 0.48, 0.30), "display": Color(0.25, 0.72, 0.35), "icon": "▲", "desc": "Lv1 jungle camo topi"},
	{"id": "helm2_olive", "name": "Mazboot Helmet Lv2", "category": "helmet", "rarity": "khas", "price": 1500, "style": "helm2", "finish": "factory", "color": Color(0.36, 0.40, 0.32), "display": Color(0.45, 0.58, 0.38), "icon": "▲", "desc": "Lv2 kaan-dhakna helmet, rails ke saath"},
	{"id": "helm2_black", "name": "Kaala Helmet Lv2", "category": "helmet", "rarity": "shahi", "price": 2800, "style": "helm2", "finish": "midnight_gold", "color": Color(0.10, 0.10, 0.12), "display": Color(0.95, 0.75, 0.25), "icon": "▲", "desc": "Lv2 kaala sunehra helmet"},
	{"id": "helm2_crimson", "name": "Laal Helmet Lv2", "category": "helmet", "rarity": "shahi", "price": 2800, "style": "helm2", "finish": "crimson", "color": Color(0.62, 0.10, 0.14), "display": Color(0.92, 0.16, 0.20), "icon": "▲", "desc": "Lv2 laal carbon helmet"},
	{"id": "helm3_blackgold", "name": "Qila Helmet Lv3", "category": "helmet", "rarity": "legend", "price": 6000, "style": "helm3", "finish": "midnight_gold", "color": Color(0.10, 0.10, 0.12), "display": Color(0.95, 0.75, 0.25), "icon": "♛", "desc": "Lv3 poora qila helmet, visor + jabda plate"},
	{"id": "helm3_glacier", "name": "Barf Qila Lv3", "category": "helmet", "rarity": "legend", "price": 6500, "style": "helm3", "finish": "glacier", "color": Color(0.55, 0.78, 0.95), "display": Color(0.45, 0.80, 1.00), "icon": "♛", "desc": "Lv3 barf neela qila helmet"},
	{"id": "helm3_dragon", "name": "Azdaha Qila Lv3", "category": "helmet", "rarity": "legend", "price": 8000, "style": "helm3", "finish": "dragon_flame", "color": Color(0.40, 0.14, 0.08), "display": Color(1.00, 0.42, 0.10), "icon": "♛", "desc": "Lv3 azdaha aag qila helmet"},
	{"id": "helm3_gold", "name": "Sunehra Qila Lv3", "category": "helmet", "rarity": "legend", "price": 9000, "style": "helm3", "finish": "royal_gold", "color": Color(0.90, 0.70, 0.30), "display": Color(1.00, 0.80, 0.22), "icon": "♛", "desc": "Lv3 poora sunehra qila helmet"},
	# --- backpacks ---
	{"id": "bag_none", "name": "No Backpack", "category": "backpack", "rarity": "aam", "price": 0, "style": "none", "color": Color(0.45, 0.50, 0.32), "display": Color(0.55, 0.62, 0.35), "icon": "▣", "desc": "No backpack"},
	{"id": "bag_canvas", "name": "Canvas Thaila", "category": "backpack", "rarity": "aam", "price": 0, "style": "box", "color": Color(0.45, 0.50, 0.32), "display": Color(0.55, 0.62, 0.35), "icon": "▣", "desc": "Canvas thaila, roz ka saathi"},
	{"id": "bag_trek", "name": "Pahari Bag", "category": "backpack", "rarity": "aam", "price": 0, "style": "trek", "color": Color(0.36, 0.40, 0.34), "display": Color(0.30, 0.48, 0.42), "icon": "▣", "desc": "Pahari bag, lamba safar"},
	{"id": "bag_carbon", "name": "Carbon Pack", "category": "backpack", "rarity": "shahi", "price": 5000, "style": "carbon", "color": Color(0.16, 0.17, 0.20), "display": Color(0.20, 0.22, 0.28), "icon": "▣", "desc": "Carbon pack, halka aur sakht"},
	{"id": "bag_neon", "name": "Neon Jhalak Bag", "category": "backpack", "rarity": "legend", "price": 10000, "style": "neon", "color": Color(0.34, 0.42, 0.30), "display": Color(0.25, 0.95, 0.55), "icon": "▣", "desc": "Neon jhalak, raat mein chamke"},
	{"id": "bag_assault", "name": "Assault Pack", "category": "backpack", "rarity": "khas", "price": 2200, "style": "assault", "color": Color(0.32, 0.36, 0.28), "display": Color(0.65, 0.45, 0.20), "icon": "▣", "desc": "Chhota assault pack, mag pouches peeche"},
	# --- backpacks Lv1/Lv2/Lv3 shapes x finishes ---
	{"id": "bag1_canvas", "name": "Cyber Rig Lv1", "category": "backpack", "rarity": "aam", "price": 0, "style": "bag1", "finish": "cyber_cyan", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "▣", "desc": "Lv1 cyber-carbon rig, cyan LED"},
	{"id": "bag1_desert", "name": "Ice Rig Lv1", "category": "backpack", "rarity": "khas", "price": 700, "style": "bag1", "finish": "cyber_ice", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "▣", "desc": "Lv1 cyber-carbon rig, ice LED"},
	{"id": "bag2_olive", "name": "Cyber Rig Lv2", "category": "backpack", "rarity": "khas", "price": 1600, "style": "bag2", "finish": "cyber_cyan", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "▣", "desc": "Lv2 cyber-carbon rig, side pouch, cyan LED"},
	{"id": "bag2_jungle", "name": "Teal Rig Lv2", "category": "backpack", "rarity": "shahi", "price": 2600, "style": "bag2", "finish": "cyber_teal", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "▣", "desc": "Lv2 cyber-carbon rig, teal LED"},
	{"id": "bag2_crimson", "name": "Ice Rig Lv2", "category": "backpack", "rarity": "shahi", "price": 2600, "style": "bag2", "finish": "cyber_ice", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "▣", "desc": "Lv2 cyber-carbon rig, ice LED"},
	{"id": "bag3_assault", "name": "Cyber Rig Lv3", "category": "backpack", "rarity": "shahi", "price": 4200, "style": "bag3", "finish": "cyber_cyan", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "▣", "desc": "Lv3 cyber-carbon rig, dono pouches, cyan LED"},
	{"id": "bag3_blackgold", "name": "Qila Cyber Lv3", "category": "backpack", "rarity": "legend", "price": 6500, "style": "bag3", "finish": "cyber_cyan", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "♛", "desc": "Lv3 qila cyber rig, cyan LED"},
	{"id": "bag3_glacier", "name": "Ice Rig Lv3", "category": "backpack", "rarity": "legend", "price": 7000, "style": "bag3", "finish": "cyber_ice", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "♛", "desc": "Lv3 cyber-carbon rig, ice LED"},
	{"id": "bag3_dragon", "name": "Teal Rig Lv3", "category": "backpack", "rarity": "legend", "price": 8500, "style": "bag3", "finish": "cyber_teal", "color": Color(0.08, 0.09, 0.11), "display": Color(0.0, 0.85, 0.95), "icon": "♛", "desc": "Lv3 cyber-carbon rig, teal LED"},
	# --- vests (child AR: alag item; style vest1/2/3 = plate size +
	# pouch ladder, finish = plate skin; factory = helmet finish
	# follow, AN wala behaviour barqarar) ---
	{"id": "vest2_carbon", "name": "Carbon Vest Lv2", "category": "vest", "rarity": "aam", "price": 0, "style": "vest2", "finish": "factory", "color": Color(0.30, 0.32, 0.36), "display": Color(0.35, 0.42, 0.48), "icon": "▦", "desc": "Lv2 carbon plate, mag pouches"},
	{"id": "vest_none", "name": "No Vest", "category": "vest", "rarity": "aam", "price": 0, "style": "none", "finish": "factory", "color": Color(0.45, 0.50, 0.32), "display": Color(0.55, 0.62, 0.35), "icon": "▦", "desc": "No vest"},
	{"id": "vest1_carbon", "name": "Halki Vest Lv1", "category": "vest", "rarity": "aam", "price": 0, "style": "vest1", "finish": "factory", "color": Color(0.34, 0.36, 0.38), "display": Color(0.50, 0.56, 0.58), "icon": "▦", "desc": "Lv1 halki plate, do pouches"},
	{"id": "vest1_desert", "name": "Registaan Vest Lv1", "category": "vest", "rarity": "khas", "price": 800, "style": "vest1", "finish": "desert", "color": Color(0.72, 0.62, 0.44), "display": Color(0.88, 0.70, 0.42), "icon": "▦", "desc": "Lv1 registaan camo vest"},
	{"id": "vest2_desert", "name": "Registaan Vest Lv2", "category": "vest", "rarity": "khas", "price": 1600, "style": "vest2", "finish": "desert", "color": Color(0.72, 0.62, 0.44), "display": Color(0.88, 0.70, 0.42), "icon": "▦", "desc": "Lv2 registaan camo vest"},
	{"id": "vest2_crimson", "name": "Laal Vest Lv2", "category": "vest", "rarity": "shahi", "price": 2800, "style": "vest2", "finish": "crimson", "color": Color(0.62, 0.10, 0.14), "display": Color(0.92, 0.16, 0.20), "icon": "▦", "desc": "Lv2 laal carbon vest"},
	{"id": "vest3_carbon", "name": "Qila Vest Lv3", "category": "vest", "rarity": "shahi", "price": 4200, "style": "vest3", "finish": "factory", "color": Color(0.24, 0.26, 0.30), "display": Color(0.30, 0.38, 0.45), "icon": "▦", "desc": "Lv3 chaudi qila plate, gardan guard"},
	{"id": "vest3_glacier", "name": "Barf Qila Vest Lv3", "category": "vest", "rarity": "legend", "price": 6500, "style": "vest3", "finish": "glacier", "color": Color(0.55, 0.78, 0.95), "display": Color(0.45, 0.80, 1.00), "icon": "♛", "desc": "Lv3 barf neeli qila vest"},
	{"id": "vest3_dragon", "name": "Azdaha Qila Vest Lv3", "category": "vest", "rarity": "legend", "price": 8000, "style": "vest3", "finish": "dragon_flame", "color": Color(0.40, 0.14, 0.08), "display": Color(1.00, 0.42, 0.10), "icon": "♛", "desc": "Lv3 azdaha aag qila vest"},
	{"id": "vest3_gold", "name": "Sunehri Qila Vest Lv3", "category": "vest", "rarity": "legend", "price": 9000, "style": "vest3", "finish": "royal_gold", "color": Color(0.90, 0.70, 0.30), "display": Color(1.00, 0.80, 0.22), "icon": "♛", "desc": "Lv3 poori sunehri qila vest"},
	# --- beard shapes (v0.8 geometry variants) ---
	{"id": "beard_full", "name": "Full Daadhi", "category": "beard", "rarity": "aam", "price": 0, "style": "full", "color": Color(0.16, 0.12, 0.09), "display": Color(0.35, 0.26, 0.18), "icon": "▼", "desc": "Bhari full daadhi, asal pehchan"},
	{"id": "beard_short", "name": "Short Boxed", "category": "beard", "rarity": "aam", "price": 0, "style": "short", "color": Color(0.16, 0.12, 0.09), "display": Color(0.45, 0.34, 0.22), "icon": "▼", "desc": "Chhoti saaf boxed daadhi"},
	{"id": "beard_goatee", "name": "Goatee", "category": "beard", "rarity": "khas", "price": 1200, "style": "goatee", "color": Color(0.16, 0.12, 0.09), "display": Color(0.60, 0.42, 0.25), "icon": "▼", "desc": "Goatee style, gaal saaf"},
	{"id": "beard_clean", "name": "Clean Shave", "category": "beard", "rarity": "aam", "price": 0, "style": "clean", "color": Color(0.72, 0.56, 0.44), "display": Color(0.85, 0.68, 0.52), "icon": "▼", "desc": "Clean shave, fresh chehra"},
	# --- legacy global gun skins (save compat; per-gun skins are
	# synthesized by WeaponSkins via get_item/items_in below) ---
	{"id": "skin_factory", "name": "Factory Finish", "category": "gun_skin", "rarity": "aam", "price": 0, "style": "tint", "color": Color(1, 1, 1), "display": Color(0.62, 0.65, 0.70), "icon": "✦", "desc": "Factory finish, asal rang"},
	{"id": "skin_desert", "name": "Registaan Camo", "category": "gun_skin", "rarity": "aam", "price": 0, "style": "tint", "color": Color(0.72, 0.64, 0.48), "display": Color(0.88, 0.70, 0.42), "icon": "✦", "desc": "Registaan camo banduq par"},
	{"id": "skin_jungle", "name": "Jungle Hara", "category": "gun_skin", "rarity": "khas", "price": 2500, "style": "tint", "color": Color(0.42, 0.52, 0.36), "display": Color(0.25, 0.72, 0.35), "icon": "✦", "desc": "Jungle hara camo"},
	{"id": "skin_royal", "name": "Shahi Baingani", "category": "gun_skin", "rarity": "shahi", "price": 6000, "style": "tint", "color": Color(0.44, 0.40, 0.46), "display": Color(0.60, 0.35, 0.95), "icon": "✦", "desc": "Shahi baingani chamak"},
	{"id": "skin_gold", "name": "Sunehri Banduq", "category": "gun_skin", "rarity": "legend", "price": 15000, "style": "tint", "color": Color(0.66, 0.56, 0.34), "display": Color(1.00, 0.80, 0.22), "icon": "✦", "desc": "Sunehri banduq — legend shaan"},
	# --- grenades: type x finish (gtype drives match effect) ---
	{"id": "gren_frag", "name": "P-Frag Grenade", "category": "grenade", "rarity": "aam", "price": 0, "style": "grenade", "gtype": "frag", "finish": "factory", "color": Color(0.30, 0.38, 0.26), "display": Color(0.45, 0.58, 0.35), "icon": "●", "desc": "Frag — dhamaka, lethal 3.5m"},
	{"id": "gren_frag_gold", "name": "Sunehra Frag", "category": "grenade", "rarity": "legend", "price": 4000, "style": "grenade", "gtype": "frag", "finish": "royal_gold", "color": Color(0.90, 0.70, 0.30), "display": Color(1.00, 0.80, 0.22), "icon": "♛", "desc": "Sunehra frag grenade"},
	{"id": "gren_frag_dragon", "name": "Azdaha Frag", "category": "grenade", "rarity": "legend", "price": 5000, "style": "grenade", "gtype": "frag", "finish": "dragon_flame", "color": Color(0.40, 0.14, 0.08), "display": Color(1.00, 0.42, 0.10), "icon": "♛", "desc": "Azdaha aag frag"},
	{"id": "gren_smoke", "name": "P-Smoke Grenade", "category": "grenade", "rarity": "khas", "price": 1200, "style": "grenade", "gtype": "smoke", "finish": "factory", "color": Color(0.55, 0.58, 0.60), "display": Color(0.75, 0.80, 0.85), "icon": "●", "desc": "Dhuwan — nazar band, cover banao"},
	{"id": "gren_smoke_glacier", "name": "Barf Smoke", "category": "grenade", "rarity": "legend", "price": 4500, "style": "grenade", "gtype": "smoke", "finish": "glacier", "color": Color(0.55, 0.78, 0.95), "display": Color(0.45, 0.80, 1.00), "icon": "♛", "desc": "Barf neela smoke"},
	{"id": "gren_stun", "name": "P-Stun Grenade", "category": "grenade", "rarity": "shahi", "price": 2000, "style": "grenade", "gtype": "stun", "finish": "factory", "color": Color(0.70, 0.68, 0.55), "display": Color(1.00, 0.95, 0.60), "icon": "●", "desc": "Stun — chamak + awaz, dushman andha"},
	{"id": "gren_stun_violet", "name": "Baingani Stun", "category": "grenade", "rarity": "legend", "price": 4500, "style": "grenade", "gtype": "stun", "finish": "violet", "color": Color(0.52, 0.36, 0.78), "display": Color(0.60, 0.35, 0.95), "icon": "♛", "desc": "Baingani sitaaray stun"},
	{"id": "gren_molotov", "name": "P-Molotov", "category": "grenade", "rarity": "shahi", "price": 2200, "style": "grenade", "gtype": "molotov", "finish": "factory", "color": Color(0.45, 0.28, 0.14), "display": Color(1.00, 0.50, 0.12), "icon": "●", "desc": "Molotov — aag ka daira, jalata rahe"},
	{"id": "gren_molotov_dragon", "name": "Azdaha Molotov", "category": "grenade", "rarity": "legend", "price": 5500, "style": "grenade", "gtype": "molotov", "finish": "dragon_flame", "color": Color(0.40, 0.14, 0.08), "display": Color(1.00, 0.42, 0.10), "icon": "♛", "desc": "Azdaha aag molotov"},
	# --- emotes (preview animation) ---
	{"id": "emote_wave", "name": "Salaam Wave", "category": "emote", "rarity": "aam", "price": 0, "style": "wave", "color": Color(0.9, 0.9, 0.9), "display": Color(0.95, 0.95, 0.95), "icon": "✋", "desc": "Salaam wave doston ke liye"},
	{"id": "emote_dance", "name": "Bhangra Dance", "category": "emote", "rarity": "aam", "price": 0, "style": "dance", "color": Color(0.98, 0.50, 0.10), "display": Color(0.98, 0.50, 0.10), "icon": "♪", "desc": "Bhangra dance"},
	{"id": "emote_spin", "name": "Ghoom Chakkar", "category": "emote", "rarity": "khas", "price": 1800, "style": "spin", "color": Color(0.2, 0.8, 0.85), "display": Color(0.20, 0.80, 0.85), "icon": "↻", "desc": "Ghoom chakkar jeet par"},
	{"id": "emote_jump", "name": "Jeet Jump", "category": "emote", "rarity": "shahi", "price": 4000, "style": "jump", "color": Color(0.72, 0.45, 1.0), "display": Color(0.72, 0.45, 1.00), "icon": "⬆", "desc": "Jeet jump — hawa mein khushi"},
	{"id": "emote_bow", "name": "Shahi Jhukao", "category": "emote", "rarity": "legend", "price": 8000, "style": "bow", "color": Color(1.0, 0.68, 0.15), "display": Color(1.00, 0.68, 0.15), "icon": "♛", "desc": "Shahi jhukao, izzat ke saath"},
]

static func get_item(item_id: String) -> Dictionary:
	for it in ITEMS:
		if String(it["id"]) == item_id:
			return it
	var parsed := WeaponSkins.parse_item(item_id)
	if not parsed.is_empty():
		return WeaponSkins.catalog_item(String(parsed[0]), String(parsed[1]))
	return {}

static func items_in(category: String) -> Array:
	var out: Array = []
	if category == "gun_skin":
		# FIREARMS tab: every gun x every finish (72), gun-major order
		for gun in WeaponSkins.GUNS:
			for finish in WeaponSkins.FINISH_ORDER:
				out.append(WeaponSkins.catalog_item(gun, finish))
		return out
	for it in ITEMS:
		if String(it["category"]) == category:
			out.append(it)
	return out

static func default_owned() -> Array:
	var out: Array = []
	for it in ITEMS:
		if int(it.get("price", 0)) == 0:
			out.append(String(it["id"]))
	for it in items_in("gun_skin"):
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
const ATTACHMENT_SLOTS := ["scope", "grip", "mag", "muzzle", "stock", "laser"]
const ATTACHMENTS := {
	"scope": [
		{"id": "iron", "name": "Iron Sights", "effects": {}, "note": "koi optic nahi"},
		{"id": "red_dot", "name": "Red Dot", "effects": {"range": 0.03}, "note": "tez nishana"},
		{"id": "holo", "name": "Holo Sight", "effects": {"range": 0.03, "control": 0.02}, "note": "bara sheesha"},
		{"id": "scope2", "name": "2x Scope", "effects": {"range": 0.08, "control": -0.03}, "note": "door ka nishana"},
		{"id": "scope3", "name": "3x Scope", "effects": {"range": 0.12, "control": -0.05}, "note": "darmiyani door"},
		{"id": "scope4", "name": "4x Scope", "effects": {"range": 0.16, "control": -0.07}, "note": "sniper nazar"},
		{"id": "scope6", "name": "6x Scope", "effects": {"range": 0.20, "control": -0.09}, "note": "bohat door"},
		{"id": "scope8", "name": "8x Scope", "effects": {"range": 0.24, "control": -0.11}, "note": "sniper only"},
	],
	"grip": [
		{"id": "none", "name": "No Grip", "effects": {}, "note": "halki banduq"},
		{"id": "vertical", "name": "Vertical Grip", "effects": {"control": 0.12}, "note": "recoil -18%"},
		{"id": "angled", "name": "Angled Grip", "effects": {"control": 0.06, "reload": -0.1}, "note": "ADS tez 15%"},
		{"id": "thumb", "name": "Thumb Grip", "effects": {"control": 0.08}, "note": "recoil -10%, ADS tez"},
		{"id": "half", "name": "Half Grip", "effects": {"control": 0.10}, "note": "recoil -14%"},
		{"id": "light", "name": "Light Grip", "effects": {"control": 0.03}, "note": "ADS tez 12%"},
	],
	"mag": [
		{"id": "standard", "name": "Standard Mag", "effects": {}, "note": "asal size"},
		{"id": "extended", "name": "Extended Mag", "effects": {"mag": 10, "reload": 0.3}, "note": "zyada goliyan, reload +0.3s"},
		{"id": "quickdraw", "name": "Quickdraw Mag", "effects": {"reload": -0.8}, "note": "reload -45%"},
		{"id": "ext_quickdraw", "name": "Ext-Quickdraw", "effects": {"mag": 10, "reload": -0.5}, "note": "zyada + reload -30%"},
	],
	"muzzle": [
		{"id": "none", "name": "No Muzzle", "effects": {}, "note": "asal awaz"},
		{"id": "compensator", "name": "Compensator", "effects": {"control": 0.10}, "note": "spray seedha -12%"},
		{"id": "muzzle_brake", "name": "Muzzle Brake", "effects": {"control": 0.13}, "note": "recoil -16%, awaz zyada"},
		{"id": "flash_hider", "name": "Flash Hider", "effects": {"control": 0.04}, "note": "chamak kam"},
		{"id": "suppressor", "name": "Suppressor", "effects": {"range": -0.05, "control": 0.04}, "note": "khamosh, damage -5%"},
		{"id": "choke", "name": "Choke", "effects": {"range": 0.08}, "note": "shotgun pellet tight"},
	],
	"stock": [
		{"id": "none", "name": "No Stock", "effects": {}, "note": "halka"},
		{"id": "tactical", "name": "Tactical Stock", "effects": {"control": 0.08}, "note": "stable nishana"},
		{"id": "cheek_pad", "name": "Cheek Pad", "effects": {"control": 0.06}, "note": "sniper ADS tez 10%"},
		{"id": "bullet_loops", "name": "Bullet Loops", "effects": {"reload": -0.4}, "note": "shotgun reload tez"},
	],
	"laser": [
		{"id": "none", "name": "No Laser", "effects": {}, "note": "band"},
		{"id": "laser", "name": "Laser Sight", "effects": {"control": 0.10}, "note": "hip-fire sahi -28%"},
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
