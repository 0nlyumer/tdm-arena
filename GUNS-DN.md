# Child DN — Guns next gaps: objective ring/parallax crescent, 2x band tuck, funding restore

Date: 2026-12-13. DM ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
Character DL/DO/DP/DQ/DR concurrent thay — heavy runs (Blender/Godot)
process-check (`pgrep -x blender|godot`) se sequential chalaye; aik
import DM-state par DL harness ke saath overlap hua tha (shuru mein,
phir ehtiyat), baqi sab gap mein.

## Kya kiya (visible fix, tris net 0)

12 lens-wali guns rebuild (viper/bear/wasp/falcon detail_v40,
marksman/longshot/buzzsaw/ridge/kite/hornet/pistol/crossbow
detail_v41) + standalone red_dot/scope_2x/4x/8x. Pump aur ext_mag
untouched, exact pehle jaisay. Pipeline wahi: builder/detail →
`bz_postprocess.sh` → shared externalize `--discard` (shared set
exact pehle jaisa, koi texture nahi badla) → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ import → harness.

1. **Objective ring + parallax crescent (root cause mila)** —
   before close crop mein objective front ek flat striped disc tha
   aur 2x parallax bell mein kata hua crescent parhta tha. Wajah:
   `scope_obj_ring` cap wala cylinder tha, us ka front cap lens,
   recess aur glint teeno ko dhak deta tha. Ab naya `cyl_x_open`
   helper (open tube, side-only tris): ring 24 capped (92 tris) →
   28 open (56), recess 24→28, bell loft seg 24→28, lens loft
   seg 18→20 — front par ab asal recess depth, neela lens kinara
   aur glint nazar aata hai, ring lower-edge faceting kam.
   Parallax near-side bell se hata kar **far-side turret-x** par
   (asal scope layout: windage near, parallax far, elevation
   oopar), verts 15→19, outer cap AABB width ke andar exact —
   near side saaf, far crop mein pura gol knob layered cap ke
   saath. Teeno scope sites (standalone/v37/v40) aik jaisay.
2. **2x band tuck khatam, decal/AABB exact** — band ko aagay
   karna decal 26.2mm torta tha, is liye ulta: sirf scope_2x mag
   knurl ring peechay + patla (centre −34.5→−36mm, w 12→10mm).
   Band rear kinara −32mm, mag ring front −31mm — **3.5mm tuck
   ki jagah 1mm saaf gap**, knurl daant puray nazar, visible mag
   ring pehle jitna hi (eyecup se bahar wala hissa wahi), band
   pura 14mm ubhra, decal zone formula se **26.2mm exact**,
   AABB harness mein exact (0.169×0.074×0.060).
3. **Funding tradeoff verify + restore** — before close crops ne
   saaf dikhaya: red-dot turret 12-gon top par wazeh polygon,
   dot 7-gon wazeh heptagon, scope turret-cap 16 halka polygon,
   parallax 15-gon kinara parhta tha. Sab restore: red-dot
   turret 12→16, dot 7→10, lens ring 18→19; scope turret-cap
   16→18, parallax 15→19 (item 1 mein). Funding har site exact
   aur is dafa chhupi hui jagah se: red-dot par mount screw
   heads 16→12 verts (3.2mm, cross slot dhakta hai, −32);
   scope par ring cap bachat (−36) + windage cylinder 20→12
   (caps/tube ke peechay, sirf 1mm sliver dikhta hai, −32) +
   turret cylinder 24→22 (knurl daant dhaktay hain, −8).
   Kharch scope +76, red-dot +32. **Net 0 tris har gun/attach.**
4. **Item-4 defect** — before close crops ka sab se wazeh defect
   capped objective disc tha (item 1 mein band, lens/glint pehle
   nazar hi nahi aatay thay). Doosra note: side knob discs plain
   flat hain, knurl/cap detail nahi — scope creep rok kar is
   round mein nahi chhua, honest gap mein darj hai.

## Numbers (measured)

| gun/attach | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,974 → 26,974 (0) | 13,752/7,009 exact | 1,203,544 → 1,203,308 |
| bear P-47 | 18,314 → 18,314 (0) | 9,338/4,759 → 9,337/4,759 | 836,740 → 836,504 |
| wasp P-Uzi | 20,200 → 20,200 (0) | 10,300/5,248 exact | 931,420 → 931,180 |
| falcon P-SCAR | 22,624 → 22,624 (0) | 11,534/5,877 exact | 1,016,804 → 1,016,340 |
| marksman P-98 | 16,170 → 16,170 (0) | 8,244/4,203 exact | 732,588 → 732,060 |
| longshot P-AWM | 21,420 → 21,420 (0) | 10,921/5,566 exact | 945,988 → 945,460 |
| buzzsaw P-249 | 24,862 → 24,862 (0) | 12,676/6,459 → 12,676/6,460 | 1,127,808 → 1,127,344 |
| ridge P-24 | 17,530 → 17,530 (0) | 8,938/4,556 exact | 825,800 → 825,336 |
| kite P-SKS | 17,246 → 17,246 (0) | 8,792/4,481 exact | 773,680 → 773,216 |
| hornet P-UMP | 18,118 → 18,118 (0) | 9,238/4,706 exact | 843,744 → 843,504 |
| pistol P-92 | 10,880 → 10,880 (0) | 5,546/2,825 exact | 512,168 → 511,928 |
| pump P-1897 | 10,110 → 10,110 (untouched) | 5,154/2,627 exact | 450,124 exact |
| crossbow | 18,784 → 18,784 (0) | 9,578/4,882 exact | 836,952 → 836,488 |
| attach red_dot | 1,966 → 1,966 (0) | — | 103,908 → 103,672 |
| attach scope_2x | 4,274 → 4,274 (0) | — | 197,612 → 201,696 |
| attach scope_4x/8x | 4,274 → 4,274 (0) | — | 197,620/197,604 → 197,216/197,076 |
| attach ext_mag | 820 → 820 (untouched) | — | 31,724 exact |

