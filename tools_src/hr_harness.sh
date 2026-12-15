#!/bin/sh
# HR fresh import + harness, gated vs character godot/blender.
set -e
cd "$(dirname "$0")/.."
gate() { i=0; while pgrep -x 'godot|blender' >/dev/null && [ $i -lt 180 ]; do sleep 10; i=$((i+1)); done; if pgrep -x 'godot|blender' >/dev/null; then echo GATE_TIMEOUT; exit 1; fi; echo "gate_wait=$((i*10))s"; free -m | sed -n 2p; }
gate; echo "== import $(date +%T)"
tools/godot --headless --path project --import > logs/hr-import.log 2>&1 || true
echo "script_errors=$(grep -c 'SCRIPT ERROR' logs/hr-import.log || true)"
gate; echo "== harness $(date +%T)"
xvfb-run -a tools/godot --path project --resolution 1920x1080 \
  res://scenes/dev_v88ew_guns.tscn -- --tag=hr-after \
  > logs/hr-after.log 2>&1 || true
grep -E "DONE|FAIL" logs/hr-after.log || true
echo "pass=$(grep -c PASS logs/hr-after.log || true)"
echo HARNESS_DONE
