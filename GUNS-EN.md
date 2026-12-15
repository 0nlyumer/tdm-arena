# Child EN — Guns EJ gaps: glint teal arc, band silver arc, rear specular, ribs grey

Date: 2026-12-14. EJ ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete). Updater/lobby/cloud files nahi chhuay. Character
round concurrent tha — heavy runs (Blender/Godot) process/RAM check aur
wait se sequential chalaye. Aik runtime restart par LOD postprocess kata
(hornet lod2 tak ho gaya tha), sirf baqi pistol/crossbow LOD postprocess
+ shared LOD externalize dobara chalaya (tris exact).

## Root-cause measure (pehle, phir tweak)

EJ after crops par pixel median (8x standalone, same camera):
band silver arc **(89,94,99)** vs bell (16,18,22); band side ringband
median (36,36,42) vs tube (55,57,60) — side theek, masla sirf flat cap
annulus ka tha (normal +x, sun/camera specular flash, metal .80, rough
tex .37). Cap UV strip ka texture average poori texture jaisa tha
(36.3 vs 36.3) — texture patch wajah nahi, geometry/specular wajah hai.
Glint hue G/B ratio .64 vs lens .40 — teal alag parhta tha, symmetric
sin taper saaf leaf shape deta tha. Ribs median (31,32,37): albedo
.0055 par ambient+sun se grey, eyecup .013 se contrast ulta tha. Rear
centre (8,29,53) vs outer (1,21,44): concentric 3-step target, sun
scope ke peechay hai is liye asal specular highlight is angle par
mumkin nahi — gradient hi compromise hai.

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → fresh `--import` →
harness. Saaray badlav `tools_src/build_guns_v36.py` mein hain.

1. **Glint irregular neela wisp** — hue lens neelay ki taraf
   (core (0.058,0.128,0.200)→(0.040,0.082,0.164), G/B .64→.50;
   emission (0.35,0.55,0.72)@.060→(0.22,0.42,0.78)@.045; halo aur
   warm ruby isi tarah kam), ribbon taper asymmetric
   (sin(pi*t^1.45)^1.6, peak aik taraf) + bahar kinara ±2.8% wobble,
   halo span 1.35→1.15 chauraai .13→.10r, core .95→.80/.035→.028r.
   Objclose mein ab chhoti irregular neeli jhalak hai, teal leaf
   nahi. Tris wahi. Honest: qareeb se shape ab bhi parhti hai, asal
   refraction/env probe nahi — sudhaar hai, khatam nahi.
2. **Band cap matte anodized** — `cyl_x` mein GunBandTex walay band
   ki cap faces (local normal ±z) ab GunMetalKnob slot par hain,
   side textured grain wahi; GunBandTex metal .80→.70. Band arc
   median (89,94,99)→**(73,73,75)**, silver grain flash khatam, ab
   flat matte ring kinara parhta hai. Ringband side grain musalsal,
   cap kinara gehra line. Tris wahi, naya texture/material nahi
   (GunMetalKnob pehle se har scope GLB mein tha). Honest: cap arc
   bell se ab bhi halka hai (73 vs 16) — matte kinara hai, ghula
   nahi.
3. **Rear offset core** — mid ring/centre halka offset (dy −.05/−.07r,
   dz +.08/+.11r), qadam aur qareeb (mid (0.0062,0.016,0.042), core
   (0.008,0.020,0.050), emission kam). Eyerear mein concentric target
   ki jagah offset inner-element oval, gradient naram (centre
   (8,29,53)→(4,23,47)). Tris wahi. Honest: is light angle par asal
   specular highlight ab bhi nahi (sun peechay hai), oval qareeb se
   parhta hai.
4. **Eyecup ribs gehre** — GunBandMatte (0.0055,0.0058,0.0065)
   rough .92 metal .05 → (0.0032,0.0034,0.0038) rough .97 metal 0;
   GunEyecup .013→.0075 taake ribs/eyecup contrast ulta na ho. Ribs
   median (31,32,37)→**(26,27,36)**. Tris wahi. Honest: ribs ab bhi
   grey banden parhti hain, pehle se gehri — aadha sudhaar.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,008 → 13,752/7,009 | 1,205,120 → 1,205,108 |
