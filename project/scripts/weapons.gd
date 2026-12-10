class_name Weapons
extends RefCounted
# Original weapon table (stats inspired by research ranges; names/models original).

const DATA := {
    "viper": {"name": "AR-4 Viper", "kind": "AR", "damage": 42.0, "interval": 0.086, "mag": 30,
        "reload": 2.1, "auto": true, "pellets": 1, "spread": 0.012, "ads_spread": 0.003,
        "recoil": 0.55, "range": 220.0, "model": "res://assets/rifle_ar.glb", "zoom_fov": 50.0},
    "bear": {"name": "AK-7 Bear", "kind": "AR", "damage": 49.0, "interval": 0.100, "mag": 30,
        "reload": 2.4, "auto": true, "pellets": 1, "spread": 0.020, "ads_spread": 0.006,
        "recoil": 0.95, "range": 220.0, "model": "res://assets/rifle_ak.glb", "zoom_fov": 50.0},
    "marksman": {"name": "K-98 Marksman", "kind": "Sniper", "damage": 75.0, "interval": 1.9, "mag": 5,
        "reload": 3.2, "auto": false, "pellets": 1, "spread": 0.045, "ads_spread": 0.0,
        "recoil": 2.2, "range": 400.0, "model": "res://assets/sniper.glb", "zoom_fov": 22.0},
    "twin": {"name": "DB-12 Twin", "kind": "Shotgun", "damage": 25.0, "interval": 0.28, "mag": 2,
        "reload": 2.8, "auto": false, "pellets": 9, "spread": 0.055, "ads_spread": 0.035,
        "recoil": 1.8, "range": 60.0, "model": "res://assets/shotgun.glb", "zoom_fov": 55.0},
    "falcon": {"name": "SC-16 Falcon", "kind": "AR", "damage": 43.0, "interval": 0.096, "mag": 30,
        "reload": 2.2, "auto": true, "pellets": 1, "spread": 0.014, "ads_spread": 0.004,
        "recoil": 0.70, "range": 220.0, "model": "res://assets/rifle_sc.glb", "zoom_fov": 50.0},
    "wasp": {"name": "UZ-9 Wasp", "kind": "SMG", "damage": 26.0, "interval": 0.048, "mag": 35,
        "reload": 2.0, "auto": true, "pellets": 1, "spread": 0.032, "ads_spread": 0.018,
        "recoil": 0.45, "range": 95.0, "model": "res://assets/uzi.glb", "zoom_fov": 58.0},
    "longshot": {"name": "AW-300 Longshot", "kind": "Sniper", "damage": 105.0, "interval": 1.85, "mag": 5,
        "reload": 3.4, "auto": false, "pellets": 1, "spread": 0.05, "ads_spread": 0.0,
        "recoil": 2.6, "range": 450.0, "model": "res://assets/sniper_aw.glb", "zoom_fov": 18.0},
    "buzzsaw": {"name": "LMG-249 Buzzsaw", "kind": "LMG", "damage": 45.0, "interval": 0.075, "mag": 100,
        "reload": 5.0, "auto": true, "pellets": 1, "spread": 0.018, "ads_spread": 0.006,
        "recoil": 0.8, "range": 240.0, "model": "res://assets/rifle_ak.glb", "zoom_fov": 50.0},
}
const LOADOUT := ["viper", "bear", "falcon", "wasp", "marksman", "longshot", "twin"]

static func get_data(id: String) -> Dictionary:
    return DATA.get(id, DATA["viper"])
