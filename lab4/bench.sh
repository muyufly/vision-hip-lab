#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
for s in 0.5 1.5; do
 build/bin/llama-bench -m qwen2.5-${s}b-instruct-q4_k_m.gguf -ngl 99 -p 256 -n 64 -t 4 -r 5 -o json > "$s.json" 2> "$s.log"
done
python3 - <<'PY'
import json
for s in ("0.5","1.5"):
 for a in json.load(open(s+".json")):
  print(a['model_type'],a['backends'],a['model_size'],'bytes',a['model_n_params'],'params')
  print('ngl',a['n_gpu_layers'],'pp',a['n_prompt'],'tg',a['n_gen'],'t/s %.3f +/- %.3f'%(a['avg_ts'],a['stddev_ts']))
  print('samples', [round(v,2) for v in a.get('samples_ts',[])])
PY
