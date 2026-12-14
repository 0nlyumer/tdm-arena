# Child EF — Guns ED gaps: glint/red-dot, band blend, rear dome, top defects

Date: 2026-12-14. ED ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character EE concurrent tha — heavy runs
process-check se sequential chalaye (aik import overlap hua, dono saaf nikle).

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → import → harness.

1. **Glint painted leaf ghula + red-dot warm** — scope halo chaura
   lekin rang lens base ke bilkul qareeb ((0.008,0.020,0.045)→
   (0.007,0.018,0.042), emission 0.008→0.004, span 1.25→1.45,
   half-w 0.09→0.13: gradient ghulna), core chhota patla (span
   0.62→0.50, half-w 0.018→0.014, emission 0.035→0.022), taper
   sin^2→sin^2.5. Red-dot ruby lens par neela crescent alag
   parhta tha — ab alag warm material (GunLensGlintWarm
   magenta-ruby (0.050,0.009,0.032), soft (0.030,0.006,0.022)),
   `lens_glint(warm=True)` sirf red-dot sites par. Reddot-front
   crop mein crescent ab gehra purple-ruby hai, lens mein ghula,
   neela alag nahi. Tris wahi. Honest: scope objclose mein
   halka leaf silhouette ab bhi parhta hai, asal refraction nahi.
2. **Ring band flat grey patti tube mein ghuli** — GunBandMatte
   (0.012, rough 0.84, metal 0.22) flat halki grey patti thi;
   ab gehra anodized (0.008,0.0085,0.0095), rough 0.55, metal
   0.65 — tube jaisa sheen gradient, ringband crop mein band
   ab textured tube ke saath ghula parhta hai, alag slab nahi.
   Objective ring bhi yahi material. Tris wahi. Honest: band
   ab bhi untextured hai, qareeb se texture farq parhta hai.
3. **Rear lens 2-ring dome** — single centre fan cone jaisa flat
   parhta tha. Ab mid ring (rho 0.58r, centre se 0.84mm aagay)
   ke saath gol normal gradient, dome 3.0mm wahi, AABB exact;
   GunLensRear rough 0.07→0.05, metal 0.55→0.68, emission
   0.03→0.018. +48 tris har scope site, funding eyecup ribs
   verts −4 har site (22→18 guns, 21→17 attach), net 0.
   Eyerear crop mein lens gehra navy hai, centre dome halka
   alag parhta hai. Honest: is light angle par specular
   highlight ab bhi nazar nahi aata — lens zyada tar flat
   gehra hi hai, convex sirf halka mehsoos hota hai.
4. **Top close defects (before crops se)** — (a) knob/turret cap
   face flat halki grey disc thi (GunMetalKnob (0.020), rough
   0.52, metal 0.45) → anodized dark (0.011,0.0115,0.0125),
   rough 0.48, metal 0.62. Ringband/knobcap mein cap ab tube
   jaisi kaali hai, digit/tick contrast barqarar. (b) eyecup
   ribs halki grey banden theen (GunDetailDark diffuse lift) →
   GunBandMatte anodized dark, eyerear mein ribs ab eyecup ke
   saath ghuli kaali hain. Tris wahi (rib verts funding item 3).

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,204,796 → 1,204,804 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 837,764 → 837,772 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,488 → 931,820 |
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,013,360 → 1,013,688 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,223/4,192 exact | 729,388 → 729,396 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 942,804 → 942,812 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,448 → 12,654/6,449 | 1,124,364 → 1,124,696 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 822,852 → 822,860 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,772/4,470 → 8,771/4,470 | 770,716 → 770,724 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,707 → 9,238/4,706 | 844,992 → 845,000 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 513,704 → 513,716 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,742 → 18,742 (0) | 9,556/4,871 → 9,557/4,871 | 834,276 → 834,288 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,336 → 105,340 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 202,184 → 202,508 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 197,628/197,680 → 197,956/198,008 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **0 tris** (dome +48 / ribs −48 har scope site, baqi
material-only). LOD decimate variance ±1 chaar jagah (buzzsaw
LOD2 +1, kite LOD1 −1, hornet LOD2 −1, crossbow LOD1 +1).
GLB red-dot/warm-material wali guns +~330B (2 naye warm
material), scope guns +8B (dome verts), attach scopes +~325B
(warm material attach export mein retain). Shared kul
**5,999,830 B exact**, 53 files (koi texture nahi badla).
Bare/attach/standalone AABB, grip rh 0.050, TEX ok/null harness
mein before/after exact (diff sirf pistol lh_fore animation
variance 0.298→0.300).

## Verification

Harness `project/scripts/dev_v88ef_guns.gd` + scene (ED pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/ef-before.log, ef-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24
LOD + 4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI maujood (python QA, logs/ef-qa.log).
Screenshots: `screenshots/v88ef-{before,after}-*.png`, compare
13 guns + standalone: `v88ef-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: red-dot crescent
warm ruby ghula; band anodized tube-blend; knob cap kaala;
eyecup ribs kaali; rear dome centre halka alag.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ef-content-check.pck` — pack
188,101,680 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/band/rear/cap fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (ED) | warm glint, cap dark | **70% barqarar** |
| bear P-47 | 69 (ED) | warm glint, cap dark | **69% barqarar** |
| falcon P-SCAR | 67 (ED) | band blend, dome 2-ring | **67% barqarar** |
| buzzsaw P-249 | 68 (ED) | band blend, cap dark | **68% barqarar** |
| longshot P-AWM | 66 (ED) | glint ghula, dome 2-ring | **66% barqarar** |
| marksman P-98 | 62 (ED) | band blend, dome 2-ring | **62% barqarar** |
| crossbow | 63 (ED) | band blend, cap dark | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Scope glint ab halka hai lekin objclose mein painted leaf
  silhouette ab bhi parhta hai (asal refraction/env probe
  nahi). Red-dot warm crescent ghul gaya, shape qareeb se
  ab bhi halki parhti hai. Phone par test nahi hua.
- Ring band tube mein ghul gaya, lekin untextured hai — extreme
  close par textured tube se texture farq parhta hai.
- Rear lens 2-ring dome + specular material hai, lekin is
  light angle par highlight nazar nahi aata; lens zyada tar
  flat gehra navy hi parhta hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater rounds ki files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

ED ke chaaron gaps par kaam hua (glint painted/red-dot neela,
band flat matte, rear dome flat, cap/rib grey defect) — rear
highlight aur scope glint leaf ab bhi honest gap hain. Agla ho
to: mag spine detail boxes, rear lens faint highlight crescent
(painted risk ke saath), ya phone touch/gyro/FPS gate — sab
parent/Omer par.
