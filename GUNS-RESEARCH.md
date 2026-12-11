# TDM Arena — Guns Shape Research (PUBG-like silhouette)

Date: 2026-12-11. Research/audit only — no assets or scripts edited this round.
Rule from Omer: own names, own models, no ripped assets — but every gun's
silhouette / size / proportions / magazine / stock / grip / sight / barrel must
read instantly as its PUBG counterpart.

## TL;DR — the honest headline

Only **2 of 8** guns are currently the right gun at roughly the right size
(Bear/AKM, Falcon/SCAR-L). The rest have identity or scale problems:

| Gun | PUBG target | Current model file | Verdict |
|---|---|---|---|
| AR-4 Viper | M416 | `gun_m4a1_world.glb` (M4A1) | Close family, but **28% too short** in hand |
| AK-7 Bear | AKM | `gun_ak47_world.glb` (AK-47) | **Closest of the 8** — polish only |
| SC-16 Falcon | SCAR-L | `gun_scarl_world.glb` (SCAR-L) | Right gun, right length; stock/mag shape wrong |
| UZ-9 Wasp | Uzi | `gun_mp5_world.glb` (**MP5**) | **Wrong gun entirely** — rebuild |
| K-98 Marksman | Kar98k | `gun_bolt_rifle_ph.glb` (generic Poly Haven bolt rifle) | Generic + a huge detachable mag Kar98 never had |
| AW-300 Longshot | AWM | `gun_awm_world.glb` (Quaternius flat-colour AWM) | Right idea, toy proportions, no thumbhole stock |
| DB-12 Twin | S686 double barrel | `gun_shotgun_world.glb` (**Remington 870 pump**) | **Wrong gun** — single barrel + pump, not over/under |
| LMG-249 Buzzsaw | M249 | `gun_lmg.glb` (generic 3DAssets LMG) | Generic boxy LMG, bipod deployed, no belt box read |

Root causes, in order of damage:

1. **Wrong base models** for Wasp (MP5) and Twin (pump shotgun). No amount of
   scaling fixes identity — these two need new models.
2. **Scale is set per-gun by eye** (`view_scale` in `weapons.gd`), not from real
   dimensions, so relative sizes between guns are wrong (Viper shorter than
   Wasp in hand; Marksman longer than Longshot should allow, etc.).
3. **All attachments fitted at once** (suppressor + ext mag + foregrip + laser
   + optic on every gun) bury the base silhouette. The generic camo
   `attach_ext_mag` block in particular reads as a detached box hanging under
   several guns in `screenshots/v07-guns.png`, and on the Marksman it invents a
   magazine the Kar98 doesn't have.
4. **Mixed model quality**: textured (Viper/Bear/Marksman) vs flat-colour
   low-poly (Falcon/Wasp/Longshot/Buzzsaw) — side by side in armory they don't
   look like one game's guns.

## Audit method

- Model mapping from `project/scripts/weapons.gd` `DATA[*].model`.
- GLB JSON parsed directly: node/part names, triangle counts, body bounding box
  (excluding `attach_*` nodes), then multiplied by each gun's `view_scale` to
  get **effective in-hand size in metres**. (Parent-chain transforms are flat
  in these files, so bbox is reliable to ~1 cm.)
- Visual check: `screenshots/v07-guns.png` (all 8 side by side; models are the
  same files, AK re-exported 11 Dec) and `screenshots/v09-armory-ultra.png`.
- Reference dimensions from real counterparts (PUBG models these faithfully);
  sources at the end.

### Measured current sizes vs target

