# TDM Arena — Subah ki Report (11 December 2026)

Omer, assalam-o-alaikum. Raat bhar game par kaam hua hai. Ye report
parh kar aap ko saaf pata chal jayega ke kya ban gaya, ab game mein
kya kya hai, aap ko sirf kaun se 3 kaam karne hain, aur kamiyan kya
hain — kuch chhupaya nahi gaya.

## Sab se pehle: asal haalat (saaf baat)

- **Abhi live/release version v1.3.0 hai** (versionCode 13). Raat ke
  kaam se game v0.1.0 se v1.3.0 tak pohoncha hai — v1.0, v1.1, v1.2
  aur v1.3 sab release ho chuke hain.
- Is aakhri round (v1.4.0 tayyari) mein ye report v1.3.0 tak update
  hui, final QA pass chala aur fresh Ultra screenshot set
  `screenshots/v14-*.png` bana. Naya version number/APK/release is
  round mein nahi bana — wo integrator ka agla step hai.
- Game ka naam **TDM Arena** hai, map ka naam **Depot Yard**. Ye
  bilkul original game hai: PUBG ke assets, naam, sounds ya map ki
  copy ki hui geometry istemal nahi hui. Models/textures free
  CC0/CC-BY hain (credits game ke andar CREDITS screen par bhi hain),
  baaki sab code, UI, sounds aur textures khud banaye gaye hain.

## Links

- GitHub repo: https://github.com/0nlyumer/tdm-arena
- Maujooda APK (v1.3.0) download:
  https://github.com/0nlyumer/tdm-arena/releases/download/v1.3.0/TDM-Arena.apk
- Update check file (game khud parhta hai):
  https://raw.githubusercontent.com/0nlyumer/tdm-arena/main/version.json
- Local APK: `builds/TDM-Arena.apk` — 114,567,356 bytes (takreeban
  109 MB), SHA-256
  `49f6694a363171f20208210d4d19102a16e1bf960770b1104d60cf5bd63def9e`,
  package `com.tdmarena.game`, arm64-v8a, signed (debug key — updates
  ke liye yehi key barqarar rakhni hai).

Game khulne par khud GitHub se `version.json` check karta hai. Jab
naya version aayega to Update/Later ka popup aayega, APK download ho
kar installer khulne ki koshish karega.

## Raat bhar kya bana — version-wise

