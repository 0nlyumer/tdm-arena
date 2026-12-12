# v4.9 child B — stance capsule glide + killfeed radio eviction (12 Dec 2026)

Both v4.8 audit gaps closed. Screenshots 1920x1080 (harness
`project/scripts/dev_v49_shots.gd` + `scenes/dev_v49_shots.tscn`, save
restored): `screenshots/v49-killfeed-radio.png` (3 kills + only the 2
freshest of 6 radio barks), `v49-killfeed-kills.png` (5 kills, radio
gone), `v49-capsule-headroom.png` (rise cancelled to crouch under a
1.35 m slab; red box = live capsule height). Parallel character files
untouched. No commit/version.

## 1. Capsule glide (`player.gd`)

Before: `_apply_stance()` snapped capsule height on the press frame
while the eye glided 0.19–0.54 s — prone-dodge hitbox shrank before
the body visually arrived. Now `_apply_stance()` only retargets;
`_update_capsule_glide()` steps the height each physics frame at
`capsule_glide_rate()` = eye rate × Δcapsule/Δeye, so hitbox and eye
arrive together (bottom stays planted at the feet):

| Transition | Capsule | Rate | Duration (= eye) |
|---|---|---|---|
| stand→crouch | 1.80→1.15 | 3.39 m/s | 0.192 s |
| stand→prone | 1.80→0.70 | 2.56 m/s | 0.429 s |
| crouch→prone | 1.15→0.70 | 1.89 m/s | 0.238 s |
| prone→stand | 0.70→1.80 | 2.03 m/s | 0.542 s |
| crouch→stand | 1.15→1.80 | 2.68 m/s | 0.242 s |
| prone→crouch | 0.70→1.15 | 1.50 m/s | 0.300 s |
| slide in / out | →1.15 / →1.80 | — | 0.275 / 0.347 s (slide eye dip 0.92) |

Safety / consistency details:

- **Headroom judged per frame at the candidate height** while growing:
  rising into a shelf/cover edge mid-glide holds the capsule below it
  (never clips through); blocked >0.30 s cancels the rise to the
  highest stance that fits, so anim/eye/capsule agree instead of the
  head reading "stand" through the shelf. Initiation guard unchanged
  (stand press under low cover still refused, stance stays crouch).
- **Mid-glide reversal** recomputes rate from current capsule + virtual
  eye, so the return also matches eye timing.
- **Hit math follows the real capsule**: `stance_top()` returns the
  live height, `head_height()` interpolates over it, `eye_pos()`
  glides via a mode-independent virtual eye (bots/remote included;
  stand eye unified 1.62→1.58 = camera target). Grenade exposure and
  bot aim-at-stance-height inherit this for free.
- **Snap kept where there is no transition**: respawn teleport, vault
  arc (capsule disabled, landing pre-validated), countdown pose.
- Bots re-apply stance every frame in cover/hold paths: apply is an
  early-return no-op when the target stance is unchanged.

Live harness (standalone player, floor + 1.35 m ceiling): first frame
stand→prone capsule 1.757 (was 0.70 instantly), all six transitions
within a frame of eye duration, reversal at mid=1.287 m returns in
0.267 s, ceiling initiation refused, mid-glide ceiling max capsule
1.275 m (no clip) then cancels to crouch 1.15, stand completes once
clear, slide capsule 0.283 s and stands back up on exit. All PASS.

## 2. Killfeed radio eviction (`hud.gd`, `match.gd`)

Before: kills, radio barks and announcements shared 5 slots FIFO; a
bark burst (global cd 2.4 s, feed life 5.15 s) evicted real kills.
Now feed entries are kind-tagged (`kill` vs `note` = radio/announce/
net) with priority eviction, same layout:

- Notes capped at **2 of 5** slots; freshest notes win.
- A note **never evicts a kill** — at an all-kill feed it is dropped
  (`add_killfeed` returns false).
- A kill at a full feed evicts the **oldest note before** the oldest
  kill.
- Notes fade sooner (hold 2.8 + fade 0.6 s vs kill 4.2 + 0.8 s).
- Structured-kill fallback paths pass kind `kill` explicitly;
  `feed_counts()` QA hook added.

Live harness: 3 kills + 6 barks → {kill 3, note 2, total 5}, Mate4/5
kept; +2 kills → {5, 0, 5}; bark at all-kill feed dropped; 6th kill
evicts oldest kill, cap holds. All PASS.

## Verify

- Harness: `logs/v49-standalone.log` + `logs/v49-feed.log` — DONE
  fails=0 both (numeric durations, live transitions/headroom/slide,
  feed flood). First combined run hit the 240 s shell timeout during
  match load under shared-VM load; split `--standalone-only` /
  `--feed-only` reruns both clean.
- QA UI: 34/34 PASS (`logs/v49-qa-ui.log`)
- Touch: 64/64 PASS (`logs/v49-touch.log`)
- Sim seed 49 target 3: FINAL 2-3, stuck_events=0 hold=0 still=0
  (`logs/v49-sim.log`; big_jumps=2 respawn jumps, pre-existing metric)
- Pre-existing `array_len`/surfaces errors in match logs are the
  parallel character-mesh area, not these changes.

Files changed (mine): `project/scripts/player.gd`, `hud.gd`,
`match.gd` (3 call-site kind args), new harness
`dev_v49_shots.gd/.tscn`, screenshots v49-killfeed-*/v49-capsule-*,
logs v49-*, this doc.

## Honest gaps

- Stance **animation** still blends on the press frame (clip crossfade);
  only capsule/eye/hit-zones now share one timing. Model head can
  still visually enter a shelf edge during the ≤0.30 s blocked-rise
  hold before the rise cancels.
- Remote puppets still do not sync stance over LAN (pre-existing);
  their capsule glides locally once stance is set, but nothing sets it.
- Slide-exit capsule timing assumes the eye fully dipped to 0.92;
  a minimum-length slide exits slightly slower than the eye rises
  (conservative direction: hitbox grows late, never early).
