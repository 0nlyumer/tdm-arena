# Child GD — Guns: limb paddle taper, checker diamond, AWM sticker frame

Date: 2026-12-14. FU ke baad scope/rim/cap micro route dobara nahi
chhuay. FU ke honest gaps par hamla, weakest 3 pehle: crossbow limb
flat paddle (63), marksman checker rectangular panel (62), P-AWM
grip/forend halka frame sticker (66). No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf
/tmp check, phir delete; version.json nahi chhua, staged 0).
Updater/lobby/cloud aur character files nahi chhuay. Heavy runs
sequential, RAM/process gate ke saath (GC character concurrent;
godot/blender active ho to intezar, avail 534MB par bhi pipe chala).

## Root-cause measure (pehle, phir tweak)

FU-after shots par ROI scan (`tools_src/gd_measure.py`,
logs/gd-measure-before.log):
- Crossbow limb top view width **282px root se tip tak constant,
  taper_ratio 1.000, sd 0.0** — prism extrusion, square paddle.
  Asal compound limb chord tip par ~0.7x hota hai.
- Marksman checker hedge 0.0107 / vedge 0.0049 (**2.2x**) —
  recess_panel ki horizontal stiffening ribs grille parhti theen,
  panel rectangular tha.
- P-AWM grip ROI edge 0.1137, forend 0.1190 — GunGreenDark frame
  camo host se halka render hota tha, sticker outline (FU checker
  wala hi defect, doosri jagah).

## Kya kiya (visible fix)

Sirf 3 guns rebuild (marksman/longshot/crossbow, detail_v41).
Baqi 10 guns + 5 attachments untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ fresh `--import` → harness.

1. **Crossbow limb chord taper** — prism extrusion hata kar 8-station
   loft: root station asal profile exact (AABB x 0.800 / z 0.072
   cap barqarar), tip chord **0.68x**, sweep back 14mm, thickness
   taper 0.86x. Top view width ab tip **224px → root 283px**
   (taper 0.79 measured, sd 19.4), limb ROI edge 0.0113→**0.0211**.
   FU limb bands/spine taper centre follow karte hain (band chord
   0.105/0.095/0.082). Funding: loft prism-bevel se 304 tris sasta
   tha — stations 5→8, cam/groove seg 28→32, hub 14→18, dampener
   12→14 wapas (FU trims restore).
2. **Marksman diamond checker** — naya `diamond_panel` helper
   (v36): pointed-end hex field, 3 layer (walnut frame / dark
   border / bakelite checker inner), grille ribs khatam. Wrist
   panel bara (0.072×0.042) + **forend checkering dono taraf**
   naya (0.170×0.028 diamond). Checker hedge/vedge 2.2x→**1.46x**,
   edge 0.0155→0.0171. Funding: recess 360→diamond 120 tris,
   forend +120, knob sphere 18×12→20×14 wapas, disc hole 11→10.
3. **P-AWM host frame** — grip + forend recess frame/inner dono
   host GunGreen (step depth hi parhta hai, sticker outline gaya).
   Grip ROI edge 0.1137→**0.0815**, forend 0.1190→**0.0911**.
   Do nakam test honest record: (a) dark inner + X-crosshatch —
   inner halka parha, X laces jaisa laga (twin wala sabak);
   (b) finger/forend ribs GunGreenDark phir GunRubber — dono
   halki dash parheen. Dono hata diye, seg funding restore,
   final sirf host-frame fix hai. Tri delta 0.

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378, crossbow
18,742 — teeno exact; baqi files baseline exact). LOD collapse
variance: marksman lod1 −1 (8,223→8,222), crossbow lod1 −1
(9,557→9,556) lod2 −1 (4,871→4,870), longshot exact. Shared kul
**5,999,830 B exact**, 53 files. Harness PASS lines FU-after se
**byte-identical diff khali** (AABB/grip samet: crossbow
0.888×0.207×0.728 grip 0.36, marksman grip 0.216, longshot 0.22).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**gd-after 130 PASS, fails=0** (logs/gd-after.log). Fresh
`--import` clean, 0 SCRIPT ERROR (logs/gd-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (logs/gd-qa.log).
Screenshots: `screenshots/v88ew-gd-after-*.png` (204), compare
13 guns + standalone: `v88ew-gd-compare-{13 guns,standalone}.png`
(wide 1920, before asal fu-after, crossbow top + marksman/longshot
stock rows samet) — close crop dekh kar tasdeeq: limb taper
silhouette, diamond checker nok-daar kinara, forend panel, AWM
grip sticker gaya, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gd-content-check.pck` — pack
154,368,896 B (FU 154,360,832 se +8,064; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
53 lines, tex_bakelite 6 lines. PCK delete, Content v15/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka dawa
nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FU) | untouched | **70% barqarar** |
| bear P-47 | 69 (FU) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FU) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (FU) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (FU) | host frame | **66% barqarar** |
| crossbow | 63 (FU) | limb chord taper | **63% barqarar** |
| marksman P-98 | 62 (FU) | diamond checker + forend | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Crossbow limb taper aa gaya lekin limb ab bhi mota slab hai;
  cam/spoke detail aur fore-grip slab (edge 0.0636, is round
  untouched) wahi purani had par hain.
- Marksman diamond panel ka dark border kinara ab bhi kuch sakht
  outline deta hai; carved checkering jaisa naram kinara nahi.
  Handguard/forend tube ab bhi smooth bara hai.
- P-AWM grip/forend panel ab host mein ghulta hai lekin stipple
  texture sirf normal map par hai; rib/crosshatch dono test
  nakam hue (halki dash/laces), is liye geometry texture nahi.
  Cheek knobs kaale gole ab bhi bare parhte hain, thumbhole
  kinara plain hai.
- Scope rear core oval / rim line / glint / cap — FT wali hadain
  barqarar, is round mein nahi chhuay. Mag spine host-mat
  armory distance par ghulna bhi barqarar.
- Teen LOD −1 collapse variance (marksman lod1, crossbow
  lod1/lod2). LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

Limb paddle, checker rectangle, AWM sticker — teenon shape defect
band. Agla ho to: crossbow fore-grip slab taper/scallop, baqi guns
(falcon/buzzsaw/bear/viper) mag spine host-mat usool par, ya phone
touch/gyro/FPS gate — sab parent/Omer par.
