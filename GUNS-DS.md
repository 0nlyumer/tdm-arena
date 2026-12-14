# Child DS — Guns DN gaps: lens stripes/glint, side-knob knurl, parallax far verify

Date: 2026-12-13. DN ke honest gaps par round. No commit/release/version.
Live APK v5.10.0 / Content14 barqarar (export-pack sirf /tmp check, phir delete).
Character DR concurrent tha — heavy runs (Blender/Godot) process-check
(`pgrep -x blender|godot`) se sequential; aik after-import DR import se
overlap par timeout hua, fresh import phir clean (0 SCRIPT ERROR).

## Kya kiya (visible fix, tris net 0)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched, exact pehle jaisay. Pipeline wahi: builder/detail →
`bz_postprocess.sh` → shared externalize `--discard` (shared set
exact pehle jaisa, koi texture nahi badla) → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ import → harness.

1. **Lens cap stripes khatam, glint wazeh** — before objclose mein
   objective lens grey vertical-striped mirror disc tha, glint
   ghayb. Wajah material thi: GunLensDark metal 0.65/rough 0.05
   environment reflection ko stripes mein torta tha. Ab metal
   0.30, rough 0.16, gehra neela base + halki coated emission —
   cap asal coated glass parhta hai. Objective ring ke andar
   dark inner sleeve (0.965 r_obj, GunDetailDark) — ring tunnel
   ki textured stripes bhi khatam, recess depth aur gehra.
   Glint ribbon cap ke andar laya (rho 0.69→0.60, core chaura
   0.052→0.068, span 1.48→1.35, theta oopar-left), emission
   core 0.10→0.20 / halo 0.035→0.07 — crescent ab har front
   crop mein saaf, proud wahi 0.08/0.20mm, tris wahi. Red-dot
   lens bhi metal 0.62→0.35 (ruby cap stripes naram).
2. **Side-knob knurl detail** — naya `knob_y` helper: windage
   caps (dono taraf) aur parallax ab plain flat disc nahi —
   alternating-radius 11 knurl daant (seg22), outer bevel step
   ring (0.84r), saaf flat cap. Naya untextured `GunMetalKnob`
   material (cap face par box-UV stripes theen; naam mein Metal
   hai, skin role wahi accent). Outer face aur max radius exact
   pehle jaisay — AABB harness mein exact. Parallax radius halka
   bara (11→11.5/12mm) taake far side layered step parhay.
3. **Parallax far-side only verify + improve** — before/after
   near crop: near side sirf windage knob, decal pura
   "TDM ARENA", parallax crescent kahin nahi. Far crop: pehle
   kaala flat disc background mein ghula tha, ab knurl kinara +
   bevel step + halka bara radius — pura gol knob layered
   parhta hai. Teeno scope sites (standalone/v37/v40) aik jaisay.
4. **Item-4 defect (before close crops se)** — top defect lens
   stripes/glint ghayb (item 1) aur flat side knobs (item 2)
   thay. Teesra wazeh: turret cap top face textured mottled
   stripes, index tick ghayb — cap ab GunMetalKnob saaf face,
   seg 18→19, tick chaura (3→4mm, lambai 12→14mm); red-dot
   turret bhi wahi material. Doosra note front ring band ka
   bell intersection scallop (jagged kinara) — is round mein
   nahi chhua, honest gap mein hai.
5. **Funding chhupay caps se, net 0** — kharch har scope site:
   knob knurl +196 (3 knob, capped-cylinder ngon math 4v−4),
   inner sleeve +56, turret cap seg +4 = +256. Bachat sirf
   hamesha-chhupay caps se: scope tube open −52, bell loft
   caps none −56, recess/eyecup/rear-lens sirf visible cap
   (`cyl_x_cap1`) −24/−20/−20, turret open −40, windage tube
   open −20 = −256. **Net 0 tris har gun/attach.** Koi visible
   segment kam nahi hua.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,203,308 → 1,202,196 |
