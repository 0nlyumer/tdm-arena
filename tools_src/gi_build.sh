#!/bin/sh
# GI rebuild: weakest 3 only (marksman/crossbow/longshot).
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  echo "=== $name $(date +%T)"; free -m | sed -n 2p
  ps aux | grep -Ei 'blender|godot' | grep -v grep || true
  "$@" > logs/gi-build-$name.log 2>&1 || true
  grep -E "V36GUN|DETAIL|Error|Traceback" logs/gi-build-$name.log || true
  if grep -q Traceback logs/gi-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
for g in marksman longshot crossbow; do
  run $g tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g
done
echo BUILD_DONE