| Gun | Body tris | Effective length (m) | Effective height (m) | Target length (m) | Length error |
|---|---:|---:|---:|---:|---:|
| Viper (M416) | ~11.4k | **0.65** | 0.21 | 0.90 (14.5″ barrel, stock ext.) | **−28%** |
| Bear (AKM) | ~28.6k | 0.83 | 0.18 | 0.88 | −6% |
| Falcon (SCAR-L) | ~12.0k | 0.88 | 0.29 | 0.89 | −1% ✓ |
| Wasp (Uzi) | ~4.4k | 0.67 | 0.24 | 0.64 (stock ext.) | +5% but wrong gun |
| Marksman (Kar98) | ~15.9k | 1.12 | 0.17 | 1.11 | +1% ✓ |
| Longshot (AWM) | ~3.8k | 1.17 | 0.35 | 1.23–1.27 | −5% |
| Twin (S686) | ~4.5k | 0.83 | 0.29 | ~1.05–1.16 | −20%+ and wrong gun |
| Buzzsaw (M249) | ~13.3k | 0.98 | **0.56** (bipod down) | 1.04 | −6%, height absurd |

Notes: length axis is inconsistent between files (Z for most, X for
Marksman/Twin) — unify on rebuild. Bear at 28.6k tris is 2–7× the others;
Longshot/Wasp/Twin under 5k look toy-like next to it.

## Per-gun gap table

Reference proportions are for the PUBG-recognisable configuration. "Gap" =
what must change in Blender/code. Grip angles are from vertical, raked back.

### 1. AR-4 Viper → M416 (HK416, 14.5″ barrel)
Reference: 900 mm overall (stock extended), 368 mm barrel, height ~240 mm,
STANAG 30rd mag with gentle forward curve, slim 6-position telescoping stock,
full-length top rail continuing over a **quad-rail handguard** (the M416 tell
vs M4: taller rail line, handguard rails on all 4 sides, flip-up front sight
on the gas block, no triangular front-sight tower, no carry handle).
Current: M4A1 model scaled to 0.65 m — reads as a stubby carbine; stock renders
as a big solid triangle in armory preview; magazine barely visible/detached
look; suppressor fitted by default hides the muzzle.
Gaps:
- Rescale/rebuild to **0.88–0.92 m**; barrel+handguard ≈ 45% of total length.
- Quad-rail handguard, continuous top rail receiver→handguard, flip-up front
  and rear sights (small), birdcage muzzle device visible when no suppressor.
- Curved STANAG mag as part of body (not generic ext-mag block): top straight
  ~40%, lower curve forward, baseplate; ext-mag variant = same curve, longer.
- Slim telescoping stock with buttpad and adjustment lever; pistol grip
  ~20° rake with beavertail; charging handle T at rear of receiver.
- Default loadout silhouette: optic only; suppressor/foregrip/laser must not
  be required to recognise it.

