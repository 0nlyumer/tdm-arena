# CHAR GATE HQ — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char7
baal ab brown strand read, speck bohat chhota baqi; Char1
baal halka/gol halka, pancake fringe baqi; Char5 teeth dots
gaye/halke, frog mouth baqi; Char8 cap gol, visor aage,
aankhen kam metallic. Identity sab ki reference se door.

## Naapi hui root causes (blind tint nahi)
- **Char7 cap/speck:** shell tex lum p10/50/90
  0.098/0.136/0.216 vs C6 0.133/0.184/0.280, C9
  0.171/0.233/0.350; cards opaque p50 0.116 vs C6/C9
  ~0.15/0.19 — strand contrast crushed, albedo lift 1.42
  akela flat kala mass. Cards alpha threshold 0.06 (baqi
  0.30–0.50), cards front z0.115 eye0.112 se proud.
  Front-crown combined worst gap sirf +3mm, runtime clump
  amp0.0046 radial dip speck banata tha.
- **Char1 pancake:** hair xw y1.94 0.192 / y1.98 0.188
  vertical sides, crown10 xw0.099 zw0.166 flat lamba top,
  mh_hair1 lum p50 0.124, cards threshold 0.09, shell 0.14.
- **Char5 teeth/identity:** mouth prim 3248v, seam zmax
  0.075 centre / 0.066 corner, inner cavity 440v; seam
  bright verts uv v0.66–0.70 skin rgb0.88/0.56/0.37 =
  teeth dots. Head eye-band xw0.141 vs peers0.186–0.213,
  eye outer0.055, nose z0.091 mouth0.081 chin0.064.
- **Char8 mushroom/visor:** cap xw0.176@1.89–91 vertical,
  top disc xw0.113@1.95 (n360) flat; brim tip xw0.055@z0.09
  pointed, zmax0.097 > cap0.068 arc theek. Runtime eye
  dx+7/dy+6.5/dz+3.2mm googly/metallic, brow_x0.044.
- **Char8 Wet winding:** LOD0 tri_nz−0.663, index accessor
  LoLash/UpLash ke saath shared (+0.311/+0.642 theek) —
  shared flip lash tor deta; HQ deform normals recompute
  se flipped saamne aaya (HP authored normals chhupa rahe thay).

## Fix
- Textures (hue-preserving contrast stretch, alpha wahi):
  shell7 lum'=−0.011+1.44·lum (p50 0.136→0.185, p90→0.300),
  cards7 −0.009+1.55·lum (p50 0.116→0.171), mh_hair1 +
  hair_cards1 0.002+1.52·lum (p50 0.124→0.191).
  dt_face5 mouth band centre lip tone blend (seam skin
  0.88/0.56/0.37 → band mean0.739/0.431/0.309).
- GLB Char7 LOD0/1/2: shell rx0.0985 rzf0.106 slope0.42
  crown_p0.42 groove0.0016 clump0.0055 card_w0.0046
  cz_top−0.026 (front-crown worst gap +3→+6mm).
  character_look: hair/cards albedo 1.42/1.28→1.02/0.98,
  cards threshold0.06→0.34, clump amp0.0046→0.0028,
  sweep1.884→1.888 wave0.0045→0.0060.
- GLB Char1: crown_p0.68→0.84 rx0.084 rzf0.108 taper0.60
  bulge0.06 groove0.0036 clump0.0105 card_w0.0049 uv_u5
  cz_top−0.034; HQ3 sweep_dy−0.038→−0.030 front_tip0.0060.
  Albedo1.06/1.02→0.92/0.90, threshold cards0.09→0.30
  shell0.14→0.38.
- GLB Char5: cheek/temple widen (+7% side band), nose
  wings andar, chin+2mm; mouth x0.94 seam cap0.070,
  HQ3 x0.98 cap0.068 (seam zmax0.075→~0.069); eye/pupil/
  lid/lash/brow andar1mm (bury nahi, z wahi), blink eye_x
  0.041→0.040.
