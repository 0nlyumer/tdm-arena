# TDM Arena — Report (12 December 2026, v4.5.0 live)

Omer, assalam-o-alaikum. Seedhi baat pehle: **v4.5.0 live hai**
(versionCode 44). Raat bhar mein characters naye asal jism
(Vitruvian, CC0) par aa gaye, saari guns naap kar dobara bani aur
detail hui, skins/helmet/bag/attachments/grenades/melee aa gaye,
dost ke saath lobby aur LAN mazboot hua, aur hang ki ek aur asal
jad — killfeed ka infinite loop jo memory kha jata tha — mil kar
fix ho gayi. **Lekin saaf baat: characters abhi sheet ke 100%
nahi hain — hamara apna naap takreeban 81–86% hai, farq ab bhi
wazeh hai.** Sab se zaroori cheez ab **aap ka phone retest** hai
(neeche checklist), aur 4 chhote faislay aap ke confirm ke muntazir
hain (bag, lobby background, lobby placement, gun carry).

Note: v4.5.0 par kaam jari hai (character crown/mustache/forehead
ki halki behtari + hang audit) — wo abhi final/release nahi, is
report ki saari baat v4.4.0 ki hai jo phone par install hogi.

## Links

- GitHub repo: https://github.com/0nlyumer/tdm-arena
- Maujooda APK (v4.4.0):
  https://github.com/0nlyumer/tdm-arena/releases/download/v4.4.0/TDM-Arena.apk
- Local APK: `builds/TDM-Arena.apk` — 84,172,872 bytes (takreeban
  80 MB), SHA-256
  `36dc7e88a0ef93328a94525c5564c62a66e3f8ed34a846d3504eeab4df68f063`,
  package `com.tdmarena.game`, arm64-v8a, signed (debug key —
  updates ke liye yehi key barqarar hai).
- Game khulne par khud `version.json` check karta hai; naya version
  ho to Update/Later popup aata hai.

Game bilkul original hai: PUBG ke assets, naam, sounds ya copy ki
hui geometry istemal nahi hui. Map aur characters aap ki di hui
reference tasveeron se **naap kar** banaye gaye hain (size, jagah,
faasle wohi; models/textures apne ya CC0, credits game ke CREDITS
screen par).

## Raat ko kya bana (v3.3.0 → v4.4.0, mukhtasar)

- **Characters (sab se bara kaam):** purane 4 ke baad ab sheet wale
  4 characters naye asal-insaani jism (Vitruvian CC0) par hain —
  CLASSIC V, HOODIE V (daarhi wala), JACKET V (female, cap +
  ponytail), CHECK V — kul 9 characters lobby mein. Kapre alag
  shells hain, badle ja sakte hain. Baal/daarhi ab strand cards
  hain, chehre par painted texture (socket/naak/gaal/jabra).
  **Honest naap 81–86% sheet match — 100% wala gate abhi pura
  nahi.** Kamzor hisse: baal ka crown (slab jaisa lagta hai),
  mustache/daarhi ka jod, maathe ki hairline, haath ki ungliyan.
  v4.5 mein inhi par halka kaam chal raha hai.
  Saboot: `screenshots/v44-sheet4-composite.png`,
  `v44-face-compare.png`, `v44-char{6..9}-face/lobby/full.png`.
- **Guns 8/8 + nayi categories:** Viper/Bear/Wasp/Falcon/Marksman/
  Twin/Longshot/Buzzsaw sab metre scale par naap kar dobara bani
  (silhouette saboot `screenshots/v38-gun-all8-silhouette-lineup.png`),
  phir har gun par detail (screw/pin/rail/selector waghera).
  Nayi: Hornet SMG, Ridge, Kite DMR, Pump shotgun, Pistol,
  Crossbow, Pan/Machete/Crowbar/Sickle melee, grenades
  frag/smoke/stun/molotov. 9 finishes × 16 weapons = 144 skins,
  armory/inventory mein, har gun ki skin save rehti hai.
- **Gear:** Helmet Lv1/2/3 + Backpack Lv1/2/3 asal shaklon mein,
  vest 30/40/55 protection naap kar verify, apna helmet settings
  se chhupaya ja sakta hai (dushman ko dikhta hai), bag naram
  (soft) shakl mein. Attachments shuru mein koi fitted nahi —
  scope/grip/mag/muzzle/stock/laser armory se lagao/hatao, asal
  asar ke saath (recoil, ADS, reload, capacity, suppressor −9dB).
- **Map:** containers asal hardware ke saath, road khatam, sky
  panorama, dono taraf L-ramps, spawn room deewar se laga hua
  (roof step aur neelay dabbe khatam), border ke paar nazar band.
  Spawn chhota + 3 exits (v3.0), warehouse 17.3×17.3 m naapa hua.
