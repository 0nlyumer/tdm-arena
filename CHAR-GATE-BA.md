# CHAR-GATE-BA — Character Gate (Child BA)

Gate status: **NOT MET.** 100% sheet-jaisa daawa nahi. Ye round AU ke
chhe gaps par kaam hai. Commit/push/release nahi kiya;
`version.json`/`PROGRESS.md` nahi chhua. GLB rebuild nahi kiya —
gate deform runtime vertex sculpt hai (`character_look.gd`), GLB
chhuna no-op/risk hota; textures regenerate + Godot `--import`
final exit 0, **0 SCRIPT ERROR** (`logs/ba-import-final.log`).
Kamden/Valery/Ellah/AKMN downloads parent browser pending — koi
download attempt nahi. Lobby1/bagA/map placement nahi chhua.
Clothes rewearable shells barqarar (rewear shots dobara liye).

## 1. Char9 hair cards close-zoom chunky (AU gap 1)

Naya idempotent generator `project/tools_src/gen_char_gate_ba.py`:
cards clump 9px -> 6px, strand ~1.5px -> ~1px, inter-clump alpha
separation v=0.62 -> 0.45 se, depth 0.72 -> 0.80, per-strand tips
0.87-1.0 -> 0.84-1.0; shell clump 18px -> 12px, strand 2 -> 1.4px.
Geometry: alpha scissor 0.40 -> 0.46, side/back card pull-in
7 -> 10mm, strand groove 1.3 -> 2.0mm (freq up), tip taper up.
Proof: `screenshots/v65ba-char9-fringe.png`, `v65ba-char9-hairside.png`,
`v65ba-char9-hairback.png`, `v65ba-before-after.png` (AU vs BA).
**Gap:** fringe edge ab strand-level par tootta hai, lekin crown/
side card strips close zoom par ab bhi chunky slabs dikhte hain.
Realistic hair nahi.

## 2. Char5 throat jagged + shoulder slabs + tattoo chhupa (AU gap 2)

- Throat root cause: body chest shell ka top edge head/neck mesh ko
  stepped torn line mein kaat-ta tha, skin/face tone mismatch usay
  aur numaya karta tha. Fix: upper throat verts neck cylinder ke
  andar radially tuck (x -26%, z -22%, y -22mm, side band wider),
  Char5Skin tint face se tone-match (1.07,1.01,0.96), face halka warm.
- Shoulder slabs asal mein strap front legs thay (width x1.28 +
  under-extension). Width 1.28 -> 1.12, under-ext 38 -> 26mm,
  leg taper 0.30 -> 0.42; sleeve top taper 0.78 -> 0.60 + 20mm drop.
- Tattoo: top lift 22 -> 10mm, pauldron rim front drop 13 -> 6mm,
  ink scale prouder (ts 0.82 -> 0.90 mid, x 0.86 -> 0.94).
Proof: `v65ba-char5-neckfront.png`, `v65ba-char5-shoulderfront.png`,
`v65ba-before-after.png`. Tattoo dreamcatcher ab wazeh dikhta hai.
**Gap:** throat front edge smooth hai lekin jaw sides par chhote
skin spikes ab bhi hain; strap blocks tang hue hain, khatam nahi;
chest/face tone farq ab bhi nazar aata hai.

## 3. Faces identity pass 6, chars 5-9 (AU gap 3)

Sirf geometry, har axis ka spread aur barhaya. Misal eye scale
5:1.08 6:0.80 7:0.72 8:1.30 9:0.85; mouth width 5:0.90 6:1.26
7:0.76 8:0.76 9:1.32; jaw 5:+0.155 6:-0.065 7:-0.135 8:+0.195
9:+0.145; head width 5:0.975 6:1.042 7:1.075 8:0.945 9:0.962;
brow arch/thick/drop/spacing, eye dx/dy/dz, cheek, chin/face
length, nose/ridge sab widen. Char7 sab se chaura/bhaari, char8
sab se tang/lamba, char9 slim — composite mein alag parhe jate hain.
Proof: `v65ba-faces-composite.png`, `v65ba-char{5,6,7,8,9}-facefront.png`.
**Gap:** base ab bhi Vitruvian-family hai. Sheet identity 100% nahi.

## 4. Left thumb 40mm stand / 54mm lobby (AU gap 4)

Sweep teen settings (`logs/ba-hands*.log`, `logs/ba-lobby*.log`):
curl x1.52/tilt 0.68 = stand 45mm, lobby 39mm; x1.35 = stand 42,
lobby 42; final x1.45 + opposition tilt 0.42 -> 0.68 (left only,
right AU setting untouched):
- Lobby Viper left thumb axis: 54mm/42° -> **41mm/51°**.
- Stand Viper left thumb: 40mm/64° -> 44mm/68° (bend behtar,
  tip distance 4mm bigra — tradeoff, lobby hero pose ko tarjeeh).
