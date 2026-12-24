#!/bin/bash
set -eu
cd "$(dirname "$0")"
sed -e s/1.5b/0.5b/g -e s/prompt.bin/small.bin/g dialog.sh > small.sh
bash small.sh
