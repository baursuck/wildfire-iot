#!/bin/bash
# Webcam demo: the Mac camera is the tower camera. Play a wildfire video on a phone or a second screen
# (demo/fire_demo.mp4) and point the camera at it. Usage: ./run_webcam.sh [tower-id]
cd "$(dirname "$0")"
PY=.venv/bin/python
export PYTHONUNBUFFERED=1
TOWER=${1:-tower-01}
# Built-in Mac camera by default; CAM=<index> ./run_webcam.sh picks another one from the list.
echo "Cameras:"
AUTO=$($PY scripts/pick_camera.py)
if [ -z "$CAM" ]; then
  printf "Camera number (Enter = built-in Mac camera, %s): " "$AUTO"
  read -r CAM
  CAM=${CAM:-$AUTO}
fi
MIRROR=""; [ "$CAM" = "$AUTO" ] && MIRROR="--mirror"   # mirror only the selfie camera
echo "Using camera $CAM"

trap 'kill $(jobs -p) 2>/dev/null' EXIT

$PY broker.py &
sleep 2
$PY backend.py &
$PY sensor_node.py --period 4 &
$PY -m http.server 8000 --directory dashboard >/dev/null 2>&1 &
sleep 1
open "http://localhost:8000" 2>/dev/null

echo
echo "Dashboard: http://localhost:8000"
echo "Ctrl+C stops everything."
echo

$PY edge_node.py --tower "$TOWER" --source "$CAM" --show $MIRROR
