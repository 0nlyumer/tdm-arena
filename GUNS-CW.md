# Child CW — Guns next gaps: red-dot lens / mag flat-grey / bear selector / crossbow decal / wear kinara

Date: 2026-12-13. CV/CT ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
CU character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye. Runtime restart ne aik subset
rebuild beech mein roka; verified checkpoint (viper raw, baqi puranay
processed) se pura subset dobara chalaya, koi aadha GLB nahi gaya.

## Kya kiya (visible fix, tris ehtiyat)

Sample 13 guns rebuild (CV 12 + pistol — pistol par bhi red-dot/ext-mag
hai; twin par in mein se kuch nahi, untouched) + standalone
red_dot/ext_mag. Pipeline wahi: builder/detail → `bz_postprocess.sh`
→ `cb_shared_tex.py` (magsteel shared replace) → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ import → harness.

1. **Red-dot lens orange disc khatam** — naya flat material
   `GunLensDot` (gehra ruby coated glass, halki laal emission) +
   `GunDotBright` darmiyan chhota bright dot (12 tris/gun). Ring
   chhota kiya taake lens/dot ring ki solid cap ke peechay na
   chhupay (pehli koshish mein dot cap ke peechay ghayab tha,
   front crop dekh kar pakra aur theek kiya; doosri koshish mein
   lens zyada laal tha, emission aur ghata kar gehra ruby kiya).
   Front extent exact pehle jaisa. Side se ab patli gehri laal
   kinari, orange disc nahi; saamnay se gehra ruby lens + laal dot.
   Laser/safety ka `GunLensRed` waisa hi.
2. **Mag flat-grey khatam** — `tex_magsteel` ke liye dedicated
   stamped-steel texture kind: horizontal stamped band (gehra
   groove + oopar ghisa bright ridge, mag ribs ke saath), blotch,
   vertical scratch streaks, scuff; normal strength 2.6,
   `GunMagSteel` rough 0.52→0.48, metallic 0.22→0.35. Shared
   texture replace — sab mag guns + ext_mag par aik saath.
   Tris +0.
3. **Bear selector groove khula** — selector lever safe position
   (oopar, bolt groove/wear ka aadha hissa chhupata tha) se fire
   position (neechay ki taraf, asal AK jaisa) par; detent notches
   lever ke saath neechay. Ejection port, groove aur wear kinara
   pura parhta hai. Tris +0, AABB exact.
4. **Crossbow scope decal bara** — eyecup 0.045→0.038 (compact
   scope), mag ring peechay + patla (centre rear+0.052→+0.043,
   w 0.012→0.010), chhoti scope ka rear mount dx −0.085.
   Crossbow decal sx 0.0255→0.0355 (+39%, harf ~5.5mm), kite
   cap 0.042 tak, ridge pehle jaisa 0.042. Teeno par pura
   "TDM ARENA", ab crossbow par bhi saaf parhta hai. Tris +0.
5. **Wear kinara door se parhay** — `GunBoltWear` bright
   (0.21→0.285, rough 0.34→0.28), wear strip mota
   (sz×0.20→×0.30, lambai sx×0.84→×0.90) + halka proud,
   groove mota (sz×0.16→×0.22). Wahi 3 box, tris +0.

## Numbers (measured)

| gun | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,982 → 26,994 (+12) | 13,757/7,012 → 13,762/7,015 | 1,199,840 → 1,201,108 |
| bear P-47 | 18,474 → 18,486 (+12) | 9,419/4,800 → 9,425/4,803 | 836,924 → 838,480 |
| wasp P-Uzi | 20,264 → 20,276 (+12) | 10,331/5,266 → 10,338/5,269 | 928,452 → 929,356 |
| falcon P-SCAR | 22,632 → 22,632 | 11,536/5,879 → 11,536/5,879 | 1,014,556 → 1,014,568 |
| marksman P-98 | 16,194 → 16,194 | 8,256/4,209 → 8,256/4,209 | 732,512 → 732,524 |
| longshot P-AWM | 21,484 → 21,484 | 10,954/5,580 → 10,954/5,580 | 940,768 → 940,780 |
| buzzsaw P-249 | 24,886 → 24,886 | 12,688/6,465 → 12,688/6,465 | 1,127,724 → 1,127,740 |
| ridge P-24 | 17,574 → 17,574 | 8,960/4,567 → 8,960/4,567 | 819,860 → 824,488 |
| kite P-SKS | 17,310 → 17,310 | 8,825/4,497 → 8,826/4,497 | 767,380 → 772,004 |
| hornet P-UMP | 18,182 → 18,194 (+12) | 9,269/4,723 → 9,274/4,726 | 841,364 → 842,628 |
| pistol P-92 | 10,924 → 10,936 (+12) | 5,568/2,837 → 5,575/2,840 | 510,280 → 512,056 |
| pump P-1897 | 10,110 → 10,110 | 5,154/2,627 → 5,154/2,627 | 450,112 → 450,124 |
| crossbow | 18,808 → 18,808 | 9,590/4,888 → 9,590/4,888 exact | 832,284 → 836,892 |
| attach red_dot | 1,990 → 2,002 (+12) | — | 102,012 → 103,416 |
| attach ext_mag | 812 → 812 | — | 30,620 → 30,620 exact |

