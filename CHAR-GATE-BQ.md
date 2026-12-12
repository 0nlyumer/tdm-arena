# CHAR-GATE-BQ — Character Gate (Child BQ)

Gate status: **NOT MET.** 100% sheet-jaisa daawa nahi. Ye round BM ke
gaps par kaam hai. Commit/push/release/version nahi chhua;
`PROGRESS.md` nahi chhua. Live APK 5.10 / Content 11 barqarar.
GLB rebuild nahi — gate deform runtime vertex sculpt hai
(`character_look.gd`), textures regenerate + Godot 4.3 `--import`
final exit 0, **0 SCRIPT ERROR** (`logs/bq-import-final.log`;
beech mein mere do inline-comment parse errors thay — material
call ke andar comment + comment ke peeche colon — sab fix, final
saaf). Kamden/Valery/Ellah/AKMN downloads parent browser pending —
koi attempt nahi. Lobby1/bagA/map locked, nahi chhua. Clothes
rewearable shells barqarar (rewear shots liye). BL merged-body
AABB fix barqarar (diff mein AABB/model_scale lines 0). Runs
sequential/short rakhe (BR/BS concurrent, VM OOM risk); kuch runs
load par ~4 minute lage, ek iter run timeout (124) par gaya.

## 1. Char9 crown patch (BM gap 1)

Root cause aagay barha: BM seat 12mm ne crown cards shell ke andar
dhakel diye thay, exposed shell shadow/normal read mein kaala
patch banta tha. BQ: crown seat 12mm -> 7mm, edge seat 11mm ->
9mm (cards shell ko dobara cover karte hain), groove
1.4mm/160freq -> 1.1mm/140freq, jitter 1.2 -> 1.0mm.
Texture generator `project/tools_src/gen_char_gate_bq.py`
(idempotent): cards9 mid [90,70,52] -> [102,80,60], light
[124,98,73] -> [140,112,84], alpha separation v=0.08/0.88 ->
v=0.06/0.84 (fuller cards); shell9 clump 5 -> 4.5px, mid
[94,73,54] -> [110,87,65], light [128,101,75] -> [148,118,88].
Material: Char9Hair tint 1.15/1.10/1.05 -> 1.30/1.22/1.14,
roughness 0.95 -> 0.90; Char9Cards tint 0.88/0.82/0.76 ->
0.96/0.90/0.84.
Metrics: cards rgb 88.9/69.3/51.4 -> **100.5/79.0/59.2**,
dark<60 0.006 -> **0.000**, alpha>200 0.732 -> 0.731; shell rgb
93.6/72.8/53.9 -> **109.0/86.3/64.4**, dark<60 0.000 barqarar.
Screenshot pixel metric (same crown camera, hair mask): mean
luminance **40.5 -> 49.9**, dark<50 fraction 0.743 -> **0.618**,
dark<35 0.538 -> **0.414**.
Emission lift try kiya (0.16 -> 0.55 shell / 0.35 cards): pixel
metric bilkul nahi badla (49.9 dono) — **revert/remove**, glow
risk baghair faida nahi.
Char5 bob flat (BM): shell5 dark [112,52,27] -> [104,47,24],
gap darkening 0.035 -> 0.05; cards5 alpha separation v=0.30 ->
v=0.18 (alpha>200 0.823 -> 0.790, strand read); bob groove
84freq/1.8mm -> 96freq/2.0mm + clump 17 -> 19freq; Char5Hair
roughness 0.68 -> 0.62. Wood grain wapas nahi aaya.
Proof: `screenshots/v69bq-char9-crown.png`,
`v69bq-char9-hairside.png`, `v69bq-before-after.png` (BM vs BQ).
**Gap:** patch halka hua magar crown close zoom par darmiyan
dark area ab bhi hai — geometry/normal/shadow read hai, texture
dark fraction 0 ho gaya. Realistic hair ab bhi nahi. Char5 bob
kuch flat ab bhi hai.

