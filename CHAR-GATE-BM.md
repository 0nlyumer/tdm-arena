# CHAR-GATE-BM — Character Gate (Child BM)

Gate status: **NOT MET.** 100% sheet-jaisa daawa nahi. Ye round BI ke
gaps par kaam hai. Commit/push/release/version nahi chhua;
`PROGRESS.md` nahi chhua. Live APK 5.10 / Content 10 barqarar.
GLB rebuild nahi — gate deform runtime vertex sculpt hai
(`character_look.gd`), textures regenerate + Godot `--import`
final exit 0, **0 SCRIPT ERROR** (`logs/bm-import-final.log`;
beech ke import errors concurrent BN/BO `hud.gd`/`match.gd`
mid-edit + mere do inline-comment parse errors thay, sab fix,
final saaf). Kamden/Valery/Ellah/AKMN downloads parent browser
pending — koi attempt nahi. Lobby1/bagA/map locked, nahi chhua.
Clothes rewearable shells barqarar (rewear shots liye). BL
merged-body AABB fix barqarar (diff mein AABB lines 0, code
`character_look.gd:4235` mojood). Runs sequential/short rakhe
(BN/BO concurrent, VM OOM risk, /tmp full tha); kuch runs load
par ~3 minute lage.

## 1. Char9 crown blotch/chunky (BI gap 1)

Naya idempotent generator `project/tools_src/gen_char_gate_bm.py`:
cards clump 3px -> 2.5px, strand 0.65px, dark floor
[46,36,27] -> [58,46,35], alpha separation v=0.16/0.94 ->
v=0.08/0.88; shell clump 6px -> 5px, dark floor [48,37,28] ->
[64,51,39], gap darkening 0.03 -> 0.015, contrast tang.
Metrics: cards alpha>200 0.751 (BI) -> **0.732**, cards dark<60
fraction 0.246 -> **0.006**, shell dark<60 0.169 -> **0.000**,
shell rgb 84.8/65.2/47.5 -> 93.6/72.8/53.9.
Geometry/material: alpha scissor 0.58 -> 0.50 (strand tips
bachte hain, chunk cores kam), crown seat 9mm -> 12mm, groove
2.2mm/210freq -> 1.4mm/160freq (BI groove sparse card verts par
alias ho kar chunky spikes banata tha), tangential jitter
1.8mm/150 -> 1.2mm/120, card tint 0.80/0.74/0.68 ->
0.88/0.82/0.76, shell tint 0.96/0.94/0.92 -> 1.15/1.10/1.05 +
roughness 0.95.
Char5 bob flat (BI): shell contrast thora wapas (dark
[122,58,30] -> [112,52,27]), groove 1.5mm/72freq ->
1.8mm/84freq. Wood grain wapas nahi aaya.
Proof: `screenshots/v68bm-char9-crown.png`,
`v68bm-char9-hairside.png`, `v68bm-char9-fringe.png`,
`v68bm-before-after.png` (BI vs BM).
**Gap:** texture dark-blotch metric khatam, lekin crown close
zoom par darmiyan kaala patch ab bhi hai — ye geometry/normal/
shadow read hai, texture nahi. Strips bareek hue, chunky read
kam, realistic hair ab bhi nahi. Char5 bob ab bhi kuch flat hai.

## 2. Char5 jaw collar intersection (BI gap 2)

Root cause mila: BI body-ring clamp gate `ax > 30mm` tha, is
liye front-centre collar verts kabhi move hi nahi hue. BM:
ring gate front-centre samet (`_gate_ss(1.48,1.56,y)`, ax upper
gate barqarar), ring radius target 46mm -> 42mm, drop 8mm ->
20mm, clamp 0.95 -> 0.97. Head-skirt flare (4mm out + 10mm
drop) try kiya, jawside shot mein pale jagged flare BI se
bura tha — **revert**.
Tone: Char5Skin 1.03/0.99/0.95 -> 1.01/0.97/0.93 (face
0.99/0.94/0.90 ke qareeb).
Proof: `v68bm-char5-neckfront.png`, `v68bm-char5-jawside.png`,
`v68bm-before-after.png`. Tattoo dreamcatcher wazeh barqarar.
**Gap:** collar front tang hua magar jagged tan intersection
edge ab bhi mojood hai — do-shell triangle intersection vertex
deform se band nahi hota. Strap/sleeve blocks tang magar
mojood; chest/face tone farq kam, baqi hai.

## 3. Faces identity pass 9, chars 5-9 (BI gap 3)

Pass 8 ke upar upper face: forehead width
(5:0.97 6:1.03 7:1.06 8:0.94 9:0.96), cheek hollow
(5:+1 6:+2.5 7:-1 8:+2 9:+3mm), chin cleft
(6:1.8 7:1.2 9:0.8mm, 5/8 zero). Composite mein paanchon
alag parhe jate hain.
Proof: `v68bm-faces-composite.png`, `v68bm-char{5..9}-facefront.png`.
**Gap:** base ab bhi Vitruvian-family hai. Sheet identity 100% nahi.

## 4. Left thumb tradeoff (BI gap 4) — sweep up, phir revert

BI sweep down (curl [1.22,1.48,1.86]/tilt 0.58) gain nahi diya
tha. BM opposite sweep curl [1.34,1.58,1.84]/tilt 0.66:
- Stand Viper left thumb: **44mm/72°** (BI 42mm/70° — bigra,
  `logs/bm-hands.log`).
