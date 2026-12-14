# Child ED — Guns EB gaps: glint, digit 2, band sheen, rear lens, top defects

Date: 2026-12-14. EB ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character EC concurrent tha — heavy runs
(Blender/Godot) process-check se sequential chalaye.

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → import → harness.

1. **Glint dark crescent silhouette kam** — EB crop mein glint lens
   se gehra teal crescent parhta tha. Rang lens coating neelay ke
   qareeb halka (core (0.030,0.055,0.065)→(0.020,0.045,0.070),
   emission 0.05→0.035, halo (0.014,0.028,0.038)→(0.008,0.020,0.045)
   emission 0.014→0.008), halo span 1.55→1.25 / half-w 0.13→0.09,
   core span 0.84→0.62 / half-w 0.026→0.018, siron par taper
   sin^1.25→sin^2. Objclose/red-dot front mein crescent ab chhota
   aur halka hai. Tris wahi. Honest: qareeb se ab bhi painted
   crescent hi hai, asal refraction nahi.
2. **Digit "2" top edge pura** — wajah glyph UV exact kinare par tha
   (cell mein y 39..81/120), texture filtering oopar kinara kaat
   deti thi. UV padding ke saath 36..84/120 (0.30–0.70), quad
   radial half-height r*0.085→0.095 taake digit size wahi rahay.
   Knobcap crop mein "2 4 6 8 10 12" saaray puray parhtay hain,
   "2" ka oopar arc ab kata nahi. Tris wahi.
3. **Ring band smooth sheen patti khatam** — band/obj-ring ke liye
   naya matte untextured GunBandMatte (rough 0.52→0.84, metal
   0.45→0.22, rang gehra (0.012,0.013,0.014); attach/v37/v40
   teenon). Ringband/turrettop crop mein chauri grey sheen strip
   gayi, band ab matte gehra hai. Honest: band ab bhi smooth
   untextured patti hai, textured tube se alag parhta hai — lekin
   chamak wali patti nahi rahi.
4. **Rear lens gehra + dome bara + inner ring metallic** — alag
   GunLensRear coating (base (0.004,0.010,0.030), rough 0.07,
   metal 0.55, emission 0.03 — flat neela wash kam), dome
   1.8→3.0mm (centre eyecup kinare se ab bhi ~1mm recessed, AABB
   exact), inner ring halka metallic (0.030, rough 0.45, metal
   0.60), ring rho 0.92–1.28r→0.88–1.22r aur 0.3mm aagay taake
   retaining lip lens kinare par parhay. Eyerear crop mein lens
   ab gehra navy hai, kaala inner annulus saaf hai. Honest: dome
   highlight is light angle par ab bhi nazar nahi aata, lens
   zyada tar flat gehra hi parhta hai.
5. **Top close defects (before crops se)** — (a) turret tick box
   cap top se coplanar tha, turrettop crop mein z-fight dhaariyan
   theen → patla quad exact top par, cap 0.2mm neechay, AABB
   exact, box 12→quad 2 tris (−10 har scope site). Tick ab saaf
   patli safed line hai, dhaariyan khatam. (b) knob tick ab bhi
   chunky rectangle tha → 1.6→1.1mm chaura, lambai r*0.42–0.80→
   0.48–0.78. Knobcap mein tick patli line parhta hai.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,204,800 → 1,204,796 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 837,764 exact |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,488 exact |
| falcon P-SCAR | 22,592 → 22,582 (−10) | 11,517/5,869 → 11,512/5,866 | 1,012,248 → 1,013,360 |
| marksman P-98 | 16,138 → 16,128 (−10) | 8,227/4,194 → 8,223/4,192 | 727,964 → 729,388 |
| longshot P-AWM | 21,388 → 21,378 (−10) | 10,904/5,558 → 10,899/5,555 | 941,380 → 942,804 |
| buzzsaw P-249 | 24,830 → 24,820 (−10) | 12,659/6,452 → 12,654/6,448 | 1,123,256 → 1,124,364 |
| ridge P-24 | 17,498 → 17,488 (−10) | 8,922/4,547 → 8,917/4,545 | 821,420 → 822,852 |
| kite P-SKS | 17,214 → 17,204 (−10) | 8,777/4,472 → 8,772/4,470 | 769,292 → 770,716 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,707 exact | 844,992 exact |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 513,704 exact |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,752 → 18,742 (−10) | 9,561/4,873 → 9,556/4,871 | 833,168 → 834,276 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,336 exact |
| attach scope_2x | 4,274 → 4,264 (−10) | — | 201,072 → 202,184 |
| attach scope_4x/8x | 4,274 → 4,264 (−10) | — | 196,532/196,576 → 197,628/197,680 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **−70 tris** (7 scope guns × −10 turret tick quad),
attach scopes −10 har aik, red-dot guns/attach 0. Scope GLB
~+1.1KB har aik (do naye material GunBandMatte/GunLensRear),
baqi exact ya halke chhotay. Shared kul **5,999,830 B exact**,
53 files (koi texture nahi badla). Bare/attach/standalone AABB,
grip rh 0.050, TEX ok/null harness mein before/after exact
(diff sirf tag line).

## Verification

Harness `project/scripts/dev_v88ed_guns.gd` + scene (EB pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/ed-before.log, ed-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24
LOD + 4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI maujood (python QA, logs/ed-qa.log).
Screenshots: `screenshots/v88ed-{before,after}-*.png`, compare
13 guns + standalone: `v88ed-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: digit "2" pura, knob
tick patla; glint chhota halka; band sheen strip gayi; turret
tick dhaariyan khatam; eyerear gehra navy + kaala inner annulus.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ed-content-check.pck` — pack
188,092,032 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/digit/band/rear-lens fix par +1 ka dawa nahi — category
wahi rehti hai. Standalone attach sudhaar gun score band nahi
badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EB) | glint chhota, knob tick patla | **70% barqarar** |
| bear P-47 | 69 (EB) | glint chhota, knob tick patla | **69% barqarar** |
| falcon P-SCAR | 67 (EB) | digit pura, band matte, rear gehra | **67% barqarar** |
| buzzsaw P-249 | 68 (EB) | digit pura, band matte | **68% barqarar** |
| longshot P-AWM | 66 (EB) | glint chhota, rear dome gehra | **66% barqarar** |
| marksman P-98 | 62 (EB) | digit pura, rear dome gehra | **62% barqarar** |
| crossbow | 63 (EB) | digit pura, band matte | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab chhota/halka hai lekin qareeb se painted crescent hi
  hai (asal refraction/env probe nahi); red-dot ruby lens par
  neela crescent ab bhi alag parhta hai. Phone par test nahi hua.
- Digit "2" pura hai lekin baqi digits ki tarah chhota hai;
  knobcap extreme close par hi saaf parhta hai, door se nahi.
- Ring band sheen strip gayi, lekin band ab flat matte patti hai
  — textured tube ke saath ab bhi alag parhta hai, ghula nahi.
- Rear lens gehra navy + inner annulus saaf hai, lekin dome
  highlight light angle par nazar nahi aata; lens zyada tar flat
  gehra hi parhta hai, convex mehsoos nahi hota.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater rounds ki files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

EB ke paanchon gaps band (glint painted close, digit 2 clipped,
band smooth sheen, rear dome/ring flat blue, turret tick z-fight
+ knob tick chunky defect). Agla ho to: mag spine detail boxes,
band texture wapas la kar sheen kam, ya phone touch/gyro/FPS
gate — sab parent/Omer par.
