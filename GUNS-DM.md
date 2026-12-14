# Child DM — Guns next gaps: red-dot decal kata / eyecup-battery seg / glint kinara

Date: 2026-12-13. DK ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
DL character concurrent tha — heavy runs (Blender/Godot) process
check se sequential chalaye; aik after-harness DL import ke saath
overlap ho gaya tha (ps check mein dikha, harness phir bhi saaf
mukammal, fails=0 — aagay ehtiyat).

## Kya kiya (visible fix, tris net 0)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump (lens nahi)
aur ext_mag untouched, exact pehle jaisay. Pipeline wahi:
builder/detail → `bz_postprocess.sh` → shared externalize
`--discard` (shared set exact pehle jaisa, koi texture nahi badla)
→ LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → import → harness.

1. **Red-dot decal pura parhta hai (root cause mila)** — before
   close crop mein "ARENA" ke E/N oopar se katay thay. Wajah
   battery nahi thi: standalone decal plane cy −16.8mm body loft
   bulge (hw 17.0mm) ke ANDAR daba tha, harf darmiyan se body
   kha jati thi. Decal plane −17.6mm (body se 0.6mm bahar, recess
   frame outer 17.8mm ke andar — AABB exact), centre peechay
   (−6→−8mm, sx 26→25mm), battery cap aagay+neechay
   (x 20→22mm, z 24→22mm, lambai 34→33mm face decal plane se
   peechay) — text se 8.5mm saaf gap. In-gun red-dot par bhi
   decal peechay (cx−5.5→−7.5mm, sx 19→18mm) aur battery
   aagay+neechay (cx+16→+18mm, z +26→+24mm, lambai 42→40mm) —
   wahi 8.5mm gap, oblique angle par cap text nahi kaat-ta.
   After close crop mein pura "TDM ARENA" saaf.
2. **Eyecup/battery seg wapas** — battery cap 12→16 verts
   (in-gun + standalone, kaala blob ab gol), scope eyecup
   22→24 verts (standalone + v37 + v40 in-gun, ribs 24 se
   match, rear crop mein silhouette smooth). Funding har site
   exact: red-dot par turret cyl 16→12 (−16, 12 knurl daant
   dhaktay hain) + dot 8→7 (−4) = −20; kharch battery +16 +
   glint +4. Scope par turret cap 18→16 (−8) + parallax
   16→15 (−4) = −12; kharch eyecup +8 + glint +4.
   **Net 0 tris har gun/attach par.**
3. **Glint kinara smooth** — ribbon n 8→9 dono layer aur span
   halka kam (halo 2.0→1.9 rad, core 1.55→1.48) — segment
   angle halo 14.3°→12.1°, core 11.1°→9.4°, kinara gol
   crescent, shard wapas nahi, proud wahi 0.08/0.20mm
   (side sliver nahi barha). Front crop se tasdeeq.
4. **Item-4 defect** — before close crops mein sab se wazeh
   defect yahi decal-bulge kata hua text tha (item 1 mein band).
   Scope objective ring (24-vert) neechay kinare par halki
   faceting aur parallax cap ka crescent read note kiya —
   scope creep rok kar is round mein nahi chhua, honest gap
   mein darj hai.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,203,608 → 1,203,544 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 836,808 → 836,740 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,480 → 931,420 |
