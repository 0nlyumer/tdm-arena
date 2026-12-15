# CHAR GATE HF — edge-mapping root cause, mask/sleeve fix, Char5/7 partial

**Gate NOT met. 100% ya near-100% ka dawa nahi — Char1 dark
mask band aur detached sleeve-tube khatam hue, magar flat
cap/bowl fringe baqi hai; Char5 safed slits chhote hue magar
baqi hain, curtains + bara forehead + identity door hai;
Char7 centre fringe tab/notch aur kaala cap baqi hain.**
No commit, no release, no version bump (v5.11.0/code61 +
Content v15 barqarar, version.json nahi chhua, kuch staged
nahi — `git diff --cached` khali verify). Updater/lobby
stamp/cloud nahi chhuay. Before shots fresh `--import` ke
baad, final shots har rebuild (HF + HF2 + HF3 corrective)
ke baad fresh `--import` ke baad. Guns HB/HC process running
mila (blender detail_guns, godot hb-after); heavy runs
sequential, RAM available ~0.7–1.7Gi check karke chalaye.

## Root cause naapa (logs/hf-measure*.log)

HE shell `edge_y` mein front/back ulta map tha (`a = pi - a`):
controls ka front wala hissa back par aur back wala front par
lag raha tha. Measured edge profile:

- **Char1:** front ymin **1.916** vs brow top 1.982 / eye top
  1.964 — fringe aankhon ke neeche, front-sector 1774 verts
  brow se neeche, centre-front 354 below brow = dark mask
  band (shadow nahi, geometry). Back ymin 1.974.
- **Char5:** front ymin **1.684** / back 1.790 vs brow 1.786 —
  fringe munh ke level par buried, visible hairline oopar
  (bara forehead), seedhi curtains. Skin/eye-in-front cells
  20. Cards material base 0.62/0.30/0.16 rust vs hair
  0.16/0.11/0.08; Char1 cards base **0.80 grey** vs hair
  0.16/0.12/0.09 (measured mismatch, blind tint nahi —
  cards/scalp pbr factor hair prim ke barabar kiya, mats
  count barqarar). Safed slits = lid/eye-white prims
  (x ±0.025–0.047, y1.757–1.777, z0.065–0.071) shell groove
  dip se bahar jhaankte hue.
- **Char7:** front ymin **1.826** / back 1.863 vs brow 1.865,
  centre-front 164 below brow = centre notch/tab.
- **Char1 sleeve:** shirt torso x±0.16, skin arms alag prim,
  koi sleeve node nahi — shoulder gap, detached forearm tube.
  Arm joint (0.225,1.684), elbow (0.396,1.469).
- **Char8 arc barqarar khatam:** brim zmax0.066 < cap0.072
  (y1.93, margin6mm). Geometry nahi chhui.

## Fix (HF + HF2 + HF3 corrective)

Char1/5/7 × LOD0/1/2 (9 files) Hair+Scalp+Cards rebuild:
edge mapping theek, edge controls brow ke oopar refit
(Char1 front1.986, Char5 1.792, Char7 1.880 + centre lift),
front slope (vertical cap wall kam), superellipse corners,
groove/clump kam (shell lid/brow mein na dhase), cards
420/260/170 narrower, front-centre tip hang kata. Char5 bob
taper/wave, rzf barhaya taake shell lid/eye clear kare.
Char1 TeeWhite prim mein short-sleeve tubes append (asal tee
verts barqarar, Shoulder/Arm skin, rewearable material wahi;
sleeve winding pehle 0.500 = aik side flipped naapa, theek
karke outward 0.991–1.000). Node naam/skin/clips barqarar;
eye/brow/lash/wet/cap/tee(shared check) nahi chhuay, aankh
bury nahi ki.

- **Char1:** front ymin 1.916→**1.978**, centre ymin **1.986**,
  centre below-brow 354→**0**, below-eye-top 1238→**0**,
  top-exposed 0 — mask band final shot mein khatam, chehra
  saaf. Sleeves shoulder se jude, rewear mein laal sleeve
  bhi recolour hota hai. Magar flat cap/bowl fringe aur
  socket-grey aankhein baqi.
- **Char5:** front ymin 1.684→**1.779**, centre ymin **1.788**,
  centre below-brow 312→**0**, skin-in-front cells 20→**4**,
  hairline-cells (HE range) 1→**0**, top-exposed (HE
  threshold) 4 barqarar. Slits chhote hue magar **final shot
  mein baqi hain**; curtains, bara forehead, wide/flat
  identity ab bhi door.
