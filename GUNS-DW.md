# Child DW — Guns DS gaps: ring band scallop, knob tick/numbering, glint, hollow check

Date: 2026-12-13. DS ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character DV concurrent tha — heavy runs
(Blender/Godot) process-check (`pgrep -x blender|godot`) se sequential;
aik after-harness runtime restart par adhoora raha, dobara chalaya clean.

## Kya kiya (visible fix, tris net 0)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` (shared set exact pehle jaisa, koi
texture nahi badla) → LOD regen (collapse 0.51/0.26) → LOD
postprocess → externalize `--discard` → import → harness.

1. **Ring band bell scallop khatam** — wajah: front ring band bell
   slope ko kaat raha tha (2x/4x attach, chhoti v40/v37 scopes),
   jagged kinara knobcap/ringband crop mein saaf tha. Fix teen
   sites par: attach bell aagay khiska (2x start −28mm, 4x −38,
   8x −48; band ke baad shuru), v40 front band seedhi tube par
   (`min(0.07, L/2−0.066)`, bell se 2mm peechay khatam), v37 front
   ring `min(0.30L, L/2−0.055)`. Bell rear kinara har site tube ke
   andar tuck (1.02/1.05r → 0.99r) — rear scallop bhi khatam.
   Tris wahi, AABB exact, decal zone nahi badla.
2. **Knob cap tick/numbering + red-dot battery detail** — `knob_y`
   cap ab saada disc nahi: oopar index tick + neechay "2 4 6 8 10
   12" numbering decal (cb atlas `rail_num`, pehle se shared — naya
   texture nahi). Cap face 0.12mm andar, decal plane outer face
   exact AABB par. Red-dot battery dono faces par coin slot +
   numbering (face 0.12mm andar, decal AABB exact), turret top
   tick bhi (attach scope turret tick ghayb tha, wo bhi add —
   item 5). Battery numbering recess panel kinare ke peechay
   aadhi chhupti hai, "8 10 12" parhta hai (honest gap).
3. **Glint painted read naram** — halo chaura/faint (span 1.75→1.55,
   half-w 0.130→0.165, emission 0.07→0.04), core patla/chhota
   (span 1.35→1.12, half-w 0.068→0.042, emission 0.20→0.13, rang
   kam saturated), proud 0.08/0.20→0.05/0.12mm, siron par taper
   sakht (0.65→0.9). Objclose mein ab 2-step ghuli jhalak hai,
   solid teal sticker nahi. Tris wahi.
4. **Funding open tubes extreme-angle hollow check/fix** — naye
   harness crops: objective below-side extreme + eyecup rear
   extreme, teeno scopes. Khokhla kahin nahi parha: objective
   sleeve/recess cap band, eyecup rear cap + rear lens band,
   turret/windage open tubes capon ke peechay. Aik asal khami mili:
   bell rear kinara tube se 0.02–0.05r bahar floating ring tha —
   item 1 ke tuck (0.99r) se band. Nayi funding bhi chhupay caps
   se hi hai (neechay), koi naya khula munh nahi bana.
5. **Top close defects (before crops se)** — (a) attach scope
   turret cap par index tick ghayb tha (in-gun par tha) — add.
   (b) bell rear floating kinara scallop — tuck se band (item 1/4).
   Knob cap plain disc aur battery flat disc item 2 mein thay.

