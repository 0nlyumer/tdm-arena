# CHAR GATE CJ — Char5 face/hair next pass + Char7 eyes/beard + Char8/9 flap

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 13 untouched. CI guns
concurrent thay — heavy runs sequential rakhay; CI ka `player.gd`
22:12 UTC se parse-error mein hai (line 1234 do lines merge), is liye
lobby grip run preview compile par ruka (neechay). CJ ne hands/rig/
grip/height code nahi chhua.

## Sab se bara gap pehle: Char5 hair scratch/shell

Before (`v75cj-before-char5-face`): forehead par orange scratch
shards, shell kinara jagged, side panels chhotay, rang tez orange.
Teen iterations shot dekh kar:

- **Shell dobara:** 96×56 sphere, fringe edge saaf diagonal curve
  (sin scallop khatam), front-side points jaw se neechay lambay
  pointed, groove displacement 0.10→0.035 (jagged khatam).
- **Cards wide locks:** puranay 94 patlay scratch cards (0.7–1.0cm,
  90% taper) → 62 wide lock ribbons (2.3–3.2cm, 7-row curve, soft
  tip) sides/back par. Fringe+crown cards pehle wide kiye, phir
  **hataye** — forehead/crown par torn patch bantay thay; diagonal
  fringe ab shell edge + strand texture se parhi jati hai, scratch
  shards khatam.
- **Texture repaint** (`gen_cj_textures.py`): hair shell clumped wavy
  locks gehra copper (contrast naram iteration 4), cards atlas
  feather-alpha strands, tint gehra (0.64) + scissor 0.42.
  Shell 920KB→448KB, cards 395KB→74KB.

## Face identity (hont/brows)

- **Brows asal rebuild:** purana brow mesh hata kar curved tapered
  ribbon (inner ghana, arch, tail patla/neechay, solidify) — seedhi
  stick khatam, arch parha jata hai.
- **Hont:** mouth verts aagay + vertical 1.38× + upper/lower
  separation, rang gehra gulabi. Ab bhi patlay lakeer simt hain
  (gap neechay) lekin pehle se bharay.
- Cheek/jaw volume halka aur, face texture warm grade + blush +
  nose shading, face tint garam gehra (blown safedi kam).

## Straps / pauldron

- Strap path neechay, chauda (2.2cm half), flat, shoulder weight
  0.75→0.48, solidify patla — arch kam hua, idle pose mein tab ab
  bhi dikhta hai (gap).
- Pauldron deltoid par neechay/baahar baitha, dome chapta, strap
  ring patla/neechay, tattoo neechay se shuru. Mushroom tairna kam.

## Char7 eyes/beard, Char8/9 flap (GLB surgery, LOD0/1/2)

`cj_glb_surgery.py` (rig/clips/weights/UV preserved, sirf POSITION):

- **Char7:** eyeball aagay 7mm + opening bara, upper lid/lash oopar,
  lower lid neechay, brow oopar — kaalay garhay se aankh ki safedi/
  iris slit parhi jati hai. Beard chaudi/lambi + cards texture
  ghana gehra brown (sparse grey patch khatam), lid tint skin simt.
- **Char8/9 flap:** inner kinara seenay par peechay, wrap curve,
  bottom flare kam, tee panel tang (0.85×) + chipka + scoop naram,
  Char8 zip flap mein dabaya. Board A-frame kam, flap lipta parha
  jata hai; triangle opening ab bhi hai (gap).

## Verify / metrics

- Char5 LOD0 56,713 polys, 50 clips, GLB 9,733,968 B (CA
  9,577,504); LOD1 2,653,512; LOD2 1,453,924.
- `gltf-transform inspect` Char5/7/8/9 (+LOD): **extensionsRequired
  none** sab par. Draco/meshopt/quantization nahi.
- Godot import exit 0; CJ files (`character_look.gd`, `dev_v75cj`)
  par koi script error nahi — import log ke errors CI ke toote
  `player.gd` parse se cascade hain.
- **Height parity:** lineup head tops char5 1.604, char7 1.607,
  char8 1.603, char9 1.594; soles ~0; scale barqarar.
- **Rewearable barqarar:** char5 rewear shot red/teal/gold verify;
  flap shirt slot mein hi hai (material naam nahi badlay).
- **Lobby grip PENDING (CI block):** preview `Player` class resolve
  nahi kar pa raha CI parse error ki wajah se, grip metric nahi
  nikla. CJ ne haath/rig/grip nahi chhua, lekin dawa nahi — CI
  theek honay par `dev_v75cj lobby` dobara chala kar R6/L9 parity
  confirm karna hai.
- Evidence: 37 before + 37 after shots `screenshots/v75cj-*`,
  wide composites `v75cj-char5-ref-before-after.png`,
  `v75cj-char5-full-ref-before-after.png`,
  `v75cj-char78-before-after.png`, `v75cj-char9-rewear-height.png`
  (2240×664). Logs `logs/cj-*.log`.

## Files touched (CJ scope)

- `tools/free_chars/build_vitruvian_ref5_cj.py` (CA fork),
  `work/char5_ref_cj.blend`, `gen_cj_textures.py`,
  `cj_glb_surgery.py` (nayay)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- Textures: `vit_hair_shell5/hair_cards5/face5/beard_cards7.png`
- `project/scripts/character_look.gd` (Char5/7 tints, scissor)
- Harness `dev_v75cj.gd/.tscn`, `tools_src/make_compare_cj.py`,
  screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char5 hair ab saaf diagonal bob hai lekin strand quality
   reference se door: shell lock texture qareeb se patchy, side
   locks kinaron par scratch simt, parting wazeh nahi.
2. Chehra identity ab bhi door: hont patlay, naak par laal nishan
   (nostril AO), aankhen sust/boyish, "wohi bandi" close-up par
   nahi. Brows behtar lekin paint/strand detail nahi.
3. Strap idle mein kandhay par tab/arch ab bhi; pauldron chhota
   baitha lekin strap ring + tattoo net ab bhi parha jata hai.
4. Char7 aankhen slit parhi jati hain lekin ab bhi gehri saaye
   mein; daadhi ghani lekin upar kinara seedha, munh dhaka.
5. Char8/9 flap lipta hai lekin triangle opening + zip lakeerein
   ab bhi board simt; tee panel flat hai.
6. Lobby grip metric CI parse error ki wajah se pending (oopar).
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
