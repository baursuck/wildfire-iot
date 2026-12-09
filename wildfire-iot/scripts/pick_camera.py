"""Print the OpenCV index of the built-in Mac camera. OpenCV numbers cameras by sorted unique ID,
so with an iPhone nearby (Continuity Camera) index 0 is often the phone and the picture is black.
Usage: pick_camera.py [name part]   (default: MacBook); the camera list goes to stderr."""
import json
import subprocess
import sys

want = (sys.argv[1] if len(sys.argv) > 1 else "MacBook").lower()
data = json.loads(subprocess.run(["system_profiler", "-json", "SPCameraDataType"],
                                 capture_output=True, text=True).stdout or "{}")
cams = sorted(data.get("SPCameraDataType", []), key=lambda c: c.get("spcamera_unique-id", ""))
pick = 0
for i, c in enumerate(cams):
    print(f"  camera {i}: {c.get('_name')}", file=sys.stderr)
    if want in c.get("_name", "").lower() or (want == "macbook" and "facetime" in c.get("_name", "").lower()):
        pick = i
print(pick)
