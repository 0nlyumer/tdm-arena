# Child EV — Guns ER gaps: ribs/eyecup grey floor, band cap grain

Date: 2026-12-14. ER ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/RAM check
ke saath (available 564MiB–1.4GiB, OOM nahi; character round concurrent).

## Root-cause measure (pehle, phir tweak)

ER after 8x eyerear pixel median (same camera, apni naap):
ribs **(31,31,31)**, tube (10,12,16), rear centre (8,29,55) vs outer
(0,15,39). Ribs albedo pehle hi 0.001 aur eyecup 0.003 tha, phir bhi
ribs tube se ~3x bright — ye diffuse nahi, dielectric **F0=0.04
ambient/sky specular floor** hai; albedo aur kam karne se nahi jata
(ER mein yehi hua: ribs median takreeban wahi raha). Ringband cap arc
(29,29,30) vs bell (20,21,26) — cap flat matte, grain nahi.

Hal: metallic=1 + tinted albedo, taake F0 albedo jitna ho aur floor
control mein aaye (roughness zyada, rubber read wahi). Ye
KHR_materials_specular extension ke baghair hai — extensionsRequired
none barqarar.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns (viper/bear/wasp/hornet/
pistol), pump, red_dot, ext_mag untouched exact. Pipeline wahi:
builder → `bz_postprocess.sh` → shared externalize `--discard` →
LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → fresh `--import` → harness. Saaray badlav
`tools_src/build_guns_v36.py` mein hain.

1. **Ribs/eyecup F0 floor kam** — GunBandMatte
   (0.0010, rough .97, metal 0) → (0.013, rough .92, metal 1.0);
   GunEyecup (0.0030, .97, 0) → (0.020, .94, 1.0). Ribs median
   (31,31,31) → **(12,12,14)**, tube (9,11,15) ke qareeb. Eyerear
   crop mein grey banden ghul gayin, rib shape crest edges se ab
   bhi parhti hai, eyecup gehra rubber. Tris wahi.
2. **Band cap grain** — cap faces GunBandMatte (flat) se naye
   GunBandCap par: wahi shared tex_metal (naya texture nahi,
   shared exact), rough .95/metal .85, cap planar disc UV
   (local x/y × 5, tube grain scale). Cap arc median
   (29,29,30) → **(17,19,23)**, bell (20,21,26) mein ghula.
   Honest: cap annulus patla hai, grain extreme close par halka
   parhta hai, aam doori par sirf dark textured kinara hai —
   flat grey arc khatam, lekin grain dawa bara nahi.
3. Glint/rear **nahi chhuay** — ER faint wisp aur eccentric oval
   waisay hi (rear centre/outer median exact wahi: (8,29,55)/
   (0,15,39)). Extreme-close glint lakeer aur rear specular
   absent wala gap honest baqi hai (refraction/env probe nahi,
   sun peechay hai).

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| falcon P-SCAR | 22,582 → 22,582 (0) | 11,512/5,866 exact | 1,017,556 → 1,019,156 |
| marksman P-98 | 16,128 → 16,128 (0) | 8,223/4,192 exact | 733,256 → 734,856 |
| longshot P-AWM | 21,378 → 21,378 (0) | 10,899/5,555 exact | 946,676 → 948,276 |
| buzzsaw P-249 | 24,820 → 24,820 (0) | 12,654/6,448 exact | 1,128,560 → 1,130,164 |
| ridge P-24 | 17,488 → 17,488 (0) | 8,917/4,545 exact | 826,720 → 828,316 |
| kite P-SKS | 17,204 → 17,204 (0) | 8,771/4,470 exact | 774,580 → 776,176 |
| crossbow | 18,742 → 18,742 (0) | 9,556/4,871 → 9,557/4,871 | 838,152 → 839,756 |
| attach scope_2x | 4,264 → 4,264 (0) | — | 206,672 → 208,264 |
| attach scope_4x/8x | 4,264 → 4,264 (0) | — | 202,124/202,172 → 203,720/203,768 |

Baqi 6 guns + red_dot/ext_mag QA mein byte-exact wahi. LOD0 kul
**0 tris**. LOD decimate variance sirf crossbow LOD1 +1. GLB
+1,592..+1,604B (naya GunBandCap material + cap UV). Shared kul
**5,999,830 B exact**, 53 files. AABB/grip rh 0.050 harness mein
before/after exact (diff sirf pistol lh_fore animation variance
0.308→0.298, pistol untouched).

## Verification

Harness `project/scripts/dev_v88ev_guns.gd` + scene (ER pattern,
13 guns, standalone): **before aur after same camera, dono
fails=0, 130+130 PASS** (logs/ev-before.log, ev-after.log,
204+204 shots). Fresh `--import` clean, 0 SCRIPT ERROR. Sab
44 GLB extensionsRequired=none, embedded images=0, sab relative
shared URI maujood (python QA `tools_src/ev_qa.py`,
logs/ev-qa.log, baseline logs/ev-baseline-qa.log). Screenshots:
`screenshots/v88ev-{before,after}-*.png`, compare 13 guns +
standalone: `v88ev-compare-{13 guns,standalone}.png` (wide 1920)
— close crop dekh kar tasdeeq: ribs/eyecup gehre, grey banden
khatam; cap arc dark, bell mein ghula; rear/glint wahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ev-content-check.pck` — pack
154,315,152 B, log mein shared_tex entries maujood (53 lines),
tex_bakelite maujood. PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Ribs/cap fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (ER) | untouched | **70% barqarar** |
| bear P-47 | 69 (ER) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (ER) | ribs/eyecup gehre, cap grain | **68% barqarar** |
| falcon P-SCAR | 67 (ER) | ribs/eyecup gehre, cap grain | **67% barqarar** |
| longshot P-AWM | 66 (ER) | ribs/eyecup gehre, cap grain | **66% barqarar** |
| crossbow | 63 (ER) | ribs/eyecup gehre, cap grain | **63% barqarar** |
| marksman P-98 | 62 (ER) | ribs/eyecup gehre, cap grain | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Ribs grey banden asal mein ghul gayin (31→12), lekin eyecup ab
  bohat gehra hai — shade mein rib shape sirf crest edges se
  parhti hai; phone par test nahi hua.
- Band cap arc bell mein ghula (17 vs 20) aur grain maujood hai,
  lekin patlay annulus par grain halka hi parhta hai.
- Glint extreme close par halki lakeer ab bhi dikhti hai (asal
  refraction/env probe nahi); rear specular is light angle par
  ab bhi absent, eccentric oval hi hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

ER ke do gaps (ribs grey, cap flat) root-cause se hal hue; glint
lakeer/rear specular asal env-probe/refraction ke baghair wahi
rahen ge. Agla ho to: mag spine detail boxes, ya phone
touch/gyro/FPS gate — sab parent/Omer par.
