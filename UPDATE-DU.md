# TDM Arena — Update System Root Cause + Fix (child DU, 13 Dec 2026)

Omer phone feedback: update downloads, then stuck on implementation,
game does not restart itself, manual close/reopen shows no difference.
**No commit/release/version bump in this round** (coordinator ships
after DS/DT). Next release MUST be APK + content (see below).

## Root cause (evidence)

### 1. Download could never finish on a normal link — `HTTPRequest.timeout = 30.0`
`updater.gd` set `_dl.timeout = 30.0`. Godot docs: `timeout` is the
**total** request duration; for file downloads it must be `0.0`
(https://docs.godotengine.org/en/4.4/classes/class_httprequest.html).
Live manifest: baked content v7 device gets the **full** v14 pack
149,703,296 B (delta only from v13) — finishing inside 30 s needs
>5 MB/s sustained. Delta-from-12 (v13) was 97.8 MB (>3.3 MB/s).
Slower link = `RESULT_TIMEOUT` every attempt → reconnecting pill
loop → "stuck on implementation", reopen auto-resumes into the same
loop, no difference. Small deltas (3 MB, v8–v12) hid the bug.
**Fix:** `_dl.timeout = 0.0`; the 30 s stall watchdog (no bytes)
owns dead-link detection. Proven: harness S8, 8 MB at ~200 KB/s
(51 s wall) completes; old code would kill it at 30 s.

### 2. Whole-pack SHA-256 froze the game — verify + every boot
`_verify_and_finish` hashed the pack synchronously on the main
thread; `content_boot` re-hashed the whole chain in `_init` on
**every launch** before first frame. **Fix:** verify on a
WorkerThreadPool thread (pill stays alive); boot skips re-hash when
link size+mtime match the verified record (stamped at install /
first clean boot; any change re-triggers the hash).

### 3. Applied update was invisible + no Android relaunch
No version shown anywhere in the lobby; `update_marker.txt` was
never bumped (real v14 full pack + delta chain v8→v14 mounted in
harness: marker still `BASE CONTENT v0`); countdown on Godot 4.3
Android only closed the game. Char/gun detailing changes are
subtle in the lobby, so even a successful apply looked like
"no difference".
**Fix:** lobby stamp + marker discipline + native plugin (below).
Old AX claim corrected: `JavaClassWrapper` exists in 4.3; only
`AndroidRuntime` (Activity/Context access) is 4.4+. Without a
Context, GDScript alone cannot post notifications or relaunch —
native plugin is the real route on 4.3.

Pack mount itself was sound: `load_resource_pack(path, true)`
replace precedence + delta chain order verified on the real
`content_v14.pck` and the real v8→v14 delta chain (all mount ok).

## What changed

| File | Change |
|---|---|
| `project/scripts/updater.gd` | timeout 0.0; async SHA verify; silent check + cloud icon/badge + %; lobby stamp (mounted version + marker + per-version colour dot); minor hot-apply / major countdown; delta→full auto fallback with short reason; native plugin hooks (notification, relaunch); short UI copy everywhere |
| `project/scripts/content_boot.gd` | bad active.json quarantined to `active.bad.json` + `boot_error.json` (never re-fail every boot, never brick); mount-fail recorded; size+mtime hash skip; clean boot clears boot error |
| `project/scripts/update_config.gd` | `BOOT_ERROR_JSON`, `SEEN_JSON`, `MARKER_PATH`, json/marker helpers, `restart_mode()` |
| `android_plugin/src/com/tdmarena/update/TdmUpdatePlugin.java` | GodotPlugin v2: `showProgress` (system notification, % + MB), `clearNotification`, `requestNotificationPermission`, `restartApp` (ProcessPhoenix relaunch, AlarmManager fallback) |
| `project/tools_src/inject_update_plugin.py` | javac+d8 compile, dex + manifest meta-data/permission injection into exported APK, zipalign, re-sign same debug keystore, apksigner verify. No Gradle needed |
| `project/tools_src/make_content_release.py` | `--restart none\|major`; marker-bump warning |
| `project/scripts/dev_du_update.gd` + `scenes/dev_du_update.tscn` | DU harness (export-excluded dev_*) |
| `project/scripts/dev_v64ax_update.gd` | AX harness updated to silent-cloud flow |
| `screenshots/du-*.png` | harness proof shots (1920×1080) |

Untouched: DS/DT gun/character files, `version.json`, baked
version constants, export presets.

## Omer requirements — how each is met

1. **Self-restart + self-relaunch:** native `TdmUpdate.restartApp()`
   via ProcessPhoenix (bundled in Godot's Android library, `:phoenix`
   activity already in manifest) with AlarmManager fallback.
   Countdown → "Restart karen" / auto at 0 → plugin relaunches →
   boot mounts new pack → stamp shows it. Plugin absent (old APK):
   countdown closes game (previous behaviour, honest limit).
2. **System notification:** plugin posts ongoing notification with
   progress bar + `% • MB/MB`, updated 1×/s, cleared on
   finish/cancel/fail. `POST_NOTIFICATIONS` permission added +
   requested at download start (Android 13+).
3. **No repeated popups:** manifest check is silent; lobby cloud
   icon (top, left of currency) gets a red badge; tap shows offer /
   progress / ready / "Up to date ✓". Mandatory update pops up
   **once per version** only. Later keeps the badge, no re-popup.
4. **Minor = no restart:** manifest `contentRestart: "none"` →
   verified pack mounts in-process, stamp/marker change instantly,
   lobby scene reloads cache-ignore; in match it waits for lobby.
   `"major"` (or field absent) → countdown restart. **Default is
   major on purpose:** a pack can change autoload/script behaviour
   that only a fresh boot loads correctly; old APKs ignore the
   unknown field and always restart (safe). Coordinator marks
   `none` only for asset/scene-data changes (models, textures,
   sounds, lobby data) — not autoload/gameplay-script changes,
   because already-running autoload code keeps running until next
   launch (stamp still proves the pack mounted).

Fallbacks: delta SHA fail ×2 / base chain missing / hot-apply mount
fail / boot verify-or-mount fail → automatic **full pack** download,
short reason on card/pill ("Delta fail — full download",
"Update fail — full download"), never stuck. Boot failure plays
baked/previous content and quarantines the bad record safely.

Stamp: bottom-left, always in lobby (hidden in match):
`■ v5.10.0 • content v14 • CONTENT v14 …` — version from
ContentBoot's actual mount result, marker read fresh from the
mounted pack, dot colour changes per content version.
**Coordinator must bump `project/update_marker.txt` to
`CONTENT v<N> …` before exporting each pack** (release tool warns).

## Proof (desktop harness, drip server, isolated HOME per scenario)

8 scenarios, **119 checks PASS, 0 FAIL** (`dev_du_update`):
S1 baked→full minor hot-apply (stamp v7→v15, marker change, no
restart) · S2 delta exact-base · S3 delta wrong-base → full ·
S4 corrupt delta → full fallback + reason · S5 major countdown →
restart hook, next boot mounts v15 · S6 boot corrupt → quarantine
+ baked + full forced · S7 boot mount-fail → baked + boot_error ·
S8 slow download 51 s completes (timeout root cause).
AX regression harness phase=bg: ALL PASS (background pill, drop →
auto-retry Range 206 resume, match hold, countdown).
Import clean (0 SCRIPT ERROR). Gameplay untouched, no sim run.
Real packs: `content_v14.pck` + delta chain v8→v14 all mount ok.
Native: plugin compiles (javac+d8, dex 4,744 B), injected into a
copy of the live v5.10.0 APK as `classes5.dex`; aapt2 shows
`POST_NOTIFICATIONS` + `org.godotengine.plugin.v2.TdmUpdate`
meta-data; zipalign ok; apksigner v1/v2/v3 true; **same cert**
(SHA-256 f27326c4…) as the live APK, so it installs over it.
Plugin discovery verified in godot-lib 4.3 classes.jar
(`GodotPluginRegistry` scans `org.godotengine.plugin.v2.*`
meta-data) — same mechanism the Gradle build uses.

## Next release MUST be APK + content

Updater trio + plugin are APK-baked; content pack alone cannot
carry any of this. Exact coordinator steps:

1. Bump `project/update_marker.txt` → `CONTENT v<N> …` (the content
   version baked into the new APK; keep marker == baked content).
2. Bump baked constants together: `update_config.gd`
   (version code/name + `BAKED_CONTENT_VERSION`), export preset
   version code/name. Export Android APK as usual.
3. `python3 project/tools_src/inject_update_plugin.py builds/TDM-Arena.apk`
   — then verify size/sha, aapt2 version, apksigner.
4. Export ContentPack full + delta as usual;
   `make_content_release.py … --restart none|major` (choose per
   change type above; when unsure, major).
5. `version.json`: `requiresApkUpdate: true`, new
   versionCode/Name/apkUrl/apkSize/apkSha256, content fields,
   `minApkVersionCode` = new APK code, short notes.
6. Upload APK + packs, commit+push `version.json` LAST.
7. Phone verify (below) before announcing.

## Remaining phone-only verification

- Plugin actually loads (`TdmUpdate` singleton), notification
  shade progress + permission prompt, countdown → game closes and
  **relaunches itself**, stamp shows new content after relaunch.
- Minor hot-apply on device (stamp change, lobby reload, no crash).
- Cloud icon position vs real lobby currency/gear on phone aspect.
- Live GitHub Range resume + full-pack download on real link speed.
- Notification behaviour when game backgrounded/killed mid-download
  (pending.json resume already existed; notification is in-process,
  no foreground service — download still pauses when app is killed
  and auto-resumes next launch).
