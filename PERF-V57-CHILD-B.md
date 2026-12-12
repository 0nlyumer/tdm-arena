# TDM Arena v5.7 child B — performance audit (phone tiers)

Harness: `scenes/dev_v57_perf.tscn` (854x480 xvfb, 8-bot match frozen,
4 views: overview/lane/interior/spawn). Draws/prims are
resolution-independent; bot poses differ slightly run to run (prims ±~5%).
Character files untouched (parallel child).

## Measured BEFORE (draws / prims / objects)

| tier | overview | lane | interior | spawn | texMB | vidMB |
|---|---|---|---|---|---|---|
| Smooth | 373 / 274k / 601 | 350 / 161k / 578 | 376 / 214k / 604 | 344 / 165k / 572 | 152.7 | 248.2 |
| Balanced | 504 / 437k / 732 | 431 / 263k / 659 | 493 / 346k / 721 | 425 / 267k / 653 | 156.9 | 252.4 |
| HD | 530 / 497k / 758 | 500 / 332k / 728 | 560 / 411k / 788 | 458 / 321k / 686 | 161.7 | 257.3 |
| HDR | 689 / 724k / 917 | 644 / 524k / 872 | 674 / 593k / 902 | 589 / 479k / 817 | 163.7 | 259.3 |
| Ultra HD | 776 / 818k / 1004 | 650 / 534k / 878 | 701 / 626k / 929 | 604 / 513k / 832 | 163.7 | 259.3 |

bufMB 95.5 constant (all character/gun LOD vertex buffers resident).
Census: MeshInstance3D=1810, surfaces=2396, Label3D=133,
CPUParticles3D=72, MultiMeshInstance3D=22, shadow_casters=78.
Map itself is only 48 merged surfaces — draw calls are dominated by
8 players (gear/gun/LOD surfaces ×2 for shadow pass), 133 Label3D,
HUD canvas items and FX pools, not the map.

## CRITICAL APK FINDING (fixed)

`export_presets.cfg` exclude_filter contained `assets/Textures/*`.
Godot export filters match case-insensitively, so the whole
`assets/textures/` folder was excluded from the APK. Verified in
`builds/TDM-Arena.apk` (v5.6, 86.0 MB): **zero** `assets/textures/`
entries, no sky_panorama/crate_face/fx_soft/character face textures.
On phone the game has been running with procedural-sky fallback and
null loose textures. Fixed to `assets/Textures/colormap.png` (the
stray file that entry presumably meant) + excluded unused
`assets/textures/poster.png`.
Consequence: next APK grows by the textures folder (~19 MB ETC2 ctex
for 86 textures) and phone VRAM rises to the desktop-measured level
(texMB ~143-150 after the compression wins below) — but visuals
become the intended ones. Coordinator should expect the size jump.

## APK size breakdown (v5.6, 86.0 MB, compressed)

- `assets/.godot/imported` 60.3 MB — `.scn` meshes 31.8 MB (116 files;
  soldier_realistic+LOD1+LOD2 = 9.4 MB, 5 vitruvian chars full+LOD1+LOD2
  ≈ 17 MB), `.ctex` 27.2 MB (280; 17×1024² ETC2 albedo = 11.9 MB,
  73×512² = 12.8 MB), audio samples ~1.4 MB
- native lib 21.9 MB (libgodot_android.so 20.1 + libc++ 1.7)
- classes.dex 1.9 MB, scripts ~0.7 MB, rest ~1 MB
Top single lever (not taken, character territory): character LOD
duplication. Parallel child also added `assets/pbr2k/` (72 MB source)
and `assets/sky_hdri/` — if those ship at 2K without size_limit,
APK +~40 MB and texMB +~60 MB; cap imports at 1024/ETC2.

## Implemented safe wins

