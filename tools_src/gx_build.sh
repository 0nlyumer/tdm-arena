#!/bin/sh
# GX rebuild 13 guns: flat bolt+walls, pistol matte, marksman checker,
# crossbow guard. Sequential, character godot gate har gun.
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  i=0; while pgrep -f "tools/godot" >/dev/null && [ $i -lt 60 ]; do sleep 10; i=$((i+1)); done
  echo "=== $name $(date +%T) gate_wait=$((i*10))s"; free -m | sed -n 2p
  ps aux | grep -Ei 'blender|godot' | grep -v grep || true
  "$@" > logs/gx-build-$name.log 2>&1 || true
  grep -E "DETAIL|Error|Traceback" logs/gx-build-$name.log || true
  if grep -q Traceback logs/gx-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
for g in "$@"; do
  case $g in
    viper|bear|wasp|falcon) run $g tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- $g ;;
    *) run $g tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g ;;
  esac
done
echo BUILD_DONE
