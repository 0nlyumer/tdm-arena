# CHAR-GATE-AU — Character Gate (Child AU)

Gate status: **NOT MET.** 100% sheet-jaisa daawa nahi. Ye round AQ ke
chaar gaps + Omer ke 12 Dec 19:43 PKT feedback points par kaam hai.
Commit/push/release nahi kiya; `version.json`/`PROGRESS.md` nahi chhua.
Content v7 delta release child ship karega.

## 1. Right thumb wrap (AQ gap 1)

Sweep-measured (`logs/au-hands-sweep2.log`): sirf curl barhane se
Viper theek hota tha, Machete bigarta tha — thumb flexion akela
opposition nahi deta. Fix `character_look.gd` LifeRig:
thumb axis pure BACK se opposition tilt
`(FORWARD + RIGHT*0.42).normalized()` (right hand par mirrored),
right thumb curl x1.35 -> x1.92, left x1.0 -> x1.18.

Stand metric, thumb tip grip axis se (`logs/au-hands-after.log`):

| Weapon | Pehle | Ab | Bend pehle -> ab |
|---|---|---|---|
| Viper | 55mm | **25mm** | 39° -> 58° |
| Machete | 43-49mm | **28mm** | 41° -> 61° |
| Pan | 43mm | **29mm** | 41° -> 61° |
| Pistol | 53mm | **19mm** | 40° -> 60° |

Baaki ungliyan wrapped rahin (Viper Middle 31mm/107°, Ring
12mm/118°, Pinky 5mm/121°; index trigger par loose 84mm/72° jaan
boojh kar). Left Viper thumb 41 -> 40mm, bend 60 -> 64° — handguard
radius bara hai, ye residual hai, hal nahi hua.
Proof: `screenshots/v64au-aubefore-handgrip-viper.png`,
`v64au-auafter-handgrip-viper.png`, `v64au-auafter-handside-machete.png`
(kuch closeups mein gear haath ko occlude karta hai — metric asal proof hai).

## 2. Char9 hair cards (AQ gap 2)

Naya idempotent generator `project/tools_src/gen_char_gate_au.py`
(AQ face-paint generator dobara NAHI chalaya — wo idempotent nahi).
Cards: clump 13px -> 9px, ~1.5px strands, per-strand tip length,
gehri inter-clump alpha separation. Shell: clump 26px -> 18px,
2px strands, kam contrast. Geometry: alpha scissor 0.34 -> 0.40,
side/back card verts 7mm head-centre ki taraf (shell blend), 1.3mm
strand groove displacement, tips andar taper.
Proof: `v64au-char9-fringe.png`, `v64au-char9-hairside.png`,
`v64au-char9-hairback.png`, `v64au-hairline-composite.png`.
**Gap:** close zoom par card strips ab bhi chunky/blocky dikhte
hain. Silhouette behtar, realistic hair nahi.

## 3. Char5 tattoo sliver + neck (AQ gap 3)

Root cause GLB audit se: front-chest verts y1.42-1.55 mein thay hi
nahi; bare triangles chest ring (y~1.552) se armhole tak tank scoop
ko flat skin bib ki tarah kaat-te thay, torn intersection edge.
Fix: chest ring smooth curve par remap (scoop se 10mm oopar, smooth
sternum z profile), below-scoop skin 30mm peeche, armhole verts
andar/peeche tuck, neck/trap spike pull-in + slope, tattoo top rows
22mm tak pauldron rim ke neeche lift, pauldron rim front 13mm drop.
Proof: `v64au-char5-neckfront.png`, `v64au-char5-shoulderfront.png`,
`v64au-char5-chest.png`, `v64au-char5-composite.png`.
**Gap:** chest bib ka neeche wala edge ab smooth scoop hai aur
sliver taqreeban khatam, lekin throat/neck top edge ab bhi jagged
hai, shoulder skin blocks/slabs dikhte hain, tattoo strap ke neeche
kuch zyada hi chhup gaya hai.

## 4. Faces identity pass 5, chars 5-9 (AQ gap 4)