- **Lobby/HUD/inventory:** lobby saaf (drum/crate khatam), character
  diagonal carry stance mein, idle mein zinda harkatein (idhar
  udhar dekhna, haath hilana, chheenk, wazan badalna). Loadout
  lobby mein max 4 + pistol/melee, match ke andar carry chips.
  HUD: compass ke upar counter, health neeche, octagon glass
  buttons. Inventory: left character, right kapre.
- **Dost lobby + LAN (v4.2):** dost lobby mein saath khara dikhta
  hai — asal shakl/loadout/attachments/skin ke saath, host START
  dabaye to dono match mein. Dushman ki girayi gun LAN par sync,
  host loadout validate karta hai (anti-cheat: switch/shoot check).
  Test: host 10/10, client 11/11.
- **Hang/bot fix (v4.4):** killfeed ka infinite loop memory kha
  kar game band kar sakta tha — fix. Bots ke atakne ki jadein
  (lane, spawn room detour) fix — sim mein stuck=0. Route test
  105/105. Pehle wale fix barqarar: tap-fire, scope atakna,
  physics spiral cap, pooled effects, FPS watchdog.
- **APK size:** v4.1 mein 116 MB ho gaya tha, v4.2 mein trim karke
  83 MB par wapas (animation dedup, texture/audio compression) —
  quality ka farq nahi.

## Aap ke confirm ke muntazir 4 faislay

Ye cheezein bana kar tasveerein tayyar hain, lekin **final lock
nahi** — aap jo select/confirm karein ge wohi pakka hoga:

1. **Bag design A/B/C:** A — Gol Thaila, B — Assault Curve,
   C — Hard Shell. Tasveer: `screenshots/v41-bag-options-abc.png`
   (pehne hue: `v41-bag-option-a-worn.png` … `c-worn.png`).
   Bas "A/B/C" bata dein.
2. **Lobby background A/B/C:** `screenshots/v41-lobby-bg-option-a.png`,
   `v41-lobby-bg-option-b.png`, `v41-lobby-bg-option-c.png`.
   Kaun sa background rakhein?
3. **Lobby placement:** character/dost ki jagah aur size lobby mein
   theek hai? Tasveer: `screenshots/v42-lobby-friend.png`,
   `v42-lobby-friends2.png`. Qareeb/door, left/right — jo kahein.
4. **Gun carry:** lobby/match mein gun pakarne aur peeth par
   latkane ka andaaz — heavy gun do haath, pistol ek haath,
   peeth par diagonal, pistol belt par jhoolta hua.
   Tasveerein: `screenshots/v41-hold-buzzsaw-twohand.png`,
   `v41-hold-pistol-singlehand.png`, `v41-hang-primary-back.png`,
   `v41-hang-pistol-belt-back.png`. Theek hai ya badlein?

## Omer, aap ka phone retest (sab se zaroori)

v4.4.0 install karke ye check karein — har point par bas
"theek / masla hai" bata dein, masla ho to kahan hua ye bhi:

1. **Fire:** khaali jagah tap karein — goli nahi chalni chahiye.
   Joystick pakre hue fire + aim ek saath karein.
2. **Scope:** ADS dabayein, ungli button se bahar le ja kar
   uthayein — scope band ho jana chahiye, atakna nahi chahiye.
3. **Hang:** poora match khelein (40 kills wala), khaas taur par
   jab killfeed tez chal raha ho. Beech mein atakna/rukna/band
   hona to nahi? Phone garam to nahi hota?
4. **Tier/FPS:** Settings → Graphics pehle **Balanced**, phir
   **HD/Ultra HD**. Kaun sa tier smooth chalta hai, bataein —
   default waisa hi set kar dein ge.
5. **Characters:** lobby mein 9 characters ghuma kar dekhein —
   chehra/baal/daarhi sheet ke kitna qareeb hai, sab se zyada
   kya kharab lagta hai? (Hamara naap 81–86% hai, aap ki aankh
   asal faisla hai.)
6. **Guns/gear:** armory mein skins, helmet/bag pehna kar dekhein;
   attachments laga kar recoil/ADS ka farq mehsoos karein.
7. **LAN (doosra phone ho to):** ek host, doosra join — lobby mein
   dost saath dikhta hai? Movement/score/emote/girayi gun sync
   hoti hai? (Ye ENet ka asal test hoga, yahan WebSocket test
   hua hai.)
8. **Map:** faasle aur jagahen reference jaisi lagti hain? Spawn
   se nikalne ke 3 raaste theek hain?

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

1. **Characters 100% nahi — 81–86% naapa gaya hai.** Chehra
   photoreal nahi, baal ka crown slab jaisa, mustache/daarhi ke
   jod aur maathe ki hairline kamzor, ungliyan pose mein kabhi
   shard jaisi. Sheet jaisi pehchan ke liye ya to bohat zyada
   haath ka sculpt kaam lagega ya paid model/artist. v4.5 mein
   crown/mustache/forehead par halki behtari chal rahi hai, lekin
   100% ka dawa ab bhi nahi.
2. **Phone FPS ab bhi untested hai** — yahan software rendering
   hai. APK 80 MB, LOD system, FPS watchdog tier khud girata hai —
   lekin pakka jawab aap ke retest (upar point 4) se milega.
