#!/bin/sh
# FT rebuild: scope-bearing guns only (falcon + marksman/longshot/
# buzzsaw/ridge/kite/crossbow) + standalone scope_2x/4x/8x.
# Red-dot guns/pump/pistol/red_dot/ext_mag untouched exact.
# Traceback par abort (test3 sabak: grep pipe failure chhupa deta tha).
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  echo "=== $name $(date +%T)"
  "$@" > logs/ft-build-$name.log 2>&1 || true
  grep -E "V36GUN|DETAIL|Error|Traceback" logs/ft-build-$name.log || true
  if grep -q Traceback logs/ft-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
run falcon tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- falcon
for g in marksman longshot buzzsaw ridge kite crossbow; do
  run $g tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g
done
for a in scope_2x scope_4x scope_8x; do
  run $a tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- $a
done
echo BUILD_DONE
