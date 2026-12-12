# Character gate child W (after v5.8, 12 Dec 2026, uncommitted)

Sheet match 93–94.5% diya gaya tha, **100% gate abhi bhi NOT met**,
char5 sab se kamzor. Is round ka nishana: body/face/hair/hands/feet/
fingers/joints/chest reference ke qareeb, khaas taur par side
hairline bald patch, char9 icicle fringe, char5 chest patch + toe.

## Kya badla

- **Side hairline bald patch (6–9):** child P side edge utha kar
  andar taper karta tha — side view mein bald temple strip khul
  jati thi. Ab side edge sideburn ki tarah neeche aata hai, scalp
  underlay bahar expand hota hai (card gap = baal, jild nahi),
  card tips shell edge se neeche overlap karte hain, back panel
  andar tuck hota hai (straight slab nahi).
- **Char9 icicle:** fringe teeth high-frequency (135 rad) se
  gentle clump variation (64/29 rad), fringe raise kam, hair-card
  texture needle strands se chaudi clump strands + blunt tips.
- **Char5 chest patch:** skin texture brown mottle se saaf pale
  skin (face-matched), normal calmed, chest surface tank scoop ke
  peeche, scoop narrow V, necklace horizontal ring se V cord +
  vertical pendant ring sternum par (reference), corset underbust
  par, pauldron flat black disc se deltoid par lapeta hua leather.
- **Char5 hair/face:** copper bob bright (texture + tint dono),
  pointed jaw tips, side-part sweep zyada; face se forehead
  rectangle scar + dense freckle blotch gaya, sparse freckles,
  blush, lip tint. Brows moti/arch, lower-lash ring patla.
- **Hands/fingers/joints:** wrist taper, palm mota, knuckle swell,
  ungliyan chhoti/tapered/halki curl; deltoid swell, elbow taper,
  forearm muscle, knee patella + calf swell, neck/traps, jaw taper
  (head authored normals mehfooz — recompute se chehre brown ho
  jate thay). Char5 glove cuff disc + char9 mitten disc fitted.
- **Feet/toe:** char5 toe bumps aik rounded toe-box mein merge
  (ungliyan boot se bahar nahi), vamp smooth; chars 6–9 toe cap
  flat pale disc se raised shoe vamp, sole match. Char9 tangen
  fuller thigh/calf (sticks nahi), ankle slim.

## Saboot

- Harness `project/scenes/dev_v59w_chars.tscn` (P harness + side
  hairline closeup), 36 shots 1280×720, clip audit char5/6
  (toe/ankle/hips min-y pehle jaisay, koi clip missing nahi).
- Composites: `screenshots/v59w-char5-composite.png`,
  `v59w-sheet4-composite.png`, `v59w-hairline-composite.png`,
  `v59w-before-after.png` (before = v59w-before-*, is round se
  pehle ka render).
- Textures: `project/tools_src/gen_char_gate_w.py` (skin5, face5,
  hair shell5, hair cards 5–9). Net texture size ~+0.95 MB PNG
  (cards solid clumps), skin/face chhote hue.
- Deform sirf `character_look.gd` `_gate_vertex` + char5 material
  tints; position-only, LOD0/1/2 aik jaisa, clips/weights
  untouched, outfit rewearable slots (char5/8 rewear shots).

## Honest gap (gate abhi NOT met)

- Char5 upper-arm shell pale vs elbow skin tone farq baqi; tank
  scoop edge ab bhi low-poly jagged close-up par; hair shell
  close zoom par slab/card read baqi (strand hair nahi).
- Faces Vitruvian-family hi hain; sheet identity 100% nahi.
- Char9 hair side panel ab bhi seedha hai, fringe tips spiky
  halke baqi; tangen behtar lekin slim.
- Phone par touch/gyro/FPS test baqi (parent/Omer).

**No commit** (parent instruction). Parallel children ke gun/lobby
files chhue nahi gaye.
