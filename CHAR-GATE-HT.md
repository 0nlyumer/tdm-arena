# CHAR GATE HT — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char7
fringe diagonal/wavy zyada, crown speck chhota baqi; Char1
googly halka kam, pancake slab baqi; Char5 mouth peer band mein,
frog/identity ab bhi door; Char8 cap tang, mushroom halka baqi.

## Naapi hui root causes (blind tint nahi, logs/ht-measure.log)
- **Char7 speck:** head poke NAHI — crown-centre 106 cells mein
  gap<0 zero, min gap +1mm (x0.04/z0.015). Asal: (1) UV seam
  front-centre phi=0, shell tex col0 lum0.246 vs mean0.200 /
  colLast0.156 = roshan slit; (2) runtime levelling band
  sweep+55mm + lvl gate1.95 crown-front shell ko ~9mm neeche
  kheench kar head mein dhasata tha; (3) runtime clump amp0.0028
  > 1mm gap. Fringe band: authored centre ymin flat1.883-84.
- **Char1 pancake/googly:** hair front z0.090-0.102 vs forehead
  cz0.046@y1.96 = 44-56mm slab overhang, crown10 zw0.145, top
  band y2.00 n1848/4129. Eye w25/h20 zmax0.101 socket zmax0.083
  se 18mm proud, lidUp sirf top2mm dhakta (y1.961+), mh_eye
  lumMean0.751 darkFrac0.143, tint0.96 vs peers EyeWhite0.52-0.60.
- **Char5 frog:** mouth w57/h28 vs peers w65-92/h39; nose tip
  cz0.091@1.80 chhote chehre (xw0.142 vs peers0.18-0.21) par,
  bridge cz0.076/0.066 peers0.082-0.087/0.072-0.084 se neeche,
  jaw xw0.137@1.70 square. Bob helmet: groove0.0005/clump0.0026
  smooth, fringe centre flat1.858-62.
- **Char8 mushroom:** cap xw0.175@1.88 vs hair0.151/head0.139,
  top disc n479@1.94; brim thick0.015 flat horizontal = kaala
  underside band. Arc brim zmax0.099 > cap0.068 theek tha.

## Fix
- GLB Char7/1/5 hair rebuild LOD0/1/2: phi_off=pi (UV seam
  peeche, geometry periodic wahi; hg shell_mesh spec key),
  Char7 groove0.0026→0.0032 clump0.0075→0.0088 card_w→0.0038
  sweep_dy→-0.030 front_tip→0.009 bulge0.072→0.085
  clump_top_damp0.5; Char1 rzf0.104→0.098 slope0.62→0.70
  crown_p0.88→0.92 lift→0.004 groove/clump up; Char5 bob
  groove→0.0012 clump→0.0040 card_w0.0066→0.0054
  sweep_dy→-0.022 front_tip→0.0075 slope0.26→0.30.
  Dry: C1 top-exposed18=HS hairline85<87 skinfront34<35
  centre_ymin1.988; C5 exposed51<54; C7 exposed5<6.
- Runtime character_look: Char7 sweep 1.886+17diag+4.5wave →
  1.884+20diag+6.0sin95+2.5sin41 (brow top1.869, min ~1.876
  clear), levelling cards0.78→0.62 shell0.76/0.78→0.60/0.64,
  levelling band sweep+55→+12mm, lvl gate1.95→1.915, clump
  amp0.0028→0.0018. Char1MhEye tint0.96→0.64 rough0.30→0.42.
- GLB Char1 eye prims: sink z-4mm, y×0.92/x×0.96 (w25→24
  h20→18 zmax0.101→0.097). Lid/lash/brow/sock move nahi.
- GLB Char5: mouth ×1.15 w57→66, h×1.18 28→32, corners lift,
  seam cap0.068 barqarar; nose tip sink2mm (cz0.091→0.089),
  bridge +3mm (0.076→0.078/0.066→0.068), wings -3%, cheek +2%
  (xw@1.80 0.142→0.145), jaw taper (xw@1.68 0.146→0.142),
  chin +2mm (cz0.068→0.070). Eye/brow/lid/lash/pupil move nahi.