| Version | Kya bana |
|---|---|
| **v0.1.0** | Pehli playable game: 4v4 TDM bots ke khilaf, Depot Yard map, 7 guns + centre LMG, TPP/FPP, ADS/scope, poora HUD, lobby/profile/friends/armory, 6-tab settings, offline LAN room (auto-discovery), in-app updater, signed Android APK. |
| **v0.2.0** | Graphics pass (aasman, sooraj, baadal, fog, glow, 34 procedural textures, tafseeli props, muzzle/tracer/impact effects); aim assist, gyro, har gun ka apna recoil, damage-direction/low-HP feedback, 28 sounds; HUD drag-customize editor; inventory shop (rarity AAM/KHAS/SHAHI/LEGEND); guest + Google account flow; loading/searching screens. |
| **v0.3.0** | Visual overhaul: cartoon soldier gaya, realistic rigged soldier aaya (50 mocap animations), procedural camo uniforms, realistic gun models, 12 CC0 PBR texture sets + PBR props, behtar lighting/colour grade, hawa mein dust, bullet-hole nishan; graphics tiers Ultra HD tak (MSAA 8x). |
| **v0.4.0** | Map research karke dobara banaya gaya (72×46 m, warehouse ke 4 darwaze, andar 2 containers, beech mein LMG); PUBG-style gol HUD buttons original icons ke saath; lobby redesign; kaam karta compass + goliyon ki direction ke nishan; bhari jism wala character, daarhi, aankhein, backpack, dono haathon se gun pakarna; 45 sounds; grenade arc preview. |
| **v0.5.0** | Character mein jaan: saans, wazan shift, idhar-udhar dekhna, palkein jhapakna, kapron/backpack ki spring sway, baal/daarhi detail; animation fixes; PUBG TDM damage math (neeche tafseel); collision solid (33/33 tests); sounds 45 se 73 (lobby music, UI sounds). |
| **v0.6.0** | Blender mein character edit (bhari jism bake, chehra sculpt, daarhi/baal geometry, helmet refit); draw calls takreeban 77% kam; warehouse andar ki tafseel (trusses, lamps, light shafts); match countdown 3-2-1-GO, grenade cooking, bot difficulty (Easy/Normal/Hard), results screen (MVP, K/D/A, damage, accuracy), LAN ping/reconnect, online room-code UI. |
| **v0.7.0** | Guns seedhi orientation mein + original attachments (red dot/2x/4x/8x scope, suppressor, extended mag, foregrip, laser); skin paint (stubble, hont, kaan, gloves); settings 7 tabs (Pick-Up naya), English/Urdu labels, crosshair opacity/thickness, joystick deadzone, camera height; armory attachment preview; scope glint. |
| **v0.8.0** | Attachments match ke andar asal asar ke saath (ext mag zyada goliyan, suppressor chhupa fire, scope zoom, grip recoil kam, laser hip-fire); walk-over pickups (LMG/ammo/frag); profile career stats asal jama hona; character variants (helmet/daarhi/outfit/backpack — lobby wala look hi match mein); poora QA audit (UI 32/32, edge cases 33/33, LAN full-match sync, 12 bugs fix). |
| **v0.9.0** | Performance: draw calls overview 2222 → 833, lane 1374 → 606, spawn 1450 → 634, TPP 2209 → 770; LAN mukammal (meds heal sync, guest attachments/look sync, host chhor jaye to saaf band, reconnect par K/D+meds wapas); pehli dafa HOW TO PLAY tutorial; CREDITS screen; app icon + splash; README; visual bugs fix. |
| **v1.0.0** | LOD system: soldier + 8 guns ke halke models (LOD1/LOD2, 7 m/16 m par badalte hain), lane draw calls 764 → 500, primitives −31.6%, overview 408 draws; morning report + final Ultra screenshot set `v10-*.png`. |
| **v1.1.0** | Map triangles 498,570 → 259,696 (−48%): rack guns LOD, halke props, zoned culling; draw calls takreeban 430 (Balanced); LOD crossfade (0.22 s) + hysteresis; spawn prewarm (weapon switch 52–353 ms → takreeban 2 ms); ballistic goggles (VR visor gaya), backpack MOLLE/tapered, TPP camera clip fix, container roof/warehouse glass/backdrop detail. Screenshots `v11-*.png`. |
| **v1.2.0** | Loading prewarm: match start 4,340 → 2,232 ms, per-spawn 344–793 → 25–44 ms; PUBG-style loading screen (map preview, tips, asal progress); garam (warm) ground colour, backpack soft sag, curved goggles, backdrop (road ring, container stacks, masts, poles); bot tricks (juke, jump-peek, crouch-drop, wide swing) + radio barks (5 clips), killcam killer highlight, ambience + warehouse indoor reverb; sounds 73 → 80. Screenshots `v12-*.png`. |
| **v1.3.0 (live)** | Map build loading ke frames mein chunked (10 stages): prebuilt match start mein map sirf 7–25 ms, kul takreeban 431 ms; asal jaise foliage-card darakht/jhaariyan (+2 draw calls), indoor reverb zones (warehouse/huts/sheds), apron par ret (sand) ke hisse; PUBG movement tuning (`MOVEMENT.md`): run 4.7 / sprint 6.2 m/s gun neeche, ADS walk 2.35/1.6, crouch 2.6 / prone 1.1, backpedal ×0.72, peek 16°, jump 1.0 m, landing recovery, sprint se reload cancel, har class ka weapon-switch time, grenade 20 m/s (21.6 m range), head-bob kam; ungliyon ki grip pose + elbow IK. Screenshots `v13-*.png`. |

