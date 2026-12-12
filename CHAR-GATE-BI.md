# CHAR-GATE-BI — Character Gate (Child BI)

Gate status: **NOT MET.** 100% sheet-jaisa daawa nahi. Ye round BE ke
gaps par kaam hai. Commit/push/release/version nahi chhua;
`PROGRESS.md` nahi chhua. GLB rebuild nahi — gate deform runtime
vertex sculpt hai (`character_look.gd`), textures regenerate +
Godot `--import` final exit 0, **0 SCRIPT ERROR**
(`logs/bi-import-final.log`; beech ka `bi-import2.log` 3 SCRIPT
ERROR concurrent BJ/BK `match.gd` mid-edit ke thay, final import
saaf hai). Kamden/Valery/Ellah/AKMN downloads parent browser
pending — koi attempt nahi. Lobby1/bagA/map locked, nahi chhua.
Clothes rewearable shells barqarar (rewear shots liye). Runs
sequential/short rakhe (BJ/BK concurrent, VM OOM risk); kuch runs
load par ~3 minute lage, timeout koi nahi.

## 1. Char9 crown chunky (BE gap 1)

Root cause mila: BE alpha separation sirf v=0.40 se shuru thi, is
liye har card quad ka crown hissa solid render hota tha.
Naya idempotent generator `project/tools_src/gen_char_gate_bi.py`:
cards clump 4px -> 3px, strand 0.7px, alpha separation v=0.16 se
depth 0.94, tips 0.80-1.0, contrast tang; shell clump 8px -> 6px,
strand 0.85px, gap darkening 0.03. Cards alpha>200 fraction
0.844 (BE) -> **0.751**; shell tone qareeb barqarar
(rgb 84.8/65.2/47.5, BE 87.2/66.3/48.0).
Geometry: alpha scissor 0.52 -> 0.58, crown cards shell mein
4mm -> 9mm seat, groove 1.6mm/170freq -> 2.2mm/210freq, plus
tangential strand jitter 1.8mm (seedhi strip edge sideways tooti).
Card material tint 0.64/0.58/0.52 -> 0.80/0.74/0.68 (BE tint cards
ko kaale slabs mein crush karta tha).
Char5 copper bob wood-grain parh raha tha (BE jawside): shell/cards
bareek 0.9/0.75px strands, kam contrast se repaint; groove
displacement 2.6mm/44freq -> 1.5mm/72freq. Wood grain gaya, lekin
bob ab kuch flat/saturated hai.
Proof: `screenshots/v67bi-char9-crown.png`, `v67bi-char9-hairside.png`,
`v67bi-char9-fringe.png`, `v67bi-before-after.png` (BE vs BI).
**Gap:** side/fringe strands bareek aur halke hue, lekin crown
close zoom par ab bhi chunky slabs + darmiyan kaala blotch hai.
Realistic hair nahi.

## 2. Char5 jaw spikes + strap blocks (BE gap 2)

- Strap: width x1.04 -> 1.00, leg taper 0.55 -> 0.62, ribbon roll
  0.024 -> 0.030; sleeve/wrap top taper 0.52 -> 0.44, top ring
  24mm -> 30mm drop, front roll 20mm -> 28mm + back face roll
  20mm naya (BE sirf front roll tha, side view mein back slab tha).
- Jaw spikes: teen soft radial clamp iter (head-shell jaw-side
  clamp r58mm -> r50mm, body top-ring clamp, trap clamp) — collar
  **waisa hi raha**. Root cause ab wazeh hai: jagged collar do
  shells (head neck + body chest top ring) ke triangle
  intersection ki edge hai; vertex clamp intersection line ko
  khatam nahi kar sakta. Imaandari se: ye gap band nahi hua,
  regress bhi nahi (neckfront BE jaisa).
- Tone: Char5Skin tint 1.07/1.01/0.96 -> 1.03/0.99/0.95 (neck tan
  patch halka, farq baqi hai).
Proof: `v67bi-char5-neckfront.png`, `v67bi-char5-jawside.png`,
`v67bi-char5-shoulderfront.png`, `v67bi-before-after.png`.
Tattoo dreamcatcher wazeh barqarar.
**Gap:** jaw collar intersection edge baqi; strap/sleeve blocks
tang magar mojood; chest/face tone farq baqi.

## 3. Faces identity pass 8, chars 5-9 (BE gap 3)

Pass 7 ke upar front silhouette: chin width
(5:0.90 6:1.09 7:1.14 8:0.86 9:0.94), jaw-angle height
(5:+4 6:-2 7:-6 8:+6 9:+1mm), nose-tip height
(5:+2 6:-1 7:-3 8:+4 9:-2mm). Composite mein paanchon alag parhe
jate hain: 5 copper bob pointed chin, 6 square/beard, 7 chaura
bhaari beard, 8 tang cap/ponytail, 9 slim stubble.
Proof: `v67bi-faces-composite.png`, `v67bi-char{5..9}-facefront.png`.
**Gap:** base ab bhi Vitruvian-family hai. Sheet identity 100% nahi.

## 4. Left thumb tradeoff (BE gap 4) — sweep, phir revert

BI sweep curl [1.22,1.48,1.86]/tilt 0.58:
- Stand Viper left thumb: **42mm/69°** (BE 42mm/70° — koi gain nahi,
  `logs/bi-hands.log`).
- Lobby Viper left thumb: 44mm/53° (BE 43mm — 1mm bigra).
Gain nahi mila, is liye thumb **exact BE baseline par wapas**
(curl [1.28,1.52,1.78], tilt 0.62).
- Right thumb stand: Viper 27, Machete 26, Pan 27, Pistol 17mm
  (BE 27/25/26/18 — barqarar).