| bear P-47 | 18,314 → 18,314 (0) | 9,337/4,759 exact | 838,088 → 838,072 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,812 → 931,796 |
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,018,108 → 1,017,548 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,222/4,192 → 8,223/4,192 | 733,804 → 733,244 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 947,224 → 946,664 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,449 → 12,654/6,448 | 1,129,112 → 1,128,556 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 827,272 → 826,712 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,771/4,470 → 8,772/4,470 | 775,128 → 774,572 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 exact | 845,316 → 845,296 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 514,028 → 514,016 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,742 → 18,742 (0) | 9,557/4,871 → 9,556/4,871 | 838,704 → 838,144 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,660 → 105,644 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 207,220 → 206,664 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 202,672/202,720 → 202,116/202,164 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **0 tris** (sab material/ribbon/offset badlav). LOD decimate
variance ±1 paanch jagah (viper LOD2 +1, marksman LOD1 +1, buzzsaw
LOD2 −1, kite LOD1 +1, crossbow LOD1 −1). GLB scope guns/attach
−~560B (cap primitive split par dedup), red-dot guns −12/−16/−20B.
Shared kul **5,999,830 B exact**, 53 files (koi texture nahi badla).
Bare/attach/standalone AABB, grip rh 0.050 harness mein before/after
exact (diff sirf TEX ok −1 scope guns par — band cap ab untextured
GunMetalKnob hai, null=0 barqarar — aur pistol lh_fore animation
variance 0.297→0.313).

## Verification

Harness `project/scripts/dev_v88en_guns.gd` + scene (EJ pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far receiver
close, attach bare/fitted/full, fitted close crop, objective-below,
parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/en-before.log, en-after.log, 204+204 shots).
Fresh `--import` clean, 0 SCRIPT ERROR. Sab 44 GLB (13 LOD0 + 26 LOD
+ 5 attach) extensionsRequired=none, embedded images=0, sab relative
shared URI maujood (python QA `tools_src/en_qa.py`, logs/en-qa.log).
Screenshots: `screenshots/v88en-{before,after}-*.png`, compare
13 guns + standalone: `v88en-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: glint chhoti irregular
neeli jhalak; band cap matte kinara, silver flash khatam; rear
offset oval naram; ribs gehri lekin ab bhi grey banden.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/en-content-check.pck` — pack
154,159,344 B, shared_tex entries maujood, tex_bakelite maujood.
PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/band/rear/ribs fix par +1 ka dawa nahi — category wahi rehti
hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EJ) | glint irregular, band cap matte | **70% barqarar** |
| bear P-47 | 69 (EJ) | glint irregular, band cap matte | **69% barqarar** |
| falcon P-SCAR | 67 (EJ) | band cap matte, rear offset | **67% barqarar** |
| buzzsaw P-249 | 68 (EJ) | band cap matte, rear offset | **68% barqarar** |
| longshot P-AWM | 66 (EJ) | glint irregular, rear offset | **66% barqarar** |
| marksman P-98 | 62 (EJ) | band cap matte, rear offset | **62% barqarar** |
| crossbow | 63 (EJ) | band cap matte, ribs gehre | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint chhoti irregular neeli jhalak hai lekin qareeb se shape ab
  bhi parhti hai (asal refraction/env probe nahi). Phone par test
  nahi hua.
- Band silver flash khatam, lekin cap kinara bell se halka matte
  arc ab bhi parhta hai (73 vs 16); cap annulus par grain nahi
  (flat anodized), side grain musalsal hai.
- Rear concentric target ghula lekin asal specular highlight is
  light angle par ab bhi nahi; eyecup ribs gehri hui lekin grey
  banden ab bhi parhti hain.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

EJ ke chaaron gaps par kaam hua (glint teal arc, band silver arc,
rear specular/concentric, ribs grey) — glint shape, band cap arc aur
ribs grey ab bhi honest gap hain. Agla ho to: mag spine detail
boxes, ya phone touch/gyro/FPS gate — sab parent/Omer par.
