# CHAR GATE CA — P3 hands + P4 Char5 outfit (BV plan)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** Ye P3+P4 ka aik
iteration hai; neechay honest gaps saaf likhay hain. No commit, no
release, no version change. Live Content 12 untouched; BY Char5
rebuild regress nahi hua (head/face/hair BY code as-is).

## P3 hands

- **Chars 1–4 tube fingers khatam.** `_add_hand_tube()` hata kar asal
  hand mesh (`_add_hand_mesh`): shaped palm loft (superellipse
  sections, dorsal flatten, palmar pad/hollow, thenar mound), fingers
  real joint positions par shaped lofts (knuckle bulge, joint crease
  pinch, distal taper, rounded tip), webbing quads, nail patches
  (`CharNail`). Nayi hand texture `vit_hand_ca.png` + BX normal
  (pores, knuckle creases, palm lines, tendon shading).
- **Chars 5–9 nail patches** distal joints par (`_add_nail_meshes`,
  LOD1 distance tak visible). Vitruvian bind basis z dorsal simt hai,
  is liye flip — pehli iteration mein nails ultay shards thay, fix hua.
- **Char5 fingerless glove disc blob khatam:** Blender mein dorsal
  shell (wrist→knuckles, asal hand bone positions se), 10 finger
  stalls, wrist cuff + strap + buckle. Leather texture
  `vit_glove5.png` + normal. Glove parha jata hai lekin shell ab bhi
  pinky side ki taraf offset board jaisa lagta hai (gap neechay).
- **Char9 glove disc** dorsal pad mein sikoda (material naam se
  pehchana — mesh naam se nahi mil raha tha). Chhota hua, oval ab bhi
  baqi hai.
- **Left thumb opposition:** 48-combo sweep se axis
  `(FORWARD + RIGHT*1.15 - UP*0.12)`; 9–13mm walay combo jaan boojh
  kar nahi liye (handguard clip risk). Left non-thumb curl 0.90→1.00.

### Lobby grip measured (Char5 viper, harness dev_v71ca)

| metric | before | after |
|---|---|---|
| Right palm | 6mm | **6mm** |
| Left palm | 9mm | **9mm** (sway final 4mm) |
| Left thumb axis | 42mm/54° | **25mm/53°** (sway max 25mm) |
| Left index tip | 53mm/60° | 39mm/68° |
| Left middle tip | 27mm/78° | 16mm/86° |
| Left ring tip | 27mm/84° | 19mm/91° |
| Left pinky tip | 26mm/93° | 22mm/100° |
| Sway clear min | 0.215 | 0.219 |
| Sway R/L palm max | 10/14mm | 9/13mm |

R6/L9 barqarar, thumb 42→25mm, finger wrap behtar. Right hand
unchanged (trigger geometry tip metric distort karti hai).

## P4 Char5 outfit shells (Blender baked fit)

Runtime compensating deforms (tank/corset/lace/sleeve/wrap/glove/
pants/strap/boot) hataye — fit ab Blender shells mein baked hai.
Root cause note: puranay deforms normals recompute kartay thay aur
tints inward-normal darkness par calibrated thay; baked shells ke
sahi outward normals par rang washed-out aaye, tints recalibrate kiye.

- **Tank:** 72-seg shell, scoop/armhole top curve, bust bulge, fold
  displacement, under-bust crease, solidify 0.30cm, binding lips.
  Texture fold shading + side-seam stitch + BX normal.
- **Straps:** tank front→shoulder→back ribbon, shoulder weight 0.75
  top par. Arch/gap kam hua, poori tarah khatam nahi (gap).
- **Corset:** tank radius +0.40cm par fit band, panel ridges,
  arc-segment X laces (seedha chord corset ke andar kat raha tha),
  eyelets. Painted lace backup texture se dhaka (double ovals).
- **Pauldron:** chhota/neechay dome, Saturn rim ring hataya, bicep
  strap radius fit, rivets, tattoo neechay visible.
- **Sleeve/wrap:** radii fit, cuff flare, dark top band, diagonal
  wrap texture + normal.
- **Pants:** skinny scale profile (ankle 0.84 → hip 0.99), fold
  displacement, waist compress. Rip ab bhi painted circles hai.
- **Belt/buckle/knife/pouch:** slanted band, frame buckle, belt
  leather texture (stitch/holes) + normal.
- **Boots:** shaft taper + dark band, foot loft, sole/heel,
  `vit_boot5.png` + normal. Toe ab bhi slipper/patch jaisa (gap).
