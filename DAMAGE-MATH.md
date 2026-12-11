# TDM Arena — Damage Math (v2.5.0 base + v3.1.0 slide/reload/heal round, 11 Dec 2026)

PUBG-Mobile-TDM-based calculation, implemented in `project/scripts/weapons.gd`
(`Weapons.damage_for / shots_to_kill / grenade_damage / scope_options`) and
applied in `match.gd:resolve_shot`. Our guns keep their original generic
names/models; only the numbers follow the researched equivalents.

**Honesty note:** Krafton does not publish an official damage table, and
community sources disagree slightly by patch (e.g. AKM 47/48/49, Kar98
75/79, AWM 105/120, M249 44/45/47). The set below is the most consistently
reported PUBG Mobile set; where sources split, the value that reproduces
the well-known TDM shots-to-kill was chosen. Sources at the bottom.

## The formula

```
damage = base_damage × zone_mult × falloff(distance) × (1 − armour_reduction_of_zone)
health = 100 HP, regenerates out of combat (TDM rule)
```

- **Armour:** everyone spawns with **Lv2 helmet + Lv2 vest** (TDM loadout,
  confirmed by multiple TDM guides). Reduction by level (helmet and vest
  share the table): Lv1 30%, **Lv2 40%**, Lv3 55%. Armour applies **per
  zone and never stacks**: helmet protects only the head, vest only the
  torso (upper + lower), **limbs are unarmoured**.
- **Hit zones** (from hit height vs stance; `Weapons.zone_for_height`):
  - `head` — class multiplier: AR ×2.35, LMG ×2.30, SMG ×1.80,
    bolt sniper ×2.50, shotgun ×1.50. (One calculator simplifies AR/SMG
    to ×2.3; the SMG ×1.8 is what reproduces the UZI's known 4-headshot
    STK vs Lv2 helmet, so ×1.8 stays.)
  - `torso` = upper chest ×1.10 (vest).
  - `lower` = stomach/pelvis ×0.95 (vest) — split out in v2.5.0; before,
    the whole torso used ×1.10.
  - `limbs` (arms/legs) ×0.60, SMG ×0.95 (SMGs keep most limb damage).
  - Standing thresholds: head ≥1.42 m, upper ≥1.15 m, lower ≥0.78 m.
    Prone is horizontal, so height zones there are necessarily crude.
- **AW-300 (AWM equivalent) one-shot rule:** in PUBG Mobile TDM the AWM
  kills in one shot **at any zone**, limbs included (documented TDM
  behaviour). Implemented as a 100-damage floor (`tdm_oneshot`).
- **Falloff:** full damage inside the first band, linear down to the floor
  multiplier at the second band, flat after. Bolt snipers: no falloff.
- **Bullets:** hitscan, first hit only — **no wall penetration**; walls,
  containers and teammates block the shot.

## Gun table (implemented values)

| Our gun | Equivalent | Base dmg | Interval | RPM | Mag base → TDM | Reload (tactical) | Reserve | Falloff band → floor |
|---|---|---|---|---|---|---|---|---|
| AR-4 Viper | M416 | 41 | 0.086 s | 698 | 30 → **40** | 2.1 s | ∞ | 50→100 m → ×0.75 |
| AK-7 Bear | AKM | 48 | 0.100 s | 600 | 30 → **40** | 2.3 s | ∞ | 45→95 m → ×0.72 |
| SC-16 Falcon | SCAR-L | 41 | 0.096 s | 625 | 30 → **40** | 2.2 s | ∞ | 50→100 m → ×0.75 |
| UZ-9 Wasp | Micro UZI | 26 | 0.048 s | 1250 | 25 → **35** | 2.2 s | ∞ | 25→50 m → ×0.50 |
| K-98 Marksman | Kar98K | 79 | 1.90 s | bolt | 5 → 5 (7 ext) | 4.0 s | ∞ | none |
| AW-300 Longshot | AWM | 105 | 1.85 s | bolt | 5 → 5 (7 ext) | 4.6 s | ∞ | none |
| DB-12 Twin | S686 | 24 × 9 pellets | 0.28 s | 2-shell | 2 → 2 | 2.0 s (1 shell) / 3.0 s (empty) | ∞ | 10→25 m → ×0.30 |
| LMG-249 Buzzsaw | M249 | 45 | 0.075 s | 800 | 100 → 100 | 7.1 s | ∞ | 50→100 m → ×0.75 |