- GLB Char8: cap upper taper12%+HQ3 5%, bottom tuck4%,
  front panel peeche4mm, crown gol; brim tip widen16%
  dy−2, HQ3 dz+2 (arc zmax~0.099 > cap~0.064 barqarar);
  eye/pupil/wet/lid/lash dz−1, brow dy−2 dz−1. Runtime
  eye dx0.007→0.004 dy0.0065→0.004 dz0.0032→0.0015,
  brow_x0.044→0.0415 drop0.0005→−0.001, blink eye
  x0.043→0.040 y0.119→0.1165 z0.122→0.120.
- HQ2: Char8 Wet L/R ko apna flipped index accessor
  (676/677) + normals dobara, front nz−0.785→+0.785,
  lash users untouched.

## Verify
- Winding/normal: HQ156 + HQ2 2 + HQ3 27 WIND/VERIFY
  lines, outward0.923–1.000, degen0 (rebuilt hair/scalp/
  cards + deformed head/mouth/eye/pupil/brow/lid/lash/
  wet/cap/brim, shared tee check). Flipped final2:
  Char5/7/8/9 [] har LOD; Char1 file sirf purane
  Char3/Char4 cards/cap.
- Heights final2: Char1 1.638, Char5 1.593, Char7 1.604,
  Char8 1.603, Char9 1.596 (before1.638/1.592/1.601/
  1.610/1.596, pose variance band); soles ~0/−0.002.
- Grip final2: Char5 R6/L3mm, Char1 R6/L5mm.
- Blink chars1–9 open/closed final2; band lid aankh cover.
- Mats86/26/18/19/20, clips LOD0 50/50/2/2/2,
  extensionsRequired none — 15 files QA pass. Fresh
  --import before/final/final2; chars/blink/lobby5/
  lobby1 exit0, script error0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Gun files doosre agent (HO) ki hain; heavy godot runs
  pgrep -x blender/godot + RAM check ke baad sequential
  chale (before-chars ke dauran HO blender shuru hua,
  sab exit0; final2 import se pehle HO godot ka wait kiya).

## Saboot (6400×928 wide composites)
- screenshots/v111hq-char5-before-final2.png
- screenshots/v111hq-char78-before-final2.png
- screenshots/v111hq-char1-before-final2.png
- screenshots/v111hq-height-char9-before-final2.png
- screenshots/v111hq-lobby-final2.png
- screenshots/v111hq-rewear-before-final2.png,
  v111hq-rewear78-before-final2.png
- Blink: v111hq-blink15-final2.png, v111hq-blink78-final2.png,
  v111hq-blink2346-final2.png, v111hq-blink9-side-final2.png
- Logs: logs/hq-measure.log, hq-measure2*.log, hq-dry.log,
  hq-textures.log, hq-surgery.log, hq2-surgery.log,
  hq3-*.log, hq-qa*.log, hq-flipped*.log, hq-before-*.log,
  hq-final*-*.log, hq-import-*.log.
  Tools: tools/free_chars/hq_*.py, hq2/hq3_glb_surgery.py,
  harness project/scripts/dev_v111hq.gd + scenes/dev_v111hq.tscn.
  Backup: tools/free_chars/work/hq-backup/ (GLBs +
  character_look.gd + textures).

## Baqi gaps (imandaar)
- Char7: fringe band ab bhi seedha kala-brown, crown
  chhota speck baqi, lamba chauda chehra, identity door.
- Char1: pancake fringe/slab sides baqi, googly aankhen.
- Char5: frog mouth baqi, naak bara, bob fringe seedhi,
  identity door (teeth dots gaye/halke).
- Char8: cap mushroom halka baqi, brim underside kaala
  band, identity gap.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke
  device test baghair sabit nahi.
- Agla qadam: Char7 strand geometry/fringe shape, Char1
  hair volume rebuild, Char5 mouth/face re-sculpt,
  Char8 cap profile/brim thickness.
