#!/bin/sh
# Child BZ gun GLB post-process (BX gate): 1024 PBR maps JPEG q88
# (decal atlas PNG rehta hai — alpha), phir dedup + prune.
# SAKHT: Draco/meshopt/quantization/KTX2/WebP NAHI (Godot reject).
# Usage: sh tools_src/bz_postprocess.sh <gun.glb> [more.glb ...]
set -e
GT=tools-bx/node/node_modules/.bin/gltf-transform
for f in "$@"; do
  for pat in 'tex_wood*' 'tex_metal*' 'tex_poly*' 'tex_bakelite*' \
             'tex_tan*' 'tex_walnut*' 'tex_green*' 'tex_nickel*' \
             'tex_stockgrey*' 'tex_magsteel*' 'tex_limb*' 'tex_castiron*' 'tex_blade*' \
             'tex_crowbar*' 'tex_beltbox*'; do
    $GT jpeg "$f" "$f.tmp.glb" --formats png --quality 88 \
      --pattern "$pat" >/dev/null 2>&1 || true
    [ -f "$f.tmp.glb" ] && mv "$f.tmp.glb" "$f"
  done
  $GT dedup "$f" "$f.tmp.glb" >/dev/null 2>&1 && mv "$f.tmp.glb" "$f"
  $GT prune "$f" "$f.tmp.glb" >/dev/null 2>&1 && mv "$f.tmp.glb" "$f"
  echo "[BZ-POST] $f $(du -h "$f" | cut -f1)"
  $GT inspect "$f" 2>/dev/null | grep extensionsRequired
done
