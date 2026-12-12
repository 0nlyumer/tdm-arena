# v5.3 child B — LAN host shot-counting ammo validation (12 Dec 2026)

Closes the two v5.2 honest gaps: `ammo_left` was guest-claimed (host
did not track guest ammo) and `net_shoot` did not check reloading.
Parallel character files untouched by this child (character_look.gd /
vitruvian models+textures changed by the parallel child). No
commit/version.

## Design: the host puppet's ammo dict IS the ledger (`match.gd`)

No parallel bookkeeping to drift: every path that already wrote the
guest puppet's `ammo` dict now maintains the counted magazine —
seeded full at spawn, refilled by host `_respawn` / `_lan_rematch`,
ammo-box `refill_current_mag`, LMG grant, enemy-weapon equip, and
reload completion (player physics refill to mag + chamber round);
preserved per weapon across switches (switch still cancels a reload,
mag not refilled); death keeps it, respawn resets it. The one
missing writer was the shot itself:

- **`net_shoot`** (sender-owned remote puppet, alive, held weapon):
  rejects host-side while reloading, on an empty counted mag, during
  countdown/match-over/frozen, and on non-finite/short direction.
  Accepted shots decrement the counted mag for that weapon (melee
  exempt — infinite swings, never reloads), increment the puppet's
  `shots_fired` by pellets (guest accuracy was always 0 host-side),
  and clear spawn protection (mirrors local `try_shoot`; a shooting
  guest previously kept host-side invincibility). Direction is
  normalized before resolve. Reject prints + corrections throttled
  150 ms/peer; `net_shots_counted` / `net_shot_rejects` QA counters.
- **Reload claim validation**: a start must claim exactly the
  counted rounds. Mismatch (cheat claim pricing an empty/shotgun
  reload as tactical, or a legit desync from a rejected shot) is
  rejected with a forced ammo correction + reload-state correction;
  the guest re-presses with the true mag. Duration and capacity are
  priced from counted ammo. Duplicate start stays a no-op.
- **`net_ammo_sync(weapon, rounds)`** (new authority RPC): pushes
  counted rounds to the guest on shot rejects and claim mismatches,
  so a rejected round is restored locally instead of desyncing the
  mag by one forever. Clamped to mag+1 (chamber).
- **Completion vs cancel**: the guest reload poll now flags an end
  as completed when the reloaded gun holds a full mag (physics
  refill landed); sprint/slide/switch/death cancels read false. A
  completed end inside the 0.35 s grace (`NET_RELOAD_GRACE`) refills
  the ledger to mag+chamber host-side — the guest finishes one
  network hop before the puppet timer, and the old cancel-semantics
  end could land before host expiry and prevent the refill entirely.
  A completion claimed earlier than the grace ends the reload with
  counted rounds kept, so the ledger bounds the next shots either
  way. Same grace on the first shot after completion (finalizes
  instead of rejecting) and on the guest receiving a host end
  broadcast inside its own expiry grace (frame-stall race: broadcast
  processed before local physics refill used to cancel the refill —
  caught by the harness, fixed).
- **Buzzsaw**: counted belt now actually depletes; `_host_can_switch`
  also allows an empty belt granted this life (switch back to reload
  it), revoked on respawn/rematch. Ammo-box usefulness for guests
  also reads the true ledger now (it previously always read full, so
  guests could only take an ammo box while reloading).

## Verify

- LAN 2-peer WebSocket harness (new `--v09=host-ammo|client-ammo`
  modes in `tests/lan_v09_test.gd`): **host 34/34, client 31/31**
  (`logs/v53-ammo-lan-host.log`, `logs/v53-ammo-lan-client.log`).
  Counted shots 40→35; cheat claim 39 vs counted 35 rejected +
  corrected; tactical reload to mag+chamber 41, full-mag reload
  blocked, chamber cycle again; switch preserves viper 35 / pistol
  12, switch-cancel keeps rounds, no resurrection; 3 cheat shots
  mid-reload rejected + mag corrected, completion to 41; empty mag:
  cheat claim 5 rejected, 20-shot flood rejected (rejects ≥ 23),
  empty reload priced from counted 0 (remaining 2.98 s at first
  sight), refill to mag 40 no chamber; death at 30, respawn reset
  to full, counting resumes 40→38; melee swings uncounted/unrejected
  (host melee ammo stays 999), viper ledger intact.
- LAN regressions: reload host 34/34 client 29/29, stance 23/23 +
  27/27, aim 30/30 + 26/26 (`logs/v53-ammo-lan-{reload,stance,aim}-*.log`).
  Reload/full harness staging updated to fire counted shots instead
  of setting ammo directly (a direct set is now exactly the cheat
  claim the host rejects). Aim first run failed 3+2 under parallel-
  child CPU contention (8 godot processes; ADS-at-speed timing),
  rerun clean.
- QA UI 34/34 (`logs/v53-ammo-qa-ui.log`), touch 64/64
  (`logs/v53-ammo-touch.log`), sim seed 52 target 3 FINAL 1-3
  stuck_events=0 hold=0 still=0 (`logs/v53-ammo-sim.log`), import
  clean (`logs/v53-ammo-import.log`).
- Harness iterations before green: lambda continuation backslashes;
  death-drop auto-grant refilled the ledger under the respawn/melee
  staging (host clears the drop, like rematch); the frame-stall
  refill race above was a real bug, fixed in `net_player_reload`.

Files changed (mine): `project/scripts/match.gd`,
`project/tests/lan_v09_test.gd` (ammo modes + counted staging),
logs v53-ammo-*, this doc.

## Honest gaps

- No host fire-rate/interval check (the v5.2 doc claimed one; none
  existed). Counting bounds shots per magazine, but a cheat can dump
  a mag instantly, then must reload. A token-bucket interval check
  needs jitter tolerance design; not in this child's scope.
- The 0.35 s completion grace is a bounded cheat window: firing or
  claiming completion up to 0.35 s early finalizes the refill.
  Early cancel + ADS remains possible (v5.2 gap, unchanged) — but
  the mag it can fire from is now the counted one.
- Shot origin is not validated against the puppet position (camera
  origin legitimately offsets in TPP); direction sanity only.
- Weapon-raise (`_switch_until`) is not policed host-side: the host
  raise ends one hop after the guest's, so a strict check would
  reject the legit first shot after a switch.
- A correction in flight can briefly overwrite newer local
  decrements; the ledger still bounds accepted shots and the next
  reject/mismatch resyncs. Self-healing, no net ammo gain.
