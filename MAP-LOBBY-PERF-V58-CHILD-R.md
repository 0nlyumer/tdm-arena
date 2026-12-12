# MAP / LOBBY / PERF polish — Child R (12 Dec 2026)

Scope: v5.7 map reference placement UNCHANGED (no element moved/resized),
lobby bg options NOT integrated/locked (selection pending), character (P)
and guns (Q) files untouched. No commit, no version bump.
Screenshots: `screenshots/v58r-{before,after,after2}-{overview,topdown,
spawn,warehouse,slides,pergola-logs}.png`, `v58r-after2-lobby.png`
(harness `scenes/dev_v58r_lobby.tscn`), perf shots `v57-v58r-*.png`.

## Map visual realism (materials/light only, placement exact)

- Ground slab tint 1.38 -> 1.16 (was blown near-white, texture washed);
  slab joints 0.07 -> 0.10 m wide + darker (were invisible at play
  distance); grass apron cooler green (was brown-olive).
- Sky: panorama energy 1.05 -> 0.98, fog_sky_affect 0.25 -> 0.12,
  fog_sun_scatter 0.5 -> 0.35 (horizon white-out kam).
- Warehouse: wall tint neutralised (yellow-green interior wash khatam),
  roof cooler grey, interior floor warm tint (blue sky ambient counter),
  ceiling darker.
- Containers: rib contrast darkened 0.16 -> 0.22.
- Slides/ramps: plate darker steel, grip strips raised +0.06 -> +0.10
  (half-buried thay) aur paint muted (toy yellow nahi), side cheek
  steps 5 -> 9 (sawtooth kam; merged, extra draws nahi).
- Spawn canopies: blue-grey roof, steel posts/beam/braces (wood brown
  khatam). Crane weathered (beam pixel 255,234,174 -> 226,199,160).
  Pergola/log wood less orange.
- Spawn/slides/warehouse/overview verified in after2 screenshots;
  route test 111/111, collision 33/33 (placement/collision untouched).

## Lobby current backdrop (option lock nahi kiya)

- **BUGFIX:** crane + far container stacks + painted ring + puddle +
  light poles ka code unused `_mute_prop()` ke andar phansa tha
  (lobby.gd mein kabhi call nahi hota) — backdrop se silently gayab
  thay. `_build_lobby_backdrop()` mein restore kar diye; same current
  backdrop, koi naya bg option nahi.
- Sky gradient deeper zenith, ground blue-grey tint (sandy read khatam;
  pixel 178,154,128 -> 129,115,99), backdrop fog 11-58 -> 14-70 m
  (containers half-fogged thay), saturation 0.85 -> 0.90, backdrop
  texture pitch /2.2 -> /1.6 (corrugation/brick oversized thay).
- Lobby frame draws 596 (character + UI samet; restored poles ~+6).

## Perf (dev_v57_perf harness, 854x480, 8-bot frozen)

Census: Label3D 68 (v5.7 doc: 133 — map declutter + container
type/gross labels combined 2 -> 1, **-20 Label3D**), MeshInstance3D
1795, surfaces 2383, shadow_casters 74.

| tier | overview | lane | interior | spawn | texMB |
|---|---|---|---|---|---|
| Smooth | 353 | 288 | 332 | 291 | 194.5 |
| Balanced | 486 | 363 | 444 | 368 | 198.7 |
| HD | 500 | 394 | 503 | 398 | 203.5 |
| HDR | 651 | 522 | 603 | 524 | 205.5 |
| Ultra HD | 653 | (timeout) | | | 205.5 |

Draws v5.7-after se kam har view mein (Balanced lane 402 -> 363,
spawn 394 -> 368, overview 523 -> 486; bot pose noise ±, label
combine asal -20 hai). **texMB v5.7 ke 146.1 (Balanced) se barh kar
198.7 hai** — ye meri changes se nahi, parallel character assets
(char5 2048 pants/tank waghera resident) se hai. Yehi sab se bara
VRAM lever hai, neeche measure.

## Character ETC2 option — MEASURE ONLY (P territory, apply nahi kiya)

64 character textures (vit_*/mh_*/char_*/hair_*) mode 0/1 hain:
VRAM mein uncompressed RGBA8. Sab ETC2 karne par:

- VRAM (sab resident hon to): **176.0 -> 27.4 MB (-148.7)**;
  sirf 1024+ wali 19 textures: 121.6 -> 17.5 MB.
- APK: 15.67 -> 27.38 MB (**+11.7 MB**) — ETC2 disk par bara hai.
- Sab se bare: vit_pants5 + vit_tank5 (2048, no mip) har ek
  16.78 MB VRAM -> 2.80 ETC2; mh_skin1-4 + vit_face6-9 +
  vit_hair_shell6-9 (1024) har ek 5.59 -> 0.70 MB.
- Quality risk: face/hair-shell par ETC2 block artefacts close-up
  lobby mein dikh sakte hain — P/Omer ka faisla. Darmiyani rasta:
  sirf pants/tank/skin/clothing ETC2, face/hair lossless rakho
  (VRAM ka ~60% win, face quality safe).
- Note: desktop texMB ETC2 ko bhi gin-ta hai; phone par asal bachat
  upar wali hai. Resident subset match ke characters par depend karta
  hai, is liye 176 MB upper bound hai.

## APK size (110.0 MB v5.7; export verify /tmp/v58r-check.apk)

Breakdown v5.7: imported 84.1 MB (ctex 51.4 / scn 31.6 / audio 1.2),
native lib 21.9, dex 2.1, scripts 0.9. sky_hdri/pbr2k excluded
confirm (0 entries). Export ab 117.7 MB hai — growth parallel P/Q
assets se hai (vit_tank5 +2.47 MB sab se bara), meri changes se nahi.

Safe trim applied:
- splash size_limit 1280: -39 KB; map_preview mipmaps off: -41 KB.
- fx_smoke/fx_flash/fx_soft ETC2: VRAM -0.6 MB, APK +139 KB
  (particle bandwidth win; decal ao/rust/scorch ETC2 try karke
  revert kiya — APK cost VRAM win se zyada tha).
- Net mera APK delta ≈ +59 KB, VRAM -0.6 MB, draws -20 labels.

Options measured, NOT taken (coordinator/Omer faisla):
- PBR roughness maps drop (14 x 512 ETC2): APK -2.4 MB, VRAM -2.4 MB,
  roughness variation jayegi.
- sky_panorama cap 1024: APK/VRAM -1.05 MB, sky softer.
- PBR albedo cap 512 (14 sets): APK/VRAM -7.3 MB, close-up texture
  detail aadhi — realism ke khilaf, recommend nahi.
- Character ETC2: upar, VRAM -148.7 upper bound, APK +11.7 MB.

## QA

- Import clean (0 script errors), map/lobby/env parse OK.
- Sim `--sim --target=3`: FINAL 3-2, saari lanes dono teams sampled.
- Route 111/111, collision 33/33. Export-debug Android OK,
  fx etc2.ctex present confirm.
- Honest gaps: phone par kuch verify nahi (touch/gyro/FPS, ETC2
  asal VRAM); Ultra perf ke 3 views harness timeout se reh gaye;
  lobby before-shot qa-lobby.png (purana) hai, same-session before
  nahi liya; crane ab bhi haze mein pale hai (flat material).
