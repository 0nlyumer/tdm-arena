# Child BF — agli weakest guns detail round (2026-12-12)

Scope: BB ke named gaps — P-249 stock wedge, P-AWM thumbhole chhota,
receiver panels stamped depth — plus ab sab se kamzor P-47 (~76%) aur
P-98 (~77%). **No commit/push/release/version.** AKMN pending, koi
attempt nahi. Vest Lv2 fixed — nahi chhua. Lobby1/bagA/map locked,
untouched. Helmet/bag polish waqt/OOM (BE/BG concurrent) ki wajah se
is round mein nahi — honest gap.

## Kya badla

### P-249 buzzsaw ~79 → ~81%
- Stock wedge khatam: upar seedhi comb, neeche concave curve wrist
  notch tak, butt gehra aage patla gala; cheek swell sirf upari hisse
  par; side stamped panel (recess + 3 stiffening ribs).
- Receiver panels stamped depth: utha hua frame (top/bottom/ends),
  andar recessed gehra panel, vertical stiffening ribs — flat grey
  rectangle read khatam.

### P-AWM longshot ~79 → ~81%
- Thumbhole bara (~+35% hole area): butt ka agla kinara peeche,
  spine patli, bottom bar neeche, grip pillar patla. Bahari AABB
  wohi (1.253 x 0.235), grip x wohi.

### P-47 bear ~76 → ~79%
- Receiver stamped ribs: 3 recessed lambi lines + neeche step patri
  dono taraf (flat black slab read kam).
- Stock groove lines; mag spine ribs chhoti + curve-aligned recessed
  (scratchy lambi diagonal lines bahar nikalti theen, khatam).

### P-98 marksman ~77 → ~79%
- Receiver gol top + ejection port recess + pins; stock groove +
  fore-stock groove line dono taraf.

## Grip fractions / AABB exact re-measure
Fractions bilkul nahi badle: buzzsaw .262/.540, longshot .220/.462,
bear .303/.596, marksman .216/.452. AABB lambai: 1.040 / 1.253 /
0.887 / 1.113 (marksman 1.115 se 2mm kam, bear height .305→.299 mag
ribs ki wajah se). Stand rh_grip .050–.051, lh_fore .053–.054
(before jaisa).

## LOD / attach
4 guns LOD regenerate: LOD1 52.2–55.6%, LOD2 27.2–30.6% tris.
Attach harness: bare par visible attach nodes = [] (chaaron), full
par sab slots visible. LOD1/LOD2 attach/optic node harness-verified.
fails=0 dono modes.

## Verification
Harness `project/scripts/dev_v66bf_guns.gd` +
`project/scenes/dev_v66bf_guns.tscn` (`--tag=before|after`,
`--mode=guns|attach`). Import after GLB: clean, 0 SCRIPT ERROR
(logs/bf-import*.log). Screenshots 28: `screenshots/v66bf-{before,
after}-{armory,stand}-*.png` (16), `v66bf-after-attach-*-{bare,
full}.png` (8), `v66bf-compare-*.png` (4). Visual check khud:
chaaron after armory (inset patch wala pehla version reject karke
groove lines par gaya, bear groove dobara chhoti ki).

## Honest gaps
- 100% procedural se nahi hoga; panels ab geometry-depth walay hain
  lekin asal stamped sheet-metal ki soft shading phir bhi nahi.
  Thumbhole asal AWM se ab qareeb hai lekin stock ab bhi thora
  blocky hai. Bear receiver ab bhi zyada tar flat hai.
- Helmet/bag polish is round mein nahi hua (waqt + VM OOM, BE/BG
  concurrent). Vest Lv2 fixed hi hai (Omer faisla pending).
- Sirf gun builders (v36/v37/v38), 4 gun GLB+LOD+tex, harness chhue.
  Phone touch/gyro/FPS test nahi hua.
