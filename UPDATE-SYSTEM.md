# TDM Arena — In-Game Update System (child N, 12 Dec 2026)

Omer ki hidayat: update game ke andar download ho, PUBG jaisa download bar,
download ke baad reinstall NA pare — restart popup aaye, restart par updated
game play ho. **Pehli dafa ye system wala APK install hoga; us ke baad har
content update baghair install ke hoga.**

## Flow

```
Game launch
  └─ ContentBoot (1st autoload): user://updates/active.json hai?
       ├─ haan + sha256 match + isi APK ke liye tha → pack mount
       │    (load_resource_pack replace=true) → updated content play
       └─ nahi/mismatch → APK-baked content play (kabhi brick nahi)
  └─ Updater: version.json fetch (raw.githubusercontent, 15s timeout)
       ├─ requiresApkUpdate=true + naya versionCode → APK flow (neeche)
       ├─ contentVersion > maujooda + url/size/sha/minApk theek
       │    → "UPDATE AVAILABLE" popup (size + notes, Download / Later)
       │    → PUBG-style bar: % + MB/MB + speed + ETA, Cancel
       │      (cancel = partial rakha, Retry wahi se resume — HTTP Range)
       │    → SHA-256 verify (mismatch = file discard, purana content safe)
       │    → user://updates/content_vN.pck + active.json (atomic switch)
       │    → "UPDATE READY — Restart Now / Later" popup
       │    → Restart Now: process restart, ContentBoot pack mount karta hai
       └─ warna → khamoshi, game normal
```

## Files

| File | Kaam |
|---|---|
| `project/scripts/content_boot.gd` | Pehla autoload; saved pack verify + mount |
| `project/scripts/updater.gd` | Manifest check, popups, download bar, resume, verify, restart |
| `project/scripts/update_config.gd` | Baked version constants (**release par sirf yahan bump**), caps, sha helpers |
| `project/update_marker.txt` | QA marker (base vs updated content pehchan) |
| `version.json` | Manifest (neeche fields) |
| `project/tools_src/make_content_release.py` | Coordinator: sha/size + version.json fields + gh commands |
| `project/scripts/dev_update.gd` + `scenes/dev_update.tscn` | QA harness (export se excluded) |

## version.json fields

Purane fields (`versionCode`, `versionName`, `apkUrl`, `notes`) waise hi.
Naye:

```json
"requiresApkUpdate": false,
"contentVersion": 1,
"contentPckUrl": "https://github.com/0nlyumer/tdm-arena/releases/download/content-v1/content_v1.pck",
"contentSize": 12345678,
"contentSha256": "<64-hex>",
"contentNotes": "kya naya hai",
"minApkVersionCode": 56,
"contentMandatory": false
```

- `contentVersion` har content release par +1. APK ke andar baked = 0.
- `minApkVersionCode`: is se purane APK par pack offer nahi hoga (pehle APK
  update karwana hai to `requiresApkUpdate` wala rasta).
- `contentMandatory: true` → Later button gayab.
- APK flow ke liye optional `apkSize` / `apkSha256` (sha ho to verify hota hai).

## Content PCK banana (coordinator)

```bash
cd ~/workspace/game-tdm
# 1. Poora project resource pack export (dev scenes preset exclude mein hain):
tools/godot --headless --path project --export-pack "ContentPack" builds/content_v1.pck
# 2. version.json fields + release commands:
python3 project/tools_src/make_content_release.py builds/content_v1.pck 1 "notes yahan" --write
# 3. GitHub release asset upload (script exact command print karta hai)
# 4. version.json commit+push SAB SE AAKHIR mein — push hote hi phones par
#    update offer ho jayega.
```

**Pack mein kabhi ye na hon:** `scripts/updater.gd`, `scripts/content_boot.gd`,
`scripts/update_config.gd` — boot/updater hamesha APK-baked rahe taake kharab
pack update rasta hi band na kar de. **v5.7.0 se alag `ContentPack` export
preset hai** jis ke exclude_filter mein ye teenon + `assets/sky_hdri/*` +
`assets/pbr2k/*` + dev harness (`scenes/dev_*`, `scripts/dev_*`, `tests/*`)
shamil hain. APK wala `Android` preset updater trio ko SHAMIL rakhta hai
(sirf sky_hdri/pbr2k/dev exclude) — pack hamesha `ContentPack` preset se
banao, `Android` preset se kabhi nahi.

## APK update kab lazmi hai (fallback)

Engine version change, Android plugin/native code, permissions, manifest,
icon/package changes — ye PCK se nahi ho sakte. Tab: naya APK release karo,
`versionCode`/`versionName`/`apkUrl` bump, `"requiresApkUpdate": true`.
Game ke andar wahi download bar APK download karega, phir Android installer
khulega (ek dafa install). Us ke baad content updates phir baghair install.
Note: `REQUEST_INSTALL_PACKAGES` + FileProvider ke baghair installer intent
har device par reliable nahi — purani hidayat PROGRESS.md mein hai.

## Security / safety

- Download sirf `https://github.com/0nlyumer/tdm-arena/releases/` se, HTTPS.
- Content pack baghair valid SHA-256 manifest ke refuse; mismatch par file
  discard, active pack kabhi touch nahi hota.
- Size caps: content 300 MB, APK 500 MB. Manifest size exact match lazmi.
- Interrupt/cancel safe: `.part` file alag, `active.json` sirf verified
  download ke baad atomic rename se badalta hai. Boot par sha dobara verify.
- Pack sirf usi APK versionCode ke liye mount hota hai jis par download hua
  tha; APK upgrade ke baad purana pack ignore (naya pack offer hoga).
- Resume: Range request; server range ignore kare (200) to file shuru se;
  galat merge sha par pakra jata hai aur partial discard ho jata hai.

## Honest limits

- **Delta update (child AC, 12 Dec):** Godot 4.3 mein `--export-patch`
  nahi hai (4.4+ mein aaya), is liye delta khud banaya jata hai:
  `project/tools_src/make_delta_pack.py <base_full.pck> <new_full.pck>
  <content_vN_delta.pck>` sirf changed+added entries wala chhota PCK
  banata hai (v1->v2 measured: 20,450,112 B vs full 101,088,160 B,
  -80%). Manifest mein full fields ke saath `contentDeltaFrom` +
  `contentDeltaUrl/Size/Sha256` do (`make_content_release.py --delta
  <base_version> <delta.pck>`); sirf wohi device delta legi jis ka
  effective content version bilkul `contentDeltaFrom` ho — baaki sab
  ko full pack hi milega, purane APK delta fields ignore karte hain.
  `active.json` mein ordered `packs` chain banti hai (base + delta),
  `content_boot` poori chain verify karke tartib se mount karta hai.
  **Hadd:** overlay deletion express nahi kar sakta — removed paths
  purane pack mein orphan reh jate hain (tool list karta hai;
  `--strict` script/scene/import removal par refuse karta hai).
  Delta sirf naye APK (jis mein ye updater/boot code baked ho) par
  kaam karega; us se pehle manifest mein delta fields mat dalo
  (purana updater unhein ignore karke full hi lega — safe, lekin
  faida nahi).
- **Restart Android par:** `OS.set_restart_on_exit` desktop par proven hai;
  Android par agar process restart na ho to game band ho jayega aur dobara
  kholne par update laga hua milega (popup mein ye likha bhi hai). Phone par
  pehli asal release mein ye confirm karna hai.
- Pack usi Godot engine version (4.3) ke liye banta hai jis ka APK hai;
  engine badalna = APK update.
- Download game khula rakhne par hota hai (background download service nahi).
