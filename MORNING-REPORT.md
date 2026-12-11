# TDM Arena — Report (11 December 2026, v3.1.0 tak)

Omer, assalam-o-alaikum. Seedhi baat pehle: **v3.1.0 live hai**
(versionCode 28). Aap ke phone test ki teen shikayatein — kahin bhi
tap karne se fire, scope atakna, match ke beech hang — teeno ki jad
mil gayi aur fix ho gayi (v2.3.0). Us ke baad map aap ki reference
tasveeron se naap kar dobara bana, aap ke approve kiye hue 4
characters game mein aa gaye un ke asal jaise saron ke saath, lobby/
inventory/emotes PUBG tarz par ho gaye. Ab sab se zaroori cheez
**aap ka dobara phone test** hai — fire, scope, hang aur graphics
tier. Neeche tafseel hai, kamiyan bhi saaf likhi hain.

## Links

- GitHub repo: https://github.com/0nlyumer/tdm-arena
- Maujooda APK (v3.1.0):
  https://github.com/0nlyumer/tdm-arena/releases/download/v3.1.0/TDM-Arena.apk
- Local APK: `builds/TDM-Arena.apk` — 80,626,023 bytes (takreeban
  77 MB; v2.0.0 mein 118 MB se ghataya gaya tha), SHA-256
  `ac7de9c7dbc3a4825e8ddce973e987d6a6389706323d47018215dfa3f97924cb`,
  package `com.tdmarena.game`, arm64-v8a, signed (debug key — updates
  ke liye yehi key barqarar hai).
- Game khulne par khud `version.json` check karta hai; naya version
  ho to Update/Later popup aata hai.

Game bilkul original hai: PUBG ke assets, naam, sounds ya copy ki
hui geometry istemal nahi hui. Map aur characters aap ki di hui
reference tasveeron se **naap kar** banaye gaye hain (size, jagah,
faasle wohi; models/textures apne ya CC0/CC-BY, credits game ke
CREDITS screen par).

## Aap ke phone test ki shikayatein — aur un ke fix (v2.3.0)

1. **"Kahin bhi tap karo, fire ho jata hai; scope atak jata hai."**
   Jad mili: phone par har touch ko game mouse-click bhi samajhta
   tha, aur fire wala code wohi nakli mouse parh raha tha — is liye
   screen par kahin bhi ungli lagti, goli chal jati. Scope button
   ka release bhi button se bahar ungli uthane par game tak nahi
   pohonchta tha, is liye scope atka rehta tha. Dono theek: ab fire/
   ADS sirf asal button ki ungli se hota hai, har button apni ungli
   alag pehchanta hai (joystick + fire + aim ek saath chalta hai),
   ungli kahin bhi uthe button release ho jata hai. Android wale
   asal touch sequence ki nakal karke test: **48/48 pass** — khaali
   jagah tap = 0 goliyan, scope khulta bhi hai band bhi.
   Saboot: `screenshots/v23-touch-rects.png`.
2. **"Match ke beech hang ho jata hai."** Teen wajahen theen, teeno
   band: physics ka catch-up spiral (slow frame ke baad game aur
   zyada kaam karne lagta tha) cap kar diya; har goli par naye
   effect nodes bante thay (peak 427) — ab sab pooled hain, match
   ke beech nayi allocation zero; aur ek FPS watchdog hai jo frame
   rate girne par khud graphics tier neeche kar deta hai taake game
   atke nahi. Map ki bhaari detail bhi ab sirf HD+ tier par aati
   hai (Balanced par primitives −19%).
3. Ye teeno fix is computer par test ho chuke hain, **lekin asal
   saboot aap ke phone par dobara test hai** (neeche checklist).

## Map dobara bana — naap kar, saboot ke saath (v2.4.0–v2.7.0)

- Purana 72×46 m ka rectangle gaya. Naya map reference tasveeron se
  pixel-naap kar bana (`reference/MEASUREMENTS.md`): **lamba
  hexagon** boundary, dono hisse **180° ghumaye hue** (mirror nahi —
  asal map aisa hi hai), spawn compound ki deewarein container-type
  (aap ki hidayat), beech mein gehra takreeban-square warehouse
  **17.3×17.3 m** (naap kar theek kiya, pehle 16×14 tha) jis ki
  chhat par 2 diamond skylights, andar 2 containers aur un ke beech
  LMG, diagonal train, L-wall, flank containers, gabled lumber shed
  sab se chauri jagah par. Har cheez apni naapi hui jagah par hai;
  bot routes bhi naye map ke hisaab se dobara likhe (route test
  57/57, saari lanes dono teams istemal karti hain).