## Ab game mein kya kya hai

### Map — Depot Yard
- 72×46 metre ka arena, 3 lanes (beech wali z=0, side wali z=±14).
- Dono taraf spawn huts (9×13 m) jahan gun racks aur table hai;
  respawn 2.5 second, 5 second spawn protection (hut se bahar
  nikalne ya fire karne par khatam).
- Beech mein warehouse 16×14 m, oonchai 4.6 m, **bilkul 4 darwaze**,
  andar 2 containers (6.06×2.44×2.60 m) aur un ke beech LMG wala
  plinth. Container par charhne ke liye step crates.
- Bahar 2-manzila container stacks, 2 train carriages (diagonal,
  sniping ke liye), dono flank par lakri ke sheds, crouch cover
  (1.1 m), crates/barrels/sandbags ki cover chain.
- Dono taraf bilkul barabar (mirrored) — kisi team ko faida nahi.
- PBR textures (asphalt, concrete, container, rusted metal, lakri,
  eent, gravel, ghaas waghera), dust particles, bullet-hole nishan,
  warehouse ke andar lamps/trusses/light shafts, foliage-card
  darakht/jhaariyan, backdrop mein road ring/container stacks/masts,
  aur har band jagah (warehouse/huts/sheds) ka apna indoor reverb.

### Character
- Realistic rigged soldier, 50 mocap animations: khara, chalna,
  daurna, crouch, prone, jump, reload, hit, death waghera.
- Bhari jism, daarhi/moonchh, aankhein/bhanwein/naak, helmet/vest/
  boots/backpack hamesha nazar aata hai, dono haathon se gun grip.
- Zinda lagne wali harkatein: saans, wazan shift, gardan ghuma kar
  dekhna, palkein jhapakna, ungliyon ki harkat, lobby mein gun
  inspect wali nazar; backpack/pouches/antenna/jacket ke hisse
  daurne par hilte hain.
- Variants: helmet dome/cap/boonie/bare/visor, daarhi full/short/
  goatee/clean, outfit geometry (khuli jacket, rolled sleeves, pads),
  backpack variants. Bots mein bhi variety hai; lobby mein jo look
  equip kiya, match mein wohi dikhta hai.
- Team colours + nameplates.

### Guns aur damage
7 guns + centre wali LMG, sab ke naam original:
AR-4 Viper, AK-7 Bear, SC-16 Falcon, UZ-9 Wasp (SMG), K-98 Marksman,
AW-300 Longshot, DB-12 Twin (shotgun), LMG-249 Buzzsaw (map ke
beech mein).

Damage math research par mabni hai (`DAMAGE-MATH.md`):
- HP 100, sab ko Lv2 helmet + Lv2 vest (40% kami, sirf usi hisse
  par — baazu/taangon par armour nahi).
- AR chest par 4 goliyan, sar par 2; K-98 sar par 1 goli; AW-300
  sar par 1 goli; UZ-9 chest par 6; shotgun qareeb se 1 shell
  (9 mein se 7 pellets lag jayen to).
- Frag grenade ×2 har life: 3.5 m ke andar jaan-lewa, 8.5 m tak
  nuqsan, deewar ke peeche mehfooz (line-of-sight check), cooking
  (hold karke fuse jalana), arc preview, deewar se takra kar bounce.
- Attachments asal asar ke saath: scopes (red dot/2x/4x/8x),
  suppressor, extended mag, foregrip, laser.
- Recoil pattern har gun ka apna, spread stance/movement se badalta
  hai, aim assist, gyro aim, scope glint, hitmarker, headshot sound,
  kill feed, damage-direction nishan, low-HP vignette.
