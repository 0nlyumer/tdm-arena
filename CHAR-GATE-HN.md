# CHAR GATE HN — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char5
aankhen ab face plane par dikhti hain, snout halka peeche,
Char7 pupils nazar aate hain fringe oopar, Char8 aperture
khula, Char1 crown volume barha. Identity sab ki reference
se ab bhi door, Char5 frog-mouth/teeth + crown speck baqi.

## Naapi hui root causes (blind tint nahi)
- **Char5 frog-mouth/nose:** face centre z chin1.70:0.062 →
  mouth1.74:0.098 → nose1.80:0.108 monotonic snout; mouth
  prim zmax0.081 face se 17mm peeche buried; chin y<1.70
  z~0; face xw0.112 slab; **eye front0.063 vs face z0.073
  apne x-band par — aankh face plane se 10mm peeche thi.**
- **Char5 bob/speck:** fringe ymin centre1.855 flat arc,
  crown10 xw0.067, crown cells gap<4mm front (0.01,0.06).
- **Char7 cap/shadow:** hair xw0.200 crown10 0.117/0.139,
  fringe ymin1.877 flat, brow front0.115 eye0.108 se 7mm
  proud, brow cen eye cen se 21mm oopar, eye29×18.
- **Char1 flat cap:** hair xw0.209 crown10 0.125/0.175,
  height sirf 99mm. Blink lid_w26 eye25 se chauda, depth7.5.
- **Char8 crescent:** eye23×20 magar gate aperture ~11mm
  (UpLidBot1.834 − LoLidTop1.828 + runtime). Cap arc verify:
  cap zmax0.075 > brim0.066, arc gayab; cap xw0.192,
  forehead overhang 44mm.

## Fix
- GLB Char5 LOD0/1/2: face sculpt (snout centre pullback
  14mm tak, chin +10mm, cheek widen 5%, nose narrow 10%),
  mouth x0.92 (HN mein dz+9 proud par teeth snarl bana,
  HN3 mein dz−6/y0.88 wapas — zmax0.084, face0.085 ke
  peeche, chhote teeth ab bhi dikhte hain); eye stack
  dz+8mm net scale1.07/1.10 (front0.071), brow dz+4/dy+2;
  bob slope0.34 taper0.80 sweep−0.022 groove/clump kam
  rx0.079/rzf0.124 (speck phir bhi baqi).
- GLB Char7: shell slope0.52 crown_p0.30 groove/clump up
  phir HN3 mein kam (crown speck), taper0.80 sweep−0.028
  edge front +6mm; eye scale1.06/1.12 dz+3 (31×20,
  front0.111), brow dy+3/dz−2 (front0.113 proud baqi),
  UpLid+1.5 LoLid−1. character_look.gd sweep_y
  1.878→1.884 diagonal13mm wave up.
- GLB Char1: crown_p0.52 bulge0.12 taper0.72 slope0.54
  rx0.088 sweep−0.042 groove/clump up, y_top wahi.
  Blink: lid_w26→24, depth7.5→6.0, open_h5.2→4.6,
  tone measured face tex mean×albedo 0.736/0.528/0.402
  se 0.52/0.36/0.26 (pale almond halka baqi).
- GLB Char8: eye1.04/1.08 (24×21) pupil1.12, UpLid+3
  LoLid−2 lid x0.98 (aperture ~16mm), cap x0.98 front
  dz−5 (zmax0.070 > brim0.067, arc wapas nahi, muted
  navy barqarar). HN2: Wet LOD0 winding andar thi,
  deform normals ultay (front nz−0.79) — index flip,
  nz+0.79.
- character_look.gd blink eye_z Char5 0.107→0.115,
  Char7 0.154→0.157; lid_w Char5 31, Char8 24.

## Verify
- Winding/normal: HN 228 + HN3 87 WIND/VERIFY lines,
  outward 0.949–1.000, degen0 (rebuilt hair/scalp/cards +
  deformed head/mouth/eye/pupil/brow/lid/lash/wet/cap/
  brim/shared). Flipped final2: Char5/7/8/9 [] har LOD;
  Char1 file sirf purane Char3/Char4 cards/cap.
- Heights final2: Char1 1.638, Char5 1.591, Char7 1.603,
  Char8 1.605, Char9 1.593 (before 1.638/1.595/1.603/
  1.606/1.594, pose variance band); soles ~0/−0.002.
- Grip final2: Char5 R6/L3mm, Char1 R6/L6mm (before
  R6/L3, R6/L5 — variance band).
- Blink chars1–9 open/closed final2; Char1 closed pale
  almond halka, Char5/7/8 band lid aankh cover.
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2,
  extensionsRequired none — 15 files QA pass. Fresh
  --import before/final/final2; chars/blink/lobby1/lobby5
  exit0, script error0.
- Rewearable: Char1/5/7/8 laal/teal composites verified.
- Staged: kuch nahi (git diff --cached khali).
  version.json/updater/lobby stamp/cloud chhue nahi.
  Gun files doosre agent (HM) ki hain; heavy godot runs
  pgrep -x blender/godot + RAM check ke baad sequential
  chale (final2 blink aik gun godot se overlap hua,
  sab exit0).

## Saboot (6400×928 wide composites)
- screenshots/v111hn-char5-before-final2.png
- screenshots/v111hn-char78-before-final2.png
- screenshots/v111hn-char1-before-final2.png
- screenshots/v111hn-height-char9-before-final2.png
- screenshots/v111hn-lobby-before-final2.png
- screenshots/v111hn-rewear-before-final2.png,
  v111hn-rewear78-before-final2.png
- Blink: v111hn-blink15-final2.png, v111hn-blink78-final2.png,
  v111hn-blink2346-final2.png, v111hn-blink9-side-final2.png
- Logs: logs/hn-measure*.log, hn-dry.log, hn-surgery.log,
  hn2-surgery.log, hn3-*.log, hn-qa*.log, hn-flipped*.log,
  hn-before-*.log, hn-final*-*.log, hn-import-*.log.
  Tools: tools/free_chars/hn_*.py, hn2/hn3_glb_surgery.py,
  harness project/scripts/dev_v111hn.gd + scenes/dev_v111hn.tscn.

## Baqi gaps (imandaar)
- Char5: frog-mouth/chhote teeth ab bhi, crown speck
  baqi, bob dome/fringe seedhi-ish, identity door.
- Char7: kala cap read baqi, crown chhota speck, aankhen
  halki saaye mein, lamba chehra, identity door.
- Char1: flat slab sides baqi, band blink pale almond.
- Char8: cap mushroom + identity gap, crescent halka,
  cap par 2 dark dash.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke
  device test baghair sabit nahi.
- Agla qadam: Char5 mouth prim UV/teeth repaint ya face
  re-sculpt, Char7 strand geometry/texture, Char1 side
  taper, Char8 cap profile.
