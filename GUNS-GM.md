# Child GM — Guns: baqi eject silver plate (8 guns), crossbow trigger/guard, marksman knob/receiver

Date: 2026-12-15. GK ke aglay qadam par hamla: viper/bear/buzzsaw
eject + har doosri silver-plate eject jo measure hui (wasp/ridge/
kite/hornet/pump), phir GK gaps se crossbow trigger blade slab +
guard faceted bottom, marksman receiver slab/bolt knob ball.
Scope/rim/cap/checker-carved route nahi chhuay.
No commit/release/version. Live APK v5.11.0/code61 + Content v15
barqarar (export-pack sirf /tmp check, phir delete; version.json
nahi chhua, staged 0). Updater/lobby/cloud aur character files
nahi chhuay. Heavy runs sequential, process/RAM gate ke saath
(GL character child ke saath slot share; aik harness run service
restart se mara, dobara chalaya).

## Root-cause measure (pehle, phir tweak)

GK-after close-recv shots par ROI scan (`tools_src/gm_measure.py`,
logs/gm-measure-before.log): eject plate midgrey_frac bear
**0.373**, buzzsaw 0.271, wasp 0.339, ridge 0.241, kite 0.320,
hornet 0.322, pump 0.361 (receiver context 0.000–0.042). Viper
plate midgrey 0.000 lekin lum_mean 46.8 vs receiver 20.9 — asal
root cause do-hissa nikla: (1) viper eject port far +Y side par
tha, visible −Y side par 125mm recess inner (GunRecessInner,
dielectric specular floor) grey slot plate parhta tha; (2) baqi
7 par GK wala hi pattern: GunBoltSilver/SteelBright bolt +
bright wear strip proud, GunRubber port grey plate. Ridge bolt
cylinder tha (r9.5mm, face port se 8.5mm proud), kite carrier
loft + pump bolt_slide bhi SteelBright slab thay.

## Kya kiya (visible fix)

10 guns rebuild (viper/bear/wasp detail_v40; buzzsaw/ridge/kite/
hornet/pump/crossbow/marksman detail_v41). Falcon/longshot/
pistol/twin + 5 attachments untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ fresh `--import` → harness.

1. **Eject dark recess + blued bolt (8 guns)** — port GunRubber
   → GunEyecup, bolt chhota (4mm kam lambai, 2–3mm kam unchai),
   GunBoltSilver → GunMetalMid textured, wear strip band
   (`bolt_detail` wear=False), bolt port face se ~0.2mm proud.
   Midgrey_frac bear 0.373→**0.000**, buzzsaw 0.271→**0.000**,
   wasp 0.339→**0.000**, kite 0.320→**0.000**, hornet
   0.322→**0.000**, pump 0.361→**0.000**; eject lum_mean
   78.7→24.2 / 86.4→21.6 / 87.3→22.5 / 90.8→23.8 / 93.7→23.7 /
   81.9→20.0. Funding: wear −12/gun barrel/comp seg par wapas
   (verts +3 har gun). Tri delta 0.
2. **Viper eject visible side + recess inner dark** — port/bolt
   +Y se −Y visible side par, upper recess inner GunRecessInner
   → GunEyecup. Eject ROI lum_mean 46.8→**20.4** (receiver
   20.9 ke barabar), dark_frac 0.460→1.000. Pehli iteration mein
   sirf far-side bolt badla tha, measure bilkul waisa raha —
   tab asal visible plate pakri gayi.
3. **Ridge bolt body patla + eyecup, kite carrier/pump slide
   blued** — ridge bolt cyl r9.5→8.0mm GunSteelBright →
   GunEyecup (GunMetalMid par cylinder sheen midgrey 0.147 reh
   gaya tha, eyecup par **0.099**, ROI mein receiver sheen bhi
   hai), kite bolt_carrier loft + pump bolt_slide SteelBright
   → GunMetalMid, bear carrier_rail bhi GunMetalMid. Ridge
   eject lum 56.4→36.3. AABB width pehle 0.120→0.115 gir gayi
   thi (bolt face hi extent tha), bolt/detail bahar la kar
   0.120 exact wapas.
4. **Crossbow trigger curved blade + guard station ghane** —
   seedha slab box → curved prism profile (nok peeche, housing
   se juda), guard path 10→14 station konon par ghane, extent
   wahi. Trigger ROI dark_frac 0.283→0.331 (blade asal shape
   mein parhta hai), guard corner dark_frac 0.356→0.378 /
   0.315→0.359 (curve fuller hai, metric ulta gaya — faceting
   kam hui lekin corner bhar gaya, honest note). Funding:
   guard +80, trigger prism −32, cam+groove verts 48→45 (−48).
