# Child CR — Guns next gaps: recess inner / eject bolt / eyecup+decal / falcon mag

Date: 2026-12-13. CM ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
CQ character concurrent tha — heavy runs (Blender/Godot) process dekh
kar sequential chalaye; aik Godot import CQ ke run ke darmiyan shuru
ho gaya tha, koi OOM nahi, import clean.

## Kya kiya (material asal fix, tris ehtiyat)

Masla geometry ka nahi, material ka tha: recess inner `GunDetailDark`
(0.006) kaala slot, eject bolt textured `GunSteelBright` metallic 0.9
honay se kaala, eyecup `GunRubber` (0.05) grey, falcon mag
`tex_magsteel` tan ke muqablay kaala. Teen naye flat materials
(`setup_mats`, v36 — sab builders ko miltay hain):

1. **Recess inner** `GunRecessInner` (0.034,0.036,0.040, rough 0.62,
   metallic 0.35) — `recess_panel` default inner ab ye hai; grip
   recess explicit inner bhi yehi. Eject frame inner jaan boojh kar
   kaala rakha (port asal mein gehra hota hai, silver bolt us par
   contrast karta hai). Stepped depth geometry CM wali barqarar.
2. **Eject bolt** `GunBoltSilver` flat (0.21,0.22,0.23, rough 0.38,
   metallic 0.25) — bolt_carrier/bolt_face/eject_bolt sab builders
   (v36/v37/v38/v40) mein. Viper par port mein bolt tha hi nahi,
   silver bolt box jora (+12 tris, kul round ka wahid geometry izafa).
3. **Scope eyecup** `GunEyecup` (0.013, rough 0.96) — v37 scope,
   v40 scope, standalone attach scopes teeno mein. Ribs
   `GunDetailDark` barqarar.
4. **Scope decal clear zone** — "TDM ARENA" ring band aur windage
   cap ke darmiyan wali khaali tube par, size zone ke mutabiq:
   v37 `cx-length*0.165`, sx `min(0.044, length*0.16)` (falcon par
   chhota lekin pura); v40 `cx-0.037`; standalone formula
   ring-band kinara se windage tak. Falcon before mein "M AREN"
   chhupta tha, ab pura "TDM ARENA".
5. **Mag halka** `tex_magsteel` base (0.17,0.175,0.185) →
   (0.27,0.275,0.28), `GunMagSteel` metallic 0.35→0.18, rough
   0.55→0.50. Shared texture hai — naya shared set sab mag walay
   guns par lag gaya, rebuild ho ya na ho.

**Rebuild sample 6 guns** (viper/bear/wasp/falcon detail_v40,
marksman/ridge detail_v41) + standalone scope_2x/4x/8x. Pipeline
wahi: builder → `bz_postprocess.sh` → `cb_shared_tex.py` (magsteel
shared replace) → LOD regen naya `tools_src/cr_lod_regen.py`
(collapse decimate 0.51/0.26, CM band) → LOD postprocess →
externalize `--discard` → import → harness.

## Numbers (measured)

| gun | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| viper P-416 | 26,934 → 26,946 (+12 bolt) | 13,757/7,021 → 13,739/7,003 | 1,195,472 → 1,197,656 |
| bear P-47 | 18,438 → 18,438 | 9,441/4,829 → 9,400/4,790 | 833,228 → 834,220 |
| wasp P-Uzi | 20,272 → 20,272 | 10,240/5,171 → 10,336/5,268 | 926,524 → 927,540 |
| falcon P-SCAR | 22,596 → 22,596 | 11,576/5,927 → 11,518/5,870 | 1,011,260 → 1,011,848 |
| marksman P-98 | 16,158 → 16,158 | 8,079/4,038 → 8,239/4,200 | 729,220 → 729,804 |
| ridge P-24 | 17,538 → 17,538 | 8,896/4,511 → 8,942/4,557 | 820,804 → 821,784 |
| attach scope 2x/4x/8x | 4,298 → 4,298 har ek | — | ~202,040 → ~202,040 |