- 80 original sounds: har gun ki fire/reload alag, footsteps satah
  ke hisaab se (concrete/mitti/metal/lakri/ghaas), grenade pin/throw/
  dhamaka, door ki goliyan, bullet whiz, UI, lobby music, jeet/haar
  ki dhunein. Koi sampled audio nahi.

### Buttons / HUD (controls)
- Left joystick + sprint lock; right bara fire button (left fire
  optional); ADS/scope button; peek L/R (peek-&-fire optional);
  jump/crouch/prone stack; reload; grenade (hold = cook/arc);
  7 weapon slots; health neeche beech mein; minimap upar right
  (apni team); compass upar beech mein (degrees, cardinals, dushman
  ki goliyon ke nishan); score upar beech mein (neela | FIRST TO 40
  | laal); team list + kill feed upar left; crosshair (rang/size/
  style settings se); BAG backpack panel (ammo/grenades/meds);
  pause.
- Buttons gol, halke kaale, safed kinari, original icons.
- **HUD drag-customize editor:** 17 elements jahan chaho ghaseet kar
  rakho, 3 saved slots, presets (classic/arena/claw), button
  opacity/size — sab save ho jata hai.
- PC par WASD + mouse bhi chalta hai.

### Settings (7 tabs, sab save hoti hain)
- **Basic:** naam, language English/Urdu, aim assist, peek-&-fire,
  left fire, ADS tap/hold, FPP/TPP, FOV, gyro mode.
- **Controls:** layout presets, HUD customize, button opacity/size,
  joystick deadzone.
- **Sensitivity:** TPP/red-dot/2x/4x/8x/gyro alag alag, sprint sens.
- **Graphics:** Smooth/Balanced/HD/HDR/Ultra HD tiers, FPS cap
  30/60/90/120, AA Off/FXAA/MSAA, render scale, style Classic/
  Colorful/Realistic/Movie, shadows, brightness. Default Balanced +
  Realistic.
- **Audio:** master/SFX/music/UI + mutes.
- **Crosshair:** rang/style/size/opacity/thickness.
- **Pick-Up:** auto-pickup on/off, style, range, auto-equip.
- Camera height, damage numbers toggle bhi hai. QA mein har setting
  toggle karke check ki gayi ke disk par save hoti hai — 0 mismatch.

### Inventory / Armory / Profile / Friends
- Inventory shop: outfits, helmets, backpacks, gun skins, emotes;
  rarity **AAM / KHAS / SHAHI / LEGEND**; coins se khareedo, equip
  karo, character par foran preview; daily coin claim.
- Armory: har gun ka 3D preview, stat bars, attachment slots, skins.
- Profile: career stats (K/D, win %, accuracy, headshot %),
  collections, match history.
- Friends: add/remove, local save.
- Lobby: beech mein ghumta hua 3D character (drag karke ghumao),
  outfit/emote, bara START left par, mode card (TDM 4v4 first-to-40
  / TRAINING first-to-10), profile upar left, currency + gear upar
  right, friends panel right, bottom nav.
- Pehli dafa HOW TO PLAY tutorial (skip ho sakta hai, lobby se dobara
  khul sakta hai), CREDITS screen.

### Match aur bots
- 4v4, pehli team 40 kills par jeet ti hai; 3-2-1-GO countdown;
  health regen; MVP results screen (K/D/A/damage/accuracy); match
  history profile mein save.
- Bots: lane routes (hut ke darwazon/warehouse ke darwazon se),
  line-of-sight se dekhna, burst fire, strafe, cover lena, grenade,
  roles, phans jayen to khud nikalna; difficulty Easy/Normal/Hard;
  personality tricks (juke, jump-peek, crouch-drop, wide swing) aur
  radio barks. Bots dono teams bharte hain; insaan aaye to bot ki
  jagah le leta hai.
- Movement PUBG tuning par hai (v1.3.0, upar table dekhein); marne
  par killcam mein qaatil highlight hota hai; loading screen par map
  preview + tips + asal progress dikhta hai aur match jaldi shuru
  hota hai (prewarm + chunked map build).

