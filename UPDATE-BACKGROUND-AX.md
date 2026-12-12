# TDM Arena — Background Download + Auto-Resume + Auto-Restart (child AX, 12 Dec 2026)

Omer feedback point 13: (a) download background mein ho, game kheltay hue
screen block na ho, chhota indicator nazar aaye, tap par bara bar khulay;
(b) download rukay to auto-resume ho, Retry na dabana pare, app dobara
khulne par adhoora download khud resume ho; (c) complete honay par
5–10s countdown popup, phir app khud close + khud launch ho.

**Sab se pehle wazeh baat: ye code APK-baked hai.** `updater.gd` /
`content_boot.gd` / `update_config.gd` content pack se excluded hain
(by design, taake kharab pack update rasta band na kar sakay), is liye
ye feature content pack se nahi ja sakta. **Release child ko APK
v5.10.0 (code 60) banana hoga aur Omer ko ek dafa install karna hoga.**
Us install ke baad har content update background download + auto-resume
+ countdown restart ke saath hoga, baghair reinstall. Live v5.9.0
(code 59) + Content v6 par ye feature nahi hai.

## Naya flow

```
Game launch
  ├─ pending.json hai? (pehle consent diya hua adhoora download)
  │    → koi popup nahi, pill indicator, .part se Range resume khud
  └─ warna version.json check → "UPDATE AVAILABLE" popup (Download/Later)
       └─ Download tap
            ├─ pending.json save (consent record, atomic)
            ├─ screen AZAD: chhota pill top-centre (compass ke neeche)
            │    "UPDATE 42.3% • 1.2 MB/s" + patli bar; game khelte raho
            │    pill tap → bara card (bara %, MB, speed, ETA)
            │    Play → wapas pill/background; Cancel → ruk jata hai
            ├─ network drop / stall / server band
            │    → pill "reconnecting Ns…" exponential backoff
            │      2s→4s→8s→…→60s cap, khud retry, .part se resume
            ├─ app kill / phone restart
            │    → agla launch pending.json se khud resume (koi tap nahi)
            └─ complete → SHA-256 verify → active.json atomic switch
                 ├─ lobby mein: 8s countdown popup (bara number,
                 │    Restart Now / Later) → khud restart
                 └─ match mein: pill "UPDATE READY • match ke baad
                      restart" — countdown match ke beech NAHI aata;
                      match khatam/lobby par countdown khud shuru.
                      Pill tap → Restart Now / After Match.
                      Later dabao to pill reh jata hai; match khel kar
                      lobby aane par countdown dobara khud aata hai.
```

## Resume mechanism (Range, warna fresh)

- Har attempt `.part` file ke size se `Range: bytes=<size>-` bhejta
  hai; jawab segment file (`.part.seg`) mein aata hai.
  - **206** = server ne Range mana, segment tail hai, `.part` ke
    aakhir mein jud jata hai.
  - **200** = server ne Range ignore kiya, segment poori file hai,
    `.part` us se replace ho jata hai (shuru se, lekin khud).
  - **416** = `.part` poora hai to seedha verify; warna phenk kar
    fresh download khud.
  - Cancel/stall par status code nahi hota, size se andaza lagta hai;
    galat merge final **SHA-256** par pakra jata hai.
- GitHub Releases: `github.com/.../releases/download/...` signed CDN
  URL par redirect karta hai jo Range support karta hai; code pehle se
  isi par bana tha (delta updater) aur 200-fallback + SHA har surat
  mein hifazat karte hain. Is child mein live GitHub par Range test
  nahi hua (desktop harness local server par 206 proven hai) — phone
  par pehli asal release mein confirm hoga. Agar kisi wajah se Range
  na chale to bhi download khud shuru se ho kar complete hoga, sirf
  bytes dobara aayenge; player ko kuch nahi karna parega.
- `.part` pehle hi poora ho (app verify se pehle kill hua) to network
  dobara nahi lagta, seedha SHA verify hota hai.
- SHA mismatch / size hadd se bahar: file phenk kar fresh download
  khud, zyada se zyada 2 dafa. Phir bhi galat ho to ruk jata hai
  (manifest ka SHA hi galat hai, hamesha retry bekaar hai), pending
  saaf, pill "UPDATE FAILED • tap" — tap par card se dobara Download.
