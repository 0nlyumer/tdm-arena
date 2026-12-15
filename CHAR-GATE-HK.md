# CHAR GATE HK — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char5 height
band mein wapas, pale specks gayab, aankhen bari; Char7 googly
double-eye bohat kam (aankhen brow ke neeche saaye mein); Char1
bowl halka kam; blink band lid Char5 par skin-tone almond, disc
khatam. Identity teeno ki reference se ab bhi door hai.

## Naapi hui root causes (blind tint nahi)
- **Char5 height:** skeleton chars5–9 IDENTICAL (Head joint y1.718
  sab, hips/neck bhi), magar Char5 head mesh crown1.865 vs
  6:1.959/7:1.929/8:1.953/9:1.962, eye cen1.765 vs ~1.830–1.839,
  brow1.779 vs 1.855–1.860, hair top1.880 vs 1.948–1.995. Upper
  head ~65–95mm compressed/neeche tha, rig/scale nahi. Harness
  height1.543 vs baqi 1.593–1.642.
- **Char5 specks/small eyes:** 109 head verts shell se bahar,
  shell clearance dmin p5=2.7mm, rx0.068 vs head halfwidth0.066.
  Eye 24×18mm vs Char7 30×20, lid/lash eye-top par, fringe kinara
  brow se sirf ~14mm oopar.
- **Char7 googly:** pupil sirf 6mm, eye white 30×20, UpLid
  y1.845–1.851 pupil top1.841 ke oopar pale oval; eye front z0.116
  brow front0.115 ke barabar proud (HK final shot mein bhi tha).
- **Char1 bowl:** hair xw0.201 flat top band, taper0.94, bulge0.050.
- **Blink disc:** lid width shared 27/28mm baked eye (18–36mm) se
  mismatch, z bulge 4–5mm proud smooth cap, rim curve shallow;
  Char5 lid tone grey/desaturated (face effective 0.757/0.414/0.244
  vs lid 0.516/0.406/0.319, face texture mean × albedo naap).
- **Char8 arc verify:** cap zmax0.075 > brim0.066, arc gayab,
  muted navy barqarar (koi tabdeeli nahi ki).

## Fix
- GLB Char5 LOD0/1/2: head+eye stack vertical lift dy=+55mm·
  ss(1.66,1.80,y) (jaw/shoulders band nahi), hair y_top1.880→1.938,
  fringe edge front +55mm, rx0.068→0.073, rzf/rzb +4mm; eye
  x1.20/y1.18 (29×21mm), pupil x1.10/y1.15, lid/lash +3mm extra.
  HK2: fringe sweep_dy−0.012, taper_lo0.86, bulge0.065.
  After: eye cen1.820, brow1.834, head crown1.920, hair top1.938,
  clearance dmin p5 2.7→5.5–6.4mm.
- GLB Char7: pupil x1.45/y1.45 (6→8.7mm), eye y0.90/x0.96,
  UpLid dy−4.5mm sy0.75, UpLash dy−3.5mm; hair groove/clump/bulge/
  slope/sweep up, taper_lo0.88, card patli. HK2: eye stack sink
  dz−8mm (front0.116→0.108, brow0.115 proud, eye buried nahi —
  head front eye band ~0.099), UpLid dy−3mm aur.
- GLB Char1: taper_lo0.94→0.80, bulge0.050→0.085, crown_p0.30,
  slope0.44, groove/clump up, sweep_dy−0.030, edge front+4mm
  sides−4mm, y_top wahi (height same).
- character_look.gd: blink lid shell geometry almond (rim centre
  gehra/corners oopar, width taper, z bulge0.55→0.34, corner tuck,
  fold crease), lid width per-char baked eye xw naap par
  (24–30mm clamp), depth kam; lid tone per-char measured face
  texture mean × albedo ×0.92 (chars1/5/6/7/8/9), roughness0.88,
  specular0.05; Char5 blink eye_y0.047→0.102, Char7 eye_z0.162→0.154.

## Verify
- Winding/normal: HK 150 + HK2 90 WIND/VERIFY lines, outward
  0.972–1.000, degen0 (rebuilt/deformed prims incl eye/pupil/brow/
  lid/lash/wet/scalp/hair/cards). Flipped: Char5/7/8/9 [] har LOD;
  Char1 file sirf purane Char3/Char4 cards/cap.
- Heights final2: Char1 1.635, Char5 1.593 (before1.543),
  Char7 1.605, Char8 1.606, Char9 1.593; soles ~0/−0.002.
- Grip: Char5 R6/L3mm clear_min0.082 (before0.080); Char1 R6/L6mm
  clear_min0.217 (before0.179, variance band).
- Blink: chars1–9 open/closed, band lid sab par aankh cover;
  Char5 disc khatam, Char1 pale disc halka baqi.
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2, extensionsRequired
  none — 15 files QA pass. Fresh --import before/final/final2;
  chars/blink/lobby1/lobby5 exit0, script error0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi. version.json/updater/lobby stamp/cloud chhue
  nahi. Gun files doosre agent (HH) ki hain; heavy runs us ke
  godot/blender khatam honay ke baad sequential chale (do import/
  blink run HH ke naye process se overlap hue, dono exit0).

## Saboot (6400×928 wide composites)
- screenshots/v111hk-char5-before-final2.png (specks gayab, taller)
- screenshots/v111hk-char78-before-final2.png (googly kam, cap navy)
- screenshots/v111hk-char1-before-final2.png
- screenshots/v111hk-height-char9-before-final2.png (lineup)
- screenshots/v111hk-lobby-before-final2.png (lobby5/Char5 grip)
- screenshots/v111hk-rewear-before-final2.png, v111hk-rewear78-before-final2.png
- Blink: v111hk-blink15-final2.png, v111hk-blink78-final2.png,
  v111hk-blink2346-final2.png, v111hk-blink9-side-final2.png
- Logs: logs/hk-measure*.log, hk-dry.log, hk-surgery.log,
  hk2-dry*.log, hk2-surgery.log, hk-qa.log, hk-flipped.log,
  hk-before-*.log, hk-final*-*.log, hk-import-*.log.
  Tools: tools/free_chars/hk_*.py, hk2_glb_surgery.py,
  harness project/scripts/dev_v111hk.gd + scenes/dev_v111hk.tscn.

## Baqi gaps (imandaar)
- Char5: height/specks/eyes theek, magar bob dome + seedhi fringe,
  frog-mouth/naak, narangi shoulder flaps, identity door.
- Char7: googly bohat kam, magar kala smooth cap read, aankhen ab
  zyada saaye mein (slit), lamba chehra, identity door.
- Char1: bowl halka kam, magar flat cap read baqi, droopy pale
  upper lid, band blink lid halka pale disc.
- Char8: arc gayab, cap muted navy, magar lambi identity gap,
  pale lid crescents.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke device
  test baghair sabit nahi.
- Agla qadam: Char5 mouth/nose/shoulder-flap geometry, Char7 hair
  strand/cap texture geometry, Char1 crown volume/fringe part.
