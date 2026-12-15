# Child GO — Guns: weakest-4 receiver slab, eject flat-bolt, guard/rail

Date: 2026-12-15. GM ke baad sab se kamzor 4 guns par hamla:
marksman P-98 (62), crossbow (63), longshot P-AWM (66),
falcon P-SCAR (67). Scope/rim/cap/checker-carved route nahi
chhuay. No commit/release/version. Live APK v5.11.0/code61 +
Content v15 barqarar (export-pack sirf /tmp check, phir delete;
version.json nahi chhua, staged 0). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/RAM
gate ke saath (GN/GP character children ke godot runs khatam
honay ka intezar kiya, phir Blender batches).

## Root-cause measure (pehle, phir tweak)

GM-after fitted/grip shots par ROI scan (`tools_src/go_measure.py`,
logs/go-measure-before.log): marksman receiver flat slab
(edge_frac 0.0350, dark 0.725) + silver serial strip
(lum_mean 35.8, edge 0.0625) + eject flat bolt slot+plus;
longshot receiver slab (edge 0.0370) + silver nameplate strip
(lum_mean **51.1**, midgrey 0.073 — receiver se dugna roshan)
+ knob ball 34mm; falcon upper tan slab 455×72mm box +
eject mota frame/deflector triangle fold; crossbow guard
bottom profile steps≥3px **19**, rail numbers 150×10mm decal
stretched, safety red slab, trigger blade mota. Asal root
cause: receiver/upper seedha box (bevel se sirf kinare gol,
diwaar flat), eject bolt flat plate (groove/notch se slot+plus),
recess inner GunRecessInner silver strip.

## Kya kiya (visible fix)

4 guns rebuild (falcon detail_v40; marksman/longshot/crossbow
detail_v41). Baqi 9 guns + 5 attachments untouched. Pipeline
wahi: builder → `bz_postprocess.sh` → shared externalize
`--discard` → LOD regen (collapse 0.51/0.26) → LOD postprocess
→ externalize `--discard` → fresh `--import` → harness.

1. **Receiver/upper slab → tapered loft (marksman/longshot/
   falcon)** — box ki jagah loft_x stations: beech height/width
   exact, siron par patla/gol, top/bottom exact. Silhouette
   asal receiver jaisi, flat diwaar khatam. Marksman recv
   lum_mean 32.7→27.9, dark_frac 0.725→0.807; falcon upper
   lum_sd 43.9→49.0 (gol satah par gradient).
2. **Eject flat bolt → gol bolt body recessed (3 guns)** —
   flat plate + groove/notch (slot+plus) hata kar cyl_x bolt
   port andar, curved satah. Marksman eject edge_frac
   0.0148→**0.0075**, lum_sd 8.2→7.1; longshot eject dark
   0.992→0.966 (bolt ab alag parhta hai, plate nahi); falcon
   eject open dark port + gol carrier saaf dikhta hai.
3. **Silver strips host-dark (marksman serial, longshot
   nameplate)** — recess inner/frame GunMetalDark. Marksman
   serial strip lum_mean 35.8→**14.7**, edge 0.0625→0.0166;
   longshot nameplate 51.1→**20.9**, dark_frac 0.381→0.914.
   Naam decal ab seedha receiver par parhta hai.
4. **Longshot knob 34→29mm** (AABB width extent exact wahi),
   **falcon eject cover patla** (84×32→78×26) + deflector
   triangle fold → quad prism bevel-0.
5. **Crossbow guard 14→18 station + ring 10→11**, trigger
   blade patla (11→7mm profile, 8→6mm motai), rail numbers
   decal 150×10→120×7mm, safety red lever patla. Guard bottom
   steps 19→17 (metric halka, corner dark_frac ulta gaya —
   curve fuller, honest note), trigger dark_frac 0.331→0.267
   (blade patla), railnum edge 0.0639→0.0521.

Funding har gun par seg wapas: pehla build marksman −84,
longshot −56, falcon −160, crossbow −96 tris aaya; loft/eject/
knob/cam seg barha kar exact wapas (doosra build sab exact).

## Numbers (measured)

