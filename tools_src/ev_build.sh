#!/bin/sh
# EV rebuild: scope-bearing guns only (falcon + marksman/longshot/
# buzzsaw/ridge/kite/crossbow) + standalone scope_2x/4x/8x.
# Red-dot guns/pump/pistol/red_dot/ext_mag untouched exact.
set -e
cd "$(dirname "$0")/.."
echo "=== falcon $(date +%T)"
tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- falcon 2>&1 | grep -E "V36GUN|DETAIL|Error|Traceback" || true
for g in marksman longshot buzzsaw ridge kite crossbow; do
  echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g 2>&1 | grep -E "V36GUN|DETAIL|Error|Traceback" || true
done
for a in scope_2x scope_4x scope_8x; do
  echo "=== $a $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- $a 2>&1 | grep -E "V36GUN|Error|Traceback" || true
done
echo BUILD_DONE
