#!/usr/bin/env python3
"""Build a delta (patch) content pack between two full Godot PCKs.

Child AC (12 Dec 2026). Godot 4.3 has no --export-patch (that landed
in 4.4), and every content update so far shipped the WHOLE pack
(content v2 = 101 MB download for ~20 MB of actual change). A PCK is
just a directory of named blobs; load_resource_pack(replace=true)
overlays paths, so a pack containing only the entries whose MD5
changed (plus new paths) applied AFTER the base pack reproduces the
new full pack exactly -- except deletions, which an overlay cannot
express (removed paths stay as harmless orphans; they are listed so
the coordinator can judge, and --strict refuses if any removed path
is a script/scene/remap/import whose disappearance was semantic).

Usage:
  python3 project/tools_src/make_delta_pack.py \
      builds/content_v2.pck builds/content_v3.pck \
      builds/content_v3_delta.pck [--strict]

Prints sizes + SHA-256 + the version.json delta fields. Never uploads
or commits. The delta is only offered by updater.gd to devices whose
effective contentVersion == contentDeltaFrom; everyone else still
gets the full pack, so a bad delta can never strand a device.
"""
import hashlib
import json
import os
import struct
import sys

MAGIC = 0x43504447  # 'GDPC'
BANNED = ("res://scripts/updater.gdc", "res://scripts/content_boot.gdc",
          "res://scripts/update_config.gdc",
          "res://scripts/updater.gd.remap",
          "res://scripts/content_boot.gd.remap",
          "res://scripts/update_config.gd.remap")


def parse_pck(path):
    """Return (raw_bytes, {path: (offset, size, md5_bytes, flags)}).
    Offsets in a format-2 pack are relative to file_base (verified:
    MD5 of every entry in content_v1/v2 matches at file_base+offset).
    """
    data = open(path, "rb").read()
    if len(data) < 100 or data[:4] != b"GDPC":
        raise SystemExit(f"ERROR: {path} is not a PCK file")
    _magic, fmt, major, minor, patch, flags = struct.unpack_from(
        "<IIIIII", data, 0)
    if fmt != 2:
        raise SystemExit(f"ERROR: {path} pack format {fmt}, expected 2 "
                         "(Godot 4.3). Delta tool needs updating.")
    if flags & 1:
        raise SystemExit(f"ERROR: {path} is encrypted; cannot delta it")
    file_base, = struct.unpack_from("<q", data, 24)
    off = 96
    count, = struct.unpack_from("<I", data, off)
    off += 4
    entries = {}
    for _ in range(count):
        plen, = struct.unpack_from("<I", data, off)
        off += 4
        name = data[off:off + plen].rstrip(b"\0").decode("utf-8")
        off += plen
        eoff, esize = struct.unpack_from("<qq", data, off)
        off += 16
        md5 = data[off:off + 16]
        off += 16
        eflags, = struct.unpack_from("<I", data, off)
        off += 4
        if eflags & 1:
            raise SystemExit(f"ERROR: {path} entry {name} is encrypted")
        entries[name] = (file_base + eoff, esize, md5, eflags)
    return data, entries, (major, minor, patch)


def write_pck(path, version, items):
    """items: [(name, blob_bytes, md5_bytes, flags)] sorted by name.
    Layout mirrors Godot's own export: header, directory, pad to a
    16-byte boundary (= file_base), then blobs back to back with
    offsets relative to file_base."""
    items = sorted(items, key=lambda it: it[0])
    dir_size = 4
    for name, _blob, _md5, _f in items:
        plen = (len(name.encode("utf-8")) + 4) & ~3  # NUL pad to 4
        dir_size += 4 + plen + 16 + 16 + 4
    file_base = (96 + dir_size + 15) & ~15
    out = bytearray()
    out += struct.pack("<IIIIII", MAGIC, 2, version[0], version[1],
                       version[2], 0)
    out += struct.pack("<q", file_base)
    out += b"\0" * 64  # reserved[16]
    out += struct.pack("<I", len(items))
    offset = 0
    for name, blob, md5, eflags in items:
        raw = name.encode("utf-8")
        plen = (len(raw) + 4) & ~3
        out += struct.pack("<I", plen)
        out += raw + b"\0" * (plen - len(raw))
        out += struct.pack("<qq", offset, len(blob))
        out += md5
        out += struct.pack("<I", eflags)
        offset += len(blob)
    out += b"\0" * (file_base - len(out))
    for _name, blob, _md5, _f in items:
        out += blob
    with open(path, "wb") as f:
        f.write(out)
    return len(out)


def main() -> int:
    args = [a for a in sys.argv[1:] if a != "--strict"]
    strict = "--strict" in sys.argv[1:]
    if len(args) != 3:
        print(__doc__)
        return 2
    base_path, new_path, out_path = args
    for p in (base_path, new_path):
        if not os.path.isfile(p):
            print(f"ERROR: no such file: {p}")
            return 1
    _bd, base, _bv = parse_pck(base_path)
    nd, new, version = parse_pck(new_path)

    changed, added, removed, same = [], [], [], 0
    for name, (off, size, md5, eflags) in new.items():
        if name in BANNED:
            print(f"ERROR: banned updater file in new pack: {name}")
            return 1
        if name not in base:
            added.append(name)
        elif base[name][2] != md5:
            changed.append(name)
        else:
            same += 1
    for name in base:
        if name not in new:
            removed.append(name)

    semantic = [n for n in removed
                if n.endswith((".gdc", ".remap", ".import", ".tscn"))]
    if strict and semantic:
        print("ERROR (--strict): removed script/scene/import paths "
              "cannot be expressed by an overlay delta:")
        for n in semantic:
            print("  ", n)
        return 1

    items = []
    for name in changed + added:
        off, size, md5, eflags = new[name]
        blob = nd[off:off + size]
        if hashlib.md5(blob).digest() != md5:
            print(f"ERROR: MD5 mismatch reading {name} from new pack")
            return 1
        items.append((name, blob, md5, eflags))

    size = write_pck(out_path, version, items)
    sha = hashlib.sha256(open(out_path, "rb").read()).hexdigest()
    full = os.path.getsize(new_path)
    print(f"base {base_path}: {len(base)} entries")
    print(f"new  {new_path}: {len(new)} entries, {full} bytes")
    print(f"delta {out_path}: {len(items)} entries "
          f"({len(changed)} changed + {len(added)} added, "
          f"{same} unchanged skipped), {size} bytes "
          f"({100.0 * size / full:.1f}% of full, "
          f"saves {full - size} bytes)")
    if removed:
        print(f"removed paths ({len(removed)}, stay as orphans on "
              "delta devices -- judge before shipping):")
        for n in sorted(removed):
            print("  ", n)
    print("version.json delta fields (merge beside the full-pack "
          "fields; contentDeltaFrom = base content version):")
    print(json.dumps({
        "contentDeltaFrom": "<BASE_VERSION>",
        "contentDeltaUrl": "https://github.com/0nlyumer/tdm-arena/"
                           "releases/download/content-v<NEW>/"
                           + os.path.basename(out_path),
        "contentDeltaSize": size,
        "contentDeltaSha256": sha,
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
