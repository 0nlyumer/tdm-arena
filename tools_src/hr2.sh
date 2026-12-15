#!/bin/sh
# HR2 iteration: marksman/pistol/crossbow rebuild + pipe + harness.
set -e
cd "$(dirname "$0")/.."
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done; if pgrep -x 'godot|blender' >/dev/null; then echo GATE_TIMEOUT; exit 1; fi; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
for g in marksman pistol crossbow; do
  gate; echo "=== build $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g > logs/hr2-build-$g.log 2>&1 || true
  grep -E "DETAIL|Traceback" logs/hr2-build-$g.log || true
  if grep -q Traceback logs/hr2-build-$g.log; then echo ABORT $g; exit 1; fi
done
L0="project/assets/models_v03/gun_bolt_rifle_ph.glb project/assets/models_v03/gun_pistol_world.glb project/assets/models_v03/gun_crossbow_world.glb"
LOD="project/assets/models_v10/gun_bolt_rifle_ph_lod1.glb project/assets/models_v10/gun_bolt_rifle_ph_lod2.glb project/assets/models_v10/gun_pistol_world_lod1.glb project/assets/models_v10/gun_pistol_world_lod2.glb project/assets/models_v10/gun_crossbow_world_lod1.glb project/assets/models_v10/gun_crossbow_world_lod2.glb"
gate; sh tools_src/bz_postprocess.sh $L0
python3 tools_src/hr_tex.py $L0
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
for g in gun_bolt_rifle_ph gun_pistol_world gun_crossbow_world; do
  gate; echo "=== lod $g"
  tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- project/assets/models_v03/$g.glb project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb 2>&1 | grep -E "CR-LOD|Traceback" || true
done
gate; sh tools_src/bz_postprocess.sh $LOD
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
gate; echo "== import"
tools/godot --headless --path project --import > logs/hr2-import.log 2>&1 || true
echo "script_errors=$(grep -c 'SCRIPT ERROR' logs/hr2-import.log || true)"
gate; echo "== harness"
xvfb-run -a tools/godot --path project --resolution 1920x1080 \
  res://scenes/dev_v88ew_guns.tscn -- --tag=hr-after \
  > logs/hr-after.log 2>&1 || true
grep -E "DONE|FAIL" logs/hr-after.log || true
echo "pass=$(grep -c PASS logs/hr-after.log || true)"
echo HR2_DONE
