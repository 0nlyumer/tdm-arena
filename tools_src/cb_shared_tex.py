#!/usr/bin/env python3
# Child CB shared texture set: GLB embedded textures (tex_metal/poly/
# wood/... har gun mein duplicate) ek shared folder mein externalize
# karo, GLB mein sirf relative URI rehta hai. 18 guns par dohra
# texture pack mein nahi jayega. Geometry/accessors untouched, sirf
# image bufferViews nikalte hain aur BIN chunk repack hota hai.
# Usage:
#   python3 tools_src/cb_shared_tex.py --shared-dir <dir> \
#       --uri-prefix <relative/prefix> <gun.glb> [more.glb ...]
# LOD (models_v10) ke liye uri-prefix = ../models_v03/shared_tex
# Same name + mukhtalif bytes = sakht error (shared set ek hi sach).
import json, os, struct, sys

def read_glb(path):
    data = open(path, "rb").read()
    assert data[:4] == b"glTF", path
    jlen = struct.unpack("<I", data[12:16])[0]
    gltf = json.loads(data[20:20 + jlen])
    off = 20 + jlen
    blen = struct.unpack("<I", data[off:off + 4])[0]
    binchunk = data[off + 8:off + 8 + blen]
    return gltf, binchunk

def write_glb(path, gltf, binchunk):
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    binchunk = binchunk + b"\x00" * ((4 - len(binchunk) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(binchunk)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(js), 0x4E4F534A))
        f.write(js)
        f.write(struct.pack("<II", len(binchunk), 0x004E4942))
        f.write(binchunk)

def externalize(path, shared_dir, uri_prefix, discard=False):
    gltf, binchunk = read_glb(path)
    before = os.path.getsize(path)
    os.makedirs(shared_dir, exist_ok=True)
    changed = []
    for img in gltf.get("images", []):
        if "bufferView" not in img:
            continue
        bv = gltf["bufferViews"][img["bufferView"]]
        start = bv.get("byteOffset", 0)
        raw = binchunk[start:start + bv["byteLength"]]
        ext = {"image/jpeg": "jpg", "image/png": "png"}[img["mimeType"]]
        fname = "%s.%s" % (img["name"], ext)
        target = os.path.join(shared_dir, fname)
        if discard:
            # LOD: scaled embedded bytes phenko, shared full-res set
            # reference karo (GPU mipmaps distance sambhalte hain,
            # pack mein texture sirf ek dafa)
            pass
        elif os.path.exists(target):
            old = open(target, "rb").read()
            if old != raw:
                raise SystemExit(
                    "SHARED TEX CONFLICT %s: %s ke bytes shared set se "
                    "mukhtalif hain (%d vs %d) — pehle faisla karo"
                    % (fname, path, len(raw), len(old)))
        else:
            open(target, "wb").write(raw)
            changed.append(fname + " (naya shared)")
        img["uri"] = uri_prefix + "/" + fname
        del img["bufferView"]
        del img["mimeType"]
        changed.append(fname)
    if not changed:
        print("[CB-TEX] %s pehle se external, %d bytes" % (path, before))
        return
    # BIN repack: sirf accessor-referenced bufferViews rakho
    keep = sorted({a["bufferView"] for a in gltf.get("accessors", [])
                   if "bufferView" in a})
    remap = {old: i for i, old in enumerate(keep)}
    new_bin = bytearray()
    new_bvs = []
    for old in keep:
        bv = dict(gltf["bufferViews"][old])
        start = bv.get("byteOffset", 0)
        raw = binchunk[start:start + bv["byteLength"]]
        while len(new_bin) % 4:
            new_bin.append(0)
        bv["byteOffset"] = len(new_bin)
        new_bin += raw
        new_bvs.append(bv)
    for a in gltf.get("accessors", []):
        if "bufferView" in a:
            a["bufferView"] = remap[a["bufferView"]]
    gltf["bufferViews"] = new_bvs
    gltf["buffers"][0]["byteLength"] = len(new_bin)
    write_glb(path, gltf, bytes(new_bin))
    print("[CB-TEX] %s %d -> %d bytes, external: %s"
          % (path, before, os.path.getsize(path), ", ".join(changed)))

if __name__ == "__main__":
    args = sys.argv[1:]
    shared_dir = args[args.index("--shared-dir") + 1]
    uri_prefix = args[args.index("--uri-prefix") + 1]
    files = [a for a in args if a.endswith(".glb")]
    discard = "--discard" in args
    for f in files:
        externalize(f, shared_dir, uri_prefix, discard)
