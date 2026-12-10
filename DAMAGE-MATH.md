# TDM Arena — Damage Math (v0.5.0)

PUBG-Mobile-TDM-based calculation, implemented in `project/scripts/weapons.gd`
(`Weapons.damage_for / shots_to_kill / grenade_damage`) and applied in
`match.gd:resolve_shot`. Our guns keep their original generic names/models;
only the numbers follow the researched equivalents.

**Honesty note:** Krafton does not publish an official damage table, and
community sources disagree slightly by patch (e.g. AKM 47/48/49, Kar98
75/79, AWM 105/120). The set below is the most consistently reported
PUBG Mobile set; where sources split, the value that reproduces the
well-known TDM shots-to-kill was chosen. Sources at the bottom.

## The formula

```
damage = base_damage × zone_mult × falloff(distance) × (1 − armour_reduction_of_zone)
health = 100 HP, regenerates after 5 s without damage (TDM rule)
```

- **Armour:** everyone spawns with **Lv2 helmet + Lv2 vest** (TDM loadout).
  Reduction by level (helmet and vest share the table): Lv1 30%, **Lv2 40%**,
  Lv3 55%. Armour applies **per zone and never stacks**: helmet protects
  only the head, vest only the torso, **limbs are unarmoured**.
- **Hit zones** (from hit height vs stance): head / torso / limbs.
  - Head multiplier is per weapon class (table below): AR ×2.35, LMG ×2.30,
    SMG ×1.80, bolt sniper ×2.50, shotgun ×1.50.
  - Torso (chest coefficient) ×1.10.
  - Limbs ×0.60 (SMG ×0.90 — SMGs keep most of their limb damage).
  - Consequence worth knowing: an AR limb hit (41 × 0.60 = 24.6) hurts
    almost as much as an AR chest hit through a Lv2 vest (27.1), because
    the vest's 40% cut and the limb's 40% cut are the same size.
- **Falloff:** full damage inside the first band, linear down to the floor
  multiplier at the second band, flat after. Bolt snipers: no falloff.
  On our 72 × 46 m arena falloff only bites on cross-map AR/SMG/shotgun shots.
- **Bullets:** hitscan, first hit only — **no wall penetration**; walls,
  containers and teammates block the shot. Tracers leave the muzzle and
  land on the exact hit point. Spread: hip vs ADS values per gun, widened
  by movement/airborne/sustained fire, tightened crouch/prone (player.gd).
- **Ammo:** magazine = TDM loadout size (extended mag fitted, as in PUBG
  TDM), **reserve unlimited** (HUD shows ∞). Reload refills the mag.
- **Kill feed** shows attacker [gun ☠HS] victim. Headshot hitmarker +
  headshot sound on head hits. Optional floating damage numbers:
  setting key `damage_numbers` (default off, PUBG-style; toggle UI pending
  in settings screens).

## Gun table (implemented values)

| Our gun | Equivalent | Base dmg | Interval | RPM | Mag (TDM) | Reload | Falloff band → floor |
|---|---|---|---|---|---|---|---|
| AR-4 Viper | M416 | 41 | 0.086 s | 698 | 40 | 2.1 s | 50→100 m → ×0.75 |
| AK-7 Bear | AKM | 48 | 0.100 s | 600 | 40 | 2.3 s | 45→95 m → ×0.72 |
| SC-16 Falcon | SCAR-L | 41 | 0.096 s | 625 | 40 | 2.2 s | 50→100 m → ×0.75 |
| UZ-9 Wasp | Micro UZI | 26 | 0.048 s | 1250 | 35 | 2.0 s | 25→50 m → ×0.50 |
| K-98 Marksman | Kar98K | 79 | 1.90 s | bolt | 5 | 3.6 s | none |
| AW-300 Longshot | AWM | 105 | 1.85 s | bolt | 5 | 3.8 s | none |
| DB-12 Twin | S686 | 24 × 9 pellets | 0.28 s | 2-shell | 2 | 2.8 s | 10→25 m → ×0.30 |
| LMG-249 Buzzsaw | M249 | 45 | 0.075 s | 800 | 100 | 5.0 s | 50→100 m → ×0.75 |

## Damage per hit & shots-to-kill (100 HP, Lv2 helmet + Lv2 vest, close range)

