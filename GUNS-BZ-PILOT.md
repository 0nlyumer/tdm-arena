# Child BZ — Guns detailing system + pilot (P-47 bear, P-416 viper)

Date: 2026-12-12/13. BW plan Phase A+B. **Sirf 2 pilot guns** — baqi 16
nahi chhue, pilot gate pehle Omer ke paas. No commit/release/version.
Live Content12 barqarar. BY/BX concurrent thay, sab heavy runs sequential.

## Shared system (tools_src/build_guns_v36.py helpers — v37/v38/v40 sab
## yehi exec karte hain, batch guns ko system tayyar milega)

1. **Smooth shading + weighted normals** `finish()` mein: sab smooth,
   38° se tez kinara edge-split se flat, weighted-normal modifier.
   Faceted barrel/scope/suppressor khatam.
2. **Bevel segments 1 → 2–3** (bare parts 3, chhotay detail 1 tri-budget
   ke liye).
3. **1024 PBR texture system** `make_tex`: base-color + procedural
   **normal** (height→OpenGL, BX `bx_pbr.py` wala formula) +
   **roughness**, teeno ek height field se — wood grain/laminate,
   bakelite diamond checkering, polymer stipple, metal machining/
   scratch wear. `mat()` teeno maps link karta hai (GLB mein
   normalTexture + metallicRoughnessTexture verify).
4. **Part-wise UV scale** material se (wood 2.4 grain lambai ke saath,
   metal 5, polymer 6) — purana ×4 har jagah khatam.
5. **Engraving decal atlas** (`decal()` helper, own 5×7 font, P- naam):
   name/caliber/selector/serial/rail numbers/mag "30", dono sides,
   far side UV mirror taake text seedha parha jaye.
6. **Naye helpers:** `recess_panel`, `screw_torx`, `pin_domed`,
   `vent_hole` (rim+inset+andar barrel), `knurl_ring_x`, `picatinny`
   (trapezoid teeth + slot floor), `loft_x`/`loft_z` (gol superellipse
   cross-section stock/grip/handguard/cover), `mag_loft` (Catmull-Rom
   smooth curve, ribs radius-bump se — `mag_curve` ab yehi hai, sab
   builders ke mag smooth ho jayenge jab rebuild honge).
7. **Post-process** `tools_src/bz_postprocess.sh` (BX gate): gltf-transform
   jpeg q88 (decal atlas PNG rehta hai, alpha), dedup, prune.
   **Draco/meshopt/quantization/KTX2/WebP bilkul nahi.** Har GLB par
   `inspect` extensionsRequired=none + `validate` no errors verify.
   xatlas/trimesh/CC0 istemal nahi hue: tiling PBR ke liye box-UV hi
   sahi hai (xatlas 0–1 unwrap grain direction tor dega), LOD maujooda
   `make_lods.py` se node/material preserve karke bana, CC0 metal_plate
   ka pattern receiver par ghalat scale parhta — procedural hi rakha.

## Pilot guns

**P-47 bear:** lofted wood stock (cheek swell cross-section mein, panel
edge + groove scratch khatam), lofted handguard upper/lower, gol dust
cover loft, receiver recess dono taraf, eject recess frame, bakelite
grip loft + checker normal, smooth mag loft, tapered front-sight ears,
gas-block domed pin, decals dono taraf (AUTO SEMI/serial visible,
P-47 BEAR/7.62X39 far). Detail pass ke floating charge-knurl/sel-notch
far-side bug bhi theek (ab visible -Y par).
**P-416 viper:** lofted polymer stock + buttpad ribs, grip loft,
receiver recess + decals dono taraf, asal picatinny profile + rail
numbers, handguard loft + vent holes dono taraf, smooth mag loft.
Stock-hole through-rods (neechay lataktay thay) recess discs ban gaye.

## Numbers (measured)

