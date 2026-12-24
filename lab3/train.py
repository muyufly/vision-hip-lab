from pathlib import Path
import json,os,shutil
from ultralytics import YOLO
root=Path("cabinet").resolve()
src=Path(os.environ.get("DATASET","/course/DistributionBoxUnclosed"))
for split in ["train","val"]:
    images=sorted(f for f in (src/"images"/split).rglob("*") if f.suffix.lower() in (".png",".jpg",".jpeg",".bmp"))
    assert images,split
    boxes=missing=0
    for im in images:
        rel=im.relative_to(src/"images")
        lab=src/"labels"/rel.with_suffix(".txt")
        target=root/"images"/rel
        target.parent.mkdir(parents=True,exist_ok=True)
        if not target.exists():shutil.copyfile(im,target)
        if not lab.exists():
            missing+=1
            continue
        rows=lab.read_text().splitlines()
        for line in rows:
            if not line.strip():continue
            c,x,y,w,h=map(float,line.split())
            assert c==0 and 0<=x<=1 and 0<=y<=1 and 0<w<=1 and 0<h<=1,lab
            boxes+=1
        dest=root/lab.relative_to(src)
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(lab,dest)
    print(split,len(images),"boxes",boxes,"missing",missing,flush=True)
    assert boxes>0
Path("cabinet.yaml").write_text(f"path: {root}\ntrain: images/train\nval: images/val\nnames: [unclosed]\n")
common=dict(data="cabinet.yaml",device=0,imgsz=416,batch=8,workers=2,amp=False,
            project=str(Path("runs").resolve()),exist_ok=True,plots=True)
for size in "ns":
    for group,params in [("base",{}),("aug",dict(hsv_s=.35,degrees=5.,translate=.05,scale=.25))]:
        name=size+"_"+group
        result=Path(name+".json")
        if result.exists():continue
        model=YOLO("yolo26"+size+".pt")
        best=Path(common["project"])/name/"weights/best.pt"
        if not best.exists():
            model.train(**common,name=name,epochs=int(os.getenv("EPOCHS",8)),seed=42,**params)
        val=YOLO(str(best)).val(**common,name=name+"_eval",split="val")
        p,r,ap,avg=map(float,val.box.mean_results())
        row=dict(P=p,R=r,AP50=ap,mAP=avg,F1=2*p*r/(p+r+1e-12),ms=float(val.speed["inference"]))
        print(name,row,flush=True)
        result.write_text(json.dumps(row,indent=2))