Magazine/reload notes (v2.5.0):
- The TDM spawn mag **already is the extended size** (AR 40, UZI 35), as
  in PUBG TDM where guns come with attachments fitted. The armory
  "extended" choice therefore adds **nothing** on AR/SMG/shotgun/LMG —
  before v2.5.0 it stacked on top (40→50, 35→45, 100→125). Only bolt
  snipers grow, 5→7, matching the PUBG extended mag.
- "Quickdraw" = extended-quickdraw: same TDM capacity, reload −0.35 s
  (researched M416 2.1→1.9 s with QD fitted).
- Reload values are researched **tactical** reloads (rounds remaining).
  Full/empty reloads are longer in PUBG (UZI 3.1 s, M249 ~8.2 s); we do
  not model the empty-mag penalty. v2.5.0 raised sniper/shotgun/LMG
  reloads from TDM-pace guesses (3.6/3.8/2.8/5.0) to researched values
  (4.0/4.6/3.0/7.0).
- **Reserve ammo is unlimited (∞)** in TDM: spawn huts hold the guns and
  ammunition, respawn refills everything, and no source gives a finite
  per-player reserve count for TDM. HUD shows `mag / ∞`.

## Damage per hit & bullets-to-kill (100 HP, Lv2 helmet + Lv2 vest, close range)

| Gun | Head dmg / STK | Upper chest dmg / STK (TTK) | Lower dmg / STK | Legs/limbs dmg / STK |
|---|---|---|---|---|
| AR-4 Viper | 57.8 / **2** | 27.1 / **4** (0.26 s) | 23.4 / 5 | 24.6 / 5 |
| AK-7 Bear | 67.7 / **2** | 31.7 / **4** (0.30 s) | 27.4 / 4 | 28.8 / 4 |
| SC-16 Falcon | 57.8 / **2** | 27.1 / **4** (0.29 s) | 23.4 / 5 | 24.6 / 5 |
| UZ-9 Wasp | 28.1 / **4** | 17.2 / **6** (0.24 s) | 14.8 / 7 | 24.7 / 5 |
| K-98 Marksman | 118.5 / **1** | 67.7 / **2** (1.90 s) | 58.5 / 2 | 47.4 / 3 |
| AW-300 Longshot | 157.5 / **1** | 100 / **1** (TDM rule) | 100 / **1** | 100 / **1** |
| DB-12 Twin | 21.6/pellet / 5 pellets | 15.8/pellet / **7 pellets** = 1 shell | 13.7/pellet / 8 pellets | 14.4/pellet / 7 pellets |
| LMG-249 Buzzsaw | 62.1 / **2** | 29.7 / **4** (0.22 s) | 25.6 / 4 | 27.0 / 4 |

Checks against known PUBG behaviour: Kar98 one-taps a Lv2 helmet
(118.5 ≥ 100) but not Lv3 (79 × 2.5 × 0.45 = 88.9); AWM one-taps
anything in TDM; ARs need 4 upper-chest / 2 head vs Lv2; UZI needs
6 chest / 4 head; S686 one-shells at close range if ≥7 of 9 pellets
land on the upper chest. Note the UZI limb quirk: legs (24.7, STK 5)
die faster than chest (17.2, STK 6) because limbs are unarmoured and
SMGs keep 95% limb damage — that is real PUBG behaviour.

## Health / regen (TDM)

100 HP. Out of combat, HP regenerates (core TDM rule, every guide).
Implemented: **5 s after last damage, then 22 HP/s** to full
(`player.gd`). No official delay/rate is published; the delay matches
the commonly reported "hide a few seconds" feel and the rate is our
TDM-pace value. Meds (bandage +25 / medkit full) exist on top.

## Scope equip rules (v2.5.0)

`Weapons.scope_options(id)` follows PUBG attachment rules: 8x is
sniper-only, UZI/shotgun take red dot at most, AR/LMG go to 4x.
Equip/remove flow: armory (lobby) **and** in-match backpack panel
(scope row for the current gun, incl. "Iron Sights" = optic removed).
Selection persists to the profile; zoom FOV + sensitivity bucket +
optic mesh all follow. Known visual gap: the AW-300's 8x is baked into
the gun model (`fitted_in_body`), so removing it changes zoom/sens but
the mesh stays.

