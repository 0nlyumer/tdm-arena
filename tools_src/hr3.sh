#!/bin/sh
# HR3 iteration: marksman material only + pipe + harness.
set -e
cd "$(dirname "$0")/.."
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done; if pgrep -x 'godot|blender' >/dev/null; then echo GATE_TIMEOUT; exit 1; fi; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
gate; echo "=== build marksman $(date +%T)"
tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- marksman > logs/hr3-build-marksman.log 2>&1 || true
grep -E "DETAIL|Traceback" logs/hr3-build-marksman.log || true
if grep -q Traceback logs/hr3-build-marksman.log; then echo ABORT; exit 1; fi
L0="project/assets/models_v03/gun_bolt_rifle_ph.glb"
LOD="project/assets/models_v10/gun_bolt_rifle_ph_lod1.glb project/assets/models_v10/gun_bolt_rifle_ph_lod2.glb"
gate; sh tools_src/bz_postprocess.sh $L0
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
gate; echo "=== lod marksman"
tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- $L0 project/assets/models_v10/gun_bolt_rifle_ph_lod1.glb project/assets/models_v10/gun_bolt_rifle_ph_lod2.glb 2>&1 | grep -E "CR-LOD|Traceback" || true
gate; sh tools_src/bz_postprocess.sh $LOD
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
gate; echo "== import"
tools/godot --headless --path project --import > logs/hr3-import.log 2>&1 || true
echo "script_errors=$(grep -c 'SCRIPT ERROR' logs/hr3-import.log || true)"
gate; echo "== harness"
xvfb-run -a tools/godot --path project --resolution 1920x1080 \
  res://scenes/dev_v88ew_guns.tscn -- --tag=hr-after \
  > logs/hr-after.log 2>&1 || true
grep -E "DONE|FAIL" logs/hr-after.log || true
echo "pass=$(grep -c PASS logs/hr-after.log || true)"
echo HR3_DONE
