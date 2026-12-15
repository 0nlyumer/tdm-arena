# CHAR GATE HS — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char7
fringe diagonal/wavy halka, speck chhota baqi; Char1 pancake
halka gol, slab fringe baqi; Char5 mouth chauda, frog baqi;
Char8 cap gol, mushroom halka baqi. Identity sab door.

## Naapi hui root causes (blind tint nahi, logs/hs-measure.log)
- **Char7 fringe band:** centre fringe ymin flat 1.883–1.886
  x −0.045..0.03 — runtime sweep wave sin(x·55) period 114mm
  + levelling lerp 0.92 authored variation mita raha tha.
  Brow top 1.869, fringe 16mm oopar seedha band. Crown10
  xw 0.095–0.103 (speck).
- **Char1 pancake:** crown10 zw 0.149–0.160 lamba flat top,
  fringe centre ymin 1.973 brow band (1.963–1.977) par,
  hair xw y1.96 0.188.
- **Char5 frog:** mouth prim w 0.040 vs peers C6 0.076 /
  C7 0.092 / C8 0.068 / C9 0.065; nose czmax 0.093@1.80,
  head eye-band xw 0.137 vs peers 0.18–0.21 — chhota munh +
  bara naak = frog read.
- **Char8 mushroom:** cap xw 0.176@1.88–1.90 vertical wall,
  top disc xw 0.120@1.94 n515 flat; brim thickness
  0.012–0.015, tip zmax 0.099 > cap 0.068 arc theek.

## Fix
- GLB Char7 LOD0/1/2 rebuild: groove 0.0016→0.0026,
  clump 0.0055→0.0075, card_w 0.0046→0.0042,
  sweep_dy −0.020→−0.026, front_tip 0.005→0.0075,
  wave 0.0016→0.0024. Runtime character_look: sweep
  1.888+0.013diag+0.006·sin(55x) → 1.886+0.017diag
  +0.0045·sin(95x)+0.002·sin(41x); Char7 levelling
  cards 0.92→0.78, shell 0.88/0.90→0.76/0.78.
- GLB Char1 rebuild: rzb 0.114→0.105, rzf 0.108→0.104,
  crown_p 0.84→0.88, groove 0.0036→0.0044,
  clump 0.0105→0.0120, card_w 0.0049→0.0045,
  front_tip 0.006→0.0075. Crown10 zw 0.149→0.145.
- GLB Char5: mouth x1.42 (w 0.040→0.057), corners +2mm
  lift, seam cap 0.068 sink barqarar; nose tip sink 3mm
  (y1.802 centre band), wings andar 4%, cheek +3% aur,
  chin +1mm. Eye/brow/lid/lash/pupil move nahi (bury nahi).
- GLB Char8: cap mid taper 6% (xw@1.92 0.154→0.146,
  @1.94 0.120→0.101), top kinare 8mm neeche gol;
  brim tip thickness 0.012→0.009@z0.08, tip widen 8%
  (xw@z0.08 0.080→0.084), arc zmax 0.099 > cap 0.068
  barqarar verify. Eye/wet/brow/lid/lash move nahi.

## Verify
- Winding/normal: 168 WIND/VERIFY lines (logs/hs-surgery.log),
  outward 0.915–1.000, degen0 har rebuilt hair/scalp/cards +
  deformed mouth/face/cap/brim + eye/pupil/brow/lid/lash/wet/
  hair/tee identity-verify prims, shared-accessor check sab.
- Flipped final: Char5/7/8/9 [] har LOD; Char1 file sirf
  purane Char3/Char4 cards/cap (logs/hs-flipped.log).
- Heights final 1.638/1.588/1.601/1.604/1.594 (Char1/5/7/8/9)
  vs before 1.637/1.589/1.602/1.602 — pose variance band;
  soles ~0/−0.002.
- Grip lobby Char5: R palm 6mm, L palm 15mm final
  (base R6/L9, variance baqi).
- Blink chars1–9 open/closed final; mats 86/26/18/19/20,
  clips LOD0 50/50/2/2/2, extensionsRequired none — 15
  files QA pass (logs/hs-qa.log).
- Fresh --import before + final; chars/blink/lobby exit0,
  script error0. Rewearable Char1/5/7/8 composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Heavy godot HR guns blender ke khatam honay ke baad
  sequential chala (pgrep -x + RAM check); final chars
  ke dauran guns cr_lod_regen blender shuru hua, sab exit0.

## Saboot (6400×928 wide composites)
- screenshots/v111hs-char5-before-final.png
- screenshots/v111hs-char78-before-final.png
- screenshots/v111hs-char1-before-final.png
- screenshots/v111hs-height-char9-before-final.png
- screenshots/v111hs-lobby-final.png
- screenshots/v111hs-rewear-before-final.png,
  v111hs-rewear78-before-final.png
- Blink: v111hs-blink15-final.png, v111hs-blink78-final.png,
  v111hs-blink2346-final.png, v111hs-blink9-side-final.png
- Logs: logs/hs-measure.log, hs-measure-after.log, hs-dry.log,
  hs-surgery.log, hs-qa.log, hs-flipped.log,
  hs-before-chars.log, hs-final-*.log, hs-import-*.log.
  Tools: tools/free_chars/hs_*.py; harness
  project/scripts/dev_v111hs.gd + scenes/dev_v111hs.tscn.
  Backup: tools/free_chars/work/hs-backup/ (GLBs LOD0/1/2 +
  character_look.gd).

## Baqi gaps (imandaar)
- Char7: fringe band halka toota, crown speck chhota baqi,
  lamba chauda chehra, identity door.
- Char1: pancake fringe/slab sides baqi, googly aankhen.
- Char5: frog mouth baqi (munh ab bhi peers se chhota),
  naak bara, bob fringe seedhi, identity door.
- Char8: cap mushroom halka baqi, brim underside kaala
  band, identity gap.
- Grip L palm variance; phone touch/gyro/FPS Omer ke
  device test baghair sabit nahi.
- Agla qadam: Char7 strand geometry, Char1 hair volume
  rebuild, Char5 mouth/face re-sculpt, Char8 cap profile.
