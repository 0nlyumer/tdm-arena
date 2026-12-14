# Child EB — Guns DY gaps: glint, tick/digit, ring band, rear lens, top defects

Date: 2026-12-13. DY ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby files nahi chhuay. Character EC concurrent tha — heavy runs
(Blender/Godot) process-check se sequential chalaye.

## Restart-drain audit (continuation)

Pehla EB restart drain mein error hua, outcome unknown tha. Audit:
GUNS-EB.md maujood nahi tha, `dev_v88eb` harness + 204 before shots
(fails=0, grip rh 0.050) maujood thay, source edits
(v36/v37/v40/build_attach_ci, EB comments) aur 12 gun + 4 attach
build (logs/eb-build.log, 0 error) mukammal thay — lekin pipeline
aadhi thi: GLB embedded textures ke saath baray thay (pistol
4.57MB), shared externalize aur LOD regen nahi hue thay. Ye
half-broken state pehle theek ki: `bz_postprocess.sh` → shared
externalize `--discard` → LOD regen (collapse 0.51/0.26) → LOD
postprocess → externalize `--discard` → import → after harness.
Shared audit pehle bhi exact tha: **5,999,830 B / 53 files**,
extensionsRequired sab par none.

## Kya kiya (visible fix)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched.

1. **Glint painted leaf aur ghula** — rang lens coating ke qareeb
   (core (0.038,0.072,0.082)→(0.030,0.055,0.065), emission
   0.09→0.05, halo 0.028→0.014), halo span 1.68→1.55 / half-w
   0.19→0.13 / proud 0.04→0.02mm, core span 0.98→0.84 / half-w
   0.034→0.026 / proud 0.10→0.06mm, siron par taper sin^1.25.
   Objclose mein ab halki ghuli jhalak hai, teal leaf nahi.
   Tris wahi.
2. **Tick patli line + digit seedhay** — knob tick 3.4mm chaura
   block → 1.6mm patli index line (quad wahi, 2 tris). Numbering
   musalsal arc strip (digit bend hotay thay) ki jagah har number
   alag seedha quad (6 quad = 12 tris, strip jitnay hi), radial
   tartib wahi, UV glyph par cropped taake digit baray/saaf
   parhen. Knobcap crop: tick patli safed line, "2 4 6 8 10 12"
   seedhay baray (honest: "2" ka oopar kinara halka kata hai).
3. **Ring band light-catch khatam** — band textured GunMetalDark
   (silver arc roshni pakarta tha) → untextured GunMetalKnob
   (attach/v37/v40 teenon). Objclose/ringband mein silver arc
   gaya; honest: band ab smooth untextured patti hai, textured
   tube se halka alag parhta hai (chauri sheen rehti hai).
4. **Rear lens convex + inner element ring** — flat cap ki jagah
   cap-fan centre 1.8mm peechay convex dome (tris wahi, smooth
   shading), eyecup tunnel ke andar double-sided inner annulus
   ring (seg12, 24 tris, GunInnerRing gehra) — tunnel gehra
   kaala khokhla nahi, andar retaining ring parhta hai. Funding
   eyecup ribs verts kam (attach 24→21, v37/v40 24→22). Dome
   centre eyecup kinare se recessed, AABB exact. Honest:
   eyerear crop mein convex farq halka hai, lens ab bhi zyada
   flat neela parhta hai; inner ring kinare par halki dark
   annulus hai.
5. **Top close defects (before crops se)** — (a) objective ring
   grey rim (textured GunMetalDark) lens ke gird halki patti
   deta tha → GunMetalKnob gehra (attach/v37/v40). (b) standalone
   turret tick cap ke andar dabba tha (nazar nahi aata tha) →
   flush patli safed line, top exact AABB par (v37/v40 bhi
   1.8mm). Turrettop crop mein tick saaf parhta hai.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,205,116 → 1,204,800 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 838,080 → 837,764 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,804 → 931,488 |
