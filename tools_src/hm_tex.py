#!/usr/bin/env python3
"""HM shared texture swap: extract regenerated tex_metal/magsteel/
bakelite (+normal/rough) JPEGs from postprocessed built GLBs, pad
trailing bytes after JPEG EOI to the EXACT old shared size (shared
total 53 files / 5,999,830 B preserved), install into shared_tex.
Godot stb_image ignores trailing bytes. Fails if new > old."""
import json, os, struct, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHARED = os.path.join(ROOT, "project/assets/models_v03/shared_tex")
WANT = ["tex_metal", "tex_metal_normal", "tex_metal_rough",
        "tex_magsteel", "tex_magsteel_normal", "tex_magsteel_rough",
        "tex_bakelite", "tex_bakelite_normal", "tex_bakelite_rough",
        "tex_limb", "tex_limb_normal", "tex_limb_rough"]
found = {}
for glb in sys.argv[1:]:
    d = open(glb, "rb").read()
    ln = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + ln])
    off = 20 + ln
    bln = struct.unpack("<I", d[off:off + 4])[0]
    buf = d[off + 8:off + 8 + bln]
    for img in j.get("images", []):
        name = img.get("name", "")
        if name in WANT and name not in found and "bufferView" in img:
            bv = j["bufferViews"][img["bufferView"]]
            s = bv.get("byteOffset", 0)
            found[name] = buf[s:s + bv["byteLength"]]
            print("extract", name, len(found[name]), "from", glb)
missing = [w for w in WANT if w not in found]
if missing:
    print("MISSING", missing); sys.exit(1)
for name in WANT:
    target = os.path.join(SHARED, name + ".jpg")
    old = open(target, "rb").read()
    new = found[name]
    if new == old:
        print(name, "identical", len(old)); continue
    if len(new) > len(old):
        # Short scratch segments seedhi lakeeron se zyada entropy —
        # q88 par size bara. PIL re-encode, sab se oonchi quality jo
        # purani size ke andar fit ho, phir pad exact.
        import io
        from PIL import Image
        im = Image.open(io.BytesIO(new)).convert("RGB")
        # HM2: normal/rough par PIL default 4:2:0 chroma aadha kar
        # deta tha (size 174909->99666 gir gaya tha, quality chhupi
        # hui). Normal/rough 4:4:4 + oonchi quality jo fit ho; base
        # subsampled waisa hi jaisa pehle tha.
        _ss = 0 if ("_normal" in name or "_rough" in name) else 2
        fitted = None
        for q in range(96, 59, -1):
            buf = io.BytesIO()
            im.save(buf, "JPEG", quality=q, optimize=True,
                    subsampling=_ss)
            if buf.tell() <= len(old):
                fitted = (q, buf.getvalue()); break
        if not fitted:
            print(name, "NO FIT new", len(new), "old", len(old)); sys.exit(1)
        print(name, "re-encode q", fitted[0], len(new), "->",
              len(fitted[1]), "old", len(old))
        new = fitted[1]
    padded = new + b"\x00" * (len(old) - len(new))
    assert padded[:2] == b"\xff\xd8" and b"\xff\xd9" in new[-4:]
    open(target, "wb").write(padded)
    print(name, "installed", len(new), "padded to", len(old),
          "pad", len(old) - len(new))
print("HM_TEX_DONE")
