# CHAR-GATE-BE — Character Gate (Child BE)

Gate status: **NOT MET.** 100% sheet-jaisa daawa nahi. Ye round BA ke
gaps par kaam hai. Commit/push/release/version nahi chhua;
`PROGRESS.md` nahi chhua. GLB rebuild nahi — gate deform runtime
vertex sculpt hai (`character_look.gd`), textures regenerate +
Godot `--import` final exit 0, **0 SCRIPT ERROR**
(`logs/be-import-final.log`). Kamden/Valery/Ellah/AKMN downloads
parent browser pending — koi attempt nahi. Lobby1/bagA/map locked,
nahi chhua. Clothes rewearable shells barqarar (rewear shots liye).
Concurrent BF/BG load ki wajah se kuch runs timeout hue (shots phir
bhi mile, logs mein honest note hai).

## 1. Char9 crown/side strips chunky (BA gap 1)

Naya idempotent generator `project/tools_src/gen_char_gate_be.py`:
cards clump 6px -> 4px, alpha separation v=0.45 -> 0.40 se depth
0.85, tips 0.83-1.0, contrast kam (kaale blotch halke); shell
clump 12px -> 8px, strand 1.4 -> 1.0px, gap darkening aadha.
Geometry: alpha scissor 0.46 -> 0.52, crown cards bhi shell mein
4mm seat (BA pull-in sirf low side/back tha — crown slabs isiliye
bachay thay), side/back pull-in 10 -> 11mm, groove 1.6mm/170freq,
bottom edge scallop 5mm (seedhi slab edge tooti), side taper up.
Iter1 zyada sakht tha (straw spikes) — iter2 mein naram kiya.
Proof: `screenshots/v66be-char9-crown.png`, `v66be-char9-hairside.png`,
`v66be-char9-fringe.png`, `v66be-before-after.png` (BA vs BE).
**Gap:** side strands bareek hue, lekin crown strips close zoom par
ab bhi chunky slabs hain. Realistic hair nahi.

## 2. Char5 jaw spikes + strap blocks (BA gap 2)

- Strap: width x1.12 -> 1.04, leg taper 0.42 -> 0.55, ribbon roll
  0.017 -> 0.024; sleeve/wrap top taper 0.60 -> 0.52, top ring
  24mm drop + front face 20mm roll-back (block -> cuff curve).
- Jaw spikes: teen koshishen (tuck sakht, head jaw-side tuck, tone
  match) — teeno ne neck par jagged collar khol diya (iter1-3
  shots), is liye throat/tuck/trap/tone **exact BA baseline par
  wapas** rakha. Final neckfront BA jaisa hai, regress nahi,
  lekin jaw-side spikes bhi BA level par hi hain — ye gap band
  nahi hua, imaandari se likha hai.
Proof: `v66be-char5-neckfront.png`, `v66be-char5-jawside.png`,
`v66be-char5-shoulderfront.png`, `v66be-before-after.png`.
Tattoo dreamcatcher wazeh barqarar.
**Gap:** jaw spikes + strap/sleeve blocks tang magar mojood;
chest/face tone farq baqi (tone fix collar kholta tha, revert).

## 3. Faces identity pass 7, chars 5-9 (BA gap 3)

Pass 6 widths ke upar profile identity: forehead slope
(5:-2 6:+4 7:+6 8:-4 9:+1mm), chin projection
(5:+1 6:+5 7:+3 8:-1 9:+4mm), cheek height per char
(7 sab se neeche 1.785, 8 sab se oopar 1.815), jaw-side x-tuck
6-9 (5 par 0 — collar risk). Composite mein paanchon alag parhe
jate hain: 5 copper bob, 6 square/beard, 7 chaura bhaari beard,
8 tang cap/ponytail, 9 slim stubble.
Proof: `v66be-faces-composite.png`, `v66be-char{5..9}-facefront.png`.
**Gap:** base ab bhi Vitruvian-family hai. Sheet identity 100% nahi.

## 4. Left thumb stand tradeoff (BA gap 4)

BA uniform curl x1.45/tilt 0.68: stand 44mm/68°, lobby 41mm/51°.
BE per-joint redistribution (proximal kam, distal zyada opposition)
curl [1.28, 1.52, 1.78], tilt 0.62:
- Stand Viper left thumb: 44mm/68° -> **42mm/70°** (`logs/be-hands.log`).
- Lobby Viper left thumb: 41mm/51° -> 43mm/53° (2mm bigra,
  bend behtar). Sweep2 [1.36,1.54,1.70]/0.66 stand wapas 44mm
  kar gaya (`logs/be-hands2.log`) — sweep1 final rakha.
- Right thumb stand: Viper 26, Machete 26, Pan 28, Pistol 17mm
  (BA 27/25/26/18 — barqarar).