- Stall watchdog: 30s tak koi byte na aaye to latki hui request abort
  karke backoff resume (network drop par HTTPRequest kabhi latka
  rehta hai). App background mein jaye to Android process freeze kar
  sakta hai; wapas aane par watchdog/timeout khud resume kar dega.
  **Background service nahi hai** — game band ho to download bhi ruka
  rehta hai, lekin agle launch par khud resume ho jata hai.
- Sirf player ka explicit **Cancel** download rokta hai: pending saaf
  (agle launch par khud resume nahi hoga), `.part` rakha rehta hai
  taake dobara Download wahi se resume kare.

## Countdown + relaunch: asal hadd (imaandari se)

Countdown 8 second ka hai, phir `_do_restart()`:

1. **Desktop (Linux/Windows/macOS):** `OS.set_restart_on_exit(true)`
   + quit — process khud dobara khulta hai. Proven.
2. **Android, Godot 4.3 (maujooda engine): khud relaunch mumkin
   NAHI hai baghair native code ke.**
   - `OS.set_restart_on_exit` Godot 4.3 docs ke mutabiq sirf desktop
     par effective hai, mobile par no-op hai.
   - `JavaClassWrapper` + `AndroidRuntime` (GDScript se Java/Intent/
     AlarmManager access) Godot **4.4** mein aaye; 4.3 mein ye
     singletons hi nahi hain.
   - Gradle build / Android plugin / custom activity is project mein
     nahi hai (`use_gradle_build=false`), aur is child ke scope se
     bahar hai.
   - Is liye 4.3 APK par countdown ke baad **game band ho jayegi**;
     popup mein saaf likha hai "Agar game band ho jaye to dobara
     kholo, update lag chuka hoga." Dobara kholne par `content_boot`
     verified pack mount karega — update zaya kabhi nahi hota,
     sirf ek tap dobara kholna parega. Ye Omer ki demand (c) ka
     woh hissa hai jo 4.3 par pura nahi ho sakta.
3. **Future engine (4.4+):** code pehle se tayyar hai —
   `_try_android_relaunch()` fully guarded dynamic calls se
   `AndroidRuntime.getActivity()` → launch intent →
   `AlarmManager.set(ELAPSED_REALTIME_WAKEUP, +800ms, PendingIntent)`
   schedule karke quit karta hai, app khud dobara khul jati hai.
   **Device par UNTESTED hai** (4.3 par ye code chalta hi nahi);
   engine upgrade wale APK par phone par confirm karna hoga.
   `set()` inexact hai (exact-alarm permission manifest mein nahi),
   relaunch kuch seconds late ho sakta hai.
4. Asli pakka relaunch chahiye to rasta ye hai: Godot 4.4+ par
   upgrade (APK update) **ya** gradle build + chhota Android plugin
   (AlarmManager/PendingIntent) — dono release-level faislay hain,
   is child mein nahi hue.

## Match ke beech restart ka faisla

Default **auto** hai, lekin match zabardasti nahi marta: download
match ke dauran complete ho to sirf pill aata hai, countdown match
khatam honay (match_over) ya lobby par aane par khud shuru hota hai.
Match pehchan: updater parent (main) ka `_match` node aur us ka
`match_over` flag parhta hai — gameplay/HUD files chhui nahi gayin.
Pill tap karke player khud "Restart Now" bhi kar sakta hai, aur
countdown par "Later" bhi; Later ke baad aglay match ke baad
countdown dobara khud aayega. Results screen (match_over) par
countdown aa sakta hai — 8s + Later maujood hai.

## Security (qaaim)

- Download sirf `https://github.com/0nlyumer/tdm-arena/releases/`
  se (test_mode mein sirf `http://127.0.0.1` harness).
- Content pack baghair valid SHA-256 manifest ke refuse; mismatch
  par file discard, active pack kabhi touch nahi hota.
