#!/usr/bin/env python3
"""Prepare a TDM Arena content (PCK) update release. Coordinator tool.

Usage:
  python3 project/tools_src/make_content_release.py <content_vN.pck> <N> "<notes>" [--write]
      [--delta <base_version> <content_vN_delta.pck>]
      [--restart none|major]   (default major)

Child DU: --restart none = minor update, hot-applied in-game without
restart (asset/scene-data changes only; autoload/script behaviour
changes must stay major). Absent field in old manifests = major.
BEFORE exporting the pack, bump project/update_marker.txt to
"CONTENT v<N> ..." -- the lobby stamp shows it, proving the mounted
pack. This tool warns if the marker does not mention v<N>.

With --delta (delta built by make_delta_pack.py from the base
version's full pack), the contentDelta* manifest fields are added:
devices already on the base version download only the delta, every
other device still gets the full pack. Upload BOTH assets.

Computes size + SHA-256, prints the version.json fields and the exact
GitHub release commands. With --write it also updates ../version.json
(content fields only; versionCode/versionName/apkUrl untouched).
It never commits or uploads anything itself.
"""
import hashlib
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def main() -> int:
    if len(sys.argv) < 4:
        print(__doc__)
        return 2
    pck_path, version, notes = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    write = "--write" in sys.argv[4:]
    restart = "major"
    if "--restart" in sys.argv[4:]:
        i = sys.argv.index("--restart")
        if i + 1 >= len(sys.argv) or sys.argv[i + 1] not in ("none", "major"):
            print("ERROR: --restart needs none|major")
            return 2
        restart = sys.argv[i + 1]
    marker_path = os.path.join(ROOT, "project", "update_marker.txt")
    marker = open(marker_path).read().strip() if os.path.isfile(marker_path) else ""
    if f"v{version}" not in marker:
        print(f"WARNING: update_marker.txt is {marker!r}, does not mention "
              f"v{version}. Bump it BEFORE exporting the pack or the "
              "lobby stamp cannot prove this content mounted.")
    delta_from, delta_path = None, None
    if "--delta" in sys.argv[4:]:
        i = sys.argv.index("--delta")
        if i + 2 >= len(sys.argv):
            print("ERROR: --delta needs <base_version> <delta.pck>")
            return 2
        delta_from, delta_path = int(sys.argv[i + 1]), sys.argv[i + 2]
        if not os.path.isfile(delta_path):
            print(f"ERROR: no such file: {delta_path}")
            return 1
        if delta_from >= version:
            print("ERROR: delta base version must be < new version")
            return 1
    if not os.path.isfile(pck_path):
        print(f"ERROR: no such file: {pck_path}")
        return 1
    data = open(pck_path, "rb").read()
    sha = hashlib.sha256(data).hexdigest()
    name = os.path.basename(pck_path)
    expected = f"content_v{version}.pck"
    if name != expected:
        print(f"WARNING: file should be named {expected} (updater saves it as such)")
    fields = {
        "requiresApkUpdate": False,
        "contentVersion": version,
        "contentPckUrl": f"https://github.com/0nlyumer/tdm-arena/releases/download/content-v{version}/{expected}",
        "contentSize": len(data),
        "contentSha256": sha,
        "contentNotes": notes,
        "contentMandatory": False,
        "contentRestart": restart,
    }
    if delta_path:
        ddata = open(delta_path, "rb").read()
        if len(ddata) >= len(data):
            print("ERROR: delta is not smaller than the full pack; "
                  "ship full only")
            return 1
        fields.update({
            "contentDeltaFrom": delta_from,
            "contentDeltaUrl": f"https://github.com/0nlyumer/tdm-arena/releases/download/content-v{version}/{os.path.basename(delta_path)}",
            "contentDeltaSize": len(ddata),
            "contentDeltaSha256": hashlib.sha256(ddata).hexdigest(),
        })
    print("version.json content fields:")
    print(json.dumps(fields, indent=2))
    print("\nCoordinator release steps:")
    assets = pck_path + (f" {delta_path}" if delta_path else "")
    print(f"  1. gh release create content-v{version} {assets} --repo 0nlyumer/tdm-arena --title \"Content v{version}\" --notes \"{notes}\"")
    print(f"     (or upload {expected} as an asset to an existing release and fix contentPckUrl)")
    print("  2. Put the fields above into version.json (keep minApkVersionCode = oldest APK this pack works with).")
    print("  3. Commit + push version.json LAST - the moment it lands on main, phones offer the update.")
    print("  4. Verify on phone: cloud badge -> tap -> download -> "
          + ("hot-apply, stamp shows new content v" + str(version) + ", no restart."
             if restart == "none" else
             "countdown -> game restarts itself -> stamp shows content v"
             + str(version) + "."))
    if write:
        vpath = os.path.join(ROOT, "version.json")
        manifest = json.load(open(vpath))
        manifest.update(fields)
        manifest.setdefault("minApkVersionCode", manifest.get("versionCode", 0))
        with open(vpath, "w") as f:
            json.dump(manifest, f, indent=2)
            f.write("\n")
        print(f"\nWrote content fields into {vpath} (not committed).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