**Lobby grip regress nahi:** right palm **6mm** (BA 6), left palm
**9mm** (BA 9), `logs/be-lobby-final.log`. Sway sweep do runs:
clearance min 0.216-0.222m (BA 0.222), lthumb axis max 42mm,
palm max right 9mm, left 9-17mm (phase sampling variance).
Proof: `v66be-lobbygrip-left.png`, `v66be-beafter-handfore-viper.png`.

## 5. Sneeze tissue + pocket (BA gap 5)

- Tissue 8x8 -> 12x12 grid, asymmetric crumple, aik corner flap
  fold-over, vertex-colour fold shading (flat blob kam).
- Pocket mouth slit visual: grab/return phase mein thigh-front
  par dark slit (`pocket_local()` anchor), baaki waqt hidden.
- Metric: grab frame t=0.25 wrist-pocket **34mm** (BA 19-30mm do
  runs — run variance, pocket_local ~(0.136, 0.928, 0.145)).
- Gate barqarar: Viper `allowed=false debug=false`, pistol
  `allowed=true`, tissue sirf beech frames mein.
Proof: `v66be-sneeze-sequence.png`, `v66be-sneeze-0..5.png`.
**Gap:** tissue ab bhi safed crumple hai, kapra sim nahi; pocket
slit visual hai, asal jeb geometry nahi.

## 6. Hands/feet/joints/chest natural

- HandTube: per-finger thickness (pinky 7.2, middle 8.8, thumb
  9.8mm — BA uniform 8.6/10.5 club), knuckle swell rings, finger
  waist, fingertip taper 0.62 -> 0.55, palm taper.
- Body hand: wrist taper, knuckle swell, tip taper zyada.
- Joints: elbow taper gehra, deltoid/forearm swell, knee taper +
  patella + calf.
- Chest chars 6-9: subtle pec swell + sternum groove (8 soft).
- Feet: toe-box bevel zyada.
Proof: `v66be-char{5..9}-chest.png`, `v66be-char5-hands.png`,
`v66be-char9-feet.png`, `v66be-char5-joints.png`,
`v66be-detail-composite.png`. Reference se behtar daawa nahi —
natural direction mein qadam hai, proof shots saamne hain.

## 7. Height barqarar

`model_scale()` nahi chhua. Lineup (`logs/be-lobby.log`): chars
1-9 head_top 1.598-1.652m (merged bind AABB, BA wali range),
sole ~0. Visual: `v66be-height-lineup.png`. ~1.80m head-top
bind measure BA wala barqarar.

## 8. Verify

- Godot `--import` final: exit 0, 0 SCRIPT ERROR.
- Chars 5/9 quick + 5-9 quick + char5 final: exit 0, 0 SCRIPT
  ERROR (`logs/be-chars59-iter2.log`, `be-char5-final2.log`);
  pehla full 5,9 run aur 5-9 quick run concurrent load par
  timeout (exit 124) — shots phir bhi mile, dobara quick se
  confirm kiye. Hands stand exit 0 (`logs/be-hands.log`);
  lobby all + grip exit 0 (`logs/be-lobby.log`,
  `be-lobby-final.log`). Beech ke parse-error iter logs rakhe
  hain (`be-import.log`, `be-import2.log` — inline comment
  galti, fix ho gayi).
- Composites: `v66be-before-after.png`, `v66be-faces-composite.png`,
  `v66be-sneeze-sequence.png`, `v66be-sheet-composite.png`,
  `v66be-detail-composite.png`. Screenshots `v66be-*.png` (79).
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi hai.

## 9. Files touched (BE)

- `project/scripts/character_look.gd` — Char9 crown/side cards +
  scissor, Char5 strap/sleeve roll, faces pass 7, left thumb
  per-joint curl/tilt, HandTube per-finger, hands/joints/chest/
  feet natural deforms.
- `project/scripts/character_preview.gd` — tissue 12x12 + flap +
  vertex shading, pocket slit visual.
- `project/tools_src/gen_char_gate_be.py` (naya, idempotent),
  `project/assets/textures/vit_hair_cards9.png`,
  `vit_hair_shell9.png` (regenerated).
- Harnesses: `project/scripts/dev_v66be_{chars,hands,lobby}.gd` +
  `.tscn` scenes (chars mein crown/jawside/joints shots naye).
- `tools_src/make_compare_be.py`, screenshots `screenshots/v66be-*.png`
  (79), logs `logs/be-*.log`, ye doc `CHAR-GATE-BE.md`.
- Guns/map/HUD/lobby-bg/version/release/GLB files nahi chhuay.

## 10. Honest gaps — gate NOT met

- Char9 crown strips close zoom par chunky; realistic nahi.
- Char5 jaw spikes BA level par (fix collar kholta tha, revert);
  strap/sleeve blocks tang magar mojood; tone farq baqi.
- Faces Vitruvian-family base; sheet identity 100% nahi.
- Left thumb stand 42mm behtar, lobby 43mm (BA 41) tradeoff.
- Tissue crumple hai, cloth sim nahi; pocket slit visual hai.
- Clearance axis metric hai, mesh intersection test nahi.
- Phone test (touch/gyro/FPS) Omer par baqi.
