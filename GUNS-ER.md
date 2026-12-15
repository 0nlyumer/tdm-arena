# Child ER — Guns EN gaps: glint shape, band cap arc, rear specular, ribs grey

Date: 2026-12-14. EN ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete). Updater/lobby/cloud files nahi chhuay. Character
round concurrent tha — heavy runs process/RAM check se chalaye, kuch
overlap bhi hua (RAM available 612Mi tak gaya, OOM nahi). Darmiyan
character round ki `character_look.gd` EU edit mein comment parentheses
ke andar aa gaya tha, jis se CharacterLook parse error (24 SCRIPT
ERROR) aur harness ruk gaya; ~30 min wait ke baad sirf comment
parentheses ke bahar kiya + aik missing `)` joda (un ki intended
expression wahi), phir fresh `--import` clean. Ye aik line character
round ki hai, guns batch ki nahi — parent note kar le.

## Root-cause measure (pehle, phir tweak)

EN after crops par pixel median (8x standalone, same camera):
band cap arc **(23,25,29)** vs bell (6,7,11) — cap GunMetalKnob
(rough .48/metal .62) specular deta tha, matte nahi tha. Ribs region
(32,34,38), eyecup rim (55,56,57) — albedo pehle hi .0032/.0075,
ambient floor grey deta hai. Rear centre (4,23,47) vs outer
(0,18,42) — oval tha lekin specular absent (sun peechay). Glint
flame shape parhti thi, lens se alag bright.

