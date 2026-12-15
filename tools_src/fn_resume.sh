#!/bin/sh
set -e
cd "$(dirname "$0")/.."
free -m | sed -n 2p
for g in kite crossbow; do
  echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g 2>&1 | grep -E "V36GUN|DETAIL|Error|Traceback" || true
done
for a in scope_2x scope_4x scope_8x; do
  echo "=== $a $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- $a 2>&1 | grep -E "V36GUN|Error|Traceback" || true
done
echo BUILD_DONE
free -m | sed -n 2p
sh tools_src/fn_pipe.sh
free -m | sed -n 2p
tools/godot --headless --path project --import > logs/fn-import.log 2>&1 || true
echo "SCRIPT_ERROR count:"; grep -c "SCRIPT ERROR" logs/fn-import.log || true
xvfb-run -a tools/godot --path project --resolution 1920x1080 res://scenes/dev_v88ew_guns.tscn -- --tag=fn-after > logs/fn-after.log 2>&1 || true
grep -E "DONE" logs/fn-after.log; echo PASS; grep -c "PASS" logs/fn-after.log; echo FAIL; grep -c "FAIL" logs/fn-after.log || true
