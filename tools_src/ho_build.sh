#!/bin/sh
# HO rebuild: falcon/marksman/pistol/crossbow (kept) + twin/pan/
# machete/crowbar/sickle (texture source only, GLB restored after).
# Sequential, character godot/blender gate har gun se pehle.
set -e
cd "$(dirname "$0")/.."
mkdir -p /tmp/ho-backup
for g in gun_shotgun_world gun_pan_world gun_machete_world \
         gun_sickle_world gun_crowbar_world; do
  cp project/assets/models_v03/$g.glb /tmp/ho-backup/$g.glb
done
echo "outside GLBs backed up"
run() {
  name=$1; shift
  i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 120 ]; do sleep 10; i=$((i+1)); done
  echo "=== $name $(date +%T) gate_wait=$((i*10))s"; free -m | sed -n 2p
  "$@" > logs/ho-build-$name.log 2>&1 || true
  grep -E "DETAIL|done parts|Error|Traceback" logs/ho-build-$name.log || true
  if grep -q Traceback logs/ho-build-$name.log; then
    echo "BUILD_TRACEBACK_ABORT $name"; exit 1
  fi
}
run falcon tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- falcon
run marksman tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- marksman
run pistol tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- pistol
run crossbow tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- crossbow
run twin tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- twin
run pan tools/blender -b --factory-startup -noaudio --python tools_src/build_guns_v40.py -- pan
run machete tools/blender -b --factory-startup -noaudio --python tools_src/build_guns_v40.py -- machete
run crowbar tools/blender -b --factory-startup -noaudio --python tools_src/build_guns_v40.py -- crowbar
run sickle tools/blender -b --factory-startup -noaudio --python tools_src/build_guns_v40.py -- sickle
echo BUILD_DONE
