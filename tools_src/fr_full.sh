#!/bin/sh
set -e
cd "$(dirname "$0")/.."
free -m | sed -n 2p
sh tools_src/fr_build.sh
free -m | sed -n 2p
sh tools_src/fr_pipe.sh
free -m | sed -n 2p
tools/godot --headless --path project --import > logs/fr-import.log 2>&1 || true
echo "SCRIPT_ERROR count:"; grep -c "SCRIPT ERROR" logs/fr-import.log || true
xvfb-run -a tools/godot --path project --resolution 1920x1080 res://scenes/dev_v88ew_guns.tscn -- --tag=fr-after > logs/fr-after.log 2>&1 || true
grep -E "DONE" logs/fr-after.log; echo PASS; grep -c "PASS" logs/fr-after.log; echo FAIL; grep -c "FAIL" logs/fr-after.log || true
