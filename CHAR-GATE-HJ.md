# CHAR GATE HJ — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char7 centre
strip GAYAB, Char1 grey shelf halka, Char5 chehra chauda/muzzle kam,
Char8 cap muted navy, blink lid sab chars band aankh cover karta hai.
Identity teeno ki reference se ab bhi door hai.

## Naapi hui root causes (blind tint nahi)
- **Char5 head shear ulta baked tha.** Centre profile: chin/mouth
  z0.165@y1.72, nose 0.104@y1.78, forehead 0.047@y1.80 / 0.021@y1.84
  (Char6 normal 0.099/0.118/0.083). Face front width 0.100@y1.78 vs
  Char6/8 0.170/0.169; hair x±0.076 fringe1.790 top1.880 = bob dome
  + tang muzzle face. Eye y1.765 (normal 1.83 se 65mm neeche).
- **Char7 upper-face shelf:** eye z0.146 / brow 0.157 / forehead
  0.133 vs Char6 0.071/0.091/0.086, nose/chin normal; hair shell
  z0.106 forehead ke peeche tha. **Centre strip = runtime scalp
  sweep −14mm** (cards1.880/shell1.877/scalp1.866, scalp band
  centre forehead par kala rectangle).
- **Char1 grey shelf:** LidLo y1.938–1.946 z0.106 eye front0.101 se
  proud, brow motai h0.023; hair rx0.089 < head halfwidth0.098,
  slope0.42 = flat bowl slab.
- **Blink lid:** shared eye_x0.037 Char5/8 centre se 4–6mm off
  (gate deform ke baad 6:0.034, 8:0.043, Char5 widen ke baad 0.041);
  lid z (eye_z+11.5mm) pupil front se peeche 6/8/9 par — band
  aankh phir bhi dikhti thi (blink shot saboot).
- **Char8 cap:** texture mean 0.277/0.308/0.378 × albedo0.92 =
  halka neela; cap zmax0.075 > brim0.066, arc gayab barqarar.

## Fix
- GLB Char5 head+eye+pupil+brow+lid+lash LOD0/1/2: front-only
  affine z (0.65z+0.55(y−1.76)+0.008, blend z>−0.02 y>1.60) +
  face widen x1.22 (eye stack x1.14, brow x1.08 phir HJ2 x0.85).
  After profile: chin0.102@y1.72, nose0.087@y1.78, forehead
  0.066@y1.80, face width0.123@y1.78. Hair edge centre
  1.790→1.798; HJ2 hair HI specs par wapas (rx0.068 groove0.0012
  clump0.0042) — tang rx+groove se bob par pale spots aaye thay.
- GLB Char7 head+eye stack+brow+temple: dz=−0.042·ss(1.76,1.85,y)·
  ss(0.02,0.09,z), face x1.06. After: forehead0.093@y1.84,
  nose0.123, eye cen z0.106. Hair rx0.093→0.090.
- GLB Char1: LidLo y0.68/z−0.010, Sock z−0.006, Brow y0.62/z−0.002,
  Lash z−0.004; hair rx0.094 slope0.28 crown_p0.18 bulge0.050.
- character_look.gd: Char7 scalp sweep −14mm→−3mm (char9 purana);
  blink eye_x per-char table (1:.032 2:.034 3:.032 4:.031 5:.041
  6:.034 7:.042 8:.043 9:.037); eye_y/z gate+pupil-front naap par
  (Char5 z0.107, Char7 z0.162, 6:0.110/0.108, 8:0.119/0.122,
  9:0.112/0.111); Char8Cap albedo0.92→0.70/0.72/0.78 (muted navy
  0.19/0.22/0.29).
- Eye buried nahi: Char5 pupil z0.062 brow0.075 se peeche, shell
  fringe z0.107 forehead0.066 se aage; Char7 shell0.106 > forehead
  0.093; Char1 eye front0.101 lid0.096 se aage.

## Verify
- Winding/normal: HJ 27 WIND + 177 VERIFY, HJ2 9 WIND + VERIFY,
  outward 0.985–1.000, degen 0 (rebuilt/deformed prims incl
  eye/brow/lash/wet/scalp/hair). Flipped: Char5/7/8/9 [] har LOD;
  Char1 file sirf purane Char3/Char4 cards/cap.
- Heights final2 (pose variance): Char1 1.635, Char5 1.548,
  Char7 1.603, Char8 1.611, Char9 1.594; soles ~0/−0.002.
- Grip: Char5 R6/L3mm clear_min 0.059–0.090 (variance band);
  Char1 R6/L6mm clear_min 0.217. Before Char5 R6/L3 clear0.066.
- Blink: chars1–9 open/closed shots, band lid sab par aankh cover
  (Char8 pehle nahi karta tha, eye_z fix ke baad karta hai).
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2, extensionsRequired
  none — 15 files QA pass. Fresh --import before/final/final2;
  chars/blink/lobby1/lobby5 exit0, script error 0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi. version.json/updater/lobby stamp/cloud chhue
  nahi. Gun files doosre agent (HH) ki hain; heavy runs us ke
  godot khatam honay ke baad sequential chale.

## Saboot (6400×928 wide composites)
- screenshots/v111hj-char5-before-final2.png
- screenshots/v111hj-char78-before-final2.png (strip gayab, cap navy)
- screenshots/v111hj-char1-before-final2.png
- screenshots/v111hj-height-char9-before-final2.png
- screenshots/v111hj-lobby-before-final2.png (lobby5/Char5)
- screenshots/v111hj-rewear-before-final2.png, v111hj-rewear78-before-final2.png
- Blink: v111hj-blink15-final2.png, v111hj-blink78-final2.png,
  v111hj-blink2346-final2.png, v111hj-blink9-side-final2.png
- Logs: logs/hj-measure*.log, hj-dry.log, hj-surgery.log,
  hj2-surgery.log, hj-qa.log, hj-flipped.log, hj-before-*.log,
  hj-final*-*.log, hj-import-*.log. Tools: tools/free_chars/hj_*.py,
  hj2_glb_surgery.py, harness project/scripts/dev_v111hj.gd +
  scenes/dev_v111hj.tscn (blink mode naya).

## Baqi gaps (imandaar)
- Char5: chehra chauda/muzzle kam, magar bob dome + chhoti aankhen
  fringe kinare par, bob par 2 pale specks, identity door.
- Char7: strip/shelf band, magar kala smooth cap read, googly
  double-eye (pale UpLid oval iris ke oopar), lamba chehra.
- Char1: grey shelf halka, bowl/cap read halka baqi, band blink
  lid pale disc.
- Char8: arc gayab, cap muted navy, magar lambi identity gap,
  pale lid crescents.
- Blink band lid sab chars par pale/grey disc read baqi.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke device
  test baghair sabit nahi.
- Agla qadam: Char7 UpLid/eye-white vertical alignment, Char5
  eye size/fringe kinara, lid disc tone geometry se (tint nahi).