- **Char7:** front ymin 1.826→**1.875**, centre ymin **1.885**,
  centre below-brow 164→**0**, front below-brow 892→**39**
  (temple), top-exposed (HE threshold) 7→**0** dry; final
  measure (sakht threshold) 4. Centre fringe tab/notch
  chhota hua magar **baqi hai**, kaala cap bhi.
- **Lobby:** grip Char1 before R6/L5 final **R6/L5**, clear
  before0.160 final0.195. Char5 grip before R6/L3 final
  **R6/L3**, clear before0.069 final0.080 — variance band
  baqi.
- **Flipped prims final:** eye/brow/lash/wet/cap/scalp/
  hair/tee keys ke saath Char5/7/8/9 × LOD0/1/2 = [];
  Char1 file mein sirf pehle se mojood Char3/Char4 MhCards
  (+LOD2 Char3Cap) negative — HF ne nahi chhuay
  (logs/hf-measure-flipped.log).

## Verify / metrics

- **Height parity final (lineup head_top):** char1 1.633,
  char5 1.601, char7 1.609, char8 1.603, char9 1.595;
  soles ~0 (char1 −0.002). Scale nahi chhua.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots
  before+final verify (Char1 sleeve samet); material count
  barqarar (86/26/18/19/20).
- Char1 + Char5/7/8/9 LOD0/1/2 (15 files)
  **extensionsRequired none** sab par; clips LOD0 Char1/
  Char5 50, Char7/8/9 2 barqarar. QA `logs/hf-qa.log`.
- Winding/normal verify har rebuild prim: HF/HF2/HF3 har
  pass 30 WIND + 30 VERIFY lines (hair/scalp/cards ×9 +
  sleeve ×3), outward_frac 0.991–1.000, degen0; shared
  accessor check eye/brow/lash/wet/cap/scalp/hair/tee samet.
- Godot import (before+HF+HF2+HF3 final) + chars +
  lobby1/5 har dafa exit 0, script error 0.
- Evidence: shots `screenshots/v111hf-*` (111), wide
  composites 6400×928: `v111hf-char78-before-final.png`,
  `v111hf-char5-before-final.png`,
  `v111hf-char1-before-final.png`,
  `v111hf-height-char9-before-final.png`,
  `v111hf-lobby-before-final.png`,
  `v111hf-rewear-before-final.png`,
  `v111hf-rewear78-before-final.png`. Logs `logs/hf-*.log`,
  `logs/hf2-*.log`, `logs/hf3-*.log`.

## Files touched (HF scope)

- `tools/free_chars/hf_measure.py`, `hf_measure2.py`,
  `hf_glb_surgery.py`, `hf_composites.py`, `hf_qa.py`,
  `hf_flipped.py`
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1
  hair/scalp/cards rebuild + tee sleeve tubes)
- `project/assets/models_v03/vitruvian_char{5,7}.glb`,
  `models_v10/vitruvian_char{5,7}_lod{1,2}.glb`
- Harness `project/scripts/dev_v111hf.gd`,
  `project/scenes/dev_v111hf.tscn`, screenshots, logs,
  ye doc. Guns/map/HUD/version/release/updater/lobby/
  character_look nahi chhuay. Kuch bhi staged nahi.

## Honest gaps (gate kyun NOT met)

1. Char1 mask/sleeve khatam (centre below-brow 0, sleeves
   jude) — magar flat cap/bowl fringe, socket aankhein,
   forearm tube sleeve ke neeche baqi.
2. Char5 fringe seat theek (centre1.788, cells0) — magar
   safed slits baqi, straight curtains, bara forehead,
   wide/flat identity door.
3. Char7 centre below-brow 0, top-exposed dry0 — magar
   centre fringe tab/notch aur kaala smooth cap baqi.
4. Char8 arc slit barqarar khatam; navy muted cap +
   lamba face baqi.
5. Hair ab bhi strand-real nahi — shell+ribbons par
   texture/groove read kamzor hai; asal agli fix strand
   density/flow + fringe shape hai, sirf shell nahi.
6. Lobby clear_min/grip variance band baqi (Char1 clear
   0.160–0.195, Char5 clear 0.061–0.082).
7. Phone touch/gyro/FPS proven nahi — Omer device test
   baqi.