| bear P-47 | 18,314 → 18,314 (0) | 9,337/4,759 exact | 836,504 → 835,392 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,180 → 930,064 |
| falcon P-SCAR | 22,624 → 22,624 (0) | 11,534/5,877 exact | 1,016,340 → 1,014,196 |
| marksman P-98 | 16,170 → 16,170 (0) | 8,244/4,203 → 8,243/4,203 | 732,060 → 729,912 |
| longshot P-AWM | 21,420 → 21,420 (0) | 10,921/5,566 exact | 945,460 → 943,320 |
| buzzsaw P-249 | 24,862 → 24,862 (0) | 12,676/6,460 → 12,676/6,459 | 1,127,344 → 1,125,200 |
| ridge P-24 | 17,530 → 17,530 (0) | 8,938/4,556 exact | 825,336 → 823,196 |
| kite P-SKS | 17,246 → 17,246 (0) | 8,792/4,481 exact | 773,216 → 771,076 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 exact | 843,504 → 842,392 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 511,928 → 510,812 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,784 (0) | 9,578/4,882 → 9,577/4,882 | 836,488 → 834,340 |
| attach red_dot | 1,966 → 1,966 (0) | — | 103,672 → 103,948 |
| attach scope_2x | 4,274 → 4,274 (0) | — | 201,696 → 200,308 |
| attach scope_4x/8x | 4,274 → 4,274 (0) | — | 197,216/197,076 → 195,828/195,692 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 + attach kul **0 tris delta** (LOD decimate variance kul −3:
marksman LOD1, buzzsaw LOD2, crossbow LOD1 har aik −1). Shared kul
**5,999,830 B exact**, 53 files (koi texture nahi badla). Bare/
attach/standalone AABB harness mein exact pehle jaisa, grip rh
0.050 sab exact; harness diff sirf pistol lh_fore 0.290→0.288
(animation variance, pehle bhi thi).

## Verification

Harness `project/scripts/dev_v88ds_guns.gd` + scene (DN pattern,
13 sample guns, standalone red-dot/ext_mag/scope 2x/4x/8x):
armory, far side, top, receiver/stock/mag/grip close, far
receiver close, attach bare/fitted/full, fitted close crop,
objective-below, parallax near/far, turret-top, 2x band,
red-dot turret-top/dot close crops, shared-tex check, LOD
attach node, stand grip — **before aur after same camera, dono
fails=0, 130+130 PASS** (logs/ds-before.log, ds-after.log,
187+187 shots). TEX ok/null pehle jaisa exact (null=0 sab).
Import clean, 0 SCRIPT ERROR. Sab 40 rebuild GLB (12 LOD0 +
24 LOD + 4 attach) extensionsRequired=none, embedded images=0,
sab relative shared URI. Screenshots:
`screenshots/v88ds-{before,after}-*.png`, compare 13 guns +
standalone: `v88ds-compare-{13 guns,standalone}.png` — close
crop dekh kar tasdeeq: lens gehra neela coated, stripes khatam,
glint crescent wazeh, sleeve tunnel dark, windage/parallax
knurl kinara + bevel step, near side parallax nahi decal pura,
far parallax layered gol knob, turret cap face saaf; scope_4x/8x
aur ext_mag pehle jaisay siwaye lens/knob sudhaar ke.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ds-content-check.pck` — pack
188,121,232 B, shared_tex 106 entries, tex_bakelite maujood.
PCK delete, Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Lens/knob/parallax fix par +1 ka dawa nahi — category wahi
rehti hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DN) | lens/glint, turret cap saaf | **70% barqarar** |
| bear P-47 | 69 (DN) | lens/glint | **69% barqarar** |
| falcon P-SCAR | 67 (DN) | lens coated, knob knurl | **67% barqarar** |
| buzzsaw P-249 | 68 (DN) | lens coated, knob knurl | **68% barqarar** |
| longshot P-AWM | 66 (DN) | lens coated, knob knurl | **66% barqarar** |
| marksman P-98 | 62 (DN) | lens coated, knob knurl | **62% barqarar** |
| crossbow | 63 (DN) | lens coated, knob knurl | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Glint ab wazeh hai lekin qareeb se painted cyan crescent hi
  parhta hai (asal refraction/env probe nahi) — pehle ghayb tha,
  ab halka sticker jaisa; door se phone par test nahi hua.
- Front ring band ka bell intersection scallop (jagged kinara,
  parallax/turrettop crop) baqi hai — band bell slope par baitha
  hai, asal fix ring position/collar hai, mount fit risk ke
  saath aglay round ka candidate.
- Knob cap face ab bhi saada hai — knurl kinara aur bevel step
  hai lekin cap par tick/numbering detail nahi. Red-dot battery
  cap side discs bhi flat hain (scope knobs hi is round thay).
- Funding chhupay caps se hai: tube/turret/windage open tubes,
  bell loft bina caps, recess/eyecup/rear-lens aik cap — sab
  andar chhupay, lekin extreme angle par tunnel andar se khokhla
  parh sakta hai. Close crop mein wazeh nahi.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan
  extracted `gun_*_tex_*.png` files import se badli hain (purana
  gap) — commit scope parent tay kare. Character DR files bhi
  working tree mein hain, is batch ke nahi.

## Agla qadam

DN ke chaaron gaps band (lens stripes + glint, side-knob flat
discs, parallax far read, turret cap face defect). Agla ho to:
ring band scallop/collar, knob cap tick detail, mag spine
detail boxes, ya phone touch/gyro/FPS gate — sab parent/Omer par.