## Peek & stance movement (vs PUBG)

Researched PUBG speeds: sprint 6.3, run 4.7, crouch-run 3.4,
crawl 1.2 m/s; backpedal ~70% of run. Ours (`player.gd`, MOVEMENT.md):
sprint 6.2, run 4.7, crouch 2.6, prone 1.2 (v2.5.0, was 1.1),
ADS walk 2.35 (1.6 scoped 4x/8x), backpedal ×0.72, strafe ×0.88.
Crouch is deliberately between PUBG crouch-walk and crouch-run for
TDM pace. Peek: ~16° lean, camera shifts 0.38 m to the peek side,
sprint blocked while peeking; v2.5.0 strafe feel — strafing toward
the peek side ×0.90 speed (jiggle out), away ×0.62 (tuck back),
forward ×0.72. Stance transitions: eye-height glide crouch ~0.23 s /
prone ~0.45 s, capsule headroom-checked (no standing up under cover).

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
deviation, cooking is modelled as hold-to-cook).

## Sources (accessed 11 Dec 2026)

- TDM loadout Lv2 vest + Lv2 helmet, 4v4 first to 40, respawn protection,
  HP regenerates out of combat, attachments on spawn table, centre M249:
  http://gurugamer.com/mobile-games/guide-for-pubg-mobiles-team-deathmatch-mode-4843 ,
  https://GuruGamer.com/mobile-games/pubg-mobile-tdm-tips-and-tricks-a-quick-guide-for-the-warehouse-map-in-pubg-mobile-9279 ,
  https://www.digit.in/news/gaming/pubg-mobile-quick-look-at-the-upcoming-team-death-match-mode-48402.html
- AWM one-shot at any zone in PUBG Mobile TDM:
  https://en.namu.wiki/w/PUBG:%20BATTLEGROUNDS/%EC%95%84%EC%9D%B4%ED%85%9C
- Armour 30/40/55% by level, helmet=head only, vest=torso only, limbs bare:
  https://www.mas4games.com/en/news/pubg-mobile-weapon-damage-explained ,
  https://217g.com/en/tools/pubg-weapon-damage-ttk-calculator ,
  https://play.google.com/store/apps/editorial?id=mc_games_editorialevergreen_postinstall_pubg_equipment_pubg_mobile_gamehub_fcp&hl=en_US
- Body-part coefficients (head/neck/upper chest 1.1/stomach 0.95/upper
  limb 0.6, class head multipliers, formula order, armour never stacks):
  https://gamemapa.com/en/pubg/tools/damage-calculator/ ,
  https://igamingxp.com/pubg-weapon-damage-stats-complete-guide/ ,
  https://mmoauctions.com/news/pubg-weapon-stats-check-out-the-damage-charts ,
  https://217g.com/en/tools/pubg-weapon-damage-ttk-calculator
- Per-gun base damage / interval / mag (M416 41/0.086/30→40, AKM
  48/0.100/30→40, SCAR-L 41/0.096/30→40, UZI 26/0.048/25→35, Kar98
  79/1.9/5, AWM 105/1.85/5, S686 24×9/2, M249 45/0.075/100):
  https://www.pocketgamer.com/pubg-mobile/pubg-mobile-cheats-and-tips-full-list-of-every-weapon/ ,
  https://steamcommunity.com/sharedfiles/filedetails/?l=swedish&id=1599442673%2F1000 ,
  https://gamingpromax.com/pubg-mobile-micro-uzi/ ,
  https://kavogaming.com/pubg-weapons-in-depth-guide-the-best-weapons-to-use-in-pubg/
- Reload times (M416 2.1 s, 1.9 QD; AKM 2.3 s; UZI 2.2 tactical/3.1
  full; Kar98 4.0; AWM 4.6; S686 3.0; M249 ~7 tactical/8.2 full):
  https://Gurugamer.com/mobile-games/pubg-mobile-m416-vs-qbz-13402 ,
  https://steamcommunity.com/sharedfiles/filedetails/?l=swedish&id=1599442673%2F1000 ,
  https://pubgmobile.fandom.com/wiki/M249 ,
  https://gamingpromax.com/pubg-mobile-akm/