### Offline (LAN / hotspot)
- Ek phone host banta hai, baaki usi Wi-Fi/hotspot par room khud
  dhoondh lete hain (UDP auto-discovery, ping + players/8 dikhta
  hai), ya IP likh kar join. Baaki jagah bots bhar dete hain.
- Damage/score host ke paas authoritative; position/health/meds/
  attachments/look/held-weapon sab sync; reconnect par K/D aur meds
  wapas mil jate hain; host chhor jaye to match saaf tareeqe se band.
- UDP block ho to WebSocket (TCP) fallback bhi bana hua hai.
- Do-instance test mein poora match 5-4 sync ke saath chala
  (WebSocket par; ENet phone par test baaki hai — neeche kamiyon mein).

### Online (internet room code)
- Lobby mein **ONLINE ROOM (CODE)** ki UI tayyar hai: CREATE ONLINE
  ROOM + 6-harf code se JOIN. Code bhi tayyar hai lekin band hai
  (`online.gd` mein `ONLINE_ENABLED := false`, API key khaali) —
  GD-Sync ki key milte hi chalu hoga. Tab tak LAN hi multiplayer hai.
- Plan (`ONLINE-PLAN.md`): GD-Sync free tier 4 players/lobby (2v2
  test), asal 4v4 ke liye Indie $7/month (8/lobby) launch par.

### Google sign-in / account
- Guest profile khud ban jata hai; game guest mode mein poori chalti
  hai, kuch band nahi hota.
- Google OAuth flow code mein tayyar hai, lekin Client ID khaali hai
  (`account.gd` mein `GOOGLE_ANDROID_CLIENT_ID := ""`) — ID milte hi
  Android deep-link wala hissa Muse karega. Account tests pass hain.

## Final screenshots (Ultra HD, 1280×720)

Sab se nayi set is round ki hai (`screenshots/` folder mein):

1. `v14-lobby.png` — lobby, character beech mein, START + mode card.
2. `v14-character.png` — character full view map mein (goggles, backpack, gun grip).
3. `v14-map.png` — Depot Yard overview (warehouse, containers, train, darakht).
4. `v14-hud.png` — match ke andar HUD (buttons, compass, minimap, score).

Us se pehle ke version sets bhi maujood hain, version-dar-version
farq dekhne ke liye:

- `v13-*.png` — map overview/lane/apron/trees/spawn/loading +
  movement poses (sprint, ADS walk, crouch, prone, peek, jump, hands).
- `v12-*.png` — loading screen, overview/lane/warehouse/backdrop,
  character, backpack, killcam.
- `v11-*.png` — character, HUD, map + after views
  (lane/overview/spawn/TPP/warehouse).
- `v10-*.png` — lobby, character, map-topdown, lane, warehouse, HUD,
  inventory, results (8 best views) + perf/look comparison shots.
- `v09-*.png` (Balanced + Ultra comparison, 26 tasveerein),
  `v08-*.png`, `v07-*.png` waghera.

Note: ye tasveerein is computer par software rendering se bani hain
(~1 FPS wali machine hai) — phone par game is se kahin smooth chalegi,
lekin asal FPS phone test se hi pata chalega.

## Omer, aap ke sirf 3 kaam

### 1) Phone par test (sab se zaroori)
1. Upar wale link se v1.3.0 APK download karke phone par install
   karein (install ke waqt "unknown apps" ki ijazat deni par sakti hai).
