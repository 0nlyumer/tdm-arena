# Child CM — 13 firearms fitted attach helpers + recess depth

Date: 2026-12-13. CI ke baad ka round: in-gun fitted
scope/red-dot/suppressor/laser helpers CI detail par, recess inner
flat plate ki jagah asal stepped depth, wood stripes kam, mag halka.
No commit/release/version. Live Content14 barqarar (export-pack sirf
/tmp check, phir delete). CN/CP character/lobby concurrent thay —
heavy runs (Blender/Godot) process dekh kar zyadatar sequential
chalaye; chand dafa un ka naya run darmiyan shuru ho gaya, koi OOM
nahi.

## Kya kiya

1. **Fitted helpers rebuild (13 firearms):** viper/bear/wasp/falcon
   (detail_v40), marksman/twin/longshot/buzzsaw (detail_v41 old),
   ridge/kite/hornet/pistol/pump (detail_v41 individual; crossbow
   nahi chhua). CI helpers ab sab par: red-dot clamp torx/hood
   recess/lens rings/knurled turret/battery cap, suppressor weld
   rings/seam/rear knurl/cap recess/decal, laser housing recess/
   screws/lens ring/switch/clamp, v40 scope (ridge/kite) CI detail.
2. **v37 scope CI detail par** (falcon/marksman; pehle simple tube
   tha): objective bell loft, lens recess+depth, eyecup ribs, mag
   knurl, turret knurl+cap+tick, windage caps, parallax, ring
   mounts+torx, decal — extents pehle exact (x cx-L/2-0.018 ..
   cx+L/2+0.010, top cz+r_tube+0.018, width 0.052).
3. **Recess depth asal geometry** (`recess_panel` v36): bahar frame
   proud (+2.3mm, pehle jaisa exact), phir do stepped kinare andar
   utarte hue (+1.3mm, +0.7mm), inner plate sab se gehra (+0.4mm),
   bare panel (sx>=45mm, sz>=20mm) par 2 stiffening ribs. Rails
   bevel=0 (sharp stamped kinara) — pehle bevel wali koshish tris
   +50% le gayi thi, is se depth barqarar aur tris control mein.
4. **Wood stripes kam** (`make_tex` wood): grain line amplitude
   aadhi (0.09→0.04), band 0.04→0.015, warp zyada (lo*11 +
   streak*7), normal strength 2.6→1.9. tex_wood/tex_walnut shared
   replace (machete/sickle ko bhi naya wood URI se mil gaya,
   geometry nahi chhui).
5. **Mag halka:** tex_magsteel base (0.075,0.08,0.09)→
   (0.17,0.175,0.185), metallic 0.75→0.35, rough 0.48→0.55.
   Pehli koshish (base 0.135, metallic 0.75) render mein phir bhi
   kaala tha — metallic kam karne par mag grey parha. Mag walay
   9 guns dobara rebuild hue is fix ke liye.
6. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
   `cb_shared_tex.py` → LOD regen (13) → LOD externalize
   `--discard` → import → harness. Shared kul 6,410,723 →
   **6,073,961 B** (wood/walnut halki file), 53 texture files.

## Numbers (measured)

| gun | tris pehle → ab | LOD1/LOD2 | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 23,898 → 26,934 | 13,757 / 7,021 | 937,736 → 1,195,472 |
| bear P-47 | 15,786 → 18,438 | 9,441 / 4,829 | 610,980 → 833,228 |
| wasp P-Uzi | 18,020 → 20,272 | 10,240 / 5,171 | 783,028 → 926,524 |
| falcon P-SCAR | 17,788 → 22,596 | 11,576 / 5,927 | 751,816 → 1,011,260 |
| marksman P-98 | 12,046 → 16,158 | 8,079 / 4,038 | 504,676 → 729,220 |
| twin P-686 | 10,542 → 10,254 | 5,190 / 2,625 | 466,372 → 468,484 |
| longshot P-AWM | 16,560 → 21,448 | 10,956 / 5,593 | 683,336 → 937,476 |
| buzzsaw P-249 | 19,834 → 24,850 | 12,667 / 6,454 | 866,740 → 1,124,432 |
| ridge P-24 | 13,314 → 17,538 | 8,896 / 4,511 | 580,956 → 820,804 |
| kite P-SKS | 12,250 → 17,274 | 8,903 / 4,583 | 503,724 → 767,860 |
| hornet P-UMP | 15,450 → 18,190 | 9,348 / 4,801 | 664,124 → 840,844 |
| pistol P-92 | 7,920 → 10,924 | 5,674 / 2,943 | 339,056 → 510,392 |
| pump P-1897 | 10,274 → 10,074 | 5,163 / 2,644 | 437,828 → 446,396 |

