# v5.1 child B — LAN ADS/peek sync (12 Dec 2026)

Pre-existing gap closed: ADS/peek never crossed the network, so a
guest aiming down a 4x/8x or leaning around cover read as hip-fire
upright on the host and every other screen, and scope glint used a
near-stationary-remote heuristic. Screenshot 1920×1080 (harness
`project/scripts/dev_v51_shots.gd` + `scenes/dev_v51_shots.tscn`,
save restored): `screenshots/v51-remote-ads-peek-lineup.png`
(remote hip / ADS 4x / peek R / peek L+ADS / crouch peek / prone
ADS). Parallel character files untouched. No commit/version.

## 1. ADS/peek sync, host-validated (`match.gd`, `player.gd`)

Same shape as the v5.0 stance sync:

- Guest ADS/peek change → `net_aim_request(ads, peek, seq)` to host
  (guest send throttle 40 ms, coalesced; peek quantized to 0.05 —
  human peek is exactly −1/0/1, bot lean values are coarser).
- Host validates: sender owns the puppet (`peer_id == sender`, mode
  remote), peek finite and |peek| ≤ 1, dead bodies neither aim nor
  lean, no ADS while sliding (local rule), no ADS during
  countdown/match-over, ADS cooldown after a speed force-end, and
  the held weapon must be a known id. Scope is never guest-claimed:
  glint derives the bucket host-side from the validated weapon +
  sanitized attachments, so a guest cannot fake a 4x/8x. Melee ADS
  is accepted (it zooms locally too; rejecting it would fight the
  owner's input) but never glints (reddot bucket). Reject →
  correction RPC with the host's actual aim.
- Rate limit: host processes at most one request per peer per 25 ms;
  excess dropped with a throttled (150 ms) correction so the sender's
  poll re-sends the latest state once the window opens. Host
  broadcasts are throttled to one per player per 33 ms (coalesced).
- Host applies to its puppet, then the `_sync_aim()` poll broadcasts
  `net_player_aim(name, ads, peek, seq)` on any change — this also
  covers the host human, bots (incl. countdown peek pose), death
  aim-clear and respawn resets.
- Sequence numbers + an unsent-change guard protect the owner: a
  stale echo is dropped, and an echo of the last sent aim arriving
  while a newer local change is still inside the throttle window no
  longer clobbers it (found live: rapid ADS-off/on + peek flip
  settled peek=−1; peek is a plain var, nothing restored it). The
  same latent clobber in the v5.0 stance echo got the same guard.
  A real correction backs the guest poll off 200 ms so a
  held-but-illegal aim cannot reject-loop at full rate.
- Late joiner/reconnect: current ADS/peek of every player is sent
  on `net_roster_ready`; a mid-match spawn's aim on
  `net_spawn_ready`. Rematch clears all aim bookkeeping.
- ADS-at-speed policing on host: local ADS caps move speed at
  2.35 m/s (scoped 1.6), so a puppet holding ADS while its
  replicated speed accumulates >0.60 s above 3.4 m/s (accumulate +
  slow decay; synchronizer jitter dips below the cap between
  updates and a strict continuous timer never fired) is force-ended
  with a 0.90 s ADS re-entry cooldown, owner corrected.
- `Player.apply_remote_aim()` sets ads/peek; the existing `_animate`
  path does the rest for every mode: aim clips + life-rig state,
  `_ads_blend` gun raise at the weapon's ads_time (ADS-out 1.5×),
  `_peek_smooth` body lean (0.28 rad stand/crouch, 0.10 prone) and
  gun roll. Peek stays visual-only by design (owner eye/capsule
  centred), so no hitbox change. `is_scoped()` now reads real ADS
  for remotes; the stationary heuristic is gone.
- Remote speed sample fix: first frame after spawn/respawn teleport
  no longer reads the spawn-position delta as ~100 m/s (could trip
  slide/ADS speed policing on a legal state).

## Verify

- LAN 2-peer WebSocket harness (new `--v09=host-aim|client-aim`
  modes in `tests/lan_v09_test.gd`): **host 30/30, client 26/26**
  (`logs/v51-lan-host.log`, `logs/v51-lan-client.log`). Guest ADS
  blend 1.00 + scoped (viper scope4) on host, peek R/L lean
  ∓0.28 rad exact, rapid toggle settles, invalid peek=2.5 rejected
  + corrected, ADS-while-sliding rejected, ADS-at-speed force-ended
  (`AIM_ADS_SPEED_END GuestAli speed=4.6`) + cooldown rejects +
  legit re-entry, 30-request flood rate-dropped and settles peek 0,
  host human ADS/peek and bot-node aim broadcast on client, death
  while ADS+peek clears aim, respawn reset synced both ways.
- Stance regression pair after the echo-guard change: host 23/23,
  client 27/27 (`logs/v51-lan-stance-*.log`).
- Standalone harness: 18/18 (`logs/v51-shots.log`) — apply
  changed/no-op/NaN-refused/clamped, blend glide (0.15 early → 1.00),
  lean sign/magnitude per stance, scoped-ADS glint eligibility,
  stationary scoped hip and red-dot ADS do not glint, ADS-out and
  peek-centre return.
- QA UI 34/34 (`logs/v51-qa-ui.log`), touch 64/64
  (`logs/v51-touch.log`), sim seed 51 target 3 FINAL 3-0
  stuck_events=0 hold=0 still=0 (`logs/v51-sim.log`), import clean
  (`logs/v51-import.log`).
- Harness iterations before green (all harness staging, no product
  change except the two noted): echo-clobber find above, fake-slide
  exit race (owner stand at 0.42 s vs host grace 0.45 s — either
  stance accepted), host/client timeline desync (ready-signal sync
  pad; two client crashes were the desync lobby transition with a
  freed lambda capture, guarded), sprint-into-cover killing the
  ADS-at-speed feed (cheat-style position feed instead).

Files changed (mine): `project/scripts/match.gd`, `player.gd`,
`project/tests/lan_v09_test.gd` (aim modes), new harness
`dev_v51_shots.gd/.tscn`, screenshot v51-remote-ads-peek-lineup,
logs v51-*, this doc.

## Honest gaps

- Reload state still does not sync, so the host cannot validate
  "no ADS while reloading" for a guest (local rule only); the
  visual cost is a raised gun during a remote reload, pre-existing.
- ADS-at-speed policing trusts replicated position (owner authority,
  pre-existing): a guest feeding legal-looking positions while
  sprinting locally is bounded by the same trust as slide policing.
- Peek lean is visual-only: the leaning head can visually clear
  cover while capsule/eye stay centred (owner-side design,
  unchanged); sync now makes every screen show the same lean.
- Aim requests are reliable-ordered per peer, but a change made
  while the guest's match node is still building (join race) is
  only converged by the roster-ready aim snapshot, same as stance.