2. Lobby → mode card par **TDM 4v4** → **START**. Ek poora match
   khelein aur ye check karein:
   - Touch controls: joystick, fire, ADS, peek, jump/crouch/prone —
     buttons ki jagah/size theek hai? (Settings → Controls →
     CUSTOMIZE HUD se badal bhi sakte hain.)
   - FPS/smoothness: Settings → Graphics mein pehle **Balanced**,
     phir **HD/Ultra HD** try karein. Phone garam ya slow ho to
     bataein, Smooth tier bhi hai.
   - Gyro aim (Settings → Basic → Gyro) aur aim assist ka feel.
   - Awazein: gun fire, footsteps, lobby music.
   - Character/map dekh kar bataein ke PUBG TDM wali feel ke kitna
     qareeb hai, khaas taur par map ke faasle (spawn se centre,
     cover se cover).
3. Agar doosra phone hai to LAN test: dono ek hotspot/Wi-Fi par,
   ek par **OFFLINE ROOM (LAN)** → create room, doosre par room list
   mein naam aa jana chahiye — join karke dekhein ke dono taraf
   movement/score sync hai. Ye ENet ka asal test hoga.
4. Jo bhi masla mile (crash, button na chale, slow, ajeeb harkat)
   bas bata dein — screenshot ho to aur behtar.

### 2) Google Client ID (muft, takreeban 10 minute)
Poori tafseel `GOOGLE-SIGNIN-SETUP.md` mein hai. Khulasa:
1. https://console.cloud.google.com kholein, naya project
   `TDM Arena` banayein.
2. **APIs & Services → OAuth consent screen:** External, app name
   `TDM Arena`, apni emails, scopes kuch na add karein, **Test
   users** mein apni aur test karne walon ki Gmail add karein
   (Testing mode mein sirf yehi sign in kar sakenge).
3. **APIs & Services → Credentials → + Create Credentials → OAuth
   client ID → Android:** naam `TDM Arena Android`, package name
   bilkul ye: `com.tdmarena.game`, SHA-1 fingerprint ye paste karein:
   `71:7E:B4:73:56:B4:82:0F:3E:23:1E:B8:DE:19:20:EA:32:75:03:00`
4. Jo **Client ID** mile (`.apps.googleusercontent.com` par khatam
   hoti hai) wo Muse ko bhej dein. Ye public hoti hai, secret nahi —
   koi paisa nahi lagta, koi secret game mein nahi dalna.
5. Us ke baad Muse: ID `account.gd` mein dalega, Android deep-link
   (browser se game mein wapas aana) wala hissa banayega, naya APK
   dega — phir phone par asal sign-in test hoga.

### 3) GD-Sync key (online room code ke liye, muft shuruaat)
1. https://www.gd-sync.com par free account banayein (card nahi
   chahiye).
2. Dashboard se **API key** bana kar Muse ko bhej dein.
3. Us ke baad Muse: GD-Sync plugin install + enable karega, key
   `online.gd` mein rakhega, online chalu karke pehle free tier par
   2v2 test karega (do phones, alag networks — mobile data + Wi-Fi,
   room code se join).
4. Asal 4v4 online launch par Indie plan **$7/month** lagega
   (8 players/lobby). Us se pehle koi kharcha nahi. LAN har haal mein
   chalta rahega, online us ke upar add hoga.

## Honest kamiyan (jo abhi nahi hai / pakka nahi)

1. **Chehra photoreal nahi hai.** Character ka jism, uniform, helmet,
   daarhi sab behtar ho gaya hai, lekin chehra stylised hai — free
   assets ki had hai. SAM 3D jaisi AI bhi yahan nahi chal sakti
   (32 GB GPU chahiye + us ka license weapons/military use mana
   karta hai). Asal photoreal chehre ke liye paid model ya artist
   chahiye hoga.
2. **Map ke dimensions estimate hain.** PUBG TDM Warehouse ke asal
   metre measurements kahin publish nahi hote. Layout (4 darwaze, 2
   andar containers, centre LMG, flank sheds, train, spawn huts)
   7 sources se research karke match kiya gaya hai aur container
   jaisi cheezon ke asal size istemal hue hain, lekin arena/warehouse
   ke kul size andaze hain. Aap ka playtest hi asal check hai —
   faasle chhote/bare lagein to bataein, adjust ho jayega.
