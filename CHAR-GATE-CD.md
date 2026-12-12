# CHAR GATE CD — P5 Chars 6–9 wohi rebuild simt (BV plan)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** Ye P5 ka aik
iteration hai; neechay honest gaps saaf likhay hain. No commit, no
release, no version change. Live Content 12 untouched; BY/CA Char5
aur CA hands/grip regress nahi hue. CC guns concurrent thay — heavy
runs zyada tar sequential rakhay, chand overlaps hue (memory kaafi,
koi OOM nahi).

## Reference rang sample (sheet front, median)

- Char6 (sheet1): tee **#e7e6e5**, jeans **#344a5f**, hair #32251c,
  skin #c89276.
- Char7 (sheet2): hoodie **#2c2c2c** (kaala), cargo **#3a392d**,
  beard #453127, skin #bd8b79.
- Char8 (sheet3): bomber **#4e4c3e**, tee #dbd8d5, pants **#2e3241**,
  cap #302d2c.
- Char9 (sheet4): check #262626/#e8e8e6, tee #222222, shorts
  **#8e7c62**, hair #483025 (lit #855c4c).

## Kya badla

### Textures repaint (`tools/free_chars/gen_cd_ref69_textures.py`)

- Nayi apni cloth textures (chars 1–4 ki shared files nahi chhuin):
  `vit_tee6/jeans6/hoodie7/cargo7/bomber8/pants8/check9/tee9/
  shorts9/cap8` 512², fold/weave/stitch/quilt-diamond/check-sheet-
  scale paint, har aik ka BX `bx_pbr.py normal` normal.
- Face 6–9 grade (git original se, rerun safe): skin garam sampled,
  Char7 daadhi kaala mass → brown lift, Char6/9 stubble naram brown,
  Char8 blush/lip calm, pore speckle.
- Hair shell 6–9 strand-flow repaint (Char9 flat shell = crown
  kaala patch ki wajah thi, ab strand texture + tint 1.30→0.82);
  hair/beard card atlas BX `bx_haircard.py` 1024 sampled rangon par.
- Iris sab dark brown (Char8 green aur Char9 blue ghalti fix, sheet
  ke mutabiq); eye-white roshan, khaas Char7.

### Materials (`character_look.gd` chars 6–9 block)

- Tints neutral ~0.44–0.68 (do calibration iterations shot dekh
  kar): Char6 tee blown-out safed → halki grey shading ke saath,
  jeans royal neeli → slate; Char7 hoodie grey-blue → **kaala**,
  cargo bright green → olive-grey; Char8 bomber saturated green →
  olive-grey quilt, pants royal → navy slate; Char9 check scale
  sheet jaisa (~4.5cm), shorts khaki, taangein skin sampled.
- Skin flat garam sampled (body-UV bib/mottle khatam), cloth
  specular calm (sun wash kam).
- Runtime Tee/Cap/Ponytail/Calf-Thigh deforms hataye — fit ab
  Blender mein baked hai (CA wala usool).

### Geometry (`build_vitruvian_sheet4.py`, GLB + LOD1/2 + clip trim)

- **Char6:** tee collar rib + hem band, jeans ankle taper, boot
  tops oonchay, kandhay/bazu build halka bara.
- **Char7:** aankhen aagay + lid_open bara + socket halka (saaye se
  bahar simt), brow patli, hood bara, kangaroo pocket trapezoid,
  cuff sleeves, cargo pockets baray, hem rib ring.
- **Char8:** **safed rectangle panel khatam** — shirt shell front
  centre band asal cut (143 faces), tee peeche se open bomber mein
  dikhta hai, flap panels + zip kinaron par (planar UV, quilt
  scale theek), cap profile neeche/dome chhota, brim tang, ponytail
  moti, aankhen chhoti (eye_w/iris kam).
- **Char9:** wohi open check-shirt cut (121 faces) + flap/pocket
  planar UV (check stripes khatam), shorts chaudi/chhoti + hem
  ring + side cargo, taangein moti (thigh/calf radii + build band),
  glove patla. Crown patch shell strand texture se halka.
- Rewearable slots wohi naam (`CharNShirt/Pants/Shoes`, flap bhi
  shirt slot mein) — rewear shot har char red/teal/gold verify.

