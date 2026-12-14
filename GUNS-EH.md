# Child EH — Guns EF gaps: glint leaf, band untextured, rear flat navy, knob tick

Date: 2026-12-14. EF ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character/other rounds concurrent thay —
heavy runs (Blender/Godot) process-check/wait se sequential chalaye
(aik import overlap EI se hua, timeout ke baad sequential rerun saaf).

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → import → harness.

1. **Glint kaala leaf → rim crescent bright** — EF objclose mein
   glint lens gradient se gehra kaala leaf/shark-fin parhta tha
   (darkening ka ulta asar). Ab geometry rim ke saath patli arc
   (halo rho 0.60→0.70, half-w 0.13→0.065, span 1.45→1.55; core
   rho 0.62→0.74, span 0.50→0.85, half-w 0.014→0.013) aur rang
   lens se halka bright coating (core (0.015,0.036,0.060)→
   (0.040,0.095,0.155), emission 0.022→0.045; halo emission
   0.004→0.012; warm ruby bhi isi tarah bright). Objclose mein
   ab oopar kinare par patli teal crescent hai, kaala leaf nahi;
   red-dot front mein warm rim arc saaf hai. Tris wahi. Honest:
   crescent shape qareeb se ab bhi parhti hai, asal refraction nahi.
2. **Ring band textured** — band extreme close par smooth slab
   tha, tube grain wala. Naya GunBandTex wahi shared tex_metal
   (naya texture pack mein nahi), UV scale tube jaisa 5.0 taake
   grain band kinare par musalsal parhay; scope_ring_band +
   scope_obj_ring (v37/v40/attach) is par, eyecup ribs
   GunBandMatte dark hi (rubber read). Ringband crop mein band
   par ab wahi machining grain hai jo tube par hai, smooth slab
   khatam. Tris wahi. Honest: objclose side angle par band par
   halki vertical UV dhaariyan parhti hain (box-UV).
3. **Rear lens core gradient** — 2-ring dome par highlight is
   light angle par nahi aata tha, lens flat navy tha. Centre fan
   (24 tris) ab alag GunLensRearCore halka coating material,
   outer ring gehra — inner element jhalak jaisa 2-step gradient.
   Pehla core sakht halka disc parhta tha, is liye naram kiya
   ((0.009,0.022,0.055), emission 0.032; source + 24 GLB material
   patch aik jaisay). Eyerear mein centre halka alag parhta hai,
   flat aik-rang navy nahi. Tris wahi. Honest: core kinara ab
   bhi halka sakht circle hai, asal specular highlight nahi.
4. **Top close defect: knob tick chunky** — knobcap extreme
   close par tick chaura grey rectangle tha. 1.1→0.7mm chaura,
   lambai r*0.48–0.78→0.56–0.78, rang GunBoltWear→GunBoltSilver
   gehra. Knobcap mein tick ab patli index line hai, digit
   contrast barqarar. Tris wahi.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,204,804 → 1,205,128 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 837,772 → 838,096 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,488 → 931,820 |
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,013,688 → 1,017,724 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,223/4,192 → 8,222/4,192 | 729,396 → 733,424 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 942,812 → 946,840 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,449 exact | 1,124,696 → 1,128,732 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 822,860 → 827,116 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,771/4,470 → 8,770/4,470 | 770,724 → 774,748 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 → 9,238/4,707 | 845,000 → 845,320 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 513,716 → 514,036 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,742 → 18,742 (0) | 9,557/4,871 exact | 834,288 → 838,544 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,340 → 105,668 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 202,508 → 206,840 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 197,956/198,008 → 202,292/202,344 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **0 tris** (sab material/geometry-position badlav).
LOD decimate variance ±1 teen jagah (marksman LOD1 −1, kite
LOD1 −1, hornet LOD2 +1). GLB scope guns +~4.0–4.3KB (2 naye
material GunBandTex/GunLensRearCore, texture shared wahi),
red-dot guns/attach +~324B, wasp +332B. Shared kul
**5,999,830 B exact**, 53 files (koi texture nahi badla).
Bare/attach/standalone AABB, grip rh 0.050 harness mein
before/after exact (diff sirf scope guns TEX ok +1 band-tex
material instance, aur lh_fore animation variance).

## Verification

Harness `project/scripts/dev_v88eh_guns.gd` + scene (EF pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/eh-before.log, eh-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24
LOD + 4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI maujood (python QA, logs/eh-qa.log).
Screenshots: `screenshots/v88eh-{before,after}-*.png`, compare
13 guns + standalone: `v88eh-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: glint rim crescent
bright, kaala leaf khatam; band grain tube jaisa; rear core
halka gradient; knob tick patla gehra.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/eh-content-check.pck` — pack
190,580,112 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/band/rear/tick fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EF) | glint rim arc, tick patla | **70% barqarar** |
| bear P-47 | 69 (EF) | glint rim arc, tick patla | **69% barqarar** |
| falcon P-SCAR | 67 (EF) | band textured, rear core | **67% barqarar** |
| buzzsaw P-249 | 68 (EF) | band textured, rear core | **68% barqarar** |
| longshot P-AWM | 66 (EF) | glint rim arc, rear core | **66% barqarar** |
| marksman P-98 | 62 (EF) | band textured, rear core | **62% barqarar** |
| crossbow | 63 (EF) | band textured, tick patla | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab rim crescent hai lekin qareeb se painted arc shape
  ab bhi parhti hai (asal refraction/env probe nahi). Phone
  par test nahi hua.
- Band textured ho gaya, lekin objclose side angle par halki
  vertical UV dhaariyan parhti hain (box-UV cylinder par).
- Rear core gradient hai lekin kinara halka sakht circle hai;
  asal specular highlight is light angle par ab bhi nahi.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater/other rounds
  ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

EF ke chaaron gaps par kaam hua (glint leaf, band untextured,
rear flat navy, knob tick chunky) — glint arc shape, band UV
dhaari aur rear core kinara ab bhi honest gap hain. Agla ho
to: mag spine detail boxes, band UV cylindrical mapping, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
