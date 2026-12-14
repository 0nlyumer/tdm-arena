# TdmUpdate Android plugin (child DU)

Native half of the update system: system notification with download
progress + game self-restart/relaunch. GDScript side is
`project/scripts/updater.gd` (Engine singleton `TdmUpdate`, all calls
guarded — absent plugin = pill-only, close-only restart).

Source: `src/com/tdmarena/update/TdmUpdatePlugin.java`
(GodotPlugin v2, discovered via manifest meta-data
`org.godotengine.plugin.v2.TdmUpdate`).

Build + inject into the exported APK (no Gradle needed):

```bash
python3 project/tools_src/inject_update_plugin.py builds/TDM-Arena.apk
# optional: --out <path>, --dex-only
```

That compiles (javac + d8), adds the dex as next `classesN.dex`,
adds the meta-data + `POST_NOTIFICATIONS` permission to the binary
manifest, zipaligns and re-signs with `tools/debug.keystore`
(same cert as the export, so it installs over the previous APK),
then `apksigner verify`.

Release order: export APK → inject plugin → verify → upload.
Full detail + phone verification list: `UPDATE-DU.md`.
