#!/bin/sh
set -e
cd "$(dirname "$0")/.."
free -m | sed -n 2p
tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- scope_8x 2>&1 | grep -E "V36GUN|Error|Traceback"
sh tools_src/bz_postprocess.sh project/assets/models_v07/attach_scope_8x.glb
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard project/assets/models_v07/attach_scope_8x.glb
free -m | sed -n 2p
tools/godot --headless --path project --import > logs/fn-test4-import.log 2>&1 || true
grep -c "SCRIPT ERROR" logs/fn-test4-import.log || true
xvfb-run -a tools/godot --path project --resolution 1920x1080 res://scenes/dev_v88ew_guns.tscn -- --tag=fn-test4 > logs/fn-test4.log 2>&1 || true
grep -E "DONE|fails" logs/fn-test4.log; grep -c "PASS" logs/fn-test4.log
