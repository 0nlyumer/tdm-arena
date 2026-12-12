# TDM Arena — Report (12 December 2026, v5.7.0 live)

## v5.7.0 update (12 Dec, dopahar)

**v5.7.0 live hai** (versionCode 57, APK 110,037,195 bytes,
SHA-256 `6660c75746f33e5d969e22d92fbce0c98ace738cdb7fdd61d6f38486e0411b1a`):
https://github.com/0nlyumer/tdm-arena/releases/download/v5.7.0/TDM-Arena.apk

- **Update system pehle:** game ke andar PUBG jaisa download bar,
  restart popup, baghair reinstall updated content. **Is dafa APK
  install lazmi hai** (pehla content-system APK); is ke baad har
  content update baghair install ke hoga.
- Map reference photo jaisi exact placement (containers 10,
  warehouse 19x11, pergola/logs/slides), gun hold/size + P- naam
  (P-47, P-416), sniper kandha / LMG stick grips, red-shirt AKM
  posture, char5 COPPER outfit + hands/chest/hair/feet fix, lobby
  stance, perf + textures APK bug fix (textures pehle APK se
  gayab thay, ab andar hain — is liye APK bara hua).
- **Honest gaps:** sheet4 characters 92–93.5% — 100% gate abhi
  nahi; lobby background selection aap ke faislay par pending
  (3 options screenshots tayyar, game mein integrated nahi);
  AKMN/Kamden/Valery/Ellah account download pending; bag confirm
  pending; **phone retest lazmi** (touch/gyro/FPS + pehla
  in-game update restart Android par).
- Verify: import clean, QA UI 34/34, touch 64/64, collision
  33/33, route 111/111, sim FINAL 1-3 stuck 0.

Neeche purani v5.5 report tafseel ke liye hai.


Omer, assalam-o-alaikum. Seedhi baat pehle: **v5.5.0 live hai**
(versionCode 55). Pichhli report (v4.4.0) ke baad characters
81–86% se barh kar **91–92.5%** tak aaye hain, aur dost ke saath
LAN ab sirf movement nahi — stance, aim, reload, ammo, fire-rate,
weapon-raise aur shot-origin tak host ke paas check hota hai.
**Lekin saaf baat: characters abhi bhi sheet ke 100% nahi hain —
91–92.5% hamara apna naap hai, 100% wala gate abhi pura nahi
hua.** Sab se zaroori cheez ab bhi **aap ka phone retest** hai
(neeche checklist), aur kuch faislay aap ke confirm ke muntazir
hain (lobby, bag, background, gun carry — neeche list).

## Links

- GitHub repo: https://github.com/0nlyumer/tdm-arena
- Maujooda APK (v5.5.0):
  https://github.com/0nlyumer/tdm-arena/releases/download/v5.5.0/TDM-Arena.apk
- Local APK: `builds/TDM-Arena.apk` — 85,987,400 bytes (takreeban
  82 MB), SHA-256
  `2a9d9e4ecb666058f8051be81fa5bab1694187e5f847c7725d828a464375cc87`,
  package `com.tdmarena.game`, arm64-v8a, signed (debug key —
  updates ke liye yehi key barqarar hai).
- Game khulne par khud `version.json` check karta hai; naya version
  ho to Update/Later popup aata hai.

Game bilkul original hai: PUBG ke assets, naam, sounds ya copy ki
hui geometry istemal nahi hui. Map aur characters aap ki di hui
reference tasveeron se **naap kar** banaye gaye hain (size, jagah,
faasle wohi; models/textures apne ya CC0, credits game ke CREDITS
screen par).

## Characters — 91–92.5%, gate abhi nahi

Sheet wale 4 characters (CLASSIC V, HOODIE V daarhi wala,
JACKET V female cap + ponytail, CHECK V) asal-insaani jism
(Vitruvian CC0) par hain, kul 9 characters lobby mein. v4.5 se
v5.5 tak har round mein chehra/baal/aankh par kaam hua:

- Crown/mustache/daarhi ka jod, maathe ki hairline, fringe ke
  band aur daant (teeth), temple patch — baal ab slab nahi lagta.
