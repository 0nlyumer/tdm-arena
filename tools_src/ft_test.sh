#!/bin/sh
set -e
cd "$(dirname "$0")/.."
TAG=$1
free -m | sed -n 2p
ps aux | grep -Ei 'blender|godot' | grep -v grep || true
tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- scope_8x > logs/ft-$TAG-build.log 2>&1 || true
grep -E "V36GUN|Error|Traceback" logs/ft-$TAG-build.log || true
if grep -q Traceback logs/ft-$TAG-build.log; then echo BUILD_TRACEBACK_ABORT; exit 1; fi
sh tools_src/bz_postprocess.sh project/assets/models_v07/attach_scope_8x.glb
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard project/assets/models_v07/attach_scope_8x.glb
free -m | sed -n 2p
tools/godot --headless --path project --import > logs/ft-$TAG-import.log 2>&1 || true
grep -c "SCRIPT ERROR" logs/ft-$TAG-import.log || true
xvfb-run -a tools/godot --path project --resolution 1920x1080 res://scenes/dev_v88ew_guns.tscn -- --tag=ft-$TAG > logs/ft-$TAG.log 2>&1 || true
grep -E "DONE|fails" logs/ft-$TAG.log; grep -c "PASS" logs/ft-$TAG.log