LOD0 + attach kul **0 tris delta** (LOD decimate variance kul 0:
bear LOD1 −1, buzzsaw LOD2 +1). Shared kul **5,999,830 B exact**,
53 files (koi texture nahi badla). Scope_2x GLB +4,084 B bara
(vertex dedup farq, tris exact) — baqi sab chhotay. Bare/attach/
standalone AABB harness mein exact pehle jaisa, grip rh 0.050 sab
exact; harness diff sirf pistol lh_fore 0.283→0.294 (animation
variance, pehle bhi thi).

## Verification

Harness `project/scripts/dev_v88dn_guns.gd` + scene (DM pattern +
naye standalone objective-below, parallax near/far, turret-top,
2x band, red-dot turret-top/dot close crops, 13 sample guns,
standalone red-dot/ext_mag/scope 2x/4x/8x): armory, far side,
top, receiver/stock/mag/grip close, far receiver close, attach
bare/fitted/full, fitted close crop, shared-tex check, LOD
attach node, stand grip — **before aur after same camera, dono
fails=0, 130+130 PASS** (logs/dn-before.log, dn-after.log,
187+187 shots). TEX ok/null pehle jaisa exact (null=0 sab).
Import clean dono dafo, 0 SCRIPT ERROR. Sab 40 rebuild GLB
(12 LOD0 + 24 LOD + 4 attach) extensionsRequired=none, embedded
images=0, sab relative shared URI. Screenshots:
`screenshots/v88dn-{before,after}-*.png`, compare 13 guns +
standalone: `v88dn-compare-{13 guns,standalone}.png` — close
crop dekh kar tasdeeq: objective recess/lens/glint ab nazar,
ring kinara gol, parallax crescent khatam (near saaf, far pura
knob), 2x band/mag gap saaf aur decal pura "TDM ARENA",
red-dot turret/dot gol, turret-cap smooth; scope_4x/8x aur
ext_mag pehle jaisay siwaye objective/parallax sudhaar ke.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/dn-content-check.pck` — pack mein
shared_tex 53 entries, tex_bakelite maujood. PCK delete,
Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Objective/parallax/band/segment fix par +1 ka dawa nahi —
category wahi rehti hai. Standalone attach sudhaar gun score
band nahi badalta.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (DM) | turret16, dot10, ring19 | **70% barqarar** |
| bear P-47 | 69 (DM) | turret16, dot10 | **69% barqarar** |
| falcon P-SCAR | 67 (DM) | open objective, parallax far | **67% barqarar** |
| buzzsaw P-249 | 68 (DM) | open objective, parallax far | **68% barqarar** |
| longshot P-AWM | 66 (DM) | open objective, parallax far | **66% barqarar** |
| marksman P-98 | 62 (DM) | open objective, parallax far | **62% barqarar** |
| crossbow | 63 (DM) | open objective, parallax far | **63% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Objective lens cap par box-UV ki vertical stripes ab bhi
  parhti hain (objclose crop) — lens asal glass nahi, glint
  painted arc ribbon hi hai (env probe nahi). Door se shimmer
  phone par test nahi hua.
- Side knob discs (windage/parallax) plain flat hain — knurl
  daant ya cap detail nahi, qareeb se saada parhtay hain.
  Item-4 ka doosra defect, aglay round ka candidate.
- Funding is dafa chhupi jagah se hai lekin asal gol nahi:
  windage cylinder 12-vert (sliver), turret cylinder 22-vert
  (knurl dhaka), red-dot screw heads 12-vert (3.2mm) — close
  crop mein wazeh faceting nahi, lekin tradeoff maujood hai.
- Parallax ab sirf far side hai — near/armory side se scope par
  sirf windage disc dikhta hai (asal layout, lekin pehle se
  mukhtalif read; Omer ko pasand na aaye to wapas ho sakta hai).
- Scope_2x GLB +4,084 B (vertex dedup), tris net 0 lekin pack
  size halka bara. Phone FPS test nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap) — commit scope parent tay kare. Character rounds
  ki files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

DM ke chaaron gaps band (objective faceting + parallax crescent,
2x band tuck, funding tradeoff restore, capped-objective
defect). Agla ho to: side-knob knurl detail, lens cap UV
stripes, mag spine detail boxes, ya phone touch/gyro/FPS gate —
sab parent/Omer par.
