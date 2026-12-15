# Child FC — Guns FA gaps: rear step/asymmetry, inner-ring flash, glint leaf, ribs crushed black, cap grain

Date: 2026-12-14. FA ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, RAM-gate
(available >=850–900MiB) ke saath, character round concurrent — OOM
nahi. Pehle scope_8x test build + harness (130 PASS), phir full rebuild;
glint width patla karnay se LOD collapse ±1 tri hua to width FA par
wapas kar ke dobara full rebuild (geometry exact lazmi).

## Root-cause measure (pehle, phir tweak)

FA after shots, apni naap boxes (`tools_src/fc_measure.py`,
logs/fc-measure-fa.log): rear centre lum 45.4 sd 2.7, top 33.3,
bottom 24.6 — gradient hai lekin core material step (outer se 1.7x)
concentric target circle banata hai. Inner-ring top box median 31.2,
silver arc flash. Glint zone lum 41.1 sd 14.0, extreme crop mein leaf
lens se gehra silhouette. Ribs dark median 14.1 p95 35.1, bottom box
median lum 0 — neechay crushed kaala. Cap right arc dark median 30.7
sd 30.2 — grain variance halki.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, pistol, red_dot,
ext_mag untouched. Pipeline wahi: builder → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse 0.51/0.26) →
LOD postprocess → externalize `--discard` → fresh `--import` →
harness. Saaray badlav `tools_src/build_guns_v36.py` mein hain,
geometry/tris bilkul wahi (sirf material/vcol/UV).

1. **Rear target circle ghula** — material steps qareeb (core/outer
   1.7x → ~1.4x), vcol ring contrast zyada (.40/.56/.82/1.0) +
   lateral asymmetry (decal side roshan). Centre lum 45.4→42.0,
   **sd 2.7→3.5**; top 33.3→34.5 sd 5.9→7.7, right 29.5→30.4 vs
   left 24.7→25.6 — offset sheen, concentric oval kam. Test
   iteration mein centre 37.8 tak gehra ho gaya tha, core wapas
   oopar kar ke theek kiya. Honest: core circle halka ab bhi
   parhta hai, baked vcol hai — env probe/refraction nahi.
2. **Inner-ring silver flash kam** — GunInnerRing metallic 1
   tinted F0 (eyecup usool), rough .85. Inner-ring top box median
   31.2→23.8. Honest: neechay wali safed arc ab bhi hai — wo
   eyecup inner wall ki sky specular hai, inner ring nahi.
3. **Glint leaf ghula** — albedo bright, emission oopar
   (.018→.035 core), andar kinara vcol fade .50→.30, siron par
   fade zyada. Glint zone lum **41.1 exact wahi**, sd 14.0 wahi.
   Width patla try kiya tha lekin LOD ±1 tri ki wajah se FA width
   wapas — honest: extreme crop mein halki leaf silhouette baqi.
4. **Ribs crushed black oopar** — angular vcol floor .62→.72
   (exponent 1.25), albedo halka neechay. Ribs dark median
   14.1→14.7, p95 35.1→34.8, bottom p95 10.7→12.1 — bottom ab
   bilkul kaala nahi, median taqreeban wahi.
5. **Band cap grain** — cap planar UV 24→36, GunBandCap rough
   .78→.72 metal .50→.42. Cap right arc dark median 30.7→33.0,
   sd 30.2→30.1 wahi — variance dawa nahi, patla annulus had hai.
   Cap object par vcol nahi (exporter COLOR_0 rainbow bug, QA
   nongrey check barqarar).

## Numbers (measured)

LOD0 kul **0 tris** (7 guns + 3 scopes sab exact, baqi 20/44 files
byte-size wahi). LOD tris FA se exact **siwaye kite lod1
8,771→8,772 (+1)** — collapse triangulate variance, geometry wahi
hai; baqi 13 LOD files exact. GLB size sirf ±12–92 B/file (24 files).
Shared kul **5,999,830 B exact**, 53 files. AABB/grip rh 0.050
harness mein FA-after se exact (diff sirf pistol lh_fore animation
variance 0.308→0.299, pistol untouched).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**before = FA after (130 PASS, logs/fa-after.log), test = fc-test
(130 PASS, logs/fc-test.log), after = fc-after (130 PASS,
logs/fc-after.log), sab fails=0**. Fresh `--import` clean,
0 SCRIPT ERROR (logs/fc-import.log; pehli harness koshish runtime
restart se adhoori rahi, dobara chala kar mukammal ki). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared URI
maujood, **COLOR_0 nongrey=0 sab mein** (python QA
`tools_src/fc_qa.py`, logs/fc-qa.log). Screenshots:
`screenshots/v88ew-fc-after-*.png` (204), compare 13 guns +
standalone: `v88ew-fc-compare-{13 guns,standalone}.png` (wide 1920)
— close crop dekh kar tasdeeq: rear offset sheen, inner-ring flash
kam, glint naram, ribs bottom parhta hai, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/fc-content-check.pck` — pack
154,338,112 B (FA 154,337,040 se +1,072; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
maujood (53 lines), tex_bakelite maujood (6 lines). PCK delete,
Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FA) | untouched | **70% barqarar** |
| bear P-47 | 69 (FA) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FA) | rear/glint/ribs/cap | **68% barqarar** |
| falcon P-SCAR | 67 (FA) | rear/glint/ribs/cap | **67% barqarar** |
| longshot P-AWM | 66 (FA) | rear/glint/ribs/cap | **66% barqarar** |
| crossbow | 63 (FA) | rear/glint/ribs/cap | **63% barqarar** |
| marksman P-98 | 62 (FA) | rear/glint/ribs/cap | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Rear gradient asymmetric hua (sd 3.5) lekin baked vcol hai —
  env probe/refraction nahi, core circle halka baqi, light angle
  badalnay par gradient geometry ke saath chipka rahega.
- Glint kinara naram, kul jhalak wahi, lekin extreme crop mein
  halki leaf silhouette baqi hai; width patla LOD exact ki wajah
  se nahi ho saka.
- Eyecup inner wall ki neechay wali safed specular arc baqi hai.
- Ribs bottom crushed nahi raha, median wahi; shade mein ab bhi
  gehra rubber hai, phone par test nahi hua.
- Cap grain variance nahi barhi (sd wahi); hash-vcol exporter bug
  ki wajah se nahi lag saka, patla annulus had hai.
- Kite lod1 +1 tri (collapse variance) — LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

FA ke chaar gaps mein rear + ribs root-cause se aagay barhay, glint
naram, cap par texture had tak pahunche. Agla ho to: mag spine
detail boxes, ya phone touch/gyro/FPS gate — sab parent/Omer par.
