# CHAR GATE HP — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char5
crown speck gaya, dono aankhen dikhti hain, teeth halke;
Char8 brim ab visor ki tarah aage hai; Char7 pupils saaf.
Identity sab ki reference se ab bhi door, Char7 kala cap +
chhota crown speck, Char1 slab sides baqi.

## Naapi hui root causes (blind tint nahi)
- **Char5 speck:** front-crown head shell se **11mm oopar**
  poke cell (0.015,0.06), neighbours −6mm; slope0.34 shell
  front neeche/peeche kheenchta tha. Scalp mat = Char5Hair,
  speck skin tha.
- **Char5 frog/identity:** head xw eye-band **0.124** vs
  C6 0.213/C8 0.211/C9 0.186; eye outer0.057, face half
  0.062 — aankh kinare par. Nose centre z0.099, mouth0.085,
  chin0.065. Mouth prim 48×30 zmax0.084, texture lum max
  0.62 (teeth safed nahi — sculpt crease + painted dark
  line x924–1124 y1308–1376 + freckle speckle).
- **Char7 cap/speck:** hair tex mean lum0.147 × albedo0.88
  = 0.13 kala; cards front z0.117 eye0.111 se proud (saaya),
  brow front0.113; front-crown shell gap sirf +2–3mm,
  groove/clump dip speck.
- **Char1 slab:** hair xw y1.96/98 par 0.205/0.201, crown10
  0.116, side vertical; hair tex mean lum0.129 × 0.88.
  Blink lid_w24 eye25 ke barabar, tone pale almond.
- **Char8 mushroom/arc:** brim zmax0.067 brow z0.087 se
  20mm peeche (forehead plane ke andar), brim xw0.105 cap
  xw0.188; brim ymin1.924 cap front edge1.899 se 25mm
  oopar. Arc verify: cap zmax0.070 > brim0.067 tha.
  Brow runtime eye se 22mm oopar floating.

## Fix
- GLB Char5 LOD0/1/2: bob slope0.26 rzf0.130 rx0.082
  groove/clump kam, sweep−0.014 front edge +5mm (speck
  cells gap<4mm 16→1, baqi back cell); face sculpt cheek/
  jaw widen (eye-band xw0.124→0.137), nose pullback6mm,
  chin +4mm, forehead-top −4mm; mouth x0.90 dome-flatten
  zmax0.084→0.079, HP3 philtrum pullback + mouth sink
  (teeth halke baqi); eye/brow andar2mm dz+1 (front0.072,
  bury nahi). dt_face5 mouth repaint: dark core 4637→1378
  px, width200→160, lower-lip/freckle naram. Hair/cards
  albedo measured copper lift (shell tex mean
  .444/.195/.108, purana result .19/.11/.06).
- GLB Char7: shell rx0.100 rzf0.112 groove0.0022
  clump0.0068 bulge0.078 slope0.48 taper0.82 sweep−0.024;
  brow dz−3 (front0.110), eye/pupil dz+1 pupil1.10,
  UpLid+1.5. character_look sweep wave0.0030→0.0045,
  hair/cards albedo measured lift 1.42/1.28 (tex mean
  lum0.147/0.128) — shot mein cap ab bhi kala, speck
  chhota baqi.
- GLB Char1: crown_p0.68 bulge0.08 taper0.64 slope0.58
  rx0.086 groove/clump kam, y_top wahi (hair xw
  0.205→~0.193); hair/cards albedo measured lift
  1.06/1.02. Blink Char1 lid_w24→22, tone
  .52/.36/.26→.46/.31/.22, shell patli/oonchi
  (chars2–4 wahi) — band almond gehra, halka baqi.
- GLB Char8: brim front-weighted dz+22 x1.18 tip dy−6,
  HP3 dy−20 dz+8 (zmax0.067→~0.097 > cap0.068, arc
  wapas, tip cap edge ke paas); cap x0.94 y0.96@1.88;
  brow dy−3 + runtime drop0.0035→0.0005, UpLid+1.5,
  eye dz+1 pupil1.08. Aperture ~16mm barqarar, aankhen
  khuli. HP2: UpLash/LoLash LOD0 winding andar thi
  (tri_nz−0.642/−0.311, shared index accessor) — flip,
  front nz+0.826/+0.405.

## Verify
- Winding/normal: HP 198 + HP2 4 + HP3 63 WIND/VERIFY
  lines, outward 0.943–1.000, degen0 (rebuilt
  hair/scalp/cards + deformed head/mouth/eye/pupil/brow/
  lid/lash/wet/cap/brim/shared tee). Flipped final2:
  Char5/7/8/9 [] har LOD; Char1 file sirf purane
  Char3/Char4 cards/cap.
- Heights final2: Char1 1.637, Char5 1.592, Char7 1.602,
  Char8 1.605, Char9 1.595 (before 1.638/1.592/1.607/
  1.610/1.598, pose variance band); soles ~0/−0.002.
- Grip final2: Char5 R6/L3mm, Char1 R6/L6mm (HN jaisa).
- Blink chars1–9 open/closed final2; band lid aankh
  cover, Char1 almond gehra.
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2,
  extensionsRequired none — 15 files QA pass. Fresh
  --import before/final/final2; chars/blink/lobby5/
  lobby1 exit0, script error0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Gun files doosre agent (HO) ki hain; heavy godot runs
  pgrep -x blender/godot + RAM check ke baad sequential
  chale (blink aik HO process se overlap hua, sab exit0;
  import se pehle HO blender khatam honay ka wait kiya).

## Saboot (6400×928 wide composites)
- screenshots/v111hp-char5-before-final2.png
- screenshots/v111hp-char78-before-final2.png
- screenshots/v111hp-char1-before-final2.png
- screenshots/v111hp-height-char9-before-final2.png
- screenshots/v111hp-lobby-final2.png (before lobby nahi
  liya tha, final2 full/right/left + height)
- screenshots/v111hp-rewear-before-final2.png,
  v111hp-rewear78-before-final2.png
- Blink: v111hp-blink15-final2.png, v111hp-blink78-final2.png,
  v111hp-blink2346-final2.png, v111hp-blink9-side-final2.png
- Logs: logs/hp-measure*.log, hp-dry.log, hp-surgery.log,
  hp2-surgery.log, hp3-*.log, hp-qa*.log, hp-flipped*.log,
  hp-windcheck.log, hp-tex-face5.log, hp-before-*.log,
  hp-final*-*.log, hp-import-*.log.
  Tools: tools/free_chars/hp_*.py, hp2/hp3_glb_surgery.py,
  harness project/scripts/dev_v111hp.gd + scenes/dev_v111hp.tscn.
  Backup: tools/free_chars/work/hp-backup/ (GLBs +
  character_look.gd + dt_face5.png).

## Baqi gaps (imandaar)
- Char5: frog-mouth halka baqi, chhote teeth ab bhi,
  bob fringe seedhi, naak bara, identity door.
- Char7: kala cap read baqi (albedo lift shot mein kam
  asar), crown chhota speck baqi, lamba chauda chehra,
  identity door.
- Char1: flat slab/pancake sides baqi, googly aankhen,
  band blink almond halka.
- Char8: cap mushroom halka baqi, brim underside kaala
  band, aankhen metallic, identity gap.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke
  device test baghair sabit nahi.
- Agla qadam: Char5 mouth prim re-sculpt/UV, Char7 strand
  geometry/texture repaint, Char1 hair volume rebuild,
  Char8 cap profile/brim thickness.