| | bear before | bear after | viper before | viper after |
|---|---|---|---|---|
| Tris (total incl attach) | ~6.6k | **15,786** | ~13.9k | **23,898** |
| GLB size | 1.1 MB | **2.3 MB** | 1.3 MB | **1.6 MB** |
| Bare AABB | 0.887×0.299 | 0.888×0.306 | 0.902×0.302 | 0.902×0.299 |
| grip/fore frac | .303/.596 | **.303/.596 exact** | .285/.618 | **.285/.618 exact** |

LOD sirf pilot: bear 8,178 (51.8%) / 4,228 (26.8%), viper 12,353
(51.7%) / 6,378 (26.7%), attach node dono LOD par harness-verified.
Texture size warning: raw PNG export 8.4 MB/gun tha, quantize+JPEG se
2.3/1.6 MB. 18 guns par yehi system ≈ +15–20 MB pack — batch se pehle
shared texture set (tex_metal/poly/wood har GLB mein duplicate embed
hota hai) par faisla chahiye, warna size barhega.

## Verification

Harness `project/scripts/dev_v70bz_guns.gd` + scene: armory visible,
far side, top, receiver/stock/mag close crops, far receiver close,
attach bare/full, LOD nodes, stand grip — **before aur after same
camera, fails=0 dono**. Attach bare visible=[], full sab slots visible.
Stand rh_grip bear .051 / viper .049, lh_fore .053/.054. Import clean,
0 SCRIPT ERROR (logs/bz-import.log, bz-before/after.log).
Screenshots 40 + compare: `screenshots/v70bz-{before,after}-*.png`,
`v70bz-compare-{bear,viper}.png` (armory+receiver+stock before/after).

## Sakht rescore (BW rubric, close crop dekh kar)

| Category | bear 54→ | viper 55→ |
|---|---|---|
| Silhouette | 7 | 7 |
| Receiver | 6→7 | 5→6 |
| Screws/selector/charging | 6→7 | 5→7 |
| Rail slots | 4 | 6→8 |
| Mag ribs/curve | 6→7 | 5→7 |
| Stock/grip texture | 4→7 | 4→7 |
| Barrel/muzzle/sights | 5→6 | 6→7 |
| Surface/wear/engraving | 4→7 | 4→7 |
| Attachments fit | 6 | 6 |
| Held/lobby | 6→7 | 7 |
| **Total** | **54 → 65%** | **55 → 68%** |

PLAN-BW ka andaza (~65–70 pehla jump) pura hua, us se zyada dawa nahi.
75+ ke liye attachment detailing + receiver asal stamped geometry +
texture painting depth chahiye, procedural se 90+ mushkil hai.

## Honest gaps (gate par Omer ye dekhe)

- Recess panel ka andar ab bhi flat dark plate hai (viper upper khaas
  taur par) — frame/depth hai, stamped shape nahi.
- Decal font pixel-style hai, asal engraving jaisa nahi; viper far-side
  serial ka pehla harf mag-fence ke peechay chhupta hai.
- Wood grain ab bhi kuch regular/stripey hai qareeb se; laminate bands
  halke hain.
- Mag spine ribs bear par ab bhi scratchy lines hain; side rail ribs
  viper par slab hain (top picatinny asal hai).
- Attachments (scope/red dot/suppressor) khud detail nahi hue — sirf
  fit verify hai. Ye Phase C ka kaam hai.
- Godot import ne extracted texture files badal diye (jpg+png dono,
  LOD PNG embed ki wajah se) — commit scope parent tay kare.
- Phone touch/gyro/FPS test nahi hua. Baqi 16 guns bilkul nahi chhue.

## Agla qadam (Omer gate ke baad)

Pasand aaye to Phase C batches scores.csv priority se (ridge/hornet/
wasp pehle), har batch: yehi system + postprocess + LOD + close-crop
harness. Na pasand aaye to system adjust — 16 guns par galat system
nahi chalaya gaya, yehi pilot ka maqsad tha.
