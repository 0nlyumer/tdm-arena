# Child GQ — Guns: gol-bolt eject baqi 10, silver strips, GO gaps

Date: 2026-12-15. GO ke aglay qadam par hamla: gol-bolt eject
principle baqi 10 guns par (viper/bear/wasp/buzzsaw/ridge/kite/
hornet/pistol/pump/crossbow) + GO gaps se falcon lower slab,
longshot thumbhole arc, marksman knob ball, crossbow guard
ring. Scope/rim/cap/checker-carved route nahi chhuay.
No commit/release/version. Live APK v5.11.0/code61 + Content
v15 barqarar (export-pack sirf /tmp check, phir delete;
version.json nahi chhua, staged 0). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/
RAM gate ke saath (GP/GR/GS character godot runs ka intezar
kiya; aik harness service-restart se mara, dobara chalaya;
do harness 280s timeout par 119 PASS par rukay, 900s par
poora 130 PASS).

## Root-cause measure (pehle, phir tweak)

GO-after close-recv shots par ROI scan (`tools_src/gq_measure.py`,
logs/gq-measure-before.log) + builder code audit: 8 guns par
flat bolt plate + `bolt_detail` groove/notch = slot+plus
(viper eject lum_sd 6.7 edge 0.0020 lekin crop mein plus saaf,
buzzsaw edge 0.0198); ridge gol bolt par slot+plus proud
floating + bolt GunEyecup kaala (port se alag nahi parhta);
pistol barrel GunSteelBright silver strip (midgrey 0.096) +
nameplate silver strip lum_mean 41.9; viper nameplate strip
38.9, bear serial strip 45.1 — recess inner GunRecessInner
silver plate root cause (GO usool baqi guns par baqi tha).
Falcon lower 215×62mm box slab, longshot thumbhole fillet
sirf 3 arc point (angular), marksman knob gol ball,
crossbow guard ring 11 verts (steps 17).

## Kya kiya (visible fix)

13 guns rebuild (viper/bear/wasp/falcon detail_v40; marksman/
longshot/buzzsaw/ridge/kite/hornet/pistol/pump/crossbow
detail_v41). Pipeline wahi: builder → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen (collapse
0.51/0.26) → LOD postprocess → externalize `--discard` →
fresh `--import` → harness.

1. **Flat bolt slot+plus → gol bolt recessed (8 guns)** —
   viper/bear/wasp/buzzsaw/kite/hornet/pump flat plate +
   groove/notch hata kar cyl_x bolt body port andar, curved
   satah, extractor nok baqi (viper/bear/buzzsaw). Ridge
   slot+plus hata, bolt GunEyecup → GunMetalMid blued
   (AABB width extent exact wahi rakha). Viper eject lum_sd
   6.7→4.9, buzzsaw edge 0.0198→0.0169, bear edge
   0.0131→0.0095; crop mein slot+plus kahin nahi, gol bolt
   dark port andar. Pump bolt_slide flat slab bhi gol body.
2. **Silver strips host-dark (6 guns)** — viper nameplate,
   bear serial, wasp channel, kite receiver, pump serial,
   pistol nameplate recess inner/frame GunMetalDark;
   hornet eject recess inner bhi host-dark. Viper strip
   lum_mean 38.9→**23.7**, bear 45.1→**27.6**, pistol
   41.9→**23.6**; wasp recvband 29.1→24.6 dark 0.758→0.838,
   kite 56.3→50.5, pump 65.9→59.1. Naam decal ab seedha
   receiver par parhta hai.
3. **Pistol barrel silver → blued** — GunSteelBright →
   GunMetalMid (ROI midgrey 0.096 wahi raha, sheen baqi —
   honest note, strip ka rang gaya lekin chamak nahi).
4. **Falcon lower slab → tapered loft** — box ki jagah
   loft_x, beech height/width exact, siron patlay/gol.
   Lower edge_frac 0.0706→0.0761, midgrey 0.556→0.514.
5. **Longshot thumbhole arc 3→5 point** — chaaro fillet
   oct profile, extent wahi; funding barrel seg 25→17.
   ROI metric wahi (arc chhota hai, crop mein gol).
6. **Marksman knob ball → lamba teardrop** — scale
   1.15/0.80/1.20 → 1.32/0.80/1.02, AABB exact wahi.
7. **Crossbow guard ring 11→13 verts** — funding cam seg
   42→33. Steps metric 17→19 ulta gaya (cornerBR edge
   0.1013→0.1331) — ring gol hua lekin bottom profile
   metric behtar nahi, honest note.

