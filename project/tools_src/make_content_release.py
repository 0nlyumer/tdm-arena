#!/usr/bin/env python3
"""Prepare a TDM Arena content (PCK) update release. Coordinator tool.

Usage:
  python3 project/tools_src/make_content_release.py <content_vN.pck> <N> "<notes>" [--write]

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
    }
    print("version.json content fields:")
    print(json.dumps(fields, indent=2))
    print("\nCoordinator release steps:")
    print(f"  1. gh release create content-v{version} {pck_path} --repo 0nlyumer/tdm-arena --title \"Content v{version}\" --notes \"{notes}\"")
    print(f"     (or upload {expected} as an asset to an existing release and fix contentPckUrl)")
    print("  2. Put the fields above into version.json (keep minApkVersionCode = oldest APK this pack works with).")
    print("  3. Commit + push version.json LAST - the moment it lands on main, phones offer the update.")
    print("  4. Verify on phone: offer popup -> download bar -> restart popup -> updated content plays.")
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
