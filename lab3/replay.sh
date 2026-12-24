#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
wget -nv -T 30 -t 3 https://github.com/ultralytics/assets/releases/download/v0.0.0/solutions_ci_demo.mp4 -O input.mp4
echo "a8b0df3073740f808aa0aca3cff7787140837bfa24e01c934ba2cca474fd03cc  input.mp4" | sha256sum -c -
docker exec vision_dec24 python -u run.py ObjectCounter QueueManager