## 2. Char5 jaw collar intersection (BM gap 2)

BQ: body ring radius target 42mm -> 38mm, residual 0.20 -> 0.18,
drop 20mm -> 22mm, ring band y1.48 -> y1.40 se (wider band =
gentler cone; iter1 36mm/0.14/drop28 steep jagged tha, iter2
gentler rakha). Head-skirt clamp radius 50mm -> 46mm, residual
0.30 -> 0.24. Char5Skin tint 1.01/0.97/0.93 -> **0.99/0.94/0.90**
(face tint exact; texture means bhi qareeb hain skin5
213/171/141 vs face5 217/177/148 — baqi farq shading/normals hai).
Proof: `v69bq-char5-neckfront.png`, `v69bq-char5-jawside.png`,
`v69bq-before-after.png`. Tattoo dreamcatcher wazeh barqarar.
**Gap:** jagged tan intersection edge ab bhi mojood hai — do-shell
triangle intersection vertex deform se band nahi hota. Strap/
sleeve blocks tang magar mojood.

## 3. Faces identity pass 10, chars 5-9 (BM gap 3)

Pass 9 ke upar: mouth width (5:0.94 6:1.06 7:1.10 8:0.90
9:1.00), nostril flare (6:+1.2 7:+2.2 8:-0.6 9:+0.4mm, 5 zero),
eye-socket depth (5:0.6 6:1.8 7:2.4 8:-0.8 9:1.2mm recess).
Composite mein paanchon alag parhe jate hain.
Proof: `v69bq-faces-composite.png`, `v69bq-char{5..9}-facefront.png`.
**Gap:** base ab bhi Vitruvian-family hai. Sheet identity 100% nahi.

## 4. Left thumb tradeoff (BM gap 4) — redistribution, phir revert

Uniform up/down dono fail thay (BI/BM). BQ redistribution try:
curl [1.28,1.52,1.78] -> [1.18,1.50,1.95] (proximal kam, distal
zyada), tilt 0.62 barqarar:
- Stand Viper left thumb: **41mm/70°** (BM 42mm/70° — 1mm gain,
  `logs/bq-hands.log`); right thumb Viper 26mm, Pistol 18mm.
- Lobby left thumb: **44mm/53°** (BM 42mm/54° — regress),
  `logs/bq-lobby.log`.
Lobby regress qabool nahi — thumb **exact BE/BM baseline par
wapas** ([1.28,1.52,1.78], tilt 0.62).
**Lobby grip regress nahi (final, `logs/bq-lobby-final.log`):**
right palm **6mm** (BM 6), left palm **9mm** (BM 9), left thumb
**43mm/53°** (BM 42/54, run variance), clearance 0.252m, sway
clear_min **0.231m** (BM 0.224), lthumb axis max 42mm,
rpalm_max 9mm, lpalm_max 14mm.
Proof: `v69bq-lobbygrip-left.png`, `v69bq-bq-handfore-viper.png`.

## 5. Sneeze / pocket (BM barqarar, is round chhua nahi)

Gate barqarar: Viper `allowed=false debug=false`, pistol
`allowed=true`. Grab frame t=0.25 wrist-pocket **18mm**
(BM 17mm, `logs/bq-lobby.log`).
Proof: `v69bq-sneeze-sequence.png`, `v69bq-sneeze-0..5.png`.
**Gap:** tissue crumple hai, cloth sim nahi; pocket slit visual hai.

## 6. Hands/feet/joints/chest/hair natural

- HandTube: palm radii [24,29,30,24] -> [23.5,28.5,29.5,23]mm,
  thumb r0 9.4 -> 9.0mm, index 8.3 -> 8.1mm, fingertip taper
  thumb 0.58 -> 0.56 / baaki 0.48 -> 0.46.
- Body hand tip taper 0.25 -> 0.27.
- Joints: deltoid swell 0.085 -> 0.090, elbow taper -0.11 ->
  -0.115, patella 12mm -> 13mm (band 36 -> 34mm).
