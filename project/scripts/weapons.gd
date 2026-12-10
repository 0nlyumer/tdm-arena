class_name Weapons
extends RefCounted
# Original weapon table (stats inspired by research ranges; names/models original).
#
# Extra feel fields (v0.2 gameplay pass):
#   scope        sensitivity bucket: reddot | 2x | 4x | 8x  (GS sens_<scope>)
#   recoil_v/h   base camera kick per shot (radians, before pattern shaping)
#   pattern      horizontal drift multipliers cycled per shot in a burst
#   climb        vertical ramp: kick grows by this fraction per shot (capped)
#   ads_time     seconds for the ADS blend (camera + gun alignment)
#   falloff      [start_m, end_m, min_damage_mult]
#   sound        Sfx stream name for the shot
#   view_scale   model scale so every gun is a believable length in hand
#   view_rot_y   model yaw so the barrel points -Z (forward)
#   grip_frac    where along the model AABB the firing hand grips (0=stock)
#   fore_frac    where the support (left) hand grips; both hands stay on the gun
#   reload_sound per-gun reload clip in the Sfx bank

const DATA := {
    "viper": {"name": "AR-4 Viper", "kind": "AR", "damage": 42.0, "interval": 0.086, "mag": 30,
        "reload": 2.1, "auto": true, "pellets": 1, "spread": 0.012, "ads_spread": 0.003,
        "recoil": 0.55, "range": 220.0, "model": "res://assets/models_v03/gun_m4a1_world.glb", "zoom_fov": 50.0,
        "scope": "reddot", "recoil_v": 0.0105, "recoil_h": 0.0022, "climb": 0.045,
        "pattern": [0.2, 0.4, 0.7, 1.0, 1.2, 1.0, 0.6, 0.9, 1.3, 1.1],
        "ads_time": 0.22, "falloff": [55.0, 110.0, 0.72], "sound": "shot_ar", "reload_sound": "reload",
        "view_scale": 0.42, "view_rot_y": PI / 2.0, "grip_frac": 0.30, "fore_frac": 0.56},
    "bear": {"name": "AK-7 Bear", "kind": "AR", "damage": 49.0, "interval": 0.100, "mag": 30,
        "reload": 2.4, "auto": true, "pellets": 1, "spread": 0.020, "ads_spread": 0.006,
        "recoil": 0.95, "range": 220.0, "model": "res://assets/models_v03/gun_ak47_world.glb", "zoom_fov": 50.0,
        "scope": "reddot", "recoil_v": 0.0175, "recoil_h": 0.0060, "climb": 0.07,
        "pattern": [0.6, -0.8, 1.2, -1.4, 0.9, 1.6, -1.1, 1.8, -1.6, 1.2],
        "ads_time": 0.27, "falloff": [50.0, 105.0, 0.70], "sound": "shot_ak", "reload_sound": "reload_heavy",
        "view_scale": 0.62, "view_rot_y": PI / 2.0, "grip_frac": 0.38, "fore_frac": 0.62},
    "marksman": {"name": "K-98 Marksman", "kind": "Sniper", "damage": 75.0, "interval": 1.9, "mag": 5,
        "reload": 3.2, "auto": false, "pellets": 1, "spread": 0.045, "ads_spread": 0.0,
        "recoil": 2.2, "range": 400.0, "model": "res://assets/models_v03/gun_bolt_rifle_ph.glb", "zoom_fov": 22.0,
        "scope": "4x", "recoil_v": 0.052, "recoil_h": 0.006, "climb": 0.0,
        "pattern": [1.0],
        "ads_time": 0.42, "falloff": [400.0, 401.0, 1.0], "sound": "shot_marksman", "reload_sound": "reload_bolt",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.36, "fore_frac": 0.58},
    "twin": {"name": "DB-12 Twin", "kind": "Shotgun", "damage": 25.0, "interval": 0.28, "mag": 2,
        "reload": 2.8, "auto": false, "pellets": 9, "spread": 0.055, "ads_spread": 0.035,
        "recoil": 1.8, "range": 60.0, "model": "res://assets/models_v03/gun_shotgun_world.glb", "zoom_fov": 55.0,
        "scope": "reddot", "recoil_v": 0.045, "recoil_h": 0.004, "climb": 0.0,
        "pattern": [0.5, -0.5],
        "ads_time": 0.24, "falloff": [12.0, 32.0, 0.35], "sound": "shot_shotgun", "reload_sound": "reload_heavy",
        "view_scale": 1.25, "view_rot_y": PI / 2.0, "grip_frac": 0.36, "fore_frac": 0.66},
    "falcon": {"name": "SC-16 Falcon", "kind": "AR", "damage": 43.0, "interval": 0.096, "mag": 30,
        "reload": 2.2, "auto": true, "pellets": 1, "spread": 0.014, "ads_spread": 0.004,
        "recoil": 0.70, "range": 220.0, "model": "res://assets/models_v03/gun_scarl_world.glb", "zoom_fov": 50.0,
        "scope": "2x", "recoil_v": 0.0125, "recoil_h": 0.0032, "climb": 0.05,
        "pattern": [-0.3, -0.6, -1.0, -1.2, -0.8, -1.1, -0.5, -0.9, -1.3, -1.0],
        "ads_time": 0.24, "falloff": [55.0, 110.0, 0.72], "sound": "shot_falcon", "reload_sound": "reload",
        "view_scale": 0.57, "view_rot_y": PI / 2.0, "grip_frac": 0.30, "fore_frac": 0.55},
    "wasp": {"name": "UZ-9 Wasp", "kind": "SMG", "damage": 26.0, "interval": 0.048, "mag": 35,
        "reload": 2.0, "auto": true, "pellets": 1, "spread": 0.032, "ads_spread": 0.018,
        "recoil": 0.45, "range": 95.0, "model": "res://assets/models_v03/gun_mp5_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.0062, "recoil_h": 0.0042, "climb": 0.03,
        "pattern": [1.0, -1.2, 0.8, -0.6, 1.4, -1.0, 0.5, -1.4, 1.1, -0.8],
        "ads_time": 0.16, "falloff": [28.0, 60.0, 0.55], "sound": "shot_smg", "reload_sound": "reload_smg",
        "view_scale": 0.57, "view_rot_y": PI / 2.0, "grip_frac": 0.5, "fore_frac": 0.72},
    "longshot": {"name": "AW-300 Longshot", "kind": "Sniper", "damage": 105.0, "interval": 1.85, "mag": 5,
        "reload": 3.4, "auto": false, "pellets": 1, "spread": 0.05, "ads_spread": 0.0,
        "recoil": 2.6, "range": 450.0, "model": "res://assets/models_v03/gun_awm_world.glb", "zoom_fov": 18.0,
        "scope": "8x", "recoil_v": 0.064, "recoil_h": 0.008, "climb": 0.0,
        "pattern": [-1.0],
        "ads_time": 0.48, "falloff": [450.0, 451.0, 1.0], "sound": "shot_longshot", "reload_sound": "reload_bolt",
        "view_scale": 0.60, "view_rot_y": PI / 2.0, "grip_frac": 0.36, "fore_frac": 0.55},
    "buzzsaw": {"name": "LMG-249 Buzzsaw", "kind": "LMG", "damage": 45.0, "interval": 0.075, "mag": 100,
        "reload": 5.0, "auto": true, "pellets": 1, "spread": 0.018, "ads_spread": 0.006,
        "recoil": 0.8, "range": 240.0, "model": "res://assets/models_v03/gun_lmg.glb", "zoom_fov": 50.0,
        "scope": "2x", "recoil_v": 0.0135, "recoil_h": 0.0048, "climb": 0.035,
        "pattern": [0.4, 0.9, 1.3, 0.9, 0.2, -0.5, -1.1, -1.3, -0.8, -0.2],
        "ads_time": 0.34, "falloff": [55.0, 115.0, 0.72], "sound": "shot_lmg", "reload_sound": "reload_heavy",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.38, "fore_frac": 0.60},
}
const LOADOUT := ["viper", "bear", "falcon", "wasp", "marksman", "longshot", "twin"]

static func get_data(id: String) -> Dictionary:
    return DATA.get(id, DATA["viper"])

## Camera kick for the shot_index-th round of a burst (0-based).
## Returns Vector2(yaw_kick, pitch_kick) in radians; pitch is upward.
static func recoil_kick(id: String, shot_index: int) -> Vector2:
    var d := get_data(id)
    var pattern: Array = d["pattern"]
    var h := float(d["recoil_h"]) * float(pattern[shot_index % pattern.size()])
    var ramp := 1.0 + float(d["climb"]) * minf(float(shot_index), 14.0)
    return Vector2(h, float(d["recoil_v"]) * ramp)

## Damage multiplier at distance (metres) from the falloff band.
static func falloff_mult(id: String, dist: float) -> float:
    var f: Array = get_data(id)["falloff"]
    if dist <= float(f[0]):
        return 1.0
    if dist >= float(f[1]):
        return float(f[2])
    return lerpf(1.0, float(f[2]), (dist - float(f[0])) / (float(f[1]) - float(f[0])))

## GS settings key holding this weapon's ADS sensitivity.
static func sens_key(id: String) -> String:
    return "sens_" + String(get_data(id)["scope"])
