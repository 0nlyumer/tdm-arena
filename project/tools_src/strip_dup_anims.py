#!/usr/bin/env python3
"""v4.2: vitruvian_char6-9 GLBs carried byte-identical copies of char5's
50 clips (verified md5 of all sampler data). Strip them to idle +
ready_idle (lobby preview plays those before CharacterLook.apply runs);
CharacterLook.ensure_shared_anims() injects char5's AnimationLibrary at
runtime (same rig/node names/clips). BIN is compacted: orphan
bufferViews/accessors dropped, indices remapped. Mesh/skin/material
data untouched. Originals are in git.
"""
import json, struct, sys

KEEP = {"idle", "ready_idle"}

def strip(path):
    d = open(path, "rb").read()
    assert d[:4] == b"glTF"
    ln = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + ln])
    off = 20 + ln
    bln = struct.unpack("<I", d[off:off + 4])[0]
    bin_ = d[off + 8:off + 8 + bln]
    j["animations"] = [a for a in j.get("animations", [])
                       if a.get("name") in KEEP]
    # collect used accessors
    used_acc = set()
    for m in j.get("meshes", []):
        for p in m["primitives"]:
            used_acc.update(p["attributes"].values())
            if "indices" in p: used_acc.add(p["indices"])
            for t in p.get("targets", []): used_acc.update(t.values())
    for s in j.get("skins", []):
        if "inverseBindMatrices" in s: used_acc.add(s["inverseBindMatrices"])
    for a in j["animations"]:
        for s in a["samplers"]:
            used_acc.add(s["input"]); used_acc.add(s["output"])
    # remap accessors + bufferViews, rebuild BIN (4-byte aligned)
    acc_map, bv_map, new_bin, new_bv = {}, {}, bytearray(), []
    def remap_bv(old):
        if old in bv_map: return bv_map[old]
        bv = dict(j["bufferViews"][old])
        start = bv.get("byteOffset", 0)
        data = bin_[start:start + bv["byteLength"]]
        while len(new_bin) % 4: new_bin.append(0)
        bv["byteOffset"] = len(new_bin)
        bv["buffer"] = 0
        new_bin.extend(data)
        bv_map[old] = len(new_bv); new_bv.append(bv)
        return bv_map[old]
    new_acc = []
    for old in sorted(used_acc):
        a = dict(j["accessors"][old])
        if "bufferView" in a: a["bufferView"] = remap_bv(a["bufferView"])
        acc_map[old] = len(new_acc); new_acc.append(a)
    for im in j.get("images", []):
        if "bufferView" in im: im["bufferView"] = remap_bv(im["bufferView"])
    for m in j.get("meshes", []):
        for p in m["primitives"]:
            p["attributes"] = {k: acc_map[v] for k, v in p["attributes"].items()}
            if "indices" in p: p["indices"] = acc_map[p["indices"]]
            for t in p.get("targets", []):
                for k in t: t[k] = acc_map[t[k]]
    for s in j.get("skins", []):
        if "inverseBindMatrices" in s:
            s["inverseBindMatrices"] = acc_map[s["inverseBindMatrices"]]
    for a in j["animations"]:
        for s in a["samplers"]:
            s["input"] = acc_map[s["input"]]; s["output"] = acc_map[s["output"]]
    j["accessors"], j["bufferViews"] = new_acc, new_bv
    j["buffers"] = [{"byteLength": len(new_bin)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    while len(js) % 4: js += b" "
    while len(new_bin) % 4: new_bin.append(0)
    out = b"glTF" + struct.pack("<II", 2, 12 + 8 + len(js) + 8 + len(new_bin))
    out += struct.pack("<I", len(js)) + b"JSON" + js
    out += struct.pack("<I", len(new_bin)) + b"BIN\x00" + bytes(new_bin)
    open(path, "wb").write(out)
    print(path, len(d), "->", len(out), "clips:", [a["name"] for a in j["animations"]])

for p in sys.argv[1:]:
    strip(p)