- Movement speeds (sprint 6.3, run 4.7, crouch-run 3.4, crawl 1.2,
  backpedal ratios, jump 1.0 m):
  https://pubg.fandom.com/wiki/Movement_Speed ,
  https://pubg.innerpulse.net/mechanics/
- HUD customization (drag buttons, layouts) as the PUBG pattern:
  https://play.google.com/store/apps/editorial?id=mc_games_editorialevergreen_postinstall_controls_pubg_mobile_gamehub_fcp&hl=en_US
- Frag lethal ≤3.5 m, moderate to 8.5 m, light to 10 m:
  https://www.pcgamesn.com/playerunknowns-battlegrounds/pubg-grenade-overhaul-update-14

## v3.1.0 — slide, reload timings/anims, damage verify, healing exact

### Slide (PUBG Mobile TDM/Arena)
Researched: slide is an Arena/TDM feature (0.16.0 slide setting;
disabled = Classic actions), triggered by **holding crouch while
running — longer hold, farther slide — and you can shoot freely
while sliding**; 1.0 Arena improvement: slide direction follows
your trajectory when it starts. Implemented (`player.gd`):
sprint/run (≥4.4 m/s) + crouch press/hold, or HUD slide button
(above jump, drag-customizable), burst **8.6 → 3.2 m/s** over
**0.42 s tap / 0.85 s held**, direction bends ≤0.62 rad/s toward
input, stance/capsule = crouch, camera dip to 0.92 m + roll + FOV
kick, dust particles, hip-fire free (spread ×1.35), ADS dropped,
reload cancelled (sprint-family), **jump cancels keeping
momentum**, prone cancels, **0.90 s cooldown**. Bots slide
occasionally on sprint advances/routes (not snipers/reloading).
No dedicated slide mocap in the clip set: slowed crouch clip +
lean-back/hips-drop procedural pose. Honest gap: pose is an
approximation, not a true legs-forward slide animation.

### Reload timings — tactical vs empty, extended vs standard
Sources split by platform/patch (PC wiki full/tactical durations:
M416/SCAR 3.1/2.4, AKM 2.9/2.25, UZI 3.0/2.2, S686 2.4/2.4,
M249 8.2/7.1; Mobile guides: M416 2.1, AKM 2.3, Kar98 4.0,
AWM 4.6, UZI 2.5 tac/3.1 full). Implemented set = Mobile tactical
values (the ones already in game) + empty penalty from the PC
full−tactical gap. **Extended mag reloads SLOWER than standard on
every gun (+0.30 s, Omer rule)** — note real PUBG extended mag is
capacity-only and ext-quickdraw is −30% duration (quickdraw-only
−60%, small mag); our "quickdraw" option is ext-quickdraw, so it
is **×0.70 duration** at TDM capacity. One-in-the-chamber (Mobile
4.0 realistic reloading): tactical reload on AR/SMG holds **mag+1**.

| Gun | Tactical | Empty | +Extended | Ext-QD (tac) | Chamber |
|---|---|---|---|---|---|
| AR-4 Viper | 2.10 | 2.75 | 2.40 | 1.47 | +1 |
| AK-7 Bear | 2.30 | 2.95 | 2.60 | 1.61 | +1 |
| SC-16 Falcon | 2.20 | 2.85 | 2.50 | 1.54 | +1 |
| UZ-9 Wasp | 2.20 | 3.00 | 2.50 | 1.54 | +1 |
| K-98 Marksman | 4.00 | 4.50 | 4.30 (7 rd) | 2.80 | — |
| AW-300 Longshot | 4.60 | 5.10 | 4.90 (7 rd) | 3.22 | — |
| DB-12 Twin | 2.00 (1 shell) | 3.00 (2 shells) | +0.30 | ×0.70 | — |
| LMG-249 Buzzsaw | 7.10 | 8.20 | 7.40 | 4.97 | — |

Shotgun = 1.0 s break-open overhead + 1.0 s per missing shell.
Reload animation per class (`player.gd` prop + hand IK): visible
magazine prop travels gun→pouch→mag-well in the support hand
(hand IK follows it), fitted ext-mag mesh hides while the mag is
out; shotgun loads one red shell per cycle; bolt snipers carry a
brass round to the breech during the bolt stroke. Gap: LOD1+ gun
meshes fold the mag into the body, so far bots show prop+hand
only; FPP has no visible hands (prop still travels).