## Verify / metrics

- Polys LOD0: char6 48,545 / char7 52,064 / char8 47,999 /
  char9 46,161. GLB (2 clips trimmed): 5,582,532 / 6,304,300 /
  5,387,208 / 5,746,856 B. LOD1/2 dobara export.
- `gltf-transform inspect` har LOD: **extensionsUsed none,
  extensionsRequired none**; validate: no errors (purani
  NODE_SKINNED_MESH_NON_ROOT warnings). Draco/meshopt nahi.
- Godot import clean: exit 0, **0 SCRIPT ERROR**
  (`logs/cd-import3.log`). Note: GLB rebuild ke baad `--import`
  lazmi hai warna purana .scn chalta hai (aik iteration isi par
  zaya hua, lesson).
- Height idle head tops: char6 1.598, char7 1.606, char8 1.605,
  char9 1.599; lineup 1–9 soles ~0, capsule 1.80 scale barqarar,
  regress nahi.
- **Lobby grip regress nahi** (Char5 viper, CA parity): right palm
  **6mm**, left palm **9mm**, left thumb 24mm, sway clear_min
  0.220, rpalm_max 9mm, lpalm_max 14mm (`logs/cd-after-lobby.log`).

## Evidence

- Wide composites har char sheet|before|after (full+face):
  `screenshots/v72cd-char{6,7,8,9}-sheet-before-after.png`
  (1680×1110) + `v72cd-chars6-9-sheet-before-after.png` (2240×1320).
- 37 before + 37 after shots `screenshots/v72cd-{before,after}-*`
  (full/front/face/chest/legs/side/back/handR/rewear/height) +
  lobby shots.
- Harness `project/scripts/dev_v72cd.gd` + scene; composite script
  `tools_src/make_compare_cd.py`; logs `logs/cd-*.log`.

## Files touched (CD scope)

- `tools/free_chars/build_vitruvian_sheet4.py` (CD geometry),
  `tools/free_chars/gen_cd_ref69_textures.py` (naya)
- `project/scripts/character_look.gd` (6–9 materials, deform off,
  flap mats + rewear list)
- `project/assets/models_v03/vitruvian_char{6,7,8,9}.glb`,
  `models_v10/vitruvian_char{6,7,8,9}_lod{1,2}.glb`
- Textures: nayi cloth + normals (oopar), `vit_face{6-9}`,
  `vit_hair_shell{6-9}`, `vit_hair_cards{6-9}`,
  `vit_beard_cards7`, `vit_iris{6-9}` (+.import)
- `CHAR-GATE-CD.md`, `screenshots/v72cd-*`, harness files
- Guns/map/HUD/version/release nahi chhua. Git status mein gun
  files concurrent CC work ke hain; Char5 files BY/CA ke hain.

## Honest gaps (gate kyun NOT met)

1. **Char7 aankhen ab bhi kaalay garhay** parhi jati hain close-up
   par — eye_fwd/lid/eye-white sab ke baad bhi socket saaya + lash
   jeet jata hai. Daadhi brown hui lekin patchy/sparse hai, sheet
   jaisi ghani nahi.
2. Char8/9 open front parha jata hai lekin flap panels board/triangle
   jaisay hain, tee panel flat hai, kinara jagged kahin kahin.
   Char8 aankhen ab bhi bari cartoon, cap dome ab bhi bara.
3. Char9 taangein moti huin lekin ab bhi patli lakri + pale;
   jootay safed blob, glove disc chhota hua lekin baqi hai.
4. Hair sab par shell+cards slab hai — fringe chunky, strand
   quality sheet se door. Chehray identity simt theek, "wohi banda"
   close-up par nahi.
5. Char6 tee ab bhi tez light mein safed ki taraf jata hai; jeans
   sheet se halki neeli hai. Skin garam hui lekin flat hai.
6. Cloth shells hain, simulated cloth nahi; folds paint/normal
   hain, geometry folds kam hain. Sleeves tubes hain.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
8. Texture PNG size bara hai (face/hair 1024 noise ~1–1.5MB har
   aik); content delta par asar release round mein naapna hoga.
