# Child CV — Guns next gaps: crossbow grip ribs / chhoti scope decal / bolt wear-groove

Date: 2026-12-13. CT ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
CU character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye (pgrep-text self-match deadlock
aik dafa phir hua, comm wait par hal). Runtime restart ne build
marksman par roka; verified checkpoint (viper/bear/wasp/falcon built,
marksman GLB untouched) se resume kiya, koi aadha GLB nahi gaya.

## Kya kiya (visible fix, tris ehtiyat)

Sample 12 guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pump/crossbow
detail_v41). Twin/pistol untouched (bolt geometry/decal masla nahi).

1. **Crossbow grip ribs spike khatam** — ribs ka cx 0.308 grip
   centre (~0.322) se peechay tha, kinare grip se 9–11mm bahar
   spike ban kar nikaltay thay. Ab `grip_ribs(0.322, …, rake=0.16,
   w=0.030)` (pehle rake 0.28, w 0.034): ribs grip face ke andar
   horizontal grooves parhtay hain, silhouette saaf. Tris +0.
2. **Chhoti v40 scope decal clear zone** (kite 0.22 / crossbow 0.20;
   ridge 0.28 bhi isi formula par, regression nahi) — mag ring
   eyecup se chipka + patla (centre rear+0.058→+0.052, w
   0.016→0.012), kite rear mount dx −0.07→−0.078 (mag ring se
   takrao nahi, rail par hi hai), decal mag-ring right kinara se
   windage cap tak right-aligned zone mein: sx crossbow 0.0255 /
   kite 0.0355 / ridge 0.042, sz min(0.010, sx×0.30). Pehle
   "ARENA"/"TD RENA" kat-ta tha, ab teeno par pura "TDM ARENA"
   parhta hai (crossbow par chhota lekin pura). Tris +0.
3. **Bolt wear/groove** — naya flat material `GunBoltWear`
   (0.21,0.215,0.22, rough 0.34, metal 0.5) + helper
   `bolt_detail(cx,cz,sx,sz,cy)` v36 mein: oopar bright ghisa
   kinara, darmiyan gehra groove, aagay extractor notch. 3 bevel-0
   box = 36 tris/gun. 11 bolt guns par (viper far-side bolt samet,
   ridge bolt-body cylinder par stripe); wasp/hornet ka purana
   beveled groove helper se badla (−8 tris each). Flat silver
   rectangle ab 3-tone parhta hai, groove close crop mein wazeh.
4. Pipeline wahi: builder/detail → `bz_postprocess.sh` →
   `cb_shared_tex.py` → LOD regen (collapse 0.51/0.26) → LOD
   postprocess → externalize `--discard` → import → harness.

## Numbers (measured)

| gun | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,946 → 26,982 (+36) | 13,739/7,003 → 13,757/7,012 | 1,197,672 → 1,199,840 |
| bear P-47 | 18,438 → 18,474 (+36) | 9,400/4,790 → 9,419/4,800 | 834,236 → 836,924 |
| wasp P-Uzi | 20,272 → 20,264 (−8) | 10,336/5,268 → 10,331/5,266 | 927,556 → 928,452 |
| falcon P-SCAR | 22,596 → 22,632 (+36) | 11,518/5,870 → 11,536/5,879 | 1,011,860 → 1,014,556 |
| marksman P-98 | 16,158 → 16,194 (+36) | 8,239/4,200 → 8,256/4,209 | 729,820 → 732,512 |
| longshot P-AWM | 21,448 → 21,484 (+36) | 10,936/5,571 → 10,954/5,580 | 938,076 → 940,768 |
| buzzsaw P-249 | 24,850 → 24,886 (+36) | 12,670/6,456 → 12,688/6,465 | 1,125,032 → 1,127,724 |
| ridge P-24 | 17,538 → 17,574 (+36) | 8,942/4,557 → 8,960/4,567 | 821,780 → 819,860 |
| kite P-SKS | 17,274 → 17,310 (+36) | 8,806/4,488 → 8,825/4,497 | 769,292 → 767,380 |
| hornet P-UMP | 18,190 → 18,182 (−8) | 9,273/4,726 → 9,269/4,723 | 840,996 → 841,364 |
| pump P-1897 | 10,074 → 10,110 (+36) | 5,136/2,618 → 5,154/2,627 | 447,420 → 450,112 |
| crossbow | 18,808 → 18,808 (+0) | 9,590/4,888 → 9,590/4,888 exact | 836,892 → 832,284 |

