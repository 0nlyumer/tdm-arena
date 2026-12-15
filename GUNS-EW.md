# Child EW — Guns EV gaps: glint lakeer, rear specular, ribs shape, cap grain

Date: 2026-12-14. EV ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/RAM check
ke saath (available 114MiB–1.5GiB, character round concurrent — RAM
kam par wait kiya, OOM nahi; runtime restart par buzzsaw build dobara
chalaya, pehle 3 guns ke tris log se verified).

## Root-cause measure (pehle, phir tweak)

EV after 8x shots, same boxes apni naap (before harness se exact
repeat): rear centre median (8,30,55) lum 30.8 sd 0.3, outer
(0,15,39) lum 20.0 — flat oval, gradient nahi. Ribs median
(16,16,17) p95 29 — shape crest edges se hi. Glint zone lum 43.2
sd 8.4, extreme crop mein patli scratch-lakeer (core width .020r).
Cap arc median (24,25,29) sd 33.6, bell (83,86,96) — grain halka.

Root causes: (1) rear rough .04–.06 ka specular lobe itna tang ke
sun peechay honay par camera tak nahi aata, sirf emission oval;
(2) glint core .020r chaura = lakeer; (3) EV F0 fix ke baad ribs
itnay gehre ke shape sirf crest; (4) cap annulus patla, UV scale 5
par tex variation kam, rough .95 par grain diffuse nahi parhta.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, red_dot, ext_mag
untouched (warm glint bhi waisa hi). Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard` →
fresh `--import` → harness. Saaray badlav
`tools_src/build_guns_v36.py` mein hain.

1. **Glint lakeer → ghuli crescent** — core width .020r→.034r,
   span .62→.52, halo .075→.095r span .95→.85; core/halo rang aur
   emission ~25% kam. Extreme crop mein scratch-lakeer ki jagah
   chhota naram coating blob; glint zone lum 43.2→43.0, sd
   8.4→8.0 (kul jhalak wahi, lakeer khatam).
2. **Rear specular lobe chaura** — GunLensRear/Mid/Core rough
   .05/.06/.04→.16/.15/.12, metal .68/.62/.70→.45/.42/.50, albedo
   halka oopar, emission halka kam. Rear centre (8,30,55)→
   **(18,42,71)** lum 30.8→43.7, outer (0,15,39)→(6,26,53) lum
   20.0→27.6. Honest: sd ab bhi 0.4 — ye uniform sheen lift hai,
   asal specular gradient nahi; oval ab bhi flat parhta hai,
   env probe/refraction ke baghair yehi had hai.
3. **Ribs shape halka wapas** — GunBandMatte albedo .013→.019
   rough .92→.88, GunEyecup .020→.027 rough .94→.90 (metal 1
   barqarar, F0 floor wapas nahi). Ribs median (16,16,17)→
   **(21,21,23)**, p95 29→36 — rib shape ab crest ke ilawa bhi
   parhti hai, EV grey (31) se bohat neechay.
4. **Band cap grain** — GunBandCap rough .95→.82, metal .85→.60,
   cap planar UV scale 5→11 (wahi shared tex_metal, naya texture
   nahi). Cap arc median (24,25,29)→(29,31,36), lum 44.6→47.8,
   bell exact wahi. Honest: sd 33.6→31.6 — grain variance nahi
   barhi, cap sirf halka bright hua; patlay annulus par grain
   ab bhi halka hi hai, dawa bara nahi.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,019,156 → 1,019,148 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,223/4,192 → 8,222/4,192 | 734,856 → 734,844 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 948,276 → 948,264 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,448 → 12,654/6,449 | 1,130,164 → 1,130,152 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 828,316 → 828,308 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,771/4,470 exact | 776,176 → 776,164 |
| crossbow | 18,742 → 18,742 (0) | 9,557/4,871 → 9,556/4,871 | 839,756 → 839,744 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 208,264 → 208,256 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 203,720/203,768 → 203,704/203,760 |

Baqi 6 guns + red_dot/ext_mag QA mein byte-exact wahi. LOD0 kul
**0 tris**. LOD decimate variance: marksman LOD1 −1, buzzsaw
LOD2 +1, crossbow LOD1 −1. Shared kul **5,999,830 B exact**,
53 files. AABB/grip rh 0.050 harness mein before/after exact
(diff sirf pistol lh_fore animation variance 0.300→0.303,
pistol untouched).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` + scene (EV pattern,
13 guns, standalone): **before aur after same camera, dono
fails=0, 130+130 PASS** (logs/ew-before.log, ew-after.log,
204+204 shots). Fresh `--import` clean, 0 SCRIPT ERROR. Sab
44 GLB extensionsRequired=none, embedded images=0, sab relative
shared URI maujood (python QA `tools_src/ew_qa.py`,
logs/ew-qa.log, baseline logs/ew-baseline-qa.log). Screenshots:
`screenshots/v88ew-{before,after}-*.png`, compare 13 guns +
standalone: `v88ew-compare-{13 guns,standalone}.png` (wide 1920)
— close crop dekh kar tasdeeq: glint naram blob, lakeer khatam;
rear bright neela lekin flat oval; ribs shape zyada parhti hai;
cap arc halka bright, grain halka hi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ew-content-check.pck` — pack
154,316,144 B, log mein shared_tex entries maujood (53 lines),
tex_bakelite maujood. PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EV) | untouched | **70% barqarar** |
| bear P-47 | 69 (EV) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (EV) | glint/rear/ribs/cap | **68% barqarar** |
| falcon P-SCAR | 67 (EV) | glint/rear/ribs/cap | **67% barqarar** |
| longshot P-AWM | 66 (EV) | glint/rear/ribs/cap | **66% barqarar** |
| crossbow | 63 (EV) | glint/rear/ribs/cap | **63% barqarar** |
| marksman P-98 | 62 (EV) | glint/rear/ribs/cap | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint lakeer asal mein ghul gayi, lekin jhalak ab bhi geometry
  crescent hai — asal refraction/env probe nahi, har angle par
  wahi jagah rahegi.
- Rear centre bright hua (lum 31→44) lekin sd 0.4 — specular
  gradient ab bhi absent, eccentric flat oval hi hai. Ye is
  light angle par material tweak ki had hai.
- Ribs shape ab parhti hai (median 21), lekin shade mein ab bhi
  gehra rubber hai; phone par test nahi hua.
- Band cap grain variance nahi barhi (sd 31.6) — patlay annulus
  par grain halka hi rahega jab tak cap geometry chauri na ho.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

EV ke chaar gaps mein glint + ribs root-cause se hal hue, rear/
cap par material had tak pahunche. Agla ho to: mag spine detail
boxes, ya phone touch/gyro/FPS gate — sab parent/Omer par.
