#!/usr/bin/env python3
"""v4.2 APK trim (child A): import-policy pass, no visible-quality loss.
- Lossless (mode0) RGB textures -> Lossy WebP q0.90 + mipmaps (source JPGs
  are already lossy; q0.90 WebP is at/above source quality, ~3x smaller
  than lossless ctex). Gun-skin albedo/accent/rough -> ETC2 + mipmaps
  (armory loads all finishes; VRAM/bandwidth win, mips kill shimmer).
  Alpha textures stay lossless (hair cards / foliage / fx edges).
- WAV SFX PCM -> QOA (compress/mode=2, ~4x smaller, near-transparent).
- GLB meshes/generate_lods=false everywhere: chars/guns/props already
  have manual LOD systems (models_v10/v11 + visibility ranges), the
  auto-LOD index arrays inside every ArrayMesh are dead weight.
- GLB create_shadow_meshes=false for guns/attachments/backpacks/
  grenades (small casters; shadow pass uses the real mesh, same look).
  Chars/props keep shadow meshes (big casters, perf).
Run from project/ then: godot --headless --path project --import
"""
import glob, os, re, sys
from PIL import Image

def edit(path, **kw):
    t = open(path).read(); orig = t
    for k, v in kw.items():
        t = re.sub(rf"^{re.escape(k)}=.*$", f"{k}={v}", t, flags=re.M)
    if t != orig:
        open(path, "w").write(t); return True
    return False

def get(path, key):
    m = re.search(rf"^{re.escape(key)}=(.*)$", open(path).read(), re.M)
    return m.group(1) if m else None

stats = {"lossy": 0, "etc2": 0, "alpha_keep": 0, "audio_qoa": 0,
         "lods_off": 0, "shadow_off": 0}
for imp in sorted(glob.glob("assets/**/*.import", recursive=True)):
    src = imp[:-7]; base = os.path.basename(src)
    ext = src.rsplit(".", 1)[-1].lower()
    if ext == "wav":
        if get(imp, "compress/mode") == "0" and edit(imp, **{"compress/mode": 2}):
            stats["audio_qoa"] += 1
        continue
    if ext == "glb":
        kw = {}
        if get(imp, "meshes/generate_lods") == "true":
            kw["meshes/generate_lods"] = "false"; stats["lods_off"] += 1
        if base.startswith(("gun_", "attach_", "backpack_", "grenade")) \
                and get(imp, "meshes/create_shadow_meshes") == "true":
            kw["meshes/create_shadow_meshes"] = "false"; stats["shadow_off"] += 1
        if kw: edit(imp, **kw)
        continue
    if ext not in ("png", "jpg", "webp", "jpeg"):
        continue
    if get(imp, "compress/mode") != "0":
        continue  # already VRAM-compressed (pbr/gun base colours): keep
    try:
        im = Image.open(src)
    except Exception:
        continue
    if im.mode in ("RGBA", "LA") and im.getextrema()[-1][0] < 255:
        stats["alpha_keep"] += 1
        continue
    is_skin = "/textures/skins/" in src and "_emissive" not in base \
        and "_normal" not in base
    if is_skin:
        edit(imp, **{"compress/mode": 2, "mipmaps/generate": "true"})
        stats["etc2"] += 1
    else:
        edit(imp, **{"compress/mode": 1, "compress/lossy_quality": 0.9,
                     "mipmaps/generate": "true"})
        stats["lossy"] += 1
print(stats)
