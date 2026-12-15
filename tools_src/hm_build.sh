#!/bin/sh
# HM rebuild 8 guns (viper/wasp/falcon/marksman/ridge/kite/pump/crossbow)
# Sequential, character godot/blender gate har gun se pehle.
set -e
cd "$(dirname "$0")/.."
run() {
  name=$1; shift
  i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 90 ]; do sleep 10; i=$((i+1)); done
  echo "=== $name $(date +%T) gate_wait=$((i*10))s"; free -m | sed -n 2p
  "$@" > logs/hm-build-$name.log 2>&1 || true
  grep -E "DETAIL|done parts|Error|Traceback" logs/hm-build-$name.log || true
  if grep -q Traceback logs/hm-build-$name.log; then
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
