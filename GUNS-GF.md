# Child GF — Guns: forend groove, guard connection, thumbhole shape

Date: 2026-12-14. GE ke honest gaps par hamla, weakest 3 pehle:
marksman handguard/forend smooth (62), crossbow pistol-grip panel
flap + trigger guard floating (63), P-AWM thumbhole bara
rectangular (66). Scope/rim/cap micro route nahi chhuay. No
commit/release/version. Live APK v5.11.0/code61 + Content v15
barqarar (export-pack sirf /tmp check, phir delete; version.json
nahi chhua, staged 0). Updater/lobby/cloud aur character files
nahi chhuay. Heavy runs sequential, process/RAM gate ke saath
(GC character ke wait-loop chal rahe thay, heavy process koi
nahi tha; RAM avail 1.1–1.9GB).

## Root-cause measure (pehle, phir tweak)

GE-after shots par ROI scan (`tools_src/gf_measure.py`,
logs/gf-measure-before.log):
- Marksman handguard edge_frac **0.0273**, forend side **0.0192**
  — smooth walnut tube, koi grasping groove nahi.
- Crossbow trigger guard peeche se juda hi nahi tha: close-grip
  row 400 par grip run 866–1060, guard bottom bar 1187 se —
  **126px khaali gap**, L-shape floating. Grip panel 30×70mm
  vertical, raked grip ke front (0.330) se bahar (0.332) flap.
  Rail recess halki grey plate slab parhti thi.
- P-AWM thumbhole void ~149×99mm rectangular, close-stock
  light_frac **0.329** (asal AWM ~90×55mm). Stock spine/bar
  patli tube, grip pillar patla.

## Kya kiya (visible fix)

Sirf 3 guns rebuild (marksman/longshot/crossbow, detail_v41).
Baqi 10 guns + 5 attachments untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ fresh `--import` → harness.

1. **Marksman forend/handguard groove** — dono taraf lambi
   finger grasping groove (hex prism, x 0.505–0.588) + handguard
   longitudinal groove 2 segment/side. Pehla test honest nakam:
   GunWalnutDark flat face dielectric specular se **tan plate**
   parhi (edge_frac wahi 0.0272) — naya metallic-tinted
   `GunWalnutGroove` (EV eyecup usool, F0 albedo jitna) + patli
   groove par gehra carved slot parhta hai. Handguard edge
   0.0273→**0.0290**, forend edge 0.0192→**0.0236**, forend
   dark_frac 0.377→0.498. Funding: groove 88 tris, bolt knob
   sphere 20×14→18×13 (−88). Tri delta 0.
2. **Crossbow guard + panel + rail slab** — trigger guard ab
   rear raked post se grip front se milta hai, dono post oopar
   rail tak, trigger lamba; row-400 gap 126px→**18px** (grip
   873–1060, rear post 1078–1113). Grip panel 30×70→22×58mm,
   front grip ke andar. Rail recess host-mat (GunMetalDark
   inner+frame), grey slab gaya; grip ROI dark_frac
   0.163→0.216. Guard bevel-0 boxes se **−276 tris** bachat,
   cam/cam_groove/hub/dampener/limb_bolt/silencer_rib/
   retainer_pin seg par wapas. Tri delta 0.
3. **P-AWM thumbhole chhota** — butt agla station 0.146→0.168
   andar, spine moti (hh 0.014→0.019/0.020), stock_bar oopar
   (cz −0.116→−0.104) + moti, grip pillar chaura (hx
   0.022→0.026). Station count wahi, tri delta 0, bahari
   AABB/grip point wahi. Thumbhole light_frac 0.329→**0.244**,
   stock row width 926→1007px. Grip panel 24×64→20×52mm.

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378, crossbow
18,742 — teeno exact; baqi files baseline exact). LOD collapse:
marksman lod1 8,222→8,223 (+1 variance), baqi GE exact.
Shared kul **5,999,830 B exact**, 53 files. Harness PASS lines
GE-after se **byte-identical diff khali** (AABB/grip samet:
marksman 1.113×0.196×0.099 grip 0.216, longshot grip 0.22,
crossbow 0.888×0.207×0.728 grip 0.36).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**gf-after 130 PASS, fails=0** (logs/gf-after.log, do dafa chala —
groove material iteration ke baad dobara). Fresh `--import`
clean, 0 SCRIPT ERROR (logs/gf-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (logs/gf-qa.log).
Screenshots: `screenshots/v88ew-gf-after-*.png` (204), compare
13 guns + standalone: `v88ew-gf-compare-{13 guns,standalone}.png`
(wide 1920, before asal ge-after, crossbow top + marksman/longshot
stock rows samet), close crops `v88ew-gf-crop-{marksman,crossbow,
longshot}-compare.png` — dekh kar tasdeeq: groove gehra slot,
guard juda hua, panel chhota, thumbhole chhota, rainbow kahin
nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gf-content-check.pck` — pack
154,366,032 B, log mein shared_tex entries 53 lines, tex_bakelite
6 lines. PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka dawa
nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GE) | untouched | **70% barqarar** |
| bear P-47 | 69 (GE) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (GE) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (GE) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (GE) | thumbhole chhota + panel | **66% barqarar** |
| crossbow | 63 (GE) | guard juda + panel + host rail | **63% barqarar** |
| marksman P-98 | 62 (GE) | forend/handguard groove | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Marksman groove ab gehra slot hai lekin nok-daar kinare
  diamond jaisay hain, asal gol grasping groove nahi; checker
  field ab bhi flat bakelite plate hai, carved diamonds nahi.
  Handguard ab bhi bara smooth tube hai, groove sirf kinara hai.
- Crossbow guard juda hai lekin bevel-0 square kinare hain
  (purana rounded tha); grip panel ab bhi rectangular flap
  parhta hai, sirf chhota. Cam/spoke detail wahi had.
- P-AWM thumbhole chhota hai lekin ab bhi rectangular, spine/bar
  tube jaisay; cheek wheels par numbering arc barqarar; stipple
  sirf normal map par.
- Scope rear core oval / rim line / glint / cap — FT wali hadain
  barqarar, is round mein nahi chhuay. Mag spine host-mat
  armory distance par ghulna bhi barqarar.
- Marksman lod1 +1 collapse variance. LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

Guard floating, thumbhole void, forend smoothness, rail slab —
chaaron shape defect band. Agla ho to: marksman checker carved
depth, crossbow grip panel shape/guard kinare, AWM stock tube/
wheel numbering, baqi guns (falcon/buzzsaw/bear/viper) mag spine
host-mat usool par, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