- Right thumb stand: Viper 27, Machete 25, Pan 26, Pistol 18mm
  (AU 25/28/29/19 — barqarar).
**Lobby grip regress nahi:** right palm **6mm** (AU 6), left palm
**9mm** (AU 9), `logs/ba-lobby-final.log`.
Proof: `v65ba-lobbygrip-left.png`, `v65ba-baafter-handfore-viper.png`.

## 5. Sneeze tissue saada quad + pocket approximate (AU gap 5)

- Tissue ab crumpled mesh hai: 8x8 grid, deterministic folds +
  curled edges, flat-shaded double-sided (`_tissue_mesh()`),
  roughness 0.92. Silhouette irregular, folds light pakarte hain.
- Pocket anchor ab asal LeftUpLeg bone se derive hota hai
  (`pocket_local()`), grab phase mein haath 45mm dip-in karta hai.
  Metric: grab frame t=0.25 par wrist-pocket distance **19-30mm**
  (do runs), pocket_local ~(0.13, 0.93, 0.145).
- Gate barqarar: Viper `allowed=false debug=false`, pistol
  `allowed=true`, tissue sirf beech frames mein.
Proof: `v65ba-sneeze-sequence.png`, `v65ba-sneeze-0..5.png`.
**Gap:** tissue ab bhi safed crumple blob hai, kapra sim nahi;
pocket exact kapray ki jeb nahi, thigh-front anchor hai.

## 6. Gun-body clearance har sway phase (AU gap 6)

Lobby harness ab poora 15s sway period sample karta hai (31 phases,
0.5s step): gun axis -> torso axis clearance **min 0.222m,
max 0.254m** (torso radius ~0.16m, yani sab se tang phase par bhi
~62mm gap — koi phase clip nahi karta). Usi sweep mein palm grip
max: right 9mm, left 13mm; left thumb axis max 41mm.
Proof: `logs/ba-lobby-final.log` SWAY/SWAYSUM lines,
`v65ba-lobbygrip-full.png`, `v65ba-lobbygrip-side.png`.
**Gap:** metric axis-based hai, asal mesh-mesh intersection test
nahi; ready pose blend alag se measure nahi hua.

## 7. Height barqarar

`model_scale()` nahi chhua. Lineup (`logs/ba-lineup.log`): chars
1-9 AABB top 1.602-1.651m (merged bind AABB, AU wali hi range),
sole ~0. Visual: `v65ba-height-lineup.png`. Sab ~1.80m head-top
bind measure AU wala barqarar.

## 8. Verify

- Godot `--import` final: exit 0, 0 SCRIPT ERROR.
- Chars 5/9 + 6/7/8 harness exit 0 (`logs/ba-chars59-final.log`,
  `logs/ba-chars678.log`); hands stand exit 0
  (`logs/ba-hands-final.log`); lobby grip/sway/sneeze metrics mile,
  all-mode run lineup ke beech timeout (concurrent BB/BC load),
  lineup alag run exit 0. Final runs mein SCRIPT ERROR nahi
  (beech ke do parse-error iter logs bhi rakhe hain, fix ho gaye thay).
- Composites: `v65ba-before-after.png`, `v65ba-faces-composite.png`,
  `v65ba-sneeze-sequence.png`, `v65ba-sheet-composite.png`.
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi hai.

## 9. Files touched (BA)

- `project/scripts/character_look.gd` — Char9 card geometry/scissor,
  Char5 throat tuck/tone/strap/sleeve/tattoo/pauldron rim, faces
  pass 6, left thumb curl/tilt.
- `project/scripts/character_preview.gd` — crumpled tissue mesh,
  pocket anchor + grab dip, LeftUpLeg bone registration.
- `project/tools_src/gen_char_gate_ba.py` (naya, idempotent),
  `project/assets/textures/vit_hair_cards9.png`,
  `vit_hair_shell9.png` (regenerated).
- Harnesses: `project/scripts/dev_v65ba_{chars,hands,lobby}.gd` +
  `.tscn` scenes (lobby mein sway sweep + pocket metric naye).
- `tools_src/make_compare_ba.py`, screenshots `screenshots/v65ba-*.png`
  (59), logs `logs/ba-*.log`, ye doc `CHAR-GATE-BA.md`.
- Guns/map/HUD/lobby-bg/version/release/GLB files nahi chhuay.

## 10. Honest gaps — gate NOT met

- Char9 hair crown/side strips close zoom par chunky; realistic nahi.
- Char5 jaw-side skin spikes, strap blocks tang magar mojood,
  chest/face tone farq baqi.
- Faces Vitruvian-family base; sheet identity 100% nahi.
- Left thumb lobby 41mm behtar, stand 44mm (AU 40) tradeoff.
- Tissue crumple blob hai, cloth sim nahi; pocket thigh anchor hai.
- Clearance axis metric hai, mesh intersection test nahi.
- Phone test (touch/gyro/FPS) Omer par baqi.