| falcon P-SCAR | 22,624 → 22,592 (−32) | 11,534/5,877 → 11,517/5,869 | 1,015,568 → 1,012,248 |
| marksman P-98 | 16,170 → 16,138 (−32) | 8,244/4,203 → 8,227/4,194 | 731,284 → 727,964 |
| longshot P-AWM | 21,420 → 21,388 (−32) | 10,921/5,566 → 10,904/5,558 | 944,700 → 941,380 |
| buzzsaw P-249 | 24,862 → 24,830 (−32) | 12,676/6,459 → 12,659/6,452 | 1,126,576 → 1,123,256 |
| ridge P-24 | 17,530 → 17,498 (−32) | 8,938/4,556 → 8,922/4,547 | 824,508 → 821,420 |
| kite P-SKS | 17,246 → 17,214 (−32) | 8,792/4,481 → 8,777/4,472 | 772,380 → 769,292 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 → 9,238/4,707 | 845,308 → 844,992 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 514,020 → 513,704 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,752 (−32) | 9,578/4,882 → 9,561/4,873 | 835,936 → 833,168 |
| attach red_dot | 1,966 → 1,966 (0) | — | 105,652 → 105,336 |
| attach scope_2x | 4,274 → 4,274 (0) | — | 202,916 → 201,072 |
| attach scope_4x/8x | 4,274 → 4,274 (0) | — | 198,376/198,416 → 196,532/196,576 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 kul **−224 tris** (scope guns −32 har aik: inner ring +24,
eyecup ribs funding us se zyada; red-dot guns/attach 0). LOD
decimate variance hornet LOD2 +1. GLB sab halke chhotay. Shared
kul **5,999,830 B exact**, 53 files (koi texture nahi badla).
Bare/attach/standalone AABB harness mein exact pehle jaisa, grip
rh 0.050 sab exact, TEX null=0 sab (scope guns ok −1: band/ring
untextured material, aik texture resolve kam); harness diff sirf
pistol lh_fore animation variance (0.308→0.301).

## Verification

Harness `project/scripts/dev_v88eb_guns.gd` + scene (DY pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band, red-dot
turret-top/dot/battery/batteryfar crops, knobcap/knobcapfar,
ringband, extreme, eyerear, shared-tex check, LOD attach node,
stand grip — **before aur after same camera, dono fails=0,
130+130 PASS** (logs/eb-before.log, eb-after.log, 204+204 shots).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24
LOD + 4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI maujood (python QA, logs/eb-qa.log).
Screenshots: `screenshots/v88eb-{before,after}-*.png`, compare
13 guns + standalone: `v88eb-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: tick patli line,
digit seedhay baray; glint ghuli jhalak; band/ring silver arc
khatam; turret tick flush; eyerear inner ring halki annulus.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/eb-content-check.pck` — pack
188,085,568 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Glint/tick/band/rear-lens fix par +1 ka dawa nahi — category
wahi rehti hai. Standalone attach sudhaar gun score band nahi
badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DY) | glint ghula, tick patli | **70% barqarar** |
| bear P-47 | 69 (DY) | glint ghula, tick patli | **69% barqarar** |
| falcon P-SCAR | 67 (DY) | digit seedhay, band gehra, rear ring | **67% barqarar** |
| buzzsaw P-249 | 68 (DY) | digit seedhay, band gehra | **68% barqarar** |
| longshot P-AWM | 66 (DY) | glint ghula, rear convex/ring | **66% barqarar** |
| marksman P-98 | 62 (DY) | digit seedhay, rear convex/ring | **62% barqarar** |
| crossbow | 63 (DY) | digit seedhay, band gehra | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab ghuli jhalak hai lekin qareeb se painted crescent hi
  hai (asal refraction/env probe nahi); door se phone par test
  nahi hua.
- Tick patli line hai, digit seedhay baray hain — lekin "2" ka
  oopar kinara glyph crop se halka kata parhta hai.
- Ring band silver arc gaya, lekin band ab smooth untextured
  patti hai — textured tube ke saath chauri sheen se alag
  parhta hai, mukammal ghula nahi.
- Rear lens convex dome + inner ring geometry maujood hai,
  lekin eyerear crop mein lens ab bhi zyada flat neela parhta
  hai; dome highlight aur inner ring dono halke hain.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files import se badli hain (purana gap) —
  commit scope parent tay kare. Character/updater rounds ki files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DY ke paanchon gaps band (glint painted close, tick block/arc
digit bend, ring band light catch, rear lens flat/eyecup tunnel,
obj ring grey rim + turret tick dabba defect). Agla ho to: mag
spine detail boxes, band texture wapas la kar sheen kam, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
