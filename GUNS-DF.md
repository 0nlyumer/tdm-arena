# Child DF — Guns next gaps: glint kinara sakht / 2x ring chhupa

Date: 2026-12-13. DD ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
DE character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye, har heavy batch se pehle wait.
After harness pehli 2 koshish DE character parse error
(CharacterLook mid-edit) par ruki, teesri (retry attempt 2) mukammal
fails=0 — character files is batch ke nahi, chhue nahi.

## Kya kiya (visible fix, tris ehtiyat)

Sample 13 guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/pump/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x/ext_mag. Pipeline
wahi: builder/detail → `bz_postprocess.sh` → shared externalize
`--discard` (shared set exact pehle jaisa, koi texture nahi badla)
→ LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → import → harness.

1. **Glint kinara naram (feather)** — DD single cyan crescent
   sakht sticker jaisa parhta tha. Ab `lens_glint()` 2 layer hai:
   bahar faint halo (bara ellipse, peechay, naya
   `GunLensGlintSoft` base 0.020/0.070/0.085, emission 0.035),
   andar chhota core (aagay, base 0.040/0.120/0.140, emission
   0.16→0.10), dono siron par taper — kinara 2-step gradient
   mein ghulta hai, close crop mein halo/core dono parhtay hain.
   Red-dot (in-gun + standalone) aur scope objective (standalone
   + in-gun v37/v40) sab par, front extents exact pehle jaisay.
   Tris: glint 60→96 (+36/site), offset har site par — red-dot
   lens seg 12→10, ring/rear verts 14→12 (net −4/gun); scope
   lens seg 14→12, obj ring/recess verts 24→20 (net −8/gun).
   Falcon pehli build mein v37 multiline verts offset miss hua
   (+24), pakra aur sirf falcon dobara build karke −8 par laya.
2. **2x ring chhupa** — standalone scope_2x rear band
   (−56..−36mm) eyecup/mag ring ke andar tha, sirf foot neechay
   parhta tha. Sirf 2x par rear ring aagay + patla (centre
   −45.6→−21mm, band −29..−13mm, mag ring se sirf 0.5mm tuck,
   ring 18→14mm, base 26→22mm), turret/windage halka aagay
   (tx length×0.07→0.13) taake decal zone bacha rahay:
   24.8→19.5mm, pura "TDM ARENA" ab bhi saaf parhta hai.
   AABB exact (0.169×0.075×0.060 harness), band + foot ab
   eyecup se alag tube par wazeh. 4x/8x ring untouched
   (DB/DD mein theek ho chukay thay).

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,978 → 26,974 (−4) | 13,754/7,010 → 13,752/7,009 | 1,204,300 → 1,205,416 |
| bear P-47 | 18,318 → 18,314 (−4) | 9,340/4,760 → 9,338/4,759 | 837,496 → 838,616 |
| wasp P-Uzi | 20,204 → 20,200 (−4) | 10,302/5,249 → 10,300/5,248 | 931,228 → 932,340 |
| falcon P-SCAR | 22,636 → 22,628 (−8) | 11,540/5,880 → 11,536/5,878 | 1,016,612 → 1,017,564 |
| marksman P-98 | 16,182 → 16,174 (−8) | 8,250/4,206 → 8,246/4,204 | 732,400 → 733,344 |
| longshot P-AWM | 21,432 → 21,424 (−8) | 10,927/5,569 → 10,923/5,567 | 945,800 → 946,744 |
| buzzsaw P-249 | 24,874 → 24,866 (−8) | 12,682/6,462 → 12,678/6,460 | 1,127,616 → 1,128,568 |
| ridge P-24 | 17,542 → 17,534 (−8) | 8,944/4,559 → 8,940/4,557 | 825,616 → 826,564 |
| kite P-SKS | 17,258 → 17,250 (−8) | 8,798/4,484 → 8,794/4,482 | 773,492 → 774,432 |
| hornet P-UMP | 18,122 → 18,118 (−4) | 9,240/4,708 → 9,238/4,707 | 844,496 → 845,608 |
| pistol P-92 | 10,884 → 10,880 (−4) | 5,548/2,826 → 5,546/2,825 | 512,916 → 514,036 |
| pump P-1897 | 10,110 → 10,110 | 5,154/2,627 → 5,154/2,627 exact | 450,124 → 450,124 exact |
| crossbow | 18,796 → 18,788 (−8) | 9,584/4,885 → 9,580/4,883 | 836,764 → 837,712 |
| attach red_dot | 1,970 → 1,966 (−4) | — | 103,272 → 104,384 |
| attach scope_2x/4x/8x | 4,286 → 4,278 (−8) | — | 197,432/436/420 → 198,372/372/356 |
| attach ext_mag | 820 → 820 | — | 31,724 → 31,724 exact |