LOD0 kul tris +12 sirf; LOD1/2 kul pehle se kam (decimate ratio
sakht). Shared kul **6,040,605 B**, 53 texture files (magsteel naya
set samet). Bare AABB 6/6 exact pehle jaisa, grip/fore frac exact.

## Verification

Harness `project/scripts/dev_v79cr_guns.gd` + scene (CM pattern,
6 sample guns): armory, far side, top, receiver/stock/mag close,
far receiver close, attach bare/fitted/full, fitted close crop,
shared-tex check, LOD attach node, stand grip — **before aur after
same camera, dono fails=0** (logs/cr-before.log, cr-after.log,
72+72 shots). TEX ok=12–20, null=0 (falcon/marksman ok ek kam —
textured SteelBright ki jagah flat BoltSilver, null phir bhi 0).
Stand rh_grip 0.049–0.051, lh_fore 0.052–0.054, pehle jaisa exact.
Import clean, 0 SCRIPT ERROR. Sab 21 GLB (6 LOD0 + 12 LOD +
3 attach) extensionsRequired=none, embedded images=0, sab relative
URI, naye materials LOD par bhi maujood. Screenshots:
`screenshots/v79cr-{before,after}-*.png`, compare 6:
`v79cr-compare-{viper,bear,wasp,falcon,marksman,ridge}.png`
(receiver + mag + fitted scope, before/after) — close crop dekh
kar tasdeeq: recess inner mid-grey stamped plate parhta hai, bolt
silver rectangle port mein wazeh, eyecup kaala rubber, falcon
decal pura, falcon/bear/viper mag grey.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/cr-content-check.pck` — pack mein
shared_tex/tex_magsteel/gun_scarl/attach_scope maujood. PCK delete,
Content14/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Sirf is round se badli categories; baqi pehle jaisi. Har gun +1
se zyada ka dawa nahi — fix material ka hai, geometry wahi hai.

| gun | pehle (CM) | badlav | ab |
|---|---|---|---|
| viper P-416 | 69 | receiver 6→7 (recess inner mid steel, slot nahi), mag 6→7 (grey) | **70%** |
| bear P-47 | 67 | receiver 6→7 (bolt carrier silver wazeh), mag halka grey | **68%** |
| falcon P-SCAR | 66 | mag 6→7 (tan par grey parhta hai), bolt silver, eyecup kaala + decal pura (attachments 7 barqarar) | **67%** |
| marksman P-98 | 61 | receiver 6→7 (eject bolt silver), scope eyecup kaala | **62%** |

Wasp/ridge isi band mein +1 imaandari se (wasp bolt face silver,
ridge recess strip + eyecup). Pilot band se oopar ka dawa nahi.

## Honest gaps

- **Baqi 7 firearms + crossbow rebuild nahi hue** (twin/longshot/
  buzzsaw/kite/hornet/pistol/pump) — builder fix lag gaya hai,
  lekin un ke GLB mein recess inner/eject bolt/eyecup abhi purana
  hai. Sirf mag naya hai (shared texture). Agla rebuild round un
  par yehi fix le aayega, tris +0.
- Bolt silver close crop par kuch zyada safed saaf rectangle
  parhta hai — asal bolt par wear/groove nahi. Mag bear/viper par
  ab asal steel mag se kuch halka grey hai.
- Red-dot decal ab bhi "TDM AREN" clip hota hai (battery cap
  chhupata hai) — scope decal theek hua, red-dot baqi.
- Viper eject bolt far side (+Y) par hai jahan port hai — visible
  side se nahi dikhta, asal M4 jaisa hi hai lekin screenshot mein
  sirf far-side shot mein nazar aata hai.
- Tris FPS: LOD0 +12 kul, LOD pehle se kam — phone FPS test phir
  bhi nahi hua, gate baqi.
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap barqarar) — commit scope parent tay kare. CQ ke
  character files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

Baqi 7 firearms + crossbow rebuild isi builder par (material fix
sab par, tris +0), ya phone touch/gyro/FPS gate — dono parent/Omer par.
