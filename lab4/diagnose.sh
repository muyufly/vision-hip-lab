#!/bin/bash
set -eu
cd "$(dirname "$0")"
for n in 0 28; do
 build/bin/llama-cli -m qwen2.5-1*gguf -ngl $n -c 2048 -t 4 -cnv -st -p 'What is 12 times 8? Answer only the number.' -n 16 --temp 0 2> test$n.log
done
