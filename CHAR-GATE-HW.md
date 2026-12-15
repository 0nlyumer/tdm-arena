# CHAR GATE HW — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char1
aankhen khuli (aperture 12->15mm), sleepy kam, slab beret halka
kam lekin baqi; Char8 underside band patli line, pole speck final
shot mein nahi, arc barqarar; Char5 mouth peer height (39mm),
frog/identity ab bhi door; Char7 slit gone barqarar (exposed 0),
geometry chhua nahi.

## Naapi hui root causes (logs/hw-measure.log, hw-measure2.log)
- **Char1 sleepy:** lid cover 5mm, aperture 12/17mm, **lash centre
  = eye centre +1mm** (peers lash eye top par/ooopar), browLo-lidTop
  -6mm, eye socket se 11mm proud. Beret: hair xw196-202 y1.96-98
  full width, top10mm n1215 flat, front cz0.083 vs forehead
  cz0.046@y1.96 = 37mm overhang.
- **Char8 band/speck:** brim prim Char8Cap material (base 0.08,
  doubleSided), ny<-0.5 frac 0.48, thick 9-12mm flat y1.908-21 =
  kaala underside band; speck: head ymax1.953 vs cap ymax1.955,
  sirf 2mm gap pole par.
- **Char5 frog/bob:** mouth 70x36 peers h39, nose cz0.087
  xw0.148@1.80, bob xw185 rzf0.13 bulge0.082 smooth helmet.
- **Char7:** runtime front raycast y>=1.90 exposed 0/736,
  near-miss gap0-3mm cells 0, minGap 7.4mm — regression nahi,
  sirf identity verify.

## Fix (GLB LOD0/1/2, tools/free_chars/hw_glb_surgery.py)
- Char1 eye: lidUp +2.5mm (cover 5->3mm, aperture 12->15mm),
  lash +4.5mm (centre eye centre +1->+6mm), brow +1.5mm, eye
  hy1.05 (h17->18) sink aur 1mm (zmax0.094->0.093, proud 10mm),
  iris UV aur x1.12/y1.08 (L/R alag accessor 209/215). Googly
  wapas nahi aaya final shot mein.
- Char1 hair rebuild: rx0.084->0.0815, rzf0.094->0.091,
  slope0.78->0.83, crown_p1.00->1.08, bulge0.060->0.045,
  groove0.006->0.0065, clump0.015->0.016. Hair w196->191,
  fringe bins 1.974-2.000 brow se oopar barqarar, centre_ymin
  1.990, dry top-exposed 24 side/back cells (HV19), centre 0.
- Char8: brim tip tilt +6mm aur, mid thin aur 20%, +2mm oopar
  (tip y1.917-21->1.923-27); cap pole +3mm wide gaussian
  (ymax1.955->1.958, head1.953 se 5mm gap). Arc verify brim
  zmax0.099 > cap front zmax0.068 barqarar, aankhen clear.
- Char5: mouth wx1.04 hx1.08 (70x36->72x39 peer height), seam
  cap0.068 barqarar (seamzmax0.068, zmax0.074); nose tip -1.5mm,
  wings -3%, cheek +1.5% (xw@1.80 0.148->0.150), jaw -1.5%,
  chin +1mm, bridge +1mm. Bob rx0.082->0.081, rzf0.130->0.127,
  bulge0.082->0.080, groove0.0018->0.0021, clump0.0055->0.0060,
  sweep_dy-0.012->-0.009; fringe +x bins 1.839-40 aankh clear.
- Char7/eye/pupil/brow/lid/lash/wet/tee identity-verify prims;
  rewearable mats/nodes chhue nahi.

## Verify
- Winding/normal: 255 VERIFY + 18 WIND lines, outward_frac
  0.873-1.000, degen0; shared-accessor check sab prims
  (logs/hw-surgery.log). Flipped final: Char5/7/8/9 [] har LOD;
  Char1 sirf purane Char3/Char4 cards/cap (logs/hw-flipped.log).
- Heights final 1.638/1.592/1.605/1.604/1.596 (Char1/5/7/8/9)
  vs before 1.637/1.590/1.602/1.607/1.597 — pose variance band;
  soles ~0/-0.002.
- Grip lobby Char5: base R6/L9mm, final R6/L16mm (pose variance,
  haath geometry chhua nahi).
- Blink chars1-9 open/closed final; mats 86/26/18/19/20,
  clips 50/50/2/2/2, extensionsRequired none — 15 files QA pass
  (logs/hw-qa.log).
- Fresh --import before + final; chars/blink/lobby exit0,
  script error0. Rewearable Char1/5/7/8 composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Heavy runs HU guns ke saath sequential (pgrep -x + RAM check,
  gate-wait loops har run se pehle); OOM nahi.

## Saboot (6400x928 wide composites)
- screenshots/v111hw-char1-before-final.png
- screenshots/v111hw-char78-before-final.png
- screenshots/v111hw-char5-before-final.png
- screenshots/v111hw-height-char9-before-final.png
- screenshots/v111hw-lobby-final.png
- screenshots/v111hw-rewear-before-final.png,
  v111hw-rewear78-before-final.png
- Blink: v111hw-blink15-final.png, v111hw-blink78-final.png,
  v111hw-blink2346-final.png, v111hw-blink9-side-final.png
- Logs: logs/hw-measure.log, hw-measure2.log,
  hw-measure-after.log, hw-dry.log, hw-surgery.log, hw-qa.log,
  hw-flipped.log, hw-before-chars.log, hw-final-*.log,
  hw-import-*.log. Tools: tools/free_chars/hw_*.py; harness
  project/scripts/dev_v111hw.gd + scenes/dev_v111hw.tscn.
  Backup: tools/free_chars/work/hw-backup/ (12 GLBs LOD0/1/2).

## Baqi gaps (imandaar)
- Char1: slab beret baqi (hair volume rebuild asal hal), iris
  ab bhi bara, identity door.
- Char8: cap mushroom silhouette baqi, brim band patli lekin
  dikhti hai, identity gap.
- Char5: frog mouth/naak + bob bowl baqi, identity door —
  face re-sculpt chahiye, deform band khatam honay wala hai.
- Char7: fringe band/cap kinara halka baqi, lamba chauda chehra.
- Phone touch/gyro/FPS Omer ke device test baghair sabit nahi.
- Agla qadam: Char1 hair volume + Char5 face re-sculpt,
  Char8 cap profile, Char7 fringe strand breakup.
