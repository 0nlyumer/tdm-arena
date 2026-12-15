#!/bin/sh
# HO pipe: postprocess all built -> ho_tex swap -> discard kept ->
# restore outside GLBs byte-identical -> LOD kept -> post -> discard
set -e
cd "$(dirname "$0")/.."
KEPT="gun_scarl_world gun_bolt_rifle_ph gun_pistol_world gun_crossbow_world"
OUTSIDE="gun_shotgun_world gun_pan_world gun_machete_world gun_sickle_world gun_crowbar_world"
L0=""; LOD=""; ALL=""
for g in $KEPT; do L0="$L0 project/assets/models_v03/$g.glb"; LOD="$LOD project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb"; done
for g in $KEPT $OUTSIDE; do ALL="$ALL project/assets/models_v03/$g.glb"; done
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 120 ]; do sleep 10; i=$((i+1)); done; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
gate; echo "== postprocess L0+outside"
sh tools_src/bz_postprocess.sh $ALL
echo "== ho_tex swap"
python3 tools_src/ho_tex.py $ALL
echo "== discard kept"
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix shared_tex --discard $L0
echo "== restore outside GLBs"
for g in $OUTSIDE; do cp /tmp/ho-backup/$g.glb project/assets/models_v03/$g.glb; done
md5sum project/assets/models_v03/gun_shotgun_world.glb project/assets/models_v03/gun_pan_world.glb project/assets/models_v03/gun_machete_world.glb project/assets/models_v03/gun_sickle_world.glb project/assets/models_v03/gun_crowbar_world.glb
gate; echo "== LOD regen kept"
for g in $KEPT; do
  gate; echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/cr_lod_regen.py -- project/assets/models_v03/$g.glb project/assets/models_v10/${g}_lod1.glb project/assets/models_v10/${g}_lod2.glb 2>&1 | grep -E "CR-LOD|Error|Traceback" || true
done
gate; echo "== postprocess LOD"
sh tools_src/bz_postprocess.sh $LOD
python3 tools_src/cb_shared_tex.py --shared-dir project/assets/models_v03/shared_tex --uri-prefix ../models_v03/shared_tex --discard $LOD
echo PIPE_DONE