Funding har gun par seg wapas: pehla build viper +36,
bear +4, wasp −8, falcon +20, buzzsaw +4, kite/hornet −8,
pump −64 tris aaya; bolt/barrel/knob/cam seg adjust kar ke
doosra build sab exact.

## Numbers (measured)

LOD0 kul **0 tris delta** (13/13 exact: viper 26,974, bear
18,314, wasp 20,200, falcon 22,582, marksman 16,128,
longshot 21,378, buzzsaw 24,820, ridge 17,488, kite 17,204,
hornet 18,118, pistol 10,880, pump 10,110, crossbow 18,742).
LOD tris ±1 collapse (falcon lod1 −1, kite lod1 +1, pump
lod1 −1, crossbow lod1 −1/lod2 +1 — baqi exact). Shared kul
**5,999,830 B exact**, 53 files. AABB/grip harness ARMORY
lines GO se diff **none** (ridge width 0.120 exact wapas —
pehle 0.117 gir gayi thi, bolt extent restore kiya).
Harness **gq-after 130 PASS, fails=0** (logs/gq-after.log,
204 shots). Fresh `--import` clean, 0 SCRIPT ERROR
(logs/gq-import.log). Sab 44 GLB extensionsRequired=none,
embedded images=0, sab relative shared URI maujood,
**COLOR_0 nongrey=0 sab mein** (logs/gq-qa.log).
Screenshots: `screenshots/v88ew-gq-after-*.png` (204),
compare 13 guns wide 1920: `v88ew-gq-compare-{13 guns}.png`
(before asal go-after recv+armory, after gq-after),
montage `v88ew-gq-montage-recv.png` — dekh kar tasdeeq:
slot+plus kahin nahi, silver strip kahin nahi, gol bolt
dark port andar, falcon lower tapered, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gq-content-check.pck` —
pack 154,378,992 B, log mein shared_tex entries 53 lines,
tex_bakelite 6 lines. PCK delete, Content v15/version nahi
chhua.

## Sakht rescore (sample, close crop dekh kar)

Category band wahi — +1 ka dawa nahi, defect-fix par number
nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GO) | gol carrier + nameplate dark | **70% barqarar** |
| bear P-47 | 69 (GO) | gol carrier + serial dark | **69% barqarar** |
| buzzsaw P-249 | 68 (GO) | gol bolt slot+plus khatam | **68% barqarar** |
| falcon P-SCAR | 67 (GO) | lower loft | **67% barqarar** |
| longshot P-AWM | 66 (GO) | thumbhole arc 5pt | **66% barqarar** |
| crossbow | 63 (GO) | guard ring 13 (metric ulta) | **63% barqarar** |
| marksman P-98 | 62 (GO) | knob teardrop lamba | **62% barqarar** |

Wasp/ridge/kite/hornet/pistol/pump isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Eject port ab bhi asal cutout nahi — 13/13 guns gol bolt
  dark port andar hai lekin port kinara/depth asal nahi,
  plate-frame baqi hai. Kuch bolt bohat gehre hain (hornet
  bolt port mein taqreeban ghayb, sirf dark rectangle).
- Pistol barrel sheen baqi (midgrey 0.096 wahi), slide rail
  flat slab baqi. Wasp/kite/pump strip dark hue lekin
  receiver slab silhouette baqi.
- Marksman checker dotted plate, groove capsule inlay,
  scope-base slab/rear sight block — baqi. Knob teardrop
  hua lekin ab bhi gol parhta hai.
- Longshot lower receiver/magwell slab, cheek wheel slot
  baqi; thumbhole arc metric se sabit nahi hua. Falcon tan
  upper ab bhi bara plain field, deflector pointy flap halka.
- Crossbow guard bottom ab bhi faceted (18 station, ring
  13); steps 17→19 ulta. Rail numbers stretched baqi.
- LOD tris ±1 (falcon/kite/pump/crossbow) — LOD0 exact hai
  lekin LOD exact wala dawa is dafa nahi.
- Scope rear core oval / rim line / glint / cap — purani
  hadain barqarar, is round mein nahi chhuay.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan
  extracted `gun_*_tex_*.png` files pack/commit scope se
  bahar rakhi hain (EL trim barqarar, dobara nahi jodi).
  Character/updater/other rounds ki files bhi working tree
  mein hain, is batch ke nahi; screenshots/reference staged
  nahi (staged 0).

## Agla qadam

Gol-bolt eject + silver strip category-wide band (13/13),
falcon lower loft, thumbhole arc, knob teardrop. Agla ho
to: eject port asal depth/cutout kisi aik gun par tri
budget bana kar, marksman checker/receiver silhouette aur
gehra, crossbow guard station/ring aur zyada, pistol slide
loft, ya phone touch/gyro/FPS gate — sab parent/Omer par.