- **Saboot tasveerein:** `screenshots/v26-map-sidebyside.png`
  (reference vs hamara map, saath saath), `v26-map-topdown.png`,
  `v24-map-spawnview.png`, `v27-warehouse-topdown.png`.
- Saaf baat: asal map ke metre measurements kahin publish nahi
  hote; naap reference tasveeron se hai aur container/darwaze jaise
  asal size anchor hain. Faasle chhote/bare lagein to aap bataein,
  adjust ho jayega — aap ka playtest hi asal naap hai.

## 4 characters — aap ki sheets wale (v2.4.0, chehre v2.6.0, sar v3.1.0)

Soldier gaya. Ab 4 characters hain, lobby mein select hote hain,
bots mein bhi chaaron ghule mile aate hain, LAN par bhi sync hote
hain:

1. **CLASSIC** — safed tee, jeans, boots.
2. **HOODIE** — bhari jism, daarhi, hoodie + cargo.
3. **JACKET** — female, cap + ponytail, quilted bomber.
4. **CHECK** — patla, check shirt, shorts, gloves, mask.

- Har character ka sar ab **MakeHuman (CC0) asal insaani sar** hai —
  har ek ke liye alag morph (mazboot jabra / bhari daarhi wala /
  female / jawan), aankhein sockets mein, bhanwein geometry,
  palkein jhapakti hain, helmet/cap/mask naye sar par fit. Pehle
  wala cartoon-chehra masla zyadatar khatam.
- Lobby mein character beech mein gun haath mein liye khara hota hai
  (peeth par gun nahi); select cards se badlo, choice save rehti hai.
- **Saboot:** `screenshots/v28-all4.png`,
  `v28-char1-composite.png` se `v28-char4-composite.png` (sheet vs
  game saath saath), `v28-charN-lobby/front/back/face.png`,
  `v28-gear-helmet/capmask/visor.png`.
- Saaf baat: kapre/rang/silhouette sheets se milte hain, sar ki
  banawat asal hai, lekin chehra ab bhi photoreal nahi aur baal
  ab sab se kamzor hissa hain (clump shells). Sheet jaisa photoreal
  chehra chahiye to paid model/artist lagega.

## Lobby, inventory, emotes (v2.5.0–v2.7.0)

- **Lobby PUBG tarz par:** character bilkul beech mein, bara START
  neeche right (344×94) + mode card + camera chip, upar profile/
  currency/settings, right friends strip, left rooms/daily column,
  EMOTE button. Pehle/baad: `screenshots/v25b-before-lobby.png`,
  `v25b-after-lobby.png`.
- **Inventory 10 tabs:** SHIRTS / PANTS / BOOTS / GLOVES / MASK /
  CAPS / HELMETS / BACKPACKS / FIREARMS / EMOTES — takreeban 37
  items, rarity AAM/KHAS/SHAHI/LEGEND, coins se khareedo. Shirt/
  pants/boots equip karne se character ke kapre ka rang badal jata
  hai; gloves/mask/cap/helmet/backpack asal geometry hain. Sab save
  hota hai, LAN par doosre ko bhi dikhta hai.
  Tasveer: `v25b-after-inventory.png`, `v25b-after-inventory-equipped.png`.
  Had: kapra naya design nahi banta, rang badalta hai; helmet cap
  ki jagah le leta hai.
- **Emotes:** WAVE, DANCE (Bhangra), SPIN, BOW + JEET JUMP item.
  Lobby mein picker; match ke andar smiley button se radial wheel —
  fire/move/damage/death par khud cancel; bots kabhi kabhar kill ke
  baad emote karte hain; LAN par emote doosre phone par bhi dikhta
  hai (v2.7.0). Tasveer: `v25b-after-emote-dance.png`,
  `v28b-hud-editor-emote.png`.
- Profile asal XP/level ke saath (match se XP milta hai), armory
  stat bars + attachment delta, friends cards.

## Guns, damage numbers, feel (v2.5.0, v3.1.0)

7 guns + centre LMG, naam original: AR-4 Viper, AK-7 Bear, SC-16
Falcon, UZ-9 Wasp, K-98 Marksman, AW-300 Longshot, DB-12 Twin,
LMG-249 Buzzsaw.

- Damage dobara research karke set (`DAMAGE-MATH.md` sources ke
  saath): sar AR ×2.35 / bolt ×2.5, upper body ×1.10, lower ×0.95,
  baazu/taang ×0.60, Lv2 helmet/vest 40% kami. AR sar par 2, upper
  chest par 4 goliyan; K-98 sar par 1; AW-300 TDM mein kahin bhi 1.
