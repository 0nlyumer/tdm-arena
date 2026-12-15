# CHAR GATE HV — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char7 tan
slit final shot mein khatam, fringe diagonal barqarar; Char1 iris
chhota + lid cover, googly kam lekin aankhen aadhi-band/sleepy read
aur slab beret baqi; Char5 fringe aankh se hata, mouth peer band
ke qareeb, frog/identity ab bhi door; Char8 cap pole speck chhota,
mushroom halka kam, brim underside kaala band baqi.

## Naapi hui root causes (blind tint nahi, logs/hv-measure.log,
## hv-measure-c7band.log, HT final crops)
- **Char7 slit:** runtime `_gate_vertex` simulate karke front
  raycast: y>=1.90 exposed skin 0 (seam/band HT fix kaam kar raha
  tha), lekin crown-front near-miss x0.006/y1.924-28 gap sirf
  1.7-1.9mm — pose/skinning/clump se band hokar tan blob wahi
  jagah dikhta tha. Cards alpha<0.34 frac 0.404, shell solid peeche.
- **Char1 slab/googly:** hair front czmax0.086 y1.96-2.00 constant
  (vertical wall) + top band n1838 = beret slab; fringe bins
  2.004->1.961 tez diagonal, left arch par scalp band. Eye w24/h18
  lekin mh_eye dark bbox u0.35-0.65 (UV u0.05-1.0) = iris ~60% eye
  width vs peers pupil/eye 25-40%; lidUp ymin1.961 eye ymax1.962
  sirf 1mm cover (peers 2-5mm); eye zmax0.097 socket0.083 se 14mm
  proud; mh_eye whiteLum0.855.
- **Char5 frog/bob:** mouth w66/h32 vs peers w65-92/h39; nose tip
  cz0.089 xw0.145@1.80 wale chhote chehre par, noseband xw0.051;
  fringe +x bins1.832-34 brow(1.832-42)/eye par girta tha
  (sweep_dy-0.022 zyada diagonal); bob groove/clump smooth helmet.
- **Char8 mushroom/underside/speck:** cap xw0.161@1.88 vs head
  0.139; brim thick0.012 y1.906-18, lower-vert normal ny<-0.5
  frac0.54 = kaala underside band; cap pole cream speck = head
  ymax1.953 = cap ymax1.953, pole par head poke (HT dimple ne
  aur neeche kiya tha). Arc brim zmax0.099 > cap0.068 theek.

## Fix (GLB LOD0/1/2, tools/free_chars/hv_glb_surgery.py)
- Char7 hair rebuild: bulge0.085->0.092, clump_top_damp0.5->0.75,
  groove0.0032->0.0036, clump0.0088->0.0095 + crown-front radial
  push +3.5mm gaussian (hair/scalp/cards, seam peeche HT wala
  barqarar, runtime sweep/band chhua nahi). Near-miss cells
  gap-2..3mm: 2 -> 0, y>=1.90 exposed 0 barqarar.
- Char1 hair rebuild: rzf0.098->0.094, slope0.70->0.78,
  crown_p0.92->1.00, groove0.005->0.006, clump0.013->0.015,
  sweep_dy->-0.006. Fringe bins 1.958-2.004 -> 1.973-2.000
  (brow top1.977, centre1.990 oopar, arch kam). Dry top-exposed
  19 (HT18, cells peeche/side), centre_ymin1.990.
- Char1 eye: sink aur 3mm (zmax0.097->0.094) + yx0.94 (h18->17),
  UV expand centre se x1.55/y1.45 (iris chhota, sclera stretch;
  shared-accessor guard, L/R alag accessor 209/215), lidUp -4mm
  (ymin1.961->1.957, eye top 5mm cover), lash -3mm. Tint chhua
  nahi (HT 0.64 barqarar).
