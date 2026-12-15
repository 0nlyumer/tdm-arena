#!/bin/sh
# HU pipe: postprocess L0+attach -> discard shared -> LOD regen ->
# post LOD -> discard LOD. Shared tex files untouched (no tex swap:
# checker/pistol material-only, bakelite/metal tex bytes wahi).
set -e
cd "$(dirname "$0")/.."
KEPT="gun_scarl_world gun_bolt_rifle_ph gun_awm_world gun_lmg gun_ridge_world gun_kite_world gun_crossbow_world gun_pistol_world"
L0=""; LOD=""
for g in $KEPT; do L0="$L0 project/assets/models_v03/$g.glb"; LOD="$LOD project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb"; done
ATT="project/assets/models_v07/attach_scope_2x.glb project/assets/models_v07/attach_scope_4x.glb project/assets/models_v07/attach_scope_8x.glb"
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done; if pgrep -x 'godot|blender' >/dev/null; then echo GATE_TIMEOUT; exit 1; fi; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
gate; echo "== postprocess L0+attach"
sh tools_src/bz_postprocess.sh $L0 $ATT
echo "== discard L0"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
echo "== discard attach"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $ATT
gate; echo "== LOD regen"
for g in $KEPT; do
  gate; echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- project/assets/models_v03/$g.glb project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb 2>&1 | grep -E "CR-LOD|Error|Traceback" || true
done
gate; echo "== postprocess LOD"
sh tools_src/bz_postprocess.sh $LOD
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
echo PIPE_DONE
