# CHAR GATE HI — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Magar do puranay
maslay asal wajah se band hue: Char5 safed slits GAYAB, necklace strings
GAYAB, Char7 kala X + skin slit GAYAB (centre fringe strip halki baqi).
Identity teeno ki reference se ab bhi door hai.

## Naapi hui root causes (blind tint nahi)
- **Char5 slit = runtime blink lid shell, hair/eye geometry nahi.**
  Saboot chain: merged-surface hide (diag5) mein slit har surface hide par
  baqi; hair unshaded laal karne par bhi pale (diaghi2); aik hi instance
  par cumulative hide (diaghi4) mein PerfMergedBody hide karne par do pale
  crescents akelay reh gaye, gear (@MeshInstance) hide par gayab.
  Naap: Char5 baked eye centre Head-bone holder mein y0.047/z0.116 hai
  (eye y1.756–1.774, Head bind y1.718), magar _attach_gear sab
  Vitruvian ke liye eye_y=0.112 rakhta tha — blink lid aankh se 71mm
  oopar bob par baitha tha. Char6/8/9 eye_y 0.112 durust hai, Char7
  eye y0.121/z0.202 (chehra aage) — lid mathay mein dhansa tha.
- **Shell centre offset:** hair shell centre z Char5 −0.030 / Char7
  −0.035 / Char1 −0.022 vs head centre +0.011 / 0.000 / +0.001
  (Char8 cap aligned −0.022/−0.021, arc gayab barqarar). Fringe shell
  z Char5 0.089 < matha 0.104@y1.78, Char7 0.083 < 0.108@y1.87,
  Char1 0.085 < brow 0.110 — fringe mathay ke peeche thi.
- **Char5 necklace loop** y1.594–1.809 x±0.085 chehray ke side strings
  thi; pendant y1.521–1.539 alag node hai.
- **Char7 tab:** gate-deform sweep_y 1.868 = brow top 1.865, centre
  shell/cards level hokar kala tab; front_tip dip bhi tha.
- Char5 brow motai 0.015, eye chaudi 0.018 recessed (iris z0.070 vs
  brow 0.089). Char1 socket band y1.933–1.969 eye ke neeche, eye
  z0.105 lid 0.106 ke barabar proud.

## Fix
- character_look.gd: per-char measured eye_y/eye_z table (1: .131/.099,
  2: .129/.108, 3: .128/.108, 4: .130/.106, 5: .047/.116, 6: .112/.111,
  7: .121/.202, 8: .112/.112, 9: .112/.110). Char7 gate sweep_y
  1.868→1.880 (brow se oopar).
- GLB Char1/5/7 hair+scalp+cards LOD0/1/2 rebuild: cz_edge/cz_top aage
  (Char5 −0.002/−0.020, Char7 −0.004/−0.020, Char1 −0.010/−0.028),
  rzb barha kar back wahi; groove/clump halka up (fold amp×n
  .043–.056 < radius); sweep zyada; Char5 edge centre 1.790, Char7
  lift 0.006. Final shell z Char5 y1.78 par 0.107 > matha 0.104,
  cards 0.117.
- Char5 eye/pupil 1.18× + z+0.006 (iris 0.076, brow 0.087 se peeche,
  eye buried nahi), brow 0.65× patli (y1.774–1.784), lid/lash z+0.004.
  Necklace neck-loop mein compress: y1.545–1.635 x±0.073, accessory
  delete nahi, pendant chest par wazeh.
- Char1 socket z−0.008 peeche + 0.88×, eye z−0.004 sink.
- Char8 geometry chhui nahi; cap zmax 0.075 > brim 0.066, arc gayab.

## Verify
- Winding/normal: HI 27 WIND + 90 VERIFY, HI2 18 WIND + 18 VERIFY,
  outward 0.983–1.000, degen 0 (rebuilt/deformed prims). Flipped:
  Char5/7/8/9 [] har LOD; Char1 file sirf purane Char3/Char4.
  Char7 eye prim degen48 pehle se hai, chhua nahi.
- Heights (lineup, pose-timing variance ke saath): Char1 1.632–1.636,
  Char5 1.600–1.604 (final2 AABB 1.540 pose-bow variance), Char7
  1.593–1.607, Char8 1.603–1.605, Char9 1.594–1.597; soles ~0.
- Grip final2: Char1 R6/L5mm clear_min 0.151; Char5 R6/L3mm
  clear_min 0.069–0.084 — variance band barqarar.
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2, extensionsRequired
  none — 15 files QA pass. Fresh --import before/final/final2;
  chars/lobby1/lobby5 exit 0, script error 0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi. version.json/updater/lobby stamp/cloud chhue
  nahi. Gun files doosre agent ki hain.

## Saboot (6400×928 wide composites)
- screenshots/v111hi-char5-before-final2.png (slit+strings gayab)
- screenshots/v111hi-char78-before-final2.png (X gayab, Char8 arc gayab)
- screenshots/v111hi-char1-before-final2.png
- screenshots/v111hi-height-char9-before-final2.png
- screenshots/v111hi-lobby-before-final2.png (lobby5/Char5)
- screenshots/v111hi-rewear-before-final2.png, v111hi-rewear78-before-final2.png
- Diag: v111hi-diaghi-sheet.png, v111hi-diaghi2-sheet.png,
  v111hi-diaghi4-sheet.png (crescents akelay = gear lid saboot),
  v111hi-diag5-sheet.png.
- Logs: logs/hi-measure*.log, hi-dry.log, hi-surgery.log,
  hi2-surgery.log, hi-measure-final.log, hi2-measure-final.log,
  hi2-qa.log, hi2-flipped.log, hi-before-*.log, hi2-final-*.log,
  hi-diaghi*.log. Tools: tools/free_chars/hi_*.py, hi2_glb_surgery.py,
  harness project/scripts/dev_v111hi.gd + scenes/dev_v111hi.tscn.

## Baqi gaps (imandaar)
- Char5: slit/strings band, magar bara bob dome, tang/sapaat chehra,
  chhoti aankhen — identity reference se door; strand realism kamzor.
- Char7: X/skin slit band, centre fringe strip halki baqi, kala smooth
  cap read baqi, chehra lamba/chauda identity gap.
- Char1: bowl/cap read baqi, grey socket eye halka baqi.
- Char8: arc gayab, muted navy cap + lambi identity gap baqi.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke device test
  baghair sabit nahi.
- Agla qadam: head/face proportions + hair strand realism (identity),
  Char7 fringe centre strip, Char1 crown shape — slit/X wala chapter
  band hai, dobara hair tuning se mat kholo.