LOD0 kul **0 tris delta** (marksman 16,128, longshot 21,378,
falcon 22,582, crossbow 18,742 — sab exact; baqi files
baseline exact). LOD tris ±1 collapse (falcon lod1 +1,
crossbow lod1 +1/lod2 −1 — GM crossbow lod1 −1 wapas exact
9,557). Shared kul **5,999,830 B exact**, 53 files. AABB/grip
harness ARMORY lines GM se diff **none** (marksman
1.113×0.196×0.099 grip 0.216, longshot 1.253×0.234×0.122,
falcon 0.889×0.322×0.117, crossbow 0.888×0.207×0.728).
Harness **go-after 130 PASS, fails=0** (logs/go-after.log,
204 shots). Fresh `--import` clean, 0 SCRIPT ERROR
(logs/go-import.log). Sab 44 GLB extensionsRequired=none,
embedded images=0, sab relative shared URI maujood,
**COLOR_0 nongrey=0 sab mein** (logs/go-qa.log).
Screenshots: `screenshots/v88ew-go-after-*.png` (204),
compare 13 guns: `v88ew-go-compare-{13 guns}.png` (wide 1920,
before asal gm-after), close crops
`v88ew-go-crop-{marksman,longshot,falcon,crossbow}-compare.png`
— dekh kar tasdeeq: receiver gol/tapered, silver strip kahin
nahi, eject gol bolt dark port andar, slot+plus khatam,
rail numbers chhotay, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/go-content-check.pck` — pack
154,391,712 B, log mein shared_tex entries 53 lines,
tex_bakelite 6 lines. PCK delete, Content v15/version nahi
chhua.

## Sakht rescore (sample, close crop dekh kar)

Silhouette badlav asal hai lekin category band wahi — +1 ka
dawa nahi, defect-fix par number nahi barhta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GM) | untouched | **70% barqarar** |
| bear P-47 | 69 (GM) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (GM) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (GM) | upper loft + gol carrier | **67% barqarar** |
| longshot P-AWM | 66 (GM) | receiver loft + nameplate dark + knob | **66% barqarar** |
| crossbow | 63 (GM) | guard station/ring + blade/railnum | **63% barqarar** |
| marksman P-98 | 62 (GM) | receiver loft + gol bolt + strip dark | **62% barqarar** |

Pilot band se oopar ka dawa nahi.

## Honest gaps

- Eject port ab bhi asal cutout nahi — gol bolt dark port
  andar hai lekin port kinara/depth asal nahi, plate-frame
  baqi hai. Baqi 10 guns par flat bolt plate ab bhi hai
  (viper/bear/etc slot+plus halka) — yehi route wahan baqi.
- Marksman checker dotted plate, groove capsule inlay,
  knob teardrop gol ball — baqi. Receiver loft se slab kam
  hua lekin scope-base slab/rear sight block baqi.
- Longshot lower receiver/magwell slab, thumbhole arc
  angular, cheek wheel slot — baqi. Falcon lower slab +
  deflector pointy flap halka baqi, tan upper ab bhi bara
  plain field hai.
- Crossbow guard bottom ab bhi faceted parhta hai close
  crop mein (18 station, ring 11); steps metric sirf 19→17.
  Rail numbers ab bhi stretched hain, sirf chhotay hue.
- LOD tris ±1 (falcon lod1, crossbow lod1/lod2) — LOD0
  exact hai lekin LOD exact wala dawa is dafa nahi.
- Scope rear core oval / rim line / glint / cap — purani
  hadain barqarar, is round mein nahi chhuay.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan
  extracted `gun_*_tex_*.png` files pack/commit scope se
  bahar rakhi hain (EL trim barqarar, dobara nahi jodi).
  Character/updater/other rounds ki files bhi working tree
  mein hain, is batch ke nahi; screenshots/reference staged
  nahi (staged 0).

## Agla qadam

Weakest-4 receiver slab + silver strip + flat-bolt slot+plus
band. Agla ho to: gol-bolt route baqi 10 guns par, marksman
checker/receiver silhouette aur gehra, crossbow guard ring
verts zyada, AWM thumbhole arc station zyada, falcon lower
loft, ya phone touch/gyro/FPS gate — sab parent/Omer par.
