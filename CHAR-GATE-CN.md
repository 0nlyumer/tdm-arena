# CHAR GATE CN — next visible gaps (Char5/7/8/9 + Char1 palm)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CM guns concurrent thay — heavy Godot runs sequential
rakhay, gun files nahi chhuay.

## Sab se visible pehle

1. **Char8/9 flap triangle:** flap asal mein 2-row diagonal strip thi
   (inner edge centre-top se side-bottom). Inner edge remap
   (top ±54mm, bottom ±66mm — parallel opening), panel side sign fix,
   tee panel curved/tang/top chauda, Char8 tee tint gehra grey
   (safed board kam), zip flap ke saath. Safed triangle ab tang grey
   panel hai; top holes + board kinara ab bhi hai (gap).
2. **Char5 naak laal:** root cause — mouth primitive mein nostril
   verts bhi hain aur flat gulabi material tha. `Char5Mouth` ab
   `vit_face5` texture parhta hai (UV nose/lip region): nostril skin
   tone, laal dots khatam (shot verify). Nostril geometry recess,
   hont geometry bharay + lip paint sahi UV v (0.65–0.68) par.
3. **Char5 strap tab:** strap weights Shoulder→Spine2 (78% move),
   top rows neechay/andar, sirre chipkay; upper-arm shell top bhi
   baithaya. Kandhay par pale tab ab bhi dikhta hai (gap) lekin
   strap arch kam hai.
4. **Char7 aankhen saaya:** eyeball aagay 5mm + bara, lids/brow
   oopar, brow patla, lid kaala texture hata kar flat skin,
   face texture socket lift. Aankh ki slit/catchlight parhi jati
   hai lekin brow/lash wedge saaya ab bhi hai (gap).
5. **Hair strand (Char5):** shell bareek locks (260) + 2400 fine
   strands, highlight naram; cards 850 bareek strands feather
   alpha; shell kinara andar. Fringe par patchy highlight ab bhi.
6. **Char1 left palm 26mm rig farq:** measured — Char1 arm 490mm
   (245+245), wrist-knuckle 94mm; Char5 arm 503mm, 103mm.
   Clavicle protraction cap 28→46mm (`solve_arm_ik`, generic).

## Verify / metrics

- **Lobby grip Char1:** base L palm 18→**7mm**, final 25→**13mm**,
  R 6mm, thumb axis 14–17mm, sway clear_min 0.226.
- **Lobby grip Char5 (regress nahi):** base R **6mm** / L **9mm**,
  final R 6 / L 4mm, thumb 21–25mm, sway clear_min 0.218.
- **Height parity:** head tops char1 1.633, char5 1.600, char7
  1.605, char8 1.603, char9 1.595; soles ~0; scale barqarar.
- **Rewearable barqarar:** char5 rewear shot red/teal/gold verify;
  flap shirt slot mein hi (material naam nahi badlay).
- Char5/7/8/9 LOD0/1/2 **extensionsRequired none** sab par;
  Char5 50 clips barqarar. Godot runs exit 0, script error 0
  (final run; darmiyan aik parse error meri lid edit ke missing
  comma se aaya, fix karke dobara verify).
- Evidence: 46 before + 46 after + lobby shots
  `screenshots/v76cn-*`, wide composites
  `v76cn-char5-before-after.png`, `v76cn-char789-before-after.png`,
  `v76cn-char9-height.png` (2240 wide). Logs `logs/cn-*.log`.

## Files touched (CN scope)

- `tools/free_chars/cn_glb_surgery.py`, `cn2_glb_surgery.py`,
  `gen_cn_textures.py` (nayay)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- Textures: `vit_face5`, `vit_face7`, `vit_hair_shell5`,
  `vit_hair_cards5`
- `project/scripts/character_look.gd` (mouth tex, Char7 lid,
  Char8 tee tint, clavicle cap)
- Harness `dev_v76cn.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay. Note: aik dafa
  `cj_glb_surgery` import se dobara chal gaya tha — Char7/8/9 GLB
  git HEAD se restore karke phir CN lagaya, double deform nahi.

## Honest gaps (gate kyun NOT met)

1. Char5 hont ab bhi patli lakeer simt — lip paint geometry line
   ke neechay dab jata hai; chehra identity close-up par door.
2. Kandhay ka pale upper-arm tab ab bhi hai; pauldron/tattoo net
   barqarar. Hair fringe highlight patchy, strand sheet se door.
3. Char7 aankhen ab bhi gehri saaye mein — brow/lash wedge asal
   wajah, geometry rebuild chahiye; daadhi kinara seedha.
4. Char8/9 flap opening parallel hui lekin panel board hai, top
   skin holes baqi, tee flat hai. Asal hal mid-row cloth geometry.
5. Char1 sway lpalm_max 38mm (sway extremes par palm utarta hai);
   base/final theek. Char1 tee shards/hair slab CE gap barqarar.
6. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