Kul tris 193,682 → **234,950** (+21%); twin/pump halke kam
(recess bevel=0). LOD0+1+2 geometry kul 21,871,064 B.
**Bare AABB 13/13 exact** pehle jaisa, grip/fore frac exact.
Fitted AABB lambai/height exact; width viper/bear/kite/hornet
+3mm (laser housing recess frame), baqi exact.

## Verification

Harness `project/scripts/dev_v76cm_guns.gd` + scene (CG pattern,
13 guns): armory, far side, top, receiver/stock/mag close, far
receiver close, attach bare/**fitted**/full, fitted close crop,
shared-tex check (AJ overlay flat mats check se bahar — pehle
before run mein wahi 9 TEX fail thay, harness fix kiya), LOD
attach node, stand grip — **after fails=0** (logs/cm-after2.log,
176 shots; darmiyan service restart ne aik after run LOD stage par
kaat diya tha, dobara chalaya). Before 143 + fitted-only 26 shots
same camera. TEX ok=7–25, null=0 sab. Stand rh_grip
0.049–0.051 sab, lh_fore 0.052–0.054 (pistol 0.304 pehle jaisa).
Import clean, 0 SCRIPT ERROR. Sab 13 GLB + 26 LOD
extensionsRequired=none, embedded images=0, sab relative URI.
Screenshots: `screenshots/v76cm-{before,after}-*.png`,
`v76cm-before-fittedonly-*.png`, compare 13:
`v76cm-compare-{viper,bear,wasp,falcon,marksman,twin,longshot,
buzzsaw,ridge,kite,hornet,pistol,pump}.png` (fitted close +
receiver/recess + mag/stock, before/after).

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cm-content-check.pck` — 53/53
shared_tex `.import` + ctex pack mein store hue (naye
wood/walnut/magsteel samet). PCK delete, Content14/version nahi
chhua.

## Sakht rescore (sample guns, close crop dekh kar)

Sirf is round se badli categories; baqi pehle jaisi.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 68 (BZ pilot) | attachments fit 6→7 (red-dot/laser asal detail), receiver 6 (recess depth hai lekin inner kaala slot), mag 6 (halka grey) | **69%** |
| bear P-47 | 65 (BZ pilot) | attachments 6→7, stock/grip 6→7 (wood stripes kam), receiver 6 (eject bolt ab kaala slot) | **67%** |
| falcon P-SCAR | 64 (CC) | attachments 6→7 (v37 scope CI detail), receiver 6→7 (stepped recess wazeh) | **66%** |
| marksman P-98 | 59 (CC) | attachments 6→7 (scope bell/knurl/decal), stock 6→7 (walnut stripes kam), receiver 6 | **61%** |
| longshot P-AWM | 64 (CG) | attachments 6→7 (suppressor/laser CI), mag 6 | **65%** |
| buzzsaw P-249 | 66 (CG) | attachments 6→7, receiver 6 (recess gehra lekin kaala) | **67%** |

Baqi 7 guns isi band mein +1–2 imaandari se (wasp/hornet/pistol
red-dot, ridge/kite scope, twin/pump sirf recess+wood — fitted
optic hai hi nahi). Pilot band se oopar ka dawa nahi.

## Honest gaps

- Recess depth geometry asal hai lekin inner plate ab bhi bohat
  kaala hai — viper/bear par recess gehra kaala slot parhta hai,
  falcon par stepped lines sab se wazeh hain. Eject bolt silver
  rectangle ab kaala slot hai (GunMetalMid textured honay se
  pilot guns par bhi dark ho gaya).
- Mag pehle se halka grey hai lekin bear/viper par ab bhi receiver
  se gehra hai; falcon mag ab bhi kaala hai (tan ke muqablay).
- Scope eyecup grey ribs hain (rubber kaala hona chahiye tha, CI
  gap barqarar), decal "TDM ARENA" turret/windage ke peechay
  aadha chhupta hai, red-dot lens side se orange disc parhta hai.
- Marksman wrist recess ka checker frame ab aur bhari lagta hai;
  wood stripes kam hue lekin qareeb se ab bhi horizontal grain
  lines hain, asal lakdi nahi.
- Tris +21% kul (viper 26.9k sab se zyada) — phone FPS test nahi
  hua, LOD1 ~51% / LOD2 ~26% barqarar hai.
- Fitted width 4 guns par +3mm (laser recess) — grip/AABB bare
  exact hai, held fit par asar nahi hona chahiye, phone par
  verify baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap barqarar) — commit scope parent tay kare. CN/CP ke
  character/lobby files bhi working tree mein hain, is batch ke
  nahi.

## Agla qadam

Guns round mukammal (18 weapons + attachments + fitted helpers).
Agla ho to: recess inner plate halka (GunDetailDark ki jagah
mid-tone stamped steel) + eject bolt wapas silver, ya phone
touch/gyro/FPS gate — dono parent/Omer par.
