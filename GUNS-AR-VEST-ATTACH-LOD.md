# Child AR — vest inventory item, attachment kind rules, held LOD (2026-12-12)

Scope AN ke honest gaps se: vest alag inventory item nahi tha (bag par
auto), crossbow par compensator/laser ajnabi (armory sab guns ko sab
slots deta tha), held-gun LOD merge shot-verify nahi tha, char7 pouches
aadhe chhupe. **No commit, version change nahi** (HEAD `92fcb8b`).

## Research mein jo mila

- Vest `_attach_cosmetics()` mein sirf `pack_level > 0` par banta tha;
  inventory mein vest category/item tha hi nahi, LAN look sync mein bhi
  nahi, `look_signature` mein bhi nahi.
- Scope rules `Weapons.scope_options()` mein thay lekin sirf HUD bag
  lagata tha — armory UI `InventoryData.attachment_options()` se har
  gun ko har option deta tha (Uzi 8x, pistol stock, crossbow sab).
  Baqi slots (grip/mag/muzzle/stock/laser) par kind rule tha hi nahi.
- `match.gd sanitize_attachments` ka `ATTACH_OPTIONS` stale subset tha:
  legal thumb/half/light, ext_quickdraw, muzzle_brake, choke,
  cheek_pad, bullet_loops, scope6 LAN guest se host par gir jate thay,
  aur crossbow compensator/laser guzar jata tha.
- Held LOD2 drop list sirf fitted scope/suppressor rakhti thi:
  `attach_aj_holo_*` aur swapped scope (`attach_scope_*_swap`) drop —
  fitted optic chhupne ke baad 13 m par optic poora ghayab, silhouette
  toot-ti thi.
- Before-harness run parallel char child ke mid-edit parse error par
  ruka (`CharacterLook` resolve fail, logs/ar-before.log); before saboot
  AN shots + oopar wale code facts hain, alag before shots nahi bane.

## Kya badla

### Vest inventory item
- `inventory_data.gd`: category `vest` (VESTS tab, backpack ke baad),
  10 items — vest2_carbon (default, price 0), vest_none, vest1_carbon,
  vest1/2_desert, vest2_crimson, vest3_carbon/glacier/dragon/gold.
  Style vest1/2/3, finish plate skin.
- `character_look.gd`: look mein `vest_style`/`vest_finish`;
  `LOOK_CATEGORIES` mein vest (LAN sync, purana client ignore karta
  hai); `look_from_items` item resolve; `look_signature` mein dono
  (cache key); bots explicit level (vest1/2/3 cycle, finish factory).
  Vest bag se independent: vest1/2/3 bag ke baghair bhi, vest_none bag
  ke saath bhi nahi. `"auto"` purana usool (sirf bag ke saath Lv2) un
  looks ke liye jo item se nahi aaye — sheet look waisa hi.
- `_vest_carrier()` level ladder: Lv1 tang plate (pw×0.92) 2 pouches,
  Lv2 asal, Lv3 chaudi plate (pw×1.07) + gardan guard + groin flap.
  Vest item ki finish jeet-ti hai; factory ho to helmet finish follow
  (AN vest-skin usool barqarar). Char7 pouches aage (+0.014 z) aur
  phailay hue (±0.114).
- `character_preview.gd`: vest/bag toggle vest item bhi band karta hai.
  `lobby.gd`: loadout label mein vest; collections/tabs category se
  khud aate hain. Purane save: free vest items inventory refresh par
  grant, default equipped vest2_carbon — pehle jaisa vest dikhta rahega.

### Attachment kind rules
- `weapons.gd`: `attachment_options(id, slot)` + `sanitize_selection
  (id, sel)` (sirf maujooda keys, missing = caller default taake
  fitted-optic usool na toote). Usool: choke sirf shotgun; bullet
  loops shotgun/bolt-sniper; cheek sniper/DMR; crossbow sirf optic;
  pistol grip/stock nahi; LMG mag slot nahi; bolt sniper laser nahi;
  shotgun grip vertical/half/light, mag standard/quickdraw; scope
  purane `scope_options` se.
- Enforcement har darwazay par: armory UI sirf qanooni options
  (`lobby.gd`), `GS.get_attachment` stored ghair-qanooni choice default
  par wapas (preview/match/armory sab yahin se parhte hain),
  `match.gd sanitize_attachments` kind rules se (stale subset khatam),
  `player.gd attach_selection` net/match override sanitize.

### Held LOD
- `player.gd _merge_held_gun` LOD2: `attach_scope_*` (swap samait) aur
  `attach_aj_holo_*` bhi rehte hain. Chhote overlays (grip/mag/stock/
  laser) pehle ki tarah drop.

## Verification

Harness naya: `project/scripts/dev_v63ar_guns.gd` +
`project/scenes/dev_v63ar_guns.tscn` (`--tag=after`).
- **fails=0, 31 PASS, SCRIPT ERROR 0** (`logs/ar-after.log`): vest
  category/items/default/look/LAN/bot, 14 kind-option cases, crossbow
  alien kit sanitize, viper legal kit kept, GS stored alien wapas,
  3 LOD optic-top checks.
- LOD numbers: viper holo tris 13072/6802/3238, optic top
  0.0978/0.0982/0.0982; viper scope4-swap 14644/8169/4548 top
  0.1156 teeno; marksman scope6 5776/2976/1532 top 0.1130 teeno.
- Screenshots 10 (`screenshots/v63ar-after-*.png`): vest3 dragon bag
  ke baghair, vest_none bag ke saath (vest saaf ghayab), char7 vest2,
  char5 vest1 bag ke baghair, char1 vest2, LOD 3 (LOD0/1/2 ek line),
  held viper kit, held crossbow (stored alien kit ke bawajood sirf
  scope). Compares 3: `v63ar-compare-{vest-item,lod,held}.png`.
- Visual check khud kiya: oopar wale sab shots. Background safed
  blowout parallel environment child ki tabdeeli lagti hai (stage env
  AN wala hi hai), shots parhe jate hain.

## Honest gaps

- Char7 pouches gun ke peeche ab bhi aadhe chhupte hain (plate + pouch
  row + LED ticks parhe jate hain, AN se behtar, poora saaf nahi).
- Vest damage level ab bhi fixed Lv2 hai (`TDM_VEST_LEVEL`) — vest
  item sirf visual/skin hai, Lv1/3 item se armour number nahi badalta
  (gameplay balance faisla Omer/parent ka).
- Marksman angled grip + laser blend (AN gap) is round mein nahi
  chhua — kind rules se sniper par laser ab aata hi nahi, grip blend
  baqi hai.
- Lobby inventory/armory UI ka alag screenshot nahi liya (tab/category
  harness check + code route verify hai); match spawn par vest/LOD
  alag shot nahi — preview + merged-cache route verify hai.
- Phone touch/gyro/FPS test nahi hua.
- Parallel children (char/gameplay) ke hunks inhi files mein hain; AR
  ne sirf oopar wale regions badle, un ke hunks nahi chhue.