- Har character ki apni painted face identity (1024 texture),
  brows, stubble, tan band khatam, pehchan ka farq zyada wazeh.
- Aankhein: iris/cornea domed, lid wrap, sclera veins, pupil
  black disc, single catchlight, orange crescent wala bug fix.
- Hair shell 1024 + mipmaps, strand cards bareek, fringe har
  character ki alag silhouette.

**Honest naap 91–92.5% sheet match — 100% wala gate abhi pura
nahi.** Farq ab bhi nazar aata hai: chehra photoreal nahi, baal
aur daarhi asal strand nahi (cards/shell hain), ungliyan pose
mein kabhi shard jaisi. Sheet jaisi pehchan ke liye ya to bohat
zyada haath ka sculpt kaam lagega ya paid model/artist. Aap ki
aankh asal faisla hai — phone par lobby mein ghuma kar dekhein.
Saboot: `screenshots/v55-sheet4-composite.png`,
`v55-eye-zoom.png`, `v55-char{6..9}-face/lobby/full.png`
(har version ke set `v45-*` se `v55-*` tak maujood hain, farq
khud dekh sakte hain).

## LAN — dost ke saath sync ab mukammal (v5.0–v5.5)

Pehle LAN par sirf position/movement/score sync hota tha. Ab
mehmaan (guest) ki har harkat host check karke sab screens par
bhejta hai — cheat guest kuch bhi dawa kare, host apne hisaab
se manzoor ya reject karta hai:

- **Stance/slide (v5.0):** crouch/prone/slide sab screens par
  asal shakl + asal capsule (hitbox) ke saath. Nakli slide
  (khare khare low capsule) host pakar kar band kar deta hai.
  Saboot: `screenshots/v50-remote-stance-lineup.png`.
- **Aim/peek (v5.1):** ADS aur peek (jhaankna) sync; scope ki
  chamak (glint) asal ADS par aati hai, nakli 4x/8x ka dawa
  nahi chal sakta. Saboot: `v51-remote-ads-peek-lineup.png`.
- **Reload (v5.2):** reload sab ko dikhta hai, waqt host khud
  ginata hai (guest apna reload chhota nahi kar sakta), reload
  ke darmiyan ADS reject. Saboot: `v52-remote-reload-lineup.png`.
- **Ammo (v5.3):** host har goli ginata hai — khaali mag par
  goli, reload ke darmiyan goli, ghalat ammo ka dawa, sab
  reject aur mag wapas theek karke guest ko bhej diya jata hai.
  Goli chalate hi spawn protection khatam.
- **Fire-rate (v5.4):** har gun ki asal RPM host par laagu —
  poora mag aik lamhe mein khaali karne wala cheat reject,
  lekin asal trigger ka network jhatka (250 ms tak) qabool.
- **Weapon-raise + shot-origin (v5.5):** do guns badal badal
  kar dono ki RPM aik saath nahi mil sakti — har switch par
  raise ka waqt laagu. Goli ka origin puppet se 5 metre se
  zyada door ho to reject (map ke doosre kone se goli wala
  cheat band).

Har round ke test (host + client, dono taraf): stance 23/23 +
27/27, aim 30/30 + 26/26, reload 34/34 + 29/29, ammo 34/34 +
31/31, fire-rate 21/21 + 16/16, raise/origin 18/18 + 11/11.
Tafseel: `LAN-STANCE-V50-CHILD-B.md` se
`LAN-RAISE-ORIGIN-V55-CHILD-B.md` tak.

## Baqi kaam jo is darmiyan hua (v4.5–v4.9)

- **Hang/OOM audit (v4.5):** memory khane wale raaste band —
  lambay sim mein memory flat 345 MB. Killfeed wala infinite
  loop pehle hi fix tha.
- **Polish (v4.6–v4.7):** nameplate chhota, shirt layering,
  containers par alag alag markings (16/16 unique), armory
  scope row, bag panel andar.
- **Gameplay feel (v4.8):** accel/brake aur bot parity, ADS
  blend/spread/speed, bloom recovery, hit feedback, respawn
  numeric countdown.
- **Stance capsule glide (v4.9):** hitbox aur aankh aik saath
  harkat karte hain (prone-dodge se hitbox pehle nahi sikurta),
  headroom safe — neeche cover mein khara nahi ho sakta.
