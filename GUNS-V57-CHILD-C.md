# TDM Arena v5.7 child C — gun hold / size / P- names (Omer feedback, 12 Dec)

No commit, no version bump. Character files (child A) and performance
files (child B) untouched. Models stay own procedural — no PUBG
ripped/leaked assets.

## Research read (PUBG hold)

- **Lobby/showcase:** rifle held **horizontally across the body** at
  waist/chest height, both hands on it, right hand on pistol grip at
  the right hip, left hand under the handguard, muzzle to the
  character's left, stock tucked at the right side.
- **Standing ready (TPP):** stock at the right shoulder, muzzle
  forward, barrel near-horizontal to slightly down (low ready),
  both hands, right index on trigger.
- **Running carry:** gun across the chest, muzzle forward-left and
  slightly down, both hands, stride bob; sprint lowers it into a
  diagonal carry.

## Hold pose — before → after (measured, P-47, dev_v57_guns)

Muzzle elevation (+ = up) / yaw from character forward:

| Pose | Before | After |
|---|---|---|
| Lobby | **+25.6° up**, yaw 69°, hand sep 0.381 m (hands off gun) | **−5.9°**, yaw 62°, hand sep 0.298 m = grip→fore-grip |
| Standing | −35.6° down-left diagonal, yaw 46° | **−7.5° low-ready forward**, yaw 3°, stock at right shoulder, grip (0.20, 1.33, −0.17) |
| Running | −28.9°, yaw 59° | **−12.2° chest carry**, yaw 22°, grip (0.17, 1.21, −0.21) + stride bob |
| Sprint | −33.3° mount | −28.1° mount (existing `_gun_kick` sprint pitch brings visual muzzle to ≈−6°) |

Implementation: lobby `character_preview.gd` (horizontal dir
(0.84, −0.10, 0.46), grip at right waist, left IK target at the
gun's real fore-grip distance, grip curl factors 1.25 both hands);
match `player.gd _align_gun_hands` carry targets blended by speed
(stand→run→sprint), right-hand IK plant on the grip point, support
IK firmed to 0.88, ADS/fire blend takes the gun onto the aim line,
reload/throw/crouch/prone keep prior behaviour. Heavy guns
two-hand, pistol/melee single-hand (verified pistol left IK 0.00).
Trigger finger: LifeRig curl spec already keeps right index loose
on the trigger ([0.18, 0.26, 0.14] vs full wrap for other fingers);
carry raises both hands' curl factor to 1.20. Honest gap: wrist
orientation/finger wrap visual is limited by the character hand rig
(child A area) — hand *positions* sit on grip/fore-grip points.

## Gun size

`view_scale` **1.0 → 0.90 for all 18 weapons** (uniform, relative
proportions unchanged; armory preview auto-fits by AABB so lineup
proportions untouched). Held lengths: P-47 0.887→**0.80 m**,
P-416 0.90→0.81 m, P-SCAR 0.89→0.80 m, P-Uzi 0.64→0.58 m,
P-98 1.11→1.00 m, P-AWM 1.25→1.13 m, P-249 1.04→0.94 m.
Fore-grip distance scales with it (P-47 0.305→0.275 m).

## P- display names (internal ids/save/LAN unchanged)

| id | was | now | real model basis |
|---|---|---|---|
| viper | AR-4 Viper | **P-416** | M416 |
| bear | AK-7 Bear | **P-47** | AK-47/AKM |
| falcon | SC-16 Falcon | **P-SCAR** | SCAR-L |
| wasp | UZ-9 Wasp | **P-Uzi** | Micro UZI |
| hornet | VZ-45 Hornet | **P-UMP** | UMP45 stats (mag 25→35); model Vector-type proportions |
| marksman | K-98 Marksman | **P-98** | Kar98K |
| ridge | M-24 Ridge | **P-24** | M24 |
| longshot | AW-300 Longshot | **P-AWM** | AWM |
| kite | DM-63 Kite | **P-SKS** | SKS-type DMR (build_guns_v40) |
| twin | DB-12 Twin | **P-686** | S686 over/under |
| pump | P-12 Pump | **P-1897** | S1897 (5 shells, 22×9) |
| pistol | P-9 Sidearm | **P-92** | P92 (dmg 34, mag 15) |
| crossbow | XB-1 Crossbow | **P-Crossbow** | Crossbow |
| buzzsaw | LMG-249 Buzzsaw | **P-249** | M249 |
| pan | Loha Pan | **P-Pan** | Pan |
| machete | Bara Machete | **P-Machete** | Machete |
| crowbar | Loha Crowbar | **P-Crowbar** | Crowbar |
| sickle | Tez Sickle | **P-Sickle** | Sickle |
| grenades | Frag/Smoke/Stun Grenade, Molotov | **P-Frag / P-Smoke / P-Stun Grenade, P-Molotov** | base items + killfeed + pickup label + bag line; skin/finish names unchanged |

Changed everywhere display reads from: `Weapons.DATA name`
(armory, HUD slots/label, bag, loadout line, killfeed, rack labels,
lobby roster), `WeaponSkins.GUN_SHORT` (FIREARMS inventory),
hardcoded P-249 strings (match pickup/announce, lobby tip/help/
settings note), grenade base names. Grep-verified: no old weapon
display names left in non-dev scripts (bot player names Falcon/
Viper and licence credits untouched).

## Exact models (boundary)

No ripped/leaked PUBG assets. Current models are own procedural
detail models (metre scale, attach_* nodes, skins, LODs). Free
candidate evaluated: "RETROFLESHED Arsenal: 128 FREE 3D Guns"
(itch.io) — AK-47/AKM, HK416D, SCAR-L etc, glTF, LODs, claimed free
for commercial games; **not integrated**: licence text must be
verified at source first, downloads are 168 MB+, and swapping would
need attach-node/skin/LOD/grip-frac rework per gun. Stein Games
Classic Weapons Pack is CC0 (AK-47, M700, 1911…) but FBX/high-poly/
no LODs and only 8 guns. Recommendation: keep procedural this
round; evaluate RETROFLESHED licence + one-gun spike next round if
Omer wants exact-shape models.

## Proof

- Harness `project/scripts/dev_v57_guns.gd` +
  `scenes/dev_v57_guns.tscn`: names/scale/lobby/stand/run/pistol
  checks **DONE fails=0** (`logs/v57-after.log`); before numbers in
  `logs/v57-before.log`.
- Screenshots 1920×1080: `screenshots/v57-after-lobby-p47.png`,
  `v57-after-stand-p47.png`, `v57-after-run-p47.png` (+ `-side`
  variants, `v57-before-*` for comparison),
  `v57-after-armory-names.png`.
- Import exit 0, 0 ERROR lines (`logs/v57-import.log`).
- Touch harness **64/64** (`logs/v57-touch.log`).
- Sim target=3 **FINAL 2-3, stuck 0**, exit 0 (`logs/v57-sim.log`).
- QA UI: reached **21 PASS / 0 FAIL** then hit the 500 s wall under
  parallel-child VM load (`logs/v57-qa-ui.log`) — coordinator to
  rerun when VM is free.
