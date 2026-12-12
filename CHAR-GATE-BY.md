# CHAR-GATE-BY — Char5 Blender rebuild shuru (BV P0+P1+P2)

Gate status: **NOT MET.** 100% dawa nahi, qareeb bhi nahi — lekin ye
micro-tweak round nahi tha: head/face/hair Blender mein rebuild hue,
purane compensating runtime deforms hataye gaye, textures 2048 repaint
reference rangon se hue. Commit/release/version nahi chhua. Live APK
5.10 / Content 12 barqarar. BX tools istemal hue jahan faida tha
(neechay). Runs sequential (BZ concurrent, VM OOM ehtiyat); aik service
restart ne texture gen adhoora chhora, dobara chalaya.

## P0 — fresh shots + reference rang table

- Naya harness `project/scripts/dev_v70by_chars.gd` + lobby copy
  `dev_v70by_lobby.gd`: chars 1–5 full/facefront/chest/hands BEFORE
  (`screenshots/v70by-before-*`, 26) aur AFTER (`v70by-after-*`, 26),
  Char5 side/back/jawside/neckfront/rewear dono taraf.
- Chars 1–4 taaza halat (v40 purana audit khatam): Char1 tee bilkul
  safed blown-out, jeans saturated neeli; sab par tube haath, slab baal.
  Composite `screenshots/v70by-chars1-5-fresh.png`.
- Reference rang sample (`screenshots/v70by-ref-colour-samples.png`,
  full1 crop median): hair lit **#923f1a**, crown #6e2512, skin cheek
  **#d29e80**, forehead #c08f74, tank warm grey (shadow #31303b / mid
  ~#7f706c), corset **#75553f**, pants **#cc9c70**, belt #c5946a,
  sleeve light grey lit #e7ddd7, pauldron #39241a, glove #9a684d.
  Warm light ki wajah se lit/shadow dono liye; tint inhi se bandhay.

## P1 — head/face/hair Blender rebuild

Naya builder `tools/free_chars/build_vitruvian_ref5_by.py`
(ref5 ka naya version, base `char5.blend`, save
`work/char5_ref_by.blend`), 4 iterations shot dekh kar:

- **Chehra:** jaw/cheek volume (+8.5% cheek band, +5.5% jaw), maattha
  halka tang, thuddi chhoti/gol (+11mm, nok khatam), gaal aagay,
  naak tip gol/chaudi, hont bharay (mouth verts aagay + vertical
  1.30×). Patla bachon jaisa chehra → bhara baligh simt.
- **Aankhen/brows:** eye/lid/lash/pupil 0.92× + 4.5mm gehri socket;
  **iris green ghalti fix** — tint safed, texture dark brown/hazel;
  sclera gehra. Brows 1.30× chaudi, ghani, arch + inner raise,
  copper-brown (pencil lakeer khatam).
- **Head+neck+chest aik shell:** head skirt gardan/seene tak flare
  (bottom ~158cm, weights Head→Neck→Spine2 blend), body top ring
  Blender mein andar tuck. **Jagged tan jaw collar khatam** —
  jawside/neckfront shots mein seam nahi dikhta (BQ gap 2 band,
  teen runtime-clamp rounds ke baad geometry se).
- **Hair:** naya shell (64×40) side-part diagonal fringe (part −x
  ooncha, sweep +x brow ki taraf, edge vertex-snap smooth), pointed
  front-side tips jaw se neechay, nape taper, crown flatten.
  94 pointed strand cards (fringe 14 / sides 26×2 / back 28; crown
  cards decal lagtay thay, hataye) BX `bx_haircard.py` atlas 1024
  sampled copper par.
- **Straps/pauldron:** strap 6.4cm block → 3.1cm patli patti tank
  surface par seat; pauldron chhota dome kandhay par.
- **Puranay compensating deforms hataye** (`character_look.gd`):
  Char5 hair groove/fringe-level, brow, eye/mouth identity, head jaw
  taper + ring clamp, throat tuck, strap block/under-extension,
  pauldron dome remap — sab baked geometry se takratay thay.
  Tank/corset/sleeve/necklace/glove/boot deform barqarar (geometry
  waisi hi). Halka strap seat (16mm) pose ke liye rakha.
- Export LOD0 49,733 polys / 50 clips, GLB 9,245,272 B (pehle
  9,177,684); LOD1 2,358,848; LOD2 1,271,344. Rewearable slots wohi
  naam, rewear shot liya. `model_scale`/AABB diff lines **0**.

## P2 — texture repaint 2048 + tint

Naya `tools/free_chars/gen_by_ref5_textures.py`:

- **2048:** face (freckles naak/gaal, laali, socket/nostril AO, hont
  tint, diagonal hairline shadow), tank (warm grey bareek rib, scoop
  binding, hem tear), corset (grey-tan suede + Poly Haven CC0
  brown_leather grain blend), pants (halki tan sampled, stitch,
  ghutna folds, rips, lace fly).
- **1024:** hair shell gehra copper strand flow, cards atlas (BX),
  sleeve halki grey + dark bands, skin garam.
