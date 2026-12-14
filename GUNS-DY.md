# Child DY — Guns DW gaps: battery position, knob tick/arc, glint, vert tradeoff, rear-lens defect

Date: 2026-12-13. DW ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character DX concurrent tha — heavy runs
(Blender/Godot) process-check (`pgrep -x blender|godot`) se sequential chalaye.

## Kya kiya (visible fix, tris net 0)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
shared externalize `--discard` (shared set exact pehle jaisa, koi
texture nahi badla) → LOD regen (collapse 0.51/0.26) → LOD
postprocess → externalize `--discard` → import → harness.

1. **Battery numbering pura saaf (position fix, mount/AABB risk
   nahi)** — wajah battery nahi, recess panel tha: panel frame/inner
   plate battery disc ke aadhe hisse se oopar (y) thi, disc/slot/
   numbering aadhi chhupti thi ("8 10 12" parhta tha). Fix: panel
   peechay khiskaya (standalone centre 0→−10mm, in-gun cx−6mm·scale),
   size wahi. Ab pura battery disc + coin slot + "2 4 6 8 10 12"
   saaf parhta hai, "TDM ARENA" decal panel ke andar hi rehta hai.
   Panel x extent body ke andar, y extent wahi — AABB/grip/mount
   exact, tris wahi. Tradeoff koi nahi mila; panel ab body ke rear
   hisse par zyada hai, asal red-dot jaisa hi lagta hai.
2. **Knob tick safed + numbering gol arc** — tick textured
   GunSteelBright saaye mein kaala slot parhta tha; ab untextured
   GunBoltWear quad — safed index mark saaf. Numbering seedhi line
   ki jagah 6-segment arc strip par hai (rail_num cb atlas wahi,
   naya texture nahi), digit top centre ki taraf, asal knob wali
   gol tartib. Funding exact: tick box 12→quad 2 tris (−10),
   numbering decal 2→arc strip 12 tris (+10) = **14 tris/knob
   exact pehle jaisay**, outer face y_out exact AABB.
3. **Glint aur ghula** — rang desaturate (teal leaf read kam:
   core (0.030,0.095,0.115)→(0.038,0.072,0.082), emission
   0.13→0.09, halo 0.04→0.028), halo chaura (span 1.55→1.68,
   half-w 0.165→0.19, proud 0.05→0.04mm), core patla/chhota
   (span 1.12→0.98, half-w 0.042→0.034, proud 0.12→0.10mm).
   Objclose mein ab halki ghuli jhalak hai, teal sticker nahi.
   Tris wahi.
4. **Eyecup/rear-lens/mag-base vert tradeoff check — tradeoff
   wapas liya** — before eyerear crop mein faceting halki thi
   lekin aik asal khami mili (item 5): eyecup cap aur rear-lens
   cap aik hi plane par z-fight speckle de rahe thay. Eyecup ab
   open tube hai (cap −21 tris net: verts 23→24 side +2, cap
   −23), andar wall double-sided (GunEyecup backface culling
   off), rear lens 4mm recessed depth ke saath. Bachat se DW ke
   kam kiye verts wapas: rear lens 20→24 (+12), mag knurl base
   23→24 (+4), turret cap 19→20 (+3), windage tube 10→11 (+2)
   = +21. **Net 0 har scope site** (attach/v37/v40 teenon).
   Eyecup 24, rear lens 24, mag base 24 — DW se pehle wali
   golai wapas, aur rear lens ab gehra neela recessed parhta
   hai, khokhla nahi (extreme/eyerear crops tasdeeq).