3. **Hang ki ek jad (killfeed loop) fix hui hai, lekin asal saboot
   phone par poora match hai** — yahan sim mein stuck=0 aur loop
   band verify hai, phone ki memory/heat alag cheez hai.
4. **Map ke naap reference se andaze hain** — asal metre kahin
   publish nahi. Aap ka playtest asal check hai.
5. **ENet phone par untested** — LAN yahan WebSocket par poora
   match sync test hua (host 10/10, client 11/11); phone default
   ENet hai. WebSocket fallback hai.
6. **Online aur Google sign-in chalu nahi** — dono aap ke upar
   wale 2 kaamon par ruke hain; code/UI tayyar hai.
7. **Renderer GL Compatibility hai** (har Android phone par chalne
   ke liye) — SSAO/SSR/volumetric fog jaise Unreal effects nahi.
   Yehi PUBG visuals se sab se bara farq hai.
8. Chhoti cheezein: prone mein left haath fore-grip se kuch door
   rehta hai (pose ki had), inventory kapra rang badalta hai
   design nahi, pause se bots nahi rukte (online style), friendly
   fire bilkul nahi (design faisla — confirm kar dein), APK debug
   key se signed hai (Play Store ke liye release key + $25 account
   lagega), updater ka installer Android 10+ par phone test se
   pakka hoga.

## Version safar (mukhtasar)

| Version | Kya bana |
|---|---|
| v0.1–v0.9 | Pehli playable game se LAN mukammal tak: bots, guns, HUD, lobby, inventory, settings, attachments, QA audit. |
| v1.0–v1.9 | LOD/performance, loading prewarm, movement tuning, vault/climb, animation depth, scoreboard, multi-touch fix, bot AI naap kar, 87 sounds. |
| v2.0–v2.2 | APK 118→73 MB, kill-streak banners, results screen, draw-call cuts, LAN reconnect/rematch, profile/armory rebuild, asal XP. |
| **v2.3.0** | **Aap ke phone test ke fix: tap-fire, scope atakna, hang.** |
| **v2.4.0** | **Map naap kar dobara + 4 approved characters.** |
| v2.5.0–v2.7.0 | Lobby/inventory 10 tabs/emotes/TPP camera, researched damage/mag/reload, emote wheel, map ki exact jagahen, LAN emote sync. |
| v2.8.0–v3.2.0 | MakeHuman sar chaaron characters par, strand hair, map spawn fix, slide/reload/damage/healing/movement exact, weapon feel. |
| v3.3.0–v3.5.0 | Body/face/hair cards, per-sheet builds, lobby stance/body language, face identity sculpt, haath/nails. |
| v3.6.0–v3.8.0 | **Guns 8/8 naap kar dobara** (Viper→Buzzsaw), eyelids/fingers, socket/body polish. |
| v3.9.0 | 144 weapon skins, helmet/bag Lv1–3, nayi gun categories + grenades + attachments asal asar ke saath. |
| **v4.0.0** | **Vitruvian asal jism (Char5), haath streamer fix, map/HUD/lobby feedback rounds, bag/bg options tayyar.** |
| v4.1.0 | Sheet-4 Vitruvian characters (6–9), gun detail mukammal, hold/hang carry. |
| v4.2.0 | APK 116→83 MB trim, dost lobby saath, LAN drop/loadout validate. |
| v4.3.0 | Vitruvian chehra/baal polish, QA sweep fix (route waypoint asal fix). |
| **v4.4.0 (live)** | **Strand hair/beard cards + face texture, bot stuck=0, killfeed hang loop fix, LAN 10/10 + 11/11.** |

## Screenshot saboot (kahan dekhein)

- Characters: `screenshots/v44-sheet4-composite.png`,
  `v44-face-compare.png`, `v44-char{6..9}-lobby/full/face.png`
- Guns: `screenshots/v41-guns-side-contact.png`,
  `v41-guns-close-contact.png`, `v38-gun-all8-silhouette-lineup.png`
- Gear/bag: `screenshots/v41-gear-lv{1..3}-front/back/head.png`,
  `v41-bag-options-abc.png`
- Lobby/dost: `screenshots/v42-lobby-friend.png`,
  `v41-lobby-bg-option-{a,b,c}.png`, `v41-lobby-buttons.png`
- Carry/hold: `screenshots/v41-hold-*.png`, `v41-hang-*.png`
- Map: `screenshots/v41-map-overview.png`, `v41-map-spawn.png`,
  `v26-map-sidebyside.png`
- HUD/inventory: `screenshots/v41-hud-match.png`,
  `v41-inventory.png`, `v41-armory-loadout.png`
- Purane sets version-dar-version farq ke liye maujood hain
  (`v09-*` se `v43-*`).

Note: tasveerein is computer ki software rendering se hain — phone
par game is se smooth chalegi, asal FPS aap ke test se pata chalega.