Sample LOD0 kul 243,824 → 243,884 (**+60 tris, +0.02%**; sirf
5 red-dot guns par dot ke +12). Shared kul 6,030,384 →
**6,014,590 B (−15,794)**, 53 files exact pehle jitni
(tex_magsteel 62,892→78,285, normal 173,280→146,724,
rough 111,130→106,499). Bare AABB 13/13 exact pehle jaisa,
attach AABB 39/39 exact, grip/fore frac exact.

## Verification

Harness `project/scripts/dev_v82cw_guns.gd` + scene (CV pattern,
13 sample guns, standalone red-dot front + ext_mag extra):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
shared-tex check, LOD attach node, stand grip — **before aur
after same camera, dono fails=0** (logs/cw-before.log,
cw-after.log, 160+160 shots). TEX ok/null pehle jaisa exact
(null=0 sab). Stand rh_grip 0.050 sab, lh_fore 0.053 exact
(pistol lh_fore 0.283→0.279 animation variance, rh/fore_dist
exact). Import clean, harness/import 0 SCRIPT ERROR. Sab 41 GLB
(13 LOD0 + 26 LOD + 2 attach) extensionsRequired=none, embedded
images=0, sab relative URI, GunLensDot/GunBoltWear LOD1/LOD2
par bhi maujood jahan LOD0 par hai. Screenshots:
`screenshots/v82cw-{before,after}-*.png`, compare 13:
`v82cw-compare-{13 guns}.png` — close crop dekh kar tasdeeq:
red-dot side orange disc khatam, saamnay gehra ruby + laal dot;
mag par stamped band/groove/ridge saaf (bear/viper/ext_mag);
bear selector fire position, bolt groove+wear pura khula;
crossbow/kite scope decal bara aur pura; bolt wear kinara
bear/kite/viper par pehle se wazeh.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cw-content-check.pck` — pack mein
shared_tex/tex_magsteel, gun_crossbow_world, gun_ak47_world,
attach_red_dot, attach_ext_mag maujood. PCK delete, Content14/
version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Sirf is round se badli categories; baqi pehle jaisi. Material/
defect fix par +1 se zyada ka dawa nahi.

| gun | pehle | badlav | ab |
|---|---|---|---|
| bear P-47 | 68 (CR) | selector fire position (receiver +1), mag stamped, lens ruby | **69%** |
| crossbow | 62 (CV) | scope decal +39% bara (attachments +1) | **63%** |
| viper/falcon/marksman | 70/67/62 (CR) | lens/mag/wear sudhaar — category wahi | **barqarar** |
| longshot/buzzsaw | 66/68 (CT) | wear kinara + mag (longshot) — category wahi | **barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar
(kite decal bara hua lekin pehle bhi pura parhta tha).
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Red dot qareeb se chhota square parhta hai (12-tri box);
  gameplay distance par dot hi lagega, lekin front close crop
  mein square wazeh hai. Gol dot +32 tris/gun mangta hai.
- Lens saamnay se ab bhi flat ruby disc hai (coated glass ka
  depth/reflection nahi) — orange se bohat behtar, asal lens
  jaisa nahi.
- Mag stamped band kuch jagah halka wavy repeat parhta hai
  (texture band + rib bump dono hain); flat-grey khatam hai
  lekin band har mag par rib se exact align nahi.
- Standalone scope_2x decal ab bhi chhota hai (~20mm, windage
  cap hadd hai) — is round mein sirf in-gun chhoti scope theek hui.
- Tris kul +60 sample par, lekin phone FPS test nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. CU character files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

CV/CT ke paanchon gaps band (red-dot lens, mag flat-grey, bear
selector groove, crossbow decal, wear kinara). Agla ho to:
gol red dot + lens depth, standalone scope_2x decal zone, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
