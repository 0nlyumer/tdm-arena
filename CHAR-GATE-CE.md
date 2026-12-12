# CHAR GATE CE — P6 Chars 1–4 wohi simt (BV plan)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** Ye P6 ka aik
iteration hai; neechay honest gaps saaf likhay hain. No commit, no
release, no version change. Live Content 12 untouched; BY Char5,
CA hands/grip aur CD chars 6–9 regress nahi hue. CC guns concurrent
thay — heavy Godot runs sequential rakhay (chand overlaps hue,
memory kaafi, koi OOM nahi).

## Reference rang sample (sheet front, CD values cross-check)

Sheets wohi hain jo CD ne sample ki theen (char1=sheet1 …
char4=sheet4), is liye rang wohi table hai:

- Char1: tee **#e7e6e5**, jeans **#344a5f**, hair #32251c,
  skin #c89276.
- Char2: hoodie **#2c2c2c** (kaala), cargo **#3a392d**,
  beard #453127, skin #bd8b79.
- Char3: bomber **#4e4c3e**, tee #dbd8d5, pants **#2e3241**,
  cap #302d2c.
- Char4: check #262626/#e8e8e6, tee #222222, shorts
  **#8e7c62**, hair #483025.

## Kya badla

### Textures repaint (`tools/free_chars/gen_ce_ref14_textures.py`)

- Nayi apni cloth textures 512²: `ce_tee1/jeans1/hoodie2/cargo2/
  bomber3/tee3/pants3/cap3/check4/tee4/shorts4`, fold/weave/
  stitch/quilt-diamond/check paint, har aik ka BX `bx_pbr.py
  normal` normal. Check 8×8 tile, uv scale 6.0 (body UV stretch
  par baray triangles kam, sheet scale ke qareeb).
- Face skin `mh_skin1–4` grade (git original se, rerun safe):
  garam sampled, shadow lift (Char2 daadhi kaala mass → brown
  simt), pore speckle.
- **Iris dark brown check:** pehle bhi dark brown tha, asal
  masla grey-brown sclera tha (aankhen kaalay dot). `mh_eye`
  repaint 512×256: sclera roshan #e9e3da, iris dark brown
  #4a2c17 radial fibres, limbal ring, chhota catchlight.
- Hair `hair_cards1–4` + `mh_hair1–4` BX `bx_haircard.py`
  atlas sampled rangon par (slab texture khatam, strand alpha).

### Materials (`character_look.gd` chars 1–4 block)

- Tints neutral ~0.50–0.65 (do calibration iterations shot dekh
  kar): Char1 tee blown-out safed → halki grey shading, jeans
  royal neeli → slate + orange stitch; Char2 hoodie grey-blue →
  **kaala**, cargo bright green → olive-grey; Char3 bomber
  saturated green → olive-grey quilt, pants royal → navy slate;
  Char4 check scale sheet simt, shorts khaki, taangein skin
  sampled (safed nahi).
- Skin flat garam sampled (tiled skin + >1 blue tint khatam),
  cloth/skin specular calm, aniso+mips.
- Haath tint garam/gehera (CA mesh wohi), nail halka gulabi.
- Hair tint neutral (atlas rang carry), scalp gehera, cards
  scissor 0.52 strand cut / shell 0.30 bhara (forehead patch
  fix iteration 2 mein).

### Geometry (`tools/free_chars/ce_glb_surgery.py`)

Blender re-export nahi — direct GLB vertex surgery (rig/clips/
weights/UV byte-preserved, sirf POSITION + material index),
LOD0/1/2 teeno par wohi transforms:

- **Material split:** Char1 tee → `Char1Shirt` (rewear shirt
  slot ab char1 par bhi kaam karta hai — pehle safed rehta tha,
  rewear shot mein red verify), `Char3Cap`, `Char4Gloves` alag;
  char3 inner tee `Char_TeeWhite` rehta hai (rewear par sheet
  rang, CD usool).
- **Char2** kangaroo pocket board → patla trapezoid jism se
  chipka (z 0.30×, oopar tang), beard mass halka sikoda.
- **Char3** cap dome neechay/chhota (iteration 1 mein baal cap
  ke oopar nikal aaye thay, 0.90× + raise se fix), ponytail
  core patla, inner tee panel chauda + scoop naram.
- **Char4** chest pocket rectangles patlay chipkay, inner tee
  chauda/scoop, taangein moti (thigh/calf 1.26×).
