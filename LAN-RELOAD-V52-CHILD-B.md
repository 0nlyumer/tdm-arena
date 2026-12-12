# v5.2 child B — LAN reload sync (12 Dec 2026)

Pre-existing gap closed (noted in LAN-ADS-PEEK-V51-CHILD-B.md):
reload state never crossed the network, so a reloading guest read
as hip-fire-ready on the host and every other screen, and the host
could not validate "no ADS while reloading". Screenshot 1920×1080
(harness `project/scripts/dev_v52_shots.gd` +
`scenes/dev_v52_shots.tscn`, save restored):
`screenshots/v52-remote-reload-lineup.png` (remote hip / reload
start / reload mid / crouch reload / prone reload /
switch-cancelled). Parallel character files untouched by this
child (character_look.gd changed 02:34 UTC by the parallel child).
No commit/version.

## 1. Reload start/end sync, host-validated (`match.gd`, `player.gd`)

Same shape as the v5.0 stance / v5.1 aim sync:

- Guest reload start/end change → `net_reload_request(reloading,
  weapon_id, ammo_left, seq)` to host. The guest poll
  (`_sync_reload`) runs before stance/aim in `_process`, so a
  reload-end + buffered-ADS pair reaches the host in that order
  and the ADS request does not hit a still-reloading puppet.
- Host validates start: sender owns the puppet, weapon known and
  == held weapon, not melee, `0 <= ammo_left < mag_size` (reload
  only from a non-full mag), alive, not sliding, not
  countdown/match-over, not already reloading a different gun.
  Duplicate start for the held gun is accepted as a no-op (first
  start wins, clip never restarts). Reject → correction RPC with
  the host's actual reload state.
- Duration is HOST-derived: `Weapons.reload_time(weapon,
  sanitized attach_selection, ammo_left)` — the guest never
  claims its own reload length (ext-mag/quickdraw/empty-vs-
  tactical all priced host-side). Rate limit 25 ms/peer, excess
  dropped with throttled correction (same as aim).
- Host applies to its puppet, then the `_sync_reload()` poll
  broadcasts `net_player_reload(name, reloading, weapon,
  remaining, ammo_left, seq)` on any change — covering the host
  human, bots, death/respawn clears and natural completion. The
  puppet timer expires host-side even if the guest never sends
  the end, so a withheld end cannot stretch the reload. Held-gun
  broadcast goes first if a bot/host switch + instant reload
  would otherwise land on screens showing the old gun.
- End is cancel semantics (completion, sprint, slide, vault,
  switch, death): always accepted, magazine NOT refilled —
  natural completion refills owner-side before the end is sent.
- Sequence numbers + unsent-change guard protect the owner (same
  as stance/aim): stale echoes dropped, echo-vs-unsent-newer
  change dropped, real corrections converge via the poll.
- Late joiner/reconnect: current reload state (with remaining
  time) of every player on `net_roster_ready`; a mid-match
  spawn's on `net_spawn_ready`. Rematch clears all bookkeeping.
- `Player.apply_remote_reload()` sets the same timers/prop/
  upper-body layer a local `start_reload` would, so the normal
  `_animate` path plays the reload clip + mag/shell prop travel
  in stand/crouch/prone/moving, positional reload sound for
  remotes, and ADS is dropped on start. A start for a gun not
  held is refused (stale start racing a switch cannot resurrect
  a reload on the new gun); a stale end naming the previous gun
  is refused. `_reload_weapon_id` is now tracked and cleared on
  completion/cancel/switch/force/refill/respawn — and on death
  (previously the timer survived death and could refill a corpse
  before respawn).

## 2. Host-validated interaction rules

- **ADS while reloading**: `net_aim_request` rejects `ads=true`
  while the puppet `is_reloading()` (correction sent). Locally a
  press during reload buffers and engages after the end; held
  ADS re-engages after completion and is accepted (end is sent
  before the aim change). Reload start also drops ADS on the
  puppet, and the host `_sync_aim` poll clears ADS for a
  reloading host human/bot.
