# v5.5 child B — LAN weapon-raise gate + shot-origin validation (12 Dec 2026)

Closes the two v5.4 honest gaps: alternating two guns let each
fire at its own RPM with no raise between them, and the claimed
shot origin was never validated against the puppet. Parallel
character files untouched by this child. No commit/version.

## Raise gate (`match.gd`, armed in `net_weapon_request`)

- An accepted guest switch that actually changes the held weapon
  arms a host deadline: no shot from that puppet until
  `Weapons.switch_time(weapon) * 0.8 - NET_RAISE_GRACE`, counted
  from host receipt of the switch request. `0.8` is the same
  raise unlock the guest enforces locally (`_switch_until`);
  grace is 0.15 s.
- Latency tolerance: a legit first shot (held/buffered trigger
  fires at the guest's raise end) reaches the host at raise-end
  plus one hop, while the switch request reached it one hop
  after the switch — the hop cancels, so the grace only absorbs
  the guest's switch-poll delay (one `_process` frame) plus hop
  jitter between the two packets. A stricter gate (full raise,
  no grace) would eat the legit first shot; this one does not
  (harness stage 2).
- Gate by class: SMG/pistol/melee 0.21 s, AR 0.29 s, DMR/shotgun
  0.33 s, crossbow 0.41 s, sniper 0.45 s, LMG 0.57 s. Every
  switch re-arms, so alternating cannot beat the raise — the
  pair's combined rate is bounded by the raises, not by two
  independent RPM buckets.
- Only an actual change arms it. A same-weapon request arms
  nothing, and host-granted equips (enemy-weapon drop,
  respawn/rematch viper) already hold the weapon when the
  guest's poll asks, so they arm nothing either — matching
  their instant local equip with no raise. Melee is gated too
  (switch-to-pan instant swing was the same hole).
- Placement in `net_shoot`: after frozen/bad-dir/reloading/
  empty, before the fire-rate token — a raise reject spends no
  token and no counted round, and the existing ammo correction
  resyncs the guest mag. Reason `raise`, QA counter
  `net_raise_rejects`, reject print carries `raise_left_ms`.
  State erased in `_free_player_now` like the fire buckets.

## Origin validation (`net_shoot`)

- Claimed origin farther than `NET_ORIGIN_MAX_DIST` (5.0 m) from
  the puppet's `eye_pos()` rejects as `origin` (counter
  `net_origin_rejects`, print carries `eye_dist`), same
  no-token/no-round/correction path.
- Bound derived from the camera rig, not guessed: TPP spring
  arm 2.85 m hip + shoulder/peek x offset up to 1.17 m puts the
  lens ≤3.09 m from the rig; the rig sits ≤~0.95 m from
  `eye_pos()` (peek x 0.38, `camera_height` setting up to
  +0.5 m the host never sees, stance eye-glide lag between
  guest camera and host virtual eye); the puppet position lags
  the shot by the 50 ms SyncPos interval plus hop jitter
  (~0.75 m at slide speed). Sum ~4.8 m, bound 5.0 m. ADS/FPP
  origins are far inside it.
- `resolve_shot` already resets an origin with no LOS from the
  eye back to the eye, so an in-bound origin still cannot shoot
  through a wall the eye cannot see past; the bound kills the
  map-wide teleport origin (shooting from behind the victim /
  across the map).

## Verify

- LAN 2-peer WebSocket harness (new `--v09=host-raise|client-raise`
  modes): **host 18/18, client 11/11**
  (`logs/v55-raise-lan-raise-host.log`,
  `logs/v55-raise-lan-raise-client.log`). Cheat alternating
  viper/pistol raw switch + instant shot ×3 pairs: all 6
  raise-rejected (`raise_left_ms` 209–290), counted 0, both mags
  full after corrections, zero rate rejects (gate before token).
  Legit switch pistol→viper with trigger held through the raise:
  10 auto shots from raise end, all accepted, zero new raise
  rejects, ledger 40→30 matches guest. Cheat far origin
  (+30 m, +10 m, eye_dist 31.16): 3 origin-rejected, ledger
  untouched, mag restored. Origin at eye+4.4 m accepted,
  eye+5.6 m rejected. Legit ADS real-camera-origin auto: 9
  shots, all accepted, no origin/raise rejects.
- LAN regressions: rate host 21/21 client 16/16, ammo 34/34 +
  31/31, reload 34/34 + 29/29, stance 23/23 + 27/27, aim 30/30 +
  26/26 (`logs/v55-raise-lan-{rate,ammo,reload,stance,aim}-*.log`).
  Aim failed twice under parallel-child CPU contention
  (ADS-at-speed timing, load ~3.1 on 1.5 CPUs — same pattern as
  v5.4) and passed on rerun at lower load; no aim code touched.
- QA: touch 64/64 (`logs/v55-raise-touch.log`), sim seed 52
  target 3 FINAL 3-0 stuck_events=0 hold=0 still=0
  (`logs/v55-raise-sim.log`), import clean, 0 script errors in
  all v55 logs (`logs/v55-raise-import.log`).

Files changed (mine): `project/scripts/match.gd`,
`project/tests/lan_v09_test.gd` (raise modes; rate switch-cycle
stage now expects the raise reason for its instant flood — same
ammo outcome), logs v55-raise-*, this doc.

## Honest gaps

- Grace is a bounded cheat window by design: a cheat first shot
  can land up to 0.15 s before the legit raise end (gate is
  raise-unlock minus grace). Alternating is still bounded by
  ~the raise per switch; it cannot reach two independent RPMs.
- A legit first shot after a >150 ms guest frame stall that
  delays the switch poll (or equivalent hop jitter between the
  switch and shot packets) can be raise-rejected; the round is
  restored by the ammo correction, the bullet is lost. Same
  tradeoff shape as the v5.4 burst window.
- Origin bound is a sphere, not a camera-model check: an origin
  offset up to 5.0 m from the eye in open LOS space is accepted
  (e.g. raised/sideways within sight of the eye). Tightening by
  ADS/peek state was rejected as fragile — aim/peek sync lag
  would false-reject legit hip shots fired the frame ADS drops.
  Direction is still only sanity-checked (finite, length ≥0.5);
  aimbot-style direction cheats are out of scope for LAN.
- Host human and bots remain authority-local (raise enforced in
  `try_shoot`); only guest shots are gated/validated.
