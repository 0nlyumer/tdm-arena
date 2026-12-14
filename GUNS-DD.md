# Child DD — Guns next gaps: lens refraction glint / mag rib cycles+seam / 4x ring overlap

Date: 2026-12-13. DB ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
DC character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye, har heavy batch se pehle wait.
Before harness pehli koshish 300s timeout par stand section mein
ruka (161 shots, koi FAIL nahi), phir 600s se mukammal dobara.

## Kya kiya (visible fix, tris ehtiyat)

Sample 13 guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/pump/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x/ext_mag. Pipeline
wahi: builder/detail → `bz_postprocess.sh` → shared replace
(sirf tex_magsteel 3 files nayi, baqi `--discard`) → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ import → harness.

1. **Lens refraction highlight** — env probe nahi hai, is liye
   asal refraction ki jagah geometry crescent: `lens_glint()`
   helper lens shoulder ke andar offset ellipse loft (upar +
   decal side, seg10, 60 tris), naya `GunLensGlint` coated cyan
   material (base 0.055/0.154/0.176, rough 0.03, emission 0.16 —
   pehli koshish bright sticker jaisi thi, tone karke source +
   built GLB dono sync kiye). Red-dot (in-gun + standalone) aur
   scope objective (standalone + in-gun v37/v40) sab par.
   Front extents exact pehle jaisay. Offset: lens seg 14→12 /
   18→14, ring/rear verts 18→14, obj ring/recess 28→24, rear
   lens 24→20 — red-dot net −4, scope net −12 tris.
2. **Mag rib cycles + seam** — asal seam wajah: UV wrap quad
   u 1.857→0 poori texture ulta sample karta tha, mag ke aglay
   kinare par smeared band parhta tha. `_loft_mesh` ab uv_rows
   par pehla vertex duplicate karta hai (u=2.0), tris +0.
   Cycles 3 chaure → 4 bareek (phase t 0.06–0.94, bump
   0.075→0.068), rings nseg 16→18 lekin cross-section seg
   14→12 offset (AABB exact, seg 4 se divisible). Texture mein
   har main cycle ke andar 3 fine ribs (peak ridge 0.34 par,
   trough groove 0.18 par) — geometry tris baghair bareek rib
   normal/base mein parhta hai. Shared tex_magsteel 3 files
   replace, baqi shared set untouched.
3. **4x ring overlap** — standalone scope_4x rear band
   (−66..−48mm) mag ring (−62..−50mm) ke andar chhupa tha.
   Sirf 4x par rear ring aagay + patla (centre −57.2→−38mm,
   band −46..−30mm, mag se 4mm saaf gap, ring 18→14mm, base
   26→22mm), turret/windage halka aagay (tx length×0.07→0.10)
   taake decal zone bacha rahay: 47.6→35.7mm, pura
   "TDM ARENA" ab bhi saaf. AABB exact (0.212×0.077×0.065
   harness), tris −12 (scope glint offset samet). 2x/8x ring
   untouched (8x DB mein theek ho chuka tha).

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,966 → 26,978 (+12) | 13,749/7,007 → 13,754/7,010 | 1,200,636 → 1,204,300 |
| bear P-47 | 18,458 → 18,318 (−140) | 9,411/4,794 → 9,340/4,760 | 837,616 → 837,496 |
| wasp P-Uzi | 20,248 → 20,204 (−44) | 10,323/5,261 → 10,302/5,249 | 925,568 → 931,228 |
| falcon P-SCAR | 22,632 → 22,636 (+4) | 11,537/5,879 → 11,540/5,880 | 1,014,092 → 1,016,612 |
| marksman P-98 | 16,194 → 16,182 (−12) | 8,256/4,209 → 8,250/4,206 | 732,048 → 732,400 |
| longshot P-AWM | 21,484 → 21,432 (−52) | 10,954/5,582 → 10,927/5,569 | 940,296 → 945,800 |
| buzzsaw P-249 | 24,886 → 24,874 (−12) | 12,688/6,466 → 12,682/6,462 | 1,127,264 → 1,127,616 |
| ridge P-24 | 17,574 → 17,542 (−32) | 8,959/4,567 → 8,944/4,559 | 824,204 → 825,616 |
| kite P-SKS | 17,310 → 17,258 (−52) | 8,824/4,497 → 8,798/4,484 | 770,888 → 773,492 |
| hornet P-UMP | 18,166 → 18,122 (−44) | 9,261/4,718 → 9,240/4,708 | 837,800 → 844,496 |
| pistol P-92 | 10,908 → 10,884 (−24) | 5,560/2,833 → 5,548/2,826 | 508,384 → 512,916 |
| pump P-1897 | 10,110 → 10,110 | 5,154/2,627 → 5,154/2,627 exact | 450,124 → 450,124 exact |
| crossbow | 18,808 → 18,796 (−12) | 9,590/4,888 → 9,584/4,885 | 836,412 → 836,764 |
| attach red_dot | 1,974 → 1,970 (−4) | — | 102,820 → 103,272 |
| attach scope_2x/4x/8x | 4,298 → 4,286 (−12) | — | 197,084/088/072 → 197,432/436/420 |
| attach ext_mag | 812 → 820 (+8) | — | 28,572 → 31,724 |

