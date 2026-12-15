#!/bin/sh
# ER rebuild: 12 lens guns + standalone red_dot/scope_2x/4x/8x.
# Pump/ext_mag untouched. Sequential (OOM risk).
set -e
cd "$(dirname "$0")/.."
for g in viper bear wasp falcon; do
  echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v40.py -- $g 2>&1 | grep -E "V36GUN|DETAIL|Error|Traceback" || true
  echo "exit=$?"
done
for g in marksman longshot buzzsaw ridge kite hornet pistol crossbow; do
  echo "=== $g $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/detail_guns_v41.py -- $g 2>&1 | grep -E "V36GUN|DETAIL|Error|Traceback" || true
  echo "exit=$?"
done
for a in red_dot scope_2x scope_4x scope_8x; do
  echo "=== $a $(date +%T)"
  tools/blender -b --factory-startup -noaudio --python tools_src/build_attach_ci.py -- $a 2>&1 | grep -E "V36GUN|Error|Traceback" || true
  echo "exit=$?"
done
echo BUILD_DONE
