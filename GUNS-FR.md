# Child FR — Guns FN gaps: seg12 dodecagon, rear core, glint leaf, cap annulus

Date: 2026-12-14. FN ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua, staged kuch nahi).
Updater/lobby/cloud aur character files nahi chhuay. Heavy runs
sequential, RAM/process gate ke saath (FQ character round concurrent
tha — us ke Godot run ke dauran intezar kiya, available ~0.9–1.5GB).
Pehle scope_8x test builds (fr-test1/test2/test3, har dafa harness
130 PASS; aik test syntax-error par ruka, fix kar ke dobara) phir
full rebuild.

## Root-cause measure (pehle, phir tweak)

FN after shots, radial scan (`tools_src/fr_measure.py`): rear lens
radius ~220px, mid ring (rho .52r ≈ 114px) par lum kink — r100
37.9 → r120 40.4 (+2.5), centre 46.8, core oval mid band se gehra
disc. Eyecup arc bottom bright rows 943–979 kai band (neechay andar
wall ki safed strip), top sparse. Glint leaf lens se gehra silhouette.
Cap: global dark_sd 30.1 vs band side 31.5, median 31.8 vs 32.3,
local |dx3| mean 4.39 vs band 1.32 — cap variance asal mein band ke
barabar/oopar hai. Shared tex_metal naapi: albedo channel sd
2.4–2.8, 8x8 tile sd max 3.6 (min 1.2), normal G sd 6.5, rough G
sd 4.0 — koi high-variance region nahi, UV remap se grain nahi
barh sakti, annulus had pakki.
Test sabak: ring rim ke aur qareeb (0.15mm) se bottom bright
.006→.019 (parallax gap barha) — 0.25mm rakha. Cap scallop geometry
(cap ring verts alternate 0.18mm, phir 0.40mm andar) se local
variance bilkul wahi (mean 4.39→4.35) aur median band se door —
scallop wapas liya, cap FN halat par hai. Glint kinara vcol gehra
fade outline deta tha kyunke leaf lens se gehra hai; kinara oopar
lens rang ke qareeb karnay se naram hua.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, pistol, red_dot,
ext_mag untouched (warm glint proud wahi rakha). Pipeline wahi:
builder → `bz_postprocess.sh` → shared externalize `--discard` →
LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → fresh `--import` → harness. Badlav
`tools_src/build_guns_v36.py` + funding teen scope builders
(`build_attach_ci.py`, `build_guns_v37.py`, `build_guns_v40.py`).

1. **Seg12 dodecagon khatam** — inner ring seg12→**seg24** (lens
   seg jaisa), funding har scope site par exact −24: scope tube
   verts 28→24 (−8) + objective sleeve 28→20 (−16, dark tunnel).
   Ring inner rho .96→.92 (neechay wall gap dhakay), outer
   1.31→1.325r eyecup wall mein seal (1.325×.95=1.259 tube-r <
   rib 1.30, AABB exact), xa rim se 0.25mm peechay. Eyecup vcol
   floor .58→.35 (neechay andar wall safed strip). Arc bottom
   bright_frac **.006→.001**, inner_ring_bottom .008→.000, top
   .002 wahi. Lens kinara ab gol hai, dodecagon nahi parhta.
   Honest: patli rim line top/bottom ab bhi halki hai.
2. **Rear core specular band ghula** — profile slope qareeb: mid
   ring x1−1.6→x1−1.8mm, centre x1−3.8→x1−2.8mm (rim se 1.2mm
   recessed, AABB exact), GunLensRearMid rough .165→.28 metal
   .41→.32 (Godot compatibility mein specular ring phailay, env
   probe/refraction nahi), albedo oopar, vcol ring
   (.36/.55/.95)→(.30/.45/.80). Radial kink r100→r120
   **+2.5→+0.7**, centre lum 43.8→**49.2**, top 36.6→42.7,
   bottom 28.6→35.6. Honest: core oval ab bhi halka parhta hai
   (baked vcol + frustum specular), lekin kinara naram aur kul
   rear roshan. Rear_right measure box ab ring se bhara hai
   (inner .92), median wahan lens nahi ring hai — dawa nahi.
