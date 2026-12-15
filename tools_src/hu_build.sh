#!/bin/sh
# HU rebuild: scope guns (falcon/marksman/longshot/buzzsaw/ridge/kite/
# crossbow) + pistol + standalone scopes. Sequential, gated.
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done
  if pgrep -x 'godot|blender' >/dev/null; then echo "GATE_TIMEOUT $name"; exit 1; fi
  echo "=== $name $(date +%T) gate_wait=$((i*10))s"; free -m | sed -n 2p
  "$@" > logs/hu-build-$name.log 2>&1 || true
  grep -E "DETAIL|done parts|V36GUN|Error|Traceback" logs/hu-build-$name.log || true
  if grep -q Traceback logs/hu-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
run falcon tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- falcon
for g in marksman longshot buzzsaw ridge kite pistol crossbow; do
  run $g tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g
done
for a in scope_2x scope_4x scope_8x; do
  run $a tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- $a
done
echo BUILD_DONE