Pehli iteration mein glint notch/wobble zyada rakha to zigzag scratch
parha — notch 0.58→0.25, wobble 0.045→0.020 karke dobara rebuild
kiya (tris wahi).

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x, do dafa (glint
iteration). Pump aur ext_mag untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard` →
fresh `--import` → harness. Saaray badlav
`tools_src/build_guns_v36.py` mein hain.

1. **Glint faint wisp** — rang lens ke aur qareeb (core
   (0.040,0.082,0.164)→(0.027,0.056,0.122), emission .045→.030;
   halo .018→.011; warm isi tarah kam), halo span 1.15→0.95
   chauraai .10→.075r, core .80→.62/.028→.020r, taper mein halka
   notch (0.25) + wobble .020. Objclose mein ab bohat halki patli
   jhalak hai, flame/leaf shape nahi parhti. Tris wahi. Honest:
   extreme close par ab bhi halki lakeer dikhti hai, asal
   refraction/env probe nahi.
2. **Band cap dark matte** — `cyl_x` mein GunBandTex band ki cap
   faces GunMetalKnob se GunBandMatte (rough .97/metal 0, ribs
   wala, pehle se har scope GLB mein) par. Band arc median
   (23,25,29)→**(16,16,16)**, bell (6,7,11) ke qareeb, neutral
   dark kinara — halka matte arc ghul gaya. Side grain musalsal.
   Tris wahi, naya texture/material nahi. Honest: cap par grain
   nahi (flat matte), kinara ab bhi halka sa alag parhta hai.
3. **Rear eccentric core** — mid ring rho .58→.52r, offset
   dy −.05/−.07r,dz +.08/+.11r → −.09/−.13r,+.14/+.20r; mid
   material outer ke qareeb (qadam ghula), core halka bright
   ((0.008,0.020,0.050)→(0.010,0.026,0.062), emission .024→.032).
   Eyerear mein offset inner-element oval saaf, centre
   (4,23,47)→**(8,29,54)** vs outer (0,16,41). Tris wahi.
   Honest: is light angle par asal specular highlight ab bhi
   nahi (sun peechay hai) — eccentric gradient hi hai, oval
   qareeb se parhta hai.
4. **Eyecup/ribs aur gehre** — GunBandMatte .0032→.0010,
   GunEyecup .0075→.0030 (rough .97/metal 0 wahi). Eyecup rim
   median (55,56,57)→**(47,47,48)**. Tris wahi. Honest: ribs
   region median (32,34,38)→(32,32,36) takreeban wahi — ambient
   floor ki wajah se grey banden ab bhi parhti hain, albedo
   kam karna kaafi nahi; ye gap asal mein baqi hai.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,205,108 → 1,205,124 |
| bear P-47 | 18,314 → 18,314 (0) | 9,337/4,759 → 9,338/4,759 | 838,072 → 838,092 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,796 → 931,812 |
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,017,548 → 1,017,556 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,223/4,192 exact | 733,244 → 733,256 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 946,664 → 946,676 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,448 exact | 1,128,556 → 1,128,560 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 826,712 → 826,720 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,772/4,470 → 8,771/4,470 | 774,572 → 774,580 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 → 9,238/4,707 | 845,296 → 845,320 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 514,016 → 514,024 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,742 → 18,742 (0) | 9,556/4,871 exact | 838,144 → 838,152 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,644 → 105,664 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 206,664 → 206,672 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 202,116/202,164 → 202,124/202,172 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **0 tris** (sab material/ribbon/offset badlav). LOD
decimate variance ±1 teen jagah (bear LOD1 +1, kite LOD1 −1,
hornet LOD2 +1). GLB L0 +4..+24B (material naam/values). Shared
kul **5,999,830 B exact**, 53 files (koi texture nahi badla).
Bare/attach/standalone AABB, grip rh 0.050 harness mein
before/after exact (diff sirf pistol lh_fore animation variance
0.296→0.317).

## Verification

Harness `project/scripts/dev_v88er_guns.gd` + scene (EN pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far receiver
close, attach bare/fitted/full, fitted close crop, objective-below,
parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/er-before.log, er-after.log, 204+204 shots).
Fresh `--import` clean, 0 SCRIPT ERROR (character_look syntax
fix ke baad, oopar note). Sab 44 GLB (13 LOD0 + 26 LOD + 5 attach)
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood (python QA `tools_src/er_qa.py`, logs/er-qa.log).
Screenshots: `screenshots/v88er-{before,after}-*.png`, compare
13 guns + standalone: `v88er-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: glint halki patli
jhalak, flame shape khatam; band cap dark, arc bell mein ghula;
rear offset oval saaf; ribs ab bhi grey banden.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/er-content-check.pck` — pack
154,304,832 B, shared_tex entries maujood (106), tex_bakelite
maujood (92). PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/band/rear/ribs fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EN) | glint faint, band cap dark | **70% barqarar** |
| bear P-47 | 69 (EN) | glint faint, band cap dark | **69% barqarar** |
| falcon P-SCAR | 67 (EN) | band cap dark, rear eccentric | **67% barqarar** |
| buzzsaw P-249 | 68 (EN) | band cap dark, rear eccentric | **68% barqarar** |
| longshot P-AWM | 66 (EN) | glint faint, rear eccentric | **66% barqarar** |
| marksman P-98 | 62 (EN) | band cap dark, rear eccentric | **62% barqarar** |
| crossbow | 63 (EN) | band cap dark, eyecup gehra | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab halki patli jhalak hai, flame shape khatam, lekin
  extreme close par lakeer ab bhi dikhti hai (asal
  refraction/env probe nahi). Phone par test nahi hua.
- Band cap arc bell mein ghul gaya (16 vs 6), lekin cap flat
  matte hai, grain nahi; side grain musalsal hai.
- Rear offset oval saaf hai lekin asal specular highlight is
  light angle par ab bhi nahi; eyecup rim gehra hua lekin ribs
  grey banden ab bhi parhti hain (ambient floor, albedo se hal
  nahi hua).
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi
  (character_look.gd ki aik syntax line oopar note hai).

## Agla qadam

EN ke chaaron gaps par kaam hua — glint shape aur band cap arc
asal mein ghulay, rear oval saaf, ribs grey ab bhi honest gap
hai (ambient/roughness route chahiye, albedo nahi). Agla ho to:
mag spine detail boxes, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
