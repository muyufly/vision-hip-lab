#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PWD/build/bin:$PATH"
sha256sum -c models.sha256
model=qwen2.5-1.5b-instruct-q4_k_m.gguf
common=(-m "$model" -ngl 99 -c 2048 -t 4)
llama-cli --help > cli.help 2>&1
llama-server --help > server.help 2>&1
llama-cli "${common[@]}" -cnv -st --no-display-prompt --temp 0 -p "In one sentence, what is a GPU?" -n 64 > answer.txt 2> cli.log
cat answer.txt
grep -Ei 'offloaded|eval time|ROCm0' cli.log | tail -8
llama-cli "${common[@]}" -no-cnv --prompt-cache prompt.bin -p "The capital of France is" --temp 0 -n 4 > raw.txt 2> raw.log
llama-cli "${common[@]}" -no-cnv --prompt-cache prompt.bin --prompt-cache-ro --no-display-prompt -p "The capital of France is" --temp 0 -n 4 > reuse.txt 2> reuse.log
cat raw.txt reuse.txt
grep -i session reuse.log | tail -4 || true
llama-server "${common[@]}" --host 127.0.0.1 --port 18747 --alias lab-qwen --parallel 2 --threads-http 3 --metrics --slots --no-webui > server.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
python3 - <<'PY'
import time, json, urllib.request as u
url="http://127.0.0.1:18747"
def get(p,body=None):
 with u.urlopen(url+p,data=body,timeout=90) as resp:return resp.read().decode()
for i in range(90):
 try:
  print("health:",get("/health"));break
 except OSError:time.sleep(1)
else:raise RuntimeError("server not ready")
print("model:",json.loads(get("/v1/models"))["data"][0]["id"])
print("slots:",len(json.loads(get("/slots"))))
data={"model":"lab-qwen","messages":[{"role":"user","content":"What is 12 times 8? Answer only the number."}],"temperature":0,"max_tokens":16}
req=u.Request(url+"/v1/chat/completions",data=json.dumps(data).encode(),headers={"Content-Type":"application/json"})
reply=json.load(u.urlopen(req,timeout=90))
open("response.json","w").write(json.dumps(reply,indent=2))
print("request:",data["messages"][0]["content"])
print("answer:",reply["choices"][0]["message"]["content"])
print("usage:",reply["usage"])
print("metrics:",next(l for l in get("/metrics").splitlines() if not l.startswith("#") and "tokens" in l))
PY
