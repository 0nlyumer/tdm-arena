#!/bin/sh
# HR rebuild: falcon/marksman/pistol/crossbow/ridge.
# Sequential, character godot/blender gate har gun se pehle.
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done
  if pgrep -x 'godot|blender' >/dev/null; then echo "GATE_TIMEOUT $name"; exit 1; fi
  echo "=== $name $(date +%T) gate_wait=$((i*10))s"; free -m | sed -n 2p
  "$@" > logs/hr-build-$name.log 2>&1 || true
  grep -E "DETAIL|done parts|Error|Traceback" logs/hr-build-$name.log || true
  if grep -q Traceback logs/hr-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
run falcon tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- falcon
run marksman tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- marksman
run pistol tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- pistol
run crossbow tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- crossbow
run ridge tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- ridge
echo BUILD_DONE