- **Weapon switch during reload**: legal, cancels the reload,
  mag not refilled (local rule, now host-enforced for guests).
  `net_weapon_request` broadcasts the reload end together with
  the weapon change (`RELOAD_CANCEL_SWITCH`), so no screen keeps
  the old gun's reload visual on the new gun; switching back
  does not resurrect it. An invalid switch request is rejected
  as before and the reload continues.
- Guest respawn loadout reset fixed in passing: `net_player_state`
  respawn branch now mirrors host `_respawn` (ammo refill,
  buzzsaw lost, grenades) — guest local ammo was never refilled,
  so a death-cancelled reload respawned with the old mag.

## Verify

- LAN 2-peer WebSocket harness (new `--v09=host-reload|
  client-reload` modes in `tests/lan_v09_test.gd`): **host
  34/34, client 29/29** (`logs/v52-reload-lan-host.log`,
  `logs/v52-reload-lan-client.log`). Guest ADS→reload: puppet
  reloading viper ammo_left=10 host-derived dur=2.4, ADS dropped,
  clip=reload + prop visible, end synced, held ADS re-engages
  after end; cheat ADS requests mid-reload rejected
  (`AIM_REJECT ... reloading=true` ×3); switch mid-reload cancels
  (`RELOAD_CANCEL_SWITCH viper -> pistol`), mag stays 0, switch
  back no resurrection; wrong-gun / full-mag / melee / sliding
  starts rejected + corrected; 30-request flood rate-dropped and
  settles; host human reload + bot-node reload seen on client
  with clip/prop; death while reloading clears both sides,
  respawn reset (incl. ammo refill) synced, lobby return.
- LAN regressions: stance host 23/23 client 27/27, aim host
  30/30 client 26/26 (`logs/v52-reload-lan-stance-*.log`,
  `logs/v52-reload-lan-aim-*.log`).
- Standalone harness: 13/13 (`logs/v52-reload-shots.log`) —
  apply start/duplicate/wrong-gun/stale-end/end-cancel/no-refill/
  unknown-gun, switch cancels, mid clip+prop, phase ordering,
  crouch/prone reloading, ADS blend down, natural expiry.
- QA UI 34/34 (`logs/v52-reload-qa-ui.log`), touch 64/64
  (`logs/v52-reload-touch.log`), sim seed 52 target 3 FINAL 3-1
  stuck_events=0 hold=0 still=0 (`logs/v52-reload-sim.log`),
  import clean (`logs/v52-reload-import.log`).
- Harness iterations before green (all harness staging, except
  the respawn-ammo fix above): melee id is loadout machete on
  the host puppet vs local pan default (aligned in harness),
  peek-pad desync under parallel-child CPU contention (pads
  lengthened, death-stage pad added), client respawn check
  racing host lobby exit (guarded + host hold).

Files changed (mine): `project/scripts/match.gd`, `player.gd`,
`project/tests/lan_v09_test.gd` (reload modes), new harness
`dev_v52_shots.gd/.tscn`, screenshot v52-remote-reload-lineup,
logs v52-reload-*, this doc.

## Honest gaps

- `ammo_left` is guest-claimed (host does not track guest ammo;
  pre-existing owner-authority). It is range-validated and the
  duration is host-derived from it, but claiming more rounds
  than real can shorten an empty reload to tactical, and a
  shotgun claim can understate missing shells. Closing this
  needs host-side shot counting since last reload/respawn.
- Early end/cancel is always accepted (sprint/slide/vault/switch
  cancels are legit local rules), so a cheat client can end a
  reload early and then ADS — the host validates state
  consistency, not cancel legitimacy. `net_shoot` also still
  does not check reloading (pre-existing); fire-rate/weapon are
  the only host checks there.
- Reload-at-sprint-speed is not policed host-side (slide is:
  start while sliding is rejected; sprint-cancel is owner-side).
- Reload requests are reliable-ordered per peer, but a change
  made while the guest's match node is still building (join
  race) is only converged by the roster-ready reload snapshot,
  same as stance/aim.
