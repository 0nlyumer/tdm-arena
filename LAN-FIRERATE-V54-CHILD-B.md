# v5.4 child B — LAN host fire-rate token bucket (12 Dec 2026)

Closes the v5.3 honest gap: no host fire-rate/interval check
existed, so a cheat guest could dump a whole counted magazine
instantly and only then had to reload. Parallel character files
untouched by this child. No commit/version.

## Design: per-guest, per-weapon token bucket (`match.gd`)

- **Refill = weapon RPM exactly**: `1/interval` tokens/s, the same
  interval the guest trigger cooldown enforces (attachments never
  change it). Host wall-clock (`Time.get_ticks_msec`), refilled
  lazily per shot; a rejected shot stores the refilled state, so
  it neither gains nor loses refill credit. 0.001-token epsilon
  absorbs msec quantization only.
- **Burst capacity = `1 + floor(0.25 s / interval)`**: a legit
  trigger held through a ~250 ms network stall delivers its shots
  bunched on arrival; the allowance absorbs that bunch instead of
  eating legit rounds. Viper/Bear/Falcon 3, Wasp/Hornet 6,
  Buzzsaw 4, pistol 2. Slow guns (interval > 0.25 s:
  twin/kite/pump/bolt/crossbow/melee) stay capacity 1, so no
  instant double-tap exists where one shot is the whole threat.
  Legit sustained auto is frame-quantized slower than nominal
  interval on every auto gun, so the bucket never drains under a
  real trigger.
- **Placement**: in `net_shoot`, after the frozen/bad-dir/
  reloading/empty rejects — only otherwise-legal shots spend a
  token, so a flood during reload or on an empty mag does not
  drain the bucket. Melee is included (a flooded pan is still
  damage; ammo stays uncounted). Excess shots reject as
  `fire_rate` through the existing reject path: `net_shot_rejects`
  + new `net_rate_rejects` QA counter, throttled print, and the
  ammo correction resyncs the guest mag to counted rounds.
- **No resets**: buckets keyed node-name + weapon, never reset by
  switch/reload/death/respawn/rematch (elapsed-time refill covers
  all of them; respawn 2.5 s > every interval), so cycling
  weapons or dying cannot mint a fresh burst. Erased only in
  `_free_player_now` (peer left/replaced), so a reused node name
  starts clean. Host human and bots are authority-local with
  cooldowns enforced in `try_shoot`; only guest shots are bucketed.

## Reload races found by the harness, fixed on the way

Running the ammo regression under parallel-child CPU load exposed
three wall-clock-vs-physics reload races (all pre-existing v5.3
shapes, none fire-rate): the guest completion poll could land
between timer expiry and the physics refill frame and read as a
cancel, dropping the host ledger refill; a completion claimed
earlier than the 0.35 s grace cancelled the refill instead of
letting the host timer land it; and an expired-but-not-yet-
refilled puppet reload could be cancelled by the end request.
Fixes: expired-pending detection (`_reload_expired_pending` —
timer fields still set past expiry, unlike every cancel path)
counts as completion in the guest poll, finalizes in
`net_shoot`/end-request/end-broadcast paths, and an early
completion claim now keeps the host timer running (shots before
the grace window still reject as reloading, so an early claim
gains a cheat nothing). Harness reload checks now wait for the
refilled mag rather than timer expiry, and `_raw_shots` staging
fires at a legit pace (interval +15% +10 ms) with a separate
`_flood_shots` for cheat staging.

## Verify

- LAN 2-peer WebSocket harness (new `--v09=host-rate|client-rate`
  modes): **host 21/21, client 16/16**
  (`logs/v54-rate-lan-host.log`, `logs/v54-rate-lan-client.log`).
  Cheat flood 20 instant viper: exactly 3 accepted (counted
  40→37), 17 `fire_rate` rejects, guest mag corrected to 37.
  Legit held-trigger auto (touch_fire 1.2 s skyward): 13 shots,
  all accepted, zero new rate rejects, ledger 41→28 matches
  guest. Jitter bunch of 3 instant (= capacity) + 6 paced: all
  accepted, ledger 32. Pistol flood 8: 2 accepted, 6 rejected,
  mag corrected 15→13. Melee flood 5: 1 accepted, 4 rejected,
  ammo uncounted 999. Drain + raw switch-cycle pistol→viper +
  flood 6: all 6 rejected, ledger 29 — no fresh burst minted.
- LAN regressions: ammo host 34/34 client 31/31, reload 34/34 +
  29/29, stance 23/23 + 27/27, aim 30/30 + 26/26
  (`logs/v54-rate-lan-{ammo,reload,stance,aim}-*.log`). Aim and
  ammo needed reruns under parallel-child CPU contention
  (ADS-at-speed timing; the reload races above), green on rerun
  at lower load — same pattern as v5.3.
- QA UI 34/34 (`logs/v54-rate-qa-ui.log`), touch 64/64
  (`logs/v54-rate-touch.log`), sim seed 52 target 3 FINAL 0-3
  stuck_events=0 hold=0 still=0 (`logs/v54-rate-sim.log`; first
  run under load had stuck=1, rerun clean), import clean, 0
  script errors (`logs/v54-rate-import.log`).

Files changed (mine): `project/scripts/match.gd`,
`project/tests/lan_v09_test.gd` (rate modes, paced staging,
reload-wait robustness), logs v54-rate-*, this doc.

## Honest gaps

- Weapon-raise (`_switch_until`) still not policed host-side, so
  alternating two primaries lets each fire at its own RPM; the
  per-weapon bucket bounds each gun, not the pair. A strict
  raise check would reject the legit first shot after a switch
  (host raise ends one hop after the guest's) — needs its own
  grace design, out of scope here.
- Burst allowance is a bounded cheat window by design: up to
  capacity shots instant after idle (3 viper / 6 SMG / 2 pistol),
  then strict RPM. Long-term rate can never exceed the weapon's.
- Shot origin still not validated against puppet position
  (camera origin legitimately offsets in TPP); direction sanity
  only, unchanged from v5.3.
- A rate-rejected legit shot (jitter bunch beyond capacity,
  >250 ms stall mid-burst) is lost; its round is restored by the
  ammo correction, so the mag never desyncs, but the bullet does
  not land. That is the token-bucket tradeoff, sized at 250 ms.
