class_name Weapons
extends RefCounted
# Weapon table (stats inspired by research ranges; models own procedural).
# v5.7 display names: P- pattern (real model with P- prefix, Omer
# 12 Dec) -- internal ids unchanged (save/LAN compat). Held scale:
# view_scale per class (AV: AR .85 SMG .87 sniper/LMG .83; was .90, guns read too
# big against the character in hand, Omer 12 Dec). Uniform factor
# keeps relative proportions; armory preview auto-fits by AABB so
# lineup proportions are untouched. P-47 held length 0.887*0.90 =
# 0.80 m, P-416 0.90*0.90 = 0.81 m, P-AWM 1.25*0.90 = 1.13 m.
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
#   grip_y_frac  grip height in AABB (default 0.45; v3.6 metre guns set it
#                so the hand sits at the real grip, mag/optic in AABB)
# v3.6-v3.8 UNIFIED METRE SCALE (ALL 8 guns done):
#   model built in metres (1 unit = 1 m), muzzle +X, held view_scale 0.90 (v5.7),
#   body lengths Viper 0.90 / Bear 0.88 / Wasp 0.64 / Falcon 0.89 /
#   Marksman 1.11 / Twin 1.08 / Longshot 1.25 / Buzzsaw 1.04 m.
#   grip/fore fracs derived from the
#   named grip/fore positions over the full AABB (incl. attachments).
#   See GUNS-V36.md / GUNS-V37.md.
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
# Damage model (v0.5.0, re-researched v2.5.0, DAMAGE-MATH.md):
#   HP 100. Everyone spawns Lv2 helmet + Lv2 vest = 40% reduction, but
#   ONLY on the covered zone: helmet -> head, vest -> torso, limbs bare.
#   damage = base x zone_mult x falloff(dist) x (1 - armour_of_zone)
#   Zones: head = head_mult (AR/LMG ~2.3, SMG 1.8, bolt 2.5, shotgun
#   1.5), torso = upper chest x1.10, lower = stomach/pelvis x0.95,
#   limbs = limb_mult (0.60, SMG 0.95). AW-300 is a one-shot kill in
#   PUBG TDM at any zone (tdm_oneshot floor, DAMAGE-MATH.md).
#   mag = TDM loadout size (extended mag already fitted, as in PUBG
#   TDM); base_mag = the un-extended magazine. reload = researched
#   tactical reload (rounds still in mag); reserve = -1 (unlimited).

