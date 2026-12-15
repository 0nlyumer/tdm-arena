# Child GG — Guns: groove gol, guard kinare, panel shape, thumbhole shape

Date: 2026-12-14/15. GF ke honest gaps par hamla, weakest 3 pehle:
marksman groove nok-daar + checker flat plate (62), crossbow guard
square kinare + grip panel rectangular flap (63), P-AWM thumbhole
rectangular + stock tube (66). Scope/rim/cap micro route nahi
chhuay. No commit/release/version. Live APK v5.11.0/code61 +
Content v15 barqarar (export-pack sirf /tmp check, phir delete;
version.json nahi chhua, staged 0). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/RAM
gate ke saath (GC character heavy process koi nahi tha; RAM avail
0.94–1.54GB).

## Root-cause measure (pehle, phir tweak)

GF-after shots par ROI scan (`tools_src/gg_measure.py`,
logs/gg-measure-before.log):
- Marksman groove tip height **21px** vs centre 37px — lambi
  nok-daar diamond slot, asal finger groove gol blunt hoti hai.
  Checker ROI lum_sd **13.3**, edge_frac 0.0279 — flat dotted
  plate, carved depth nahi. Crossbolt disc groove slot ke oopar
  float karta tha.
- Crossbow guard konay corner-box dark_frac **0.726/0.657** —
  bevel-0 square U. Trigger oopar housing se ~10mm floating.
  Grip panel rectangular, ribs panel se bahar nikaltay thay.
- P-AWM thumbhole void fill **0.903** — taqreeban perfect
  rectangle. Spine/bar gol tube. Monopod stock bar se **33–67px
  floating gap** (col 760: stock 812 par khatam, monopod 879 se).

## Kya kiya (visible fix)

Sirf 3 guns rebuild (marksman/longshot/crossbow, detail_v41).
Baqi 10 guns + 5 attachments untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ fresh `--import` → harness. Do iteration: pehli mein checker
strips border plate ke neeche chhup gaye (tan bands) aur crossbow
panel inner grey plate parha — dono host/proud usool se theek,
AWM butt spacer tabdeeli wapas (shared tex resolve count badal
gaya tha).

1. **Marksman groove gol + checker carved** — finger groove hex
   prism → 10-pt capsule profile, gol blunt siron; tip height
   21→**36px** (centre 37). Crossbolt disc groove se oopar wood
   par. Checker inner (forend + wrist, dono taraf) 3 horizontal
   strip: darmiyan proud, oopar/neechay recessed — carved depth.
   Funding: groove +32, carve +160; bolt knob sphere 18×13→15×11,
   shroud rib/crossbolt/barrel/receiver-top seg. Tri delta 0.
2. **Crossbow guard kinare + panel shape** — trigger guard bevel
   wapas (0→2.2mm) + neechay konon par gol disc, trigger housing
   tak lamba (floating khatam). Grip + fore panel rectangular
   recess (156 tris/side) → tapered raked panel + host-mat inner
   step + groove strips (60/side); grip ribs panel ke andar
   (w 30→17mm). Bachat guard bevel par, baqi cam/dampener seg
   trim se exact. Tri delta 0.
3. **P-AWM thumbhole shape + stock flat-side** — chaar konon par
   arc-approx fillet wedge, void rectangle → octagonal/gol;
   fill 0.903→**0.863**, thumbhole light_frac 0.244→**0.207**.
   Spine/bar/butt/grip loft exp 0.72→0.46–0.55, patli chauraai —
   gol tube ki jagah flat-side polymer slab. Monopod bar se juda
   (gap band, column musalsal). Grip cap slab chhota. Funding:
   fillet +48, bolt knob 18×12→16×11, barrel/brake/bore seg
   wapas. Tri delta 0, bahari AABB/grip point wahi.

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378, crossbow
18,742 — teeno exact; baqi files baseline exact). LOD collapse:
crossbow lod1 9,556→9,557 (+1 variance), baqi GF exact.
Shared kul **5,999,830 B exact**, 53 files. Harness PASS lines
GF-after se **byte-identical diff khali** (AABB/grip samet:
marksman 1.113×0.196×0.099 grip 0.216, longshot grip 0.22,
crossbow 0.888×0.207×0.728 grip 0.36).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**gg-after 130 PASS, fails=0** (logs/gg-after.log, do dafa chala —
iteration 2 ke baad dobara). Fresh `--import` clean, 0 SCRIPT
ERROR (logs/gg-import.log). Sab 44 GLB extensionsRequired=none,
embedded images=0, sab relative shared URI maujood, **COLOR_0
nongrey=0 sab mein** (logs/gg-qa.log). Screenshots:
`screenshots/v88ew-gg-after-*.png` (204), compare 13 guns +
standalone: `v88ew-gg-compare-{13 guns,standalone}.png` (wide
1920, before asal gf-after, crossbow top + marksman/longshot
stock rows samet), close crops
`v88ew-gg-crop-{marksman,crossbow,longshot}-compare.png` — dekh
kar tasdeeq: groove blunt capsule, crossbolt wood par, guard gol
tube + trigger juda, panel flap gaya ribs andar, thumbhole
octagonal, monopod juda, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gg-content-check.pck` — pack
154,374,096 B, log mein shared_tex entries 53 lines, tex_bakelite
6 lines. PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka dawa
nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GF) | untouched | **70% barqarar** |
| bear P-47 | 69 (GF) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (GF) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (GF) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (GF) | thumbhole gol + flat stock + monopod | **66% barqarar** |
| crossbow | 63 (GF) | guard gol + panel tapered + trigger | **63% barqarar** |
| marksman P-98 | 62 (GF) | groove capsule + checker carve | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Marksman checker carve depth 0.5mm hai — ROI numbers taqreeban
  wahi (lum_sd 13.3→13.2, edge 0.0279→0.0277), strip seam sirf
  close crop mein halki dikhti hai; field ab bhi dotted plate ke
  qareeb hai, asal carved diamonds nahi. Groove ab blunt slot
  hai lekin andar ki golai (concave shading) nahi, flat dark hai.
- Crossbow guard gol hai lekin konon par disc knob jaisay
  ubhartay hain (corner dark_frac BL 0.726→0.714, BR
  0.657→0.727 — measure behtar nahi, shape gol hai). Grip panel
  host-mat mein ghul gaya, ribs ab panel ki jagah grip ribs
  parhtay hain; panel shape alag se nahi parhta.
- P-AWM thumbhole octagonal hai lekin fillet wedge seam/frame
  jaisay dikhtay hain, asal moulded gol kinara nahi; void ab bhi
  bara hai (fill 0.863). Cheek wheels par numbering arc barqarar;
  butt checker strip aur grip cap grey slab barqarar; stipple
  sirf normal map par.
- Scope rear core oval / rim line / glint / cap — FT wali hadain
  barqarar, is round mein nahi chhuay. Mag spine host-mat
  armory distance par ghulna bhi barqarar.
- Crossbow lod1 +1 collapse variance. LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

Groove nok, guard square, panel flap, thumbhole rectangle,
monopod floating — paanchon shape defect band. Agla ho to:
marksman checker asal carved diamond geometry / groove concave
shading, crossbow guard corner knob ghulana, AWM thumbhole
moulded rim / wheel numbering, baqi guns (falcon/buzzsaw/bear/
viper) mag spine host-mat usool par, ya phone touch/gyro/FPS
gate — sab parent/Omer par.