Sirf geometry (paint nahi): brow arch/thickness/drop/spacing, eye
scale/offset, mouth width/height/depth, jaw, cheek, head width,
chin/face length, nose strength/width — sab ka spread barhaya.
Misal: eye scale 5:1.04 6:0.84 7:0.78 8:1.22 9:0.88; mouth width
5:0.94 6:1.18 7:0.82 8:0.81 9:1.23; jaw 5:+0.135 6:-0.045
7:-0.105 8:+0.170 9:+0.125.
Proof: `v64au-faces-composite.png`, `v64au-identity-composite.png`,
`v64au-char{5,6,7,8,9}-facefront.png`.
**Gap:** chehre pehle se zyada alag hain lekin base ab bhi
Vitruvian-family hai. Sheet identity 100% nahi.

## 5. Omer feedback 12 Dec 19:43 PKT (alag section)

### 5.1 Lobby grip — haath grip ke andar ghus rahe thay

Teen root causes mile aur fix hue (`character_preview.gd`):
1. Gun origin receiver height par hai, grip handle ~90mm neeche
   latakta hai — palm origin par plant hoti thi, receiver/trigger
   guard ke andar, ungliyan handle ke saath saath. Ab palm
   mid-handle par: origin palm se 45mm gun-up par.
2. Torso clearance do jagah add ho rahi thi (IK target + gun
   plant) — gun dono palms se 35mm aage dhakel di gayi thi.
   Clearance ab sirf IK target mein hai.
3. Lobby idle clip ungliyan SEEDHI key karta hai (ready clip
   pre-curled hai), is liye LifeRig offset hi poora wrap hai —
   curl 1.16 par bend sirf 42° tha, ungliyan splayed. Ab
   right 1.95 / left 1.85 / pistol-melee 2.05.
   Left palm target bhi world-up ki jagah gun-space fore point
   par gaya (diagonal low carry par 48mm off tha).

Metric lobby Viper (`logs/au-lobby-final.log`, pehle
`logs/au-lobby2.log`):
- Right palm grip point se: 41mm -> **6mm**; elbow fold 87°
  (baazu fold wazeh).
- Left palm handguard/fore point se: 41mm (beech mein 48mm) ->
  **9mm**; elbow fold 138°.
- Fingertip axis distance / bend, right: Index 102mm/52°
  (trigger loose), Middle 59/73°, Ring 45/76°, Pinky 22/82°,
  Thumb 19/73°. Left: Index 51/61°, Middle 28/78°, Ring 29/83°,
  Pinky 27/92°, Thumb 54/42°.
Proof: `v64au-lobbygrip-full.png`, `v64au-lobbygrip-right.png`,
`v64au-lobbygrip-left.png`, `v64au-lobbygrip-side.png`.
**Gap:** left thumb ab bhi 54mm axis se hai; index trigger par
loose hai (design). Fingers ab gun ko cover/wrap karti dikhti hain.

### 5.2 Sneeze animation poori, rare, gated

Purani sneeze har ~1 minute, do-haath gun par bhi chalti thi.
Ab (`character_preview.gd`):
- Timer 1500-2100s (25-35 min) random; waqt aaye aur gate band
  ho to 60-180s baad dobara try, trigger nahi hoti.
- `sneeze_allowed()`: sirf jab lobby weapon hidden ho YA pistol
  ek haath mein ho. Do-haath weapon par **kabhi nahi** (melee par
  bhi nahi — Omer ke alfaaz pistol/no-gun thay). Wave bhi isi
  gate par hai taake left haath grip na chhore.
- 3.6s phases: pocket tak haath (0-.18), tissue bahar (.18-.30),
  naak tak (.30-.48), windup sar peeche (.38-.48), sneeze shake
  3 jhatke sar/spine pitch+roll (.48-.64), hold (.64-.78),
  tissue wapas pocket (.78-.92), settle (.92-1).
- Tissue quad 0.11x0.12, double-sided, sirf t .18-.92 visible,
  unfold/refold scale, left hand ke saath.
Verify (`logs/au-lobby-final.log`): Viper `allowed=false
debug=false`; pistol `allowed=true debug=true`, frames t=.10/.25/
.45/.56/.70/.85, tissue sirf beech wale frames mein, end par
`beh="" tissue=false`.
Proof: `v64au-sneeze-sequence.png`, `v64au-sneeze-0..5.png`.
**Gap:** tissue ab bhi saada safed quad hai, haath mein pakra
hua crumple nahi lagta; pocket tak haath exact pocket par nahi,
qareeb jata hai.

### 5.3 Gun-body clipping lobby idle sway

