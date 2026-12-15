#!/usr/bin/env python3
"""HO shared texture swap: nickel/castiron/blade/crowbar_red (outside-13
diagonals, nickel +65.3 blade +53.4) + bakelite (checker peak round)
trios extracted from postprocessed GLBs, re-encoded to fit + trailing
pad after JPEG EOI to EXACT old shared size (53 / 5,999,830 preserved).
Base q85 subsampled, normal/rough 4:4:4 (HM2 lesson)."""
import json, os, struct, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHARED = os.path.join(ROOT, "project/assets/models_v03/shared_tex")
WANT = []
for _b in ("tex_nickel", "tex_castiron", "tex_blade",
           "tex_crowbar_red", "tex_bakelite"):
    WANT += [_b, _b + "_normal", _b + "_rough"]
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
        import io
        from PIL import Image
        im = Image.open(io.BytesIO(new)).convert("RGB")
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
print("HO_TEX_DONE")