### 2. AK-7 Bear → AKM
Reference: 880 mm, 415 mm barrel, wood stock/handguard/grip, **strongly curved
30rd mag** (the banana is the #1 AK tell), gas tube above barrel, tall front
sight post with protective ears at the muzzle, rear tangent sight ahead of the
receiver cover, slant-cut muzzle compensator, cleaning rod under barrel,
long selector lever on right side, stock with slight drop, grip ~15° rake.
Current: correct family, wood furniture present, 0.83 m. In screenshot the mag
reads straight/camo (ext-mag block) and front sight/muzzle detail is weak;
28.6k tris is over budget vs siblings.
Gaps:
- Scale to 0.88 m. Body mag = pronounced banana curve, steel ribs; ext mag =
  longer same-curve. Remove camo block look.
- Exaggerate tells slightly for mobile readability: front sight ears + post,
  gas tube, slant muzzle, selector lever, cleaning rod.
- Wood tone on stock + handguard + grip (PUBG AKM is unmistakably wood);
  receiver/dust cover dark steel. Decimate toward ~12–15k tris.

### 3. SC-16 Falcon → SCAR-L
Reference: 889 mm stock extended, 355 mm barrel, height ~260 mm, **boxy
monolithic upper receiver** with uninterrupted top rail, short railed
handguard, folding stock with **adjustable cheek riser** and angled buttpad,
flip-up front sight tall on gas block, STANAG mag, M16-style grip, large
charging handle knob on side.
Current: length correct (0.88 m) but stock is a solid tan wedge, mag small and
straight, whole gun flat tan — reads "generic tan rifle", not SCAR.
Gaps:
- Stock: folding-stock profile with cheek riser step + buttpad angle, not a
  solid wedge; hinge block at receiver rear.
- Receiver: taller, slab-sided upper; top rail teeth; side rail stubs on
  handguard; front flip sight.
- Curved STANAG mag (share Viper's mag mesh, own material).
- Colour: PUBG SCAR-L is tan/FDE — keep tan but add dark barrel, grip, mag,
  controls contrast so shape reads; flat single colour kills silhouette.

### 4. UZ-9 Wasp → Uzi  ⚠ rebuild
Reference: 640 mm stock extended (470 folded), 260 mm barrel, **magazine
inside the pistol grip** (straight, vertical, protruding well below grip —
the Uzi tell), boxy stamped receiver, short barrel protruding from front with
barrel nut, top cocking knob, front/rear sight ears, folding twin-strut metal
stock, foregrip panel under receiver front, grip near-vertical (~10°).
Current: an **MP5** (curved mag ahead of grip, tubular handguard, diopter
sight) at 0.67 m. Every recognition cue is wrong.
Gaps: new model. Priorities: mag-through-grip, boxy receiver, protruding
barrel, ear sights, twin-strut folding stock (extended), top cocking knob.
Simplest gun of the 8 to model — mostly boxes/cylinders; good pilot for any
new pipeline (see Forma). No foregrip/laser by default; PUBG Uzi takes at most
a red dot.

### 5. K-98 Marksman → Kar98k
Reference: 1,110 mm, 600 mm barrel, **full-length wood stock** with handguard
running most of the barrel, **internal 5rd magazine — flush, no protruding
mag**, turned-down bolt handle with round knob, hooded front sight, tangent
rear sight, barrel bands, steel buttplate, straight-ish grip wrist (no pistol
grip), scope on mounts above receiver in PUBG sniper role.
Current: generic bolt rifle, length right, wood present — but fitted
`attach_ext_mag` hangs a huge straight box mag under it, instantly breaking
Kar98 identity; stock/barrel proportions generic modern sporter.
Gaps:
- **Delete ext-mag visual for this gun** (extended mag = internal, invisible;
  or a barely-proud floorplate). Same logic check for Twin/Buzzsaw.
- Wood stock to near muzzle with top handguard, two barrel bands, hooded
  front sight, tangent leaf rear sight, turned-down bolt knob (visible in
  reload), buttplate, sling slot in stock.
- Scope: PUBG Kar98 default read is wood + long barrel + scope; keep scope
  tube proportions (long, slim) not stubby 4x block.

### 6. AW-300 Longshot → AWM
Reference: 1,230–1,270 mm, 660–686 mm heavy barrel, **thumbhole stock** (the
AWM tell) with cheek riser and butt spacers, deep forend, 5rd detachable box
mag (short, straight, slightly raked), large muzzle brake, bipod at forend,
big scope, bolt handle with large knob.
Current: flat-colour Quaternius model, 1.17 m, effective width 0.23 m and
height 0.35 m — chunky/toy; stock is a plain triangle, no thumbhole.
Gaps:
- Thumbhole stock profile (boolean hole — hard-surface friendly), cheek
  riser step, adjustable buttpad.
- Longer, heavier barrel with visible muzzle brake; fluting optional.
- Short straight box mag; bipod folded along forend (deployed only prone).
- Slim the body: width ~0.07 m receiver, forend ~0.06 m. Dark green/black
  polymer + black metal (PUBG AWM read), scope with large objective bell.

### 7. DB-12 Twin → S686 over/under  ⚠ rebuild
Reference: Beretta 686 pattern — **two barrels stacked vertically
(over/under, figure-8 muzzle)**, break-action receiver, walnut stock with
pistol-grip wrist and walnut forend under barrels, ventilated rib + bead
sight, single trigger, ~1.10–1.16 m with 28″ barrels (PUBG in-hand read can
sit ~1.05 m), **no magazine, no pump, no tube**.
Current: Remington 870-style pump (single barrel, mag tube, pump forend) at
0.83 m, and in v07 shot attachments/skin make it look sci-fi. Nothing about it
says double barrel.
Gaps: new model. Twin stacked barrels + rib is the whole identity; walnut
stock/forend; break-action hinge + top lever (reload animation gold);
remove red-dot/ext-tube/laser attachments for this gun (PUBG S686: choke +
bullet loops only).

### 8. LMG-249 Buzzsaw → M249
Reference: 1,035 mm, 465 mm barrel, height ~240 mm (bipod folded), boxy
receiver with **top feed cover**, **belt box/pouch under receiver** (not a
stick mag), carry handle offset above barrel, heat-shield handguard, gas tube
below barrel, folding bipod at gas block, solid stock with shoulder rest,
front sight post with ears, rear aperture sight.
Current: generic LMG, 0.98 m, bipod deployed making it 0.56 m tall, flat
white/grey, belt box not readable, stock a slab.
Gaps:
- Belt box under receiver as body part (ext = bigger box); feed cover +
  top rail; offset carry handle (strong M249 tell in third person).
- Bipod **folded** along handguard in carry; deploy only prone.
- Heat-shield handguard with slots, barrel + gas tube pair, stock with
  shoulder-rest flip piece, dark finish (white flat colour must go).

### Cross-cutting fixes (all guns)
- **One scale system**: model in metres (1 unit = 1 m), origin at pistol grip,
  same forward axis, `view_scale = 1.0` for all; size differences come from
  the models, not per-gun fudge factors. Re-derive `grip_frac`/`fore_frac`
  from named grip/fore nodes instead of AABB fractions.
- **Base gun first**: recognisable with zero attachments; attachments
  (models_v07) re-proportioned per gun (suppressor length ~180 mm AR,
  ~200 mm sniper; ext mags gun-specific curves, not one camo block).
- **Named parts** in every GLB: `body, barrel, stock, grip, mag, bolt,
  sight_front, sight_rear, attach_*` mounts as empties — enables reload/mag
  animations and attachment fitting without AABB guessing.
- **Silhouette test** as acceptance gate: black-on-white side/top/front
  renders at armory size; if a PUBG player can't name it in 1 second, iterate.
  Check in-hand (hip + ADS), third-person on soldier, and armory.
- Tri budget LOD0 ~8–15k per gun (Bear decimate; Longshot/Wasp/Twin rebuilds
  land in range naturally), consistent material set: dark metal, polymer,
  wood (Bear/Marksman/Twin), tan (Falcon).

## Forma (1.7 MB Rust engine from the reel) — quick check

What it is: **Forma** (github.com/wrong-nebula/forma, created 2 Dec 2026 —
days old), a pure-Rust headless **polyhedral modeling engine built for AI
agents**: declarative "Forma-Pipe" language (`box | bevel | shell | cut`),
semantic selectors instead of vertex indices, strict watertight CSG booleans,
bevel/loft/sweep/pipe/subsurf, zero-GPU 4-view PNG renderer + SVG blueprints,
imports GLB/OBJ/STL, exports GLB/STL/OBJ/3MF/STEP(faceted)/PNG/SVG. Native
binary ~1.7 MB, WASM ~0.8 MB via npm `forma-3d`, MCP server with 4 tools,
GPL-3.0-or-later. It is **not** a Blender rewrite (community note on the viral
post): no animation, rigging, sculpting, materials/PBR pipeline, or UV
authoring; benchmarks are the author's own (12 models, 6 mechanical-part
tasks — flanges/brackets/enclosures, not guns).

Usable here? **Yes for a spike, no as the pipeline (yet):**
- Feasibility on this VM: Node v24 present, so `npx -y forma-3d` WASM route
  needs no install/GPU; native route needs a Rust toolchain build. Memory
  footprint claimed 6–14 MB — trivially light vs headless Blender (~223 MB).
- Fit for guns: hard-surface blockout is exactly its strength — receiver,
  handguard rails, thumbhole boolean, twin barrels, belt box, mag loft along
  a curve. Exact dimensions in metres + dimensioned blueprint output suit
  this spec-driven rebuild.
- Gaps: no UV/material authoring (flat colour + triplanar only), no named
  multi-part scene conventions guaranteed for our `attach_*`/bolt/mag nodes,
  curved ergonomic forms (stock wrist, grip) only via loft/subsurf, project
  is days old with self-reported numbers, GPL tool (using it doesn't taint
  output models, but don't embed the kernel in shipped tooling without
  checking obligations).
- Verdict: **Blender remains the production route** (4.2.3 already in
  `tools/`, existing character/prop scripts, UV + materials + export control).
  Run a time-boxed Forma spike on the **Wasp/Uzi** (boxiest gun, full rebuild
  needed anyway): if Forma blockout → Blender finish beats pure-Blender
  blockout on time/quality, use it for blockouts of Twin/Longshot/Buzzsaw too.
  Don't bet the gun pass on a 9-day-old tool.

### Blender route plan (per gun)
1. Spec card from this doc: overall length, barrel, mag curve, stock, grip
   angle, sight positions — side-profile outline traced as own mesh over a
   dimensioned reference (real-gun photos/blueprints for proportion only).
2. Blockout primitives at true metre scale → bevels (weighted normals) →
   detail tells (sights, selector, charging handle, bands, rib).
3. Named parts + attach empties; UV + shared material set; export GLB.
4. Silhouette renders (side/top/front, black fill) vs PUBG reference shape;
   iterate before texturing.
5. In-engine check: armory, hip, ADS, third-person; grip/fore hand placement;
   only then attachments fitted.

## Implementation order (player visibility)

1. **Viper + Bear** — default ARs, seen every match, in every hand. Viper
   rescale/rebuild to M416 read; Bear mag + tells + decimate. Biggest
   recognition win per hour.
2. **Wasp** — wrong gun (MP5); also the Forma spike pilot. Small, boxy, fast.
3. **Falcon** — right length already; stock/mag/colour fix is contained.
4. **Marksman + Twin** — identity errors (fake mag; pump vs double barrel).
   Marksman quick win first (kill ext-mag, wood/bands/bolt), Twin rebuild.
5. **Longshot** — thumbhole stock + slimming; sniper seen less, but AWM is a
   prestige gun — shape must sell it in armory/lobby.
6. **Buzzsaw** — belt box, folded bipod, carry handle, dark finish.
7. Cross-cutting last-mile: unified scale/axis, attachment re-proportioning,
   silhouette-test pass on all 8, LODs.

## Sources (dimensions / identity)

- HK416/M416: https://en.wikipedia.org/wiki/Heckler_%26_Koch_HK416
- AKM: https://en.m.wikipedia.org/wiki/AKMS#Gallery (880 mm, 415 mm barrel)
- SCAR-L: https://en.wikipedia.org/wiki/MK_17_rifle (889 mm, 355 mm barrel)
- Uzi: https://en.wikipedia.org/wiki/UZI (640 mm ext., mag in grip)
- Kar98k: https://gunspec.io/de/firearms/kar98k (1,110 mm, 600 mm barrel)
- AWM: https://en.wikipedia.org/wiki/Accuracy_International_AWM (1,270 mm,
  686 mm barrel); https://royalarmouries.org/collection/object/object-56790
- S686: https://pubg.fandom.com/wiki/S686 (over/under, Beretta 686);
  https://www.gunsinternational.com/guns-for-sale-online/shotguns/beretta-shotguns-o-u/beretta-s686-special-boxlock-over-under-12-ga-28-barrels.cfm?gun_id=103398540
  (28″ barrels, 45.5″ overall)
- M249: https://en.wikipedia.org/wiki/M249_light_machine_gun (1,035 mm,
  465 mm barrel, belt box/pouch, folding bipod)
- Forma: https://github.com/yewp/forma ;
  https://stringers.io/en/github/gh_wrong-nebula__forma.html ;
  https://dev.to/frankchu/54277-lines-of-rust-behind-formas-17mb-claim-dkd ;
  https://explainx.ai/blog/forma-rust-headless-blender-replacement-mcp-3d-agents-github-december-2026
- Local: `project/scripts/weapons.gd`, `project/assets/models_v03/MANIFEST.md`,
  `project/CREDITS.md`, `screenshots/v07-guns.png`,
  `screenshots/v09-armory-ultra.png`
