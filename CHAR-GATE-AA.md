# Character gate child AA (after content v2, 12 Dec 2026, uncommitted)

100% gate abhi bhi **NOT met**. Nishana: sheet identity, hair slab,
char5 tank jagged + pauldron, body/face/hair/hands/feet/fingers/
joints/chest reference ke qareeb.

## Root cause mili

P/W rounds arm cross-sections ko ghalat centreline (slope −0.42) par
scale karte thay; asal bind-pose arm −1.20 (upper) / −0.92 (forearm)
girta hai. Isi shear se upper-arm board/slab, sleeve cylinder, glove
disc aur ungliyan patli hoti theen. Ab `_gate_arm_c()` asal
shoulder/elbow/wrist centreline deta hai (per-char build width ke
saath) aur saari arm-family deforms usi par scale hoti hain.

## Kya badla

- **Char5 tank jagged:** top rows analytic scoop curve par remap,
  shell chest se proud, chest skin gradual recession (34mm hard step
  gaya), tank texture mein dark binding band + stitch line scoop/hem
  par, bust shading. Straps chaudi, chest par baithi, front end scoop
  mein merge.
- **Char5 pauldron/arm:** pauldron brown leather shell deltoid par
  baitha, outer edge neeche wrap; upper-arm tube patla/tapered
  (deltoid→elbow), tattoo chhota + alpha edge fade + soft brown;
  sleeve bell cuff, wrap banded ridges, dono ke cut top edge tapered.
- **Corset:** dark narrow belt se wide tan underbust band (reference),
  stitch rows, panel seams; laces/eyelets usi par.
- **Hair slab:** char5 bob — fringe diagonal part line par level,
  bottom scallop clump tips, side panel jaw par andar curve, strand
  grooves gehre, shell texture mein strand separation + part line +
  sheen. Chars 6–9: fringe blunt clump (cards texture solid tips,
  card tips level), side panel bottom andar.
- **Sheet identity:** per-char jaw/cheek/temple/chin (5 soft female,
  6 square, 7 wide heavy, 8 narrow female, 9 slim long) + per-char
  brow arch/thickness. Lower-lash dotted ring tuck, upper lid iris
  se utha.
- **Hands/fingers/joints/feet:** hand centreline scale (wrist taper,
  knuckle, finger taper/curl), elbow asal jagah (ax 0.355) taper,
  forearm muscle, glove palm par, char9 glove disc se fitted, boot
  shaft leg line par taper + top scallop, pants hem boot mein taper,
  char9 tangen fuller + skin tone match, char8/9 tee panel curved
  chest panel, char9 mask neck par.
- **Textures:** `project/tools_src/gen_char_gate_aa.py` (tank, corset,
  sleeve, skin/face ek warm family, hair shell5, cards 5–9, tattoo).
  Net PNG size kam hua (tank 1.26MB→0.44, skin/face ~0.63→0.35).

## Saboot

- Harness `project/scenes/dev_v60aa_chars.tscn`, 47 shots 1280×720,
  clip audit char5/6 (min toe/ankle/hips pehle jaisay, koi clip
  missing nahi), rewear shots char5/8.
- Composites: `screenshots/v60aa-char5-composite.png`,
  `v60aa-sheet4-composite.png`, `v60aa-hairline-composite.png`,
  `v60aa-before-after.png` (before = content v2 render).
- Deform sirf `character_look.gd` `_gate_vertex` + material tints;
  position-only, LOD0/1/2 aik jaisa, clips/weights untouched,
  outfit rewearable slots mehfooz.

## Honest gap (gate abhi NOT met)

- Char5 pauldron ab bhi slug-ish close-up par, strap/shoulder junction
  par skin gap baqi, hair fringe edge close zoom par torn step,
  cheek/neck spike halka baqi, boots slab.
- Char9 fringe teeth halke baqi, checker squares sheet se bare,
  mask ab bhi blob, gloves disc read side se.
- Faces Vitruvian-family hi hain; sheet identity 100% nahi.
- Render ke dauran parallel children ki mid-edit se 2 dafa
  CharacterLook parse error aaya (unke files chhue nahi); final
  render saaf 47/47.
- Phone par touch/gyro/FPS test baqi (parent/Omer).

**No commit** (parent instruction).