- **Guns/gear (pehle se barqarar):** 8 asal guns naap kar bani
  + Hornet SMG, Ridge, Kite DMR, Pump shotgun, Pistol, Crossbow,
  Pan/Machete/Crowbar/Sickle melee, grenades
  frag/smoke/stun/molotov. 9 finishes × 16 weapons = 144 skins.
  Helmet/Backpack Lv1/2/3, vest 30/40/55 protection, attachments
  asal asar ke saath (recoil, ADS, reload, capacity,
  suppressor −9dB).
- **Map/lobby/HUD:** containers asal hardware ke saath, spawn
  chhota + 3 exits, warehouse 17.3×17.3 m naapa hua, lobby mein
  dost saath khara (asal shakl/loadout/skin), idle mein zinda
  harkatein, compass ke upar counter, octagon glass buttons.

## QA sweep (aaj, v5.5 ke baad)

- UI audit 34/34, touch 64/64, route 105/105, weapon feel
  46/46, slide/reload/damage 105/105 — sab pass, script error 0.
- Collision 32/33 par aik asal bug mila: tez crouch→stand
  neeche cover mein sar ceiling ke paar ja sakta tha (capsule
  glide ke darmiyan headroom check reh jata tha). Fix karke
  dobara chalaya — **collision 33/33**, slide suite phir
  105/105. Ye fix abhi release nahi hua, agle version mein
  jayega.
- LAN spot check (WebSocket, host + client): raise/origin
  18/18 + 11/11, stance 23/23 + 27/27 — sab pass. Bot sim
  target 3: FINAL 3-1, exit saaf (`logs/v56-qa-sim.log`).

## Aap ke confirm ke muntazir faislay

Ye cheezein bana kar tasveerein tayyar hain, lekin **final lock
nahi** — aap jo select/confirm karein ge wohi pakka hoga:

1. **Lobby placement:** character/dost ki jagah aur size lobby
   mein theek hai? Tasveer: `screenshots/v42-lobby-friend.png`,
   `v42-lobby-friends2.png`. Qareeb/door, left/right — jo kahein.
2. **Bag design A/B/C:** A — Gol Thaila, B — Assault Curve,
   C — Hard Shell. Tasveer: `screenshots/v41-bag-options-abc.png`
   (pehne hue: `v41-bag-option-a-worn.png` … `c-worn.png`).
   Bas "A/B/C" bata dein.
3. **Lobby background A/B/C:** `screenshots/v41-lobby-bg-option-a.png`,
   `v41-lobby-bg-option-b.png`, `v41-lobby-bg-option-c.png`.
   Kaun sa background rakhein?
4. **Gun carry:** lobby/match mein gun pakarne aur peeth par
   latkane ka andaaz — heavy gun do haath, pistol ek haath,
   peeth par diagonal, pistol belt par jhoolta hua.
   Tasveerein: `screenshots/v41-hold-buzzsaw-twohand.png`,
   `v41-hold-pistol-singlehand.png`, `v41-hang-primary-back.png`,
   `v41-hang-pistol-belt-back.png`. Theek hai ya badlein?

## Omer, aap ka phone retest (sab se zaroori)

v5.5.0 install karke ye check karein — har point par bas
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
   chehra/baal/daarhi sheet ke kitna qareeb hai (hamara naap
   91–92.5% hai), sab se zyada kya kharab lagta hai?
6. **Guns/gear:** armory mein skins, helmet/bag pehna kar dekhein;
   attachments laga kar recoil/ADS ka farq mehsoos karein.
7. **LAN (doosra phone ho to):** ek host, doosra join — lobby mein
   dost saath dikhta hai? Crouch/prone/slide, ADS/peek, reload
   doosri screen par waisay hi dikhte hain? (Ye ENet ka asal
   test hoga, yahan WebSocket test hua hai.)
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

1. **Characters 100% nahi — 91–92.5% naapa gaya hai.** Chehra
   photoreal nahi, baal/daarhi cards aur shell hain asal strand
   nahi, ungliyan pose mein kabhi shard jaisi. 100% ka dawa
   nahi — gate pura nahi hua.
