#!/bin/sh
set -e
cd "$(dirname "$0")/.."
free -m | sed -n 2p
sh tools_src/ft_build.sh
free -m | sed -n 2p
sh tools_src/ft_pipe.sh
free -m | sed -n 2p
tools/godot --headless --path project --import > logs/ft-import.log 2>&1 || true
echo "SCRIPT_ERROR count:"; grep -c "SCRIPT ERROR" logs/ft-import.log || true
xvfb-run -a tools/godot --path project --resolution 1920x1080 res://scenes/dev_v88ew_guns.tscn -- --tag=ft-after > logs/ft-after.log 2>&1 || true
grep -E "DONE" logs/ft-after.log; echo PASS; grep -c "PASS" logs/ft-after.log; echo FAIL; grep -c "FAIL" logs/ft-after.log || true
