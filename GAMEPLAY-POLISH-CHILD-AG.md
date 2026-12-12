# TDM Arena child AG — gameplay HUD/inventory/armory/lobby polish, bot feel, size trim (12 Dec 2026)

Scope: v5.9.0/content v2 par HUD/inventory/armory/lobby bugs+polish,
bot feel, duplicate/unreferenced texture size trim. **No commit, no
version bump.** Parallel char (AE) / gun (AF) files untouched — player.gd
mein sirf bot sections (AF ke hand-IK hunks alag hain, mere nahi).

## Size trim — sab se bara win: content pack −7.37 MB

Pehle ye samjha: GLB ke embedded textures Godot extract karke GLB ke
saath wali files banata hai aur `.scn` unhi ko point karta hai — yani
`gun_*_tex_*.png` **istemal hotay hain**, exclude karna gun blank kar
deta. Asal waste wo extracted files hain jo kisi GLB/scene ke
dependency list mein hi nahi (purane model versions ki baqiyat), lekin
`export_filter=all_resources` ki wajah se pack mein ja rahi theen:

- `models_v03/gun_*_worn_*.jpg|webp` (har gun ki aik hi worn copies)
- bolt rifle ke original `bolt_action_*.jpg` maps, M4A1/AK47 ke
  original `*.webp` PBR maps (699 KB etc2 har aik)
- shotgun diffuse/normal, pine-stylized orphan textures (GLB hi nahi),
  grass_common, generator spec, pan tex_metal, bolt tex_wood,
  pump tex_poly (AF ki nayi pan castiron texture referenced hai, rakhi)
- `models_v07/*_worn_metal.jpg` + standalone `worn_*.jpg`
  (**note:** attach worn_magsteel/polymer/metal_dark referenced hain —
  pehla broad pattern `*worn*.jpg` ghalat tha, guard tool ne pakra,
  pattern tang kiya)

Dono presets (Android + ContentPack) ke `exclude_filter` mein patterns
add. Source files repo mein rehti hain (gun pipeline ke liye), sirf
pack/APK se bahar.

**Measured:** ContentPack export `/tmp/ag_content2.pck`
**93,718,464 B / 1233 entries** vs content v2 **101,088,160 B / 1363**
= **−7,369,696 B (−7.3%)**. (Is export mein parallel AE/AF ke
in-progress changes bhi shaamil hain; trim ka hissa ~7.4 MB hai —
unreferenced ctex census 7.87 MB tha, attach-worn correction ke baad
kam.) Banned (updater/dev/sky_hdri/pbr2k) ab bhi 0; referenced gun
textures (tex_metal/tex_wood/prop diff/skin_paint) pack mein maujood.

**Guard tool** `project/tools_src/audit_export_trim.py`: har release
se pehle chalao. Godot probe se saaray GLB/scene dependencies nikaal
kar check karta hai ke koi referenced file exclude pattern se match
to nahi karti (gun rebuild ke baad koi purana naam dobara referenced
ho sakta hai — tab pattern hatana hoga, warna texture missing ship
hoga). Abhi: **OK, 177 referenced, none excluded.** Coordinator: AE/AF
merge ke baad aik dafa lazmi chalana.

**Measured, NOT applied:** gun LOD1/LOD2 GLBs byte-identical hain
(18 files, source 4.67 MB; pack mein lod2 `.scn` kul ~766 KB duplicate).
`Weapons.model_path(lod=2)` ko lod1 par clamp + lod2 exclude se
~0.77 MB aur bachta, lekin weapons.gd AF gun round ke paas hai aur
asal decimated lod2 aane par clamp usay chhupa dega — coordinator ka
faisla, gun round ke baad.

## HUD / inventory / armory / lobby bugs

1. **Rebuild overlap (har jagah):** lists `queue_free()` se saaf hoti
   theen — purane children frame-end tak container mein rehte, naye
   rows un ke **neeche** render hotay (inventory grid double, scroll
   jump, armory gun preview overlap, profile/friends/swatches/room
   list/bag scope/loadout picker sab). `_clear_children()` helper
   (remove_child + queue_free, wohi pattern jo friends-strip/results
   mein pehle se tha) lobby + hud dono mein, 10 rebuild sites par.
2. **Armory melee nonsense:** pan/machete par Magazine bar full +
   "999", fire-rate "97 rpm", reload chip 0.1s, aur poori
   ATTACHMENTS rows (pan par scope!). Ab melee: Reach bar (m),
   "0.62s/swing", SWING chip, attachments section hi nahi.
3. **Bag jhoot bolta tha:** saari 17 LOADOUT guns full mags ke saath
   list hoti theen jo carry hi nahi keen (panel overflow ki wajah
   bhi yehi thi). Ab sirf carried pair + melee + centre LMG (pickup
   ke baad). Current melee par "999 in mag" ki jagah "melee".

## Bot feel

1. **Strafe drift:** flip par 62% peek-side bias tha — bot aik hi
   taraf strafe karta rehta, deewar/cover edge tak drift, phir stuck
   logic route reset kar deta mid-fight. Ab 78% alternate flip
   (kabhi hold beat), peek-side sirf cover par.
2. **Reaction reset:** do visible enemies ke darmiyan focus-fire
   score flip ya brief peek ke baad re-acquire par poora reaction
   delay har perceive tick restart hota tha — bot dekhta rehta, fire
   nahi karta. Ab 0.55 s contact-grace: switch/re-acquire par paid
   clock rehta hai, asal contact gap par hi reaction dobara.
   Respawn par clocks reset bhi add (stale leak band).
3. **LOS point stance-aware:** fixed 1.25 m ki jagah target capsule
   ka 72% (0.45–1.30 clamp) — prone dushman low cover ke peeche
   sar dikhne par bhi invisible tha; standing 1.3 m cover ke peeche
   seen count hota tha.
4. **Burst size per gun:** sab ke liye 3–7 tha — SMG 3 rounds
   (0.14 s) par ruk jata, shotgun burst 2-shell mag se aage reload
   mein ghus jata. Ab SMG 8–14, shotgun 1–2, LMG 10–18, AR 4–8,
   sniper 1.

## QA

- Import clean, 0 SCRIPT ERROR (`logs/ag-import.log`; AE ke
  in-progress char changes shaamil).
- Export trim guard: **OK** (upar). ContentPack export measured
  (upar), banned 0, referenced textures present.
- Sim `--sim --target=3`: **FINAL 3-0**, reaction med 0.413 s
  (n=14), acc 23.2%, grenade self-dmg 0 (`logs/ag-sim.log`;
  "m null" headless noise purani logs jitna hi).
- Phone test baqi: inventory/armory tap flicker, bag list, bot
  strafe/reaction feel asal match mein.

## Files changed (mine)

`project/scripts/lobby.gd`, `hud.gd`, `player.gd` (bot sections
sirf), `project/export_presets.cfg` (dono presets exclude patterns),
`project/tools_src/audit_export_trim.py` (new), ye doc. No commit.
