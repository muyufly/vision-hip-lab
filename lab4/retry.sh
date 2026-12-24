#!/bin/bash
set -eu
cd "$(dirname "$0")"
bash build.sh > rebuild.log 2>&1 &