- Char5: mouth wx1.06 (66->70) hx1.12 (32->36), seam cap0.068
  barqarar (zmax0.074 wahi); nose tip -2mm (cz0.089->0.087),
  bridge +2mm, wings -4%, cheek +2% (xw@1.80 0.145->0.148),
  jaw taper -2%, chin +1.5mm. Bob sweep_dy-0.022->-0.012
  (fringe +x 1.832->1.838, aankh clear), groove0.0012->0.0018,
  clump0.004->0.0055, card_w0.0054->0.0048, front_tip->0.0085.
- Char8: cap pole +4mm gaussian (ymax1.953->1.955 > head1.953),
  mid/lower wall taper aur 5% + top kinare gol, cards tuck 4%;
  brim tip tilt +4mm aur, mid thin aur 15% (thick z0.04
  0.012->0.010, tip0.007->0.006), brim +1.5mm oopar. Arc verify
  brim zmax0.099 > cap zmax0.068 barqarar, aankhen clear.
- Eye/pupil/brow/lid/lash/wet/tee identity-verify prims har char;
  rewearable mats/nodes chhue nahi.

## Verify
- Winding/normal: 288 WIND/VERIFY lines, outward_frac
  0.888-1.000, degen0; shared-accessor check sab prims
  (logs/hv-surgery.log). Flipped final: Char5/7/8/9 [] har LOD;
  Char1 sirf purane Char3/Char4 cards/cap (logs/hv-flipped.log).
- Heights AABB final 1.637/1.594/1.602/1.606/1.594
  (Char1/5/7/8/9) vs before 1.638/1.591/1.600/1.601 — pose
  variance band; soles ~0/-0.002 (HEIGHT lines char1-9).
- Grip lobby Char5: base R6/L9mm, final R6/L3mm barqarar.
- Blink chars1-9 open/closed final; mats 86/26/18/19/20,
  clips 50/50/2/2/2, extensionsRequired none — 15 files QA pass
  (logs/hv-qa.log).
- Fresh --import before + final; chars/blink/lobby exit0,
  script error0. Rewearable Char1/5/7/8 composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Heavy runs HU guns ke saath sequential (pgrep -x + RAM check,
  gate-wait loops har run se pehle); OOM nahi.

## Saboot (6400x928 wide composites)
- screenshots/v111hv-char78-before-final.png
- screenshots/v111hv-char1-before-final.png
- screenshots/v111hv-char5-before-final.png
- screenshots/v111hv-height-char9-before-final.png
- screenshots/v111hv-lobby-final.png
- screenshots/v111hv-rewear-before-final.png,
  v111hv-rewear78-before-final.png
- Blink: v111hv-blink15-final.png, v111hv-blink78-final.png,
  v111hv-blink2346-final.png, v111hv-blink9-side-final.png
- Logs: logs/hv-measure.log, hv-measure-c7band.log,
  hv-measure-after.log, hv-measure-after-c7band.log, hv-dry.log,
  hv-surgery.log, hv-qa.log, hv-flipped.log,
  hv-before-chars.log, hv-final-*.log, hv-import-*.log.
  Tools: tools/free_chars/hv_*.py; harness
  project/scripts/dev_v111hv.gd + scenes/dev_v111hv.tscn.
  Backup: tools/free_chars/work/hv-backup/ (GLBs LOD0/1/2 +
  character_look.gd).

## Baqi gaps (imandaar)
- Char7: slit khatam lekin fringe band/cap kinara halka baqi,
  lamba chauda chehra, identity door.
- Char1: slab beret baqi; googly kam lekin lid cover se aankhen
  aadhi-band/sleepy read, iris ab bhi bara; hair volume rebuild
  aur eye-stack rework baqi.
- Char5: frog mouth/naak baqi (mouth70x36 peers h39 se kam),
  bob bowl silhouette baqi, identity door.
- Char8: cap mushroom + brim underside kaala band baqi, pole
  speck chhota lekin dikhta hai, identity gap.
- Phone touch/gyro/FPS Omer ke device test baghair sabit nahi.
- Agla qadam: Char1 hair volume + lid/iris balance, Char5
  mouth/face re-sculpt, Char8 cap profile/button, Char7 fringe
  strand breakup.
