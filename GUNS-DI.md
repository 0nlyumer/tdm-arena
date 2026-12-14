# Child DI — Guns next gaps: glint core shard / lens decagon / 2x decal chhota

Date: 2026-12-13. DF ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
DH character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye, har heavy batch se pehle wait.

## Kya kiya (visible fix, tris ehtiyat)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump (lens nahi)
aur ext_mag untouched, exact pehle jaisay. Pipeline wahi:
builder/detail → `bz_postprocess.sh` → shared externalize
`--discard` (shared set exact pehle jaisa, koi texture nahi badla)
→ LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → import → harness.

1. **Glint core shard khatam (arc ribbon)** — DF 2-layer loft ka
   core close crop mein octagon polygon shard parhta tha (seg8 cap
   silhouette). Ab `lens_glint()` dono layer lens shoulder ke saath
   tapered arc ribbon hain: halo chaura faint (span 115°), core
   patla tez (span 89°), siron par width sin-taper se zero, ends
   andar curl — kinara gol crescent curve, shard nahi. Ribbon lens
   cap se 0.15/0.35mm proud, bahar kinara slope drop follow karta
   hai. Red-dot (in-gun + standalone) aur scope objective
   (standalone + in-gun v37/v40) sab par, wahi jagah (oopar +
   decal side). Tris: glint 96→40 (−56/site).
2. **Lens decagon faceting fix** — ribbon bachat lens seg wapas
   oopar kharch ki: red-dot lens seg 10→16, lens ring verts
   12→14 (net 0/gun); scope lens seg 12→18, objective ring verts
   20→24 (net −4/gun). Close crop mein lens ab gol parhta hai,
   decagon kinara khatam. Rear lens/ring (12) aur scope recess
   (20) untouched — peechay/dark, kam visible.
3. **2x decal bara** — DF mein decal 24.8→19.5mm chhota ho gaya
   tha. Sirf 2x par rear ring aur patla (14→10mm, centre
   −21→−24mm, band −30..−18mm, mag ring se 1.5mm tuck) + turret
   halka aur aagay (tx length×0.13→0.14): decal zone
   19.5→**26.2mm** (CZ asal 24.8 se bhi bara), pura "TDM ARENA"
   ab baray size mein saaf parhta hai, ring foot tube ke neechay
   wazeh. AABB exact (0.169×0.074×0.060 harness). 4x/8x decal
   exact pehle jaisay (35.7/50.7mm, formula 8x par exact rakha).

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,205,416 → 1,204,784 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 exact | 838,616 → 837,988 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 932,340 → 931,712 |
| falcon P-SCAR | 22,628 → 22,624 (−4) | 11,536/5,878 → 11,534/5,877 | 1,017,564 → 1,017,016 |
| marksman P-98 | 16,174 → 16,170 (−4) | 8,246/4,204 → 8,244/4,203 | 733,344 → 732,800 |
| longshot P-AWM | 21,424 → 21,420 (−4) | 10,923/5,567 → 10,921/5,566 | 946,744 → 946,200 |
| buzzsaw P-249 | 24,866 → 24,862 (−4) | 12,678/6,460 → 12,676/6,460 | 1,128,568 → 1,128,024 |
| ridge P-24 | 17,534 → 17,530 (−4) | 8,940/4,557 → 8,938/4,556 | 826,564 → 826,016 |
| kite P-SKS | 17,250 → 17,246 (−4) | 8,794/4,482 → 8,792/4,481 | 774,432 → 773,892 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,707 exact | 845,608 → 844,984 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 514,036 → 513,404 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,788 → 18,784 (−4) | 9,580/4,883 → 9,578/4,882 | 837,712 → 837,164 |
| attach red_dot | 1,966 → 1,966 (0) | — | 104,384 → 103,748 |
| attach scope_2x/4x/8x | 4,278 → 4,274 (−4) | — | 198,372/372/356 → 197,824/832/812 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

Sample LOD0 kul **−28 tris**, attach kul −12, kul **−40**, aur GLB
sizes bhi har rebuild par ~0.5–0.6KB kam (ribbon verts kam).
Shared kul **5,999,830 B exact**, 53 files (koi texture nahi
badla). Bare/attach/standalone AABB harness mein exact pehle
jaisa, grip rh 0.050 sab exact; harness diff sirf pistol lh_fore
0.298→0.319 (animation variance, pehle bhi aisi thi).

## Verification

Harness `project/scripts/dev_v88di_guns.gd` + scene (DF pattern,
13 sample guns, standalone red-dot front + ext_mag + scope
2x/4x/8x): armory, far side, top, receiver/stock/mag/grip close,
far receiver close, attach bare/fitted/full, fitted close crop,
shared-tex check, LOD attach node, stand grip — **before aur
after same camera, dono fails=0** (logs/di-before.log,
di-after.log, 163+163 shots). TEX ok/null pehle jaisa exact
(null=0 sab). Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB
(12 LOD0 + 24 LOD + 4 attach) extensionsRequired=none, embedded
images=0, sab relative shared URI. Screenshots:
`screenshots/v88di-{before,after}-*.png`, compare 13 guns +
standalone: `v88di-compare-{13 guns,standalone}.png` — close crop
dekh kar tasdeeq: red-dot lens ab gol, glint tapered teal
crescent arc (halo + core), polygon shard khatam; scope_2x decal
bara aur saaf, ring foot wazeh; scope_4x/8x aur ext_mag pehle
jaisay.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/di-content-check.pck` — pack mein
shared_tex/tex_metal maujood. PCK delete, Content14/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Material/geometry arc fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| bear P-47 | 69 (DF) | glint arc + lens seg16 | **69% barqarar** |
| crossbow | 63 (DF) | objective glint arc + lens seg18 | **63% barqarar** |
| viper/falcon/marksman | 70/67/62 (DF) | glint arc / lens gol | **barqarar** |
| longshot/buzzsaw | 66/68 (DF) | objective glint arc sudhaar | **barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab tapered arc ribbon hai, asal blur/refraction nahi (env
  probe nahi) — har angle par wahi jagah, crescent pehle shard se
  bara/wazeh hai is liye qareeb se halka painted lag sakta hai.
  Ribbon cap se 0.15/0.35mm proud hai; extreme side par patli
  line aur door se shimmer phone par test nahi hua.
- Scope objective glint side view mein nazar nahi aata, sirf
  front angle par parhega. Rear lens/ring ab bhi 12-vert hain
  (peechay se halka faceted), scope recess 20-vert.
- 2x rear ring 10mm patla hai, band ka pichla kinara mag ring se
  1.5mm tuck aur band side se mag ring ke qareeb halka parhta
  hai (foot + decal saaf hain — ye tradeoff jaan boojh kar);
  turret aagay honay se parallax cap se halka qareeb hai.
- Tris kul −40 rebuild sample+attach par aur GLB sizes bhi kam,
  lekin phone FPS test nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. DH character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DF ke teeno gaps band (glint core shard, lens decagon, 2x decal
chhota). Agla ho to: mag spine detail boxes, rear lens seg, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
