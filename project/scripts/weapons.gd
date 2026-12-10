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
#   head_mult / limb_mult  hit-zone multipliers (see DAMAGE-MATH.md)
#   reserve      reserve ammo in TDM: -1 = unlimited (HUD shows ∞)
#   attachments  v0.7.0 fitted attachment data: slot/type/label + the
#                attach_* mesh node inside the gun GLB (armory + in-hand
#                show it with no extra code) + standalone metre-scale GLB
#                in assets/models_v07/ for the future attachment system.
#                Gun GLBs normalized v0.7: length +X (muzzle +X), spare
#                magazine removed; view_scale/grip_frac/fore_frac below
#                are measured from the fitted models (real lengths
#                0.80-1.32 m incl. suppressor).
# Damage model (v0.5.0, PUBG-Mobile-TDM research, DAMAGE-MATH.md):
#   HP 100. Everyone spawns Lv2 helmet + Lv2 vest = 40% reduction, but
#   ONLY on the covered zone: helmet -> head, vest -> torso, limbs bare.
#   damage = base x zone_mult x falloff(dist) x (1 - armour_of_zone)
#   zone_mult: head = head_mult, torso (chest) = 1.10, limbs = limb_mult.
#   mag = TDM loadout size (extended mag fitted, as in PUBG TDM).