- **Char1** tee hem jagged kinara naram.
- **Hair slab kam sab par:** MhHair shell scalp ki taraf
  deflate (0.93×), cards bahar (1.045×) — silhouette cards par.
- Rewearable slots wohi naam — rewear shot har char red/teal/
  gold verify (char1 shirt ab red hota hai).

## Verify / metrics

- GLB: soldier LOD0 12,740,404 B, LOD1 6,450,392, LOD2
  4,271,348 (50 clips barqarar). `gltf-transform inspect` har
  LOD: **extensionsUsed none, extensionsRequired none**;
  validate: no hints. Draco/meshopt nahi.
- Godot import clean: exit 0, **0 SCRIPT ERROR**
  (`logs/ce-import2.log`). GLB badalnay ke baad `--import`
  chalaya gaya (CD lesson).
- Height idle head tops: char1 1.634, char2 1.615, char3
  1.648, char4 1.619 (before 1.632/1.615/1.648/1.620); lineup
  1–9 soles ~0, capsule 1.80 scale barqarar, regress nahi.
- **Lobby grip regress nahi** (Char5 viper, CA/CD parity):
  right palm **6mm**, left palm **9mm**, left thumb 24mm,
  sway clear_min 0.222, rpalm_max 9mm
  (`logs/ce-after-lobby2.log`; pehli run clear_min 0.169 tha,
  dobara run par 0.222 — run variance, palm/thumb dono runs
  mein parity par thay).

## Evidence

- Wide composites har char sheet|before|after (full+face):
  `screenshots/v73ce-char{1,2,3,4}-sheet-before-after.png`
  (1680×1110) + `v73ce-chars1-4-sheet-before-after.png`
  (2240×1320).
- 37 before + 40 after shots `screenshots/v73ce-{before,after}-*`
  (full/front/face/chest/legs/side/back/handR/rewear/height) +
  lobby shots.
- Harness `project/scripts/dev_v73ce.gd` + scene; composite
  script `tools_src/make_compare_ce.py`; logs `logs/ce-*.log`.

## Files touched (CE scope)

- `tools/free_chars/gen_ce_ref14_textures.py` (naya),
  `tools/free_chars/ce_glb_surgery.py` (naya)
- `project/scripts/character_look.gd` (1–4 materials, rewear
  lists, scissor/specular)
- `project/assets/models_v03/soldier_realistic.glb`,
  `models_v10/soldier_realistic_lod{1,2}.glb`
- Textures: nayi `ce_*` cloth + normals (oopar), `mh_skin{1-4}`,
  `mh_eye`, `mh_hair{1-4}`, `hair_cards{1-4}` (+.import)
- `CHAR-GATE-CE.md`, `screenshots/v73ce-*`, harness files
- Guns/map/HUD/version/release nahi chhua. Git status mein gun
  files concurrent CC work ke hain; Char5–9 files BY/CA/CD ke
  hain.

## Honest gaps (gate kyun NOT met)

1. **Chehray identity simt theek, "wohi banda" nahi** — MH head
   paint/geometry ki had hai; aankhen roshan huin lekin lid/
   socket ab bhi panda-ring simt, Char2 daadhi paint smile
   jaisi parhi jati hai, ghani daadhi nahi bani.
2. Hair ab bhi shell+cards slab hai — fringe chunky, forehead
   par card patch, strand quality sheet se door. Char3 cap par
   baal ke patch dikhtay hain.
3. Char2 kangaroo pocket chhota/patla hua lekin ab bhi flat
   board hai; hoodie fit cylinder hai, drawstring/hood shape
   sheet jaisi nahi.
4. Char4 check kandhon par UV stretch se triangles bantay
   hain; taangein moti huin lekin ab bhi patli + pale, jootay
   safed blob, glove disc baqi.
5. Char1 tee hem/sleeve kinara jagged shards baqi; jeans
   sheet se halki neeli hai. Skin garam hui lekin flat hai.
6. Haath CA mesh hai lekin idle mein lambay claw lagtay hain,
   palm board jaisa (CA gap barqarar).
7. Cloth shells hain, simulated cloth nahi; folds paint/
   normal hain, geometry folds kam hain. Sleeves tubes hain.
   Normals surgery ke baad puranay hain (chhotay transforms).
8. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
9. Nayi textures 22 files ~5MB raw PNG; content delta par asar
   release round mein naapna hoga.