1. **Texture VRAM compression** (import mode 0/1 → 2 ETC2):
   sky_panorama (11.18→1.40 MB VRAM), container_door, foliage_pine,
   foliage_round, cloud, chainlink, crack, hazard, window, cone.
   Total 16.86→2.73 MB VRAM (**−14.1 MB**) + sampling bandwidth.
   Foliage/crack also gained mipmaps (were off: distant shimmer).
   Tradeoff: ETC2 ctex is larger on disk than lossy webp
   (sky 46 KB→1.40 MB in APK; total ≈ +2 MB APK for −14 MB VRAM).
2. **Shadow**: HD distance 80→64 m, HDR 100→80, Ultra atlas
   8192→4096 + distance 120→90 (arena is 72 m; far casters were
   redrawn into 4 cascades for unreadable shadows). Balanced
   (phone default) unchanged: 2048 atlas / 45 m orthogonal.
3. **Label3D cull**: map labels 36/24 m → 32/19 m (0.2–0.34 m fleet
   text unreadable past ~19 m; 133 labels).
4. **Ambient dust**: amount_ratio Smooth 0 / Balanced 0.55 / HD 0.8 /
   HDR+ 1.0 (260 alpha-0.16 GPU quads).
5. **FX**: casing visibility_range_end 18 m, bullet-hole 35→28 m,
   CPU particle counts ×0.65 on Smooth/Balanced.

## Not taken (visual-loss or other child's territory)

- Character surface count per player (biggest draw source) — parallel.
- Character texture imports mode 0/1 (vit_face/hair_shell 1024²
  lossless = 5.59 MB VRAM each ×8; mh_skin1-4 lossy 5.59 MB each):
  ETC2 would save ~35 MB VRAM but face/hair quality is the parallel
  child's call. **Recommend coordinator route this.**
- MSAA8 Ultra → MSAA4, cloud billboard overdraw (30 huge alpha quads),
  Balanced render scale 0.85 — all visible tradeoffs, left alone.
- Occlusion culling: Compatibility renderer + merged map = low gain,
  regression risk, skipped.

## AFTER (draws; prims pose-noisy, texMB exact)

| tier | overview | lane | interior | spawn | texMB |
|---|---|---|---|---|---|
| Smooth | 376 | 321 | 375 | 313 | 141.9 |
| Balanced | 523 | 402 | 504 | 394 | 146.1 |
| HD | 543 | 440 | 571 | 426 | 151.0 |
| HDR | 711 | 572 | 689 | 556 | 153.0 |
| Ultra HD | 713 | 574 | 689 | 557 | 153.0 |

- texMB **−10.8 MB every tier** (152.7→141.9 Smooth … 163.7→153.0 Ultra);
  vidMB −10.8 MB likewise.
- Draws: lane/spawn (real gameplay views) −29/−31 Balanced, −60/−32 HD,
  −72/−33 HDR, −76/−47 Ultra. Overview/interior draws flat-to-up in
  this run because bot poses differed (players nearer camera = more
  LOD0 surfaces); label/shadow culls show cleanly in lane/spawn.
- Screenshots `screenshots/v57-{before,after}-{balanced,hd}-{view}.png`:
  mean |pixel diff| 0.58–3.3/255 overall (bot-pose/HUD noise dominates),
  sky strip 0.63–1.25/255 — ETC2 sky indistinguishable, no visible
  shadow/label regression at 854x480.

## QA

- Touch: `tests/v23_touch_test.tscn` headless — 64 checks, 0 failures.
- Sim: `--sim --target=3` headless — FINAL 3-2 in 18 s, stuck mentions 0.
- Export verify: `--export-debug Android /tmp/v57-perf-check.apk`
  exit 0; sky_panorama etc2.ctex + 120 textures/ entries now present
  (fix proven). BUT that APK is **352 MB**: parallel child's
  `assets/sky_hdri/` ships 3× 33.6 MB 4K HDR ctex and `assets/pbr2k/`
  normals at 5–9.7 MB each, all_resources export. Coordinator must
  exclude unused HDRs / cap pbr2k size_limit before any release build.
