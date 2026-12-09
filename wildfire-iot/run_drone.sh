#!/bin/bash
# Hardware demo: the DJI drone is the tower camera. DJI Fly pushes RTMP to this Mac,
# the edge node runs the smoke detector on the live stream and publishes events over MQTT.
# Usage: ./run_drone.sh [tower-id]      (needs: brew install mediamtx)
cd "$(dirname "$0")"
PY=.venv/bin/python
export PYTHONUNBUFFERED=1
TOWER=${1:-tower-01}
IP=$(ipconfig getifaddr en0 || ipconfig getifaddr en1)

trap 'kill $(jobs -p) 2>/dev/null' EXIT

mediamtx /opt/homebrew/etc/mediamtx/mediamtx.yml >out/mediamtx.log 2>&1 &
$PY broker.py &
sleep 2
$PY backend.py &
$PY sensor_node.py --period 4 &
$PY -m http.server 8000 --directory dashboard >/dev/null 2>&1 &
sleep 1
open "http://localhost:8000" 2>/dev/null

echo
echo "Dashboard: http://localhost:8000"
echo "In DJI Fly: Transmission -> Live Streaming Platforms -> RTMP, address:"
echo "    rtmp://$IP:1935/live/drone"
echo "The phone (or DJI RC) and this Mac must be in the same Wi-Fi network."
echo "Ctrl+C stops everything."
echo

$PY edge_node.py --tower "$TOWER" --source rtmp://localhost:1935/live/drone --show
