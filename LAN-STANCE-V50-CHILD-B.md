# v5.0 child B — LAN remote stance sync + stance anim blend (12 Dec 2026)

Pre-existing gap closed: stance/slide never crossed the network, so a
crouching/prone/sliding guest read (and hit-tested) as standing with a
1.80 m capsule on the host and every other screen; the v3.5 remote
slide-pose inference was dead code because remote stance was never
crouch. Screenshot 1920×1080 (harness `project/scripts/dev_v50_shots.gd`
+ `scenes/dev_v50_shots.tscn`, save restored):
`screenshots/v50-remote-stance-lineup.png` (remote stand/crouch/prone/
slide puppets with live capsule-height boxes). Parallel character
files untouched. No commit/version.

## 1. Stance sync, host-validated (`match.gd`, `player.gd`)

Same shape as the v4.2 weapon sync:

- Guest stance/slide change → `net_stance_request(stance, sliding,
  seq)` to host. Host validates: sender owns the puppet
  (`peer_id == sender`, mode remote), stance ∈ {stand, crouch, prone},
  slide only as crouch, dead bodies only stand, no slide during
  countdown/match-over, slide re-entry cooldown 0.90 s (mirrors local).
  Reject → correction RPC with the host's actual stance.
- Host applies to its puppet, then the `_sync_stance()` poll
  broadcasts `net_player_stance(name, stance, sliding, seq)` on any
  change — this also covers the host human, bots (incl. countdown
  pose), headroom-cancelled rises, death and respawn resets.
- Sequence numbers guard the owner against stale echoes: a rapid
  stand→crouch toggle is not reverted by the earlier stand broadcast;
  a same-seq differing broadcast is a host correction and applies.
- Late joiner/reconnect: current stance of every player is sent on
  `net_roster_ready`; a mid-match spawn's stance on `net_spawn_ready`.
  Rematch clears all stance/slide bookkeeping.
- Slide policing on host: accepted provisionally (position replication
  lags the press), then force-ended (stays crouched, owner corrected)
  if after 0.45 s the fastest replicated speed never reached 2.0 m/s
  (stationary fake slide) or the slide runs past 1.25 s
  (0.85 s max slide + latency grace). No permanent low capsule.
- `Player.apply_remote_stance()` retargets the v4.9 capsule+virtual-eye
  glide with the owner's timing: slide entry over the 0.92 eye dip
  (0.275 s), slide exit→stand over the rise to 1.58 (0.347 s), plain
  changes over stance eye travel. Virtual eye target stays stance-based
  (crouch 1.12 mid-slide) exactly like the owner's `eye_pos()`, so host
  hit/LOS math matches the guest's shot-origin check. Headroom refusal
  inside `_apply_stance()` reverts stance and the poll rebroadcasts the
  actual value. Remote slide dust + pose now driven by the real flag;
  speed inference kept only as a packet-lag fallback.

## 2. Stance anim blend = glide duration (`player.gd`)

v4.9 honest gap: clip crossfade was a fixed 0.13–0.30 s on the press
frame while capsule+eye glided 0.19–0.54 s. Now
`stance_anim_blend_time(from, to, from_slide, to_slide)` returns the
eye-travel duration and `_stance_blend(default)` applies it on the
stance/slide change frame for crouch/prone/slide clips and stand-entry
locomotion/firing clips; inside one stance, locomotion swaps keep
their old blends. Body, capsule and eye now arrive together:

| Transition | Blend (was) |
|---|---|
| stand→crouch | 0.192 (0.13–0.20) |
| stand→prone | 0.429 (0.30) |
| crouch→prone | 0.238 (0.30) |
| prone→stand | 0.542 (0.18) |
| crouch→stand | 0.242 (0.18) |
| prone→crouch | 0.300 (0.13–0.20) |
| slide entry / exit→stand / exit→crouch | 0.275 / 0.347 / 0.105 (0.10) |

## Verify

- LAN 2-peer WebSocket harness (new `--v09=host-stance|client-stance`
  modes in `tests/lan_v09_test.gd`): **host 23/23, client 27/27**
  (`logs/v50-lan-host.log`, `logs/v50-lan-client.log`). Guest
  crouch/prone capsule+eye+head exact on host (1.15/1.12,
  0.70/0.55/0.45), rapid toggle settles, invalid prone+slide rejected
  + corrected, fake stationary slide force-ended at age 0.5 s
  (max_speed 0), real sprint slide seen on host + exit stand, host
  human crouch/prone/stand exact on client, bot-node prone broadcast,
  death-while-crouched → respawn stand synced both ways.
- Standalone harness: 21/21 (`logs/v50-shots.log`) — 9 blend numbers,
  remote apply glide first-frame (crouch 1.743, not instant),
  capsule/eye arrival, invalid/no-op refusal, slide entry/exit,
  prone→stand.
- QA UI 34/34 (`logs/v50-qa-ui.log`), touch 64/64
  (`logs/v50-touch.log`), sim seed 50 target 3 FINAL 1-3
  stuck_events=0 hold=0 still=0 (`logs/v50-sim.log`), import clean
  (`logs/v50-import.log`).
- First LAN attempt never launched the client (shell cwd) and the host
  harness crashed on the null guest; guard added, rerun clean above.
  Pre-existing `array_len`/surfaces errors in logs are the parallel
  character-mesh area, not these changes.

Files changed (mine): `project/scripts/match.gd`, `player.gd`,
`project/tests/lan_v09_test.gd` (stance modes), new harness
`dev_v50_shots.gd/.tscn`, screenshot v50-remote-stance-lineup, logs
v50-*, this doc.

## Honest gaps

- ADS/peek still do not sync over LAN (pre-existing; scope glint uses
  the stationary-remote heuristic).
- Stance requests are reliable-ordered per peer, but a stance change
  made while the guest's match node is still building (join race) is
  only converged by the roster-ready stance snapshot, same as weapon.
- Slide speed policing trusts replicated position (owner authority,
  pre-existing): a teleport-cheating guest can still fake slide speed;
  duration/cooldown caps bound the gain to the crouch capsule.
- Anim blend matches glide duration, but clip-internal root motion
  (mocap crouch/prone root heights) is still eased by the existing
  ground-y lerp, not retimed per clip.
