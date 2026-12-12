# Child AJ — guns skins attachments gear helmet vest bag-A detail polish

Date: 2026-12-12. No commit. Screenshots 1920x1080
`screenshots/v61aj-*.png` (63 files incl. 5 BEFORE/AFTER compares
`v61aj-compare-*.png`). Harness: `project/scripts/dev_v61aj_gear.gd`
+ `project/scenes/dev_v61aj_gear.tscn`
(`--tag=before|after --mode=gear|attach|skin [--only=label,...]`).

## Attachments: har type ka apna mesh (player.gd)

Root gap: selection sirf fitted mesh on/off karta tha, is liye
compensator/muzzle-brake/flash-hider teeno suppressor dikhte thay
(before AABB teeno 1.051 m = suppressor), angled/thumb/half/light
grip teeno vertical foregrip, stock ka koi mesh hi nahi tha, holo
red-dot tube tha, quickdraw = extended mag.

Fix: `_aj_attachment_detail()` overlay parts fitted `attach_*` node
AABB se anchor (gun local +x muzzle), naam `attach_aj_*` (LOD merge
+ LOD2-drop rules lagte hain), material naam `Gun*` (skin roles sahi
map). Fitted mesh ab sirf apni type par: suppressor/choke,
vertical grip, extended/ext-quickdraw mag.

- Muzzle: compensator chhota chaura + 3 top slots (AABB 0.925),
  brake boxy + side ports (0.936), flash hider patla + 4 prongs.
- Grips: angled wedge+lip, thumb nub+side thumb rests, half stub
  + ribs, light slim angled + cap.
- Mag: quickdraw/ext-quickdraw tape band + ranger plate + pull loop
  (quickdraw ab standard-length read, AABB height 0.303 vs ext 0.331).
- Stock (pehle invisible): tactical riser+buttpad+QD socket,
  cheek pad + straps, bullet loops 5 shells brass base ke saath
  (pump shot mein saaf).
- Holo: boxy window + glass + knob (red-dot tube se alag).
  3x/6x magnification ring band. Laser emitter lens glow.

## Skins: lobby preview full pattern (character_preview.gd)

Gap (WEAPON-SKINS.md): character-preview gun sirf legacy rang tint
tha, armory/match full pattern — lobby mein skin alag dikhta tha.
Ab `_build_gun` per-gun equipped finish (local) / remote gun_skin
parse (legacy fallback) par `WeaponSkins.apply` karta hai, finish
build signature mein hai (skin badle to fresh rebuild). Proof:
before preview dragon = kaali gun; after = poora Azdaha Aag pattern,
armory shot se match. Skin surfaces 19 -> 40 (attachment overlays
bhi skin lete hain).

## Gear: helmet / vest / bag A (character_look.gd gear sections)

- **Vest (naya visual):** chars 1-9 par vest ka koi visual nahi tha,
  sirf damage number. Ab bag pehne hue plate-carrier: carbon front
  plate + flat strike face, admin patch + LED line, molle rows,
  3 mag pouches flap/pull-tab/LED tick ke saath, side cummerbund +
  side pouches, drag handle, chem light; LED rang bag finish se.
  Bina bag sheet look waisa hi; `show_lobby_vest_bag` off par vest
  + bag dono gayab (shot verified). Merge: vest+pack ek mesh
  (existing vestpack job), cache signature backpack_style se keyed.
- **Helmet detail:** Lv1 rear rivets + chin cup + stamp plate;
  Lv2 velcro patch, ear-cover vents (side shot mein saaf), bungee
  cords, chin buckle; Lv3 tinted visor glass, jaw vents, brow
  screws, side lamp, rear ID patch.
- **Bag A polish:** LED emission 1.55 -> 1.05 (safed phatna band,
  SYS ONLINE ab parha jata hai), sys panel 0.85 -> 0.55, carbon
  weave 3.5 -> 5.5 bareek, chest straps patlay (0.072 -> 0.060),
  zipper pulls, molle stitch lines, drain grommets, strap adjuster
  sliders + LED ticks, side reflective ticks.

## Verification

- Before attach/skin shots asal purane code par (player/preview
  stash karke), after naye code par; compares 5.
- Attach harness: har distinct type PASS (overlay nodes listed),
  fails=0 final runs; gear + skin runs fails=0, 0 SCRIPT ERROR.
- Headless import exit 0, 0 SCRIPT ERROR. Sim target=3 FINAL 3-0.
- Parallel child AI character_look edit kar raha tha; unki iris
  lines mein comment call ke beech mein tha (parse error poori file
  rok raha tha) — syntax theek kiya, unka rang/intent barkarar.
  character_look diff mein AI + AJ dono ke hisay hain; AJ hisay
  gear sections (bag/helmet/vest) mein hain.

## Honest gaps

- Vest plate abhi bhi kuch boxy hai, pouches gun ke peeche aksar
  chhupte hain; chars 5-9 par vest shot nahi liya (plate width
  un ke liye kam rakhi hai, verify baqi).
- Holo/angled grip abhi bhi chunky read hote hain closeup mein.
- Attachment overlays sirf viper + pump par shot-verified; baqi
  guns par anchor generic hai (fitted AABB), shot baqi.
- Phone touch/gyro/FPS test nahi hua. No commit, no version change.