const DATA := {
    "viper": {"name": "P-416", "kind": "AR", "damage": 41.0, "interval": 0.086, "mag": 40, "base_mag": 30,
        "reload": 2.1, "reload_empty": 2.75, "auto": true, "pellets": 1, "spread": 0.020, "ads_spread": 0.003,
        "recoil": 0.55, "range": 220.0, "model": "res://assets/models_v03/gun_m4a1_world.glb", "zoom_fov": 50.0,
        "scope": "reddot", "recoil_v": 0.0105, "recoil_h": 0.0022, "climb": 0.045,
        "pattern": [0.1, 0.3, 0.5, 0.8, 1.0, 0.9, 0.6, 0.8, 1.0, 0.9],
        "ads_time": 0.22, "bloom": 0.065, "falloff": [50.0, 100.0, 0.75], "sound": "shot_ar", "reload_sound": "reload",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.285, "fore_frac": 0.618, "grip_y_frac": 0.559, "head_mult": 2.35, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "bear": {"name": "P-47", "kind": "AR", "damage": 48.0, "interval": 0.100, "mag": 40, "base_mag": 30,
        "reload": 2.3, "reload_empty": 2.95, "auto": true, "pellets": 1, "spread": 0.028, "ads_spread": 0.007,
        "recoil": 0.95, "range": 220.0, "model": "res://assets/models_v03/gun_ak47_world.glb", "zoom_fov": 50.0,
        "scope": "reddot", "recoil_v": 0.0175, "recoil_h": 0.0060, "climb": 0.07,
        "pattern": [0.3, 0.7, 1.1, 1.4, 1.2, 0.6, -0.2, -0.9, -1.3, -1.0],
        "ads_time": 0.27, "bloom": 0.080, "falloff": [45.0, 95.0, 0.72], "sound": "shot_ak", "reload_sound": "reload_heavy",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.303, "fore_frac": 0.596, "grip_y_frac": 0.618, "head_mult": 2.35, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "marksman": {"name": "P-98", "kind": "Sniper", "damage": 79.0, "interval": 1.9, "mag": 5, "base_mag": 5,
        "reload": 4.0, "reload_empty": 4.5, "auto": false, "pellets": 1, "spread": 0.045, "ads_spread": 0.0,
        "recoil": 2.2, "range": 400.0, "model": "res://assets/models_v03/gun_bolt_rifle_ph.glb", "zoom_fov": 22.0,
        "scope": "4x", "recoil_v": 0.052, "recoil_h": 0.006, "climb": 0.0,
        "pattern": [1.0],
        "ads_time": 0.42, "bloom": 0.0, "falloff": [400.0, 401.0, 1.0], "sound": "shot_marksman", "reload_sound": "reload_bolt",
        "view_scale": 0.83, "view_rot_y": PI / 2.0, "grip_frac": 0.216, "fore_frac": 0.452, "grip_y_frac": 0.396, "head_mult": 2.5, "limb_mult": 0.6, "torso_mult": 1.43, "lower_mult": 1.235, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_4x", "label": "4x Scope", "mesh": "attach_scope_4x", "model": "res://assets/models_v07/attach_scope_4x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}]},
    "twin": {"name": "P-686", "kind": "Shotgun", "damage": 24.0, "interval": 0.28, "mag": 2, "base_mag": 2,
        "reload": 2.0, "reload_empty": 3.0, "auto": false, "pellets": 9, "spread": 0.055, "ads_spread": 0.035,
        "recoil": 1.8, "range": 60.0, "model": "res://assets/models_v03/gun_shotgun_world.glb", "zoom_fov": 55.0,
        "scope": "reddot", "recoil_v": 0.045, "recoil_h": 0.004, "climb": 0.0,
        "pattern": [0.5, -0.5],
        "ads_time": 0.20, "bloom": 0.0, "falloff": [10.0, 25.0, 0.30], "sound": "shot_shotgun", "reload_sound": "reload_heavy",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.250, "fore_frac": 0.534, "grip_y_frac": 0.459, "head_mult": 1.5, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "muzzle", "type": "suppressor", "label": "Choke", "mesh": "attach_choke", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Bullet Loops", "mesh": "attach_bullet_loops", "model": "res://assets/models_v07/attach_ext_mag.glb"}]},
    "falcon": {"name": "P-SCAR", "kind": "AR", "damage": 41.0, "interval": 0.096, "mag": 40, "base_mag": 30,
        "reload": 2.2, "reload_empty": 2.85, "auto": true, "pellets": 1, "spread": 0.022, "ads_spread": 0.004,
        "recoil": 0.70, "range": 220.0, "model": "res://assets/models_v03/gun_scarl_world.glb", "zoom_fov": 50.0,
        "scope": "2x", "recoil_v": 0.0125, "recoil_h": 0.0026, "climb": 0.05,
        "pattern": [-0.2, -0.4, -0.7, -0.9, -0.6, -0.8, -0.4, -0.6, -0.9, -0.7],
        "ads_time": 0.24, "bloom": 0.065, "falloff": [50.0, 100.0, 0.75], "sound": "shot_falcon", "reload_sound": "reload",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.303, "fore_frac": 0.610, "grip_y_frac": 0.544, "head_mult": 2.35, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_2x", "label": "2x Scope", "mesh": "attach_scope_2x", "model": "res://assets/models_v07/attach_scope_2x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "wasp": {"name": "P-Uzi", "kind": "SMG", "damage": 26.0, "interval": 0.048, "mag": 35, "base_mag": 25,
        "reload": 2.2, "reload_empty": 3.0, "auto": true, "pellets": 1, "spread": 0.028, "ads_spread": 0.012,
        "recoil": 0.45, "range": 95.0, "model": "res://assets/models_v03/gun_mp5_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.0062, "recoil_h": 0.0028, "climb": 0.03,
        "pattern": [0.4, 0.8, 0.5, -0.2, -0.7, -0.9, -0.5, 0.1, 0.6, 0.8],
        "ads_time": 0.16, "bloom": 0.045, "falloff": [25.0, 50.0, 0.50], "sound": "shot_smg", "reload_sound": "reload_smg",
        "view_scale": 0.87, "view_rot_y": PI / 2.0, "grip_frac": 0.317, "fore_frac": 0.610, "grip_y_frac": 0.465, "head_mult": 1.8, "limb_mult": 0.95, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}]},
    "longshot": {"name": "P-AWM", "kind": "Sniper", "damage": 105.0, "interval": 1.85, "mag": 5, "base_mag": 5, "tdm_oneshot": true,
        "reload": 4.6, "reload_empty": 5.1, "auto": false, "pellets": 1, "spread": 0.05, "ads_spread": 0.0,
        "recoil": 2.6, "range": 450.0, "model": "res://assets/models_v03/gun_awm_world.glb", "zoom_fov": 18.0,
        "scope": "8x", "recoil_v": 0.064, "recoil_h": 0.008, "climb": 0.0,
        "pattern": [-1.0],
        "ads_time": 0.48, "bloom": 0.0, "falloff": [450.0, 451.0, 1.0], "sound": "shot_longshot", "reload_sound": "reload_bolt",
        "view_scale": 0.83, "view_rot_y": PI / 2.0, "grip_frac": 0.220, "fore_frac": 0.462, "grip_y_frac": 0.433, "head_mult": 2.5, "limb_mult": 0.6, "torso_mult": 1.43, "lower_mult": 1.235, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_8x", "label": "8x Scope", "mesh": "attach_scope_8x", "model": "res://assets/models_v07/attach_scope_8x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "buzzsaw": {"name": "P-249", "kind": "LMG", "damage": 45.0, "interval": 0.075, "mag": 100, "base_mag": 100,
        "reload": 7.1, "reload_empty": 8.2, "auto": true, "pellets": 1, "spread": 0.026, "ads_spread": 0.006,
        "recoil": 0.8, "range": 240.0, "model": "res://assets/models_v03/gun_lmg.glb", "zoom_fov": 50.0,
        "scope": "2x", "recoil_v": 0.0135, "recoil_h": 0.0048, "climb": 0.035,
        "pattern": [0.4, 0.9, 1.3, 0.9, 0.2, -0.5, -1.1, -1.3, -0.8, -0.2],
        "ads_time": 0.34, "bloom": 0.055, "falloff": [50.0, 100.0, 0.75], "sound": "shot_lmg", "reload_sound": "reload_heavy",
        "view_scale": 0.83, "view_rot_y": PI / 2.0, "grip_frac": 0.262, "fore_frac": 0.540, "grip_y_frac": 0.453, "head_mult": 2.3, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_2x", "label": "2x Scope", "mesh": "attach_scope_2x", "model": "res://assets/models_v07/attach_scope_2x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Belt Box", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "grip", "type": "foregrip", "label": "Foregrip", "mesh": "attach_foregrip", "model": "res://assets/models_v07/attach_foregrip.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    # ---- v4.0 categories: mid sniper / DMR / SMG / pistol / pump /
    # crossbow / melee (own names, metre models build_guns_v40.py) ----
    "ridge": {"name": "P-24", "kind": "Sniper", "damage": 88.0, "interval": 1.65, "mag": 5, "base_mag": 5,
        "reload": 3.8, "reload_empty": 4.3, "auto": false, "pellets": 1, "spread": 0.045, "ads_spread": 0.0,
        "recoil": 2.0, "range": 420.0, "model": "res://assets/models_v03/gun_ridge_world.glb", "zoom_fov": 20.0,
        "scope": "4x", "recoil_v": 0.048, "recoil_h": 0.005, "climb": 0.0, "pattern": [1.0],
        "ads_time": 0.40, "bloom": 0.0, "falloff": [420.0, 421.0, 1.0], "sound": "shot_ridge", "reload_sound": "reload_bolt",
        "view_scale": 0.83, "view_rot_y": PI / 2.0, "grip_frac": 0.30, "fore_frac": 0.56, "grip_y_frac": 0.45, "head_mult": 2.5, "limb_mult": 0.6, "torso_mult": 1.35, "lower_mult": 1.18, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_4x", "label": "4x Scope", "mesh": "attach_scope_4x", "model": "res://assets/models_v07/attach_scope_4x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}]},
    "kite": {"name": "P-SKS", "kind": "DMR", "damage": 58.0, "interval": 0.28, "mag": 20, "base_mag": 10,
        "reload": 2.6, "reload_empty": 3.1, "auto": false, "pellets": 1, "spread": 0.030, "ads_spread": 0.002,
        "recoil": 1.1, "range": 320.0, "model": "res://assets/models_v03/gun_kite_world.glb", "zoom_fov": 26.0,
        "scope": "4x", "recoil_v": 0.030, "recoil_h": 0.004, "climb": 0.02, "pattern": [0.4, 0.8, 0.6, 0.9],
        "ads_time": 0.30, "bloom": 0.03, "falloff": [90.0, 180.0, 0.78], "sound": "shot_dmr", "reload_sound": "reload",
        "view_scale": 0.84, "view_rot_y": PI / 2.0, "grip_frac": 0.31, "fore_frac": 0.63, "grip_y_frac": 0.45, "head_mult": 2.4, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_4x", "label": "4x Scope", "mesh": "attach_scope_4x", "model": "res://assets/models_v07/attach_scope_4x.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "hornet": {"name": "P-UMP", "kind": "SMG", "damage": 27.0, "interval": 0.045, "mag": 35, "base_mag": 25,
        "reload": 2.0, "reload_empty": 2.8, "auto": true, "pellets": 1, "spread": 0.026, "ads_spread": 0.011,
        "recoil": 0.42, "range": 95.0, "model": "res://assets/models_v03/gun_hornet_world.glb", "zoom_fov": 56.0,
        "scope": "reddot", "recoil_v": 0.0058, "recoil_h": 0.0026, "climb": 0.028, "pattern": [0.3, 0.7, 0.4, -0.3, -0.8, -0.5, 0.2],
        "ads_time": 0.15, "bloom": 0.042, "falloff": [25.0, 50.0, 0.52], "sound": "shot_smg", "reload_sound": "reload_smg",
        "view_scale": 0.87, "view_rot_y": PI / 2.0, "grip_frac": 0.33, "fore_frac": 0.65, "grip_y_frac": 0.52, "head_mult": 1.8, "limb_mult": 0.95, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "pistol": {"name": "P-92", "kind": "Pistol", "damage": 34.0, "interval": 0.16, "mag": 15, "base_mag": 12,
        "reload": 1.7, "reload_empty": 2.1, "auto": false, "pellets": 1, "spread": 0.024, "ads_spread": 0.008,
        "recoil": 0.55, "range": 120.0, "model": "res://assets/models_v03/gun_pistol_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.016, "recoil_h": 0.003, "climb": 0.03, "pattern": [0.3, 0.6, 0.4, 0.7],
        "ads_time": 0.14, "bloom": 0.05, "falloff": [30.0, 70.0, 0.55], "sound": "shot_pistol", "reload_sound": "reload_smg",
        "view_scale": 0.88, "view_rot_y": PI / 2.0, "grip_frac": 0.20, "fore_frac": 0.42, "grip_y_frac": 0.55, "head_mult": 2.0, "limb_mult": 0.8, "reserve": -1, "attachments": [{"slot": "optic", "type": "red_dot", "label": "Red Dot", "mesh": "attach_red_dot", "model": "res://assets/models_v07/attach_red_dot.glb"}, {"slot": "muzzle", "type": "suppressor", "label": "Suppressor", "mesh": "attach_suppressor", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Extended Mag", "mesh": "attach_ext_mag", "model": "res://assets/models_v07/attach_ext_mag.glb"}, {"slot": "laser", "type": "laser", "label": "Laser", "mesh": "attach_laser", "model": "res://assets/models_v07/attach_laser.glb"}]},
    "pump": {"name": "P-1897", "kind": "Shotgun", "damage": 22.0, "interval": 0.95, "mag": 5, "base_mag": 5,
        "reload": 3.0, "reload_empty": 5.0, "auto": false, "pellets": 9, "spread": 0.052, "ads_spread": 0.034,
        "recoil": 1.7, "range": 60.0, "model": "res://assets/models_v03/gun_pump_world.glb", "zoom_fov": 55.0,
        "scope": "reddot", "recoil_v": 0.042, "recoil_h": 0.004, "climb": 0.0, "pattern": [0.5, -0.5],
        "ads_time": 0.22, "bloom": 0.0, "falloff": [10.0, 26.0, 0.30], "sound": "shot_shotgun", "reload_sound": "reload_heavy",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.34, "fore_frac": 0.662, "grip_y_frac": 0.50, "head_mult": 1.5, "limb_mult": 0.6, "reserve": -1, "attachments": [{"slot": "muzzle", "type": "suppressor", "label": "Choke", "mesh": "attach_choke", "model": "res://assets/models_v07/attach_suppressor.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Bullet Loops", "mesh": "attach_bullet_loops", "model": "res://assets/models_v07/attach_ext_mag.glb"}]},
    "crossbow": {"name": "P-Crossbow", "kind": "Crossbow", "damage": 92.0, "interval": 2.4, "mag": 1, "base_mag": 1,
        "reload": 3.2, "reload_empty": 3.2, "auto": false, "pellets": 1, "spread": 0.04, "ads_spread": 0.0,
        "recoil": 0.8, "range": 160.0, "model": "res://assets/models_v03/gun_crossbow_world.glb", "zoom_fov": 22.0,
        "scope": "4x", "recoil_v": 0.018, "recoil_h": 0.002, "climb": 0.0, "pattern": [0.5],
        "ads_time": 0.34, "bloom": 0.0, "falloff": [60.0, 140.0, 0.72], "sound": "shot_crossbow", "reload_sound": "reload_bolt",
        "view_scale": 0.85, "view_rot_y": PI / 2.0, "grip_frac": 0.36, "fore_frac": 0.66, "grip_y_frac": 0.50, "head_mult": 2.5, "limb_mult": 0.7, "reserve": -1, "attachments": [{"slot": "optic", "type": "scope_4x", "label": "4x Scope", "mesh": "attach_scope_4x", "model": "res://assets/models_v07/attach_scope_4x.glb"}, {"slot": "mag", "type": "ext_mag", "label": "Quiver", "mesh": "attach_quiver", "model": "res://assets/models_v07/attach_ext_mag.glb"}]},
    "pan": {"name": "P-Pan", "kind": "Melee", "damage": 68.0, "interval": 0.62, "mag": 999, "base_mag": 999,
        "reload": 0.1, "reload_empty": 0.1, "auto": false, "pellets": 1, "spread": 0.06, "ads_spread": 0.06,
        "recoil": 0.3, "range": 2.4, "model": "res://assets/models_v03/gun_pan_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.010, "recoil_h": 0.004, "climb": 0.0, "pattern": [1.0, -1.0],
        "ads_time": 0.18, "bloom": 0.0, "falloff": [2.4, 2.5, 1.0], "sound": "melee_swing", "reload_sound": "weapon_switch",
        "view_scale": 0.90, "view_rot_y": PI / 2.0, "grip_frac": 0.06, "fore_frac": 0.30, "grip_y_frac": 0.50, "head_mult": 1.6, "limb_mult": 0.9, "reserve": -1, "attachments": []},
    "machete": {"name": "P-Machete", "kind": "Melee", "damage": 56.0, "interval": 0.48, "mag": 999, "base_mag": 999,
        "reload": 0.1, "reload_empty": 0.1, "auto": false, "pellets": 1, "spread": 0.06, "ads_spread": 0.06,
        "recoil": 0.25, "range": 2.6, "model": "res://assets/models_v03/gun_machete_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.008, "recoil_h": 0.004, "climb": 0.0, "pattern": [1.0, -1.0],
        "ads_time": 0.16, "bloom": 0.0, "falloff": [2.6, 2.7, 1.0], "sound": "melee_swing", "reload_sound": "weapon_switch",
        "view_scale": 0.90, "view_rot_y": PI / 2.0, "grip_frac": 0.10, "fore_frac": 0.35, "grip_y_frac": 0.50, "head_mult": 1.6, "limb_mult": 0.9, "reserve": -1, "attachments": []},
    "crowbar": {"name": "P-Crowbar", "kind": "Melee", "damage": 62.0, "interval": 0.55, "mag": 999, "base_mag": 999,
        "reload": 0.1, "reload_empty": 0.1, "auto": false, "pellets": 1, "spread": 0.06, "ads_spread": 0.06,
        "recoil": 0.28, "range": 2.5, "model": "res://assets/models_v03/gun_crowbar_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.009, "recoil_h": 0.004, "climb": 0.0, "pattern": [1.0, -1.0],
        "ads_time": 0.17, "bloom": 0.0, "falloff": [2.5, 2.6, 1.0], "sound": "melee_swing", "reload_sound": "weapon_switch",
        "view_scale": 0.90, "view_rot_y": PI / 2.0, "grip_frac": 0.20, "fore_frac": 0.48, "grip_y_frac": 0.85, "head_mult": 1.6, "limb_mult": 0.9, "reserve": -1, "attachments": []},
    "sickle": {"name": "P-Sickle", "kind": "Melee", "damage": 52.0, "interval": 0.42, "mag": 999, "base_mag": 999,
        "reload": 0.1, "reload_empty": 0.1, "auto": false, "pellets": 1, "spread": 0.06, "ads_spread": 0.06,
        "recoil": 0.22, "range": 2.4, "model": "res://assets/models_v03/gun_sickle_world.glb", "zoom_fov": 58.0,
        "scope": "reddot", "recoil_v": 0.007, "recoil_h": 0.004, "climb": 0.0, "pattern": [1.0, -1.0],
        "ads_time": 0.15, "bloom": 0.0, "falloff": [2.4, 2.5, 1.0], "sound": "melee_swing", "reload_sound": "weapon_switch",
        "view_scale": 0.90, "view_rot_y": PI / 2.0, "grip_frac": 0.16, "fore_frac": 0.34, "grip_y_frac": 0.10, "head_mult": 1.6, "limb_mult": 0.9, "reserve": -1, "attachments": []},
}

## Fitted attachments for a weapon (v0.7.0): Array of
## {slot, type, label, mesh, model[, fitted_in_body]}. `mesh` is the
## attach_* node inside the gun GLB; hide/show it to detach in preview.
static func attachments(id: String) -> Array:
    return get_data(id).get("attachments", [])

## Attachment types that exist as standalone GLBs (assets/models_v07/).
const ATTACHMENT_TYPES := ["red_dot", "scope_2x", "scope_4x", "scope_8x",
    "suppressor", "ext_mag", "foregrip", "laser"]

# ---------------- in-match attachments (v0.8.0) ----------------
# Selection = profile.attachments[weapon_id] (armory, inventory_data.gd):
#   scope  none|scope2|scope4        (scope8/red_dot accepted for future UI)
#   grip   none|vertical|angled      (vertical = foregrip mesh)
#   mag    standard|extended|quickdraw
#   muzzle none|compensator|suppressor
#   stock  none|tactical
#   laser  laser|none  (no armory slot yet; GS defaults it ON where the
#                       gun has a fitted laser mesh — see game_state.gd)
# attachment_effects() is pure: player.gd caches it per equipped gun,
# match.gd reads the shooter's copy for damage/range/sound. Scope "none"
# keeps the gun's fitted optic (red dot / 2x / 4x / 8x as built), so a
# default profile never strips a sniper of its zoom; an explicit scope
# choice sets that zoom level + sensitivity bucket instead.
const SCOPE_ZOOM_FOV := {"reddot": 50.0, "2x": 36.0, "3x": 29.0, "4x": 22.0, "6x": 17.0, "8x": 14.0}
const SCOPE_OPTION_BUCKET := {"scope2": "2x", "scope_2x": "2x", "2x": "2x",
    "scope3": "3x", "scope_3x": "3x", "3x": "3x",
    "scope4": "4x", "scope_4x": "4x", "4x": "4x",
    "scope6": "6x", "scope_6x": "6x", "6x": "6x",
    "scope8": "8x", "scope_8x": "8x", "8x": "8x",
    "red_dot": "reddot", "reddot": "reddot", "holo": "reddot"}
const BUCKET_OPTIC_TYPE := {"reddot": "red_dot", "2x": "scope_2x",
    "3x": "scope_2x", "4x": "scope_4x", "6x": "scope_4x",
    "8x": "scope_8x"}

## Extended-mag bonus rounds ON TOP of the TDM loadout mag. The TDM
## mag already IS the extended size (AR 30->40, UZI 25->35 fitted at
## spawn), so the armory "extended" choice adds nothing there -- it
## used to stack to 50/45/125 (v2.5.0 fix). Only bolt snipers gain:
## PUBG extended mag takes them 5 -> 7. Shotgun/LMG have no mag slot
## that grows the tube/belt.
static func ext_mag_bonus(id: String) -> int:
    if String(get_data(id)["kind"]) == "Sniper":
        return 2
    return 0

## Scope options this gun can equip (armory + in-match bag flow).
## PUBG attachment rules: 8x is sniper-only, the UZI/shotgun take a
## red dot at most, AR/LMG go to 4x. "iron" = optic removed.
static func scope_options(id: String) -> Array:
    match String(get_data(id)["kind"]):
        "Sniper":
            return ["iron", "red_dot", "holo", "scope2", "scope3",
                "scope4", "scope6", "scope8"]
        "SMG", "Shotgun", "Pistol":
            return ["iron", "red_dot", "holo"]
        "DMR", "Crossbow":
            return ["iron", "red_dot", "holo", "scope2", "scope3",
                "scope4", "scope6"]
        "Melee":
            return ["iron"]
        _:
            return ["iron", "red_dot", "holo", "scope2", "scope3", "scope4"]

## Child AR: har slot ke options gun-kind ke hisaab se (pehle armory
## har gun ko har option deta tha -- crossbow par compensator/laser,
## Uzi par 8x, pistol par stock; scope_options sirf HUD bag mein
## lagta tha, armory usay bhi bypass karta tha). PUBG usool: choke
## sirf shotgun, bullet loops shotgun/bolt-sniper, cheek pad
## sniper/DMR, crossbow par sirf optic, pistol par grip/stock nahi,
## LMG belt par mag slot nahi, bolt sniper par laser nahi.
## Pehla option hamesha default (iron/none/standard) hai.
static func attachment_options(id: String, slot: String) -> Array:
    var kind := String(get_data(id).get("kind", "AR"))
    if slot == "scope":
        return scope_options(id)
    if kind == "Melee":
        return ["standard"] if slot == "mag" else ["none"]
    match slot:
        "grip":
            match kind:
                "Crossbow", "Pistol":
                    return ["none"]
                "Shotgun":
                    return ["none", "vertical", "half", "light"]
                "Sniper":
                    return ["none", "thumb", "light", "angled"]
                _:
                    return ["none", "vertical", "angled", "thumb",
                        "half", "light"]
        "mag":
            match kind:
                "Crossbow", "LMG":
                    return ["standard"]
                "Shotgun":
                    return ["standard", "quickdraw"]
                _:
                    return ["standard", "extended", "quickdraw",
                        "ext_quickdraw"]
        "muzzle":
            match kind:
                "Crossbow":
                    return ["none"]
                "Shotgun":
                    return ["none", "choke", "suppressor",
                        "flash_hider"]
                "Pistol":
                    return ["none", "suppressor", "flash_hider"]
                _:
                    return ["none", "compensator", "muzzle_brake",
                        "flash_hider", "suppressor"]
        "stock":
            match kind:
                "Crossbow", "Pistol":
                    return ["none"]
                "Shotgun":
                    return ["none", "bullet_loops", "tactical"]
                "Sniper":
                    return ["none", "cheek_pad", "bullet_loops",
                        "tactical"]
                "DMR":
                    return ["none", "cheek_pad", "tactical"]
                _:
                    return ["none", "tactical"]
        "laser":
            match kind:
                "Crossbow", "Sniper":
                    return ["none"]
                _:
                    return ["none", "laser"]
    return ["none"]

## Selection ko kind rules par saaf karo: ghair-qanooni option default
## par wapas (stored purani choice / LAN guest / match override --
## teeno isi se guzrein taake mesh, fx aur armory hamesha mutabiq
## rahen). Scope "none" (fitted optic) qanooni rehta hai.
static func sanitize_selection(id: String, sel: Dictionary) -> Dictionary:
    var out := {}
    for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
        if not sel.has(slot):
            continue  # missing = caller ka default (fitted optic)
        var opts := attachment_options(id, slot)
        var want := String(sel.get(slot, ""))
        if slot == "scope" and want == "none":
            out[slot] = "none"
        elif want in opts:
            out[slot] = want
        else:
            out[slot] = String(opts[0])
    return out

const SCOPE_OPTION_LABEL := {"iron": "Iron Sights", "red_dot": "Red Dot",
    "holo": "Holo Sight", "scope2": "2x Scope", "scope3": "3x Scope",
    "scope4": "4x Scope", "scope6": "6x Scope", "scope8": "8x Scope",
    "none": "Iron Sights"}

static func has_fitted(id: String, type: String) -> bool:
    for a in attachments(id):
        if String(a.get("type", "")) == type:
            return true
    return false

## Gameplay effects of a selection. Keys (all neutral by default):
## mag_bonus, reload_delta (s), recoil_mult, hip_spread_mult,
## ads_time_mult, damage_mult, range_mult, suppressed, sound_db_delta,
## zoom_fov (0 = fitted optic), scope_bucket ("" = fitted), laser,
## optic_type (mesh type to show; "" = fitted optic).
static func attachment_effects(id: String, sel: Dictionary) -> Dictionary:
    var fx := {"mag_bonus": 0, "reload_delta": 0.0, "reload_mult": 1.0,
        "recoil_mult": 1.0,
        "hip_spread_mult": 1.0, "ads_time_mult": 1.0, "damage_mult": 1.0,
        "range_mult": 1.0, "suppressed": false, "sound_db_delta": 0.0,
        "zoom_fov": 0.0, "scope_bucket": "", "laser": false,
        "optic_type": ""}
    var scope_opt := String(sel.get("scope", "iron"))
    if scope_opt in ["iron", "none"]:  # start simple, optic khud lagao
        # optic removed (hataya): iron-sight ADS, red-dot sensitivity
        # bucket, no optic mesh. "none" keeps the fitted optic.
        fx["scope_bucket"] = "reddot"
        fx["zoom_fov"] = 58.0
        fx["optic_type"] = "none"
    var bucket := String(SCOPE_OPTION_BUCKET.get(scope_opt, ""))
    if bucket != "":
        fx["scope_bucket"] = bucket
        fx["zoom_fov"] = float(SCOPE_ZOOM_FOV[bucket])
        fx["optic_type"] = String(BUCKET_OPTIC_TYPE[bucket])
    match String(sel.get("grip", "none")):
        "vertical", "foregrip":
            fx["recoil_mult"] *= 0.82  # vertical: recoil control
        "angled":
            fx["recoil_mult"] *= 0.92
            fx["ads_time_mult"] *= 0.85  # angled: faster ADS
        "thumb":
            fx["recoil_mult"] *= 0.90
            fx["ads_time_mult"] *= 0.92
            fx["hip_spread_mult"] *= 0.94
        "half":
            fx["recoil_mult"] *= 0.86
            fx["hip_spread_mult"] *= 1.05
        "light":
            fx["ads_time_mult"] *= 0.88
            fx["recoil_mult"] *= 0.97
    match String(sel.get("mag", "standard")):
        "extended", "ext_mag":
            # v3.1 (Omer rule, DAMAGE-MATH.md): the longer/heavier
            # extended magazine reloads SLOWER than standard on every
            # gun (+0.30 s swap); capacity only grows on bolt snipers
            # (5->7) because the TDM spawn mag already is extended-size
            # on AR/SMG. Standard (no ext mag) = kam reload time.
            fx["mag_bonus"] = ext_mag_bonus(id)
            fx["reload_delta"] += EXT_MAG_RELOAD_DELTA
        "quickdraw":
            fx["reload_mult"] = 0.55  # quickdraw only: -45% reload
        "ext_quickdraw":
            # Extended-quickdraw: capacity + reload x0.70
            fx["mag_bonus"] = ext_mag_bonus(id)
            fx["reload_mult"] = EXT_QD_RELOAD_MULT
    match String(sel.get("muzzle", "none")):
        "suppressor":
            # quieter + no minimap/compass dot (player.gd withholds the
            # audible-shot stamp), traded for damage + effective range
            fx["suppressed"] = true
            fx["damage_mult"] *= 0.95
            fx["range_mult"] *= 0.90
            fx["sound_db_delta"] -= 9.0
            fx["recoil_mult"] *= 0.96
        "compensator":
            fx["recoil_mult"] *= 0.88  # vertical recoil control
            fx["sound_db_delta"] += 1.5
        "muzzle_brake":
            fx["recoil_mult"] *= 0.84
            fx["hip_spread_mult"] *= 1.06
            fx["sound_db_delta"] += 2.5
        "flash_hider":
            fx["recoil_mult"] *= 0.96
            fx["sound_db_delta"] -= 2.0  # flash/signature kam
        "choke":
            fx["hip_spread_mult"] *= 0.78  # shotgun pellet tight
            fx["range_mult"] *= 1.12
    match String(sel.get("stock", "none")):
        "tactical":
            fx["recoil_mult"] *= 0.92
            fx["hip_spread_mult"] *= 0.95
            fx["ads_time_mult"] *= 0.94
        "cheek_pad":
            fx["recoil_mult"] *= 0.94
            fx["ads_time_mult"] *= 0.90  # sniper cheek weld, tez ADS
        "bullet_loops":
            fx["reload_mult"] *= 0.82  # shotgun shells haath par
    if String(sel.get("laser", "none")) in ["laser", "on", "equipped"] \
            and has_fitted(id, "laser"):
        fx["laser"] = true
        fx["hip_spread_mult"] *= 0.72  # laser: hip-fire accuracy
    return fx

## Magazine size with the selection's mag attachment.
static func mag_size(id: String, sel: Dictionary) -> int:
    return int(get_data(id)["mag"]) \
        + int(attachment_effects(id, sel)["mag_bonus"])

const EXT_MAG_RELOAD_DELTA := 0.30  # s, extended mag swap penalty
const EXT_QD_RELOAD_MULT := 0.70    # ext-quickdraw: -30% duration

## Reload seconds for the selection + magazine state (never < 0.6 s).
## ammo_left < 0 = unknown state (armory preview: tactical value).
## Tactical (rounds remain) is faster than empty/full on every gun --
## the empty reload adds the bolt/charge cycle (PUBG full vs tactical
## durations, DAMAGE-MATH.md). Shotgun loads per shell: break-open
## overhead 1.0 s + 1.0 s per missing shell (1 left = 2.0 s, empty =
## 3.0 s). Extended mag adds EXT_MAG_RELOAD_DELTA, ext-quickdraw
## multiplies the whole duration by EXT_QD_RELOAD_MULT.
static func reload_time(id: String, sel: Dictionary,
        ammo_left := -1) -> float:
    var d := get_data(id)
    var fx := attachment_effects(id, sel)
    var base := float(d["reload"])
    if String(d["kind"]) == "Shotgun" and ammo_left >= 0:
        var missing := maxi(1, mag_size(id, sel) - ammo_left)
        base = 1.0 + 1.0 * float(missing)
    elif ammo_left == 0:
        base = float(d.get("reload_empty", base))
    return maxf(0.6, (base + float(fx["reload_delta"]))
        * float(fx.get("reload_mult", 1.0)))

## One-in-the-chamber (PUBG Mobile 4.0 realistic reloading): a
## tactical reload on AR/SMG keeps the chambered round, so the gun
## holds mag+1. Empty reload, bolt, shotgun and belt LMG: no bonus.
static func chamber_bonus(id: String, ammo_left: int) -> int:
    if ammo_left > 0 and String(get_data(id)["kind"]) in ["AR", "SMG"]:
        return 1
    return 0

## Rounds in the gun after a completed reload from ammo_left.
static func reload_capacity(id: String, sel: Dictionary,
        ammo_left: int) -> int:
    return mag_size(id, sel) + chamber_bonus(id, ammo_left)

## ADS zoom FOV for the selection (fitted optic when scope is "none").
static func zoom_fov(id: String, sel: Dictionary) -> float:
    var z := float(attachment_effects(id, sel)["zoom_fov"])
    return z if z > 0.0 else float(get_data(id)["zoom_fov"])

## Sensitivity bucket for the selection (fitted optic when "none").
static func scope_bucket(id: String, sel: Dictionary) -> String:
    var b := String(attachment_effects(id, sel)["scope_bucket"])
    return b if b != "" else String(get_data(id)["scope"])

## Damage with attachment multipliers: suppressor damage cut plus its
## range tradeoff (falloff band pulled in by range_mult).
static func damage_for_fx(id: String, zone: String, dist: float,
        fx: Dictionary) -> float:
    var range_mult := float(fx.get("range_mult", 1.0))
    var eff_dist := dist / maxf(0.1, range_mult)
    var dmg := damage_for(id, zone, eff_dist) \
        * float(fx.get("damage_mult", 1.0))
    if bool(get_data(id).get("tdm_oneshot", false)):
        dmg = maxf(dmg, MAX_HP)  # AWM-class: one shot, any zone, TDM
    return dmg

const LOADOUT := ["viper", "bear", "falcon", "wasp", "hornet", "marksman", "ridge", "longshot", "kite", "twin", "pump", "pistol", "crossbow", "pan", "machete", "crowbar", "sickle"]
# v4.1 loadout (Omer): lobby mein max 4 primary + pistol + melee select,
# attachments lobby se. Match mein carry sirf 2 (selected + enemy weapon).
const PRIMARY_IDS := ["viper", "bear", "falcon", "wasp", "hornet",
    "marksman", "ridge", "longshot", "kite", "twin", "pump", "crossbow"]
const PISTOL_IDS := ["pistol"]
const MELEE_IDS := ["pan", "machete", "crowbar", "sickle"]
const LOADOUT_MAX_PRIMARY := 4

static func get_data(id: String) -> Dictionary:
    return DATA.get(id, DATA["viper"])

## v1.0.0 held-gun LOD model path: level 0 = fitted original,
## 1/2 = Blender-decimated copies in assets/models_v10/
## (~50-60% / ~25-35% tris, same attach_* node names + materials).
static func model_path(id: String, lod := 0) -> String:
    var base := String(get_data(id)["model"])
    if lod <= 0:
        return base
    return base.replace("models_v03/", "models_v10/") \
        .replace(".glb", "_lod%d.glb" % lod)

## Camera kick for the shot_index-th round of a burst (0-based).
## Returns Vector2(yaw_kick, pitch_kick) in radians; pitch is upward.
static func recoil_kick(id: String, shot_index: int) -> Vector2:
    var d := get_data(id)
    var pattern: Array = d["pattern"]
    var h := float(d["recoil_h"]) * float(pattern[shot_index % pattern.size()])
    var ramp := 1.0 + float(d["climb"]) * minf(float(shot_index), 14.0)
    return Vector2(h, float(d["recoil_v"]) * ramp)

## Measured burst pattern (v2.8.0 weapon-feel finish): cumulative view
## kick over `shots` rounds with no pull-down, degrees. pitch = total
## climb that stays in the view, yaw_net/yaw_min/yaw_max = horizontal
## drift envelope. Pure function of the table above -- the v28b
## harness prints this for every gun and asserts the class ordering
## (SMG < AR < AK < LMG climb, learnable one-sided drift phases).
static func burst_pattern(id: String, shots := 10, ads := true) -> Dictionary:
    var control := RECOIL_CONTROL_ADS if ads else RECOIL_CONTROL_HIP
    var yaw_control := RECOIL_YAW_ADS if ads else RECOIL_YAW_HIP
    var pitch := 0.0
    var yaw := 0.0
    var yaw_min := 0.0
    var yaw_max := 0.0
    for i in range(shots):
        var kick := recoil_kick(id, i)
        pitch += kick.y * control
        yaw -= kick.x * yaw_control
        yaw_min = minf(yaw_min, yaw)
        yaw_max = maxf(yaw_max, yaw)
    return {"pitch_deg": rad_to_deg(pitch), "yaw_net_deg": rad_to_deg(yaw),
        "yaw_min_deg": rad_to_deg(yaw_min), "yaw_max_deg": rad_to_deg(yaw_max)}

# ---------------- weapon feel (v2.3.0, PUBG comparison) ----------------
# Recoil control: fraction of the pattern kick that STAYS in the view
# (player pulls down against it); the rest is transient visual kick.
# ADS and hip climb near-equally in angle — ADS precision comes from
# spread, not from a weaker kick (was hip 0.55, a laser hip-spray).
const RECOIL_CONTROL_ADS := 0.72
const RECOIL_CONTROL_HIP := 0.70
const RECOIL_YAW_ADS := 0.80
const RECOIL_YAW_HIP := 0.75
# Spread bloom: per-shot add is the gun's "bloom" field. Decay only
# starts BLOOM_DELAY after the last shot — the old always-on decay
# (2.6/s) outran every gun's add rate, so bloom never accumulated.
const BLOOM_CAP := 0.75
const BLOOM_DELAY := 0.18
const BLOOM_DECAY := 2.6  # per second once the delay has passed
# v4.8 feel audit: was 1.6/s, so a capped bloom (0.75) needed
# 0.18 + 0.47 = 0.65 s to clear and still sat at +43% spread when the
# recoil pattern reset at 0.38 s. 2.6/s clears in 0.47 s total and is
# down to +23% at pattern reset -- burst, pause, re-engage reads PUBG.
# Scoped sway (4x/8x buckets): slow figure-8, radians at full ADS.
const SWAY_PITCH := 0.0016
const SWAY_YAW := 0.0022
const SWAY_PERIOD := 4.2  # s per breath cycle
const BREATH_HOLD_MAX := 4.0  # s of held breath before forced exhale
const BREATH_SWAY_MULT := 0.12  # sway while holding breath
const EXHALE_SWAY_MULT := 2.2  # sway during the forced exhale
const EXHALE_TIME := 1.2

## Spread multiplier over the gun's base cone (player.gd feeds live
## state; match.gd multiplies data spread/ads_spread by the result).
## PUBG shape: bloom + movement widen, crouch/prone tighten, airborne
## is wild, laser/stock (hip_mult) only helps from the hip.
static func spread_mult_for(bloom: float, h_speed: float, ads: bool,
        stance: String, airborne: bool, hip_mult: float) -> float:
    var m := 1.0 + bloom
    m += clampf(h_speed / 6.6, 0.0, 1.0) * (0.25 if ads else 0.55)
    if airborne:
        m += 1.1
    if stance == "crouch":
        m *= 0.75
    elif stance == "prone":
        m *= 0.55
    if not ads:
        m *= hip_mult
    return m

## Base spread cone (radians) at an ADS blend 0..1 (v4.8): hip cone
## lerps to the ADS cone as the gun raises, so precision arrives with
## the sight picture instead of on the press frame.
static func effective_spread(id: String, ads_blend: float) -> float:
    var d := get_data(id)
    return lerpf(float(d["spread"]), float(d["ads_spread"]),
        clampf(ads_blend, 0.0, 1.0))

## Muzzle-flash size by class (player.gd suppressed puff; the big
## additive flash lives in fx_effects.gd).
static func flash_scale(id: String) -> float:
    match String(get_data(id)["kind"]):
        "Sniper", "Shotgun":
            return 1.5
        "SMG", "Pistol":
            return 0.8
        "Melee", "Crossbow":
            return 0.0
        "LMG":
            return 1.2
        _:
            return 1.0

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
const TORSO_MULT := 1.10  # upper-chest coefficient
const LOWER_MULT := 0.95  # stomach/pelvis coefficient
# Armour damage-reduction by level (helmet and vest share the table).
const ARMOUR_REDUCTION := {0: 0.0, 1: 0.30, 2: 0.40, 3: 0.55}
const TDM_HELMET_LEVEL := 2
const TDM_VEST_LEVEL := 2
# ---- healing / regen (v3.1 research, DAMAGE-MATH.md) ----
# PUBG TDM: after 5 s without taking damage, health regenerates at
# 10 HP/s (10% of max per second) until full, draining the TDM boost
# gauge 1:1 (gauge: 50% at spawn, +50% per kill, +20% per assist,
# cap 100%). Mobile guides confirm the out-of-combat regen + ~5-6 s
# wait; the exact 5 s / 10 HP/s / gauge numbers are the published
# PUBG TDM rules. Classic meds for reference (our TDM med stock is a
# pace deviation in match.gd, see DAMAGE-MATH.md): bandage +10 HP
# cap 75 cast 4 s, first aid to 75 cast 6 s, med kit to 100 cast 8 s.
const REGEN_DELAY := 5.0        # s after last damage before regen
const REGEN_RATE := 10.0        # HP per second
const BOOST_GAUGE_SPAWN := 50.0 # % at spawn/respawn
const BOOST_GAUGE_KILL := 50.0
const BOOST_GAUGE_ASSIST := 20.0
const BOOST_GAUGE_MAX := 100.0

## Pure regen step: returns [new_hp, new_gauge]. No regen inside the
## delay window, at full HP, or with an empty gauge; gauge drains
## exactly the HP restored (cap MAX_HP).
static func regen_step(hp: float, gauge: float, now: float,
        last_damage_time: float, delta: float) -> Array:
    if hp >= MAX_HP or gauge <= 0.0 or delta <= 0.0 \
            or now - last_damage_time <= REGEN_DELAY:
        return [hp, gauge]
    var heal := minf(REGEN_RATE * delta, minf(gauge, MAX_HP - hp))
    return [hp + heal, gauge - heal]
# Frag grenade (post-armour values: a close frag kills through a Lv2 vest).
const GRENADE_COUNT := 2
const GRENADE_FUSE := 2.2        # s from throw (TDM pace; classic pin fuse is 5 s)
const GRENADE_THROW_SPEED := 20.0  # m/s (v1.3; ~22 m flat-aim, apex ~3.6 m)
const GRENADE_LETHAL_R := 3.5    # m: >=100 dmg inside this radius
const GRENADE_MODERATE_R := 8.5  # m: moderate damage out to here
const GRENADE_MAX_R := 10.0      # m: light damage out to here, none beyond
const GRENADE_SELF_MULT := 0.5

## Zone from hit height above the victim's feet (Player passes its
## head_height() and stance_top()). Standing (top 1.80): head >=1.42,
## torso/upper chest >=1.15, lower (stomach/pelvis) >=0.78, else limbs.
## Prone is horizontal, so height zones there are necessarily crude.
static func zone_for_height(hit_h: float, head_bottom: float, stance_top: float) -> String:
    if hit_h >= head_bottom:
        return "head"
    if hit_h >= stance_top * 0.64:
        return "torso"  # upper chest
    if hit_h >= stance_top * 0.43:
        return "lower"  # stomach / pelvis
    return "limbs"

static func zone_mult(id: String, zone: String) -> float:
    var d := get_data(id)
    match zone:
        "head":
            return float(d.get("head_mult", 2.35))
        "limbs":
            return float(d.get("limb_mult", 0.6))
        "lower":
            return float(d.get("lower_mult", LOWER_MULT))
        _:
            return float(d.get("torso_mult", TORSO_MULT))

## Armour reduction that applies to a zone (never stacks helmet+vest).
## Helmet covers head; vest covers upper+lower torso; limbs are bare.
static func armour_reduction(zone: String, helmet_level := TDM_HELMET_LEVEL,
        vest_level := TDM_VEST_LEVEL) -> float:
    match zone:
        "head":
            return float(ARMOUR_REDUCTION.get(helmet_level, 0.0))
        "torso", "lower":
            return float(ARMOUR_REDUCTION.get(vest_level, 0.0))
        _:
            return 0.0  # limbs are unarmoured

## Final HP removed by ONE bullet/pellet.
static func damage_for(id: String, zone: String, dist: float,
        helmet_level := TDM_HELMET_LEVEL, vest_level := TDM_VEST_LEVEL) -> float:
    var dmg := float(get_data(id)["damage"]) * zone_mult(id, zone) \
        * falloff_mult(id, dist) * (1.0 - armour_reduction(zone, helmet_level, vest_level))
    if bool(get_data(id).get("tdm_oneshot", false)):
        dmg = maxf(dmg, MAX_HP)
    return dmg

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

## v1.3 weapon-switch raise time by class (s). Firing/ADS unlock at 80%
## of the raise (player.gd _switch_until); the visual raise runs full.
## PUBG-like ordering: SMG fastest, LMG/sniper slowest.
static func switch_time(id: String) -> float:
    match String(get_data(id)["kind"]):
        "SMG", "Pistol", "Melee":
            return 0.45
        "DMR":
            return 0.60
        "Crossbow":
            return 0.70
        "AR":
            return 0.55
        "Shotgun":
            return 0.60
        "Sniper":
            return 0.75
        "LMG":
            return 0.90
        _:
            return 0.55

# ---------------- v5.7 hold postures (child H, Omer 12 Dec) ----------------
# Haath exact grip par: fore_y_off = support-hand centre height
# relative to the grip point (held metres), measured per model from
# the GLB cross-section at fore_frac (foregrip node AABB where fitted,
# else handguard/forestock underside centre; tools measurement
# 12 Dec). Was a uniform -0.038: P-Uzi/P-SKS/shotgun support hand sat
# 5-7 cm BELOW the handguard (latka), AR foregrip hand 2 cm high.
const FORE_Y_OFF := {"viper": -0.055, "bear": -0.054, "falcon": -0.054,
    "wasp": 0.038, "hornet": -0.005, "marksman": 0.000, "ridge": 0.005,
    "longshot": -0.005, "kite": 0.025, "twin": 0.005, "pump": 0.010,
    "crossbow": -0.035, "buzzsaw": -0.035, "pistol": 0.0, "pan": 0.0,
    "machete": 0.0, "crowbar": 0.0, "sickle": 0.0}

static func fore_y_off(id: String) -> float:
    return float(FORE_Y_OFF.get(id, -0.038))

## Per-class hold preset. Character space: x = character's right,
## y = up, z = forward. Callers convert (preview local = (-x,y,z),
## player local = (x,y,-z)). lobby_hand = where the RIGHT hand bone
## sits; lobby_along = that hand's position along the gun from the
## grip point (0 = pistol grip, +fore = forestock, negative = stock
## side); lobby_up = gun's top-side hint for roll. PUBG reference
## (12 Dec image research): sniper lobby = rifle resting on right
## shoulder, one hand on forestock, muzzle up-back; LMG = big gun
## hanging muzzle-down like a stick, hand gripping the top; pistol
## lobby = right hand up beside the head, muzzle up; SMG lobby =
## chest-high two-hand ready; AR/shotgun/DMR/crossbow lobby =
## diagonal across CHEST, stock high muzzle low, gun tight to torso
## (child J, Omer 12 Dec red-shirt AKM: waist-flat = aagay shift lagta tha). Match: two-hand
## ready/carry (heavy classes lower), pistol/melee single-hand.
static func hold_preset(id: String) -> Dictionary:
    var kind := String(get_data(id).get("kind", "AR"))
    var p := {"kind": kind, "two_hand": true, "lobby_mode": "two",
        "lobby_dir": Vector3(-0.88, -0.38, 0.28),
        "lobby_hand": Vector3(0.19, 1.24, 0.11),
        "lobby_up": Vector3.UP, "lobby_along": 0.0,
        # child AF fore-reach: measured char4 left shoulder
        # (-0.19,1.56) + arm ~0.50 m; old stand fore point sat
        # 0.53 m away (Viper lh_fore 0.032-0.047, reach-clamped,
        # elbow locked). Gun qareeb/centre + muzzle angled in --
        # same fix AB gave snipers, now AR/DMR/shotgun default.
        "stand_dir": Vector3(-0.24, -0.12, 0.96),
        "stand_hand": Vector3(0.11, 1.31, 0.02),
        "run_dir": Vector3(-0.50, -0.24, 0.83),
        "run_hand": Vector3(0.12, 1.27, 0.06),
        "sprint_dir": Vector3(-0.55, -0.48, 0.68),
        "sprint_hand": Vector3(0.15, 1.14, 0.14),
        "carry_up": Vector3.UP}
    match kind:
        "SMG":
            p["lobby_dir"] = Vector3(-0.84, -0.24, 0.40)
            p["lobby_hand"] = Vector3(0.19, 1.24, 0.13)
            p["stand_dir"] = Vector3(-0.16, -0.12, 0.98)
            p["stand_hand"] = Vector3(0.14, 1.32, 0.08)
            p["run_dir"] = Vector3(-0.40, -0.22, 0.89)
            p["run_hand"] = Vector3(0.13, 1.26, 0.10)
        "Shotgun":
            p["lobby_hand"] = Vector3(0.19, 1.20, 0.11)
            p["stand_dir"] = Vector3(-0.20, -0.16, 0.97)
        "DMR":
            p["lobby_dir"] = Vector3(-0.88, -0.34, 0.30)
            p["lobby_hand"] = Vector3(0.19, 1.22, 0.11)
        "Crossbow":
            p["lobby_dir"] = Vector3(-0.86, -0.30, 0.34)
            p["lobby_hand"] = Vector3(0.19, 1.18, 0.12)
            # child AF: lh_fore was 0.052 (fore point 0.55 m from
            # left shoulder, reach-clamped)
            p["stand_dir"] = Vector3(-0.22, -0.12, 0.97)
            p["stand_hand"] = Vector3(0.12, 1.30, 0.04)
        "Sniper":
            p["two_hand"] = false
            p["lobby_mode"] = "shoulder"
            p["lobby_dir"] = Vector3(-0.55, 0.62, -0.56)
            p["lobby_hand"] = Vector3(0.25, 1.34, 0.20)
            p["lobby_up"] = Vector3(0.20, 0.35, 1.0)
            p["lobby_along"] = 1.0  # x fore_dist: hand on forestock
            # child AB fore-reach fix: gun qareeb + muzzle centre ki
            # taraf angled, warna lh_fore 0.05-0.08 m reh jata tha
            # (support hand forestock tak nahi pohanchta tha)
            p["stand_dir"] = Vector3(-0.24, -0.12, 0.96)
            p["stand_hand"] = Vector3(0.10, 1.26, 0.02)
            p["run_dir"] = Vector3(-0.44, -0.26, 0.86)
            p["run_hand"] = Vector3(0.10, 1.18, 0.08)
            p["sprint_dir"] = Vector3(-0.50, -0.42, 0.74)
            p["sprint_hand"] = Vector3(0.15, 1.13, 0.13)
        "LMG":
            p["two_hand"] = false
            p["lobby_mode"] = "stick"
            p["lobby_dir"] = Vector3(0.10, -0.97, 0.16)
            p["lobby_hand"] = Vector3(0.35, 1.06, 0.14)
            p["lobby_up"] = Vector3(0.0, 0.15, 1.0)
            p["lobby_along"] = -0.06  # hand over the top, stock above
            p["stand_dir"] = Vector3(-0.18, -0.12, 0.98)
            p["stand_hand"] = Vector3(0.12, 1.29, 0.02)
            p["run_dir"] = Vector3(-0.42, -0.24, 0.87)
            p["run_hand"] = Vector3(0.13, 1.24, 0.06)
            p["sprint_dir"] = Vector3(-0.30, -0.72, 0.62)
            p["sprint_hand"] = Vector3(0.24, 1.08, 0.18)
        "Pistol":
            p["two_hand"] = false
            p["lobby_mode"] = "pistol_up"
            p["lobby_dir"] = Vector3(0.06, 0.97, 0.20)
            p["lobby_hand"] = Vector3(0.33, 1.44, 0.14)
            # slide top toward shooter: gun right side faces out,
            # palm wraps grip from the right (child H wrist wrap)
            p["lobby_up"] = Vector3(0.0, 0.20, -1.0)
            p["stand_dir"] = Vector3(-0.02, -0.18, 0.98)
            p["stand_hand"] = Vector3(0.24, 1.22, 0.24)
            p["run_dir"] = Vector3(-0.10, -0.28, 0.95)
            p["run_hand"] = Vector3(0.22, 1.16, 0.24)
            p["sprint_dir"] = Vector3(-0.16, -0.45, 0.88)
            p["sprint_hand"] = Vector3(0.24, 1.10, 0.20)
        "Melee":
            p["two_hand"] = false
            p["lobby_mode"] = "melee"
            p["lobby_dir"] = Vector3(0.12, -0.72, 0.68)
            # child AF melee grip pose: old stand_hand (0.28,1.02)
            # sat 0.58 m from the right shoulder (arm ~0.50 m) --
            # IK reach-clamped, rh_grip 0.073-0.087, haath handle
            # se latka. Waist-ready haath ab reach ke andar hai.
            p["lobby_hand"] = Vector3(0.27, 1.08, 0.16)
            p["lobby_up"] = Vector3(0.0, 0.30, 1.0)
            p["stand_dir"] = Vector3(0.10, -0.55, 0.83)
            p["stand_hand"] = Vector3(0.24, 1.16, 0.18)
            p["run_dir"] = Vector3(0.08, -0.38, 0.92)
            p["run_hand"] = Vector3(0.24, 1.16, 0.20)
            p["sprint_dir"] = Vector3(0.05, -0.20, 0.98)
            p["sprint_hand"] = Vector3(0.25, 1.18, 0.18)
            p["carry_up"] = Vector3(0.0, 0.30, 1.0)
    for k in ["lobby_dir", "stand_dir", "run_dir", "sprint_dir"]:
        p[k] = (p[k] as Vector3).normalized()
    return p
