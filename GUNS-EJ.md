# Child EJ — Guns EH gaps: glint arc shape, band UV dhaari, rear core circle, ribs/tick

Date: 2026-12-14. EH ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character EI concurrent tha — heavy runs
(Blender/Godot) process-check/wait se sequential chalaye. Aik runtime
restart par scope_8x build kata, sirf wahi dobara chalaya (tris exact).

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → import → harness.
Saaray badlav `tools_src/build_guns_v36.py` mein hain.

1. **Glint leaf → rim-hug crescent** — symmetric taper+curl andar
   ki taraf nok wala leaf/shark-fin deta tha. Ab asymmetric
   ribbon: bahar kinara rim circle par sabit (halo rho 0.765,
   lens cap kinara ~0.775), andar kinara sin^1.5 taper se siron
   par bahar kinare se milta hai — sliver rim se chipka, nok
   andar nahi latakti. Halo span 1.55→1.35 chauraai 0.13r sirf
   darmiyan mein, core rho 0.755 patli 0.035r line. Rang aur
   bright (core (0.040,0.095,0.155)→(0.058,0.128,0.200)
   emission 0.045→0.060; halo emission 0.012→0.026; warm ruby
   bhi isi tarah). Objclose mein crescent ab rim ke saath patli
   bright arc hai, pehle se chhoti. Tris wahi. Honest: qareeb
   se teal arc shape ab bhi parhti hai, asal refraction nahi —
   sudhaar hai, khatam nahi.
2. **Band cylindrical UV** — box-UV dominant-axis switch par
   side angle par vertical dhaariyan/seam deta tha. GunBandTex
   walay cyl_x/cyl_x_open (ring band + objective ring, sab
   sites) ab primitive cylinder ki wrap UV rakhte hain, tube
   grain jaisi orientation/scale (texture U gun axis length*5,
   V gird circumference*5), `keep_uv` se box-UV overwrite nahi.
   Ringband crop mein band par grain musalsal hai, vertical
   dhaariyan khatam. Tris wahi, naya texture nahi. Honest:
   objclose mein mount band ab bhi halki silver arc parhta hai
   (texture ka halka hissa + sheen), aur band cap annulus par
   grain anisotropic hai.
3. **Rear core 3-step gradient** — centre fan ka kinara sakht
   circle tha. Darmiyani ring band ab alag GunLensRearMid
   (0.007,0.018,0.046), core specular zyada (rough 0.08→0.04,
   metal 0.50→0.70, emission 0.032→0.028) — outer/mid/core
   har qadam chhota. Eyerear mein sakht circle ghul gaya,
   centre halka gradient parhta hai. Tris wahi. Honest: is
   light angle par asal specular highlight ab bhi nahi, do
   halke qadam qareeb se parh sakte hain.
4. **Top close defects (before crops se)** — (a) eyecup ribs
   halki grey metallic banden theen: GunBandMatte (ab sirf
   ribs par hai) rubber matte gehra (rough 0.55→0.92, metal
   0.65→0.05, rang gehra). Eyerear mein ribs pehle se gehri
   hain lekin ambient mein ab bhi grey banden parhti hain —
   honest, aadha sudhaar. (b) knob tick safed rectangle tha:
   0.7→0.55mm, lambai r*0.58–0.76, rang GunBoltSilver→
   GunRecessInner mid-grey. Knobcap mein tick ab patli mid-grey
   index line hai, digit contrast barqarar. Tris wahi.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 → 13,752/7,008 | 1,205,128 → 1,205,120 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 → 9,337/4,759 | 838,096 → 838,088 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,820 → 931,812 |
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,017,724 → 1,018,108 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,222/4,192 exact | 733,424 → 733,804 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 946,840 → 947,224 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,449 exact | 1,128,732 → 1,129,112 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 827,116 → 827,272 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,770/4,470 → 8,771/4,470 | 774,748 → 775,128 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,707 → 9,238/4,706 | 845,320 → 845,316 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 514,036 → 514,028 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,742 → 18,742 (0) | 9,557/4,871 exact | 838,544 → 838,704 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,668 → 105,660 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 206,840 → 207,220 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 202,292/202,344 → 202,672/202,720 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **0 tris** (sab material/UV/ribbon-position badlav).
LOD decimate variance ±1 chaar jagah (viper LOD2 −1, bear
LOD1 −1, kite LOD1 +1, hornet LOD2 −1). GLB scope guns/attach
+~380B (naya GunLensRearMid material), ridge/crossbow +~160B,
red-dot guns/attach −8B (tick material dedup). Shared kul
**5,999,830 B exact**, 53 files (koi texture nahi badla).
Bare/attach/standalone AABB, grip rh 0.050, TEX ok/null harness
mein before/after exact (diff sirf pistol lh_fore animation
variance 0.314→0.296).

## Verification

Harness `project/scripts/dev_v88ej_guns.gd` + scene (EH pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/ej-before.log, ej-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 44 GLB (13 LOD0 + 26 LOD +
5 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI maujood (python QA, logs/ej-qa.log).
Screenshots: `screenshots/v88ej-{before,after}-*.png`, compare
13 guns + standalone: `v88ej-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: glint rim crescent
bright chhoti; band grain musalsal, vertical dhaari khatam;
rear core sakht circle ghula; tick patli mid-grey; ribs gehri
lekin ab bhi grey banden.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ej-content-check.pck` — pack
190,577,584 B, shared_tex entries maujood, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/band/rear/ribs/tick fix par +1 ka dawa nahi — category
wahi rehti hai. Standalone attach sudhaar gun score band nahi
badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EH) | glint crescent, tick mid-grey | **70% barqarar** |
| bear P-47 | 69 (EH) | glint crescent, tick mid-grey | **69% barqarar** |
| falcon P-SCAR | 67 (EH) | band cyl-UV, rear 3-step | **67% barqarar** |
| buzzsaw P-249 | 68 (EH) | band cyl-UV, rear 3-step | **68% barqarar** |
| longshot P-AWM | 66 (EH) | glint crescent, rear 3-step | **66% barqarar** |
| marksman P-98 | 62 (EH) | band cyl-UV, rear 3-step | **62% barqarar** |
| crossbow | 63 (EH) | band cyl-UV, tick mid-grey | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint rim crescent hai lekin qareeb se teal arc shape ab bhi
  parhti hai (asal refraction/env probe nahi). Phone par test
  nahi hua.
- Band UV dhaariyan khatam, lekin objclose mein mount band
  halki silver arc ab bhi parhta hai; cap annulus grain
  anisotropic hai.
- Rear core sakht circle ghul gaya lekin asal specular
  highlight is light angle par ab bhi nahi; eyecup ribs gehri
  hui lekin grey banden ab bhi parhti hain.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater/other rounds
  ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

EH ke chaaron gaps par kaam hua (glint arc shape, band UV
dhaari, rear core circle, ribs/tick) — glint shape, band silver
arc aur ribs grey ab bhi honest gap hain. Agla ho to: mag spine
detail boxes, band material sheen tube-match, ya phone
touch/gyro/FPS gate — sab parent/Omer par.
