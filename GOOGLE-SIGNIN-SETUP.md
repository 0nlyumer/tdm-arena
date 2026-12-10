# Google Sign-In Setup — TDM Arena (Omer ke liye steps)

Game mein account system ready hai (`project/scripts/account.gd`): guest
profile khud ban jata hai, game guest mode mein poori chalti hai. Google
Sign-In chalu karne ke liye sirf neeche wale steps chahiye. **Koi paisa
nahi lagta, koi secret game mein nahi dalna** — sirf ek Client ID paste
karni hai (ye public hoti hai, secret nahi hoti).

## Pehle ye values note kar lein

| Cheez | Value |
|---|---|
| Package name | `com.tdmarena.game` |
| SHA-1 fingerprint (debug keystore) | `71:7E:B4:73:56:B4:82:0F:3E:23:1E:B8:DE:19:20:EA:32:75:03:00` |
| SHA-256 fingerprint | `F2:73:26:C4:4F:6C:1C:A9:23:CB:CC:3E:06:EF:2D:BB:5E:C4:0A:D1:5C:1E:41:61:EC:1C:69:94:F1:3C:FA:D2` |

> Note: ye SHA-1 abhi wali **debug key** (`tools/debug.keystore`) ki hai,
> jis se APK sign ho raha hai. Jab release key banegi to Google Console
> mein ek **doosra Android client** us release SHA-1 ke saath add karna
> hoga (purana wala delete na karein, testing ke liye kaam aayega).
> Play Store par jaayein to Play App Signing ki SHA-1 bhi add hogi.

## Step 1 — Google Cloud project banayein

1. Browser mein kholein: https://console.cloud.google.com
2. Apne Google account se sign in karein.
3. Upar project wale dropdown par click → **New Project**.
4. Project name: `TDM Arena` → **Create**. Phir wohi project select karein.

## Step 2 — OAuth consent screen (login par jo screen dikhti hai)

1. Left menu: **APIs & Services → OAuth consent screen**
   (naye console mein ye **Google Auth Platform → Branding** ke naam se bhi milta hai).
2. User type: **External** → **Create**.
3. App name: `TDM Arena`, User support email: apni email,
   Developer contact email: apni email → **Save and Continue**.
4. Scopes wale page par kuch add na karein (default `openid`, `email`,
   `profile` game khud maangta hai) → **Save and Continue**.
5. **Test users** page par **Add Users** → apni aur test karne walon ki
   Gmail IDs add karein. ⚠️ Jab tak app "Testing" mode mein hai, **sirf
   ye test users hi sign in kar sakenge** — baaki sab ko error milega.
   Ye normal hai; public launch par **Publish app** karna hoga.
6. **Save and Continue** → **Back to Dashboard**.

## Step 3 — Android OAuth client banayein

1. Left menu: **APIs & Services → Credentials**
   (ya **Google Auth Platform → Clients**).
2. **+ Create Credentials → OAuth client ID**.
3. Application type: **Android**.
4. Name: `TDM Arena Android`.
5. Package name: `com.tdmarena.game` (bilkul yehi, koi space nahi).
6. SHA-1 certificate fingerprint: upar table wali SHA-1 paste karein:
   `71:7E:B4:73:56:B4:82:0F:3E:23:1E:B8:DE:19:20:EA:32:75:03:00`
7. **Create**. Ek popup mein **Client ID** milegi, kuch is tarah ki:
   `123456789012-abcdefg....apps.googleusercontent.com`
   Isay copy kar lein. (Client secret Android client ka hota hi nahi —
   game mein secret dalna bhi nahi hai.)

## Step 4 — Client ID game mein paste karein

File kholein: `project/scripts/account.gd`, sab se upar ye line hai:

```gdscript
const GOOGLE_ANDROID_CLIENT_ID := ""  # <-- Omer: yahan client ID paste karein
```

Quotes ke andar apni Client ID paste kar dein, masalan:

```gdscript
const GOOGLE_ANDROID_CLIENT_ID := "123456789012-abcdefg.apps.googleusercontent.com"
```

Bas. Jab tak ye khaali hai, Google button guest mode par hi rakhega
(koi crash nahi hoga).

## Step 5 — Android deep link (developer step, Muse karega)

Sign-in ke baad Google browser se game mein wapas aata hai ek khaas link
(custom scheme) se: `com.googleusercontent.apps.<client-id>:/oauth2redirect`.
Is ke liye Android build mein do cheezein chahiye, jo abhi baaki hain:

1. **Android build template** install karke `AndroidManifest.xml` mein
   intent-filter add karna (snippet `account.gd` ke header mein likha hai;
   scheme mein Client ID ka pehla hissa aayega).
2. Ek chhota sa **Android plugin** jo wapas aane wala link game ko
   `Account.handle_redirect_url(url)` se de de.

Ye dono Muse ka kaam hai — Client ID milte hi ye step ho jayega, phir
phone par asal sign-in test hoga. Tab tak PC/editor par mock (nakli)
sign-in se UI flow test ho sakta hai.

## Step 6 — Test karein

1. Naya APK bana kar phone par install karein (purani debug key se hi
   sign ho — SHA-1 match hona lazmi hai).
2. Game mein Google Sign-In dabayein → browser khulega → test user wali
   Gmail se sign in karein → game mein wapas aa kar naam/photo dikhna chahiye.
3. Agar `Error 403: access_denied` aaye to matlab wo Gmail test users
   mein add nahi hai (Step 2.5 dobara check karein).
4. Agar `redirect_uri_mismatch` ya app wapas na aaye to Step 5 wala
   deep-link kaam baaki hai.

## Play Games Services — doosra option (mukhtasir)

Google ka **Play Games Services (PGS)** games ke liye bana hai: player ID,
achievements, leaderboards khud milte hain aur sign-in aksar khamoshi se
(automatic) ho jata hai. Lekin is ke liye Play Console developer account
($25 ek dafa), PGS setup aur Godot ka Android plugin chahiye. Abhi ke
liye upar wala saada Google Sign-In sahi hai; Play Store launch ke waqt
PGS par shift karna behtar hoga kyunke wahan player identity aur
leaderboards ready-made milte hain.
