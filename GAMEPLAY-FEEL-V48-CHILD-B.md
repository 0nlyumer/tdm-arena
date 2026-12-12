# v4.8 child B — gameplay/feel audit vs PUBG TDM (12 Dec 2026)

Screenshots 1920x1080 (harness `project/scripts/dev_v48_shots.gd` +
`scenes/dev_v48_shots.tscn`, save restored): `screenshots/v48-hud-match.png`,
`v48-hud-feedback.png` (killfeed + red kill hitmarker + damage arc +
kill banner + numeric respawn countdown in one frame).
Parallel character files untouched. No commit/version.

## Audit table (measured in code / harness, PUBG = community estimates)

| Item | PUBG TDM feel | Before | Now |
|---|---|---|---|
| Hip run / sprint | 4.7 / ~6.2 m/s | 4.7 / 6.2 | unchanged (already on table, MOVEMENT.md) |
| ADS walk red-dot / 4-8x | ~2.35 / ~1.6 | 2.35 / 1.6 but instant cliff on press | same speeds, **lerped by ADS blend** |
| Crouch / prone | 2.6 / ~1.2 | 2.6 / 1.2 (doc said 1.1, code 1.2) | unchanged |
| Backpedal / strafe | x0.72 / x0.88 | same | unchanged |
| Ground accel t90 | snappy ~0.1 s | 150 ms (rate 14, frame-dependent lerp) | **117 ms** (20/s exp, frame-independent) |
| Stop from sprint | short slide | 0.44 m | **0.19 m** (brake 26/s) |
| Strafe reversal zero-cross | fast jiggle | ~70 ms | **33 ms** (reversal = brake rate) |
| Bot accel | same as human | **instant snap (infinite)** | **same accel_step as player** |
| Air control | weak | 2.2/s | unchanged (first-frame 0.17 m/s) |
| Jump | ~1.0 m | 1.00 m, airtime 0.76 s, land recovery x0.55 0.20/0.38 s | unchanged |
| Crouch eye transition | ~0.2-0.3 s | down 0.19 s / up 0.24 s (eye 2.4/1.9 m/s) | unchanged; capsule still instant (gap, below) |
| Prone eye transition | drop fast, rise slower | down 0.43 s / up 0.54 s | unchanged |
| ADS time | SMG fast, bolt slow | 0.14 (pistol) .. 0.48 s (AW), AR 0.22-0.27, out 1.5x faster | unchanged |
| ADS precision | arrives with sight picture | **full ADS cone on press frame** (Viper 0.003 vs hip 0.020 = 6.7x) | **cone lerps with blend** (0.020/0.0115/0.003 at blend 0/0.5/1) |
| Recoil climb | stays, pull down | 72% ADS / 70% hip stays, visual kick t90 256 ms | unchanged |
| Bloom recovery | ~0.4-0.5 s after burst | full clear 0.65 s, +43% spread left at pattern reset (0.38 s) | **clear 0.47 s, +23% at reset** (decay 1.6 -> 2.6/s) |
| Hitmarker | hold, then fade | 0.28 s linear fade from frame 1 (half alpha at 140 ms) | **0.34 s: full hold 0.18 + fade 0.16**; damage arc same hold-then-fade |
| Kill banner | ~1.5 s | 1.6 s | unchanged |
| Respawn | ~2.5-3 s with timer | 2.5 s, static "respawning…" text | **2.5 s with live 0.1 s countdown** (killcam + LAN paths too) |
| Spawn protection | ends on leave/fire | 5 s, ends leaving hut or firing | unchanged (not exploitable past hut) |
| Killfeed | top-centre, ~5 s | cap 5, fade-in 0.15 + hold 4.2 + fade 0.8 = 5.15 s | unchanged (radio barks share the 5 slots — minor gap) |
| Sound: own shot | loudest reference | -4 dB (peak -4.7, RMS -23.1) | unchanged |
| Sound: hitmarker | cuts through gunfire | -10 dB, RMS -23.4 (equal loudness to own shot) | unchanged — measured correct |
| Sound: enemy steps | ~20 m intel sense | sprint base -4 dB, -8.9 @10 m, -14.0 @20 m, -17.9 @34 m (distance curve) | unchanged |
| Sound: enemy shot | reads across arena | -2 dB base, -4.8 @10 m, -9.6 @20 m, -13.3 @34 m + distant swap | unchanged |
| Sound: hurt / ADS | clear but not masking | hurt -8, ads_in -14 / ads_out -18 | unchanged |

Clip peaks are all normalised (-0.7 dBFS shots/feedback, RMS -12.6..-13.4
feedback vs -19..-21 shots), so call-site dB above is the real mix.

## Fixes (5)
1. **Accel/brake split + bot parity** (`player.gd` `accel_step`, pure/static):
   ground accel 20/s, brake/reversal 26/s, air 2.2/s, exponential
   (frame-rate independent; old `lerpf(v,t,delta*14)` varied with fps).
   Bots previously snapped `velocity = move_dir * speed` instantly —
   strafe flips no human could match. Slide velocity untouched.
2. **ADS blend drives spread + move speed** (`weapons.gd`
   `effective_spread`, `player.gd`, `match.gd` resolve uses
   `current_spread_rad()`): precision and the 4.7->2.35 m/s slowdown now
   arrive over the gun's ads_time instead of on the press frame.
3. **Bloom recovery** (`weapons.gd`): decay 1.6 -> 2.6/s; capped bloom
   clears 0.65 -> 0.47 s, aligned with the 0.38 s pattern reset.
4. **Hit feedback envelope** (`feedback_overlay.gd`): hitmarker and
   damage arc hold full alpha, then fade (single DMR/sniper hits read).
5. **Numeric respawn countdown** (`match.gd` `RESPAWN_TIME`): label
   counts 2.5 -> 0.0 s in 0.1 steps; killcam and LAN-client death
   paths set the same deadline.

## Verify
- Harness numbers: `logs/v48-shots.log` — DONE fails=0 (accel/brake/
  reversal/air/spread/bloom/jump/sound-curve/respawn asserts).
- QA UI: 34/34 PASS (`logs/v48-qa-ui.log`)
- Touch: 64/64 PASS (`logs/v48-touch.log`)
- Sim seed 48 target 3: FINAL 1-3, stuck_events=0 hold=0 still=0
  (`logs/v48-sim.log`; big_jumps=1 is a respawn jump, pre-existing metric)
- Pre-existing errors in shot log: array_len/surfaces (character mesh
  area, parallel child), not from these fixes.

## Honest gaps left
- Stance capsule changes instantly while the eye glides 0.19-0.54 s:
  prone-dodge hitbox shrinks before the body visually arrives. Fixing
  needs capsule-height glide + headroom rework; not a one-line tune.
- Radio barks share the 5 killfeed slots and can evict kill entries.
- Bot route speeds (sprint 5.8, run 4.6-4.9) sit slightly under the
  player's 6.2/4.7 by design (catchable); combat speeds vary 1.0-5.4.
- PUBG Mobile exact accel/ADS/recovery numbers are unpublished; the
  targets above are community-measured estimates, same caveat as
  MOVEMENT.md. Phone touch/gyro/FPS feel still needs Omer's test.

Files changed (mine): `project/scripts/player.gd`, `weapons.gd`,
`match.gd`, `feedback_overlay.gd`, new harness dev_v48_shots.gd/.tscn,
screenshots v48-hud-*, logs v48-*, this doc.