- **Damage numbers:** hit par floating number dikhta hai (settings/
  pause se on/off; default off hai — on karke dekhein).
- Magazine/reload bhi researched (LMG reload 7.0 s waghera), reserve
  ammo TDM ki tarah infinite. Ek mag double-count bug bhi fix hua.
- Scope match ke andar backpack se equip/unequip hota hai (PUBG
  rules), peek strafe feel, prone crawl 1.2 m/s.
- v3.1.0 feel tuning naap kar: har class ka recoil pattern (Bear ka
  S-drift seekhne wala hai), ADS speed tartib SMG<shotgun<AR<LMG<
  sniper, crouch/prone par spread kam (×0.75/×0.55), aim sensitivity
  curve — bareek aim 0.61×, tez flick 1.52×.
- Attachments asal asar ke saath: red dot/2x/4x/8x, suppressor,
  extended mag, foregrip, laser. 87 original sounds, koi sampled
  audio nahi.

## Baaki game (mukhtasar)

- 4v4, pehli team 40 kills; 3-2-1-GO countdown, respawn 2.5 s +
  5 s spawn protection, MVP results (K/D/A/damage/accuracy), kill
  streak banners (FIRST BLOOD/DOUBLE/TRIPLE/RAMPAGE), scoreboard
  (score strip tap), killcam.
- Bots: lanes/roles/cover/peek, difficulty Easy/Normal/Hard asal
  farq ke saath (reaction 0.87/0.44/0.32 s), heal karte hain,
  grenade samajh kar phenkte hain, vault/climb karte hain, sniper
  container ki chhat par prone hota hai.
- Movement PUBG tuning par (`MOVEMENT.md`): run 4.7/sprint 6.2,
  vault ≤1.25 m, climb ≤1.45 m, grenade cook/underhand/arc.
- HUD: gol PUBG-tarz buttons original icons, drag-customize editor
  (size/opacity/jagah, emote button bhi), compass goliyon ke nishan
  ke saath, hexagon minimap. Settings 7 tabs, sab save hoti hain.
- **LAN/hotspot:** ek phone host, baaki auto-discovery se room
  dhoondh kar join; damage/score/look/attachments/emotes/meds sab
  sync; reconnect par K/D+meds wapas; host chhor jaye to saaf band.
  Agle version ke liye join-retry bhi tayyar hai: host match bana
  raha ho aur pehla handshake fail ho jaye to game khud chand dafa
  dobara join try karega, ek tap kaafi hoga.
- QA haal: UI 32/32, match 33/33, collision 33/33, route 57/57,
  touch 48/48, account 24/24, LAN rematch/reconnect/emote pairs
  pass, bot sim har version poora. APK 77 MB.

## Omer, aap ka dobara test (sab se zaroori)

v3.1.0 install karke ye chaar cheezein khaas check karein:

1. **Fire:** khaali jagah tap karein — goli nahi chalni chahiye.
   Joystick pakre hue fire + aim ek saath karein.
2. **Scope:** ADS dabayein, ungli button se bahar le ja kar uthayein
   — scope band ho jana chahiye, atakna nahi chahiye.
3. **Hang:** poora match khelein (40 kills wala). Beech mein atakna/
   rukna to nahi? Phone garam to nahi hota?
4. **Tier/FPS:** Settings → Graphics pehle **Balanced**, phir **HD/
   Ultra HD**. Kaun sa tier smooth chalta hai, bataein — default
   waisa hi set kar dein ge. Smooth tier kamzor phone ke liye hai.

Saath mein: 4 characters aur map ke faasle dekh kar bataein ke
sheets/reference ke kitna qareeb hain. Doosra phone ho to LAN test
bhi: ek host, doosra join — movement/score/emote sync check karein
(ye ENet ka asal test hoga, yahan sirf WebSocket test hua hai).

## Aap ke 2 pending kaam (jab waqt mile)

### 1) Google Client ID (muft, takreeban 10 minute)
Tafseel `GOOGLE-SIGNIN-SETUP.md` mein hai. Khulasa: Google Cloud
Console par project `TDM Arena` → OAuth consent screen (External,
Test users mein apni Gmail) → Credentials → OAuth client ID →
Android: package `com.tdmarena.game`, SHA-1
`71:7E:B4:73:56:B4:82:0F:3E:23:1E:B8:DE:19:20:EA:32:75:03:00`.
Jo Client ID mile wo bhej dein (public hoti hai, secret nahi).
Us ke baad deep-link wala hissa Muse karega. Tab tak guest mode
mein game poori chalti hai, kuch band nahi.

