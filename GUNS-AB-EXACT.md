# Child AB — remaining guns exact + melee + sniper fore + finger camera (12 Dec, no commit/version)
Own procedural only. Q/X rounds ke baad baqi guns: P-416, P-SCAR,
P-UMP, P-686, P-92 + melee (pan/machete/crowbar/sickle).

## Kya badla
- **P-UMP identity rebuild (sab se bara)**: Vector-type galat tha.
  UMP45: skeleton folding stock extended, boxy polymer receiver,
  straight long .45 mag + paddle release, bara trigger-guard loop,
  vented handguard, front charging knob, rear drum + front ring
  sight, ambi selector. Body 0.64 → 0.70 m, grip/fore fracs wohi
  (0.33/0.65 AABB par sahi baithe), stand lh_fore 0.016.
- **P-92 identity rebuild**: generic polymer → Beretta 92: OPEN
  SLIDE (side rails neeche, exposed barrel strip), skeleton hammer,
  slide safety/decocker levers, rounded trigger guard, checkered
  grip panels + screws, lanyard loop, alloy dustcover.
- **P-686**: kala receiver galat tha — 686 Silver Pigeon = NICKEL
  engraved low-profile receiver (side plate, scroll medallion),
  schnabel forend, blued over/under barrels, walnut. Crude X-box
  checkering hata di (laces lagti thi).
- **P-SCAR**: asal FDE two-tone (halka upper, gehra lower/stock —
  ye mismatch hi SCAR identity hai), upper screw row, gas
  regulator, rail covers, eject cover + deflector.
- **P-416**: HK tells — rear DIOPTER DRUM sight (flip ears galat
  thay), taller upper, dust cover, ambi selector, bolt catch,
  quad-rail round vents, slimline stock + QD socket, vertical
  grip + finger ledge. Foregrip gap fix (2 cm latka tha, falcon bhi).
- **Melee detail/texture**: pan cast-iron tex + sloped wall +
  seasoned floor + rim lip + rivets + helper handle; machete
  clip point + fuller + wood scales + brass rivets; crowbar worn
  red paint tex + steel chips + bright claw/chisel; sickle
  serrated inner edge teeth + blade tex + turned wood handle.
- **Texture**: sab rebuilt guns/melee par X wala 512 value-noise
  (metal/poly/wood/tan/tan-light/nickel/cast-iron/blade/red).
  Note: 9 GLB size barha (kul ~3.4 → ~7.6 MB embedded 512 tex) —
  coordinator ETC2/trim dekh le, khaas melee.
- **Sniper fore preset** (`Weapons.hold_preset` Sniper): stand
  hand (0.18,1.29,0.09) → (0.10,1.26,0.02), stand_dir muzzle
  centre ki taraf (-0.24,-0.12,0.96); run bhi qareeb. Measured
  lh_fore: P-98 0.051 → **0.008**, P-AWM ~0.08 → **0.005**.
- **Finger visual proof camera sahi**: purana +x offset torso/
  backpack ke peeche se dekhta tha (X round mein body andar ghus
  gaya tha). Character +z face karta hai, gun world -x side par —
  camera ab target + (-0.78, 0.22, 0.58) front-right se.

## Proof
- Harness `dev_v59_gunsab` (1920, `--only=a,b` bhi): before/after
  armory+lobby+stand+handgrip+handfore, 11 guns —
  `screenshots/v59ab-{before,after}-*.png` (55+55)
- Compare (BEFORE upar / AFTER neeche, 1920 wide):
  `screenshots/v59ab-compare-{viper,falcon,hornet,twin,pistol,pan,machete,crowbar,sickle}.png`
  + `v59ab-compare-hands-{viper,longshot}.png`
  (`tools_src/make_compare_ab.py`)
- Stand measured after (2 runs, character rework se variance):
  viper lh_fore 0.035-0.047 (fore_dist 0.315, foregrip door hai —
  AR preset alag masla, is round mein nahi), falcon 0.014-0.019,
  hornet 0.016-0.030, twin 0.013-0.019, marksman 0.008,
  longshot 0.005-0.006; rh_grip ~0.02 sab two-hand, pistol 0.016.
  Melee rh_grip 0.075-0.083 (single-hand pose, mount se door —
  animation pose ka masla, model/grip_frac nahi; coordinator note).
- Blender rebuild 9 GLB exit 0; Godot import exit 0.
- Honest: stand/lobby/hand shots mein character parallel AA
  child ka mid-rework hai (helmet/limbs/hands gayab) — camera ab
  sahi side par hai aur gun/grip/forestock saaf dikhta hai, lekin
  finger-wrap ka asal visual proof AA ke baad coordinator rerun
  kare (`dev_v59_gunsab -- --tag=after`). Gun measurements +
  armory saaf hain. Import ek dafa AA parse-error se fail hua,
  unke fix ke baad 0 ERROR. 100% procedural se nahi hoga; licensed exact model
  (AKMN pending) sab se bara jump dega.
