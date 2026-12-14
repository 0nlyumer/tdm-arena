# Child DK — Guns next gaps: rear lens 12-vert / 2x ring halka / glint proud

Date: 2026-12-13. DI ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
DJ character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye, har heavy batch se pehle wait.

## Kya kiya (visible fix, tris net 0)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump (lens nahi)
aur ext_mag untouched, exact pehle jaisay. Pipeline wahi:
builder/detail → `bz_postprocess.sh` → shared externalize
`--discard` (shared set exact pehle jaisa, koi texture nahi badla)
→ LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → import → harness.

1. **Rear lens/ring seg oopar** — red-dot rear ring + rear lens
   12→16 verts (in-gun v36 + standalone), scope rear lens 20→24
   aur objective recess 20→24 (v37/v40 in-gun + standalone).
   Funding har site par exact: red-dot par glint ribbon n 10→8
   (−8), dot 10→8 (−8), turret 20→16 (−16, knurl daant dhaktay
   hain), battery cap 16→12 (−16) = −48; kharch rear +32 aur
   front lens ring 14→18 (+16, before close crop mein ring
   faceting wazeh thi — scope item 4 ka top defect) = +48.
   Scope par glint −8, eyecup 24→22 (−8), turret cap 20→18
   (−8), parallax 18→16 (−8) = −32; kharch rear lens +16,
   recess +16 = +32. **Net 0 tris har gun/attach par.**
2. **2x ring presence wapas** — sirf scope_2x rear ring chaura
   10→12mm (centre −24→−25mm) aur band radius r×1.14→r×1.22.
   Decal zone formula se exact **26.2mm** barqarar (24.8mm floor
   se oopar, koi tradeoff nahi), band ab tube par chaura ubhra
   wazeh parhta hai, foot + pura "TDM ARENA" saaf. AABB exact
   (0.169×0.074×0.060 harness). Band ka pichla kinara mag ring
   se ab ~3.5mm tuck hai lekin visible hissa pehle se chaura +
   ubhra hai — close crop se tasdeeq. 4x/8x ring untouched.
3. **Glint proud kam** — before side-profile close crop mein
   teal ribbon kinara lens cap se bahar patli line parhta tha.
   Halo proud 0.15→0.08mm, core 0.35→0.20mm; crescent read
   front par barqarar, side sliver pehle se chhota. Ribbon
   n 10→8 honay se kinara halka kam smooth hai lekin front
   crop mein shard nahi parhta.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,204,784 → 1,203,608 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 837,988 → 836,808 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,712 → 931,480 |
| falcon P-SCAR | 22,624 → 22,624 (0) | 11,534/5,877 exact | 1,017,016 → 1,016,912 |
| marksman P-98 | 16,170 → 16,170 (0) | 8,244/4,203 exact | 732,800 → 732,692 |
| longshot P-AWM | 21,420 → 21,420 (0) | 10,921/5,566 exact | 946,200 → 946,092 |
| buzzsaw P-249 | 24,862 → 24,862 (0) | 12,676/6,460 → 12,676/6,459 | 1,128,024 → 1,127,916 |
| ridge P-24 | 17,530 → 17,530 (0) | 8,938/4,556 exact | 826,016 → 825,912 |
| kite P-SKS | 17,246 → 17,246 (0) | 8,792/4,481 exact | 773,892 → 773,788 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,707 → 9,238/4,706 | 844,984 → 843,804 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 → 5,545/2,825 | 513,404 → 512,224 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,784 (0) | 9,578/4,882 exact | 837,164 → 837,060 |
| attach red_dot | 1,966 → 1,966 (0) | — | 103,748 → 103,968 |
| attach scope_2x/4x/8x | 4,274 → 4,274 (0) | — | 197,824/832/812 → 197,720/724/708 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 + attach kul **0 tris delta** (LOD decimate variance sirf
−3 tris kul). Shared kul **5,999,830 B exact**, 53 files (koi
texture nahi badla). Bare/attach/standalone AABB harness mein
exact pehle jaisa, grip rh 0.050 sab exact; harness diff sirf
pistol lh_fore 0.300→0.320 (animation variance, pehle bhi thi).

## Verification

Harness `project/scripts/dev_v88dk_guns.gd` + scene (DI pattern
+ naye standalone red-dot rear aur glint side-profile close
crops, 13 sample guns, standalone red-dot/ext_mag/scope
2x/4x/8x): armory, far side, top, receiver/stock/mag/grip
close, far receiver close, attach bare/fitted/full, fitted
close crop, shared-tex check, LOD attach node, stand grip —
**before aur after same camera, dono fails=0** (logs/dk-before.log,
dk-after.log, 165+165 shots; pehli before koshish 280s timeout
par 159 shots par ruki thi, 590s se dobara mukammal). TEX
ok/null pehle jaisa exact (null=0 sab). Import clean dono
dafo, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24 LOD +
4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI. Screenshots: `screenshots/v88dk-{before,after}-*.png`,
compare 13 guns + standalone: `v88dk-compare-{13 guns,standalone}.png`
— close crop dekh kar tasdeeq: rear lens/ring ab gol (dodecagon
khatam), front ring kam faceted, glint crescent barqarar aur
side sliver chhota, scope_2x band chaura ubhra + decal pura
saaf; scope_4x/8x aur ext_mag pehle jaisay.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/dk-content-check.pck` — pack mein
shared_tex/tex_bakelite maujood. PCK delete, Content14/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Segment/proud/ring fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DI) | rear/front ring seg, glint proud kam | **70% barqarar** |
| bear P-47 | 69 (DI) | rear/front ring seg | **69% barqarar** |
| falcon P-SCAR | 67 (DI) | scope rear/recess seg24 | **67% barqarar** |
| buzzsaw P-249 | 68 (DI) | scope rear/recess seg24 | **68% barqarar** |
| longshot P-AWM | 66 (DI) | scope rear/recess seg24 | **66% barqarar** |
| marksman P-98 | 62 (DI) | scope rear/recess seg24 | **62% barqarar** |
| crossbow | 63 (DI) | scope rear/recess seg24 | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab bhi painted arc ribbon hai, asal blur/refraction
  nahi (env probe nahi) — proud kam honay se side line chhoti
  hai lekin qareeb se crescent painted parhta hai; ribbon n=8
  se kinara DI se halka kam smooth. Door se shimmer phone par
  test nahi hua.
- Scope objective glint side view mein nazar nahi aata, sirf
  front angle par parhega. Eyecup 22-vert aur battery cap
  12-vert funding tradeoff hai — dono dark/chhotay, close crop
  mein wazeh faceting nahi, lekin asal gol nahi.
- 2x band ka pichla kinara mag ring se ~3.5mm tuck hai
  (visible hissa chaura/ubhra hai — ye tradeoff jaan boojh kar,
  decal 26.2mm bachanay ke liye); turret aagay honay se
  parallax cap se halka qareeb hai.
- Red-dot side decal par battery cap ka gol hissa "ARENA" ke
  harfon ko halka kaat-ta hai (before crop mein bhi tha) —
  is round scope se bahar, aglay round ka candidate.
- Tris net 0 rebuild sample+attach par, lekin phone FPS test
  nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. DJ character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DI ke teeno gaps band (rear lens 12-vert, 2x ring halka,
glint proud). Agla ho to: red-dot decal/battery overlap, mag
spine detail boxes, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