**Lobby grip regress nahi:** final run right palm **6mm** (BE 6),
left palm **8mm** (BE 9), left thumb 43mm/53° (BE 43/53),
`logs/bi-lobby-final.log`. Sway: clearance min 0.220m (BE
0.216-0.222), lthumb axis max 42mm, palm max right 9mm, left 8mm.
(Beech ke BI-sweep lobby run mein clearance min 0.187 aaya tha —
phase sampling variance, final BE-thumb run 0.220.)
Proof: `v67bi-lobbygrip-left.png`, `v67bi-bi-handfore-viper.png`.

## 5. Sneeze / pocket (BE barqarar, is round chhua nahi)

Gate barqarar: Viper `allowed=false debug=false`, pistol
`allowed=true`, tissue sirf beech frames mein. Grab frame t=0.25
wrist-pocket **18mm** (BE 34mm, BA 19-30mm — run variance,
pocket_local ~(0.118, 0.935, 0.145)).
Proof: `v67bi-sneeze-sequence.png`, `v67bi-sneeze-0..5.png`.
**Gap:** tissue crumple hai, cloth sim nahi; pocket slit visual hai.

## 6. Hands/feet/joints/chest/hair natural

- HandTube: thumb 9.8 -> 9.4mm, pinky 7.2 -> 6.9mm, fingertip
  taper thumb 0.62 / baaki 0.52 (BE uniform 0.55), palm radii
  [25,30,31,25]mm (BE [26,31,32,26]).
- Body hand tip taper 0.20 -> 0.23.
- Joints: deltoid swell 0.07 -> 0.08, elbow taper -0.10 -> -0.11,
  patella 10mm -> 11mm.
- Chest chars 6-9: clavicle groove naya (pec swell ke upar).
- Feet: toe-box bevel 1.06-0.26tf -> 1.05-0.30tf.
- Hair: char9 cards/shell + char5 bob repaint (section 1).
Proof: `v67bi-char{5..9}-chest.png`, `v67bi-char5-hands.png`,
`v67bi-char9-feet.png`, `v67bi-char5-joints.png`,
`v67bi-detail-composite.png`. Reference se behtar daawa nahi —
natural direction mein qadam hai, proof shots saamne hain.

## 7. Height barqarar

`model_scale()` nahi chhua. Lineup (`logs/bi-lobby.log`): chars
1-9 head_top 1.597-1.651m (merged bind AABB, BE range
1.598-1.652), sole ~0. Visual: `v67bi-height-lineup.png`.
~1.80m head-top bind measure BE wala barqarar.

## 8. Verify

- Godot `--import` final: exit 0, 0 SCRIPT ERROR
  (`logs/bi-import-final.log`). Pehle import mein mera ek parse
  error tha (comment ke baad line-continuation backslash,
  `bi-import.log`) — fix ho gaya; `bi-import2.log` ke 3 error
  concurrent BJ/BK `match.gd` ke thay, final saaf hai.
- Chars 5,9 quick + 5-9 quick + char5 final + 5,9 full:
  sab exit 0, 0 SCRIPT ERROR (`logs/bi-chars59*.log`,
  `bi-char5-final.log`, `bi-chars59-full.log`). Hands stand
  exit 0 (`logs/bi-hands.log`); lobby all + grip-final exit 0
  (`logs/bi-lobby.log`, `bi-lobby-final.log`).
- Composites: `v67bi-before-after.png`, `v67bi-faces-composite.png`,
  `v67bi-sneeze-sequence.png`, `v67bi-sheet-composite.png`,
  `v67bi-detail-composite.png`. Screenshots `v67bi-*.png` (80).
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi hai.

## 9. Files touched (BI)

- `project/scripts/character_look.gd` — Char9 crown seat/groove/
  jitter + scissor/tint, Char5 strap/sleeve roll + jaw/body/trap
  soft clamps + skin tint + bob groove, faces pass 8, HandTube
  radii, hands/joints/chest/feet natural deforms. (Thumb sweep
  revert — net BE baseline, comment mein note hai.)
- `project/tools_src/gen_char_gate_bi.py` (naya, idempotent),
  `project/assets/textures/vit_hair_cards9.png`,
  `vit_hair_shell9.png`, `vit_hair_shell5.png`,
  `vit_hair_cards5.png` (regenerated).
- Harnesses: `project/scripts/dev_v67bi_{chars,hands,lobby}.gd` +
  `.tscn` scenes.
- `tools_src/make_compare_bi.py`, screenshots `screenshots/v67bi-*.png`
  (80), logs `logs/bi-*.log`, ye doc `CHAR-GATE-BI.md`.
- Guns/map/HUD/lobby-bg/version/release/GLB files nahi chhuay
  (git status mein gun GLB/hud/match/export_presets/tests ki
  tabdeeliyan concurrent BJ/BK ki hain, BI ki nahi).

## 10. Honest gaps — gate NOT met

- Char9 crown strips close zoom par chunky + kaala blotch;
  realistic nahi. Char5 bob wood-grain gaya magar flat hai.
- Char5 jaw collar do-shell intersection edge hai — vertex clamp
  se band nahi hua; strap/sleeve blocks tang magar mojood;
  tone farq baqi.
- Faces Vitruvian-family base; sheet identity 100% nahi.
- Left thumb stand 42mm / lobby 43mm BE level par (BI sweep
  gain nahi diya, revert).
- Tissue crumple hai, cloth sim nahi; pocket slit visual hai.
- Clearance axis metric hai, mesh intersection test nahi.
- Phone test (touch/gyro/FPS) Omer par baqi.
