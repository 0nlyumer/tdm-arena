# TDM Arena v3.7 — Guns shapes part 2 (Falcon / Marksman / Twin)

Own procedural models (`tools_src/build_guns_v37.py`, Blender, helpers
reused from `build_guns_v36.py`), own names, no ripped assets.
Silhouette/proportions follow GUNS-RESEARCH.md targets.

## Unified metre scale (now 6 of 8 guns)

- Model built in **metres (1 unit = 1 m)**, muzzle **+X**, up +Y (Godot).
- `view_scale = 1.0`; `grip_frac`/`fore_frac`/`grip_y_frac` measured from
  the real grip/fore positions over the full AABB (incl. attachments).
- Named nodes: `body`, `mag` (Falcon only), `attach_*` per gun below.
- LOD1/LOD2 = same geometry copies in `models_v10/` (2.8–5.4k tris).
- Default loadout read: body + fitted optic only (Twin: bead, no optic).
  Suppressor/ext mag/foregrip/laser/choke/loops hidden until selected.
- Pre-v3.7 originals backed up in `assets_src/guns_pre_v37/`.
- Files keep old paths (`gun_scarl_world.glb` = Falcon,
  `gun_bolt_rifle_ph.glb` = Marksman, `gun_shotgun_world.glb` = Twin).

## Per gun

| Gun | Body length | AABB incl. attach. | Tris | Key tells |
|---|---|---|---|---|
| SC-16 Falcon | **0.89 m** | 1.045 m | 5,416 | folding **boot stock** + cheek-riser step + hinge, boxy monolithic tan upper, uninterrupted top rail, short railed handguard, tall flip front sight on gas block, large side charging knob, curved STANAG mag (dark vs tan), muzzle brake |
| K-98 Marksman | **1.11 m** | 1.286 m | 3,504 | **internal mag — huge ext-mag REMOVED** (flush floorplate only, no `attach_ext_mag` mesh or attachment entry), full-length wood stock + top handguard, two barrel bands, turned-down bolt knob, hooded front sight, tangent rear sight, sling slot, long slim 4x scope on receiver mounts |
| DB-12 Twin | **1.08 m** (REBUILD) | 1.092 m | 2,788 | **over/under twin barrels** (figure-8 muzzle, both bores), break-action receiver + hinge pin + top lever, walnut pistol-grip stock + walnut forend, ventilated rib + bead; **no pump, no mag tube, no red dot/laser/suppressor** |

Attachments re-proportioned: Falcon 2x scope 0.165 m, suppressor 0.18 m,
ext mag = longer same STANAG curve, foregrip, laser. Marksman 4x scope
0.275 m slim tube, suppressor 0.20 m; extended mag stays internal
(gameplay +2 rounds, invisible — PUBG logic). Twin: choke tubes +
bullet loops (4 shells on stock) only, shown via muzzle/mag slots.

## Acceptance

Black-silhouette (zero attachments), colour side, fitted, in-hand TPP
and ADS shots: `screenshots/v37-gun-*.png`, harness
`project/scripts/dev_v37_guns.gd` (metre scale, body-length bands,
Marksman no-ext-mag/no-protruding-mag, Twin no-red-dot/laser/ext-tube,
Falcon mag present, ADS blend + reload refill per gun).
Harness **19/19 PASS, fails=0** (`logs/v37-guns2.log`; body lengths
measured in-engine 0.888 / 1.113 / 1.085 m). Import clean
(`logs/v37-import2.log`, 0 script errors). Sim `-- --sim --target=3`
**FINAL score=0-3, exit 0** (`logs/v37-sim2.log`). QA UI audit did not
finish inside 280 s under parallel-child VM load (21 PASS / 0 FAIL
before timeout, stuck in match load; `logs/v37-qa-ui2.log`) —
coordinator to rerun when the VM is free.

## Honest gaps

- Flat-shaded procedural detail like v3.6: no engraved markings, worn
  edges only via code-generated noise/wood grain.
- Falcon stock is fixed extended (no fold animation); cheek riser is a
  fixed step, not adjustable. Handguard rails are ribbed slabs.
- Marksman bolt is static geometry (no cycle animation); scope mounts
  are simple rings/bases. Support hand sits at the 0.34 m fore-dist
  clamp, slightly behind the fore-stock midpoint.
- Twin break action does not open on reload (top lever/hinge are
  geometry only; reload prop carries the read). If a red dot is
  equipped from the bag, the generic optic-swap fallback mount position
  is approximate (no fitted optic node to anchor to).
- Remaining 2 guns (Longshot/Buzzsaw) still on old scale/models.