Gain nahi, thumb **exact BE/BI baseline par wapas**
(curl [1.28,1.52,1.78], tilt 0.62). Final stand run:
left thumb **42mm/70°**, right thumb Viper 27mm, Pistol 20mm
(BI 27/17, run variance, `logs/bm-hands-final.log`).
**Lobby grip regress nahi:** right palm **6mm** (BI 6), left
palm **9mm** (BI 8), left thumb **42mm/54°** (BI 43/53),
clearance 0.254m, sway clear_min **0.224m** (BI 0.220),
lthumb axis max 42mm, rpalm_max 9mm, lpalm_max 14mm
(BI 8mm — sway phase variance, static grip 9mm),
`logs/bm-lobby.log`.
Proof: `v68bm-lobbygrip-left.png`, `v68bm-bm-handfore-viper.png`.

## 5. Sneeze / pocket (BI barqarar, is round chhua nahi)

Gate barqarar: Viper `allowed=false debug=false`, pistol
`allowed=true`. Grab frame t=0.25 wrist-pocket **17mm**
(BI 18mm, pocket_local ~(0.111, 0.926, 0.145)).
Proof: `v68bm-sneeze-sequence.png`, `v68bm-sneeze-0..5.png`.
**Gap:** tissue crumple hai, cloth sim nahi; pocket slit visual hai.

## 6. Hands/feet/joints/chest/hair natural

- HandTube: palm radii [25,30,31,25] -> [24,29,30,24]mm,
  pinky 6.9 -> 6.7mm, fingertip taper thumb 0.62 -> 0.58 /
  baaki 0.52 -> 0.48.
- Body hand tip taper 0.23 -> 0.25.
- Joints: deltoid swell 0.08 -> 0.085, patella 11mm -> 12mm
  (band 38 -> 36mm).
- Chest chars 6-9: clavicle groove 3 -> 3.5mm + lower-pec
  edge shadow line naya (y~1.395).
- Feet: toe-box bevel 1.05-0.30tf -> 1.04-0.33tf.
- Hair: char9 cards/shell + char5 bob (section 1).
Proof: `v68bm-char{5..9}-chest.png`, `v68bm-char5-hands.png`,
`v68bm-char9-feet.png`, `v68bm-char5-joints.png`,
`v68bm-detail-composite.png`. Reference se behtar daawa nahi.

## 7. Height barqarar

`model_scale()` nahi chhua. Lineup (`logs/bm-lobby.log`): chars
1-9 head_top 1.603-1.651m (BI 1.597-1.651), chars 5-9
1.603-1.610m, sole ~0. Visual: `v68bm-height-lineup.png`.

## 8. Verify

- Godot `--import` final: exit 0, 0 SCRIPT ERROR
  (`logs/bm-import-final.log`).
- Chars 5,9 quick + iter2b + 5-9 full (67 shots): sab exit 0,
  0 SCRIPT ERROR (`logs/bm-chars59-quick.log`,
  `bm-chars59-iter2b.log`, `bm-chars-full.log`). Hands stand
  (sweep + final) exit 0 (`logs/bm-hands.log`,
  `bm-hands-final.log`); lobby all exit 0 (`logs/bm-lobby.log`).
- Composites: `v68bm-before-after.png`, `v68bm-faces-composite.png`,
  `v68bm-sneeze-sequence.png`, `v68bm-sheet-composite.png`,
  `v68bm-detail-composite.png`. Screenshots `v68bm-*.png` (101).
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi hai.

## 9. Files touched (BM)

- `project/scripts/character_look.gd` — Char9 crown seat/groove/
  jitter + scissor/tint/shell-lift, Char5 ring-gate centre +
  radius/drop + skin tint + bob groove, faces pass 9, HandTube
  radii, hands/joints/chest/feet natural deforms. (Thumb sweep
  + head-skirt revert — net BI baseline, comments mein note hai.
  BL AABB fix untouched.)
- `project/tools_src/gen_char_gate_bm.py` (naya, idempotent),
  `project/assets/textures/vit_hair_cards9.png`,
  `vit_hair_shell9.png`, `vit_hair_shell5.png` (regenerated;
  `vit_hair_cards5.png` same-seed identical).
- Harnesses: `project/scripts/dev_v68bm_{chars,hands,lobby}.gd` +
  `.tscn` scenes.
- `tools_src/make_compare_bm.py`, screenshots `screenshots/v68bm-*.png`
  (101), logs `logs/bm-*.log`, ye doc `CHAR-GATE-BM.md`.
- Guns/map/HUD/lobby-bg/version/release/GLB files nahi chhuay
  (git status mein hud/match/minimap/tests ki tabdeeliyan
  concurrent BN/BO ki hain, BM ki nahi).

## 10. Honest gaps — gate NOT met

- Char9 crown kaala patch close zoom par ab bhi hai (geometry/
  normal/shadow, texture dark fraction 0.006/0.000 ho gaya);
  strips chunky read kam magar realistic nahi. Char5 bob flat.
- Char5 jaw collar do-shell intersection edge baqi — front
  centre gate fix se tang hua, band nahi hua; strap/sleeve
  blocks mojood; tone farq baqi.
- Faces Vitruvian-family base; sheet identity 100% nahi.
- Left thumb stand 42mm / lobby 42mm BI level par (BM sweep up
  bhi gain nahi diya, revert; dono directions band).
- Tissue crumple hai, cloth sim nahi; pocket slit visual hai.
- Clearance axis metric hai, mesh intersection test nahi.
- Phone test (touch/gyro/FPS) Omer par baqi.
