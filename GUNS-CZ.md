# Child CZ — Guns next gaps: gol red dot + lens depth / mag wavy repeat / standalone scope decal

Date: 2026-12-13. CW ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
CY character concurrent tha — heavy runs (Blender/Godot) comm-based
process check se sequential chalaye, har heavy batch se pehle wait.

## Kya kiya (visible fix, tris ehtiyat)

Red-dot walay 5 guns rebuild (viper/bear/wasp detail_v40,
hornet/pistol detail_v41) + standalone red_dot/scope_2x/4x/8x/
ext_mag. Baqi guns untouched — mag texture shared replace se sab
mag guns par aik saath lagti hai. Pipeline wahi: builder/detail →
`bz_postprocess.sh` → `cb_shared_tex.py` (magsteel shared replace)
→ LOD regen (collapse 0.51/0.26) → LOD postprocess → externalize
`--discard` → import → harness.

1. **Gol red dot** — square box dot (12 tris) ki jagah 10-gon
   cylinder dot (r 1.7mm in-gun / 1.8mm standalone). Front close
   crop mein ab saaf gol laal dot, square kinara khatam.
2. **Lens depth** — flat ruby disc ki jagah convex lens loft
   (base → bulge → chhota front cap, shoulder slope par coated
   highlight parhta hai), ring peechay step par taake annulus
   depth banay, `GunLensDot` rough 0.12→0.07 / metallic
   0.25→0.38 (coated sheen). Front extent exact pehle jaisa
   (in-gun cx+0.030·scale, standalone 0.0415). Tris: dot +24,
   lens +12, ring/rear verts 24→20/18 karke **net −24/gun**.
3. **Mag wavy repeat khatam** — `tex_magsteel` band phase se
   low-freq warp hataya (band kinare lehratay thay), band seedha;
   zor blotch se badalta hai (amp 0.62+0.55·lo) taake
   print-repeat na parhay; groove/ridge naram (−0.34→−0.26 /
   +0.30→+0.22) aur normal strength 2.6→2.2 taake geometry
   ribs se double bump na banay. Shared replace, tris +0.
4. **Standalone scope decal** — pehle decal mag-ring knurl ke
   peechay chhupta tha (2x par sirf "A" parhta tha, before crop
   mein wazeh). Mag ring eyecup se chipka + patla (w 0.016→
   0.012), turret/windage halka aagay (tx = length×0.07, asal
   scopes jaisa), windage cap r 0.0135→0.012. Decal zone ab
   mag-ring se windage cap tak saaf: **2x 20→24.8mm,
   4x 32→47.6mm, 8x 42→52mm**, teeno par pura "TDM ARENA"
   saaf parhta hai. AABB/mount bases exact pehle jaisay, tris +0.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,994 → 26,970 (−24) | 13,762/7,015 → 13,751/7,007 | 1,201,108 → 1,201,060 |
| bear P-47 | 18,486 → 18,462 (−24) | 9,425/4,803 → 9,413/4,797 | 838,480 → 838,428 |
| wasp P-Uzi | 20,276 → 20,252 (−24) | 10,338/5,269 → 10,326/5,262 | 929,356 → 930,344 |
| hornet P-UMP | 18,194 → 18,170 (−24) | 9,274/4,726 → 9,263/4,720 | 842,628 → 842,576 |
| pistol P-92 | 10,936 → 10,912 (−24) | 5,575/2,840 → 5,562/2,834 | 512,056 → 510,984 |
| attach red_dot | 2,002 → 1,978 (−24) | — | 103,416 → 103,240 |
| attach scope_2x | 4,298 → 4,298 | — | 202,040 → 197,560 |
| attach scope_4x | 4,298 → 4,298 | — | 202,048 → 197,568 |
| attach scope_8x | 4,298 → 4,298 | — | 202,036 → 197,552 |
| attach ext_mag | 812 → 812 | — | 30,620 → 30,620 exact |

Rebuild sample LOD0 kul **−120 tris** (5 guns × −24), attach
−24, scope/ext_mag +0. Shared kul 6,014,590 →
**5,984,706 B (−29,884)**, 53 files exact pehle jitni
(tex_magsteel 78,285→75,063, normal 146,724→125,754,
rough 106,499→100,807). Bare/attach AABB harness mein exact
pehle jaisa (ARMORY/ATTACH/LOD/STANDALONE lines before/after
diff khali), grip/fore frac exact.

## Verification

Harness `project/scripts/dev_v83cz_guns.gd` + scene (CW pattern,
13 sample guns, standalone red-dot front + ext_mag + scope
2x/4x/8x extra): armory, far side, top, receiver/stock/mag/grip
close, far receiver close, attach bare/fitted/full, fitted close
crop, shared-tex check, LOD attach node, stand grip — **before
aur after same camera, dono fails=0** (logs/cz-before.log,
cz-after.log, 163+163 shots). TEX ok/null pehle jaisa exact
(null=0 sab). Stand rh_grip 0.050 sab, lh_fore 0.053 exact
(pistol lh_fore 0.302→0.312 animation variance, rh/fore_dist
exact). Import clean, harness/import 0 SCRIPT ERROR. Sab 20 GLB
(5 LOD0 + 10 LOD + 5 attach) extensionsRequired=none, embedded
images=0, sab relative URI. Screenshots:
`screenshots/v83cz-{before,after}-*.png`, compare 13 guns +
standalone: `v83cz-compare-{13 guns,standalone}.png` — close
crop dekh kar tasdeeq: dot gol, lens shoulder par highlight +
ring step depth; mag band seedha aur naram (ext_mag/bear);
scope_2x/4x par pura "TDM ARENA" (pehle 2x par sirf "A").

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cz-content-check.pck` — pack mein
shared_tex, attach_scope_2x, attach_red_dot maujood. PCK delete,
Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Material/defect fix par +1 ka dawa nahi — category wahi rehti
hai. Standalone attach sudhaar gun score band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| bear P-47 | 69 (CW) | gol dot + lens depth + mag band seedha | **69% barqarar** |
| crossbow | 63 (CW) | is round mein untouched (mag hai hi nahi) | **63% barqarar** |
| viper/falcon/marksman | 70/67/62 (CR) | viper gol dot/lens/mag; baqi sirf shared mag | **barqarar** |
| longshot/buzzsaw | 66/68 (CT) | sirf shared mag texture | **barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Lens ab convex shoulder + highlight deta hai lekin asal
  coated glass ka reflection/depth ab bhi nahi — gehra ruby
  hi hai, pehle se behtar.
- Mag geometry ribs ab bhi band jaisi parhti hain (asal mag
  ribs hain bhi); texture wavy repeat khatam hai lekin band
  har mag par rib se exact align nahi hota.
- Standalone scope turret halka aagay hai (decal zone ke liye);
  8x par mag ring ring-band ke qareeb hai, close crop mein
  squeezed parh sakta hai.
- Tris kul −144 rebuild sample par, lekin phone FPS test nahi
  hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. CY character
  files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

CW ke chaaron gaps band (gol dot, lens depth, mag wavy repeat,
standalone scope decal). Agla ho to: phone touch/gyro/FPS gate,
ya in-gun scope lens depth (standalone jaisa) — dono
parent/Omer par.