3. **Glint leaf outline naram** — emission .018→.006 (halo
   .010→.004; emission floor vcol se nahi ghulta tha), kinara
   vcol outer .70→.90 inner .35→.80, siron par fade .42→.70,
   albedo darmiyan, proud core 0.05→0.02mm halo 0.02→0.01mm
   (warm/red-dot wahi). Leaf ab lens se halka/roshan jhalak hai,
   gehra silhouette nahi; glint zone lum 41.1 wahi, sd 14.1.
   Honest: extreme crop mein halki leaf shakal ab bhi hai.
4. **Cap annulus had naapi, dawa nahi** — texture tile variance
   aur scallop geometry dono naapay, variance nahi barhi; cap
   FN halat par wapas (right dark_med 31.8, dark_sd 30.0, band
   side 32.3/31.5, local variance band se oopar). Cap par vcol
   nahi (exporter COLOR_0 bug, nongrey barqarar).
5. **Ribs** — dark_med 10.2→10.0, ribs_top 24.2→20.2 (eyecup
   floor kam ka asar measure box mein), bottom p95 11.1 wahi,
   crushed nahi.

## Numbers (measured)

LOD0 kul **0 tris** (7 guns + 3 scopes sab exact, baqi files
byte-size wahi). LOD tris FN se exact **siwaye do lod1 collapse
variance −1**: marksman 8,223→8,222, kite 8,771→8,770. Shared kul
**5,999,830 B exact**, 53 files. Harness PASS lines (AABB/grip rh
0.050 samet) FN-after se **byte-identical diff khali**.

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**before = FN after (130 PASS), test = fr-test1/test2/test3
(130×3 PASS), after = fr-after (130 PASS, logs/fr-after.log), sab
fails=0**. Fresh `--import` clean, 0 SCRIPT ERROR
(logs/fr-import.log). Sab 44 GLB extensionsRequired=none, embedded
images=0, sab relative shared URI maujood, **COLOR_0 nongrey=0 sab
mein** (python QA `tools_src/fr_qa.py`, logs/fr-qa.log, baseline
logs/fr-baseline-qa.log se diff oopar numbers jaisa). Screenshots:
`screenshots/v88ew-fr-after-*.png` (204), compare 13 guns +
standalone: `v88ew-fr-compare-{13 guns,standalone}.png` (wide 1920)
— close crop dekh kar tasdeeq: dodecagon gaya, bottom strip gayi,
rear core naram, glint halka, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/fr-content-check.pck` — pack
154,356,112 B (FN 154,338,000 se +18,112; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
53 lines, tex_bakelite 6 lines. PCK delete, Content v15/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FN) | untouched | **70% barqarar** |
| bear P-47 | 69 (FN) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FN) | seg24/rear/glint | **68% barqarar** |
| falcon P-SCAR | 67 (FN) | seg24/rear/glint | **67% barqarar** |
| longshot P-AWM | 66 (FN) | seg24/rear/glint | **66% barqarar** |
| crossbow | 63 (FN) | seg24/rear/glint | **63% barqarar** |
| marksman P-98 | 62 (FN) | seg24/rear/glint | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Rear core oval halka baqi hai — slope/rough/vcol se kink
  +2.5→+0.7 ghata lekin khatam nahi; baked vcol hai, env
  probe/refraction nahi, light angle par gradient chipka rahega.
- Eyecup patli rim line top/bottom baqi hai (bright_frac
  .002/.001); dodecagon aur bottom safed strip khatam hain.
- Glint leaf shakal extreme crop mein halki baqi hai, ab gehra
  silhouette nahi, roshan jhalak hai.
- Cap variance nahi barhi — texture flat (tile sd max 3.6),
  scallop geometry naapi gayi, asar nahi; annulus had pakki,
  lekin cap variance/median band ke barabar hai.
- Do lod1 −1 collapse variance (marksman, kite). LOD0 0 tris
  exact hai. Scope tube/sleeve seg kam (24/20) funding hai —
  sleeve dark tunnel mein hai, tube smooth shading par hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

FN ke gaps mein dodecagon aur bottom strip khatam, rear kink ghata,
glint silhouette ghula. Agla ho to: mag spine detail boxes, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