**Funding hisaab (har site exact net 0):** scope kharch knob
tick/numbering 3×14=42 (attach +turret tick 12 = 54). Bachat:
turret cap neechay cap chhupa (`cyl_z_cap1` naya helper) −15,
windage tube 12→10 −4, turret tube 22→20 (knurl dhaka) −4,
eyecup 24→23 −3, rear lens 24→20 −12, mag knurl base 24→23 −4
= −42 (attach eyecup ribs 24→23 ×3 −12 aur = −54). Red-dot
kharch battery slot/numbering 28 + turret tick 12 = 40; bachat
lens ring rear cap −15, dot rear cap −6, rear lens front cap
(verts 15) −15, battery 16→15 verts −4 = −40. Measured tris
har gun/attach exact pehle jaisay (table), builder tris print
se tasdeeq. Koi visible segment wazeh kam nahi hua;
eyecup/rear-lens/mag-base aik vert kam hain, close crop mein
faceting wazeh nahi.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,202,196 → 1,205,120 |
| bear P-47 | 18,314 → 18,314 (0) | 9,337/4,759 → 9,338/4,759 | 835,392 → 838,080 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 930,064 → 931,808 |
| falcon P-SCAR | 22,624 → 22,624 (0) | 11,534/5,877 exact | 1,014,196 → 1,016,056 |
| marksman P-98 | 16,170 → 16,170 (0) | 8,243/4,203 → 8,244/4,203 | 729,912 → 731,776 |
| longshot P-AWM | 21,420 → 21,420 (0) | 10,921/5,566 exact | 943,320 → 944,776 |
| buzzsaw P-249 | 24,862 → 24,862 (0) | 12,676/6,459 exact | 1,125,200 → 1,127,064 |
| ridge P-24 | 17,530 → 17,530 (0) | 8,938/4,556 exact | 823,196 → 825,000 |
| kite P-SKS | 17,246 → 17,246 (0) | 8,792/4,481 exact | 771,076 → 772,872 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 exact | 842,392 → 845,308 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 510,812 → 514,020 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,784 (0) | 9,577/4,882 exact | 834,340 → 835,804 |
| attach red_dot | 1,966 → 1,966 (0) | — | 103,948 → 105,652 |
| attach scope_2x | 4,274 → 4,274 (0) | — | 200,308 → 203,188 |
| attach scope_4x/8x | 4,274 → 4,274 (0) | — | 195,828/195,692 → 198,648/198,692 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 + attach kul **0 tris delta** (LOD decimate variance kul +2:
bear LOD1, marksman LOD1 har aik +1). GLB halke baray hain
(decal UV/accessor izafa, tris net 0). Shared kul **5,999,830 B
exact**, 53 files (koi texture nahi badla). Bare/attach/standalone
AABB harness mein exact pehle jaisa, grip rh 0.050 sab exact;
harness diff sirf TEX ok +1 red-dot guns par (naya decal surface,
null=0 sab) aur pistol lh_fore 0.300→0.314 (animation variance,
pehle bhi thi).

## Verification

Harness `project/scripts/dev_v88dw_guns.gd` + scene (DS pattern +
naye knobcap/knobcapfar, ringband, extreme, eyerear, battery/
batteryfar crops, 13 sample guns, standalone red-dot/ext_mag/
scope 2x/4x/8x): armory, far side, top, receiver/stock/mag/grip
close, far receiver close, attach bare/fitted/full, fitted close
crop, objective-below, parallax near/far, turret-top, 2x band,
red-dot turret-top/dot close crops, shared-tex check, LOD attach
node, stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/dw-before.log, dw-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24
LOD + 4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI. Screenshots: `screenshots/v88dw-{before,after}-*.png`,
compare 13 guns + standalone: `v88dw-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: ring band seedhi tube
par, bell band ke baad, scallop khatam; knob cap tick + numbering
saaf; battery coin slot parhta hai; glint ghuli jhalak; extreme/
eyerear mein khokhla nahi; scope_4x/8x aur ext_mag pehle jaisay
siwaye in sudhaaron ke.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/dw-content-check.pck` — pack
188,138,176 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Scallop/knob/battery/glint fix par +1 ka dawa nahi — category
wahi rehti hai. Standalone attach sudhaar gun score band nahi
badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DS) | battery slot/numbering, glint naram | **70% barqarar** |
| bear P-47 | 69 (DS) | battery slot/numbering, glint naram | **69% barqarar** |
| falcon P-SCAR | 67 (DS) | band tube par, knob numbering | **67% barqarar** |
| buzzsaw P-249 | 68 (DS) | band tube par, knob numbering | **68% barqarar** |
| longshot P-AWM | 66 (DS) | knob numbering, glint naram | **66% barqarar** |
| marksman P-98 | 62 (DS) | knob numbering, glint naram | **62% barqarar** |
| crossbow | 63 (DS) | band tube par, knob numbering | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Battery numbering recess panel kinare ke peechay aadhi chhupti
  hai ("8 10 12" parhta hai, pura nahi) — panel geometry battery
  face ko kaatti hai; asal fix battery/panel position hai, mount
  fit risk ke saath aglay round ka candidate. Coin slot saaf hai.
- Glint ab ghuli jhalak hai lekin qareeb se painted crescent hi
  hai (asal refraction/env probe nahi); door se phone par test
  nahi hua.
- Knob tick textured bright steel hai, saaye mein gehra slot
  parhta hai — index mark ke tor par theek, lekin safed tick
  nahi. Numbering seedhi line mein hai, asal knob jaisi gol
  tartib nahi.
- Funding chhupay caps + aik-vert kam eyecup/rear-lens/mag-base
  se hai; extreme crop mein khokhla/faceting wazeh nahi, lekin
  tradeoff maujood hai. GLB kul halke baray (decal UV izafa).
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater rounds ki files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DS ke paanchon gaps band (ring band scallop, knob tick/numbering
+ battery detail, glint painted read, funding hollow check,
turret tick/bell kinara defects). Agla ho to: battery/panel
position, mag spine detail boxes, ya phone touch/gyro/FPS gate —
sab parent/Omer par.