5. **Marksman bolt knob chhota + receiver kinare gol** — knob
   ball 29mm → 23mm teardrop (scale 1.15/0.80/1.20, AABB y/z
   extent exact wahi), receiver box bevel 2.5→6mm. Funding:
   bevel +80, knob sphere seg 14×10→12×9 (−60), disc_hole
   verts 10→5 (−20). Pehle hood torus seg se fund kiya tha,
   AABB height 0.196→0.195 gir gayi (hood top hi height extent
   tha) — hood 18 seg wapas, funding knob/disc par shift.

## Numbers (measured)

LOD0 kul **0 tris delta** (viper 26,974, bear 18,314, wasp
20,200, buzzsaw 24,820, ridge 17,488, kite 17,204, hornet
18,118, pump 10,110, crossbow 18,742, marksman 16,128 — sab
exact; baqi files baseline exact). LOD tris exact siwa crossbow
lod1 9,557→9,556 (−1, collapse deterministic). Shared kul
**5,999,830 B exact**, 53 files. AABB/grip harness PASS/ARMORY
lines GK se diff **none** (marksman 1.113×0.196×0.099 grip
0.216, ridge width 0.120 exact wapas). Harness **gm-after 130
PASS, fails=0** (logs/gm-after.log). Fresh `--import` clean, 0
SCRIPT ERROR (logs/gm-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (logs/gm-qa.log).
Screenshots: `screenshots/v88ew-gm-after-*.png` (204), compare
13 guns + standalone: `v88ew-gm-compare-{13 guns,standalone}.png`
(wide 1920, before asal gk-after), close crops
`v88ew-gm-crop-{viper,bear,buzzsaw,wasp,ridge,kite,hornet,pump,
crossbow,marksman}-compare.png` — dekh kar tasdeeq: aatho eject
dark recess, safed plate kahin nahi, viper port ab visible side
par, trigger curved blade, guard bottom smoother, knob chhota,
rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gm-content-check.pck` — pack
154,390,528 B, log mein shared_tex entries 53 lines,
tex_bakelite 6 lines. PCK delete, Content v15/version nahi
chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka
dawa nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GK) | eject visible-side dark recess | **70% barqarar** |
| bear P-47 | 69 (GK) | eject dark recess | **69% barqarar** |
| buzzsaw P-249 | 68 (GK) | eject dark recess | **68% barqarar** |
| falcon P-SCAR | 67 (GK) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (GK) | untouched | **66% barqarar** |
| crossbow | 63 (GK) | trigger curve + guard station | **63% barqarar** |
| marksman P-98 | 62 (GK) | knob chhota + receiver bevel | **62% barqarar** |

Wasp/ridge/kite/hornet/pump/pistol isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Eject bolt face ab bohat gehra hai — groove/notch slot+plus
  halka ab bhi parhta hai (viper crop mein saaf), asal bolt ki
  gol satah/kinara nahi. Port recess asal depth nahi, dark
  plate hi hai (asal cutout tri budget se bahar). Ab koi gun
  silver-plate eject par nahi raha — lekin dark plate ka
  masla category-wide baqi hai.
- Ridge eject ROI midgrey 0.099 baqi hai — bolt eyecup ho gaya
  lekin receiver cylinder sheen ROI mein hai; port alag se
  parhta hai phir bhi bolt/port farq kam hai.
- Crossbow guard bottom ab bhi faceted parhta hai close crop
  mein (14 station, ring 10 verts); corner dark_frac metric
  ulta gaya. Trigger blade curved hai lekin mota slab-ish
  profile hai, asal patla blade nahi. Rail numbering stretched
  baqi.
- Marksman checker dotted plate, groove capsule inlay, receiver
  slab — bevel se kinare gol hue lekin slab silhouette baqi;
  knob chhota hua lekin teardrop ab bhi gol ball parhta hai.
- Crossbow lod1 −1 tri (9,556) — LOD0 exact hai lekin LOD
  exact wala dawa is dafa nahi.
- Scope rear core oval / rim line / glint / cap, AWM thumbhole
  arc angular, cheek wheel slot — purani hadain barqarar, is
  round mein nahi chhuay.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan
  extracted `gun_*_tex_*.png` files pack/commit scope se
  bahar rakhi hain (EL trim barqarar, dobara nahi jodi).
  Character/updater/other rounds ki files bhi working tree
  mein hain, is batch ke nahi; screenshots/reference staged
  nahi (staged 0).

## Agla qadam

Silver-plate eject category-wide band (13/13 guns dark recess),
trigger slab, guard faceting halki, knob ball — chaar defect
band. Agla ho to: eject port asal depth/cutout kisi aik gun par
tri budget bana kar, marksman checker/receiver silhouette,
crossbow guard ring verts zyada, AWM thumbhole arc station
zyada, ya phone touch/gyro/FPS gate — sab parent/Omer par.
