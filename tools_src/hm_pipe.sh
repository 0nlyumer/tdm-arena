#!/bin/sh
# HM pipeline 8 rebuilt guns: postprocess L0 -> shared tex swap (exact
# size pad) -> shared --discard -> LOD regen -> LOD postprocess ->
# shared --discard. Sequential, gate har heavy step.
set -e
cd "$(dirname "$0")/.."
GUNS="gun_m4a1_world gun_mp5_world gun_scarl_world gun_bolt_rifle_ph gun_ridge_world gun_kite_world gun_pump_world gun_crossbow_world"
L0=""; LOD=""
for g in $GUNS; do L0="$L0 project/assets/models_v03/$g.glb"; LOD="$LOD project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb"; done
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 90 ]; do sleep 10; i=$((i+1)); done; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
gate; echo "== postprocess L0"
sh tools_src/bz_postprocess.sh $L0
echo "== shared tex swap exact-size"
python3 tools_src/hm_tex.py project/assets/models_v03/gun_m4a1_world.glb project/assets/models_v03/gun_bolt_rifle_ph.glb project/assets/models_v03/gun_scarl_world.glb project/assets/models_v03/gun_kite_world.glb project/assets/models_v03/gun_crossbow_world.glb
echo "== shared discard L0"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
gate; echo "== LOD regen"
for g in $GUNS; do
  gate; echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- project/assets/models_v03/$g.glb project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb 2>&1 | grep -E "CR-LOD|Error|Traceback" || true
done
gate; echo "== postprocess LOD"
sh tools_src/bz_postprocess.sh $LOD
echo "== shared discard LOD"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
echo PIPE_DONE
