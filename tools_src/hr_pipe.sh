#!/bin/sh
# HR pipe: postprocess L0 -> hr_tex bakelite swap -> discard ->
# LOD regen -> post LOD -> discard LOD
set -e
cd "$(dirname "$0")/.."
KEPT="gun_scarl_world gun_bolt_rifle_ph gun_pistol_world gun_crossbow_world gun_ridge_world"
L0=""; LOD=""
for g in $KEPT; do L0="$L0 project/assets/models_v03/$g.glb"; LOD="$LOD project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb"; done
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done; if pgrep -x 'godot|blender' >/dev/null; then echo GATE_TIMEOUT; exit 1; fi; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
gate; echo "== postprocess L0"
sh tools_src/bz_postprocess.sh $L0
echo "== hr_tex swap"
python3 tools_src/hr_tex.py $L0
echo "== discard L0"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
gate; echo "== LOD regen"
for g in $KEPT; do
  gate; echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- project/assets/models_v03/$g.glb project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb 2>&1 | grep -E "CR-LOD|Error|Traceback" || true
done
gate; echo "== postprocess LOD"
sh tools_src/bz_postprocess.sh $LOD
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
echo PIPE_DONE