const DATA := {
    "viper": {"name": "AR-4 Viper", "kind": "AR", "damage": 41.0, "interval": 0.086, "mag": 40,
        "reload": 2.1, "auto": true, "pellets": 1, "spread": 0.012, "ads_spread": 0.003,
        "recoil": 0.55, "range": 220.0, "model": "res://assets/models_v03/gun_m4a1_world.glb", "zoom_fov": 50.0,
        "scope": "reddot", "recoil_v": 0.0105, "recoil_h": 0.0022, "climb": 0.045,
        "pattern": [0.2, 0.4, 0.7, 1.0, 1.2, 1.0, 0.6, 0.9, 1.3, 1.1],
        "ads_time": 0.22, "falloff": [50.0, 100.0, 0.75], "sound": "shot_ar", "reload_sound": "reload",
        "view_scale": 0.427, "view_rot_y": PI / 2.0, "grip_frac": 0.341, "fore_frac": 0.585, "head_mult": 2.35, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "bear": {"name": "AK-7 Bear", "kind": "AR", "damage": 48.0, "interval": 0.100, "mag": 40,
        "reload": 2.3, "auto": true, "pellets": 1, "spread": 0.020, "ads_spread": 0.006,
        "recoil": 0.95, "range": 220.0, "model": "res://assets/models_v03/gun_ak47_world.glb", "zoom_fov": 50.0,
        "scope": "reddot", "recoil_v": 0.0175, "recoil_h": 0.0060, "climb": 0.07,
        "pattern": [0.6, -0.8, 1.2, -1.4, 0.9, 1.6, -1.1, 1.8, -1.6, 1.2],
        "ads_time": 0.27, "falloff": [45.0, 95.0, 0.72], "sound": "shot_ak", "reload_sound": "reload_heavy",
        "view_scale": 0.594, "view_rot_y": PI / 2.0, "grip_frac": 0.26, "fore_frac": 0.579, "head_mult": 2.35, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "marksman": {"name": "K-98 Marksman", "kind": "Sniper", "damage": 79.0, "interval": 1.9, "mag": 5,
        "reload": 3.6, "auto": false, "pellets": 1, "spread": 0.045, "ads_spread": 0.0,
        "recoil": 2.2, "range": 400.0, "model": "res://assets/models_v03/gun_bolt_rifle_ph.glb", "zoom_fov": 22.0,
        "scope": "4x", "recoil_v": 0.052, "recoil_h": 0.006, "climb": 0.0,
        "pattern": [1.0],
        "ads_time": 0.42, "falloff": [400.0, 401.0, 1.0], "sound": "shot_marksman", "reload_sound": "reload_bolt",
        "view_scale": 0.911, "view_rot_y": PI / 2.0, "grip_frac": 0.239, "fore_frac": 0.503, "head_mult": 2.5, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_4x", "label": "4x Scope", "mesh": "attach_scope_4x", "model": "res://assets/models_v07/attach_scope_4x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}]},
    "twin": {"name": "DB-12 Twin", "kind": "Shotgun", "damage": 24.0, "interval": 0.28, "mag": 2,
        "reload": 2.8, "auto": false, "pellets": 9, "spread": 0.055, "ads_spread": 0.035,
        "recoil": 1.8, "range": 60.0, "model": "res://assets/models_v03/gun_shotgun_world.glb", "zoom_fov": 55.0,
        "scope": "reddot", "recoil_v": 0.045, "recoil_h": 0.004, "climb": 0.0,
        "pattern": [0.5, -0.5],
        "ads_time": 0.24, "falloff": [10.0, 25.0, 0.30], "sound": "shot_shotgun", "reload_sound": "reload_heavy",
        "view_scale": 1.292, "view_rot_y": PI / 2.0, "grip_frac": 0.332, "fore_frac": 0.648, "head_mult": 1.5, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Tube", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "falcon": {"name": "SC-16 Falcon", "kind": "AR", "damage": 41.0, "interval": 0.096, "mag": 40,
        "reload": 2.2, "auto": true, "pellets": 1, "spread": 0.014, "ads_spread": 0.004,
        "recoil": 0.70, "range": 220.0, "model": "res://assets/models_v03/gun_scarl_world.glb", "zoom_fov": 50.0,
        "scope": "2x", "recoil_v": 0.0125, "recoil_h": 0.0032, "climb": 0.05,
        "pattern": [-0.3, -0.6, -1.0, -1.2, -0.8, -1.1, -0.5, -0.9, -1.3, -1.0],
        "ads_time": 0.24, "falloff": [50.0, 100.0, 0.75], "sound": "shot_falcon", "reload_sound": "reload",
        "view_scale": 0.544, "view_rot_y": PI / 2.0, "grip_frac": 0.333, "fore_frac": 0.65, "head_mult": 2.35, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_2x", "label": "2x Scope", "mesh": "attach_scope_2x", "model": "res://assets/models_v07/attach_scope_2x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "wasp": {"name": "UZ-9 Wasp", "kind": "SMG", "damage": 26.0, "interval": 0.048, "mag": 35,
        "reload": 2.0, "auto": true, "pellets": 1, "spread": 0.032, "ads_spread": 0.018,
        "recoil": 0.45, "range": 95.0, "model": "res://assets/models_v03/gun_mp5_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.0062, "recoil_h": 0.0042, "climb": 0.03,
        "pattern": [1.0, -1.2, 0.8, -0.6, 1.4, -1.0, 0.5, -1.4, 1.1, -0.8],
        "ads_time": 0.16, "falloff": [25.0, 50.0, 0.50], "sound": "shot_smg", "reload_sound": "reload_smg",
        "view_scale": 0.574, "view_rot_y": PI / 2.0, "grip_frac": 0.33, "fore_frac": 0.675, "head_mult": 1.8, "limb_mult": 0.9, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "longshot": {"name": "AW-300 Longshot", "kind": "Sniper", "damage": 105.0, "interval": 1.85, "mag": 5,
        "reload": 3.8, "auto": false, "pellets": 1, "spread": 0.05, "ads_spread": 0.0,
        "recoil": 2.6, "range": 450.0, "model": "res://assets/models_v03/gun_awm_world.glb", "zoom_fov": 18.0,
        "scope": "8x", "recoil_v": 0.064, "recoil_h": 0.008, "climb": 0.0,
        "pattern": [-1.0],
        "ads_time": 0.48, "falloff": [450.0, 451.0, 1.0], "sound": "shot_longshot", "reload_sound": "reload_bolt",
        "view_scale": 0.585, "view_rot_y": PI / 2.0, "grip_frac": 0.151, "fore_frac": 0.386, "head_mult": 2.5, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_8x", "label": "8x Scope", "mesh": "", "model": "res://assets/models_v07/attach_scope_8x.glb", "fitted_in_body": true}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "buzzsaw": {"name": "LMG-249 Buzzsaw", "kind": "LMG", "damage": 45.0, "interval": 0.075, "mag": 100,
        "reload": 5.0, "auto": true, "pellets": 1, "spread": 0.018, "ads_spread": 0.006,
        "recoil": 0.8, "range": 240.0, "model": "res://assets/models_v03/gun_lmg.glb", "zoom_fov": 50.0,
        "scope": "2x", "recoil_v": 0.0135, "recoil_h": 0.0048, "climb": 0.035,
        "pattern": [0.4, 0.9, 1.3, 0.9, 0.2, -0.5, -1.1, -1.3, -0.8, -0.2],
        "ads_time": 0.34, "falloff": [50.0, 100.0, 0.75], "sound": "shot_lmg", "reload_sound": "reload_heavy",
        "view_scale": 0.868, "view_rot_y": PI / 2.0, "grip_frac": 0.326, "fore_frac": 0.696, "head_mult": 2.3, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_2x", "label": "2x Scope", "mesh": "attach_scope_2x", "model": "res://assets/models_v07/attach_scope_2x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Belt Box", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
}

## Fitted attachments for a weapon (v0.7.0): Array of
## {slot, type, label, mesh, model[, fitted_in_body]}. `mesh` is the
## attach_* node inside the gun GLB; hide/show it to detach in preview.
static func attachments(id: String) -> Array:
    return get_data(id).get("attachments", [])

## Attachment types that exist as standalone GLBs (assets/models_v07/).
const ATTACHMENT_TYPES := ["red_dot", "scope_2x", "scope_4x", "scope_8x",
    "suppressor", "ext_mag", "foregrip", "laser"]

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

# ---------------- damage math (v0.5.0) ----------------
const MAX_HP := 100.0
const TORSO_MULT := 1.10  # chest coefficient (stomach/pelvis folded into torso)
# Armour damage-reduction by level (helmet and vest share the table).
const ARMOUR_REDUCTION := {0: 0.0, 1: 0.30, 2: 0.40, 3: 0.55}
const TDM_HELMET_LEVEL := 2
const TDM_VEST_LEVEL := 2
# Frag grenade (post-armour values: a close frag kills through a Lv2 vest).
const GRENADE_COUNT := 2
const GRENADE_FUSE := 2.2        # s from throw (TDM pace; classic pin fuse is 5 s)
const GRENADE_LETHAL_R := 3.5    # m: >=100 dmg inside this radius
const GRENADE_MODERATE_R := 8.5  # m: moderate damage out to here
const GRENADE_MAX_R := 10.0      # m: light damage out to here, none beyond
const GRENADE_SELF_MULT := 0.5

## Zone from hit height above the victim's feet. head_top / torso_bottom are
## stance-dependent (Player passes its head_height() and stance height).
static func zone_for_height(hit_h: float, head_bottom: float, stance_top: float) -> String:
    if hit_h >= head_bottom:
        return "head"
    if hit_h >= stance_top * 0.42:
        return "torso"
    return "limbs"

static func zone_mult(id: String, zone: String) -> float:
    var d := get_data(id)
    match zone:
        "head":
            return float(d.get("head_mult", 2.35))
        "limbs":
            return float(d.get("limb_mult", 0.6))
        _:
            return TORSO_MULT

## Armour reduction that applies to a zone (never stacks helmet+vest).
static func armour_reduction(zone: String, helmet_level := TDM_HELMET_LEVEL,
        vest_level := TDM_VEST_LEVEL) -> float:
    match zone:
        "head":
            return float(ARMOUR_REDUCTION.get(helmet_level, 0.0))
        "torso":
            return float(ARMOUR_REDUCTION.get(vest_level, 0.0))
        _:
            return 0.0  # limbs are unarmoured

## Final HP removed by ONE bullet/pellet.
static func damage_for(id: String, zone: String, dist: float,
        helmet_level := TDM_HELMET_LEVEL, vest_level := TDM_VEST_LEVEL) -> float:
    return float(get_data(id)["damage"]) * zone_mult(id, zone) \
        * falloff_mult(id, dist) * (1.0 - armour_reduction(zone, helmet_level, vest_level))

## Bullets (pellets for the shotgun) to kill a full-HP target, same zone.
static func shots_to_kill(id: String, zone: String, dist := 0.0,
        helmet_level := TDM_HELMET_LEVEL, vest_level := TDM_VEST_LEVEL) -> int:
    var dmg := damage_for(id, zone, dist, helmet_level, vest_level)
    if dmg <= 0.0:
        return 999
    return int(ceil(MAX_HP / dmg - 0.000001))

static func rpm(id: String) -> float:
    return 60.0 / float(get_data(id)["interval"])

## Frag damage at distance from blast centre (before self-damage scaling).
## Piecewise-linear through the researched bands: lethal <=3.5 m,
## moderate 3.5-8.5 m, light 8.5-10 m.
static func grenade_damage(dist: float) -> float:
    if dist <= GRENADE_LETHAL_R:
        return lerpf(130.0, 100.0, dist / GRENADE_LETHAL_R)
    if dist <= GRENADE_MODERATE_R:
        return lerpf(100.0, 25.0, (dist - GRENADE_LETHAL_R)
            / (GRENADE_MODERATE_R - GRENADE_LETHAL_R))
    if dist <= GRENADE_MAX_R:
        return lerpf(25.0, 5.0, (dist - GRENADE_MODERATE_R)
            / (GRENADE_MAX_R - GRENADE_MODERATE_R))
    return 0.0