5. **Top close defects (before crops se)** — (a) rear-lens
   z-fight speckle (item 4 mein band). (b) scope ring band
   tape-jaisi halki grey patti parhta tha — band material
   GunMetalMid→GunMetalDark (attach/v37/v40), tris wahi.
   Crop mein band ab bhi roshni pakarta hai lekin tube ke rang
   ke qareeb hai (honest: mukammal ghula nahi).

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,205,120 → 1,205,116 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 838,080 → 838,080 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,808 → 931,804 |
| falcon P-SCAR | 22,624 → 22,624 (0) | 11,534/5,877 exact | 1,016,056 → 1,015,568 |
| marksman P-98 | 16,170 → 16,170 (0) | 8,244/4,203 exact | 731,776 → 731,284 |
| longshot P-AWM | 21,420 → 21,420 (0) | 10,921/5,566 exact | 944,776 → 944,700 |
| buzzsaw P-249 | 24,862 → 24,862 (0) | 12,676/6,459 exact | 1,127,064 → 1,126,576 |
| ridge P-24 | 17,530 → 17,530 (0) | 8,938/4,556 exact | 825,000 → 824,508 |
| kite P-SKS | 17,246 → 17,246 (0) | 8,792/4,481 exact | 772,872 → 772,380 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 exact | 845,308 → 845,308 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 514,020 → 514,020 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,784 (0) | 9,577/4,882 → 9,578/4,882 | 835,804 → 835,936 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,652 → 105,652 |
| attach scope_2x | 4,274 → 4,274 (0) | — | 203,188 → 202,916 |
| attach scope_4x/8x | 4,274 → 4,274 (0) | — | 198,648/198,692 → 198,376/198,416 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 + attach kul **0 tris delta** (LOD decimate variance kul +1:
crossbow LOD1). GLB aksar halke chhotay. Shared kul **5,999,830 B
exact**, 53 files (koi texture nahi badla). Bare/attach/standalone
AABB harness mein exact pehle jaisa, grip rh 0.050 sab exact, TEX
ok/null exact (null=0 sab); harness diff sirf kite/pistol lh_fore
animation variance (0.053→0.052, 0.300→0.298).

## Verification

Harness `project/scripts/dev_v88dy_guns.gd` + scene (DW pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/dy-before.log, dy-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24
LOD + 4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI (python QA). Screenshots:
`screenshots/v88dy-{before,after}-*.png`, compare 13 guns +
standalone: `v88dy-compare-{13 guns,standalone}.png` (wide 1920)
— close crop dekh kar tasdeeq: battery disc/slot/numbering pura;
knob tick safed, numbering gol arc; glint ghuli jhalak; eyerear
mein recessed neela rear lens, speckle khatam, khokhla nahi;
scope_2x/8x aur ext_mag pehle jaisay siwaye in sudhaaron ke.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/dy-content-check.pck` — pack
188,167,008 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Battery/knob/glint/eyecup fix par +1 ka dawa nahi — category
wahi rehti hai. Standalone attach sudhaar gun score band nahi
badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DW) | battery pura, tick safed, glint ghula | **70% barqarar** |
| bear P-47 | 69 (DW) | battery pura, tick safed, glint ghula | **69% barqarar** |
| falcon P-SCAR | 67 (DW) | knob arc, eyecup/rear lens, band gehra | **67% barqarar** |
| buzzsaw P-249 | 68 (DW) | knob arc, eyecup/rear lens | **68% barqarar** |
| longshot P-AWM | 66 (DW) | knob arc, glint ghula, rear lens | **66% barqarar** |
| marksman P-98 | 62 (DW) | knob arc, glint ghula, rear lens | **62% barqarar** |
| crossbow | 63 (DW) | knob arc, eyecup/rear lens | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab ghuli jhalak hai lekin qareeb se painted crescent hi
  hai (asal refraction/env probe nahi); door se phone par test
  nahi hua.
- Knob tick safed parhta hai lekin chaura block hai (3.4mm quad);
  numbering arc par hai lekin digit arc ke saath halke tedhay
  hain (texture strip bend hai, har digit alag nahi ghuma).
- Ring band gehra kiya lekin objclose mein ab bhi halki patti
  roshni pakarti hai — textured metal ki roshni hai, mukammal
  ghula nahi.
- Eyecup open + double-sided hai: andar wall parhti hai, lekin
  extreme angle par tunnel gehra kaala hai, andar ki tafseel
  (inner element ring) nahi. Rear lens flat cap hai, convex nahi.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater rounds ki files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DW ke paanchon gaps band (battery position, knob tick/numbering
arc, glint painted read, vert tradeoff wapas, rear-lens speckle
+ ring band defects). Agla ho to: mag spine detail boxes, rear
lens convex/inner ring, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
