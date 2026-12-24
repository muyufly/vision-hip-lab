import json,sys
from pathlib import Path
if "vision" in sys.argv:
 for name in ["ObjectCounter","QueueManager"]:
  for k in "ABCD":
   a=json.loads((Path("results")/(name+"_"+k)/"results.json").read_text())
   t=a["frames"][-1]
   print(name,k,"avg",a["summary"]["mean"],"ms",a["summary"]["median_ms"],"last",t["tracks"],"IN",t["enter"],"OUT",t["leave"],"Q",t["queue"])
else:
 print("run        P        R       AP50     AP50-95   F1      ms")
 for f in sorted(Path(".").glob("?_*json")):
  a=json.loads(f.read_text())
  print(f.stem.ljust(8),*(f"{v:8.5f}" for v in a.values()))