- Size exact match lazmi; caps content 300 MB / APK 500 MB.
- `active.json` sirf verified download ke baad atomic tmp+rename se.
- `pending.json` on-device data hai, andha bharosa nahi: auto-resume
  se pehle wohi saaray checks dobara lagte hain (URL prefix, caps,
  SHA hex, minApk, delta exact-base, APK versionCode match). Stale/
  invalid pending saaf karke normal manifest check chalta hai.
- Delta pack bhi isi flow se background download hota hai; base
  chain gayab ho to switch refuse, purana content chalta rehta hai.

## Files

| File | Tabdeeli |
|---|---|
| `project/scripts/updater.gd` | Pill UI, pending save/resume, auto-retry backoff, stall watchdog, countdown, match-hold, guarded Android relaunch |
| `project/scripts/update_config.gd` | `PENDING_JSON` constant |
| `project/scripts/content_boot.gd` | **Koi tabdeeli nahi** (mount logic waisi hi) |
| `project/scripts/dev_v64ax_update.gd` + `scenes/dev_v64ax_update.tscn` | Naya QA harness (export se excluded, dev_*) |
| `screenshots/v64ax-01..07-*.png` | Harness screenshots |

Note: purana `dev_update.gd` harness (download/progress phases) purane
blocking flow par bana tha — Download ke baad ab pill aata hai, bara
card pill tap par khulta hai, Cancel/Retry button wali jagah Play/
Cancel hai aur restart popup ki jagah countdown hai. Woh phases ab
waisay nahi chalenge; release child unhein naye flow par update kare
ya `dev_v64ax_update` ko hi istemal kare. Is child ne scope ki wajah
se `dev_update.gd` nahi chhua.

## Harness proof (desktop, drip server)

Local Python drip server (4,000,000 B pack, ~700 KB/s, Range support,
pehli connection 1,638,400 B par zabardasti drop) + xvfb Godot
1920×1080, `dev_v64ax_update.tscn`:

- **phase=bg — ALL PASS (fails=0):** offer → Download → pending.json
  save → pill visible + overlay band (screen azad) → game ka PLAY
  button download ke dauran chala (taps=2) → pill tap bara card
  (57.3%, MB/speed/ETA) → Play minimize → server drop par
  `auto-retry #1` khud → `Range: bytes=1638400-` → HTTP 206 resume →
  SHA verify → match mein hold (pill "match ke baad restart") →
  lobby par countdown khud → 5s aur 2s screenshots → countdown khatam
  par restart hook khud fire. Server log mein Range header + 206
  saaf nazar aata hai.
- **phase=resume — ALL PASS (fails=0):** pending.json + `.part`
  (1,600,000/4,000,000 B) pehle se seed karke naya process (app-kill
  sim) → koi offer popup nahi, `auto-resuming pending…` → Range
  `bytes=1600000-` 206 → verify → countdown → restart khud fire.
- Screenshots: `v64ax-01-offer`, `02-pill-background` (36.0% pill,
  game screen azad), `03-bigbar`, `04-ready-match-hold`,
  `05-countdown-5s`, `06-countdown-2s`, `07-autoresume-pill`.
- Restart asal process par harness mein hook se roka gaya (taake
  test process zinda rahe); desktop `set_restart_on_exit` path code
  mein waisa hi hai jaisa pehle proven tha.

## Gaps / release child ke liye

1. **APK v5.10.0 code 60 lazmi** (updater APK-baked hai) + ek install.
   `update_config.gd` ke baked constants release par bump karna
   release child ka kaam hai — is child ne nahi chhue.
2. Android par countdown ke baad game band hogi, khud nahi khulay gi
   (Godot 4.3 hadd, oopar tafseel). Phone par confirm karna hai ke
   band honay ke baad dobara kholne par naya content aata hai.
3. Live GitHub Range resume phone par pehli asal release mein confirm
   karna hai (harness local 206 proven hai).
4. `dev_update.gd` purane phases naye flow par update karne hain.
5. `contentMandatory: true` par bhi download background mein jata
   hai (Later button offer par nahi hota, lekin khel sakte ho) —
   mandatory ka matlab ab "download lazmi shuru", screen-block nahi.
6. Pill top-centre compass ke neeche hai (y=52); asal match HUD par
   phone par dekhna hai ke kisi element se takrata to nahi.