- **Normals alag:** `vit_tank5_n/corset5_n/pants5_n/skin5_n` BX
  `bx_pbr.py normal` se, Char5 materials mein wired (generic
  cloth_n/skin_n Char5 par khatam).
- Tints reference table se: skin/face garam (blown-out safedi kam),
  pants chocolate tint (0.72) hataya → halki tan, corset orange-brown
  → grey-tan, sleeve neeli-grey → halki grey, hair orange → gehra
  copper. Body skin flat tone (body-UV bib patch khatam).

## BX tools — istemal / na-istemal wajah

- **Istemaal:** `bx_haircard.py` atlas, `bx_pbr.py` normals, CC0
  leather corset grain, `gltf-transform inspect+validate` QA gate
  teeno GLB par: **extensionsRequired none**, validate clean.
  Optimize/gltfpack default **nahi** chalaya (Draco/meshopt/
  quantization Godot reject karta hai).
- **Nahi istemal:** TexTools/Ucupaint (GUI layer paint; headless
  agent PIL layers se tez — freckle/laali alag layer waisa hi kiya),
  QRemeshify (head topology/UV/weights morph se mehfooz thay, remesh
  bigaarta), xatlas (face cylindrical UV paint continuity tootta),
  PolyQuilt (headless fail, BX note), trimesh LOD (Blender decimate
  maujooda pipeline theek chala).

## Verify / metrics

- Godot `--import` final exit 0, **0 SCRIPT ERROR**
  (`logs/by-import-final.log`); chars harness exit 0, 0 SCRIPT ERROR.
- **Lobby grip regress nahi:** right palm **6mm**, left palm **9mm**
  (before 6/8, BQ 6/9), left thumb 43mm/53° (before 42/53),
  clearance 0.248, sway clear_min 0.226 (before 0.218, BQ 0.231 —
  run variance), rpalm_max 10mm, lpalm_max 8mm
  (`logs/by-after-lobby.log`).
- **Height:** char5 scale 0.921 barqarar, head_top 1.604, sole 0.000;
  chars 1–9 lineup 1.600–1.651 (BQ 1.600–1.652) — regress nahi.
- Composites wide: `v70by-char5-ref-vs-before-after.png` (3360×904),
  `v70by-char5-detail.png`, `v70by-chars1-5-fresh.png`,
  `v70by-ref-colour-samples.png`. Screenshots `v70by-*.png` (67).
- Phone touch/gyro/FPS proof nahi — Omer ka device test baqi.

## Files touched (BY)

- `tools/free_chars/build_vitruvian_ref5_by.py` (naya),
  `tools/free_chars/gen_by_ref5_textures.py` (naya),
  `tools/free_chars/work/char5_ref_by.blend` (naya).
- `project/assets/models_v03/vitruvian_char5.glb`,
  `models_v10/vitruvian_char5_lod1/lod2.glb`.
- Textures: `vit_face5/tank5/corset5/pants5` (2048),
  `vit_hair_shell5/hair_cards5/sleeve5/skin5` (1024), `vit_iris5`,
  naye `vit_tank5_n/corset5_n/pants5_n/skin5_n.png` (+.import).
- `project/scripts/character_look.gd` Char5 materials + deform hataye.
- Harnesses `dev_v70by_chars/lobby.gd` + scenes,
  `tools_src/make_compare_by.py`, screenshots, logs, ye doc.
- Guns/map/HUD/version/release nahi chhuay (git status mein gun
  tabdeeliyan concurrent BZ ki hain).

## Honest gaps — gate NOT met

- **Hair ab bhi shell+cards hai:** diagonal fringe parhi jati hai
  lekin cards qareeb se scratch/decal patch lagtay hain, shell
  kinara jagged triangles, strand hair wali quality nahi. Side
  panels reference jitnay lambay/pointed ab bhi nahi.
- **Chehra simt theek, identity ab bhi door:** bhara/naram hua,
  freckles/brown iris aaye, lekin hont ab bhi patlay lakeer, brows
  seedhi patti, naak/gaal asal sculpt nahi — "wohi bandi" ab bhi
  nahi lagti close-up par. Lobby distance par behtar parha jata hai.
- **Straps** patlay hue lekin front leg tank se halka alag dikhta
  hai; **pauldron** dome hai lekin kandhay se oopar tairta lagta
  hai; necklace cord sticks jaisi, pendant scoop mein chhupa.
- **Haath tube hi hain** (P3 baqi): glove disc, thumb 43mm hawa
  mein — Omer ki khaas shikayat abhi waisi hai.
- **Cloth fit** (P4 baqi): tank cylinder-ish, pants fit dheela,
  rip paint hai suraakh nahi, boots blob. Rang reference ke qareeb
  aaye, shakal/fit nahi.
- Chars 1–4 aur 6–9 is round nahi chhuay (P5/P6 baqi); 1–4 ki
  taaza halat ab record hai.
- Texture PNG size bara hai (2048 noise); content delta par asar
  release round mein naapna hoga (imported ctex asal size hai).