3. **Phone FPS untested hai.** Is computer par software rendering hai,
   is liye asal speed ka andaza nahi. Draw calls bohat kam ho gaye
   hain (overview 2222 → 833 → LOD ke baad 408, Balanced par
   takreeban 430; map triangles aadhe) aur match loading bhi tez hai,
   lekin primitives ab bhi zyada hain. Balanced default hai, Smooth
   tier kamzor phones ke liye hai — pakka jawab phone test se milega.
4. **ENet untested hai (phone par).** LAN ka poora match yahan
   WebSocket par test hua kyunke is machine ka sandbox UDP block
   karta hai. Phone par default ENet hai — hotspot par do phones se
   test baaki hai (upar step 1.3). WebSocket fallback maujood hai.
5. **Online abhi chalu nahi** — UI + code tayyar, GD-Sync key baaki
   (step 3). Plugin ke asal signatures key/plugin milne par verify
   honge; baghair test ke online on nahi kiya gaya.
6. **Google sign-in abhi chalu nahi** — Client ID baaki (step 2),
   us ke baad deep-link plugin wala kaam Muse ka hai.
7. **Updater ka installer** Android 10+ par `OS.shell_open` se khulta
   hai; pakka tareeqa native plugin (FileProvider) hai — phone par
   update test karke pata chalega, zaroorat pari to plugin banega.
8. **Renderer GL Compatibility hai** (har Android phone par chalne ke
   liye). Is ki wajah se SSAO/SSR/volumetric fog jaise Unreal-wale
   effects nahi hain — yehi PUBG visuals se sab se bara farq hai.
   Vulkan (Forward+/Mobile) par jana purane phones ko bahar kar dega.
9. Chhoti cheezein: prone mein gun kuch zameen mein dhansi lagti hai,
   foot IK mein pelvis drop nahi, sniper bots kabhi 6 second se zyada
   prone baithe rehte hain (design hai, lekin "phansa hua" lag sakta
   hai), pause dabane se bots nahi rukte (online style, UI mein likha
   hai), friendly fire bilkul nahi hai (teamkill mumkin nahi — design
   faisla, aap confirm kar dein).
10. APK debug key se signed hai — sideload testing ke liye theek hai,
    Play Store ke liye release key + $25 developer account lagega.

## QA / verification ka khulasa

- Import clean, har version par bot sim match poora (kills, respawn,
  LMG pickup, match end, MVP sab fire hue).
- QA audit (`QA-REPORT.md`): screen flows 32/32, koi dead button
  nahi (8 screens ke saare buttons gin kar check), settings sab
  persist, match edge cases 33/33, 3 seeds par bot sims pass, LAN
  two-instance poora match sync, 12 bugs mile aur fix hue.
- Collision/damage tests 33/33, account tests 25/25, SFX 80/80
  (is round ka final QA neeche verification mein hai).
- Is round ki verification report ke aakhir mein hai.

## Agle options (aap chun lein)

1. **Phone test ke baad fixes** (sab se pehle): FPS, touch feel, map
   faasle — jo aap bataein ge wohi theek hoga.
2. **Agla version release** integrator se: number bump, naya APK,
   GitHub release, updater test.
3. **Online chalu karna** GD-Sync key milte hi (2v2 free test, phir
   4v4 ke liye $7/month launch par).
4. **Google sign-in chalu karna** Client ID milte hi.
5. **Performance:** LOD lag chuka hai; ab primitives aur kam karna
   aur phone FPS naapna baaki hai.
6. **Character chehra:** paid realistic model khareedna ya artist se
   banwana (photoreal ke liye yehi rasta hai), ya maujooda stylised
   chehra aur polish karna.
7. **Naya content:** doosra map, nayi guns, daily missions, season/
   ranked, voice chat — jo aap kahein.
8. **Play Store:** release key, developer account ($25 ek dafa),
   Play Games Services (leaderboards/achievements).