- **Rewearable slots barqarar:** `Char5Shirt/Pants/Shoes` (+ boot
  shell shoes slot mein) — rewear shot mein red/teal/gold recolour
  verify hua.

## BX tools

- `bx_pbr.py normal` — hand/glove/belt/boot/tank/corset/pants/sleeve
  normals.
- CC0 leather blend glove/belt/boot textures mein.
- `gltf-transform inspect/validate` har export par:
  LOD0/1/2 teeno `extensionsUsed: none`, `extensionsRequired: none`,
  validate no hints. **Draco/meshopt/quantization istemal nahi.**
- xatlas/TexTools/QRemeshify nahi chahiye thay (shell UVs authored);
  PolyQuilt headless fail hai (BX note), istemal nahi.

## Sizes / height / import

- Char5 LOD0 54,323 polys, 50 clips, GLB 9,577,504 B
  (BY 9,245,272 — +332KB). LOD1 2,583,804 B, LOD2 1,421,116 B.
- Nayi textures (hand/glove/belt/boot + normals) ~4MB raw PNG;
  content size par asar parent dekhay.
- Height lineup idle head tops: char1 1.633, char2 1.615, char3
  1.647, char4 1.619, char5 1.602, char6 1.601, char7 1.607,
  char8 1.605, char9 1.596; soles ~0. Capsule 1.80m target ke
  muqablay idle pose head tops ~1.60 hain (pose ki wajah se, BY se
  regression nahi).
- Godot import clean: exit 0, **0 SCRIPT ERROR**
  (`logs/ca-import7.log`). Chars + lobby harness exit 0.

## Evidence

- Wide composites: `screenshots/v71ca-hands-before-after.png`,
  `v71ca-outfit-before-after.png`, `v71ca-lobby-before-after.png`
  (2240×840).
- 28 before + 28 after shots `screenshots/v71ca-{before,after}-*.png`
  (chars, hand close-ups, outfit detail, rewear, height, lobby).
- Harness: `project/scripts/dev_v71ca.gd`,
  `project/scenes/dev_v71ca.tscn`; composite script
  `tools_src/make_compare_ca.py`.
- Logs: `logs/ca-before-{chars,sweep}.log`, `ca-blender6.log`,
  `ca-after6-{chars,lobby}.log`, `ca-import7.log`.

## Files touched (CA scope)

- `project/scripts/character_look.gd` (hand mesh, nails, grip,
  materials, deform removal, char9 glove)
- `tools/free_chars/build_vitruvian_ref5_ca.py` (BY builder se fork,
  outfit section naya), `work/char5_ref_ca.blend`
- `tools/free_chars/gen_ca_ref5_textures.py`
- `project/assets/models_v03/vitruvian_char5.glb`,
  `models_v10/vitruvian_char5_lod{1,2}.glb`
- Textures: `vit_hand_ca{,_n}`, `vit_glove5{,_n}`, `vit_belt5{,_n}`,
  `vit_boot5{,_n}`, `vit_sleeve5_n` nayi; `vit_tank5/corset5/pants5/
  sleeve5` (+normals) updated
- `CHAR-GATE-CA.md`, `screenshots/v71ca-*`, harness files
- Guns/map/HUD/version/release nahi chhua. Git status mein gun files
  concurrent BZ/CB work ke hain.

## Honest gaps (gate kyun NOT met)

1. Char5 glove shell pinky side offset board lagta hai; dorsal centre
   par nahi baithta. Wrist cuff/strap shards baqi.
2. Strap ab bhi shoulder par arch banata hai, skin gap poori tarah
   khatam nahi. Tank top edge wavy, armhole interior dark dikhta hai.
3. Char9 glove chhota pad hai lekin oval shape baqi.
4. Chars 1–4 hand mesh procedural hai, sculpted anatomical nahi;
   palm board jaisa, idle pose mein fingers claw, wrist transition
   abrupt. Nails chhotay pink patches, har angle se nahi parhay jatay.
5. Pauldron dome ab bhi mushroom-ish, strap hoop dikhta hai.
6. Corset laces patlay/dotted parhay jatay hain; belt buckle chhota;
   pants rip painted circles, asal hole nahi; boot toe slipper/patch.
7. Sleeve/wrap ab bhi cylinders; cloth shells hain, simulated cloth
   nahi. Hair/face identity BY wali hi hai, reference quality nahi.
8. Chars 6–9 outfit/face (P5) aur chars 1–4 full rebuild (P6) baqi.
9. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
10. BZ/CB guns concurrent thay; heavy runs zyada tar sequential
    rakhay lekin guns harness baar baar spawn honay se chand runs
    overlap hue (memory kaafi thi, koi OOM nahi).