- GLB Char8: cap lower-wall taper8% (xw@1.88 0.175→0.161,
  @1.90 0.173→0.159; upper taper pehli koshish mein cards
  xw0.152@1.92 bahar nikle, backup se restore karke sirf lower
  taper + cards upper tuck12% xw@1.92→0.134), top kinare gol,
  pole dimple1.5mm; brim tip tilt+6mm, mid thick0.015→0.012
  tip0.009→0.007, arc zmax0.099 > cap0.068 barqarar verify.
  Eye/wet/brow/lid/lash move nahi, aankhen clear.

## Verify
- Winding/normal: HT surgery 285 WIND/VERIFY lines outward
  0.904-1.000 degen0; HT2 (Char7/8) 156 lines outward≥0.987.
  Har rebuilt hair/scalp/cards + deformed eye/mouth/face/cap/
  brim/cards + eye/pupil/brow/lid/lash/wet/tee identity-verify
  prims, shared-accessor check sab (logs/ht-surgery.log,
  ht2-surgery.log).
- Flipped final: Char5/7/8/9 [] har LOD; Char1 sirf purane
  Char3/Char4 cards/cap (logs/ht-flipped.log).
- Heights AABB final 1.637/1.589/1.602/1.603/1.594
  (Char1/5/7/8/9) vs before 1.638/1.588/1.600/1.607/1.591 —
  pose variance band; soles ~0/-0.002.
- Grip lobby Char5: base R6/L9mm, final R6/L3mm.
- Blink chars1-9 open/closed final; mats 86/26/18/19/20,
  clips 50/50/2/2/2, extensionsRequired none — 15 files QA pass
  (logs/ht-qa.log).
- Fresh --import before + final; chars/blink/lobby exit0,
  script error0. Rewearable Char1/5/7/8 composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Heavy runs HR guns ke saath sequential (pgrep -x + RAM check,
  gate-wait loops); aik import gate-race mein HR ke saath overlap
  hua, exit0, OOM nahi.

## Saboot (6400×928 wide composites)
- screenshots/v111ht-char5-before-final.png
- screenshots/v111ht-char78-before-final.png
- screenshots/v111ht-char1-before-final.png
- screenshots/v111ht-height-char9-before-final.png
- screenshots/v111ht-lobby-final.png
- screenshots/v111ht-rewear-before-final.png,
  v111ht-rewear78-before-final.png
- Blink: v111ht-blink15-final.png, v111ht-blink78-final.png,
  v111ht-blink2346-final.png, v111ht-blink9-side-final.png
- Logs: logs/ht-measure.log, ht-measure-after.log, ht-dry.log,
  ht-surgery.log, ht2-surgery.log, ht-qa.log, ht-flipped.log,
  ht-before-chars.log, ht-final-*.log, ht-import-*.log.
  Tools: tools/free_chars/ht_*.py; harness
  project/scripts/dev_v111ht.gd + scenes/dev_v111ht.tscn.
  Backup: tools/free_chars/work/ht-backup/ (GLBs LOD0/1/2 +
  character_look.gd).

## Baqi gaps (imandaar)
- Char7: crown speck chhota tan slit ab bhi dikhta hai (seam
  peeche + band chhota ke baad kam), fringe band halka baqi,
  lamba chauda chehra, identity door.
- Char1: pancake slab fringe baqi (crown10 zw0.153, front
  zmax cards0.102→0.097), googly halka kam lekin aankhen ab bhi
  bari safed.
- Char5: frog mouth baqi (w66 peer min par, h32 peers39 se kam),
  naak ab bhi bara read, bob fringe diagonal hui lekin bowl
  silhouette baqi, identity door.
- Char8: cap mushroom halka baqi, brim underside patla lekin
  kaala band baqi, cap top speck baqi, identity gap.
- Phone touch/gyro/FPS Omer ke device test baghair sabit nahi.
- Agla qadam: Char7 strand/card coverage crown, Char1 hair
  volume rebuild + iris scale, Char5 mouth/face re-sculpt,
  Char8 cap profile/button.
