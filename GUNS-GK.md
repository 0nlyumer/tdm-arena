# Child GK — Guns: eject silver plate, groove tip, guard swept tube, thumbhole flush, falcon mag spine

Date: 2026-12-15. GI ke honest gaps par hamla, weakest 4 pehle:
marksman P-98 (62), crossbow (63), longshot P-AWM (66), falcon
P-SCAR (67). Scope/rim/cap/checker-carved route nahi chhuay.
No commit/release/version. Live APK v5.11.0/code61 + Content v15
barqarar (export-pack sirf /tmp check, phir delete; version.json
nahi chhua, staged 0). Updater/lobby/cloud aur character files
nahi chhuay. Heavy runs sequential, process/RAM gate ke saath
(GJ godot run ke dauran export-pack roka, slot free par chalaya).

## Root-cause measure (pehle, phir tweak)

GI-after shots par ROI scan (`tools_src/gk_measure.py`,
logs/gk-measure-before.log):
- Eject port teeno guns par safed plate: midgrey_frac marksman
  **0.505** (receiver context 0.003), longshot 0.351, falcon
  0.574. Root cause do-hissa: (1) `eject_bolt` GunBoltSilver +
  bright wear strip port/cover se proud, (2) `eject_port` solid
  GunRubber box — albedo 0.05 lekin dielectric specular floor se
  grey plate (lum ~89, sd 0). Pehle iteration mein bolt recess
  kiya to blank grey rectangle reh gaya, tab port ka asal rang
  pakra gaya.
- Marksman groove tip col maxlum **181** (centre 150) — taper
  sirf 4.5mm, tip face tez slant par roshni pakarta tha.
- Crossbow guard square U: corner dark_frac 0.627/0.657, bottom
  bar row n=337 seedhi lakeer.
- P-AWM thumbhole void light_px 121,592, fill 0.819; fillet
  38mm spine/bar 43mm se recessed = seam frame.
- Falcon mag plain grey wavy slab, spine nahi (GI agla qadam).

## Kya kiya (visible fix)

Sirf 4 guns rebuild (marksman/longshot/crossbow detail_v41,
falcon detail_v40). Baqi 9 guns + 5 attachments untouched.
Pipeline wahi: builder → `bz_postprocess.sh` → shared
externalize `--discard` → LOD regen (collapse 0.51/0.26) → LOD
postprocess → externalize `--discard` → fresh `--import` →
harness.

1. **Eject port dark recess + blued bolt (3 guns)** — port
   GunRubber → GunEyecup (metallic dark, GI usool), bolt chhota
   (marksman 44→40mm, longshot 50→46, falcon 48→44), GunBoltSilver
   → GunMetalMid textured, wear strip band (`bolt_detail`
   wear=False), groove/notch width 4.5→3.2mm flush (proud slot
   khatam), bolt port face se sirf ~0.2mm proud. Midgrey_frac
   marksman 0.505→**0.000**, longshot 0.351→**0.000**, falcon
   0.574→**0.001**; eject ROI lum_mean 93.6→23.3 / 71.3→20.0 /
   99.6→24.6, receiver context waisa hi. Funding: wear −12/gun
   barrel seg par wapas (marksman 18→21, longshot 22→25,
   falcon 20→23 verts). Tri delta 0.
2. **Marksman groove tip fade** — 4.5mm taper → 12mm ellipse
   taper, nonuniform stations (siron par ghane), kinara+depth
   dono stock satah mein fade. TipR ROI lum_sd 19.7→16.3,
   mean 51.9→51.0; tip ab blunt gol, nok gayi. Col 1220
   maxlum 178 ab bhi hai — woh groove tip nahi, band/crossbolt
   kinara hai (groove x 0.585 par khatam). Tri delta 0.
3. **Crossbow guard asal swept tube** — 3 bevel bar + 2 corner
   disc → elliptical ring loft (7mm XZ × 10mm Y, purana extent
   wahi), raked rear post rail andar se, gol konay, bottom,
   front post rail tak. Corner dark_frac 0.627→**0.356** /
   0.657→**0.315**, bottom row n 337→178 (gol kinara). Bachat
   212 tris cam seg 36→48 + dampener 15→17 + retainer pin
   13→14 par wapas. Tri delta 0, AABB/grip wahi.
4. **P-AWM thumbhole fillet flush + arc gehra** — rear fillet
   38→44mm (butt/spine flush), front 38→40mm (grip flush),
   arc 5mm void andar. Void light_px 121,592→**109,531**
   (−10%), fill 0.819→0.740 (konay bharay, void gol/chhota),
   fillet_top light_frac 0.404→0.339. Tri delta 0.
