# TDM Arena v3.8 — Guns shapes part 3, final 2 (Longshot / Buzzsaw)

Own procedural models (`tools_src/build_guns_v38.py`, Blender, helpers
reused from `build_guns_v36.py`/`build_guns_v37.py`), own names, no
ripped assets. Silhouette/proportions follow GUNS-RESEARCH.md targets.

## Unified metre scale — ALL 8 GUNS COMPLETE

- Model built in **metres (1 unit = 1 m)**, muzzle **+X**, up +Y (Godot).
- `view_scale = 1.0` for **all 8** guns now (Longshot was 0.585,
  Buzzsaw 0.868); size differences come from the models.
- Body lengths in-engine: Longshot 1.253 / Marksman 1.113 / Twin 1.085 /
  Buzzsaw 1.040 / Viper 0.901 / Falcon 0.888 / Bear 0.887 / Wasp 0.640 m.
- `grip_frac`/`fore_frac`/`grip_y_frac` measured from real grip/fore
  positions over the full AABB (incl. attachments); support hand sits
  at the 0.34 m fore-dist clamp on both long guns.
- Named nodes: `body`, `mag`, `attach_*` per gun below. LOD1/LOD2 =
  same-geometry copies in `models_v10/` (4.9–5.8k tris).
- Default loadout read: body + fitted optic only. Suppressor/ext
  mag/foregrip/laser hidden until selected.
- Longshot 8x is now a real `attach_scope_8x` node (was
  `fitted_in_body`, untoggleable) — iron/scope swaps work like Marksman.
- Pre-v3.8 originals backed up in `assets_src/guns_pre_v38/`.
- Files keep old paths (`gun_awm_world.glb` = Longshot,
  `gun_lmg.glb` = Buzzsaw).

## Per gun

| Gun | Body length | AABB incl. attach. | Tris | Key tells |
|---|---|---|---|---|
| AW-300 Longshot | **1.25 m** | 1.420 m | 4,852 | **thumbhole stock** (real opening, built around the hole) + cheek riser + butt spacers, dark-green polymer, deep forend, heavy barrel + big muzzle brake, short straight box mag, bolt with large knob, **folded bipod** along forend, big 8x scope (0.32 m, large objective) |
| LMG-249 Buzzsaw | **1.04 m** | 1.189 m | 5,788 | **belt box under receiver** (wider than receiver, lid/ribs, linked belt strip with brass rounds climbing to the feed tray), top feed cover + rail, **offset carry handle**, heat-shield handguard with slots, barrel + gas-tube pair, **folded bipod** along handguard (body height 0.32 m, was 0.56 deployed), solid stock + shoulder-rest, dark finish (white flat colour gone) |

Attachments re-proportioned: Longshot 8x scope 0.32 m, suppressor
0.20 m, ext mag = longer same box, laser. Buzzsaw 2x scope 0.165 m,
suppressor 0.18 m, ext = bigger belt box enveloping the standard box,
foregrip, laser.

## Acceptance

Black-silhouette (zero attachments), colour side, fitted, in-hand TPP
and ADS shots per gun plus **all-8 silhouette lineup** (left-aligned,
true relative scale, labelled): `screenshots/v38-gun-*.png`, harness
`project/scripts/dev_v38_guns.gd` (metre scale + body-length bands for
all 8, Longshot slim-body/scope+mag nodes, Buzzsaw belt-box node +
folded-bipod height, ADS blend + reload refill per gun).
Under parallel-character-child VM load (load 4–9) the full harness
reached **27 PASS / 0 FAIL** before the 275 s wall in the Buzzsaw
in-hand phase (`logs/v38-guns3.log`); the remaining Buzzsaw
in-hand/ADS/reload checks passed via `-- --buzzsaw-only`
(**DONE fails=0**, `logs/v38-guns-buzz.log`) — 30/30 distinct checks.
Import clean (`logs/v38-import2.log`, 0 errors). Sim headless
`-- --sim --target=3` **FINAL score=1-3, exit 0** (`logs/v38-sim2.log`).
QA UI audit reached 21 PASS / 0 FAIL before the 235 s wall under
parallel-child load (`logs/v38-qa-ui.log`) — coordinator to rerun
when the VM is free.

## Honest gaps

- Flat-shaded procedural detail like v3.6/v3.7: no engraved markings,
  worn edges only via code-generated noise.
- Thumbhole is built from stock segments around the opening (not a
  boolean cut) — silhouette hole is real and clear, inner edges are
  straighter than a moulded AWM stock.
- Bipods are folded geometry only; no deploy animation prone.
- Belt strip is a short link run on the side, not a full draped belt;
  belt box is olive fabric tone, lighter than the receiver by design.
- In-hand shots were taken while the parallel character child had the
  soldier model mid-edit (body/arms visibly broken in frame) — gun
  scale/ADS/reload verified, hand-to-grip fit needs a recheck once the
  character work lands.
- Support hand at the 0.34 m fore-dist clamp, slightly behind the
  forend/handguard midpoint on both guns.
