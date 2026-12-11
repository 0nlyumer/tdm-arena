# TDM Arena — Movement vs PUBG (v1.3.0, comparison round 4)

Reference values are community-measured PUBG (PC wiki movement table +
PUBG Almanac mechanics data; PUBG Mobile does not publish exact speeds, and
its TDM pace is faster than classic BR). Our arena is 72×46 m, so we keep
PUBG *ratios* at a slightly faster TDM pace rather than copying BR numbers
1:1. Sources: pubg.fandom.com/wiki/Movement_Speed,
pubg.innerpulse.net/mechanics/

| Item | PUBG reference | Before (v1.2) | Now (v1.3) |
|---|---|---|---|
| Hip run | 4.7 m/s standing run | 4.3 | **4.7** |
| Sprint (rifle) | 6.01–6.3 m/s | 6.6 | **6.2**, gun lowered ~24° + sunk 5.5 cm (TPP), FPP hip drops 13 cm + tilt |
| Sprint break | firing/ADS breaks sprint | firing kept sprint | **firing or ADS breaks sprint** |
| ADS walk (red dot/2x) | ~2.2–2.5 m/s aiming | 2.6 | **2.35** |
| ADS walk (4x/8x) | slower, scoped | 2.6 | **1.6** |
| Crouch move | 3.4 crouch-run / 1.3 crouch-walk | 2.3 | **2.6** (crouch+ADS ×0.72 ≈ 1.7) |
| Prone crawl | 1.2 crawling (0.5 slow-crawl cap) | 1.3 | **1.1**, prone+ADS = stationary |
| Backpedal / strafe | ~70% backwards run, 52% backwards sprint | 100% all directions | **backpedal ×0.72, pure strafe ×0.88** |
| Peek move | lean slows movement | ×0.78 | **×0.72** |
| Peek lean angle | ~15–20° torso lean | 11.5° model / 8° gun | **16° model / 11.5° gun roll**, camera offset unchanged |
| Jump height | ~1.0 m | 0.89 m (v 5.0, g 14) | **1.00 m** (v 5.3, g 14), airtime 0.71→0.76 s |
| Air control | weak steering, momentum kept | accel lerp 3.5 (strong) | **2.2** |
| Landing recovery | brief weapon dip + slowdown | camera dip only | **speed ×0.55 for 0.20 s** (normal jump) / **0.38 s** (fall > 7.5 m/s), gun dips with camera |
| Reload + sprint | sprint cancels reload, jog reload OK | sprint+reload full speed | **sprint cancels reload (mag NOT refilled)**; jog/crouch reload unchanged |
| Weapon switch | ~0.5 s AR, slower sniper/LMG | instant fire, 0.30 s visual | **SMG 0.45 / AR 0.55 / shotgun 0.60 / sniper 0.75 / LMG 0.90 s** (`Weapons.switch_time`); fire+ADS unlock at 80% of raise |
| Grenade throw | high lob, long range, 5 s classic fuse | 17 m/s, ~16.8 m flat-aim, apex 2.7 m | **20 m/s, ~21.6 m flat-aim, apex 3.2 m**, fuse stays 2.2 s (TDM pace), arc preview matches |
| Head bob | subtle | 3.5 cm camera / 1.8–2.2 cm gun | **1.9 cm camera / 1.1–1.3 cm gun**, LifeRig head pitch 0.016→0.009 rad |

## Character (hands / joints)
- Finger grip pose (LifeRig): all finger joints now carry a base curl
  (0.52/0.62/0.38 rad) so hands wrap the pistol grip and fore-grip in
  close-up; right index stays loose on the trigger (0.20/0.30/0.18),
  thumbs wrap on a separate axis. Grip tightens in ADS/fire (1.0),
  ready 0.82, lobby 0.9, opens on death (0.25). Micro-fidget reduced.
- Support hand: fore-grip IK plant firmer at ready (0.55→0.72, ADS 0.92)
  and palm target 1.3 cm lower under the fore-grip, so the left elbow
  bends via IK instead of the clip arm floating; curled fingers wrap over.
- Firing hand: gun pulled 1.8 cm back into the palm (was pushed out).
- Elbow/knee: mocap clips + IK magnets already drive bend direction
  (left-arm magnet down/back; foot IK deliberately magnet-free after QA
  knee-twist). No procedural joint offsets added — honest limit: bend
  quality is still the mocap's, and there is no pelvis-drop foot IK.

## Honest gaps
- PUBG Mobile exact speeds are unpublished; ADS/peek/switch references are
  measured estimates, not official data.
- No vault/climb, no crouch-sprint (PUBG has 4.8 m/s crouch sprint —
  skipped: TDM arena cover is 1.1 m, crouch-sprint would break peek play),
  no walk (slow/quiet) stance, no sprint stamina (PUBG TDM has none either).
- Reload cancel is sprint-only; PUBG also cancels on some interactions
  (vehicle/heal) that don't exist here.
- Grenade range is flat-aim; aiming up still extends it, underhand throw
  not implemented.
- Bots use aligned speeds (run 4.9, sprint 6.2) but ignore landing
  recovery / switch lock / reload-cancel (they don't sprint-reload).

## v1.4.0 update (vault/climb + underhand + bot alignment)
| Item | Now (v1.4) |
|---|---|
| Vault | Jump toward crouch cover (1.1 m walls/sandbags/barrels/crates, top ≤1.25 m) mantles over it (~0.45 s, smoothstep arc, feet clear the top edge); clear landing beyond required, else climb onto |
| Climb | Top ≤1.45 m climbs onto it (~0.55–0.78 s): 1.3 m step crate → 2.6 m container roof in two mantles; walls/containers (2.6 m+) refuse |
| Vault rules | Cancels reload (mag kept) + cook, ADS off, no fire/switch/reload mid-vault, spread = airborne, soft landing (no recovery window); Jump→Land clip blend + procedural mantle pitch/tuck + gun lowered (no vault mocap clip exists) |
| Bots vault | Route/advance/cover-rush probe (0.28 s) + stuck-recovery: bots mantle cover on routes instead of detouring; verified route vault over the 1.1 m warehouse wall |
| Underhand throw | Aim down past ~17° while holding frag = underhand roll (cyan arc): flat 5.0–9.5 m/s by hold, low release, rolls out ~4–8 m (ground roll friction ~1.8/s, soft-impact restitution 0.22) |
| Throw strength | By hold: tap = 0.55 (overhand 11 m/s), ~1.1 s hold = 1.0 (20 m/s); fuse still cooks while holding, so full power costs fuse. Bots scale strength to target distance |
| Bot alignment | Landing recovery (×0.55, 0.20/0.38 s), sprint-cancels-reload, and weapon-switch lock (fire + ADS) now apply to bots exactly as to the player |

## v1.4 honest gaps
- Crouch-sprint: NOT added (skipped this round per instruction; arena
  cover is 1.1 m and crouch-sprint would break peek play). Note PUBG PC
  does have a crouch sprint — this is a design skip, not a parity claim.
- No vault mocap: Jump/Land blend + procedural pitch reads as a mantle
  but hands do not plant on the obstacle (no hand IK to the ledge).
- Vault trigger is jump-into-cover only (no auto-vault while sprinting,
  no vault from airborne, no sideways/backwards vault).
- Underhand is pitch-selected (aim down), no dedicated HUD toggle button;
  HUD files were out of scope this round.
- Bots vault when their path crosses cover; routes themselves were not
  re-authored to prefer vault shortcuts.
