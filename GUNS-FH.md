# Child FH — Guns FC gaps: eyecup white arc root-cause, rear sheen, glint leaf, cap variance, kite lod1

Date: 2026-12-14. FC ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, RAM-gate ke saath
(character round concurrent; aik import ke waqt available 163MiB tak
gira lekin OOM nahi, import/harness mukammal). Pehle scope_8x test
builds (fh-test/test2/test3, har dafa harness 130 PASS) phir full
rebuild.

## Root-cause measure (pehle, phir tweak)

FC after shots, naap boxes (`tools_src/fh_measure.py`,
logs/fh-measure-fc.log): rear centre lum 42.0 sd 3.5, eyecup arc
bottom bright_frac .039 p95 121.9, top .035, glint zone 41.1 sd 14.0,
cap right dark_med 33.0 sd 30.1, ribs dark_med 14.7.
Test1 mein eyecup material (F0/rough/vcol floor) badalnay par arc
bright_frac/p95 **bilkul wahi** raha — arc eyecup nahi thi. Asal root
cause: scope tube ki textured (GunMetalDark) deewaar ka strip rear
lens ke neechay, inner-ring plane se peechay nazar aata tha, sun
specular safed dhaari-daar arc. Ring outer barhanay (test2) se bhi
wahi, kyunke strip ring plane se peechay thi.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, pistol, red_dot,
ext_mag untouched. Pipeline wahi: builder → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → fresh `--import` →
harness. Saaray badlav `tools_src/build_guns_v36.py` mein hain,
geometry/tris wahi (material/vcol/UV + inner-ring annulus ki
position/radius, tris wahi).

1. **Eyecup safed arc khatam (root-cause)** — inner retaining ring
   rim ke qareeb (xa x1+0.2mm → x1−3.0mm), outer rho 1.22r→1.31r
   (eyecup wall tak, rib 1.30 tube-r se andar), inner .88r→.96r;
   GunInnerRing gehra/matte, GunEyecup F0 kam/rough .95, eyecup
   vcol floor alag .58 (ribs .72 wahi). Arc bottom bright_frac
   **.039→.007, p95 121.9→19.7**; top .035→.008; inner-ring bottom
   bright .007→.004, dark_p95 59.5→16.2. Honest: patli rim
   highlight baqi, aur seg12 ring ki wajah se lens kinara halka
   dodecagon retaining-ring jaisa parhta hai.
2. **Rear sheen asymmetry zyada** — material step core/outer
   ~1.4x→~1.21x, rough/metal qareeb barabar, vcol ring
   (.34/.52/.82) + up (.58+.42) + side (.80+.20) asymmetry.
   Centre lum 42.0→39.3, **sd 3.5→4.3**; top sd 7.7→11.3, right
   sd 10.0→12.2 — offset sheen zyada, concentric oval kam.
   Honest: core circle halka ab bhi parhta hai, baked vcol hai —
   env probe/refraction nahi, light angle par gradient chipka.
3. **Glint leaf ghula** — emission (vcol se nahi ghulti) kam
   (.035→.020 core), albedo oopar, bahar kinara vcol fade
   1.0→.55, andar .30→.22, siron par fade zyada; warm red-dot
   wahi. Glint zone lum 41.1→40.5, sd 14.0 wahi; leaf pixel lum
   aas-paas lens ke barabar naapa. Honest: extreme crop mein
   halki leaf outline ab bhi hai (proud ribbon kinara).
4. **Band cap grain** — cap UV 36→16 (54 test par sd wahi, bareek
   grain mip se average), GunBandCap metal .42→.60 (rough texture
   G-channel se aata hai, param export nahi hota — ye bhi naapa).
   Cap right dark_med 33.0→28.7, sd 30.1→30.4 — **variance dawa
   nahi**, patla annulus had hai, cap object par vcol nahi
   (exporter COLOR_0 rainbow bug, QA nongrey barqarar).
5. **Ribs** — eyecup tube gehra honay se ribs dark_med
   14.7→13.8, bottom p95 12.1→11.1, median 0 wahi; crushed
   wapas nahi, halka gehra rubber.

## Numbers (measured)

LOD0 kul **0 tris** (7 guns + 3 scopes sab exact, baqi files
byte-size wahi). LOD tris FC se exact **siwaye buzzsaw lod2
6,449→6,448 (−1)** collapse variance; **kite lod1 8,772 exact FC**
(FA se +1 wahi purana, is round mein nahi barha). GLB size sirf
±4–332 B/file. Shared kul **5,999,830 B exact**, 53 files.
AABB/grip rh 0.050 harness mein FC-after se exact (diff sirf
pistol lh_fore animation variance 0.299→0.298, pistol untouched).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**before = FC after (130 PASS, logs/fc-after.log), test =
fh-test/test2/test3 (130+130+130 PASS), after = fh-after
(130 PASS, logs/fh-after.log), sab fails=0**. Fresh `--import`
clean, 0 SCRIPT ERROR (logs/fh-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (python QA
`tools_src/fh_qa.py`, logs/fh-qa.log, baseline
logs/fh-baseline-qa.log se diff oopar numbers jaisa).
Screenshots: `screenshots/v88ew-fh-after-*.png` (204), compare
13 guns + standalone: `v88ew-fh-compare-{13 guns,standalone}.png`
(wide 1920) — close crop dekh kar tasdeeq: safed arc gaya, rear
offset sheen, glint naram, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/fh-content-check.pck` — pack
154,340,896 B (FC 154,338,112 se +2,784; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
maujood (53 lines), tex_bakelite maujood (6 lines). PCK delete,
Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FC) | untouched | **70% barqarar** |
| bear P-47 | 69 (FC) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FC) | rear/arc/glint/cap | **68% barqarar** |
| falcon P-SCAR | 67 (FC) | rear/arc/glint/cap | **67% barqarar** |
| longshot P-AWM | 66 (FC) | rear/arc/glint/cap | **66% barqarar** |
| crossbow | 63 (FC) | rear/arc/glint/cap | **63% barqarar** |
| marksman P-98 | 62 (FC) | rear/arc/glint/cap | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Rear gradient asymmetric zyada hua (sd 4.3) lekin baked vcol
  hai — env probe/refraction nahi, core circle halka baqi, light
  angle badalnay par gradient geometry ke saath chipka rahega.
- Eyecup safed arc root-cause se gaya; patli rim highlight aur
  seg12 retaining-ring ki halki dodecagon lens-edge baqi hai
  (seg barhana tris exact torta).
- Glint kinara naram, kul jhalak wahi, lekin extreme crop mein
  halki leaf outline baqi hai; width patla LOD exact ki wajah se
  nahi ho saka.
- Cap grain variance nahi barhi (sd 30.4); hash-vcol exporter bug
  ki wajah se nahi lag saka, patla annulus had hai.
- Kite lod1 FC se exact (8,772), FA se +1 purana baqi; buzzsaw
  lod2 −1 collapse variance. LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

FC ke gaps mein eyecup arc root-cause se band, rear sheen aagay,
glint naram, cap par texture had tak pahunche. Agla ho to: mag
spine detail boxes, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
