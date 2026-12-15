# Child GW — Guns: asal open eject port (bolt occlusion root cause)

Date: 2026-12-15. GQ gaps par hamla: eject asal cutout nahi,
hornet bolt ghayb, pistol slide slab/barrel sheen, marksman
checker/scope-base, crossbow guard faceting. No commit/release/
version/staging (staged 0). Live APK v5.11.0/code61 + Content
v15 barqarar (export-pack sirf /tmp check, phir delete).
Updater/lobby/characters nahi chhuay. Heavy runs sequential,
process/RAM gate ke saath (available RAM 535–1,421MB range mein
raha, character GV ke saath sequential chala, koi parallel heavy
run nahi).

## Root-cause measure (pehle, phir tweak)

Builder code audit + ROI (`tools_src/gw_measure.py`,
logs/gw-measure-before.log): **eject_port solid plate bolt ke
SAAMNE thi** — har gun par bolt ka outer face plate ke outer
face se peeche ya barabar (hornet bolt outer −31.5mm = plate
outer −31.5mm), aur recess_panel ki inner plate bhi bolt ko
dhakti thi. Isi liye gol bolt GQ mein bana lekin nazar hi nahi
aata tha: hornet eject ROI edge_frac **0.0000**, lum_sd 8.6,
dark_frac 0.887 — pure black rectangle. Wasp eject dark 0.805.
Yahi asal wajah thi ke "eject cutout nahi, frame baqi hai".

## Kya kiya (visible fix)

13 guns rebuild (viper/bear/wasp/falcon detail_v40; marksman/
longshot/buzzsaw/ridge/kite/hornet/pistol/pump/crossbow
detail_v41). Pipeline wahi: builder → `bz_postprocess.sh` →
shared externalize `--discard` → LOD regen → LOD postprocess →
externalize `--discard` → fresh `--import` → harness.

1. **Asal open eject port (11 guns)** — naya `eject_open()`:
   solid plate khatam, back plate bolt ke peeche 7mm andar,
   chaar lips kinaron par, darmiyan khula. Eject recess panels
   par `open_port=True` (inner plate + ribs nahi, stepped frame
   baqi). Gol bolt ab depth ke saath port andar nazar aata hai.
   Hornet eject edge 0.0000→**0.0309**, lum_mean 24.4→38.3,
   dark 0.887→**0.433**; recvband dark 0.194→0.125, edge
   0.0117→0.0151. Wasp recvband dark 0.838→0.822, falcon
   0.127→0.111, buzzsaw 0.921→0.911, kite edge 0.0325→0.0336,
   viper edge 0.0325→0.0353. Compare tasveeron mein bolt saaf
   port andar hai (hornet/falcon/wasp/pump/buzzsaw sab se saaf).
2. **Pistol slide rail slab → tapered loft** (dono rail, extent
   exact) + barrel/muzzle GunMetalMid → GunMetalDark. Honest:
   barrel ROI midgrey 0.096→0.152 ulta gaya (loft slide ki
   chamak ROI mein aayi), sheen baqi hai.
3. **Marksman checker dotted plate khatam** — diamond inner
   bakelite checker → GunWalnutDark, carved strips baqi.
   Checker ROI edge 0.0189→0.0231, dark 0.882→0.867. Scope-base
   slab → tapered loft (seg 6 funding).
4. **Crossbow guard 18→20 station + ring 13→15** — bottom
   steps 19→**17**, cornerBR edge 0.1331→0.1277. Funding cam
   33→24, groove 42→35, bolt 14→13.

Funding: pehla build delta viper +16, bear/wasp/falcon/
longshot/buzzsaw/ridge/hornet/pump −20, marksman +44, kite +4,
pistol −56, crossbow +132. Bolt/barrel/cam seg adjust kar ke
doosra build sab exact.

## Numbers (measured)

LOD0 kul **0 tris delta** (13/13 exact, GQ wali hi counts).
LOD tris ±1 collapse (longshot lod2 −1, kite lod1 −1, pump
lod1 +1 — baqi exact). Shared kul **5,999,830 B exact**, 53
files. AABB/grip harness ARMORY lines GQ se diff **none**.
Harness **gw-after 130 PASS, fails=0** (logs/gw-after.log,
204 shots). Fresh `--import` clean, 0 SCRIPT ERROR
(logs/gw-import.log). Sab 44 GLB extensionsRequired=none,
embedded images=0, sab relative shared URI maujood,
**COLOR_0 nongrey=0 sab mein** (logs/gw-qa.log).
Screenshots: `screenshots/v88ew-gw-after-*.png` (204),
compare 13 guns wide 1920: `v88ew-gw-compare-{13 guns}.png`
(before asal gq-after, after gw-after), montage
`v88ew-gw-montage-recv.png` (2560 wide) — dekh kar tasdeeq:
eject port khula, gol bolt andar, black rectangle khatam,
rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gw-content-check.pck` —
pack 154,376,512 B, log mein shared_tex entries 53 lines,
tex_bakelite 6 lines. PCK delete, Content v15/version nahi
chhua (version.json 5.11.0/code61/content 15 waisa hi).

## Sakht rescore (sample, close crop dekh kar)

Category band wahi — defect-fix par +1 ka dawa nahi.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GQ) | open eject | **70% barqarar** |
| bear P-47 | 69 (GQ) | open eject | **69% barqarar** |
| buzzsaw P-249 | 68 (GQ) | open eject | **68% barqarar** |
| falcon P-SCAR | 67 (GQ) | open eject | **67% barqarar** |
| longshot P-AWM | 66 (GQ) | open eject | **66% barqarar** |
| crossbow | 63 (GQ) | guard 20 station/ring 15 | **63% barqarar** |
| marksman P-98 | 62 (GQ) | checker/scope-base/open eject | **62% barqarar** |

Wasp/ridge/kite/hornet/pistol/pump isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Eject port ab khula hai lekin receiver body solid hai —
  bolt receiver satah se bahar nikla hua hissa hi nazar aata
  hai, asal machined cutout/depth ab bhi nahi. Viper/bear/
  kite bolt chhota/halka parhta hai, kite grey strip baqi.
- Pistol barrel/slide sheen baqi (midgrey metric ulta gaya),
  slide loft hua lekin chamak wahi.
- Marksman checker ab plain walnut patch parhta hai — dotted
  khatam lekin asal checkering bhi nahi; scope-base metric
  wahi (ROI scope se bhara hai). Knob ab bhi gol.
- Crossbow guard steps 17 baqi, faceting poori khatam nahi.
  Rail numbers stretched baqi.
- LOD tris ±1 (longshot/kite/pump) — LOD0 exact hai lekin
  LOD exact wala dawa is dafa nahi.
- Scope rear core oval / rim line / glint / cap — purani
  hadain barqarar, is round mein nahi chhuay.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Character/
  updater/other rounds ki files bhi working tree mein hain,
  is batch ke nahi; screenshots/reference staged nahi
  (staged 0).

## Agla qadam

Eject occlusion root cause khatam — 11/11 open port. Agla ho
to: receiver asal cutout kisi aik gun par tri budget bana kar,
pistol sheen material roughness, marksman asal checkering
grid, crossbow guard aur station, ya phone touch/gyro/FPS
gate — sab parent/Omer par.