| Gun | Chest dmg | Chest STK (TTK) | Head dmg | Head STK | Limb dmg | Limb STK |
|---|---|---|---|---|---|---|
| AR-4 Viper | 27.1 | **4** (0.26 s) | 57.8 | **2** | 24.6 | 5 |
| AK-7 Bear | 31.7 | **4** (0.30 s) | 67.7 | **2** | 28.8 | 4 |
| SC-16 Falcon | 27.1 | **4** (0.29 s) | 57.8 | **2** | 24.6 | 5 |
| UZ-9 Wasp | 17.2 | **6** (0.24 s) | 28.1 | **4** | 23.4 | 5 |
| K-98 Marksman | 52.1 | **2** (1.90 s) | 118.5 | **1** | 47.4 | 3 |
| AW-300 Longshot | 69.3 | **2** (1.85 s) | 157.5 | **1** | 63.0 | 2 |
| DB-12 Twin | 15.8 / pellet | **7 pellets** = 1 shell | 21.6 / pellet | **5 pellets** | 14.4 / pellet | 7 pellets |
| LMG-249 Buzzsaw | 29.7 | **4** (0.23 s) | 62.1 | **2** | 27.0 | 4 |

Checks against known PUBG behaviour: Kar98 one-taps a Lv2 helmet
(118.5 ≥ 100) but not Lv3 (79 × 2.5 × 0.45 = 88.9); AWM one-taps any
helmet; ARs need 4 chest / 2 head vs Lv2; UZI needs 6 chest; S686
one-shells at close range if ≥7 of 9 pellets land on the chest.

Mixed example (Viper): 1 head (57.8) + 2 chest (54.1) = 111.9 → kill in
3 bullets. 3 chest alone = 81.2 → target survives on 19 HP.

## Frag grenade

×2 per life. Damage is post-armour (a close frag kills through a Lv2 vest),
piecewise-linear through the researched bands; walls/containers block the
blast (line-of-sight check), teammates take no damage, thrower takes half.

| Distance from blast | Damage |
|---|---|
| 0 m | 130 |
| ≤ 3.5 m | 130 → 100 (lethal) |
| 3.5 – 8.5 m | 100 → 25 (moderate) |
| 8.5 – 10 m | 25 → 5 (light) |
| > 10 m | 0 |

Fuse 2.2 s from throw (TDM pace; classic-mode pin fuse is 5 s — deliberate
deviation, cooking is not modelled). Grenades bounce off walls, crates,
containers and players (substepped raycast, restitution ×0.42).

## Sources (accessed 11 Dec 2026)

- TDM loadout Lv2 vest + Lv2 helmet, 2 throwables, 40 kills:
  https://en.namu.wiki/w/%EB%B0%B0%ED%8B%80%EA%B7%B4%EB%9D%BC%EC%9A%B4%EB%93%9C%20%EB%AA%A8%EB%B0%94%EC%9D%BC/%ED%8C%80%20%EB%8D%B0%EC%8A%A4%EB%A7%A4%EC%B9%98
  and https://pubgmobile.helpshift.com/hc/en/3-pubg-mobile/faq/62-can-i-kill-opponents-with-throwables/?contact=1
- Armour 30/40/55% by level, helmet=head only, vest=torso only, limbs bare:
  https://www.mas4games.com/en/news/pubg-mobile-weapon-damage-explained ,
  https://217g.com/en/tools/pubg-weapon-damage-ttk-calculator ,
  https://play.google.com/store/apps/editorial?id=mc_editorialevergreen_post_install_pubg_mobile_equipment_now_fcp&hl=is
- Headshot multipliers by class (≈2.3 AR/SMG, 2.5 bolt), limb ≈60%
  (SMG higher), chest coefficient 1.1, formula order:
  https://217g.com/en/tools/pubg-weapon-damage-ttk-calculator ,
  https://gamemapa.com/en/pubg/tools/damage-calculator/ ,
  https://mmoauctions.com/news/pubg-weapon-stats-check-out-the-damage-charts
- Per-gun base damage / interval / mag (M416 41/0.086, AKM 48/0.100,
  SCAR-L 41/0.096, UZI 26/0.048, Kar98 79/1.9, AWM 105/1.85,
  S686 24×9/0.28, M249 45/0.075):
  https://www.how2shout.com/games/best-weapons-pubg-mobile-pc.html ,
  https://www.bluestacks.com/blog/game-guides/pubg-mobile-international-version/comprehensive-updated-weapons-guide-2019-en.html ,
  https://bittopup.com/article/PUBG-Mobile-2025-Weapon-Stats-Guide-Damage-Recoil-TTK-Analysis ,
  https://steamcommunity.com/sharedfiles/filedetails/?l=swedish&id=1599442673%2F1000
- Reload/mag with extended quickdraw (M416 40 rd, ~1.9–2.1 s; AKM slower):
  https://Gurugamer.com/mobile-games/pubg-mobile-m416-vs-qbz-13402 ,
  https://buffget.com/news/m416-vs-akm-in-pubg-mobile-2025-70-pro-pick-recoil
- Frag lethal ≤3.5 m, moderate to 8.5 m, light to 10 m:
  https://www.pcgamesn.com/playerunknowns-battlegrounds/pubg-grenade-overhaul-update-14 ,
  https://comicbook.com/gaming/news/pubg-update-14-molotov-cocktails-game-changes/