Sample LOD0 kul **−76 tris**, attach kul −28, kul **−104**.
Shared kul **5,999,830 B exact**, 53 files (koi texture nahi
badla). GLB sizes har glint gun par ~+1KB barhay (naya halo
part/material), imaandari se table mein hain; pump/ext_mag
exact. Bare/attach/standalone AABB harness mein exact pehle
jaisa (ARMORY/ATTACH/STANDALONE/FITTED/LOD/TEX diff khali),
grip rh 0.050 sab exact, lh_fore 0.053 (pistol animation
variance, pehle jaisa).

## Verification

Harness `project/scripts/dev_v86df_guns.gd` + scene (DD pattern,
13 sample guns, standalone red-dot front + ext_mag + scope
2x/4x/8x): armory, far side, top, receiver/stock/mag/grip close,
far receiver close, attach bare/fitted/full, fitted close crop,
shared-tex check, LOD attach node, stand grip — **before aur
after same camera, dono fails=0** (logs/df-before.log,
df-after.log, 163+163 shots). TEX ok/null pehle jaisa exact
(null=0 sab). Import clean, after harness 0 SCRIPT ERROR
(DE parse error wali nakam koshishen alag, oopar note hai).
Sab 44 GLB (13 LOD0 + 26 LOD + 5 attach) extensionsRequired=none,
embedded images=0, sab relative URI. Screenshots:
`screenshots/v86df-{before,after}-*.png`, compare 13 guns +
standalone: `v86df-compare-{13 guns,standalone}.png` — close crop
dekh kar tasdeeq: red-dot lens par glint ab chhota 2-step teal
(halo + core), sakht cyan sticker nahi raha; scope_2x rear band
+ foot eyecup se alag tube par saaf, decal pura parhta hai;
scope_4x/8x aur ext_mag pehle jaisay.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/df-content-check.pck` — pack mein
shared_tex/tex_metal maujood. PCK delete, Content14/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Material/geometry feather fix par +1 ka dawa nahi — category
wahi rehti hai. Standalone attach sudhaar gun score band nahi
badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| bear P-47 | 69 (DD) | glint feather (2-step) | **69% barqarar** |
| crossbow | 63 (DD) | scope objective glint feather | **63% barqarar** |
| viper/falcon/marksman | 70/67/62 (DD) | glint feather sudhaar | **barqarar** |
| longshot/buzzsaw | 66/68 (DD) | objective glint feather | **barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab 2-step gradient hai, asal blur/refraction nahi (env
  probe nahi) — close crop mein core ab bhi chhota polygon shard
  parhta hai, har angle par wahi jagah; pehle se naram, asal
  glass nahi. Scope objective glint side view mein nazar nahi
  aata, sirf front angle par parhega.
- Red-dot lens seg 12→10 honay se lens kinara close crop mein
  halka zyada faceted (decagon) parhta hai — glint offset ka
  tradeoff, door se wazeh nahi.
- 2x decal 24.8→19.5mm chhota, turret halka aagay hai; rear
  band ka pichla kinara mag ring se 0.5mm tuck hai (jaan boojh
  kar, band ka baqi hissa saaf hai). Teeno scopes (2x/4x/8x)
  ke ring ab band se bahar hain — ye gap band hai.
- Tris kul −104 rebuild sample+attach par, lekin GLB sizes
  ~+1KB/gun barhay aur phone FPS test nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. DE character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DD ke dono gaps band (glint kinara sakht, 2x ring chhupa).
Agla ho to: lens faceting (seg wapas, tris budget ke saath),
mag spine detail boxes, ya phone touch/gyro/FPS gate —
sab parent/Omer par.