Sample LOD0 kul **−408 tris**, attach kul −28. Viper/falcon
halka +12/+4 (mag rings zyada, lens offset pura nahi para) —
kul sample phir bhi wazeh kam. GLB sizes kuch guns par barhay
(seam duplicate verts + glint material/part), imaandari se
table mein hain. Shared kul 5,984,706 → **5,999,830 B
(+15,124)**, 53 files exact (tex_magsteel 75,063→78,428,
normal 125,754→129,701, rough 100,807→108,619 — fine ribs).
Bare/attach/standalone AABB harness mein exact pehle jaisa
(ARMORY/ATTACH/STANDALONE/FITTED/LOD/TEX diff khali), grip
rh 0.050 sab exact, lh_fore 0.053 (pistol animation variance).

## Verification

Harness `project/scripts/dev_v85dd_guns.gd` + scene (DB pattern,
13 sample guns, standalone red-dot front + ext_mag + scope
2x/4x/8x): armory, far side, top, receiver/stock/mag/grip close,
far receiver close, attach bare/fitted/full, fitted close crop,
shared-tex check, LOD attach node, stand grip — **before aur
after same camera, dono fails=0** (logs/dd-before.log,
dd-after.log, 163+163 shots). TEX ok/null pehle jaisa exact
(null=0 sab). Import clean, harness/import 0 SCRIPT ERROR.
Sab 44 GLB (13 LOD0 + 26 LOD + 5 attach) extensionsRequired=none,
embedded images=0, sab relative URI. Screenshots:
`screenshots/v85dd-{before,after}-*.png`, compare 13 guns +
standalone: `v85dd-compare-{13 guns,standalone}.png` — close crop
dekh kar tasdeeq: red-dot lens par cyan refraction crescent
upper kinare par wazeh; ext_mag/bear/longshot mag par 4 bareek
bands curve ke saath, agla kinara seam smear khatam; scope_4x
rear ring band mag ring se alag saaf, mount tube ke neechay
wazeh, decal pura parhta hai.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/dd-content-check.pck` — pack mein
tex_magsteel/shared maujood. PCK delete, Content14/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Material/UV/alignment fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| bear P-47 | 69 (DB) | lens glint + mag 4 cycles/seam | **69% barqarar** |
| crossbow | 63 (DB) | scope objective glint (in-gun) | **63% barqarar** |
| viper/falcon/marksman | 70/67/62 (DB) | glint/mag cycles sudhaar | **barqarar** |
| longshot/buzzsaw | 66/68 (DB) | objective glint / mag cycles | **barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Lens glint geometry crescent hai, asal refraction/environment
  reflection nahi (env probe nahi) — kinara sakht hai, har angle
  par wahi jagah rehta hai; pehle se behtar, asal glass nahi.
  Scope objective glint side view mein nazar nahi aata, sirf
  front angle par parhega.
- Mag ab 4 geometry cycles + texture fine ribs hain lekin spine
  detail boxes apni jagah alag parhtay hain; cross-section seg
  12 honay se kinara pehle se halka zyada faceted ho sakta hai
  (close crop mein wazeh nahi para).
- 2x par rear ring band ab bhi mag ring/eyecup ke qareeb chhupa
  hai (is round mein sirf 4x theek hua, jaisa DB gap tha); 4x
  decal 47.6→35.7mm chhota, turret halka aagay hai.
- Tris kul −436 rebuild sample+attach par, lekin GLB sizes kuch
  barhay aur phone FPS test nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. DC character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DB ke teeno gaps band (lens refraction highlight, mag rib
cycles/seam, 4x ring overlap). Agla ho to: 2x ring overlap,
ya phone touch/gyro/FPS gate — dono parent/Omer par.
