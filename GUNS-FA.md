# Child FA — Guns EW gaps: vertex-color gradients (glint/rear/ribs), cap grain

Date: 2026-12-14. EW ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/RAM check
ke saath (available 292MiB–1.8GiB, character round concurrent — OOM
nahi; pehle sirf scope_8x test build + 2 harness iterations, phir full
rebuild).

## Root-cause measure (pehle, phir tweak)

EW after shots, apni naap boxes (rear centre/outer EW numbers se exact
match): rear centre median (18,42,70) lum 38.9 **sd 0.7**, outer
(6,26,53) lum 23.7, top lum 32.6 — flat oval, gradient absent.
Ribs box median (16,16,18) lum 16.1 sd 19.6 p95 32.1. Glint zone
lum 44.1 sd 10.8 — soft blob uniform. Cap arc median (69,70,75)
lum 69.8 sd 47.9 — grain variance halki.

Root cause: material tweak ki had khatam — emission/albedo uniform
hai, env probe/refraction nahi, is liye falloff geometry par baked
vertex-color gradient (COLOR_0, albedo multiply) se aayega. Pipeline
test pehle: corner FLOAT_COLOR join/export par COLOR_0 ubyte/ushort
normalized, `export_vertex_color='ACTIVE'` +
`export_all_vertex_colors=False` se COLOR_1 duplicate khatam.
Group ke baqi parts safed (1.0) fill export par — body group
(gradient nahi) bilkul untouched, sirf attach/scope group par COLOR_0.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, red_dot, ext_mag
untouched. Pipeline wahi: builder → `bz_postprocess.sh` → shared
externalize `--discard` → LOD regen (collapse 0.51/0.26) → LOD
postprocess → externalize `--discard` → fresh `--import` → harness.
Saaray badlav `tools_src/build_guns_v36.py` mein hain
(`_vcol`/`_vcol_angular` helper, export safed-fill).

1. **Rear gradient asal** — dome vcol ring falloff (kinara .48 →
   mid .62 → inner .85 → centre 1.0) + oopar halka roshan (sky
   side); emission aadhi, albedo oopar taake gradient govern karay.
   Centre (18,42,70)→**(21,43,73)** lum 38.9→40.5, **sd 0.7→3.2**;
   outer lum 23.7→16.5, top 32.6→42.2. Flat oval ki jagah dome
   falloff parhta hai. Honest: ye baked gradient hai, asal
   specular/env probe nahi — har angle par yahi falloff rahega.
2. **Ribs shape crest se aagay** — eyecup/ribs angular vcol
   (neechay .62 → oopar 1.0) + albedo oopar (BandMatte .019→.030,
   Eyecup .027→.042). Ribs median lum 16.1→15.1 (wahi), p95
   32.1→34.1, sd 19.6→20.2 — shape ab sirf crest nahi, poori
   golai par parhti hai, median EW (21,21,23 wali box) se gehra
   nahi gaya. Pehli iteration floor .40 par median aadha ho gaya
   tha (7.1), scope_8x test mein pakra aur theek kiya.
3. **Glint blob → ghula crescent** — ribbon vcol fade (andar kinara
   .50 → bahar rim 1.0, siron par ghula), albedo oopar, emission
   EW level par wapas. Glint zone lum **44.1 exact wahi**, sd
   10.8→10.9. Honest: extreme crop mein halki leaf silhouette ab
   bhi hai — geometry crescent hi hai, refraction nahi; kul jhalak
   wahi, kinara pehle se naram.
4. **Band cap grain** — cap planar UV 11→24, GunBandCap rough
   .82→.78 metal .60→.50. Cap arc median lum 69.8→69.6 (wahi),
   sd 47.9→49.2 — variance halki barhi, dawa bara nahi. Angle-hash
   vcol try kiya tha lekin 2-material textured band par Blender
   exporter COLOR_0 bigaad deta hai (side prim rainbow patches,
   scope_8x test mein pakra, QA mein nongrey check joda) — cap
   object par vcol nahi rakha, grain texture se hi hai.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,019,148 → 1,060,032 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,222/4,192 exact | 734,844 → 778,780 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 948,264 → 993,608 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,449 exact | 1,130,152 → 1,171,032 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 828,308 → 873,396 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,771/4,470 exact | 776,164 → 822,020 |
| crossbow | 18,742 → 18,742 (0) | 9,556/4,871 exact | 839,744 → 884,844 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 208,256 → 255,524 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 203,704/203,760 → 249,840/249,912 |

Baqi 6 guns + red_dot/ext_mag QA mein byte-exact wahi (20/44 files
unchanged). LOD0 kul **0 tris**, LOD tris bhi EW exact (variance
wahi jo EW mein thi). GLB size +41–47KB/file COLOR_0 ki wajah se
(24 files, kul ~+0.95MB; pack par asar neechay). Shared kul
**5,999,830 B exact**, 53 files. AABB/grip rh 0.050 harness mein
EW-after se exact (diff sirf pistol lh_fore animation variance
0.303→0.308, pistol untouched).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (EW pattern, 13 guns,
standalone): **before = EW after (130 PASS, logs/ew-after.log),
after = tag fa-after (130 PASS, logs/fa-after.log), dono fails=0**
— 130+130. Scope_8x test iterations bhi 130+130 PASS
(logs/fa-test.log, fa-test2.log). Fresh `--import` clean,
0 SCRIPT ERROR (logs/fa-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared URI
maujood, **COLOR_0 nongrey=0 sab mein** (python QA
`tools_src/fa_qa.py`, logs/fa-qa.log, baseline
logs/fa-baseline-qa.log). Screenshots:
`screenshots/v88ew-fa-after-*.png`, compare 13 guns + standalone:
`v88ew-fa-compare-{13 guns,standalone}.png` (wide 1920) — close
crop dekh kar tasdeeq: rear dome gradient, ribs golai par shape,
glint naram, cap grain halka, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/fa-content-check.pck` — pack
154,337,040 B (EW 154,316,144 se +20,896), log mein shared_tex
entries maujood (53 lines), tex_bakelite maujood (9). PCK delete,
Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (EW) | untouched | **70% barqarar** |
| bear P-47 | 69 (EW) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (EW) | vcol gradient glint/rear/ribs + cap | **68% barqarar** |
| falcon P-SCAR | 67 (EW) | vcol gradient glint/rear/ribs + cap | **67% barqarar** |
| longshot P-AWM | 66 (EW) | vcol gradient glint/rear/ribs + cap | **66% barqarar** |
| crossbow | 63 (EW) | vcol gradient glint/rear/ribs + cap | **63% barqarar** |
| marksman P-98 | 62 (EW) | vcol gradient glint/rear/ribs + cap | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Rear gradient ab asal falloff hai (sd 3.2) lekin baked vcol hai —
  env probe/refraction nahi, light angle badalnay par gradient
  geometry ke saath chipka rahega.
- Glint kinara naram hua, kul jhalak wahi, lekin extreme crop mein
  halki leaf silhouette baqi hai; asal coating reflection nahi.
- Ribs shape golai par parhti hai, median wahi; shade mein ab bhi
  gehra rubber hai, phone par test nahi hua.
- Cap grain variance sirf halki barhi (sd 47.9→49.2); hash-vcol
  exporter bug ki wajah se nahi lag saka, patla annulus had hai.
- GLB size COLOR_0 se +41–47KB/file barha (pack +20,896 B measured).
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

EW ke chaar gaps mein rear + ribs root-cause se hal hue, glint
naram, cap par texture had tak pahunche. Agla ho to: mag spine
detail boxes, ya phone touch/gyro/FPS gate — sab parent/Omer par.