Gun sway aadha kiya (0.012+0.018 -> 0.006+0.009), low-carry
grip_local mein 35mm forward torso clearance, left palm target
ab wohi sway track karta hai jo gun plant use karta hai (pehle
left target sway track nahi karta tha — 58mm lobby error).
Metric: gun axis se torso axis (hips->neck) min distance
**0.247m**, torso radius ~0.16m — yani ~87mm clearance is pose
mein. Proof: `v64au-lobbygrip-full.png`, `v64au-lobbygrip-side.png`.
**Gap:** sway ke har phase ka alag metric nahi liya; ready pose
mein clearance relaxed weight ke saath blend hoti hai. Phone par
idle dekh kar confirm Omer karega.

### 5.4 Sab characters ek height + gun proportion

GLB bind head-top: chars1-4 ~2.045-2.052m, chars5-9
~1.951-1.962m. Purani flat scale 0.92 par soldiers ~1.89m,
vitruvian ~1.80m thay — capsule 1.8m hai, soldiers zyada lambe
thay. `CharacterLook.model_scale()`: 1:0.877 2:0.877 3:0.880
4:0.877 5:0.921 6:0.919 7:0.923 8:0.922 9:0.917 — sab head-top
~1.80m. Preview aur player dono use karte hain.
**Note:** `player.gd` mein AU ki sirf EK line hai
(`inst.scale = Vector3.ONE * CharacterLook.model_scale(_char_id)`,
line 645) — baaki player.gd diff doosre child ka hai, chhua nahi.
Gun scale file AU ne nahi chhui — **AV ke liye note:** soldiers
4.6% chhote hue hain, gun proportion dobara check kare, khaas
taur par chars1-4 ke saath gun bari na lage.
Proof: `v64au-height-lineup.png` (ids1-9 ek saath, sar ek line
mein), `logs/au-lineup.log` (in-engine AABB top 1.60-1.65m —
ye merged-mesh bind AABB hai, asal head-top bind measure ~1.80m;
lineup tasveer asal visual proof hai, posture alag hain).

## 6. Verify

- Godot `--import` final: exit 0, **0 SCRIPT ERROR**
  (`logs/au-import-final.log`).
- Lobby harness final run exit 0, 0 SCRIPT ERROR
  (`logs/au-lobby-final.log`); lineup exit 0 (`logs/au-lineup.log`);
  chars5/9 run timeout par ruka (parallel load) lekin shots mil
  gaye, 0 SCRIPT ERROR (`logs/au-chars59b.log`).
- Composites: `v64au-before-after.png`, `v64au-faces-composite.png`,
  `v64au-identity-composite.png`, `v64au-char5-composite.png`,
  `v64au-sheet4-composite.png`, `v64au-hairline-composite.png`,
  `v64au-sneeze-sequence.png`, `v64au-height-lineup.png`.
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi hai.

## 7. Files touched (AU)

- `project/scripts/character_look.gd` — thumb opposition/curl,
  Char9 card geometry/threshold, Char5 chest/neck/tattoo/pauldron,
  faces pass 5, `model_scale()`.
- `project/scripts/character_preview.gd` — equal-height scale,
  lobby grip plant/curl/clearance/left-target, sneeze gate/timer/
  phases/tissue, wave gate.
- `project/scripts/player.gd` — sirf ek line model scale (oopar note).
- `project/tools_src/gen_char_gate_au.py` (naya, idempotent),
  `project/assets/textures/vit_hair_cards9.png`,
  `vit_hair_shell9.png` (regenerated).
- Harnesses: `project/scripts/dev_v64au_chars.gd`,
  `dev_v64au_hands.gd`, `dev_v64au_lobby.gd` + unki `.tscn` scenes.
- `tools_src/make_compare_au.py`, screenshots `screenshots/v64au-*.png`,
  logs `logs/au-*.log`, ye doc `CHAR-GATE-AU.md`.
- Guns/map/HUD/lobby-bg/version/release files nahi chhuay.

## 8. Honest gaps — gate NOT met

- Char9 hair close zoom par card-strip chunky; realistic nahi.
- Char5 throat edge jagged, shoulder slabs, tattoo zyada chhupa.
- Faces Vitruvian-family base; sheet identity 100% nahi.
- Left thumb handguard axis se 40mm (stand) / 54mm (lobby).
- Sneeze tissue saada quad; pocket reach approximate.
- Gun-body clearance har sway phase par measured nahi.
- Height AABB metric bind-mesh based hai; visual lineup barabar hai.
- Phone test (touch/gyro/FPS/content update) Omer par baqi.
