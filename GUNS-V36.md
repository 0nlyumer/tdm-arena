# TDM Arena v3.6 — Guns shapes part 1 (Viper / Bear / Wasp)

Own procedural models (`tools_src/build_guns_v36.py`, Blender), own names,
no ripped assets. Silhouette/proportions follow GUNS-RESEARCH.md targets.

## Unified metre scale (adopted for these 3; remaining 5 pending)

- Model built in **metres (1 unit = 1 m)**, muzzle **+X**, up +Y (Godot).
- `view_scale = 1.0` — size comes from the model, not a per-gun fudge.
- Named nodes in every GLB: `body`, `mag`, `attach_red_dot`,
  `attach_suppressor`, `attach_ext_mag`, `attach_foregrip`, `attach_laser`
  (Wasp: no foregrip/laser — Uzi identity).
- AABB (existing code) includes all `attach_*`, so `grip_frac`/`fore_frac`
  are the real grip/fore-hand x over the full AABB (incl. suppressor),
  and new `grip_y_frac` (default 0.45 for old guns) puts the hand at the
  real grip height despite mag/optic in the AABB.
- LOD1/LOD2 = same geometry copies (2.8–5.9k tris already, under the
  8–15k budget); decimation unnecessary at this tri count.
- Default loadout read: body mag + red dot only. Suppressor / ext mag /
  foregrip / laser hidden until selected; ext mag is a longer same-curve
  mag that envelops the body mag. Lobby preview hides non-default
  attachments too.

## Per gun

| Gun | Body length | AABB incl. supp. | Tris | Key tells |
|---|---|---|---|---|
| AR-4 Viper | **0.90 m** (was 0.65) | 1.05 m | 5,880 | quad-rail handguard, continuous top rail, flip-up sights, slim telescoping stock, curved STANAG mag, birdcage muzzle, charging handle |
| AK-7 Bear | **0.88 m** (was 0.83) | 1.04 m | 2,996 (was ~28.6k) | pronounced banana mag with ribs, wood stock/handguard, gas tube, tall front-sight ears, slant muzzle, cleaning rod, long selector |
| UZ-9 Wasp | **0.64 m** (was MP5 0.67) | 0.76 m | 2,808 | **mag through grip**, boxy stamped receiver + ribs, protruding barrel + nut, top cocking knob, ear sights, twin-strut folding stock (extended), fore panel |

Attachments re-proportioned: suppressor 0.18 m AR / 0.14 m Wasp,
red dot ~0.055 m, foregrip 0.09 m, laser small side box; ext mags are
gun-specific curves (Viper STANAG-long, Bear banana-long, Wasp grip-long),
no generic camo block.

Files keep old paths (`gun_m4a1_world.glb` = Viper, `gun_ak47_world.glb`
= Bear, `gun_mp5_world.glb` = Wasp) so lobby/preview/LOD paths are
unchanged; pre-v3.6 originals backed up in `assets_src/guns_pre_v36/`.

## Acceptance

Black-silhouette (zero attachments), colour side, fitted, lobby,
in-hand TPP and ADS shots: `screenshots/v36-gun-*.png`, harness
`project/scripts/dev_v36_guns.gd` (also checks ADS blend + reload refill
per gun). Import clean; QA UI 32/32 failures=0; harness 12/12 PASS. Sim
`-- --sim --target=3` started and progressed but did not finish in
280 s wall under parallel-child VM load (load ~5) — coordinator to
rerun when the VM is free.

## Honest gaps

- Flat-shaded procedural detail: no engraved markings, no worn-edge
  texture painting beyond code-generated noise/wood grain; close-up
  FPP read is clean/low-poly vs the old textured M4/AK.
- Viper handguard quad rails are ribbed slabs, not true rail slots;
  stock has no visible adjustment holes.
- Bear wood grain is procedural stripes; no rivet/sling detail.
- Wasp support hand sits at the 0.16 m fore-dist clamp (slightly ahead
  of the fore panel); stock is extended only, no fold animation.
- Remaining 5 guns (Falcon/Marksman/Twin/Longshot/Buzzsaw) still on old
  scale/models — next parts per GUNS-RESEARCH order.
