#!/bin/sh
# GK rebuild: weakest 4 (marksman/crossbow/longshot/falcon).
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  echo "=== $name $(date +%T)"; free -m | sed -n 2p
  ps aux | grep -Ei 'blender|godot' | grep -v grep || true
  "$@" > logs/gk-build-$name.log 2>&1 || true
  grep -E "V36GUN|DETAIL|Error|Traceback" logs/gk-build-$name.log || true
  if grep -q Traceback logs/gk-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
run marksman tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- marksman
run longshot tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- longshot
run crossbow tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- crossbow
run falcon tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- falcon
echo BUILD_DONE
