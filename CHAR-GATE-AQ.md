# CHAR GATE AQ — left palm, melee wrap, char9 card, char5 sliver/faces, identity

Child AQ, 2026-12-12. **No commit** (parent instruction). Gate abhi bhi
**met nahi** — neeche honest gaps. PROGRESS.md / version.json / release
files nahi chhue. Parallel AS hunks (player bot/hud/match waghera)
nahi chhue.

## 1. Left palm residual (AM 19mm)

Root cause: fore-grip wrist target shoulder se 504mm, arm sirf
496mm — two-bone solver clamp palm ko handguard se 9–19mm door
rakhta tha, palm offset se theek hona mumkin hi nahi tha.
Fix: `CharacterLook.solve_arm_ik()` mein clavicle protraction —
target reach ke qareeb/bahar ho to Shoulder bone swing karke arm
origin target ki taraf deficit+6mm (cap 28mm) badhta hai; in-reach
par deficit khatam, bounded/idempotent. Skeleton cm-scale ka
conversion lazmi tha (pehli koshish units ki wajah se no-op thi).
Metrics (char4 stand, `logs/aq-hands-before.log` →
`logs/aq-hands-after.log` / `aq-hands-thumb.log`):
- Viper lpalm_fore 0.009 (AM run 0.019) -> **0.004–0.006**
- wrist_tgt_err 0.009 -> **0.004–0.006**, rpalm_grip 0.001 barkarar

## 2. Melee finger wrap

Root cause: LifeRig curl axis dono haathon par ek hi (RIGHT);
Mixamo finger bones mirrored hain, right haath par curl ungliyon
ko hyperextend karke seedha rakhta tha. AI ka 1.22 multiplier isi
ghalat sign ki compensation thi.
Fix: right-hand curl axis mirror (`-RIGHT`, thumb `-FORWARD`),
right multiplier 1.22 -> 0.98, right thumb curl x1.35, aur melee
par index bhi wrap karta hai (`grip_index_right` 1.45, player +
lobby preview; gun par trigger-loose barkarar).
Metrics (fingertip distance to handle axis / joint bend):
- Machete right: Ind 0.122/1° -> **0.035/93°**, Mid 0.102/15° ->
  **0.019/113°**, Rin 0.096/12° -> **0.007/123°**, Pin 0.085/23°
  -> **0.023/125°**, Thu 0.111/36° -> **0.044/40°**
- Pan right waisa hi (Ind 0.120/1° -> 0.035/92°)
- Viper right Mid/Rin/Pin tips 0.112/0.107/0.090 -> 0.030/0.013/
  0.004; index trigger-loose 0.083/73° (jaan boojh kar)
- Left viper bend 65–89°, tips 0.009–0.033 (barkarar)
Honest: hand closeup camera vest/backpack se occluded hai — proof
metric hai, visual mein ungliyan ab vest ke peeche curled hain,
saamne latki nahi. Right thumb tip ab bhi 44–55mm off axis hai.

## 3. Char9 card / shell

Root cause: card texture 36px clumps + strong sine sweep =
wood-grain blocks; shell texture (1024) bhi waisi hi waves, wahi
dominant read thi; alpha tip solid, scissor threshold 0.10.
Fix (`project/tools_src/gen_char_gate_aq.py`): cards 13px clumps,
2px strand streaks, per-strand tone, strand-varied alpha tip;
shell9 fine strands (26px clumps, 3px strands, low contrast);
Char9Cards scissor threshold 0.10 -> 0.34; fringe level edge par
2mm clump variation. Shell PNG 1,458,557 -> 701,882 bytes.
Note: texture badalne ke baad `--import` lazmi hai, warna purani
ctex render hoti hai (AQ mein ek run isi par gaya).
Result `v63aq-char9-fringe.png`: wood grain khatam, fringe edge
fine strands mein tootta hai. Honest: card strip geometry ab bhi
chunky silhouette hai, realistic hair nahi.

## 4. Char5 sliver + strap faces

Root cause: AM leg-widening ne flat triangular fins chhode jo tank
ke saamne latakte thay; pauldron front lift (+20mm) ke neeche
tattoo ke oopar skin sliver.
Fix: leg shorten +78mm, taper x0.70, tank body mein 44mm tuck
(point buried, strap scoop par merge); ribbon chest ke gird curve
(edges roll back 17mm, centre proud, shoulder crown +8mm);
front under-extension +14mm; pauldron inboard 0.180, footprint
forward (z x1.20/+26mm, rim x1.04), front lift 20 -> 9mm.
Result `v63aq-char5-chest.png` / `shoulderfront`: fins khatam,
strap shoulder cap ki tarah scoop par milta hai, faces curved.
Honest: tattoo ke oopar chhoti skin sliver ab bhi hai; neck/chest
jagged skin edge purana masla barkarar.

## 5. Faces identity pass 4 (chars 5–9)

Geometry (`character_look.gd`): head-width identity (6 x1.02,
7 x1.045, 8 x0.97, 9 x0.985, crown par fade), brow arch/thick/set,
eye scale (6:0.87 7:0.82 8:1.17 9:0.91)/set/height, mouth width
(0.98/1.13/0.87/0.85/1.17) + mouth height, jaw/cheek/nose widen.
Texture (`gen_char_gate_aq.py`, ek dafa, idempotent NAHI):
5 blush/lip + nose freckles, 6 jaw stubble + temple shadow,
7 beard/moustache, 8 blush/lip, 9 freckle bridge + chin stubble.
Net texture size kam (shell9 ki wajah se).
Result `v63aq-faces-composite.png`: paanchon alag parhe jate hain.
Honest: base ab bhi Vitruvian-family hai, sheet identity 100% nahi.

## Proof

- `screenshots/v63aq-identity-composite.png` (AM/AQ labelled:
  faces, char9 fringe/fringeleft, char5 shoulderfront/chest,
  machete/viper/pan handside, viper handgrip)
- `screenshots/v63aq-before-after.png`, `v63aq-faces-composite.png`,
  `v63aq-char5-composite.png`, `v63aq-sheet4-composite.png`,
  `v63aq-hairline-composite.png` (6–8 hairline subset runs mein
  nahi the, facefront use hua — builder comment mein likha hai)
- Harness: `project/scripts/dev_v63aq_chars.gd` +
  `dev_v63aq_hands.gd` (+ scenes; hands mein LEFT/FINGERS metrics
  aur handside/foreside shots), builder `tools_src/make_compare_aq.py`
- Runs: hands before/after/thumb exit 0; chars 5 full + clip audit
  (values AM jaise), 9/6/7/8 quick + rewear char5/char8 exit 0
  DONE; import clean 0 SCRIPT ERROR. Ek chars59 run parallel load
  par timeout kata, key shots sab mile.

## Honest gaps / gate

Gate met nahi: right thumb tip 44–55mm off axis, hand closeup
gear-occluded (metric proof), char9 card geometry chunky, char5
skin sliver + neck jagged edge, faces Vitruvian base, lobby palm
render-verify baqi, phone touch/gyro/FPS Omer ka test baqi —
proven claim nahi.