Sample LOD0 kul 232,592 → 232,900 (**+308 tris, +0.13%**; 9 guns
+36, wasp/hornet −8, crossbow +0). Shared kul **6,030,384 B, 53
files — exact pehle jaisa** (.import chhor kar naapa; koi naya
shared texture nahi, GunBoltWear flat hai). Bare AABB 11/12 exact
pehle jaisa; ridge width 0.118 → 0.120 (bolt stripe cylinder se
~1.2mm proud, jaan boojh kar taake groove parhay — grip/fore frac
exact, stand grip exact). Grip/fore frac sab exact.

## Verification

Harness `project/scripts/dev_v81cv_guns.gd` + scene (CT pattern,
12 sample guns, crossbow grip crop extra): armory, far side, top,
receiver/stock/mag/grip close, far receiver close, attach
bare/fitted/full, fitted close crop, shared-tex check, LOD attach
node, stand grip — **before aur after same camera, dono fails=0**
(logs/cv-before.log, cv-after.log, 146+146 shots). TEX ok=7–24,
null=0 sab. Stand rh_grip 0.050 sab, lh_fore 0.053 exact pehle
jaisa. Import clean, harness/import 0 SCRIPT ERROR. Sab 36 GLB
(12 LOD0 + 24 LOD) extensionsRequired=none, embedded images=0,
sab relative URI, GunBoltWear LOD1/LOD2 par bhi maujood (crossbow
par nahi — bolt geometry hai hi nahi). Screenshots:
`screenshots/v81cv-{before,after}-*.png`, compare 12:
`v81cv-compare-{12 guns}.png` — close crop dekh kar tasdeeq:
crossbow ribs spike khatam, grip face par grooves; crossbow/kite
scope par pura "TDM ARENA"; kite/bear/ridge bolt par groove+notch
wazeh, wear kinara qareeb se parhta hai; ridge decal pehle jaisa
pura, koi regression nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cv-content-check.pck` — pack mein
shared_tex/tex_magsteel, gun_crossbow_world, gun_kite_world,
gun_m4a1_world LOD maujood. PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Sirf is round se badli categories; baqi pehle jaisi. Bolt
wear/groove sudhaar hai lekin category jump nahi — un guns ka
score barqarar, +1 ka dawa nahi. Defect-fix wali jagah hi number
barha.

| gun | pehle | badlav | ab |
|---|---|---|---|
| crossbow | ~60 (CT) | grip ribs spike khatam (grip +1), scope decal pura (attachments +1) | **62%** |
| kite P-SKS | band (CT +1) | scope decal pura + bolt groove | **band mein +1** |
| viper/bear/falcon/marksman | 70/68/67/62 (CR) | bolt wear/groove — category wahi | **barqarar** |
| longshot/buzzsaw | 66/68 (CT) | bolt wear/groove — category wahi | **barqarar** |

Wasp/hornet/pump/ridge isi usool par barqarar (ridge decal pehle
bhi pura tha). Pilot band se oopar ka dawa nahi.

## Honest gaps

- Crossbow scope decal pura hai lekin chhota hai (sx 25.5mm,
  harf ~4mm) — zone ki hadd hai, is se bara ring/windage se
  katay ga. Kite par size theek hai.
- Bolt wear kinara sirf qareeb se parhta hai; door se groove hi
  nazar aata hai. Bear par selector lever groove ka aadha hissa
  chhupata hai (asal AK jaisa hi hai).
- Ridge bare AABB width +~2mm (0.118→0.120) bolt stripe ki wajah
  se — grip fit par asar nahi, stand check exact.
- Tris kul +308 sample par, lekin phone FPS test nahi hua, gate
  baqi. Crossbow tris pehle jaisay exact.
- Red-dot lens side se orange disc, mag qareeb se flat grey —
  puranay gaps barqarar.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. CU character files
  bhi working tree mein hain, is batch ke nahi.

## Agla qadam

CT ke teeno gaps band (grip ribs, chhoti scope decal, bolt
wear/groove). Agla ho to: red-dot lens / mag flat-grey material
round, ya phone touch/gyro/FPS gate — dono parent/Omer par.