### 2) GD-Sync key (online room code, muft shuruaat)
https://www.gd-sync.com par free account → API key bana kar bhej
dein. UI + code tayyar hai, key milte hi online chalu karke free
tier par 2v2 test hoga. Asal 4v4 online launch par Indie plan
**$7/month** (8 players/lobby). LAN har haal mein chalta rahega.

## Honest kamiyan

1. **Chehra photoreal nahi, baal kamzor hain** (upar characters mein
   tafseel). Sar ki banawat asal ho gayi hai; sheet jaisi pehchan
   ke liye paid model/artist chahiye.
2. **Map ke naap reference se andaze hain** — asal metre kahin
   publish nahi. Aap ka playtest asal check hai.
3. **Phone FPS ab bhi untested hai** — yahan software rendering hai.
   Draw calls bohat kam ho chuke (lane takreeban 500, overview
   takreeban 408 Balanced), APK 77 MB, watchdog tier khud girata
   hai — lekin pakka jawab aap ke test (upar point 4) se milega.
4. **ENet phone par untested** — LAN yahan WebSocket par poora match
   sync test hua; phone default ENet hai. WebSocket fallback hai.
5. **Online aur Google sign-in chalu nahi** — dono aap ke upar wale
   2 kaamon par ruke hain; code/UI tayyar hai.
6. **Renderer GL Compatibility hai** (har Android phone par chalne
   ke liye) — SSAO/SSR/volumetric fog jaise Unreal effects nahi.
   Yehi PUBG visuals se sab se bara farq hai.
7. Chhoti cheezein: prone mein left haath fore-grip se kuch door
   rehta hai (pose ki had), foot IK mein pelvis drop nahi, inventory
   kapra rang badalta hai design nahi, pause se bots nahi rukte
   (online style), friendly fire bilkul nahi (design faisla —
   confirm kar dein), APK debug key se signed hai (Play Store ke
   liye release key + $25 account lagega), updater ka installer
   Android 10+ par phone test se pakka hoga.

## Version safar (mukhtasar)

| Version | Kya bana |
|---|---|
| v0.1–v0.9 | Pehli playable game se LAN mukammal tak: bots, guns, HUD, lobby, inventory, settings, attachments, QA audit. |
| v1.0–v1.9 | LOD/performance, loading prewarm, movement tuning, vault/climb, animation depth, scoreboard, multi-touch fix, bot AI naap kar, 87 sounds. |
| v2.0–v2.2 | APK 118→73 MB, kill-streak banners, results screen, draw-call cuts, LAN reconnect/rematch, profile/armory rebuild, asal XP. |
| **v2.3.0** | **Aap ke phone test ke fix: tap-fire, scope atakna, hang.** |
| **v2.4.0** | **Map naap kar dobara + 4 approved characters.** |
| v2.5.0 | Lobby/inventory 10 tabs/emotes/TPP camera, researched damage/mag/reload, scope equip. |
| v2.6.0 | Match ke andar emote wheel, map ki exact jagahen + rotational routes, chehre/baal paint. |
| v2.7.0 | LAN emote sync, warehouse 17.3×17.3 naap kar, sar research (MakeHuman CC0 chuna). |
| **v3.1.0 (live)** | **MakeHuman sar chaaron characters par, poora QA sweep green, weapon feel + sensitivity curve.** |

## Screenshot saboot (kahan dekhein)

- Map: `screenshots/v26-map-sidebyside.png`, `v26-map-topdown.png`,
  `v24-map-spawnview.png`, `v27-warehouse-topdown.png`
- Characters: `screenshots/v28-all4.png`,
  `v28-char1-composite.png` … `v28-char4-composite.png`,
  `v28-charN-lobby/front/back/face.png`, `v28-anim-*.png`
- Lobby/inventory/emote: `screenshots/v25b-after-lobby.png`,
  `v25b-after-inventory.png`, `v25b-after-emote-dance.png`,
  `v25b-after-tpp.png`
- Touch fix: `screenshots/v23-touch-rects.png`,
  `v23-firing.png`, `v23-scope-marksman.png`
- Purane sets version-dar-version farq ke liye maujood hain
  (`v09-*` se `v27-*`).

Note: tasveerein is computer ki software rendering se hain — phone
par game is se smooth chalegi, asal FPS aap ke test se pata chalega.
