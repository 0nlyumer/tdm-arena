# Child CB — Guns P0 batch (ridge P-24, hornet P-UMP, wasp P-Uzi)

Date: 2026-12-13. BZ pilot system se Phase C pehla batch (PLAN-BW P0:
ridge/hornet/wasp). **Note:** task mein P-number ghalat jure thay
("ridge P-686, wasp P-92" — P-686=twin, P-92=pistol hai); codename +
PLAN-BW/BZ "ridge/hornet/wasp pehle" par chala. No commit/release/
version. Live Content12 barqarar. CA character concurrent tha — sab
heavy runs (Blender/Godot) sequential, CA ke process khatam honay ka
intezar karke.

## Shared texture set — faisla + implementation (pack size control)

BZ warning ka hal: **ek shared texture set, har GLB mein sirf relative
URI, embedded duplicate khatam.**

- `project/assets/models_v03/shared_tex/` — 20 files (10 texture ×
  base/normal/rough + 2 decal atlas), kul **2.47 MB ek dafa**.
  metal/poly/wood/bakelite/stockgrey/magsteel + decal atlas (bz) +
  decal atlas_cb.
- Tool `tools_src/cb_shared_tex.py`: GLB embedded images nikaal kar
  shared folder mein, image URI `shared_tex/tex_*.jpg`, BIN repack.
  Same name + mukhtalif bytes = sakht error (shared set ek hi sach) —
  metal/poly bytes pilot aur batch mein byte-identical nikle, verify.
- LOD (models_v10) `--discard` mode: scaled embedded bytes phenk kar
  `../models_v03/shared_tex/...` reference — LOD texture bhi pack
  mein dohra nahi, GPU mipmaps distance sambhalte hain.
- Pilot bear/viper GLB+LOD bhi externalize kiye (geometry haath nahi
  lagaya, sirf texture URI) — BZ harness dobara fails=0.
- Godot pehle scratch test se verify: external URI import + load par
  albedo/normal/rough sab resolve. Shared `.import` mein
  `mipmaps/generate=true` lazmi flip kiya (external jpg default false
  aata hai, embedded extracted true tha) — nayi shared file aaye to
  ye step dobara.
- Decal atlas do: "bz" pilot (UV baked, haath nahi), "cb" batch +
  aane wali sab guns ke naam/caliber/selector pehle se (falcon…
  crossbow) — har batch par naya atlas nahi. Atlas badle to shared
  file replace + us atlas ki sab guns ek hi round mein rebuild.
- Pipeline har gun: builder → `bz_postprocess.sh` (jpeg q88, dedup,
  prune; magsteel pattern add) → `cb_shared_tex.py` → LOD regen →
  LOD externalize --discard → import (mipmaps check) → harness.

### Size hisaab (measured bytes, LOD0+LOD1+LOD2)

| Gun | pehle (embedded) | ab (geometry only) |
|---|---|---|
| ridge | 1,970,508 | 1,206,644 |
| hornet | 1,832,464 | 1,370,692 |
| wasp | 1,721,492 | 1,616,228 |
| bear (pilot) | 3,355,352 | 1,321,880 |
| viper (pilot) | 2,841,088 | 2,037,808 |
| **5 guns kul** | **11,720,904** | **7,553,252 + shared 2,473,440 = 10,026,692** |

Detailing bohat barhi (tris ~2×) phir bhi kul **~1.7 MB kam**. Aage
har gun sirf geometry add karegi (~0.6–0.9 MB LOD0); shared set sirf
naye material kind par barhega (tan/green/walnut ≈ +0.35 MB/set).
18 guns par embedded wala rasta ≈ +15–20 MB tha (BZ andaza), shared
rasta ≈ 3.5–4.5 MB kul texture.

## Batch guns — kya kiya

System extensions: GunMetalMid + GunMagSteel ko shared PBR (flat grey
slab khatam), tex_stockgrey stipple kind, decal font W/Z/J/Q glyph
(pehle "P-UZI WASP" se Z/W gayab thay — close crop mein pakra, fix),
v41 detail screw/pin BZ torx/domed helpers par.

**Ridge P-24:** loft stock (cheek swell) + loft cheek riser + loft
forend, stipple recess panels, receiver recess dono taraf, eject port
**visible -Y par** recess frame + bolt body/extractor (pehle far side
tha), asal picatinny + rail numbers, swept bolt stem + flattened ball
+ shroud ribs + cocking pin, tapered fluted barrel + knurled thread
cap, loft grip palm swell, floorplate recess/ribs, ext-mag loft,
bipod joints/rings, decals dono taraf (P-24 RIDGE / 7.62 NATO /
SAFE FIRE / serial).
**Hornet P-UMP:** receiver recess panels dono taraf (sab se bara flat
slab tha), asal picatinny + numbers, eject recess frame, loft
handguard + vent holes (rim+inset) dono taraf, bottom picatinny,
loft grip + recess panels, mag/ext-mag loft ribs + "25"/"35" decal,
loft buttplate/struts, hinge recess + domed pin, gol charging knob,
rear drum knurl, decals (P-UMP HORNET / 45 ACP / SAFE SEMI AUTO).
**Wasp P-Uzi:** loft top cover, stamped channel recess dono taraf,
eject recess frame + bolt groove, knurl barrel nut (asal daant),
loft grip + recess panels + panel screws, mag/ext-mag loft, loft
fore panel + recess, loft buttplate, gol cocking knob, decals
(P-UZI WASP / 9X19 / SAFE AUTO / serial).

