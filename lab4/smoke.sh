#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
build/bin/llama-cli -m qwen2.5-0.5b-instruct-q4_k_m.gguf -ngl 99 -c 1024 -cnv -st -p Hello -n 24 --temp 0 2> smoke.log
grep offloaded smoke.log
