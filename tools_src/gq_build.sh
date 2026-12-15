#!/bin/sh
# GQ rebuild: round-bolt eject remaining 10 + falcon lower/longshot
# thumbhole/marksman knob. Sequential, RAM/process gate har gun.
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  echo "=== $name $(date +%T)"; free -m | sed -n 2p
  ps aux | grep -Ei 'blender|godot' | grep -v grep || true
  "$@" > logs/gq-build-$name.log 2>&1 || true
  grep -E "DETAIL|Error|Traceback" logs/gq-build-$name.log || true
  if grep -q Traceback logs/gq-build-$name.log; then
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