2. **Phone FPS ab bhi untested hai** — yahan software rendering
   hai. APK takreeban 82 MB, LOD system, FPS watchdog tier khud
   girata hai — lekin pakka jawab aap ke retest (upar point 4)
   se milega.
3. **Hang ke raaste band kiye hain, lekin asal saboot phone par
   poora match hai** — yahan sim mein stuck=0 aur memory flat
   verify hai, phone ki memory/heat alag cheez hai.
4. **Map ke naap reference se andaze hain** — asal metre kahin
   publish nahi. Aap ka playtest asal check hai.
5. **ENet phone par untested** — LAN yahan WebSocket par poora
   sync test hua (upar ke saare numbers); phone default ENet
   hai. WebSocket fallback hai.
6. **Online aur Google sign-in chalu nahi** — dono aap ke upar
   wale 2 kaamon par ruke hain; code/UI tayyar hai.
7. **Renderer GL Compatibility hai** (har Android phone par
   chalne ke liye) — SSAO/SSR/volumetric fog jaise Unreal
   effects nahi. Yehi PUBG visuals se sab se bara farq hai.
8. Chhoti cheezein: prone mein left haath fore-grip se kuch door
   rehta hai (pose ki had), inventory kapra rang badalta hai
   design nahi, pause se bots nahi rukte (online style),
   friendly fire bilkul nahi (design faisla — confirm kar
   dein), APK debug key se signed hai (Play Store ke liye
   release key + $25 account lagega), updater ka installer
   Android 10+ par phone test se pakka hoga. LAN par aimbot
   jaisi direction cheat scope se bahar hai (dost ke saath
   khelne ke liye hai).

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
| v4.4.0 | Strand hair/beard cards + face texture, bot stuck=0, killfeed hang loop fix. Characters 81–86%. |
| v4.5.0–v4.9.0 | Hang/OOM audit, polish, gameplay feel, stance capsule glide. Characters 81→88%. |
| v5.0.0–v5.1.0 | Painted face identity, head/eye geometry; **LAN stance + ADS/peek sync**. Characters 86→90%. |
| v5.2.0–v5.3.0 | Aankh/baal bareek; **LAN reload sync + host ammo ginati**. Characters 88→91%. |
| v5.4.0 | Orange crescent fix, crown flow; **LAN fire-rate token bucket**. Characters 90–92%. |
| **v5.5.0 (live)** | **Fringe teeth/temple/eye arc; LAN weapon-raise + shot-origin check. Characters 91–92.5%, gate abhi nahi.** |

## Screenshot saboot (kahan dekhein)

- Characters (taaza): `screenshots/v55-sheet4-composite.png`,
  `v55-eye-zoom.png`, `v55-char{6..9}-lobby/full/face.png`
  (purane set `v45-*` … `v54-*` farq ke liye)
- LAN sync: `screenshots/v50-remote-stance-lineup.png`,
  `v51-remote-ads-peek-lineup.png`,
  `v52-remote-reload-lineup.png`
- Guns: `screenshots/v41-guns-side-contact.png`,
  `v41-guns-close-contact.png`, `v38-gun-all8-silhouette-lineup.png`
- Gear/bag: `screenshots/v41-gear-lv{1..3}-front/back/head.png`,
  `v41-bag-options-abc.png`, `v46-hud-bag.png`
- Lobby/dost: `screenshots/v42-lobby-friend.png`,
  `v41-lobby-bg-option-{a,b,c}.png`, `v46-lobby.png`,
  `v47-lobby.png`
- Carry/hold: `screenshots/v41-hold-*.png`, `v41-hang-*.png`
- Map: `screenshots/v47-map-containers.png`, `v46-map-overview.png`,
  `v46-map-spawn.png`, `v26-map-sidebyside.png`
- HUD/inventory: `screenshots/v46-hud-match.png`,
  `v47-hud-match.png`, `v46-inventory.png`, `v47-armory.png`
- Purane sets version-dar-version farq ke liye maujood hain
  (`v09-*` se `v54-*`).

Note: tasveerein is computer ki software rendering se hain — phone
par game is se smooth chalegi, asal FPS aap ke test se pata chalega.