- Chest chars 6-9: clavicle groove 3.5 -> 4mm, lower-pec edge
  2.5 -> 3mm.
- Feet: toe-box bevel 1.04-0.33tf -> 1.03-0.36tf.
- Hair: char9 crown + char5 bob (section 1).
Proof: `v69bq-char{5..9}-chest.png`, `v69bq-char5-hands.png`,
`v69bq-char9-feet.png`, `v69bq-char5-joints.png`,
`v69bq-detail-composite.png`. Reference se behtar daawa nahi.

## 7. Height barqarar

`model_scale()` nahi chhua. Lineup (`logs/bq-lobby-final.log`):
chars 1-9 head_top 1.600-1.652m (BM 1.603-1.651), chars 5-9
1.600-1.609m, sole ~0. Visual: `v69bq-height-lineup.png`.

## 8. Verify

- Godot `--import` final: exit 0, 0 SCRIPT ERROR
  (`logs/bq-import-final.log`).
- Chars 5,9 quick + iter2 + 5-9 full (67 shots): sab exit 0,
  0 SCRIPT ERROR (`logs/bq-chars59-quick.log`,
  `bq-chars59-iter2.log`, `bq-chars-full.log`). Hands stand
  viper/pistol exit 0 (`logs/bq-hands.log`); lobby all
  (redistribution + final revert) exit 0 (`logs/bq-lobby.log`,
  `bq-lobby-final.log`).
- Composites: `v69bq-before-after.png`, `v69bq-faces-composite.png`,
  `v69bq-sneeze-sequence.png`, `v69bq-sheet-composite.png`,
  `v69bq-detail-composite.png`. Screenshots `v69bq-*.png` (91).
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi hai.

## 9. Files touched (BQ)

- `project/scripts/character_look.gd` — Char9 crown seat/groove/
  jitter + hair/cards tint lift, Char5 ring radius/band/drop +
  head clamp + skin tint + bob groove, faces pass 10, HandTube
  radii, hands/joints/chest/feet natural deforms. (Thumb
  redistribution + crown emission revert — net BM baseline,
  comments mein note hai. BL AABB fix untouched.)
- `project/tools_src/gen_char_gate_bq.py` (naya, idempotent),
  `project/assets/textures/vit_hair_cards9.png`,
  `vit_hair_shell9.png`, `vit_hair_shell5.png`,
  `vit_hair_cards5.png` (regenerated).
- Harnesses: `project/scripts/dev_v69bq_{chars,hands,lobby}.gd` +
  `.tscn` scenes.
- `tools_src/make_compare_bq.py`, screenshots `screenshots/v69bq-*.png`
  (91), logs `logs/bq-*.log`, ye doc `CHAR-GATE-BQ.md`.
- Guns/map/HUD/lobby-bg/version/release/GLB files nahi chhuay
  (git status mein hud/match/dev_v69br ki tabdeeliyan concurrent
  BR/BS ki hain, BQ ki nahi).

## 10. Honest gaps — gate NOT met

- Char9 crown dark patch close zoom par ab bhi hai (halka hua:
  hair mean lum 40.5 -> 49.9, dark<35 0.538 -> 0.414; geometry/
  normal/shadow read, texture dark fraction 0.000). Strips
  realistic nahi. Char5 bob flat kuch baqi.
- Char5 jaw collar do-shell intersection edge baqi — gentler cone
  + exact face tint se bhi band nahi hua; strap/sleeve blocks
  mojood.
- Faces Vitruvian-family base; sheet identity 100% nahi.
- Left thumb stand/lobby BM level par (BQ redistribution stand
  41mm magar lobby 44mm — revert; uniform + redistribution dono
  band).
- Tissue crumple hai, cloth sim nahi; pocket slit visual hai.
- Clearance axis metric hai, mesh intersection test nahi.
- Phone test (touch/gyro/FPS) Omer par baqi.