### Damage verify (v3.1)
Re-checked against datamine-style calculators: body-part
coefficients head class-based (AR ×2.35, bolt ×2.50), upper chest
×1.10, stomach ×0.95, upper limb ×0.60 (SMG ×0.95), armour
30/40/55% per zone, never stacking — all already correct. One
real fix: **bolt snipers carry a ×1.30 torso class coefficient**
(Kar98 upper chest 112.9 no-armour = 79×1.10×1.30), so K-98
chest vs Lv2 is **67.7** (was 52.1) and stomach 58.5 (STK 2, was
3). AW-300 unchanged in effect (TDM one-shot floor). All other
STK rows unchanged; full table above. Neck/clavicle/hand-foot
sub-zones are not modelled (height zones only) — stated gap.

### Healing / regen exact (v3.1)
Published PUBG TDM rules: **after 5 s without damage, health
regenerates at 10 HP/s** (10% max/s) **draining the TDM boost
gauge 1:1 — gauge 50% at spawn, +50% per kill, +20% per assist,
cap 100%, no speed bonus**. Mobile guides confirm out-of-combat
regen with a ~5–6 s wait but publish no rate; the 5 s / 10 HP/s /
gauge set is the documented TDM system and is now implemented
(`Weapons.regen_step`, authority-side, kills/assists top the
gauge up, respawn resets to 50%). This replaces the old
5 s / 22 HP/s unlimited guess — healing is slower and finite
without kills, exactly as researched. Classic med reference:
bandage +10 HP cap 75 cast 4 s, first aid to 75 cast 6 s, med
kit to 100 cast 8 s, boost +40/+60/+100. Our in-match med stock
(3 bandages +25 / 1 medkit, 0.9 s cooldown, `match.gd`) remains
a **TDM-pace deviation** on top of regen — flagged for the
coordinator, not silently claimed as PUBG-exact.

### v3.1 sources (accessed 11 Dec 2026)
- Slide TDM hold-crouch/shoot-freely: https://gurugamer.com/pc-console/pubg-mobile-how-to-win-on-the-new-team-death-match-map-the-ruins-7983/amp , slide setting 0.16.0: https://www.gadgets360.com/games/news/pubg-mobile-update-v0-16-0-content-winter-festival-ragegear-mode-loadout-2147267 , Arena slide direction 1.0: https://www.pcquest.com/pubg-mobile-erangle-update-1-0-patch-notes-released-get/
- Reload full/tactical durations: https://pubg.fandom.com/wiki/M416 , https://pubg.fandom.com/wiki/AKM , https://pubg.fandom.com/wiki/SCAR-L , https://pubg.fandom.com/wiki/Micro_UZI , https://pubg.fandom.com/wiki/S686 , https://pubg.fandom.com/wiki/M249 ; Mobile Kar98 4.0/AWM 4.6: https://www.vcgamers.com/news/en/kar98-vs-awm-pubg-mobile/
- Mag attachments −30% ext-QD / −60% QD: https://pubg.fandom.com/wiki/Extended_QuickDraw_Mag_(Handgun,_SMG) , https://pubg.fandom.com/wiki/QuickDraw_Mag_(AR,_DMR,_S12K)
- One-in-the-chamber tactical +1 (Mobile 4.0): https://news.BITTOPUP.com/news/pubg-mobile-one-in-the-chamber-master-reload-discipline-to-lower-your-ttk-in-4.0
- Damage coefficients/formula: https://gamemapa.com/en/pubg/tools/damage-calculator/ , https://igamingxp.com/pubg-weapon-damage-stats-complete-guide/ , https://217g.com/en/tools/pubg-weapon-damage-ttk-calculator
- TDM regen 5 s / 10 HP/s / boost gauge: https://pubg.fandom.com/wiki/Game_Modes/Team_Deathmatch , https://www.pcquest.com/pubg-team-deathmatch-update-6-2/ ; Mobile TDM regen: https://www.digit.in/news/gaming/pubg-mobile-quick-look-at-the-upcoming-team-death-match-mode-48402.html/amp/
- Meds bandage/first-aid/med-kit: https://pubg.fandom.com/wiki/Bandage , https://GuruGamer.com/mobile-games/best-consumables-in-bgmi-18906