| falcon P-SCAR | 22,624 → 22,624 (0) | 11,534/5,877 exact | 1,016,912 → 1,016,804 |
| marksman P-98 | 16,170 → 16,170 (0) | 8,244/4,203 exact | 732,692 → 732,588 |
| longshot P-AWM | 21,420 → 21,420 (0) | 10,921/5,566 exact | 946,092 → 945,988 |
| buzzsaw P-249 | 24,862 → 24,862 (0) | 12,676/6,459 exact | 1,127,916 → 1,127,808 |
| ridge P-24 | 17,530 → 17,530 (0) | 8,938/4,556 exact | 825,912 → 825,800 |
| kite P-SKS | 17,246 → 17,246 (0) | 8,792/4,481 exact | 773,788 → 773,680 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 exact | 843,804 → 843,744 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,545/2,825 → 5,546/2,825 | 512,224 → 512,168 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,784 (0) | 9,578/4,882 exact | 837,060 → 836,952 |
| attach red_dot | 1,966 → 1,966 (0) | — | 103,968 → 103,908 |
| attach scope_2x/4x/8x | 4,274 → 4,274 (0) | — | 197,720/724/708 → 197,612/620/604 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 + attach kul **0 tris delta** (LOD decimate variance sirf
pistol LOD1 +1 tri). Shared kul **5,999,830 B exact**, 53 files
(koi texture nahi badla). Bare/attach/standalone AABB harness
mein exact pehle jaisa (scope_2x 0.169×0.074×0.060 same), grip
rh 0.050 sab exact; harness diff sirf pistol lh_fore
0.310→0.320 (animation variance, pehle bhi thi).

## Verification

Harness `project/scripts/dev_v88dm_guns.gd` + scene (DK pattern
+ naye standalone red-dot decal close, scope eyecup rear aur
objective front close crops, 13 sample guns, standalone
red-dot/ext_mag/scope 2x/4x/8x): armory, far side, top,
receiver/stock/mag/grip close, far receiver close, attach
bare/fitted/full, fitted close crop, shared-tex check, LOD
attach node, stand grip — **before aur after same camera, dono
fails=0** (logs/dm-before.log, dm-after.log, 172+172 shots).
TEX ok/null pehle jaisa exact (null=0 sab). Import clean dono
dafo, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 + 24 LOD +
4 attach) extensionsRequired=none, embedded images=0, sab
relative shared URI. Screenshots: `screenshots/v88dm-{before,after}-*.png`,
compare 13 guns + standalone: `v88dm-compare-{13 guns,standalone}.png`
— close crop dekh kar tasdeeq: decal pura "TDM ARENA" saaf,
battery cap gol aur text se door, eyecup silhouette smooth,
glint crescent kinara gol shard nahi; scope_4x/8x aur ext_mag
pehle jaisay.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/dm-content-check.pck` — pack mein
shared_tex/tex_bakelite maujood. PCK delete, Content14/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Decal/segment/glint fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DK) | decal gap, battery seg16, glint n9 | **70% barqarar** |
| bear P-47 | 69 (DK) | decal gap, battery seg16 | **69% barqarar** |
| falcon P-SCAR | 67 (DK) | eyecup seg24, glint n9 | **67% barqarar** |
| buzzsaw P-249 | 68 (DK) | eyecup seg24, glint n9 | **68% barqarar** |
| longshot P-AWM | 66 (DK) | eyecup seg24, glint n9 | **66% barqarar** |
| marksman P-98 | 62 (DK) | eyecup seg24, glint n9 | **62% barqarar** |
| crossbow | 63 (DK) | eyecup seg24, glint n9 | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab bhi painted arc ribbon hai, asal blur/refraction
  nahi (env probe nahi) — kinara smooth hai lekin qareeb se
  crescent painted parhta hai. Door se shimmer phone par
  test nahi hua.
- Funding tradeoff ulta parha hai: red-dot turret cyl ab
  12-vert (knurl daant dhaktay hain, oopar se cap halka
  polygon), dot 7-gon (3.4mm, close crop mein gol parhta
  hai), scope turret cap 16 / parallax 15-vert — sab dark/
  chhotay, close crop mein wazeh faceting nahi, asal gol nahi.
- Scope objective ring 24-vert neechay kinare par halki
  faceting, parallax cap bell par crescent read, 2x band
  pichla kinara mag ring se ~3.5mm tuck — jaan boojh kar
  tradeoff, aglay round ke candidate.
- Tris net 0 rebuild sample+attach par, lekin phone FPS test
  nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. DL character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DK ke teeno gaps band (decal kata, eyecup/battery funding
tradeoff, glint kinara). Agla ho to: objective ring seg,
mag spine detail boxes, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