5. **Falcon mag spine host-mat** — segmented stiffener dono
   taraf body (4 seg) + ext (6 seg), GunMagSteel host-mat
   (FU longshot usool). 20 bevel-0 box = 240 tris, funding
   charging knob sphere seg 20×14→14×11 (−240 exact).

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378,
crossbow 18,742, falcon 22,582 — chaaron exact; baqi files
baseline exact). LOD tris exact siwa falcon lod1 11,512→11,511
(−1, collapse deterministic, do dafa regen par wahi). Shared
kul **5,999,830 B exact**, 53 files. AABB/grip chaaron exact
(marksman 1.113×0.196×0.099 grip 0.216, longshot grip 0.22,
crossbow 0.888×0.207×0.728 grip 0.36, falcon 0.889×0.322×0.117
grip 0.303). Harness PASS/FAIL/ARMORY lines GI se diff **none**.

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns,
standalone): **gk-after 130 PASS, fails=0** (logs/gk-after.log).
Fresh `--import` clean, 0 SCRIPT ERROR (logs/gk-import.log).
Sab 44 GLB extensionsRequired=none, embedded images=0, sab
relative shared URI maujood, **COLOR_0 nongrey=0 sab mein**
(logs/gk-qa.log). Screenshots: `screenshots/v88ew-gk-after-*.png`
(204), compare 13 guns + standalone:
`v88ew-gk-compare-{13 guns,standalone}.png` (wide 1920, before
asal gi-after, crossbow top + marksman/longshot stock rows
samet), close crops
`v88ew-gk-crop-{marksman_eject,falcon_eject,longshot_eject,
crossbow_guard,longshot_thumb,marksman_groove}-compare.png` —
dekh kar tasdeeq: eject dark recess bolt groove halka parhta
hai safed plate gayi, guard swept tube gol konay, thumbhole
void chhota seam halka, groove tip blunt, falcon mag spine
segmented, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gk-content-check.pck` — pack
154,373,648 B, log mein shared_tex entries 53 lines,
tex_bakelite 6 lines. PCK delete, Content v15/version nahi
chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka
dawa nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GI) | untouched | **70% barqarar** |
| bear P-47 | 69 (GI) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (GI) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (GI) | eject dark + mag spine | **67% barqarar** |
| longshot P-AWM | 66 (GI) | eject dark + thumbhole flush | **66% barqarar** |
| crossbow | 63 (GI) | guard swept tube | **63% barqarar** |
| marksman P-98 | 62 (GI) | eject dark + groove tip fade | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Eject bolt face ab bohat gehra hai — groove/notch close crop
  mein halka slot+plus ab bhi parhta hai, asal bolt ki gol
  satah/kinara nahi. Port recess asal depth nahi, dark plate
  hi hai (asal cutout tri budget se bahar).
- Marksman checker ab bhi dotted plate hai (GI gap barqarar);
  groove ab bhi halki capsule inlay parhti hai, asal finger
  groove jitni gehri nahi. Receiver slab/bolt knob ball bara
  hai — silhouette ka sab se bara gap ab bhi wahi.
- Crossbow guard tube hai lekin bottom curve faceted
  (octagonal-ish, 10 station); trigger blade seedha slab
  floating parhta hai. Rail numbering "2 4 6 8 10 12" body
  side par stretched parhti hai.
- P-AWM thumbhole void chhota hua lekin arc konay ab bhi
  angular hain; fillet seam halki baqi. Cheek wheel slot/tick
  baqi; stipple sirf normal map par.
- Falcon lod1 −1 tri (11,511) — LOD0 exact hai lekin LOD
  exact wala dawa is dafa nahi. Mag spine host-mat mein
  armory distance par ghulta hai.
- Scope rear core oval / rim line / glint / cap — FT wali
  hadain barqarar, is round mein nahi chhuay. Baqi guns
  (viper/bear/buzzsaw/wasp/ridge/kite) eject port ab bhi
  purani silver plate par hai — `bolt_detail` groove flush
  source mein hai lekin unke GLB rebuild nahi hue.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan
  extracted `gun_*_tex_*.png` files pack/commit scope se
  bahar rakhi hain (EL trim barqarar, dobara nahi jodi).
  Character/updater/other rounds ki files bhi working tree
  mein hain, is batch ke nahi; screenshots/reference staged
  nahi (staged 0).

## Agla qadam

Eject silver plate (weakest 3 + falcon), groove tip nok,
guard square U, thumbhole seam/void, falcon mag spine — paanch
defect band. Agla ho to: baqi guns eject port isi usool par
(viper/bear/buzzsaw pehle), marksman receiver slab/bolt knob
silhouette, crossbow trigger blade curve + guard station
ghane, AWM thumbhole arc station zyada, ya phone
touch/gyro/FPS gate — sab parent/Omer par.
