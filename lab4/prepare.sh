#!/bin/bash
set -eu
cd "$(dirname "$0")"
bash models.sh > models.log 2>&1 &
bash build.sh > build.log 2>&1 &
wait
