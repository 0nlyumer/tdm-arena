# CHAR GATE HL — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char5 ke
narangi shoulder flaps khatam, Char7 slit aankhen khuli (aperture
11→16mm), Char1 droopy pale lid khatam, Char8 aankhen bari
(18→23mm) crescents kam. Identity sab ki reference se ab bhi door.

## Naapi hui root causes (blind tint nahi)
- **Char5 flaps:** Char5Head prim0 (Char5Face) trapezius fan
  x±0.194 y1.612, xw0.389 vs chehra0.114, shirt xw0.211@y1.62,
  body0.083@y1.58; 70 fan verts Head-weight0.51. Narangi
  triangles shirt se 89mm/side bahar thay.
- **Char5 frog-mouth:** mouth prim z[-0.015,0.029] cen y1.733
  xw60 vs chars6–9 zmax0.080–0.094 cen1.757; chehra front
  z0.087@y1.72 = munh sculpt 58mm andar daba, sirf texture munh.
- **Char5 bob dome:** slope0.20 front wall, taper0.86.
- **Char7 slit:** runtime gate aperture UpLidBot1.841 −
  LoLidTop1.830 = 11mm, pupil top1.843 lid ke neeche band.
  Cap: hair xw0.196, crown10 xw0.108/zw0.142, fringe ymin
  centre1.873–76 seedhi line (runtime sweep levelling).
- **Char1 droopy lid:** blink shell chars1–4 open rim
  eye_y+11.5−1.1×6.0=+5.1mm, eye top +10mm — band shell iris
  ka oopar aadha hissa dhakta tha. Flat cap crown10
  xw0.131/zw0.169.
- **Char8 crescents:** eye18×18 pupil5, lid/lash/wet w24–25
  aankh se chaudi. Cap arc verify: cap zmax0.075 > brim0.066,
  arc gayab, muted navy barqarar (cap chhua nahi).

## Fix
- GLB Char5 LOD0/1/2: head fan soft-cap |x| y-profile par
  (shirt silhouette; x±0.194→±0.103), mouth prim dz+52mm
  (zmax0.081, chehre se 6mm peeche) dy+16mm x0.88 (xw52);
  bob slope0.34→HL3 0.30, taper0.82, bulge0.075, sweep−0.018,
  groove/clump HL3 par wapas kam + rx0.075/rzf0.118 (HL final
  mein crown specks wapas aaye thay, final2 mein aik chhota
  speck baqi).
- GLB Char7: UpLid+4mm UpLash+3.5 LoLid−2 LoLash−1.5 Wet−1
  (gate aperture16mm, eye z wahi front0.108 brow0.115 proud,
  aankh buried nahi); hair slope0.46 groove/clump/bulge up
  taper0.84 sweep−0.020 card patli. character_look.gd Char7
  fringe sweep diagonal 9mm + clump wave (seedhi cap line thi).
- GLB Char1: crown_p0.42 bulge0.10 taper0.76 slope0.50
  groove/clump up rx0.092 sweep−0.036, y_top wahi.
  character_look.gd blink chars1–4: open rim +5.1→+9.5mm
  (pos+15.0, open_h5.2, depth7.5), closed sweep21.5mm+drop3.5.
- GLB Char8: eye x1.28/y1.08 (23×20) pupil1.45 (7mm), lid
  stack x0.94 (23mm) UpLid+2.5 LoLid−1.5; blink lid_w25mm.
  HL2: Char8 LOD0 lash winding andar thi (idx Up/Lo shared
  186/192 cross), flip + normals dobara — front nz
  −0.83/−0.41→+0.83/+0.41.

## Verify
- Winding/normal: HL 144 + HL3 18 WIND/VERIFY lines, outward
  0.961–1.000, degen0 (rebuilt hair/scalp/cards + deformed
  head/mouth/eye/pupil/brow/lid/lash/wet/shared). Flipped:
  Char5/7/8/9 [] har LOD; Char1 file sirf purane Char3/Char4
  cards/cap.
- Heights final2: Char1 1.638, Char5 1.593, Char7 1.608,
  Char8 1.606, Char9 1.594 (before 1.635/1.592/1.602/1.608/
  1.596, pose variance band); soles ~0/−0.002.
- Grip: Char5 R6/L3mm clear_min0.080 (before0.073); Char1
  R6/L5mm clear_min0.170 (before0.146, variance band).
- Blink: chars1–9 open/closed, band lid sab par aankh cover;
  Char1 open droopy khatam, closed pale almond halka baqi.
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2,
  extensionsRequired none — 15 files QA pass. Fresh --import
  before/final/final2; chars/blink/lobby1/lobby5 exit0,
  script error0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi. version.json/updater/lobby stamp/cloud
  chhue nahi. Gun files doosre agent (HH/HM) ki hain; heavy
  godot runs pgrep -x blender/godot + RAM check ke baad
  sequential chale (before lobby runs + HL surgery aik gun
  blender build se overlap hue, sab exit0; 10min wait ke baad
  surgery halki python thi).

## Saboot (6400×928 wide composites)
- screenshots/v111hl-char5-before-final2.png (flaps gayab)
- screenshots/v111hl-char78-before-final2.png (slit khuli,
  Char8 aankhen bari, cap navy arc gayab)
- screenshots/v111hl-char1-before-final2.png (droopy gayab)
- screenshots/v111hl-height-char9-before-final2.png (lineup)
- screenshots/v111hl-lobby-before-final2.png (lobby5 grip)
- screenshots/v111hl-rewear-before-final2.png,
  v111hl-rewear78-before-final2.png
- Blink: v111hl-blink15-final2.png, v111hl-blink78-final2.png,
  v111hl-blink2346-final2.png, v111hl-blink9-side-final2.png
- Logs: logs/hl-measure*.log, hl-dry.log, hl-surgery.log,
  hl2-surgery*.log, hl3-*.log, hl-qa*.log, hl-flipped*.log,
  hl-before-*.log, hl-final*-*.log, hl-import-*.log.
  Tools: tools/free_chars/hl_*.py, hl2/hl3_glb_surgery.py,
  harness project/scripts/dev_v111hl.gd + scenes/dev_v111hl.tscn.

## Baqi gaps (imandaar)
- Char5: flaps gayab, magar bob dome + seedhi fringe, aik
  chhota crown speck, frog-mouth/naak ab bhi, identity door.
- Char7: slit khuli, magar kala smooth cap read baqi, lamba
  chehra, aankhen saaye mein, identity door.
- Char1: droopy gayab, magar flat cap read baqi, band blink
  lid pale almond halka.
- Char8: arc gayab cap muted navy, aankhen bari, magar lambi
  identity gap, lid crescent halka baqi.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke
  device test baghair sabit nahi.
- Agla qadam: Char5 face sculpt (naak/munh/jaw) + bob part,
  Char7 hair strand geometry, Char1 crown volume/fringe part.
