# Child FN — Guns FH gaps: rim highlight, seg12 dodecagon, rear core, glint leaf, cap annulus

Date: 2026-12-14. FH ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, RAM-gate ke saath
(character round concurrent, available ~0.9–1.7GB; runtime restart ne
full rebuild kite par roka, wahan se resume — pehle 5 guns dobara nahi
banay). Pehle scope_8x test builds (fn-test/test2/test3/test4, har dafa
harness 130 PASS) phir full rebuild.

## Root-cause measure (pehle, phir tweak)

FH after shots, naap (`tools_src/fn_measure.py`, logs/fh-measure-fh.log
+ radial scan): rear centre lum 39.3 sd 4.3, core kinara dip row590
(14,33,60) vs mid (21,42,74) — core mid se gehra disc; eyecup arc
bottom bright_frac .007, top .008, rim par saturated safed line
(255,255,255) oopar/neechay; glint leaf pixel (23,35,49) vs lens
(25,44,71) gehra silhouette; cap right dark_med 28.7 vs band side
32.3, sd 30.4. Shared textures naapi: tex_metal albedo sd ~2.5,
normal sd ~1.9, rough G sd 3.7 — taqreeban flat, cap grain texture se
nahi barh sakti, annulus had pakki.
Test sabak: ring inner 1.00r se neechay safed strip wapas (bright
.007→.028) — radii FH wapas. Eyecup albedo kam se rim wahi, ribs
crushed (dark_med 13.8→10.0) — FH wapas. Glint emission zyada se leaf
ulta bright spot, core emission zyada se rear sd 4.3→3.3 — darmiyan
rakha. Rear 3-material step aik material karnay par bhi core disc
raha — root cause material nahi, mid-band conical frustum ka sky
specular core fan se zyada hai (geometry/specular band).

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, pistol, red_dot,
ext_mag untouched. Pipeline wahi: builder → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → fresh `--import` →
harness. Saaray badlav `tools_src/build_guns_v36.py` mein hain,
tris wahi (material/vcol + dome slope/ring position).

1. **Eyecup rim highlight + dodecagon contrast kam** — inner ring
   rim ke aur qareeb (xa x1−3.0mm → x1−3.6mm, parallax sliver kam),
   GunInnerRing neela-kaala (0.011,0.017,0.030) rough .96, rear
   outer band gehra/matte. Arc top bright_frac **.008→.002**, bottom
   .007→.006; inner-ring top .008→.002. Honest: patli rim line aur
   seg12 dodecagon kinara ab bhi parhta hai (seg barhana tris exact
   torta, inner radius barhana safed strip wapas lata hai — naapa).
2. **Rear sheen asymmetry + core lift** — rear aik hi material
   (GunLensRearMid), gradient sirf vcol: ring (.36/.55/.95) centre
   1.0, up (.50+.50) + side (.74+.26) asymmetry; dome slope badli
   (mid ring x1−2.16→x1−1.6mm, centre x1−3.0→x1−3.8mm, rim se
   0.2mm recessed, AABB wahi). Centre lum 39.3→**43.8**, sd 4.3→3.8;
   top lum 33.5→36.6 sd 11.3→14.2, right sd 12.2→16.4, bottom
   24.8→28.6 — offset sheen zyada, kul rear roshan. Honest: core
   circle ab bhi halka parhta hai (specular band geometry), baked
   vcol hai — env probe/refraction nahi.
3. **Glint leaf hue/specular lens jaisa** — GunLensGlint/Soft rough
   .16 metal .35 (lens jaisa), albedo gehra neela, emission neeli
   (0.12,0.38,0.85), vcol kinara fade outer .70/inner .35, siron par
   .42. Leaf pixel (23,35,49)→(35,46,62) lens (25,44,71) ke qareeb;
   glint zone lum 40.5→41.1, sd 13.9. Honest: extreme crop mein
   halki leaf outline ab bhi hai (proud ribbon kinara).
4. **Cap median band ke qareeb** — GunBandCap metal .60→.45. Cap
   right dark_med 28.7→**31.8** (band side 32.3), sd 30.4→30.1 —
   **variance dawa nahi**, texture flat naapi gayi, patla annulus
   had hai, cap par vcol nahi (exporter COLOR_0 bug, nongrey barqarar).
5. **Ribs** — dark_med 13.8→10.2 (naap box mein neela inner ring bhi
   aata hai, medRGB (11,11,18)); ribs_top dark_med 24.2 wahi,
   bottom p95 11.1 wahi, crushed nahi.

## Numbers (measured)

LOD0 kul **0 tris** (7 guns + 3 scopes sab exact, baqi files
byte-size wahi). LOD tris FH se exact **siwaye teen lod1 collapse
variance ±1**: marksman 8,222→8,223, kite 8,772→8,771, crossbow
9,556→9,557 (dome slope/ring position se). Shared kul
**5,999,830 B exact**, 53 files. AABB/grip rh 0.050 harness mein
FH-after se exact (diff sirf pistol lh_fore animation variance
0.298→0.301, pistol untouched).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**before = FH after (130 PASS), test = fn-test/test2/test3/test4
(130×4 PASS), after = fn-after (130 PASS, logs/fn-after.log), sab
fails=0**. Fresh `--import` clean, 0 SCRIPT ERROR
(logs/fn-import.log). Sab 44 GLB extensionsRequired=none, embedded
images=0, sab relative shared URI maujood, **COLOR_0 nongrey=0 sab
mein** (python QA `tools_src/fn_qa.py`, logs/fn-qa.log, FH baseline
se diff oopar numbers jaisa). Screenshots:
`screenshots/v88ew-fn-after-*.png` (204), compare 13 guns +
standalone: `v88ew-fn-compare-{13 guns,standalone}.png` (wide 1920)
— close crop dekh kar tasdeeq: arc kam, rear offset sheen, glint
naram, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/fn-content-check.pck` — pack
154,338,000 B (FH 154,340,896 se −2,896; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
maujood (53 lines), tex_bakelite maujood (6 lines). PCK delete,
Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FH) | untouched | **70% barqarar** |
| bear P-47 | 69 (FH) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FH) | rim/rear/glint/cap | **68% barqarar** |
| falcon P-SCAR | 67 (FH) | rim/rear/glint/cap | **67% barqarar** |
| longshot P-AWM | 66 (FH) | rim/rear/glint/cap | **66% barqarar** |
| crossbow | 63 (FH) | rim/rear/glint/cap | **63% barqarar** |
| marksman P-98 | 62 (FH) | rim/rear/glint/cap | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Rear core circle halka baqi hai — root cause mid-band specular
  geometry naapa, material/vcol/slope se ghata lekin khatam nahi;
  baked vcol hai, env probe/refraction nahi, light angle par
  gradient chipka rahega. Centre sd 3.8 (FH 4.3 se kam, lekin top/
  right asymmetry sd zyada).
- Eyecup patli rim line aur seg12 dodecagon lens-edge baqi hai;
  inner radius barhana safed strip wapas lata hai (test mein naapa),
  seg barhana tris exact torta hai.
- Glint kinara naram, hue lens ke qareeb, lekin extreme crop mein
  halki leaf outline baqi hai.
- Cap variance nahi barhi (sd 30.1); shared texture flat hai
  (sd ~2–4), annulus had pakki. Median band ke qareeb ho gaya.
- Teen lod1 ±1 collapse variance (marksman +1, kite −1, crossbow
  +1). LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

FH ke gaps mein rim arc aur kam, rear sheen aagay, glint hue ghula,
cap median band jaisa. Agla ho to: mag spine detail boxes, ya phone
touch/gyro/FPS gate — sab parent/Omer par.
