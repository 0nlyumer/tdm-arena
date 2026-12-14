# Child DB — Guns next gaps: lens reflection depth / mag rib alignment / 8x ring squeezed

Date: 2026-12-13. CZ ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
DA character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye, har heavy batch se pehle wait.
Aik pipeline run beech mein sigterm se ruka (scope_4x build par);
verified checkpoint (13 guns + red_dot/scope_2x raw) se baqi subset
dobara chalaya, koi aadha GLB nahi gaya.

## Kya kiya (visible fix, tris ehtiyat)

Sample 13 guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/pump/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x/ext_mag. Pipeline
wahi: builder/detail → `bz_postprocess.sh` → `cb_shared_tex.py`
(shared replace `--discard`, shared set exact pehle jaisa) → LOD
regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → import → harness.

1. **Lens reflection depth** — red-dot lens 3-station se 4-station
   gehra convex (base → bulge → lamba shoulder slope → chhota front
   cap), seg 18→14 + ring verts 20→18 karke **net −4 tris/gun**;
   `GunLensDot` purple-ruby coating base (0.020,0.003,0.014),
   rough 0.07→0.04, metallic 0.38→0.62, emission 0.15→0.10 —
   shoulder par chhota tez highlight + gehra rang-biranga kinara.
   Scope objective (standalone + in-gun v37/v40) flat cylinder disc
   ki jagah convex loft (seg18, tris +0 exact), `GunLensDark`
   gehra neela coating rough 0.15→0.05 / metallic 0.4→0.65.
   Front extents sab exact pehle jaisay.
2. **Mag rib alignment** — asal wajah: texture band world-Z box UV
   par tha, geometry rib centreline par, dono kabhi align nahi
   hotay thay. Ab `mag_loft` centreline UV deta hai: 3 stamped
   cycles, texture V phase se bandha — band ridge (0.34) geometry
   bump peak par, groove (0.18) uthan se pehle; bump 0.055→0.075
   env-fade ke saath. Band ab curve ke perpendicular chalta hai
   (ext_mag/bear close crop mein wazeh), double-line khatam.
   Tris +0, shared texture exact wahi (53 files, 5,984,706 B).
3. **8x ring squeezed** — standalone scope_8x par rear ring band
   (−79..−61mm) mag ring (−86..−74mm) se overlap karta tha.
   Sirf 8x par rear ring aagay (centre −70.2→−57mm, band
   −66..−48mm, mag se 8mm saaf gap); decal zone band ke aagay se
   (sx 52→50.7mm, pura "TDM ARENA" ab bhi saaf). AABB exact
   (0.260×0.078×0.071), tris +0. 2x/4x untouched.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,970 → 26,966 (−4) | 13,751/7,007 → 13,749/7,007 | 1,201,060 → 1,200,636 |
| bear P-47 | 18,462 → 18,458 (−4) | 9,413/4,797 → 9,411/4,794 | 838,428 → 837,616 |
| wasp P-Uzi | 20,252 → 20,248 (−4) | 10,326/5,262 → 10,323/5,261 | 930,344 → 925,568 |
| falcon P-SCAR | 22,632 → 22,632 | 11,536/5,879 → 11,537/5,879 | 1,014,568 → 1,014,092 |
| marksman P-98 | 16,194 → 16,194 | 8,256/4,209 → 8,256/4,209 | 732,524 → 732,048 |
| longshot P-AWM | 21,484 → 21,484 | 10,954/5,580 → 10,954/5,582 | 940,780 → 940,296 |
| buzzsaw P-249 | 24,886 → 24,886 | 12,688/6,465 → 12,688/6,466 | 1,127,740 → 1,127,264 |
| ridge P-24 | 17,574 → 17,574 | 8,960/4,567 → 8,959/4,567 | 824,488 → 824,204 |
| kite P-SKS | 17,310 → 17,310 | 8,826/4,497 → 8,824/4,497 | 772,004 → 770,888 |
| hornet P-UMP | 18,170 → 18,166 (−4) | 9,263/4,720 → 9,261/4,718 | 842,576 → 837,800 |
| pistol P-92 | 10,912 → 10,908 (−4) | 5,562/2,834 → 5,560/2,833 | 510,984 → 508,384 |
| pump P-1897 | 10,110 → 10,110 | 5,154/2,627 → 5,154/2,627 | 450,124 → 450,124 exact |
| crossbow | 18,808 → 18,808 | 9,590/4,888 → 9,590/4,888 exact | 836,892 → 836,412 |
| attach red_dot | 1,978 → 1,974 (−4) | — | 103,240 → 102,820 |
| attach scope_2x/4x/8x | 4,298 → 4,298 | — | 197,560/568/552 → 197,084/088/072 |
| attach ext_mag | 812 → 812 | — | 30,620 → 28,572 |

