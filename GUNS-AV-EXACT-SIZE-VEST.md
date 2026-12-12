# Child AV — weakest guns exactness, size proportion, vest lobby proof (2026-12-12)

Scope: 4 weakest guns (P-AWM ~70, P-249/P-47 ~71, P-98 ~72), AR gap
(lobby VESTS tab screenshot), Omer add: gun size proportionate, lobby
grip/clipping gun-side support. **No commit/push/release, version.json
untouched.** AKMN account model parent browser pending — procedural
P-47 hi aagay barha. Real photos sirf internal reference
(`reference/guns-real/`, untracked, stage nahi kiya).

## Kya badla

### P-47 bear 71 → ~76%
- Receiver patla (0.056→0.052), dust cover rounded profile (slab khatam).
- Front-sight hood ring HATA (AK open ears hai — loop tell tha), ears
  patle/chhote, drum joda; rear tangent leaf baitha hua.
- Handguard palm-swell rounded, upper wood gas tube lapeta; barrel
  blued dark (silver nahi).
- Mag 30rd curve (tip sweep kam), spine ribs bareek, baseplate dark
  slim (bara grey slab tha); ext mag bhi waisa hi.
- Selector patla + thumb tab; grip palm-swell rake, ribs flush
  (ungliyan wrap kar saken — grip width 0.034 m, real AK ~0.032).

### P-249 buzzsaw 71 → ~75%
- Receiver grey plate do panels mein, gehra steel; belt rounds chhote,
  tips dark (gold-dart kam); shoulder rest baitha.
- Heat shield rounded-top profile, slots recessed dark; barrel step
  rings dark patle, flash hider slim; carry handle patla.

### P-AWM longshot 70 → ~75%
- Cheek riser olive (halka slab nahi) + adjustment knobs; butt spacers
  bakelite/rubber stack (real AWM tell).
- Forend patla chassis + 6 vent slots, grooves dark recessed, X-lace
  checkering hati; grip pillar patla, ribs flush.
- Mag chhota/dark steel; barrel flutes dark, brake slots dark;
  camo olive-drab gehra.

### P-98 marksman 72 → ~77%
- Barrel blued dark stepped (silver mota tha), top handguard tapered
  patla, barrel bands patle, nose cap profile.
- Sling slot framed recess, stock disc dark + hole, bolt knob worn
  steel, front hood chhota, walnut oiled/honey.

### Skin finish (touched guns)
- Metal tex: do scratch families (bright wear + cross), scuff gehra;
  GunMetalDark rough 0.42→0.37 metal 0.88 (blued sheen); wood/walnut
  rough 0.62→0.54 oiled. Material naam wohi — skins/attachments chalte
  hain.

### Size proportion (Omer add) — AU/release merge note
- `project/scripts/weapons.gd` view_scale class-wise: AR 0.90→**0.85**,
  SMG **0.87**, Sniper/LMG **0.83**, DMR 0.84, Shotgun/Crossbow 0.85,
  Pistol 0.88, Melee 0.90. Held lambai: P-47 0.887×0.85=**0.754 m**,
  P-AWM 1.255×0.83=**1.042 m**, P-249 0.863 m, P-98 0.925 m
  (character 1.8 m).
- **Grip/fore fractions bilkul nahi badle** (scale-invariant, re-measure
  exact): bear .303/.596, longshot .220/.462, buzzsaw .262/.540,
  marksman .216/.452. fore_dist scale se khud ghata: bear .275→.259,
  longshot .310→.286, buzzsaw .297→.274, marksman .273→.252.
  AU: grip anchor wohi hai, sirf gun ~6–8% chhoti hai — palm offset
  dobara tune karne ki zaroorat nahi, wrap aasan hoga. Clipping gun-side
  se chhoti gun = zyada clearance; pose-side sway AU ka hai.
- AABB lambai chaaron ki identical before/after (1.255/1.040/0.887/
  1.115); bear height .335→.305 (mag chhota).

### LOD
- `make_lods.py` mein `-- gun...` filter joda; 4 guns LOD1 ~52–54%,
  LOD2 ~27–29% tris regenerate. Fitted optic node LOD1/LOD2 dono par
  harness-verified (attach_scope/red_dot maujood).

## Verification
Harness naya: `project/scripts/dev_v64av_guns.gd` +
`project/scenes/dev_v64av_guns.tscn`
(`--tag=before|after`, `--mode=vest|lineup|lobbygun`).
- Guns before/after: **fails=0** dono (24 PASS after), stand rh_grip
  .049–.051, lh_fore .052–.054 (before jaisa hi).
- Vest lobby: **fails=0** — VESTS tab UI, vest3_dragon equipped bag ke
  baghair, vest2_crimson worn no-bag, vest_none + bag3, gold lobby.
- Import clean ek run mein (0 SCRIPT ERROR, logs/av-import3.log);
  baad ke imports mein parallel children (char/updater) ke transient
  parse errors aaye, AV files se nahi — after/vest/lobbygun runs mein
  SCRIPT ERROR 0.
- Screenshots: `screenshots/v64av-{before,after}-{armory,stand}-*.png`
  (16), `v64av-compare-{bear,buzzsaw,longshot,marksman}.png`,
  `v64av-vest-lobby-{tab,worn-nobag,none-bag,gold}.png`,
  `v64av-size-{bear,viper,wasp,longshot,marksman,buzzsaw}.png`,
  `v64av-size-lineup.png`, `v64av-size-lobby-{bear,longshot,buzzsaw,
  wasp}.png` (P-47 lobby example lazmi wala).
- Visual check khud: chaaron after armory, vest tab, lobby bear/AWM.

## Honest gaps
- 100% procedural se nahi hoga; sab se bara jump licensed exact model
  (AKMN pending) se aayega. P-249 receiver ab bhi slab-read hai,
  P-AWM thumbhole trapezoid hai (rounded nahi), stock slabs baqi.
- Size lineup match-stand shots mein character parallel AU rework ki
  mid-pose mein tha (gun body clip dikhta hai) — lobby shots saaf hain;
  pump/pistol lineup shot timeout se reh gaya (scale data log mein hai).
- Lobby AWM shoulder carry mein barrel chehre ke qareeb hai — pose-side
  AU ka fix, gun-side scale se kam hua hai.
- Vest damage level fixed Lv2 hi hai (balance faisla Omer ka, nahi
  chhua). Phone touch/gyro/FPS test nahi hua.
- Parallel children ke hunks doosri files mein hain; AV ne sirf gun
  builders/detail, weapons.gd view_scale, make_lods filter, harness,
  4 gun GLB+LOD+tex chhue.
