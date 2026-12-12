# CHAR GATE AM — palm offset, char9 teeth, strap triangle, faces identity

Child AM, 2026-12-12. **No commit** (parent instruction). Gate abhi bhi
**met nahi** — neeche honest gaps. PROGRESS.md / version.json / release
files nahi chhue.

## 1. Palm offset (grip axis se palm centre)

Root cause: IK target wrist tha, palm centre grip se 5–8cm side par.
Fix: `CharacterLook.hand_wrap_axes()` / `palm_offset()` (finger_dir
52mm + palm_facing 10mm) ek hi jagah; `player.gd` right carry +
left fore-grip (normal + vault hip-carry) IK targets palm offset
minus karte hain; gun placement unchanged (ADS/sight alignment same).
Lobby preview (`character_preview.gd`) bhi same offset — render
verify nahi hua, sirf code path.
Harness `dev_v60af_guns.gd` ab `rpalm_grip` / `lpalm_fore` print
karta hai (palm centre = wrist + hand Y 52mm + hand Z 10mm).

Metrics (char4 stand, logs/am-hands-before.log / am-hands-after.log):
- Viper: rpalm_grip 0.054 -> 0.001, lpalm_fore 0.054 -> 0.019
- Pistol: 0.052 -> 0.004
- Machete: 0.053 -> 0.000
- Pan: 0.058 -> 0.006
Wrist-to-grip ab jaan boojh kar ~0.050–0.060 (wrist ek palm peeche).
Honest: left fore residual 19mm baqi; machete fingers visual wrap
abhi bhi kamzor (palm centre sahi, finger curl pose purana);
right ADS/fire clip pose IK-planted nahi, unchanged; vault palm
plant unchanged. Handgrip closeup camera gear se occluded hai —
proof metric + handfore shot hai.

## 2. Char9 fringe teeth

Root causes teen: (a) 0.92 lerp longest strips sweep se neeche
chhorta tha; (b) sideburn drop levelling ke BAAD front corners
~20mm neeche kheench kar teeth dobara kaat deta tha; (c) sweep
-x side low + 6mm sine.
Fix: sweep 1.866 -> 1.870, sine 6 -> 2.5mm, card strips hard-level
sweep-14mm par (sweep+3mm clamp ne shell ka authored centre opening
skin gap bana diya tha, iter2-4 shots; proud shell +20mm cards ko
occlude kar ke gap aur bara karta tha — wapas AI 5mm, cards front
layer), front fringe band sideburn drop se exempt, clump calm
0.85 -> 0.97, sideways sweep 4 -> 1.5mm.
Result `v61am-char9-fringe.png`: edge blunt/level, centre gap band,
left teeth khatam ke qareeb. Honest: close zoom par card strips
abhi bhi blocky texture hain, realistic hair nahi.

## 3. Char5 strap / pauldron triangle

Root cause: under-extension sirf top touch cover karta tha; front
leg top aur pauldron front point ke beech bare skin triangle;
pauldron front z-0.034 vs strap leg z0.092.
Fix: under-extension band wide (x 0.100–0.144, y 1.42–1.54),
extension 24 -> 38mm out / 10 -> 16mm up; pauldron centre inboard
0.190 -> 0.184, rim/dome x/z scale barhaye, footprint +18mm forward;
strap lower legs scoop line tak short (+38mm), 10% widen, tank mein
16mm tuck — pehle wali taper point aur tez karti thi, hata di.
Result `v61am-char5-shoulderfront.png`: strap top pauldron front se
milta hai, leg ab chest par triangular slab ki tarah nahi latakti.
Honest: tattoo ke upar chhoti skin sliver abhi bhi hai; strap faces
abhi bhi flat hain.

## 4. Faces identity (chars 5–9)

Geometry pass 3 (`character_look.gd`): brow arch/thickness/drop,
eye scale (5:1.02 6:0.89 7:0.84 8:1.14 9:0.93) / set / depth,
mouth width (0.98/1.10/0.90/0.88/1.14), jaw, cheek, nose spread
sab widen.
Texture pass 3 (`project/tools_src/gen_char_gate_am.py`, ek dafa
chalaya, idempotent NAHI — dobara mat chalana): char5 blush+lip,
char6 jaw stubble/cheek hollow, char7 denser beard, char8 blush/lip,
char9 freckle bridge + patchy chin stubble. Net +7,393 bytes.
Result `v61am-faces-composite.png`: paanchon alag parhe jate hain
(red/pale, stubble, beard, cap/blush, freckle/fringe). Honest:
base abhi bhi Vitruvian-family hai, sheet identity 100% nahi.

## Proof

- `screenshots/v61am-identity-composite.png` (AI vs AM labelled:
  faces, char9 fringe/fringeleft, char5 shoulderfront, viper handgrip)
- `screenshots/v61am-before-after.png`, `v61am-faces-composite.png`,
  `v61am-char5-composite.png`, `v61am-sheet4-composite.png`,
  `v61am-hairline-composite.png` (6–8 hairline subset runs mein nahi
  the, facefront use hua — builder comment mein likha hai)
- Harness: `project/scripts/dev_v61am_chars.gd` +
  `project/scenes/dev_v61am_chars.tscn` (quick mode: full/facefront/
  chest + char9 fringe + char5 shoulder shots), builder
  `tools_src/make_compare_am.py`
- Runs: hands before/after exit 0; chars quick 6,7,8,5 exit 0 DONE
  (rewear char5/char8 err=0); char5 clip audit pehle subset run mein
  (logs/am-chars59.log, values AI jaise); SCRIPT ERROR kisi final
  log mein nahi. Parallel load ki wajah se kuch full runs timeout
  par kate, key shots sab mile.

## Honest gaps / gate

Gate met nahi: left fore palm 19mm residual, melee finger wrap,
char9 card texture blocky, char5 skin sliver + flat strap faces,
faces Vitruvian base, lobby palm offset render-verify baqi,
phone touch/gyro/FPS Omer ka test baqi — proven claim nahi.
