#!/bin/bash
set -eu
cd "$(dirname "$0")"
test -s s_aug.json
bash replay.sh > replay.log 2>&1
python3 summary.py vision
python3 summary.py
