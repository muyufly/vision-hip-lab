#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
for size in 0.5 1.5; do
 f=qwen2.5-${size}b-instruct-q4_k_m.gguf
 wget -nv -c -t 4 -T 40 "https://modelscope.cn/models/Qwen/Qwen2.5-${size}B-Instruct-GGUF/resolve/master/$f" -O "$f"
done
sha256sum -c models.sha256
