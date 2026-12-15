#!/bin/sh
# ER pipeline: postprocess -> shared externalize --discard -> LOD regen
# -> LOD postprocess -> externalize --discard. Sequential.
set -e
cd "$(dirname "$0")/.."
GUNS="gun_m4a1_world gun_ak47_world gun_mp5_world gun_scarl_world gun_bolt_rifle_ph gun_awm_world gun_lmg gun_ridge_world gun_kite_world gun_hornet_world gun_pistol_world gun_crossbow_world"
L0=""; LOD=""
for g in $GUNS; do L0="$L0 project/assets/models_v03/$g.glb"; LOD="$LOD project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb"; done
ATT="project/assets/models_v07/attach_red_dot.glb project/assets/models_v07/attach_scope_2x.glb project/assets/models_v07/attach_scope_4x.glb project/assets/models_v07/attach_scope_8x.glb"
echo "== postprocess L0+attach"
sh tools_src/bz_postprocess.sh $L0 $ATT
echo "== shared L0"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
echo "== shared attach"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $ATT
echo "== LOD regen"
for g in $GUNS; do
  echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- project/assets/models_v03/$g.glb project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb 2>&1 | grep -E "CR-LOD|Error|Traceback" || true
done
echo "== postprocess LOD"
sh tools_src/bz_postprocess.sh $LOD
echo "== shared LOD"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
echo PIPE_DONE