## Numbers (measured)

| | ridge | hornet | wasp |
|---|---|---|---|
| Tris pehle → ab | 6,644 → **13,314** | 8,020 → **15,450** | 6,856 → **18,020** |
| LOD1 / LOD2 | 6,945 / 3,616 | 8,093 / 4,232 | 9,269 / 4,766 |
| GLB (geometry) | 581 KB | 664 KB | 783 KB |
| Bare AABB lambai | 1.096 **exact** | 0.701 **exact** | 0.468 **exact** |
| grip/fore frac | .30/.56 exact | .33/.65 exact | .317/.61 exact |

AABB height ridge 0.197→0.207 (cheek loft + grip cap), hornet width
0.110→0.115 (charging knob gol), wasp height −1mm. Stand rh_grip
ridge .050 / hornet .049 / wasp .051 — pehle jaisa.

## Verification

Harness `project/scripts/dev_v71cb_guns.gd` + scene (BZ pattern):
armory, far side, top, receiver/stock/mag close, far receiver close,
attach bare/full, shared-tex material check (albedo resolve lazmi),
LOD attach node, stand grip — **before aur after same camera,
fails=0 dono** (logs/cb-before.log, cb-after2.log). Pilot BZ harness
externalize ke baad bhi fails=0 (logs/cb-pilotcheck.log). Import
clean, 0 SCRIPT ERROR. Sab GLB `inspect` extensionsRequired=none +
`validate` no errors. Screenshots 63 + compare:
`screenshots/v71cb-{before,after}-*.png`, `v71cb-compare-{ridge,
hornet,wasp}.png`.

## Sakht rescore (BW rubric, close crop dekh kar)

| Category | ridge 40→ | hornet 45→ | wasp 50→ |
|---|---|---|---|
| Silhouette | 6 | 6 | 6 |
| Receiver | 3→6 | 4→6 | 5→7 |
| Screws/selector/charging | 3→6 | 4→6 | 6→7 |
| Rail slots | 4→7 | 5→8 | 4 |
| Mag ribs/curve | 3→5 | 3→6 | 4→6 |
| Stock/grip texture | 3→6 | 3→6 | 4→6 |
| Barrel/muzzle/sights | 4→6 | 4→6 | 5→7 |
| Surface/wear/engraving | 4→6 | 4→7 | 4→7 |
| Attachments fit | 5→6 | 5→6 | 5→6 |
| Held/lobby | 5→6 | 7 | 7 |
| **Total** | **40 → 60%** | **45 → 64%** | **50 → 63%** |

Pilot (65/68) se neeche imaandari se — ye teeno pehle bohat kamzor
thay, ek round mein pilot level ka dawa nahi.

## Honest gaps

- Recess panel andar ab bhi flat plate hai (frame/depth hai, stamped
  shape nahi) — BZ wala gap barqarar.
- Ridge stock stipple diamond pattern qareeb se kuch regular/woven
  parhta hai; bolt body silver bar zyada chamakta hai; trigger guard
  ab bhi L-shape boxes hai.
- Hornet mag bohat kaala hai, loft ribs qareeb se halke parhte hain;
  vent holes rim ke bawajood kaalay dots lagte hain.
- Wasp wire stock struts ab bhi patli rods hain; fore panel recess
  slab-ish hai; mag "25" decal squished hai.
- Decal font pixel-style hai (BZ gap), attachments khud detail nahi
  hue — sirf fit verify. Phase C attachment round baqi.
- Purani extracted texture files (`gun_*_world_tex_*.png/jpg` GLB ke
  saath) ab orphan hain — delete nahi kiye, commit scope parent tay
  kare. Shared_tex asal source hai.
- Content pack export test nahi kiya (release parent ka kaam) —
  external URI Godot import/load mein verify hai, PCK export par
  shared_tex dependency shamil hona chahiye, release se pehle ek
  export-pack check lazmi.
- Phone touch/gyro/FPS test nahi hua. Baqi 13 guns nahi chhue.

## Agla qadam

P1 batch (buzzsaw/longshot/falcon/marksman/kite/pump/twin/pistol)
yehi pipeline se; har naye material kind (tan/green/walnut) par
shared set mein ek set add, mipmaps flip yaad rakhna.