## Version / updater / release consistency checklist

Is round mein check kiya gaya (local files se):

| Cheez | Maujooda value | Match? |
|---|---|---|
| `version.json` versionCode / versionName | 13 / 1.3.0 | ✅ |
| `version.json` apkUrl | `.../releases/download/v1.3.0/TDM-Arena.apk` | ✅ v1.3.0 se match |
| `updater.gd` LOCAL_VERSION_CODE / NAME | 13 / "1.3.0" | ✅ |
| `export_presets.cfg` version/code / name | 13 / "1.3.0" | ✅ |
| Package name har jagah | `com.tdmarena.game` | ✅ |
| Local APK size / SHA-256 | 114,567,356 bytes / `49f6694a...` | ✅ PROGRESS.md v1.3.0 se match |
| Git HEAD | v1.3.0 commit (`387addb`), remote `0nlyumer/tdm-arena` | ✅ |
| `account.gd` Google Client ID | khaali `""` | ⚠️ Omer step 2 baaki |
| `online.gd` ONLINE_ENABLED / API_KEY | `false` / khaali | ⚠️ Omer step 3 baaki |

**Agli release ke liye integrator ko ye sab ek saath badalna hai**
(koi ek reh gaya to updater mismatch karega):
1. `project/export_presets.cfg`: version/code 13 → **14**,
   version/name "1.3.0" → **"1.4.0"**.
2. `project/scripts/updater.gd`: LOCAL_VERSION_CODE 13 → **14**,
   LOCAL_VERSION_NAME "1.3.0" → **"1.4.0"**.
3. Naya APK export + zipalign + sign **usi debug key** se
   (`tools/debug.keystore`), size/SHA-256 note karein.
4. GitHub release **v1.4.0** bana kar `TDM-Arena.apk` upload karein.
5. `version.json`: versionCode **14**, versionName **"1.4.0"**,
   apkUrl `.../releases/download/v1.4.0/TDM-Arena.apk`, notes update.
6. README/PROGRESS update, phir commit + push. (Order zaroori hai:
   pehle release upload, phir version.json push — warna game update
   dikhayega lekin APK milega nahi.)

## Is round ki verification (final QA pass)

- Godot import: saaf (exit 0, 0 errors), log `logs/v14-import.log`.
- Bot sim (target 5): **FINAL 3-5**, match poora chala, log
  `logs/v14-sim2.log`. (Pehli koshish machine ki memory khatam honay
  par 1-3 par ruk gayi thi — dobara chalane par saaf poora hua.)
- UI tests: **32/32 PASS** (`logs/v14-ui3.log`). Pehle 31/32 tha —
  test harness purana tha (start_match ke naye arguments + chunked
  loading ka waqt); harness theek karke dobara chalaya, game code
  nahi chhua.
- Collision/damage tests: **33/33 PASS** (`logs/v14-collision2.log`).
  Pehle harness Player banane ke purane tareeqe par atak gaya tha
  (damage ke 20/20 pass ke baad); harness theek karke 33/33 hue.
- Account tests: **25/25 PASS, ALL PASS** (`logs/v14-account.log`).
- Screenshots: `project/scenes/dev_v14_shots.tscn` harness se 4
  Ultra views (1280×720) — `v14-lobby/character/map/hud.png`, sab
  `err=0`, `[V14TEST] DONE fails=0` (HUD draw calls 846), log
  `logs/v14-shots-hud.log`. Chaaron tasveerein khol kar dekhi gayi
  hain.
- Logon mein chand `Parameter "m" is null` errors aate hain —
  headless dummy renderer ke hain, match/tests rukte nahi, pehle se
  maujood hain.
- Is round mein game code change nahi hua — sirf ye report, screenshot
  harness (`dev_v14_shots.gd/.tscn`) aur test harness ki do chhoti
  marammat. Commit/push/PROGRESS edit integrator karega.
