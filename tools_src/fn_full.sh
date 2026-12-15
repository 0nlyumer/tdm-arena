#!/bin/sh
set -e
cd "$(dirname "$0")/.."
free -m | sed -n 2p
sh tools_src/fn_build.sh
free -m | sed -n 2p
sh tools_src/fn_pipe.sh
free -m | sed -n 2p
tools/godot --headless --path project --import > logs/fn-import.log 2>&1 || true
echo "SCRIPT_ERROR count:"; grep -c "SCRIPT ERROR" logs/fn-import.log || true
xvfb-run -a tools/godot --path project --resolution 1920x1080 res://scenes/dev_v88ew_guns.tscn -- --tag=fn-after > logs/fn-after.log 2>&1 || true
grep -E "DONE" logs/fn-after.log; echo PASS; grep -c "PASS" logs/fn-after.log; echo FAIL; grep -c "FAIL" logs/fn-after.log || true
