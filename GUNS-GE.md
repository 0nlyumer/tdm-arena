# Child GE — Guns: fore slab, diamond groove, cheek wheels + grip rake

Date: 2026-12-14. GD ke honest gaps par hamla, weakest 3 pehle:
marksman diamond border (62), crossbow fore-grip slab + limb mota
slab (63), P-AWM cheek gole + vertical grip slab (66). Scope/rim/
cap micro route nahi chhuay. No commit/release/version. Live APK
v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp check,
phir delete; version.json nahi chhua, staged 0). Updater/lobby/
cloud aur character files nahi chhuay. Heavy runs sequential,
RAM/process gate ke saath (GC character concurrent; aik export-pack
GC godot ke saath overlap ho gaya, dono kamyab, RAM avail 638MB).

## Root-cause measure (pehle, phir tweak)

GD-after shots par ROI scan (`tools_src/ge_measure.py`,
logs/ge-measure-before.log):
- Crossbow fore-grip loft hx 38/34/28mm = **76mm chaura slab**,
  armory row width **121px** oopar, 95px neeche. Asal fore-grip
  ~40-55mm hota hai. Limb thickness taper tip par sirf 0.86x tha.
- Marksman diamond border 3.5mm **near-black GunDetailDark ring**,
  close-stock vdark_frac 0.249, sakht outline. Carved checkering
  ka kinara walnut ka gehra saaya hota hai, kaala ring nahi.
- P-AWM cheek knobs `pin_domed` ke **kaale gole** (r 8.75mm sphere)
  thay, grip centre shift sirf 8mm/146mm (~5deg) — vertical slab.
  Close-stock grip centre rows 1609→1574 (35px shift).

## Kya kiya (visible fix)

Sirf 3 guns rebuild (marksman/longshot/crossbow, detail_v41).
Baqi 10 guns + 5 attachments untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ fresh `--import` → harness.

1. **Crossbow fore slab + limb patla** — fore loft hx
   38/34/28→**27/24/20mm**, centre/fore_frac wahi, scallops nayi
   front face par, recess panel 40→30mm. Armory fore width
   121→**86px** oopar, 95→73px neeche, centre wahi (1198).
   Limb thickness taper tip szs 0.86→**0.68** (root station/AABB
   z 0.072 exact), limb spine top face follow (0.071→0.069).
   Topology wahi, tri delta 0.
2. **Marksman diamond groove** — border ring 3.5mm near-black →
   **1.25mm walnut-dark groove** (naya flat `GunWalnutDark`, koi
   texture nahi), frame halo 5.25→2.25mm, checker field bara.
   Pehla test honest nakam: halka walnut (0.085) **light pinstripe**
   ban gaya, edge_frac 0.0161→0.0458 — gehra saaya (0.026) par
   edge **0.0231**, kaala/light outline dono gaya, close crop mein
   naram brown groove parhta hai. vdark_frac 0.249→0.320 checker
   field baray honay se hai, border se nahi. Tri delta 0.
3. **P-AWM cheek wheels + grip rake** — pin_domed gole → **knurled
   thumb-wheels** (r 12mm, teeth13, dono taraf) + shaft + riser
   slot; cheek vedge 0.0051→**0.0126** (daant parhtay hain).
   Grip bottom 21mm peeche (rake ~5deg→~13deg), top/grip point
   wahi, recess panel + grip cap rake follow (pehla panel bottom
   corner flap bana, chhota kar ke theek). Close-stock grip
   centre shift 35→**64px** (1600→1536). Funding: pin_domed
   444/knob → wheel set 408, bachat 72 tris barrel/receiver/
   brake seg par wapas, kul delta 0.

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378, crossbow
18,742 — teeno exact; baqi files baseline exact). LOD collapse:
marksman/longshot GD exact, crossbow lod2 4,870→4,871 (+1
variance, GD se pehle wali value). Shared kul **5,999,830 B
exact**, 53 files. Harness PASS lines GD-after se
**byte-identical diff khali** (AABB/grip samet: crossbow
0.888×0.207×0.728 grip 0.36, marksman grip 0.216, longshot 0.22).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**ge-after 130 PASS, fails=0** (logs/ge-after.log, do dafa chala —
marksman/longshot iteration ke baad dobara). Fresh `--import`
clean, 0 SCRIPT ERROR (logs/ge-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (logs/ge-qa.log).
Screenshots: `screenshots/v88ew-ge-after-*.png` (204), compare
13 guns + standalone: `v88ew-ge-compare-{13 guns,standalone}.png`
(wide 1920, before asal gd-after, crossbow top + marksman/longshot
stock rows samet) — close crop dekh kar tasdeeq: fore slab patla,
limb tip patla, diamond groove naram, cheek wheels daant-daar
dial, grip rake wazeh, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ge-content-check.pck` — pack
154,369,184 B (GD 154,368,896 se +288; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
53 lines, tex_bakelite 6 lines. PCK delete, Content v15/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka dawa
nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GD) | untouched | **70% barqarar** |
| bear P-47 | 69 (GD) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (GD) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (GD) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (GD) | cheek wheels + grip rake | **66% barqarar** |
| crossbow | 63 (GD) | fore slab + limb patla | **63% barqarar** |
| marksman P-98 | 62 (GD) | diamond groove | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Crossbow fore ab asal chauraai par hai lekin pistol-grip recess
  panel ab bhi slab flap parhta hai; cam/spoke detail wahi had.
  Limb tip patla hua lekin root ab bhi mota hai (AABB cap).
- Marksman diamond groove naram hai lekin checker field ab bhi
  flat bakelite plate hai, carved diamonds nahi; handguard tube
  ab bhi smooth bara hai. Edge_frac GD se zyada hai (0.0231 vs
  0.0161) baray checker field ki wajah se.
- P-AWM cheek wheels par knob_y ki numbering arc hai ("2 4 6 8")
  — adjustment dial jaisa parhta hai lekin asal AWM wheel par
  number nahi hotay. Thumbhole ab bhi bara rectangular hai,
  stock spine/bar tube jaisay hain, stipple sirf normal map par.
- Scope rear core oval / rim line / glint / cap — FT wali hadain
  barqarar, is round mein nahi chhuay. Mag spine host-mat
  armory distance par ghulna bhi barqarar.
- Crossbow lod2 +1 collapse variance. LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

Fore slab, diamond outline, cheek gole, grip rake — chaaron shape
defect band. Agla ho to: crossbow pistol-grip panel slab, AWM
thumbhole gol kinara/stock tube, marksman handguard, baqi guns
(falcon/buzzsaw/bear/viper) mag spine host-mat usool par, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