Sample LOD0 kul **−20 tris** (5 red-dot guns × −4), attach −4,
scope/ext_mag +0. Shared kul **5,984,706 B exact**, 53 files.
Bare/attach/standalone AABB harness mein exact pehle jaisa
(ARMORY/ATTACH/STANDALONE diff khali; sirf longshot LOD1 AABB
height 0.319→0.318 decimate variance), grip/fore frac exact
(rh 0.050, lh_fore 0.053; pistol lh_fore animation variance).

## Verification

Harness `project/scripts/dev_v84db_guns.gd` + scene (CZ pattern,
13 sample guns, standalone red-dot front + ext_mag + scope
2x/4x/8x): armory, far side, top, receiver/stock/mag/grip close,
far receiver close, attach bare/fitted/full, fitted close crop,
shared-tex check, LOD attach node, stand grip — **before aur
after same camera, dono fails=0** (logs/db-before.log,
db-after.log, 163+163 shots). TEX ok/null pehle jaisa exact
(null=0 sab). Import clean, harness/import 0 SCRIPT ERROR.
Sab 44 GLB (13 LOD0 + 26 LOD + 5 attach) extensionsRequired=none,
embedded images=0, sab relative URI. Screenshots:
`screenshots/v84db-{before,after}-*.png`, compare 13 guns +
standalone: `v84db-compare-{13 guns,standalone}.png` — close crop
dekh kar tasdeeq: lens gehra purple-ruby + chhota tez highlight +
front cap step; mag band curve ke saath aligned (ext_mag wazeh,
bear par naram); 8x rear ring mag se alag saaf band, decal pura.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/db-content-check.pck` — pack mein
shared_tex maujood. PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Material/UV/alignment fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| bear P-47 | 69 (CZ) | lens coating + mag rib aligned | **69% barqarar** |
| crossbow | 63 (CZ) | scope objective convex (in-gun) | **63% barqarar** |
| viper/falcon/marksman | 70/67/62 (CZ) | lens/mag alignment sudhaar | **barqarar** |
| longshot/buzzsaw | 66/68 (CZ) | objective convex / mag aligned | **barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Lens reflection ab coating material + gehra convex hai lekin
  asal refraction/environment reflection nahi (env probe nahi) —
  highlight chhota hai, gehra glass hi parhta hai, pehle se behtar.
- Mag rib ab aligned hai lekin 3 cycles chaure hain (asal mag par
  zyada bareek ribs hotay hain); spine detail boxes apni jagah
  alag parhtay hain, UV seam mag ke aglay kinare par hai.
- 4x par mag-ring/ring-band overlap ab bhi hai (is round mein
  sirf 8x theek hua, jahan squeezed sab se wazeh tha); 8x decal
  52→50.7mm halka chhota.
- Tris kul −24 rebuild sample par, lekin phone FPS test nahi
  hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. DA character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

CZ ke teeno gaps band (lens reflection depth, mag rib alignment,
8x ring squeezed). Agla ho to: 4x ring overlap, bareek mag ribs
(rings barha kar tris budget ke saath), ya phone touch/gyro/FPS
gate — sab parent/Omer par.
